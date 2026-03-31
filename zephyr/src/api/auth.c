#include "auth.h"
#include "http_server.h"
#include "services/auth_service.h"
#include "util/json_helpers.h"

#include <zephyr/logging/log.h>
#include "cJSON.h"
#include <string.h>

LOG_MODULE_REGISTER(api_auth, CONFIG_LOG_DEFAULT_LEVEL);

static int login_handler(struct http_request *req)
{
    cJSON *body = http_parse_json_body(req);
    if (!body) return 0;

    const char *username = cJSON_GetStringValue(cJSON_GetObjectItem(body, "username"));
    const char *password = cJSON_GetStringValue(cJSON_GetObjectItem(body, "password"));
    if (!username || !password) {
        cJSON_Delete(body);
        return http_send_error(req, 400, "username and password required");
    }

    char token[65];
    int uid = auth_login(username, password, token);

    cJSON *resp = cJSON_CreateObject();
    if (uid > 0) {
        cJSON_AddBoolToObject(resp, "success", true);
        cJSON_AddStringToObject(resp, "token", token);
        cJSON_AddStringToObject(resp, "username", username);
        cJSON_AddNullToObject(resp, "message");
    } else {
        cJSON_AddBoolToObject(resp, "success", false);
        cJSON_AddNullToObject(resp, "token");
        cJSON_AddNullToObject(resp, "username");
        cJSON_AddStringToObject(resp, "message", "Invalid credentials");
    }
    cJSON_Delete(body);
    int ret = http_send_json(req, uid > 0 ? 200 : 401, resp);
    cJSON_Delete(resp);
    return ret;
}

static int logout_handler(struct http_request *req)
{
    char auth_buf[256];
    const char *auth = http_get_header(req, "Authorization", auth_buf, sizeof(auth_buf));
    if (auth && strncmp(auth, "Bearer ", 7) == 0) {
        auth_logout(auth + 7);
    }
    return http_send_result(req, true, "Logged out");
}

static int validate_handler(struct http_request *req)
{
    int uid = http_authenticate(req);
    if (uid < 0) return 0;

    cJSON *j = cJSON_CreateBool(true);
    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static int change_password_handler(struct http_request *req)
{
    int uid = http_authenticate(req);
    if (uid < 0) return 0;

    cJSON *body = http_parse_json_body(req);
    if (!body) return 0;

    const char *cur = cJSON_GetStringValue(cJSON_GetObjectItem(body, "currentPassword"));
    const char *nw = cJSON_GetStringValue(cJSON_GetObjectItem(body, "newPassword"));
    if (!cur || !nw) {
        cJSON_Delete(body);
        return http_send_error(req, 400, "currentPassword and newPassword required");
    }

    bool ok = auth_change_password(uid, cur, nw);
    cJSON_Delete(body);
    return http_send_result(req, ok, ok ? "Password changed" : "Current password incorrect");
}

void auth_register_routes(void)
{
    http_server_register("/api/auth/login", HTTP_POST, login_handler, false);
    http_server_register("/api/auth/logout", HTTP_POST, logout_handler, false);
    http_server_register("/api/auth/validate", HTTP_GET, validate_handler, false);
    http_server_register("/api/auth/change-password", HTTP_POST, change_password_handler, false);
}
