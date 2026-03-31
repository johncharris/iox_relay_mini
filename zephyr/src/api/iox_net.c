// IOX Net stubs — all endpoints return stub responses.
#include "iox_net.h"
#include "http_server.h"
#include "util/json_helpers.h"
#include "cJSON.h"

static int status_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    cJSON *j = cJSON_CreateObject();
    cJSON_AddStringToObject(j, "hostname", "");
    cJSON_AddBoolToObject(j, "isRunning", false);
    cJSON_AddStringToObject(j, "statusMessage", "IOX Net library not yet configured");
    cJSON_AddStringToObject(j, "managementUrl", "https://net.iox.tools");
    cJSON_AddBoolToObject(j, "needsConfiguration", false);
    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static int stub_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    return http_send_result(req, false, "IOX Net library pending");
}

void iox_net_register_routes(void)
{
    http_server_register("/api/iox-net/status", HTTP_GET, status_handler, false);
    http_server_register("/api/iox-net/start", HTTP_POST, stub_handler, false);
    http_server_register("/api/iox-net/stop", HTTP_POST, stub_handler, false);
    http_server_register("/api/iox-net/disable", HTTP_POST, stub_handler, false);
    http_server_register("/api/iox-net/enable", HTTP_POST, stub_handler, false);
}
