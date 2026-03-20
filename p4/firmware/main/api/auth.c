#include "auth.h"
#include "services/auth_service.h"
#include "util/json_helpers.h"
#include "esp_log.h"
#include <string.h>

static const char *TAG = "auth_ep";

/* POST /api/auth/login  { "username": "...", "password": "..." } */
static esp_err_t login_handler(httpd_req_t *req)
{
    cJSON *body = http_parse_json_body(req);
    if (!body) return ESP_OK;

    const char *username = cJSON_GetStringValue(cJSON_GetObjectItem(body, "username"));
    const char *password = cJSON_GetStringValue(cJSON_GetObjectItem(body, "password"));
    if (!username || !password) {
        cJSON_Delete(body);
        return http_send_error(req, 400, "username and password required");
    }

    char token[65];
    int uid = auth_login(username, password, token);
    cJSON_Delete(body);

    cJSON *resp = cJSON_CreateObject();
    if (uid > 0) {
        cJSON_AddBoolToObject  (resp, "success",  true);
        cJSON_AddStringToObject(resp, "token",    token);
        cJSON_AddStringToObject(resp, "username", username);
        cJSON_AddNullToObject  (resp, "message");
    } else {
        cJSON_AddBoolToObject  (resp, "success", false);
        cJSON_AddNullToObject  (resp, "token");
        cJSON_AddNullToObject  (resp, "username");
        cJSON_AddStringToObject(resp, "message", "Invalid credentials");
    }
    esp_err_t ret = http_send_json(req, uid > 0 ? 200 : 401, resp);
    cJSON_Delete(resp);
    return ret;
}

/* POST /api/auth/logout */
static esp_err_t logout_handler(httpd_req_t *req)
{
    size_t hdr_len = httpd_req_get_hdr_value_len(req, "Authorization");
    if (hdr_len > 0) {
        char *hdr = malloc(hdr_len + 1);
        if (hdr) {
            httpd_req_get_hdr_value_str(req, "Authorization", hdr, hdr_len + 1);
            if (strncmp(hdr, "Bearer ", 7) == 0) {
                auth_logout(hdr + 7);
            }
            free(hdr);
        }
    }
    return http_send_result(req, true, "Logged out");
}

/* GET /api/auth/validate */
static esp_err_t validate_handler(httpd_req_t *req)
{
    int uid = http_authenticate(req);
    if (uid < 0) return ESP_OK;  /* 401 already sent */

    cJSON *j = cJSON_CreateBool(true);
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

/* POST /api/auth/change-password  { "currentPassword": "...", "newPassword": "..." } */
static esp_err_t change_password_handler(httpd_req_t *req)
{
    int uid = http_authenticate(req);
    if (uid < 0) return ESP_OK;

    cJSON *body = http_parse_json_body(req);
    if (!body) return ESP_OK;

    const char *cur = cJSON_GetStringValue(cJSON_GetObjectItem(body, "currentPassword"));
    const char *nw  = cJSON_GetStringValue(cJSON_GetObjectItem(body, "newPassword"));
    if (!cur || !nw) {
        cJSON_Delete(body);
        return http_send_error(req, 400, "currentPassword and newPassword required");
    }

    bool ok = auth_change_password(uid, cur, nw);
    cJSON_Delete(body);
    return http_send_result(req, ok, ok ? "Password changed" : "Current password incorrect");
}

const httpd_uri_t uri_auth_login = {
    .uri     = "/api/auth/login",
    .method  = HTTP_POST,
    .handler = login_handler,
};
const httpd_uri_t uri_auth_logout = {
    .uri     = "/api/auth/logout",
    .method  = HTTP_POST,
    .handler = logout_handler,
};
const httpd_uri_t uri_auth_validate = {
    .uri     = "/api/auth/validate",
    .method  = HTTP_GET,
    .handler = validate_handler,
};
const httpd_uri_t uri_auth_change_password = {
    .uri     = "/api/auth/change-password",
    .method  = HTTP_POST,
    .handler = change_password_handler,
};
