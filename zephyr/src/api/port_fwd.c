#include "port_fwd.h"
#include "http_server.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"

#include <zephyr/logging/log.h>
#include "cJSON.h"
#include <string.h>
#include <stdlib.h>
#include <stdio.h>

LOG_MODULE_REGISTER(api_port_fwd, CONFIG_LOG_DEFAULT_LEVEL);

static cJSON *pf_to_api_json(cJSON *pf)
{
    cJSON *j = cJSON_CreateObject();
    cJSON_AddNumberToObject(j, "id", cJSON_GetObjectItem(pf, "id")->valueint);
    cJSON_AddStringToObject(j, "name", cJSON_GetStringValue(cJSON_GetObjectItem(pf, "name")) ?: "");
    cJSON *ext_s = cJSON_GetObjectItem(pf, "external_port_start");
    cJSON *ext_e = cJSON_GetObjectItem(pf, "external_port_end");
    cJSON *int_s = cJSON_GetObjectItem(pf, "internal_port_start");
    cJSON *int_e = cJSON_GetObjectItem(pf, "internal_port_end");
    int es = ext_s ? ext_s->valueint : 0;
    int ee = ext_e ? ext_e->valueint : 0;
    int is_ = int_s ? int_s->valueint : 0;
    int ie = int_e ? int_e->valueint : 0;
    cJSON_AddNumberToObject(j, "externalPortStart", es);
    cJSON_AddNumberToObject(j, "externalPortEnd", ee ? ee : es);
    cJSON_AddNumberToObject(j, "internalPortStart", is_);
    cJSON_AddNumberToObject(j, "internalPortEnd", ie ? ie : is_);
    cJSON_AddStringToObject(j, "targetHost", cJSON_GetStringValue(cJSON_GetObjectItem(pf, "target_host")) ?: "");
    cJSON_AddStringToObject(j, "protocol", cJSON_GetStringValue(cJSON_GetObjectItem(pf, "protocol")) ?: "tcp");
    cJSON *enabled = cJSON_GetObjectItem(pf, "is_enabled");
    cJSON_AddBoolToObject(j, "isEnabled", enabled ? enabled->valueint : 0);
    cJSON *desc = cJSON_GetObjectItem(pf, "description");
    (desc && !cJSON_IsNull(desc))
        ? cJSON_AddStringToObject(j, "description", desc->valuestring)
        : cJSON_AddNullToObject(j, "description");
    return j;
}

static cJSON *body_to_store_fields(cJSON *body)
{
    cJSON *f = cJSON_CreateObject();
    cJSON_AddStringToObject(f, "name", cJSON_GetStringValue(cJSON_GetObjectItem(body, "name")) ?: "");
    cJSON *v;
    v = cJSON_GetObjectItem(body, "externalPortStart");
    cJSON_AddNumberToObject(f, "external_port_start", v ? (int)v->valuedouble : 0);
    v = cJSON_GetObjectItem(body, "externalPortEnd");
    cJSON_AddNumberToObject(f, "external_port_end", v ? (int)v->valuedouble : 0);
    v = cJSON_GetObjectItem(body, "internalPortStart");
    cJSON_AddNumberToObject(f, "internal_port_start", v ? (int)v->valuedouble : 0);
    v = cJSON_GetObjectItem(body, "internalPortEnd");
    cJSON_AddNumberToObject(f, "internal_port_end", v ? (int)v->valuedouble : 0);
    cJSON_AddStringToObject(f, "target_host", cJSON_GetStringValue(cJSON_GetObjectItem(body, "targetHost")) ?: "");
    cJSON_AddStringToObject(f, "protocol", cJSON_GetStringValue(cJSON_GetObjectItem(body, "protocol")) ?: "tcp");
    cJSON_AddNumberToObject(f, "is_enabled", cJSON_IsTrue(cJSON_GetObjectItem(body, "isEnabled")) ? 1 : 0);
    const char *desc = cJSON_GetStringValue(cJSON_GetObjectItem(body, "description"));
    desc ? cJSON_AddStringToObject(f, "description", desc)
         : cJSON_AddNullToObject(f, "description");
    return f;
}

static int list_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    db_lock();
    cJSON *pf_list = store_get_port_forwards();
    cJSON *arr = cJSON_CreateArray();
    cJSON *item;
    cJSON_ArrayForEach(item, pf_list)
        cJSON_AddItemToArray(arr, pf_to_api_json(item));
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
    int new_id = store_create_port_forward(fields);
    cJSON *pf = store_find_port_forward(new_id);
    cJSON *j = pf ? pf_to_api_json(pf) : NULL;
    db_unlock();
    cJSON_Delete(fields);
    cJSON_Delete(body);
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
    store_update_port_forward(id, fields);
    cJSON *pf = store_find_port_forward(id);
    cJSON *j = pf ? pf_to_api_json(pf) : NULL;
    db_unlock();
    cJSON_Delete(fields);
    cJSON_Delete(body);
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
    store_delete_port_forward(id);
    db_unlock();
    return http_send_result(req, true, "Rule deleted");
}

// PATCH /api/port-forwarding/:id/toggle
static int toggle_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    int id = -1;
    sscanf(req->uri, "/api/port-forwarding/%d", &id);
    if (id < 0) return http_send_error(req, 400, "Invalid id");

    char expected[48];
    snprintf(expected, sizeof(expected), "/api/port-forwarding/%d/toggle", id);
    if (strcmp(req->uri, expected) != 0)
        return http_send_error(req, 404, "Unknown action");

    cJSON *body = http_parse_json_body(req);
    if (!body) return 0;
    int enabled = cJSON_IsTrue(cJSON_GetObjectItem(body, "enabled")) ? 1 : 0;
    cJSON_Delete(body);

    db_lock();
    store_set_port_forward_enabled(id, enabled);
    cJSON *pf = store_find_port_forward(id);
    cJSON *j = pf ? pf_to_api_json(pf) : NULL;
    db_unlock();

    if (!j) return http_send_error(req, 404, "Rule not found");
    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

void port_fwd_register_routes(void)
{
    http_server_register("/api/port-forwarding", HTTP_GET, list_handler, false);
    http_server_register("/api/port-forwarding", HTTP_POST, create_handler, false);
    http_server_register("/api/port-forwarding/*", HTTP_PUT, update_handler, false);
    http_server_register("/api/port-forwarding/*", HTTP_DELETE, delete_handler, false);
    http_server_register("/api/port-forwarding/*", HTTP_PATCH, toggle_handler, false);
}
