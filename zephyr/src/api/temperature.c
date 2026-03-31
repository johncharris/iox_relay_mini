#include "temperature.h"
#include "http_server.h"
#include "ws_server.h"
#include "ws_manager.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"
#include "services/temp_monitor.h"

#include <zephyr/logging/log.h>
#include "cJSON.h"
#include <stdint.h>
#include <math.h>

LOG_MODULE_REGISTER(api_temp, CONFIG_LOG_DEFAULT_LEVEL);

static int current_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;

    cJSON *j = cJSON_CreateObject();
    double internal = temp_monitor_get_internal();
    if (!isnan(internal))
        cJSON_AddNumberToObject(j, "internalTemp", internal);
    else
        cJSON_AddNullToObject(j, "internalTemp");
    cJSON_AddNullToObject(j, "rtcTemp");
    cJSON_AddBoolToObject(j, "rtcAvailable", false);

    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static int history_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;

    db_lock();
    cJSON *readings = store_get_temperature_readings();
    cJSON *arr = cJSON_CreateArray();
    cJSON *item;
    cJSON_ArrayForEach(item, readings) {
        cJSON *j = cJSON_CreateObject();
        cJSON_AddNumberToObject(j, "id", cJSON_GetObjectItem(item, "id")->valueint);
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

    int ret = http_send_json(req, 200, arr);
    cJSON_Delete(arr);
    return ret;
}

static int rtc_time_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    cJSON *j = cJSON_CreateObject();
    cJSON_AddBoolToObject(j, "available", false);
    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static int rtc_sync_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    return http_send_error(req, 503, "DS3231 RTC not available");
}

static int temperature_ws_handler(struct http_request *req)
{
    ws_manager_add_client(WS_CHANNEL_TEMPERATURE, req->sock);
    uint8_t buf[256];
    uint8_t opcode;
    while (1) {
        int len = ws_recv_frame(req->sock, &opcode, buf, sizeof(buf));
        if (len < 0 || opcode == WS_OP_CLOSE) break;
    }
    ws_manager_remove_client(WS_CHANNEL_TEMPERATURE, req->sock);
    return 0;
}

void temperature_register_routes(void)
{
    http_server_register("/api/temperature/current", HTTP_GET, current_handler, false);
    http_server_register("/api/temperature/history", HTTP_GET, history_handler, false);
    http_server_register("/api/rtc/time", HTTP_GET, rtc_time_handler, false);
    http_server_register("/api/rtc/sync", HTTP_POST, rtc_sync_handler, false);
    http_server_register("/ws/temperature", HTTP_GET, temperature_ws_handler, true);
}
