#include "relay_events.h"
#include "http_server.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"

#include <zephyr/logging/log.h>
#include "cJSON.h"
#include <stdlib.h>
#include <string.h>

LOG_MODULE_REGISTER(api_events, CONFIG_LOG_DEFAULT_LEVEL);

static int events_get_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;

    char *relay_ids_param = http_get_query_param(req, "relayIds");
    char *start_time = http_get_query_param(req, "startTime");
    char *end_time = http_get_query_param(req, "endTime");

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
    cJSON *events = store_get_relay_events();
    cJSON *arr = cJSON_CreateArray();
    int count = 0;
    int total = cJSON_GetArraySize(events);

    for (int i = total - 1; i >= 0 && count < 500; i--) {
        cJSON *ev = cJSON_GetArrayItem(events, i);
        int relay_id = cJSON_GetObjectItem(ev, "relay_id")->valueint;
        const char *ts = cJSON_GetStringValue(cJSON_GetObjectItem(ev, "timestamp"));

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
        cJSON_AddNumberToObject(j, "id", cJSON_GetObjectItem(ev, "id")->valueint);
        cJSON_AddNumberToObject(j, "relayId", relay_id);
        cJSON_AddStringToObject(j, "timestamp", ts ?: "");
        cJSON_AddNumberToObject(j, "state", cJSON_GetObjectItem(ev, "state")->valueint);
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
    int ret = http_send_json(req, 200, arr);
    cJSON_Delete(arr);
    return ret;
}

static int events_clear_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;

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

    free(relay_ids_param);
    return http_send_result(req, true, "Events cleared");
}

void relay_events_register_routes(void)
{
    http_server_register("/api/relay-events", HTTP_GET, events_get_handler, false);
    http_server_register("/api/relay-events", HTTP_DELETE, events_clear_handler, false);
}
