#include "temperature.h"
#include "ws_manager.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"
#include "util/time_util.h"
#include "services/temp_monitor.h"
#include "services/rtc_ds3231.h"
#include "esp_log.h"
#include "cJSON.h"
#include <string.h>
#include <time.h>

static esp_err_t current_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    cJSON *j = cJSON_CreateObject();

    float internal = temp_monitor_get_internal();
    float rtc = temp_monitor_get_rtc();

    cJSON_AddNumberToObject(j, "internalTemp", (double)internal);

    if (rtc_ds3231_is_available())
        cJSON_AddNumberToObject(j, "rtcTemp", (double)rtc);
    else
        cJSON_AddNullToObject(j, "rtcTemp");

    cJSON_AddBoolToObject(j, "rtcAvailable", rtc_ds3231_is_available());

    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static esp_err_t history_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    db_lock();
    cJSON *readings = store_get_temperature_readings();
    cJSON *arr = cJSON_CreateArray();
    cJSON *item;
    cJSON_ArrayForEach(item, readings) {
        cJSON *j = cJSON_CreateObject();
        cJSON_AddNumberToObject(j, "id",
            cJSON_GetObjectItem(item, "id")->valueint);
        cJSON_AddStringToObject(j, "timestamp",
            cJSON_GetStringValue(cJSON_GetObjectItem(item, "timestamp")));

        cJSON *it = cJSON_GetObjectItem(item, "internal_temp");
        if (it && !cJSON_IsNull(it))
            cJSON_AddNumberToObject(j, "internalTemp", it->valuedouble);
        else
            cJSON_AddNullToObject(j, "internalTemp");

        cJSON *rt = cJSON_GetObjectItem(item, "rtc_temp");
        if (rt && !cJSON_IsNull(rt))
            cJSON_AddNumberToObject(j, "rtcTemp", rt->valuedouble);
        else
            cJSON_AddNullToObject(j, "rtcTemp");

        cJSON_AddItemToArray(arr, j);
    }
    db_unlock();

    esp_err_t ret = http_send_json(req, 200, arr);
    cJSON_Delete(arr);
    return ret;
}

static esp_err_t rtc_time_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    cJSON *j = cJSON_CreateObject();
    cJSON_AddBoolToObject(j, "available", rtc_ds3231_is_available());

    if (rtc_ds3231_is_available()) {
        struct tm rtc_tm;
        if (rtc_ds3231_get_time(&rtc_tm) == ESP_OK) {
            char buf[32];
            strftime(buf, sizeof(buf), "%Y-%m-%dT%H:%M:%SZ", &rtc_tm);
            cJSON_AddStringToObject(j, "rtcTime", buf);
        } else {
            cJSON_AddNullToObject(j, "rtcTime");
        }

        char sys_buf[32];
        time_now_iso8601(sys_buf, sizeof(sys_buf));
        cJSON_AddStringToObject(j, "systemTime", sys_buf);

        float temp;
        if (rtc_ds3231_get_temperature(&temp) == ESP_OK)
            cJSON_AddNumberToObject(j, "rtcTemp", (double)temp);
        else
            cJSON_AddNullToObject(j, "rtcTemp");
    }

    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static esp_err_t rtc_sync_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    if (!rtc_ds3231_is_available()) {
        return http_send_error(req, 503, "DS3231 RTC not available");
    }

    cJSON *body = http_parse_json_body(req);
    if (!body) return ESP_OK;

    const char *direction = cJSON_GetStringValue(
        cJSON_GetObjectItem(body, "direction"));

    esp_err_t ret;
    if (direction && strcmp(direction, "to_system") == 0) {
        ret = rtc_ds3231_sync_to_system();
        cJSON_Delete(body);
        if (ret == ESP_OK)
            return http_send_result(req, true, "System clock set from RTC");
        else
            return http_send_error(req, 500, "Failed to read RTC");
    } else if (direction && strcmp(direction, "from_system") == 0) {
        ret = rtc_ds3231_sync_from_system();
        cJSON_Delete(body);
        if (ret == ESP_OK)
            return http_send_result(req, true, "RTC set from system clock");
        else
            return http_send_error(req, 500, "Failed to write RTC");
    } else {
        cJSON_Delete(body);
        return http_send_error(req, 400,
            "direction must be \"to_system\" or \"from_system\"");
    }
}

static esp_err_t temperature_ws_handler(httpd_req_t *req)
{
    if (req->method == HTTP_GET) {
        int fd = httpd_req_to_sockfd(req);
        ws_manager_add_client(WS_CHANNEL_TEMPERATURE, fd);
        return ESP_OK;
    }

    httpd_ws_frame_t frame = {.type = HTTPD_WS_TYPE_TEXT};
    esp_err_t ret = httpd_ws_recv_frame(req, &frame, 0);
    if (ret != ESP_OK) {
        ws_manager_remove_client(WS_CHANNEL_TEMPERATURE,
                                 httpd_req_to_sockfd(req));
    }
    return ret;
}

const httpd_uri_t uri_temperature_current = {
    .uri = "/api/temperature/current", .method = HTTP_GET,
    .handler = current_handler
};
const httpd_uri_t uri_temperature_history = {
    .uri = "/api/temperature/history", .method = HTTP_GET,
    .handler = history_handler
};
const httpd_uri_t uri_rtc_get_time = {
    .uri = "/api/rtc/time", .method = HTTP_GET,
    .handler = rtc_time_handler
};
const httpd_uri_t uri_rtc_sync = {
    .uri = "/api/rtc/sync", .method = HTTP_POST,
    .handler = rtc_sync_handler
};
const httpd_uri_t uri_temperature_ws = {
    .uri = "/ws/temperature", .method = HTTP_GET,
    .handler = temperature_ws_handler,
    .is_websocket = true,
};
