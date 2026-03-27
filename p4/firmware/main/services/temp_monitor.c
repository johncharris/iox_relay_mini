#include "temp_monitor.h"
#include "rtc_ds3231.h"
#include "api/ws_manager.h"
#include "db/db.h"
#include "db/store.h"
#include "util/time_util.h"
#include "esp_log.h"
#include "driver/temperature_sensor.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "cJSON.h"
#include <string.h>

static const char *TAG = "temp_mon";

static float s_internal_temp = 0.0f;
static float s_rtc_temp      = 0.0f;

static temperature_sensor_handle_t s_temp_handle = NULL;

static esp_err_t internal_temp_init(void)
{
    temperature_sensor_config_t cfg = TEMPERATURE_SENSOR_CONFIG_DEFAULT(-10, 80);
    esp_err_t ret = temperature_sensor_install(&cfg, &s_temp_handle);
    if (ret != ESP_OK) {
        ESP_LOGW(TAG, "Internal temp sensor install failed: %s", esp_err_to_name(ret));
        return ret;
    }
    ret = temperature_sensor_enable(s_temp_handle);
    if (ret != ESP_OK) {
        ESP_LOGW(TAG, "Internal temp sensor enable failed: %s", esp_err_to_name(ret));
        return ret;
    }
    ESP_LOGI(TAG, "ESP32 internal temperature sensor enabled");
    return ESP_OK;
}

static void temp_task(void *arg)
{
    // Store every 5 minutes (every 30th 10-second tick)
    int store_counter = 0;

    while (1) {
        // Read ESP32 internal temperature
        float internal = 0.0f;
        bool have_internal = false;
        if (s_temp_handle) {
            if (temperature_sensor_get_celsius(s_temp_handle, &internal) == ESP_OK) {
                s_internal_temp = internal;
                have_internal = true;
            }
        }

        // Read DS3231 temperature
        float rtc = 0.0f;
        bool have_rtc = false;
        if (rtc_ds3231_is_available()) {
            if (rtc_ds3231_get_temperature(&rtc) == ESP_OK) {
                s_rtc_temp = rtc;
                have_rtc = true;
            }
        }

        // Broadcast via WebSocket
        cJSON *j = cJSON_CreateObject();
        if (have_internal)
            cJSON_AddNumberToObject(j, "internal", (double)internal);
        else
            cJSON_AddNullToObject(j, "internal");
        if (have_rtc)
            cJSON_AddNumberToObject(j, "rtc", (double)rtc);
        else
            cJSON_AddNullToObject(j, "rtc");

        char *text = cJSON_PrintUnformatted(j);
        cJSON_Delete(j);
        if (text) {
            ws_manager_broadcast(WS_CHANNEL_TEMPERATURE, text, strlen(text));
            free(text);
        }

        // Store every 5 minutes
        if (++store_counter >= 30) {
            store_counter = 0;
            char now[32];
            time_now_iso8601(now, sizeof(now));

            db_lock();
            store_create_temperature_reading(now,
                have_internal ? (double)internal : -999.0,
                have_rtc ? (double)rtc : -999.0);

            // 90-day retention
            char cutoff[32];
            time_t cutoff_t = time(NULL) - 90 * 24 * 3600;
            time_to_iso8601(cutoff_t, cutoff, sizeof(cutoff));
            store_delete_old_temperature_readings(cutoff);
            db_unlock();
        }

        vTaskDelay(pdMS_TO_TICKS(10000));
    }
}

esp_err_t temp_monitor_init(void)
{
    internal_temp_init(); // non-fatal

    xTaskCreatePinnedToCore(temp_task, "temp_mon", 4096, NULL,
                            tskIDLE_PRIORITY + 2, NULL, 1);
    ESP_LOGI(TAG, "Temperature monitor started");
    return ESP_OK;
}

float temp_monitor_get_internal(void)
{
    return s_internal_temp;
}

float temp_monitor_get_rtc(void)
{
    return s_rtc_temp;
}
