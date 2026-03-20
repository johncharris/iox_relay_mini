#include "voltage_hist.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"
#include "esp_log.h"
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

static esp_err_t history_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    db_lock();
    cJSON *readings = store_get_voltage_readings();
    cJSON *arr = cJSON_CreateArray();
    cJSON *item;
    cJSON_ArrayForEach(item, readings) {
        cJSON *j = cJSON_CreateObject();
        cJSON_AddNumberToObject(j, "id",        cJSON_GetObjectItem(item, "id")->valueint);
        cJSON_AddStringToObject(j, "timestamp", cJSON_GetStringValue(cJSON_GetObjectItem(item, "timestamp")));
        cJSON_AddNumberToObject(j, "voltage",   cJSON_GetObjectItem(item, "voltage")->valuedouble);
        cJSON_AddItemToArray(arr, j);
    }
    db_unlock();

    esp_err_t ret = http_send_json(req, 200, arr);
    cJSON_Delete(arr);
    return ret;
}

static esp_err_t csv_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    db_lock();
    cJSON *readings = store_get_voltage_readings();

    httpd_resp_set_type(req, "text/csv");
    httpd_resp_set_hdr(req, "Content-Disposition",
                       "attachment; filename=\"voltage_readings.csv\"");
    httpd_resp_sendstr_chunk(req, "timestamp,voltage\n");

    cJSON *item;
    cJSON_ArrayForEach(item, readings) {
        char line[64];
        snprintf(line, sizeof(line), "%s,%.4f\n",
                 cJSON_GetStringValue(cJSON_GetObjectItem(item, "timestamp")),
                 cJSON_GetObjectItem(item, "voltage")->valuedouble);
        httpd_resp_sendstr_chunk(req, line);
    }
    db_unlock();

    return httpd_resp_sendstr_chunk(req, NULL); /* end chunked response */
}

const httpd_uri_t uri_voltage_history     = { .uri="/api/voltage-history",     .method=HTTP_GET, .handler=history_handler };
const httpd_uri_t uri_voltage_history_csv = { .uri="/api/voltage-history/csv", .method=HTTP_GET, .handler=csv_handler     };
