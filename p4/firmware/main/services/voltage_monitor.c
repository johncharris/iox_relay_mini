#include "voltage_monitor.h"
#include "api/ws_manager.h"
#include "db/db.h"
#include "db/store.h"
#include "util/time_util.h"
#include "esp_log.h"
#include "driver/i2c_master.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "cJSON.h"
#include <string.h>
#include <math.h>

static const char *TAG = "voltage_mon";

/* ── INA226 configuration ────────────────────────────────────────────────── */
/* Adjust SDA/SCL GPIO to match the Waveshare P4 board */
#define INA226_I2C_SDA      7
#define INA226_I2C_SCL      8
#define INA226_ADDR         0x40
#define INA226_REG_VOLTAGE  0x02  /* Bus Voltage register */

/* LSB of bus voltage register = 1.25 mV */
#define INA226_VOLTAGE_LSB  0.00125f

static float s_latest_voltage = 0.0f;
static i2c_master_bus_handle_t s_i2c_bus    = NULL;
static i2c_master_dev_handle_t s_ina226_dev = NULL;

static esp_err_t ina226_init(void)
{
    i2c_master_bus_config_t bus_cfg = {
        .clk_source        = I2C_CLK_SRC_DEFAULT,
        .i2c_port          = I2C_NUM_0,
        .scl_io_num        = INA226_I2C_SCL,
        .sda_io_num        = INA226_I2C_SDA,
        .glitch_ignore_cnt = 7,
        .flags.enable_internal_pullup = true,
    };
    esp_err_t ret = i2c_new_master_bus(&bus_cfg, &s_i2c_bus);
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "I2C bus init failed: %s", esp_err_to_name(ret));
        return ret;
    }

    i2c_device_config_t dev_cfg = {
        .dev_addr_length = I2C_ADDR_BIT_LEN_7,
        .device_address  = INA226_ADDR,
        .scl_speed_hz    = 100000,
    };
    ret = i2c_master_bus_add_device(s_i2c_bus, &dev_cfg, &s_ina226_dev);
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "INA226 device add failed: %s", esp_err_to_name(ret));
        return ret;
    }

    ESP_LOGI(TAG, "INA226 initialised at address 0x%02X", INA226_ADDR);
    return ESP_OK;
}

static float ina226_read_voltage(void)
{
    if (!s_ina226_dev) return 0.0f;

    /* Write register pointer */
    uint8_t reg = INA226_REG_VOLTAGE;
    esp_err_t ret = i2c_master_transmit(s_ina226_dev, &reg, 1, pdMS_TO_TICKS(100));
    if (ret != ESP_OK) return 0.0f;

    /* Read 2 bytes */
    uint8_t data[2] = {0};
    ret = i2c_master_receive(s_ina226_dev, data, 2, pdMS_TO_TICKS(100));
    if (ret != ESP_OK) return 0.0f;

    int16_t raw = (int16_t)((data[0] << 8) | data[1]);
    return (float)raw * INA226_VOLTAGE_LSB;
}

/* ── monitor task (Core 1) ───────────────────────────────────────────────── */

static void voltage_task(void *arg)
{
    int store_counter = 0;

    while (1) {
        float v = ina226_read_voltage();
        s_latest_voltage = v;

        /* Broadcast over WebSocket */
        cJSON *j = cJSON_CreateNumber((double)v);
        char  *text = cJSON_PrintUnformatted(j);
        cJSON_Delete(j);
        if (text) {
            ws_manager_broadcast(WS_CHANNEL_VOLTAGE, text, strlen(text));
            free(text);
        }

        /* Store every 60 s (every 30th 2-second tick) */
        if (++store_counter >= 30) {
            store_counter = 0;
            char now[32];
            time_now_iso8601(now, sizeof(now));

            db_lock();
            store_create_voltage_reading(now, (double)v);

            /* 90-day retention */
            char cutoff[32];
            time_t cutoff_t = time(NULL) - 90 * 24 * 3600;
            time_to_iso8601(cutoff_t, cutoff, sizeof(cutoff));
            store_delete_old_voltage_readings(cutoff);
            db_unlock();
        }

        vTaskDelay(pdMS_TO_TICKS(2000));
    }
}

esp_err_t voltage_monitor_init(void)
{
    esp_err_t ret = ina226_init();
    if (ret != ESP_OK) {
        ESP_LOGW(TAG, "INA226 not available — voltage monitor disabled");
        return ESP_OK;  /* Non-fatal: relay control still works */
    }

    xTaskCreatePinnedToCore(voltage_task, "voltage_mon", 4096, NULL,
                            tskIDLE_PRIORITY + 2, NULL, 1 /* Core 1 */);
    return ESP_OK;
}

float voltage_monitor_get_latest(void)
{
    return s_latest_voltage;
}
