#include "rtc_ds3231.h"
#include "i2c_bus.h"
#include "esp_log.h"
#include "driver/i2c_master.h"
#include "freertos/FreeRTOS.h"
#include <sys/time.h>

static const char *TAG = "ds3231";

#define DS3231_ADDR         0x68
#define DS3231_REG_TIME     0x00   // seconds register (start of 7-byte time block)
#define DS3231_REG_CONTROL  0x0E
#define DS3231_REG_STATUS   0x0F
#define DS3231_REG_TEMP_MSB 0x11
#define DS3231_REG_TEMP_LSB 0x12

static i2c_master_dev_handle_t s_dev = NULL;
static bool s_available = false;

static uint8_t bcd_to_dec(uint8_t bcd) { return (bcd >> 4) * 10 + (bcd & 0x0F); }
static uint8_t dec_to_bcd(uint8_t dec) { return ((dec / 10) << 4) | (dec % 10); }

static esp_err_t ds3231_read_reg(uint8_t reg, uint8_t *buf, size_t len)
{
    esp_err_t ret = i2c_master_transmit(s_dev, &reg, 1, pdMS_TO_TICKS(100));
    if (ret != ESP_OK) return ret;
    return i2c_master_receive(s_dev, buf, len, pdMS_TO_TICKS(100));
}

static esp_err_t ds3231_write_bytes(const uint8_t *data, size_t len)
{
    return i2c_master_transmit(s_dev, data, len, pdMS_TO_TICKS(100));
}

esp_err_t rtc_ds3231_init(void)
{
    i2c_master_bus_handle_t bus = i2c_bus_get_handle();
    if (!bus) {
        ESP_LOGE(TAG, "I2C bus not initialised");
        return ESP_ERR_INVALID_STATE;
    }

    i2c_device_config_t cfg = {
        .dev_addr_length = I2C_ADDR_BIT_LEN_7,
        .device_address  = DS3231_ADDR,
        .scl_speed_hz    = 100000,
    };
    esp_err_t ret = i2c_master_bus_add_device(bus, &cfg, &s_dev);
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "DS3231 device add failed: %s", esp_err_to_name(ret));
        return ret;
    }

    // Probe: try reading the status register
    uint8_t status;
    ret = ds3231_read_reg(DS3231_REG_STATUS, &status, 1);
    if (ret != ESP_OK) {
        ESP_LOGW(TAG, "DS3231 not responding at 0x%02X", DS3231_ADDR);
        s_dev = NULL;
        return ret;
    }

    s_available = true;

    // Clear OSF (oscillator stop flag) if set
    if (status & 0x80) {
        ESP_LOGW(TAG, "DS3231 oscillator was stopped — time may be invalid");
        uint8_t cmd[2] = { DS3231_REG_STATUS, (uint8_t)(status & ~0x80) };
        ds3231_write_bytes(cmd, 2);
    }

    ESP_LOGI(TAG, "DS3231SN RTC initialised at 0x%02X", DS3231_ADDR);
    return ESP_OK;
}

bool rtc_ds3231_is_available(void)
{
    return s_available;
}

esp_err_t rtc_ds3231_get_time(struct tm *out)
{
    if (!s_dev) return ESP_ERR_INVALID_STATE;

    uint8_t data[7];
    esp_err_t ret = ds3231_read_reg(DS3231_REG_TIME, data, 7);
    if (ret != ESP_OK) return ret;

    out->tm_sec  = bcd_to_dec(data[0] & 0x7F);
    out->tm_min  = bcd_to_dec(data[1] & 0x7F);
    // Handle 12/24-hour mode
    if (data[2] & 0x40) {
        // 12-hour mode
        out->tm_hour = bcd_to_dec(data[2] & 0x1F);
        if (data[2] & 0x20) out->tm_hour += 12; // PM
    } else {
        out->tm_hour = bcd_to_dec(data[2] & 0x3F);
    }
    out->tm_wday = bcd_to_dec(data[3] & 0x07) - 1; // DS3231 uses 1-7, tm uses 0-6
    out->tm_mday = bcd_to_dec(data[4] & 0x3F);
    out->tm_mon  = bcd_to_dec(data[5] & 0x1F) - 1;  // tm uses 0-11
    out->tm_year = bcd_to_dec(data[6]) + 100;         // tm year since 1900
    if (data[5] & 0x80) out->tm_year += 100;          // century bit
    out->tm_isdst = 0;

    return ESP_OK;
}

esp_err_t rtc_ds3231_set_time(const struct tm *t)
{
    if (!s_dev) return ESP_ERR_INVALID_STATE;

    uint8_t data[8];
    data[0] = DS3231_REG_TIME;               // register address
    data[1] = dec_to_bcd(t->tm_sec);
    data[2] = dec_to_bcd(t->tm_min);
    data[3] = dec_to_bcd(t->tm_hour);        // 24-hour mode (bit 6 = 0)
    data[4] = dec_to_bcd(t->tm_wday + 1);    // DS3231 uses 1-7
    data[5] = dec_to_bcd(t->tm_mday);
    data[6] = dec_to_bcd(t->tm_mon + 1);     // DS3231 uses 1-12
    int year = t->tm_year % 100;
    data[7] = dec_to_bcd(year);
    if (t->tm_year >= 200) data[6] |= 0x80;  // century bit

    return ds3231_write_bytes(data, 8);
}

esp_err_t rtc_ds3231_get_temperature(float *temp_c)
{
    if (!s_dev) return ESP_ERR_INVALID_STATE;

    uint8_t data[2];
    esp_err_t ret = ds3231_read_reg(DS3231_REG_TEMP_MSB, data, 2);
    if (ret != ESP_OK) return ret;

    // MSB is signed integer part, upper 2 bits of LSB are 0.25°C fractions
    int16_t raw = ((int16_t)(int8_t)data[0] << 2) | (data[1] >> 6);
    *temp_c = raw * 0.25f;

    return ESP_OK;
}

esp_err_t rtc_ds3231_sync_to_system(void)
{
    struct tm rtc_tm;
    esp_err_t ret = rtc_ds3231_get_time(&rtc_tm);
    if (ret != ESP_OK) return ret;

    time_t rtc_time = mktime(&rtc_tm);
    if (rtc_time == (time_t)-1) return ESP_ERR_INVALID_RESPONSE;

    struct timeval tv = { .tv_sec = rtc_time, .tv_usec = 0 };
    settimeofday(&tv, NULL);

    ESP_LOGI(TAG, "System clock set from DS3231 RTC");
    return ESP_OK;
}

esp_err_t rtc_ds3231_sync_from_system(void)
{
    time_t now = time(NULL);
    struct tm tm;
    gmtime_r(&now, &tm);
    esp_err_t ret = rtc_ds3231_set_time(&tm);
    if (ret == ESP_OK) {
        ESP_LOGI(TAG, "DS3231 RTC set from system clock");
    }
    return ret;
}
