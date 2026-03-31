#include "ping_watch.h"
#include "http_server.h"
#include "ws_server.h"
#include "ws_manager.h"
#include "util/json_helpers.h"
#include "services/ping_monitor.h"

#include "cJSON.h"
#include <stdint.h>

static int ping_recent_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;

    ping_message_t msgs[50];
    int count = ping_ring_get_recent(msgs, 50);

    cJSON *arr = cJSON_CreateArray();
    for (int i = 0; i < count; i++) {
        cJSON *j = cJSON_CreateObject();
        cJSON_AddNumberToObject(j, "timestamp", (double)msgs[i].timestamp_ms);
        cJSON_AddNumberToObject(j, "relayId", msgs[i].relay_id);
        cJSON_AddBoolToObject(j, "success", msgs[i].success);
        cJSON_AddStringToObject(j, "address", msgs[i].address);
        cJSON_AddStringToObject(j, "message", msgs[i].message);
        cJSON_AddItemToArray(arr, j);
    }

    int ret = http_send_json(req, 200, arr);
    cJSON_Delete(arr);
    return ret;
}

static int ping_ws_handler(struct http_request *req)
{
    ws_manager_add_client(WS_CHANNEL_PING, req->sock);
    uint8_t buf[256];
    uint8_t opcode;
    while (1) {
        int len = ws_recv_frame(req->sock, &opcode, buf, sizeof(buf));
        if (len < 0 || opcode == WS_OP_CLOSE) break;
    }
    ws_manager_remove_client(WS_CHANNEL_PING, req->sock);
    return 0;
}

void ping_watch_register_routes(void)
{
    http_server_register("/api/ping-watch/recent", HTTP_GET, ping_recent_handler, false);
    http_server_register("/ws/ping-watch", HTTP_GET, ping_ws_handler, true);
}
