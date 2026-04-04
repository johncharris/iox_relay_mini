/*
 * WebSocket frame I/O — wraps Zephyr's websocket API.
 *
 * After the HTTP server completes the WS upgrade and hands us a
 * websocket socket descriptor, we use websocket_send_msg() and
 * websocket_recv_msg() for framing.
 *
 * NOTE: We forward-declare the Zephyr websocket functions instead of
 * including <zephyr/net/websocket.h> to avoid a name conflict between
 * Zephyr's struct http_request (from client.h) and our own.
 */

#include "ws_server.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>

#include <string.h>
#include <stdbool.h>

LOG_MODULE_REGISTER(ws_server, CONFIG_LOG_DEFAULT_LEVEL);

/* ── Zephyr websocket API (forward-declared to avoid header conflict) ────── */

enum websocket_opcode_fwd {
    WS_OPCODE_DATA_TEXT   = 0x01,
    WS_OPCODE_DATA_BINARY = 0x02,
    WS_OPCODE_CLOSE       = 0x08,
};

#define WS_FLAG_FINAL  0x00000001
#define WS_FLAG_TEXT    0x00000002
#define WS_FLAG_BINARY  0x00000004
#define WS_FLAG_CLOSE   0x00000008
#define WS_FLAG_PING    0x00000010
#define WS_FLAG_PONG    0x00000020

extern int websocket_send_msg(int ws_sock, const uint8_t *payload,
                              size_t payload_len, int opcode,
                              bool mask, bool final, int32_t timeout);
extern int websocket_recv_msg(int ws_sock, uint8_t *buf, size_t buf_len,
                              uint32_t *message_type, uint64_t *remaining,
                              int32_t timeout);
extern int websocket_disconnect(int ws_sock);

/* ── Frame receive ───────────────────────────────────────────────────────── */

int ws_recv_frame(int sock, uint8_t *opcode_out, void *buf, size_t max_len)
{
    uint32_t msg_type = 0;
    uint64_t remaining = 0;

    int ret = websocket_recv_msg(sock, buf, max_len,
                                  &msg_type, &remaining, SYS_FOREVER_MS);
    if (ret < 0) {
        return -1;
    }

    // Map Zephyr message flags to opcodes
    if (msg_type & WS_FLAG_CLOSE) {
        *opcode_out = WS_OP_CLOSE;
    } else if (msg_type & WS_FLAG_PING) {
        *opcode_out = WS_OP_PING;
    } else if (msg_type & WS_FLAG_PONG) {
        *opcode_out = WS_OP_PONG;
    } else if (msg_type & WS_FLAG_BINARY) {
        *opcode_out = WS_OP_BIN;
    } else {
        *opcode_out = WS_OP_TEXT;
    }

    return ret;
}

/* ── Frame send ──────────────────────────────────────────────────────────── */

int ws_send_text(int sock, const char *text, size_t len)
{
    int ret = websocket_send_msg(sock, (const uint8_t *)text, len,
                                  WS_OPCODE_DATA_TEXT,
                                  false,   // mask (server->client: no mask)
                                  true,    // final frame
                                  K_SECONDS(5).ticks);
    return (ret < 0) ? -1 : 0;
}

/* ── Close ───────────────────────────────────────────────────────────────── */

void ws_close(int sock)
{
    websocket_disconnect(sock);
}
