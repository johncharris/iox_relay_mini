#include "relay_rules.h"
#include "http_server.h"
#include "services/scheduler.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"

#include <zephyr/logging/log.h>
#include "cJSON.h"
#include <string.h>

LOG_MODULE_REGISTER(api_rules, CONFIG_LOG_DEFAULT_LEVEL);

static cJSON *rule_to_api_json(cJSON *r)
{
    cJSON *j = cJSON_CreateObject();
    cJSON_AddNumberToObject(j, "id", cJSON_GetObjectItem(r, "id")->valueint);
    cJSON_AddNumberToObject(j, "relayId", cJSON_GetObjectItem(r, "relay_id")->valueint);
    cJSON_AddNumberToObject(j, "action", cJSON_GetObjectItem(r, "action")->valueint);
    cJSON_AddNumberToObject(j, "trigger", cJSON_GetObjectItem(r, "trigger")->valueint);
    cJSON_AddNumberToObject(j, "hour", cJSON_GetObjectItem(r, "hour")->valueint);
    cJSON_AddNumberToObject(j, "minute", cJSON_GetObjectItem(r, "minute")->valueint);
    cJSON_AddNumberToObject(j, "weekDay", cJSON_GetObjectItem(r, "week_day")->valueint);
    cJSON *dis = cJSON_GetObjectItem(r, "disabled");
    cJSON_AddBoolToObject(j, "disabled", dis ? dis->valueint : 0);
    cJSON *days = cJSON_GetObjectItem(r, "days");
    if (days && cJSON_IsArray(days))
        cJSON_AddItemToObject(j, "days", cJSON_Duplicate(days, true));
    else if (days && cJSON_IsString(days)) {
        cJSON *parsed = cJSON_Parse(days->valuestring);
        cJSON_AddItemToObject(j, "days", parsed ? parsed : cJSON_CreateArray());
    } else
        cJSON_AddNullToObject(j, "days");
    cJSON_AddNumberToObject(j, "pingInequality", cJSON_GetObjectItem(r, "ping_inequality")->valueint);
    cJSON_AddStringToObject(j, "pingAddress1", cJSON_GetStringValue(cJSON_GetObjectItem(r, "ping_address1")) ?: "");
    cJSON_AddStringToObject(j, "pingAddress2", cJSON_GetStringValue(cJSON_GetObjectItem(r, "ping_address2")) ?: "");
    cJSON_AddNumberToObject(j, "pingFrequency", cJSON_GetObjectItem(r, "ping_frequency")->valueint);
    cJSON_AddNumberToObject(j, "pingFailuresBeforeAction", cJSON_GetObjectItem(r, "ping_failures_before_action")->valueint);
    cJSON_AddNumberToObject(j, "pingWaitAfterActionSeconds", cJSON_GetObjectItem(r, "ping_wait_after_action_sec")->valueint);
    cJSON_AddNumberToObject(j, "retryCount", cJSON_GetObjectItem(r, "retry_count")->valueint);
    return j;
}

static cJSON *body_to_store_fields(cJSON *body)
{
    cJSON *f = cJSON_CreateObject();
    cJSON *v;
    v = cJSON_GetObjectItem(body, "relayId");
    cJSON_AddNumberToObject(f, "relay_id", v ? (int)v->valuedouble : 0);
    v = cJSON_GetObjectItem(body, "action");
    cJSON_AddNumberToObject(f, "action", v ? (int)v->valuedouble : 0);
    v = cJSON_GetObjectItem(body, "trigger");
    cJSON_AddNumberToObject(f, "trigger", v ? (int)v->valuedouble : 0);
    v = cJSON_GetObjectItem(body, "hour");
    cJSON_AddNumberToObject(f, "hour", v ? (int)v->valuedouble : 0);
    v = cJSON_GetObjectItem(body, "minute");
    cJSON_AddNumberToObject(f, "minute", v ? (int)v->valuedouble : 0);
    v = cJSON_GetObjectItem(body, "weekDay");
    cJSON_AddNumberToObject(f, "week_day", v ? (int)v->valuedouble : 0);
    v = cJSON_GetObjectItem(body, "disabled");
    cJSON_AddNumberToObject(f, "disabled", cJSON_IsTrue(v) ? 1 : 0);
    cJSON *days = cJSON_GetObjectItem(body, "days");
    if (days && cJSON_IsArray(days))
        cJSON_AddItemToObject(f, "days", cJSON_Duplicate(days, true));
    else
        cJSON_AddNullToObject(f, "days");
    v = cJSON_GetObjectItem(body, "pingInequality");
    cJSON_AddNumberToObject(f, "ping_inequality", v ? (int)v->valuedouble : 0);
    cJSON_AddStringToObject(f, "ping_address1",
        cJSON_GetStringValue(cJSON_GetObjectItem(body, "pingAddress1")) ?: "");
    cJSON_AddStringToObject(f, "ping_address2",
        cJSON_GetStringValue(cJSON_GetObjectItem(body, "pingAddress2")) ?: "");
    v = cJSON_GetObjectItem(body, "pingFrequency");
    cJSON_AddNumberToObject(f, "ping_frequency", v ? (int)v->valuedouble : 30);
    v = cJSON_GetObjectItem(body, "pingFailuresBeforeAction");
    cJSON_AddNumberToObject(f, "ping_failures_before_action", v ? (int)v->valuedouble : 10);
    v = cJSON_GetObjectItem(body, "pingWaitAfterActionSeconds");
    cJSON_AddNumberToObject(f, "ping_wait_after_action_sec", v ? (int)v->valuedouble : 60);
    v = cJSON_GetObjectItem(body, "retryCount");
    cJSON_AddNumberToObject(f, "retry_count", v ? (int)v->valuedouble : 0);
    return f;
}

static int get_all_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    db_lock();
    cJSON *rules = store_get_relay_rules();
    cJSON *arr = cJSON_CreateArray();
    cJSON *item;
    cJSON_ArrayForEach(item, rules)
        cJSON_AddItemToArray(arr, rule_to_api_json(item));
    db_unlock();
    int ret = http_send_json(req, 200, arr);
    cJSON_Delete(arr);
    return ret;
}

static int create_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    cJSON *body = http_parse_json_body(req);
    if (!body) return 0;
    cJSON *fields = body_to_store_fields(body);
    db_lock();
    int new_id = store_create_relay_rule(fields);
    cJSON *rule = store_find_relay_rule(new_id);
    cJSON *j = rule ? rule_to_api_json(rule) : NULL;
    db_unlock();
    cJSON_Delete(fields);
    cJSON_Delete(body);
    scheduler_reload();
    if (!j) return http_send_error(req, 500, "Failed to create rule");
    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static int update_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    int id = http_uri_last_int(req);
    cJSON *body = http_parse_json_body(req);
    if (!body) return 0;
    cJSON *fields = body_to_store_fields(body);
    db_lock();
    store_update_relay_rule(id, fields);
    cJSON *rule = store_find_relay_rule(id);
    cJSON *j = rule ? rule_to_api_json(rule) : NULL;
    db_unlock();
    cJSON_Delete(fields);
    cJSON_Delete(body);
    scheduler_reload();
    if (!j) return http_send_error(req, 404, "Rule not found");
    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static int delete_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    int id = http_uri_last_int(req);
    db_lock();
    store_delete_relay_rule(id);
    db_unlock();
    scheduler_reload();
    return http_send_result(req, true, "Rule deleted");
}

void relay_rules_register_routes(void)
{
    http_server_register("/api/relay-rules", HTTP_GET, get_all_handler, false);
    http_server_register("/api/relay-rules", HTTP_POST, create_handler, false);
    http_server_register("/api/relay-rules/*", HTTP_PUT, update_handler, false);
    http_server_register("/api/relay-rules/*", HTTP_DELETE, delete_handler, false);
}
