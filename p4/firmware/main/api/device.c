#include "device.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"
#include "util/time_util.h"
#include "services/relay_service.h"
#include "esp_log.h"
#include "esp_system.h"
#include "esp_timer.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include <time.h>
#include <string.h>

static const char *TAG = "device_ep";

#define PRODUCT_NAME    "IOX Relay P4"
#define PRODUCT_VERSION "1.0.0"

static void reboot_task(void *arg)
{
    vTaskDelay(pdMS_TO_TICKS(5000));
    esp_restart();
}

static esp_err_t uptime_handler(httpd_req_t *req)
{
    db_lock();
    cJSON *settings = store_get_settings();
    int64_t uptime_sec = -1;
    if (settings) {
        cJSON *dst = cJSON_GetObjectItem(settings, "device_start_time");
        if (dst && !cJSON_IsNull(dst) && dst->valuestring && dst->valuestring[0]) {
            time_t start_t = iso8601_to_time(dst->valuestring);
            if (start_t > 0) uptime_sec = (int64_t)(time(NULL) - start_t);
        }
    }
    db_unlock();

    cJSON *j = uptime_sec >= 0 ? cJSON_CreateNumber((double)uptime_sec)
                                : cJSON_CreateNull();
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static esp_err_t product_info_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    cJSON *j = cJSON_CreateObject();
    cJSON_AddStringToObject(j, "productName",    PRODUCT_NAME);
    cJSON_AddStringToObject(j, "productVersion", PRODUCT_VERSION);
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static esp_err_t reboot_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    ESP_LOGI(TAG, "Reboot requested via API — rebooting in 5 s");
    xTaskCreate(reboot_task, "reboot", 2048, NULL, tskIDLE_PRIORITY + 1, NULL);
    return http_send_result(req, true, "Rebooting in 5 seconds");
}

static esp_err_t reset_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    ESP_LOGI(TAG, "Factory reset requested via API");

    db_lock();
    store_clear_events(NULL, 0);
    store_clear_relay_rules();
    store_clear_sessions();
    store_clear_port_forwards();
    store_clear_voltage_readings();
    store_clear_temperature_readings();
    store_reset_settings();
    store_reset_admin_password(
        "8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918");
    store_clear_relays();
    db_unlock();

    relay_service_all_off();

    xTaskCreate(reboot_task, "reset_reboot", 2048, NULL, tskIDLE_PRIORITY + 1, NULL);
    return http_send_result(req, true, "Factory reset complete — rebooting in 5 seconds");
}

const httpd_uri_t uri_device_uptime       = { .uri="/api/device/uptime",       .method=HTTP_GET,  .handler=uptime_handler       };
const httpd_uri_t uri_device_product_info = { .uri="/api/device/product-info", .method=HTTP_GET,  .handler=product_info_handler };
const httpd_uri_t uri_device_reboot       = { .uri="/api/device/reboot",       .method=HTTP_POST, .handler=reboot_handler       };
const httpd_uri_t uri_device_reset        = { .uri="/api/device/reset",        .method=HTTP_POST, .handler=reset_handler        };
