#include "relay_rules.h"
#include "services/scheduler.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"
#include "esp_log.h"
#include <string.h>
#include <stdlib.h>

static const char *TAG = "rules_ep";

/** Convert a store rule object to API JSON (camelCase). */
static cJSON *rule_to_api_json(cJSON *r)
{
    cJSON *j = cJSON_CreateObject();
    cJSON_AddNumberToObject(j, "id",                       cJSON_GetObjectItem(r, "id")->valueint);
    cJSON_AddNumberToObject(j, "relayId",                  cJSON_GetObjectItem(r, "relay_id")->valueint);
    cJSON_AddNumberToObject(j, "action",                   cJSON_GetObjectItem(r, "action")->valueint);
    cJSON_AddNumberToObject(j, "trigger",                  cJSON_GetObjectItem(r, "trigger")->valueint);
    cJSON_AddNumberToObject(j, "hour",                     cJSON_GetObjectItem(r, "hour")->valueint);
    cJSON_AddNumberToObject(j, "minute",                   cJSON_GetObjectItem(r, "minute")->valueint);
    cJSON_AddNumberToObject(j, "weekDay",                  cJSON_GetObjectItem(r, "week_day")->valueint);
    cJSON *dis = cJSON_GetObjectItem(r, "disabled");
    cJSON_AddBoolToObject  (j, "disabled",                 dis ? dis->valueint : 0);

    /* days: may be a cJSON array or null */
    cJSON *days = cJSON_GetObjectItem(r, "days");
    if (days && cJSON_IsArray(days)) {
        cJSON_AddItemToObject(j, "days", cJSON_Duplicate(days, true));
    } else if (days && cJSON_IsString(days)) {
        cJSON *parsed = cJSON_Parse(days->valuestring);
        cJSON_AddItemToObject(j, "days", parsed ? parsed : cJSON_CreateArray());
    } else {
        cJSON_AddNullToObject(j, "days");
    }

    cJSON_AddNumberToObject(j, "pingInequality",           cJSON_GetObjectItem(r, "ping_inequality")->valueint);
    cJSON_AddStringToObject(j, "pingAddress1",  cJSON_GetStringValue(cJSON_GetObjectItem(r, "ping_address1")) ?: "");
    cJSON_AddStringToObject(j, "pingAddress2",  cJSON_GetStringValue(cJSON_GetObjectItem(r, "ping_address2")) ?: "");
    cJSON_AddNumberToObject(j, "pingFrequency",            cJSON_GetObjectItem(r, "ping_frequency")->valueint);
    cJSON_AddNumberToObject(j, "pingFailuresBeforeAction", cJSON_GetObjectItem(r, "ping_failures_before_action")->valueint);
    cJSON_AddNumberToObject(j, "pingWaitAfterActionSeconds", cJSON_GetObjectItem(r, "ping_wait_after_action_sec")->valueint);
    cJSON_AddNumberToObject(j, "retryCount",               cJSON_GetObjectItem(r, "retry_count")->valueint);
    return j;
}

/** Build store-format fields object from API body. */
static cJSON *body_to_store_fields(cJSON *body)
{
    cJSON *f = cJSON_CreateObject();
    cJSON *relay_id = cJSON_GetObjectItem(body, "relayId");
    cJSON_AddNumberToObject(f, "relay_id", relay_id ? (int)relay_id->valuedouble : 0);
    cJSON *action = cJSON_GetObjectItem(body, "action");
    cJSON_AddNumberToObject(f, "action", action ? (int)action->valuedouble : 0);
    cJSON *trigger = cJSON_GetObjectItem(body, "trigger");
    cJSON_AddNumberToObject(f, "trigger", trigger ? (int)trigger->valuedouble : 0);
    cJSON *hour = cJSON_GetObjectItem(body, "hour");
    cJSON_AddNumberToObject(f, "hour", hour ? (int)hour->valuedouble : 0);
    cJSON *minute = cJSON_GetObjectItem(body, "minute");
    cJSON_AddNumberToObject(f, "minute", minute ? (int)minute->valuedouble : 0);
    cJSON *wd = cJSON_GetObjectItem(body, "weekDay");
    cJSON_AddNumberToObject(f, "week_day", wd ? (int)wd->valuedouble : 0);
    cJSON *dis = cJSON_GetObjectItem(body, "disabled");
    cJSON_AddNumberToObject(f, "disabled", cJSON_IsTrue(dis) ? 1 : 0);

    /* Store days as cJSON array */
    cJSON *days = cJSON_GetObjectItem(body, "days");
    if (days && cJSON_IsArray(days)) {
        cJSON_AddItemToObject(f, "days", cJSON_Duplicate(days, true));
    } else {
        cJSON_AddNullToObject(f, "days");
    }

    cJSON *pi = cJSON_GetObjectItem(body, "pingInequality");
    cJSON_AddNumberToObject(f, "ping_inequality", pi ? (int)pi->valuedouble : 0);
    const char *pa1 = cJSON_GetStringValue(cJSON_GetObjectItem(body, "pingAddress1"));
    cJSON_AddStringToObject(f, "ping_address1", pa1 ? pa1 : "");
    const char *pa2 = cJSON_GetStringValue(cJSON_GetObjectItem(body, "pingAddress2"));
    cJSON_AddStringToObject(f, "ping_address2", pa2 ? pa2 : "");
    cJSON *pf = cJSON_GetObjectItem(body, "pingFrequency");
    cJSON_AddNumberToObject(f, "ping_frequency", pf ? (int)pf->valuedouble : 30);
    cJSON *pfb = cJSON_GetObjectItem(body, "pingFailuresBeforeAction");
    cJSON_AddNumberToObject(f, "ping_failures_before_action", pfb ? (int)pfb->valuedouble : 10);
    cJSON *pwa = cJSON_GetObjectItem(body, "pingWaitAfterActionSeconds");
    cJSON_AddNumberToObject(f, "ping_wait_after_action_sec", pwa ? (int)pwa->valuedouble : 60);
    cJSON *rc = cJSON_GetObjectItem(body, "retryCount");
    cJSON_AddNumberToObject(f, "retry_count", rc ? (int)rc->valuedouble : 0);
    return f;
}

static esp_err_t get_all_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    db_lock();
    cJSON *rules = store_get_relay_rules();
    cJSON *arr = cJSON_CreateArray();
    cJSON *item;
    cJSON_ArrayForEach(item, rules)
        cJSON_AddItemToArray(arr, rule_to_api_json(item));
    db_unlock();

    esp_err_t ret = http_send_json(req, 200, arr);
    cJSON_Delete(arr);
    return ret;
}

static esp_err_t create_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    cJSON *body = http_parse_json_body(req);
    if (!body) return ESP_OK;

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
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static esp_err_t update_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    int id = http_uri_last_int(req);
    cJSON *body = http_parse_json_body(req);
    if (!body) return ESP_OK;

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
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static esp_err_t delete_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    int id = http_uri_last_int(req);

    db_lock();
    store_delete_relay_rule(id);
    db_unlock();

    scheduler_reload();
    return http_send_result(req, true, "Rule deleted");
}

const httpd_uri_t uri_rules_get_all = { .uri="/api/relay-rules",    .method=HTTP_GET,    .handler=get_all_handler };
const httpd_uri_t uri_rules_create  = { .uri="/api/relay-rules",    .method=HTTP_POST,   .handler=create_handler  };
const httpd_uri_t uri_rules_update  = { .uri="/api/relay-rules/*",  .method=HTTP_PUT,    .handler=update_handler  };
const httpd_uri_t uri_rules_delete  = { .uri="/api/relay-rules/*",  .method=HTTP_DELETE, .handler=delete_handler  };
