#include "port_fwd.h"
#include "services/port_fwd_service.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"
#include "esp_log.h"
#include <string.h>
#include <stdlib.h>

static cJSON *pf_to_api_json(cJSON *pf)
{
    cJSON *j = cJSON_CreateObject();
    cJSON_AddNumberToObject(j, "id",   cJSON_GetObjectItem(pf, "id")->valueint);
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
    cJSON_AddNumberToObject(j, "externalPortEnd",   ee ? ee : es);
    cJSON_AddNumberToObject(j, "internalPortStart", is_);
    cJSON_AddNumberToObject(j, "internalPortEnd",   ie ? ie : is_);
    cJSON_AddStringToObject(j, "targetHost",  cJSON_GetStringValue(cJSON_GetObjectItem(pf, "target_host")) ?: "");
    cJSON_AddStringToObject(j, "protocol",    cJSON_GetStringValue(cJSON_GetObjectItem(pf, "protocol")) ?: "tcp");
    cJSON *enabled = cJSON_GetObjectItem(pf, "is_enabled");
    cJSON_AddBoolToObject  (j, "isEnabled",   enabled ? enabled->valueint : 0);
    cJSON *desc = cJSON_GetObjectItem(pf, "description");
    (desc && !cJSON_IsNull(desc))
        ? cJSON_AddStringToObject(j, "description", desc->valuestring)
        : cJSON_AddNullToObject(j, "description");
    return j;
}

static cJSON *body_to_store_fields(cJSON *body)
{
#define GETS(k) cJSON_GetStringValue(cJSON_GetObjectItem(body,k)) ?: ""
#define GETN(k) ({ cJSON *_i=cJSON_GetObjectItem(body,k); _i?(int)_i->valuedouble:0; })
#define GETB(k) cJSON_IsTrue(cJSON_GetObjectItem(body,k))?1:0
    cJSON *f = cJSON_CreateObject();
    cJSON_AddStringToObject(f, "name",     GETS("name"));
    cJSON_AddNumberToObject(f, "external_port_start", GETN("externalPortStart"));
    cJSON_AddNumberToObject(f, "external_port_end",   GETN("externalPortEnd"));
    cJSON_AddNumberToObject(f, "internal_port_start", GETN("internalPortStart"));
    cJSON_AddNumberToObject(f, "internal_port_end",   GETN("internalPortEnd"));
    cJSON_AddStringToObject(f, "target_host",  GETS("targetHost"));
    cJSON_AddStringToObject(f, "protocol",     GETS("protocol"));
    cJSON_AddNumberToObject(f, "is_enabled",   GETB("isEnabled"));
    const char *desc = cJSON_GetStringValue(cJSON_GetObjectItem(body, "description"));
    desc ? cJSON_AddStringToObject(f, "description", desc)
         : cJSON_AddNullToObject(f, "description");
#undef GETS
#undef GETN
#undef GETB
    return f;
}

static esp_err_t list_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    db_lock();
    cJSON *pf_list = store_get_port_forwards();
    cJSON *arr = cJSON_CreateArray();
    cJSON *item;
    cJSON_ArrayForEach(item, pf_list)
        cJSON_AddItemToArray(arr, pf_to_api_json(item));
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
    int new_id = store_create_port_forward(fields);
    cJSON *pf = store_find_port_forward(new_id);
    cJSON *j = pf ? pf_to_api_json(pf) : NULL;
    db_unlock();

    cJSON_Delete(fields);
    cJSON_Delete(body);
    port_fwd_service_reload_all();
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
    store_update_port_forward(id, fields);
    cJSON *pf = store_find_port_forward(id);
    cJSON *j = pf ? pf_to_api_json(pf) : NULL;
    db_unlock();

    cJSON_Delete(fields);
    cJSON_Delete(body);
    port_fwd_service_reload_all();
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
    store_delete_port_forward(id);
    db_unlock();
    port_fwd_service_reload_all();
    return http_send_result(req, true, "Rule deleted");
}

// PATCH /api/port-forwarding/:id/toggle — wildcard only works at end,
// so we use /api/port-forwarding/ with wildcard and check for /toggle suffix.
static esp_err_t patch_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    /* Expect /api/port-forwarding/<id>/toggle */
    int id = -1;
    sscanf(req->uri, "/api/port-forwarding/%d", &id);
    if (id < 0) return http_send_error(req, 400, "Invalid id");

    /* Verify the suffix is /toggle */
    char prefix[48];
    snprintf(prefix, sizeof(prefix), "/api/port-forwarding/%d/toggle", id);
    if (strcmp(req->uri, prefix) != 0) {
        return http_send_error(req, 404, "Unknown action");
    }

    cJSON *body = http_parse_json_body(req);
    if (!body) return ESP_OK;
    cJSON *en = cJSON_GetObjectItem(body, "enabled");
    int enabled = en ? (cJSON_IsTrue(en) ? 1 : 0) : 0;
    cJSON_Delete(body);

    db_lock();
    store_set_port_forward_enabled(id, enabled);
    cJSON *pf = store_find_port_forward(id);
    cJSON *j = pf ? pf_to_api_json(pf) : NULL;
    db_unlock();

    port_fwd_service_reload_all();
    if (!j) return http_send_error(req, 404, "Rule not found");
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

const httpd_uri_t uri_port_fwd_list   = { .uri="/api/port-forwarding",   .method=HTTP_GET,    .handler=list_handler   };
const httpd_uri_t uri_port_fwd_create = { .uri="/api/port-forwarding",   .method=HTTP_POST,   .handler=create_handler };
const httpd_uri_t uri_port_fwd_update = { .uri="/api/port-forwarding/*", .method=HTTP_PUT,    .handler=update_handler };
const httpd_uri_t uri_port_fwd_delete = { .uri="/api/port-forwarding/*", .method=HTTP_DELETE, .handler=delete_handler };
const httpd_uri_t uri_port_fwd_toggle = { .uri="/api/port-forwarding/*", .method=HTTP_PATCH,  .handler=patch_handler  };
