#include "voltage_hist.h"
#include "http_server.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"

#include <zephyr/logging/log.h>
#include "cJSON.h"
#include <string.h>
#include <stdio.h>
#include <stdlib.h>

LOG_MODULE_REGISTER(api_voltage, CONFIG_LOG_DEFAULT_LEVEL);

static int history_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;

    db_lock();
    cJSON *readings = store_get_voltage_readings();
    cJSON *arr = cJSON_CreateArray();
    cJSON *item;
    cJSON_ArrayForEach(item, readings) {
        cJSON *j = cJSON_CreateObject();
        cJSON_AddNumberToObject(j, "id", cJSON_GetObjectItem(item, "id")->valueint);
        cJSON_AddStringToObject(j, "timestamp", cJSON_GetStringValue(cJSON_GetObjectItem(item, "timestamp")));
        cJSON_AddNumberToObject(j, "voltage", cJSON_GetObjectItem(item, "voltage")->valuedouble);
        cJSON_AddItemToArray(arr, j);
    }
    db_unlock();

    int ret = http_send_json(req, 200, arr);
    cJSON_Delete(arr);
    return ret;
}

static int csv_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;

    db_lock();
    cJSON *readings = store_get_voltage_readings();

    // Build CSV in memory
    size_t buf_size = 64;
    int total = cJSON_GetArraySize(readings);
    buf_size += total * 48;
    char *csv = malloc(buf_size);
    if (!csv) { db_unlock(); return http_send_error(req, 500, "OOM"); }

    int pos = snprintf(csv, buf_size, "timestamp,voltage\n");
    cJSON *item;
    cJSON_ArrayForEach(item, readings) {
        pos += snprintf(csv + pos, buf_size - pos, "%s,%.4f\n",
            cJSON_GetStringValue(cJSON_GetObjectItem(item, "timestamp")),
            cJSON_GetObjectItem(item, "voltage")->valuedouble);
    }
    db_unlock();

    // Send with Content-Disposition header
    http_send_headers(req, 200, "text/csv", pos);
    http_send_data(req, csv, pos);
    free(csv);
    return 0;
}

void voltage_hist_register_routes(void)
{
    http_server_register("/api/voltage-history", HTTP_GET, history_handler, false);
    http_server_register("/api/voltage-history/csv", HTTP_GET, csv_handler, false);
}
