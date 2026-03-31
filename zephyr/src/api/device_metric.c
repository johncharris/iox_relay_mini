#include "device_metric.h"
#include "http_server.h"
#include "ws_server.h"
#include "ws_manager.h"

#include <stdint.h>

static int voltage_ws_handler(struct http_request *req)
{
    ws_manager_add_client(WS_CHANNEL_VOLTAGE, req->sock);
    uint8_t buf[256];
    uint8_t opcode;
    while (1) {
        int len = ws_recv_frame(req->sock, &opcode, buf, sizeof(buf));
        if (len < 0 || opcode == WS_OP_CLOSE) break;
    }
    ws_manager_remove_client(WS_CHANNEL_VOLTAGE, req->sock);
    return 0;
}

void device_metric_register_routes(void)
{
    http_server_register("/ws/device-metric", HTTP_GET, voltage_ws_handler, true);
}
