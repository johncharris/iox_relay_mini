/*
 * IOX Net stubs — full implementation will be provided as a library.
 * All endpoints return appropriate stub responses.
 */
#include "iox_net.h"
#include "util/json_helpers.h"

static esp_err_t status_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    cJSON *j = cJSON_CreateObject();
    cJSON_AddStringToObject(j, "hostname",          "");
    cJSON_AddBoolToObject  (j, "isRunning",         false);
    cJSON_AddStringToObject(j, "statusMessage",     "IOX Net library not yet configured");
    cJSON_AddStringToObject(j, "managementUrl",     "https://net.iox.tools");
    cJSON_AddBoolToObject  (j, "needsConfiguration", false);
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static esp_err_t stub_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    return http_send_result(req, false, "IOX Net library pending");
}

const httpd_uri_t uri_iox_net_status  = { .uri="/api/iox-net/status",  .method=HTTP_GET,  .handler=status_handler };
const httpd_uri_t uri_iox_net_start   = { .uri="/api/iox-net/start",   .method=HTTP_POST, .handler=stub_handler   };
const httpd_uri_t uri_iox_net_stop    = { .uri="/api/iox-net/stop",    .method=HTTP_POST, .handler=stub_handler   };
const httpd_uri_t uri_iox_net_disable = { .uri="/api/iox-net/disable", .method=HTTP_POST, .handler=stub_handler   };
const httpd_uri_t uri_iox_net_enable  = { .uri="/api/iox-net/enable",  .method=HTTP_POST, .handler=stub_handler   };
