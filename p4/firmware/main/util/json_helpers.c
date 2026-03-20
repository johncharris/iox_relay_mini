#include "json_helpers.h"
#include "services/auth_service.h"
#include "esp_log.h"
#include <stdlib.h>
#include <string.h>
#include <stdio.h>

static const char *TAG = "json_helpers";

char *http_read_body(httpd_req_t *req)
{
    int len = req->content_len;
    if (len <= 0 || len > 32768) return NULL;

    char *buf = malloc(len + 1);
    if (!buf) return NULL;

    int received = 0;
    while (received < len) {
        int r = httpd_req_recv(req, buf + received, len - received);
        if (r <= 0) {
            free(buf);
            return NULL;
        }
        received += r;
    }
    buf[len] = '\0';
    return buf;
}

cJSON *http_parse_json_body(httpd_req_t *req)
{
    char *body = http_read_body(req);
    if (!body) {
        http_send_error(req, 400, "Empty or oversized body");
        return NULL;
    }
    cJSON *json = cJSON_Parse(body);
    free(body);
    if (!json) {
        http_send_error(req, 400, "Invalid JSON");
        return NULL;
    }
    return json;
}

esp_err_t http_send_json(httpd_req_t *req, int status_code, cJSON *json)
{
    httpd_resp_set_type(req, "application/json");

    char status_str[32];
    snprintf(status_str, sizeof(status_str), "%d", status_code);
    /* Map common codes to reason phrases */
    const char *reason = "OK";
    if      (status_code == 400) reason = "Bad Request";
    else if (status_code == 401) reason = "Unauthorized";
    else if (status_code == 403) reason = "Forbidden";
    else if (status_code == 404) reason = "Not Found";
    else if (status_code == 409) reason = "Conflict";
    else if (status_code == 500) reason = "Internal Server Error";

    char status_full[64];
    snprintf(status_full, sizeof(status_full), "%d %s", status_code, reason);
    httpd_resp_set_status(req, status_full);

    /* CORS headers for cross-origin dev access */
    httpd_resp_set_hdr(req, "Access-Control-Allow-Origin", "*");
    httpd_resp_set_hdr(req, "Access-Control-Allow-Headers", "Content-Type, Authorization");
    httpd_resp_set_hdr(req, "Access-Control-Allow-Methods", "GET, POST, PUT, PATCH, DELETE, OPTIONS");

    char *text = cJSON_PrintUnformatted(json);
    esp_err_t ret = httpd_resp_sendstr(req, text ? text : "{}");
    free(text);
    return ret;
}

esp_err_t http_send_error(httpd_req_t *req, int status_code, const char *message)
{
    cJSON *j = cJSON_CreateObject();
    cJSON_AddStringToObject(j, "error", message);
    esp_err_t ret = http_send_json(req, status_code, j);
    cJSON_Delete(j);
    return ret;
}

esp_err_t http_send_result(httpd_req_t *req, bool success, const char *message)
{
    cJSON *j = cJSON_CreateObject();
    cJSON_AddBoolToObject  (j, "success", success);
    cJSON_AddStringToObject(j, "message", message ? message : "");
    esp_err_t ret = http_send_json(req, success ? 200 : 400, j);
    cJSON_Delete(j);
    return ret;
}

int http_authenticate(httpd_req_t *req)
{
    /* Check for token in Authorization: Bearer <token> header */
    size_t hdr_len = httpd_req_get_hdr_value_len(req, "Authorization");
    if (hdr_len == 0) {
        /* Also accept token as query param ?token=xxx (for WebSocket upgrades) */
        char *tok = http_get_query_param(req, "token");
        if (tok) {
            int uid = auth_validate_token(tok);
            free(tok);
            if (uid > 0) return uid;
        }
        http_send_error(req, 401, "Missing authorization");
        return -1;
    }

    char *hdr = malloc(hdr_len + 1);
    if (!hdr) { http_send_error(req, 500, "OOM"); return -1; }
    httpd_req_get_hdr_value_str(req, "Authorization", hdr, hdr_len + 1);

    int uid = -1;
    if (strncmp(hdr, "Bearer ", 7) == 0) {
        uid = auth_validate_token(hdr + 7);
    }
    free(hdr);

    if (uid <= 0) {
        http_send_error(req, 401, "Invalid or expired token");
        return -1;
    }
    return uid;
}

char *http_get_query_param(httpd_req_t *req, const char *key)
{
    size_t query_len = httpd_req_get_url_query_len(req);
    if (query_len == 0) return NULL;

    char *query = malloc(query_len + 1);
    if (!query) return NULL;
    httpd_req_get_url_query_str(req, query, query_len + 1);

    char val[256] = {0};
    esp_err_t ret = httpd_query_key_value(query, key, val, sizeof(val));
    free(query);

    if (ret != ESP_OK) return NULL;
    return strdup(val);
}

int http_uri_last_int(httpd_req_t *req)
{
    const char *uri = req->uri;
    const char *last_slash = strrchr(uri, '/');
    if (!last_slash || *(last_slash + 1) == '\0') return -1;
    return atoi(last_slash + 1);
}
