#include "ping_watch.h"
#include "ws_manager.h"
#include "services/ping_monitor.h"
#include "util/json_helpers.h"
#include "cJSON.h"
#include "esp_log.h"
#include <stdlib.h>
#include <string.h>

static esp_err_t ping_recent_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    char *limit_str = http_get_query_param(req, "limit");
    int limit = limit_str ? atoi(limit_str) : 50;
    if (limit_str) free(limit_str);
    if (limit <= 0 || limit > PING_RING_SIZE) limit = 50;

    ping_message_t *msgs = malloc(limit * sizeof(ping_message_t));
    if (!msgs) return http_send_error(req, 500, "OOM");

    int count = ping_ring_get_recent(msgs, limit);
    cJSON *arr = cJSON_CreateArray();
    for (int i = 0; i < count; i++) {
        cJSON *j = cJSON_CreateObject();
        cJSON_AddNumberToObject(j, "timestamp",  (double)msgs[i].timestamp_ms);
        cJSON_AddNumberToObject(j, "relayId",    msgs[i].relay_id);
        cJSON_AddBoolToObject  (j, "success",    msgs[i].success);
        cJSON_AddStringToObject(j, "address",    msgs[i].address);
        cJSON_AddStringToObject(j, "message",    msgs[i].message);
        cJSON_AddItemToArray(arr, j);
    }
    free(msgs);

    esp_err_t ret = http_send_json(req, 200, arr);
    cJSON_Delete(arr);
    return ret;
}

static esp_err_t ping_ws_handler(httpd_req_t *req)
{
    if (req->method == HTTP_GET) {
        ws_manager_add_client(WS_CHANNEL_PING, httpd_req_to_sockfd(req));
        return ESP_OK;
    }
    httpd_ws_frame_t frame = {.type = HTTPD_WS_TYPE_TEXT};
    esp_err_t ret = httpd_ws_recv_frame(req, &frame, 0);
    if (ret != ESP_OK)
        ws_manager_remove_client(WS_CHANNEL_PING, httpd_req_to_sockfd(req));
    return ret;
}

const httpd_uri_t uri_ping_recent = { .uri="/api/ping-watch/recent", .method=HTTP_GET,    .handler=ping_recent_handler };
const httpd_uri_t uri_ping_ws     = { .uri="/ws/ping-watch",         .method=HTTP_GET,    .handler=ping_ws_handler, .is_websocket=true };
