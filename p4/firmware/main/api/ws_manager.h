#pragma once

#include "esp_http_server.h"
#include <stddef.h>

typedef enum {
    WS_CHANNEL_RELAYS      = 0,
    WS_CHANNEL_VOLTAGE     = 1,
    WS_CHANNEL_PING        = 2,
    WS_CHANNEL_TEMPERATURE = 3,
    WS_CHANNEL_COUNT
} ws_channel_t;

/** Register the HTTP server handle so ws_manager can send frames. */
void ws_manager_set_server(httpd_handle_t server);

/** Track a new WebSocket client connection on a given channel. */
void ws_manager_add_client(ws_channel_t channel, int fd);

/** Remove a disconnected client. */
void ws_manager_remove_client(ws_channel_t channel, int fd);

/** Broadcast a text message to all connected clients on a channel. */
void ws_manager_broadcast(ws_channel_t channel, const char *text, size_t len);

/** Convenience: broadcast a relay JSON object to the relay channel. */
void ws_relays_broadcast_relay_id(int relay_id);
