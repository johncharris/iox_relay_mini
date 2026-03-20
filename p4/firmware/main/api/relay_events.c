#include "relay_events.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"
#include "esp_log.h"
#include <stdlib.h>
#include <string.h>

static esp_err_t events_get_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    char *relay_ids_param = http_get_query_param(req, "relayIds");
    char *start_time = http_get_query_param(req, "startTime");
    char *end_time   = http_get_query_param(req, "endTime");

    /* Parse relay IDs from comma-separated string */
    int filter_ids[32];
    int filter_count = 0;
    if (relay_ids_param && relay_ids_param[0]) {
        char *tok = strtok(relay_ids_param, ",");
        while (tok && filter_count < 32) {
            filter_ids[filter_count++] = atoi(tok);
            tok = strtok(NULL, ",");
        }
    }

    db_lock();
    cJSON *events = store_get_relay_events();
    cJSON *arr = cJSON_CreateArray();
    int count = 0;

    /* Iterate in reverse order (newest first) to match ORDER BY timestamp DESC */
    int total = cJSON_GetArraySize(events);
    for (int i = total - 1; i >= 0 && count < 500; i--) {
        cJSON *ev = cJSON_GetArrayItem(events, i);
        int relay_id = cJSON_GetObjectItem(ev, "relay_id")->valueint;
        const char *ts = cJSON_GetStringValue(cJSON_GetObjectItem(ev, "timestamp"));

        /* Apply filters */
        if (filter_count > 0) {
            bool match = false;
            for (int f = 0; f < filter_count; f++) {
                if (filter_ids[f] == relay_id) { match = true; break; }
            }
            if (!match) continue;
        }
        if (start_time && start_time[0] && ts && strcmp(ts, start_time) < 0) continue;
        if (end_time && end_time[0] && ts && strcmp(ts, end_time) > 0) continue;

        cJSON *j = cJSON_CreateObject();
        cJSON_AddNumberToObject(j, "id",            cJSON_GetObjectItem(ev, "id")->valueint);
        cJSON_AddNumberToObject(j, "relayId",       relay_id);
        cJSON_AddStringToObject(j, "timestamp",     ts ?: "");
        cJSON_AddNumberToObject(j, "state",         cJSON_GetObjectItem(ev, "state")->valueint);
        cJSON_AddNumberToObject(j, "triggerSource", cJSON_GetObjectItem(ev, "trigger_source")->valueint);
        cJSON *reason = cJSON_GetObjectItem(ev, "reason");
        (reason && !cJSON_IsNull(reason))
            ? cJSON_AddStringToObject(j, "reason", reason->valuestring)
            : cJSON_AddNullToObject(j, "reason");
        cJSON *rule_id = cJSON_GetObjectItem(ev, "rule_id");
        (rule_id && !cJSON_IsNull(rule_id))
            ? cJSON_AddNumberToObject(j, "ruleId", rule_id->valueint)
            : cJSON_AddNullToObject(j, "ruleId");
        cJSON_AddItemToArray(arr, j);
        count++;
    }
    db_unlock();

    free(relay_ids_param); free(start_time); free(end_time);

    esp_err_t ret = http_send_json(req, 200, arr);
    cJSON_Delete(arr);
    return ret;
}

static esp_err_t events_clear_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    char *relay_ids_param = http_get_query_param(req, "relayIds");

    int filter_ids[32];
    int filter_count = 0;
    if (relay_ids_param && relay_ids_param[0]) {
        char *copy = strdup(relay_ids_param);
        char *tok = strtok(copy, ",");
        while (tok && filter_count < 32) {
            filter_ids[filter_count++] = atoi(tok);
            tok = strtok(NULL, ",");
        }
        free(copy);
    }

    db_lock();
    store_clear_events(filter_count > 0 ? filter_ids : NULL, filter_count);
    db_unlock();

    if (relay_ids_param) free(relay_ids_param);
    return http_send_result(req, true, "Events cleared");
}

const httpd_uri_t uri_events_get   = { .uri="/api/relay-events", .method=HTTP_GET,    .handler=events_get_handler   };
const httpd_uri_t uri_events_clear = { .uri="/api/relay-events", .method=HTTP_DELETE, .handler=events_clear_handler };
