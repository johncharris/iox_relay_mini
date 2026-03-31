/*
 * JSON request/response helpers — ported from P4 json_helpers.c.
 *
 * Adapted to use struct http_request instead of httpd_req_t.
 */

#include "json_helpers.h"
#include "services/auth_service.h"

#include <zephyr/logging/log.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

LOG_MODULE_REGISTER(json_helpers, CONFIG_LOG_DEFAULT_LEVEL);

char *http_read_body(struct http_request *req)
{
    if (!req->body || req->body_len <= 0) return NULL;
    /* Body is already read by http_server; return a copy */
    char *copy = malloc(req->body_len + 1);
    if (!copy) return NULL;
    memcpy(copy, req->body, req->body_len);
    copy[req->body_len] = '\0';
    return copy;
}

cJSON *http_parse_json_body(struct http_request *req)
{
    if (!req->body || req->body_len <= 0) {
        http_send_error(req, 400, "Empty or oversized body");
        return NULL;
    }
    cJSON *json = cJSON_Parse(req->body);
    if (!json) {
        http_send_error(req, 400, "Invalid JSON");
        return NULL;
    }
    return json;
}

int http_send_json(struct http_request *req, int status_code, cJSON *json)
{
    char *text = cJSON_PrintUnformatted(json);
    const char *body = text ? text : "{}";
    int ret = http_send_response(req, status_code, "application/json",
                                 body, strlen(body));
    free(text);
    return ret;
}

int http_send_error(struct http_request *req, int status_code,
                    const char *message)
{
    cJSON *j = cJSON_CreateObject();
    cJSON_AddStringToObject(j, "error", message);
    int ret = http_send_json(req, status_code, j);
    cJSON_Delete(j);
    return ret;
}

int http_send_result(struct http_request *req, bool success,
                     const char *message)
{
    cJSON *j = cJSON_CreateObject();
    cJSON_AddBoolToObject(j, "success", success);
    cJSON_AddStringToObject(j, "message", message ? message : "");
    int ret = http_send_json(req, success ? 200 : 400, j);
    cJSON_Delete(j);
    return ret;
}

int http_authenticate(struct http_request *req)
{
    /* Check Authorization: Bearer <token> header */
    char auth_buf[256];
    const char *auth = http_get_header(req, "Authorization",
                                        auth_buf, sizeof(auth_buf));
    if (auth && strncmp(auth, "Bearer ", 7) == 0) {
        int uid = auth_validate_token(auth + 7);
        if (uid > 0) return uid;
    }

    /* Also accept ?token=xxx (for WebSocket upgrades) */
    char *tok = http_get_query_param(req, "token");
    if (tok) {
        int uid = auth_validate_token(tok);
        free(tok);
        if (uid > 0) return uid;
    }

    http_send_error(req, 401, "Missing or invalid authorization");
    return -1;
}
