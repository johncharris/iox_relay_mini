#pragma once

#include "http_server.h"
#include <stddef.h>
#include <stdint.h>

/* WebSocket opcodes */
#define WS_OP_TEXT   0x1
#define WS_OP_BIN    0x2
#define WS_OP_CLOSE  0x8
#define WS_OP_PING   0x9
#define WS_OP_PONG   0xA

/* Perform the WebSocket upgrade handshake on an HTTP request.
 * Returns 0 on success, -1 on failure. */
int ws_upgrade(struct http_request *req);

/* Read a WebSocket frame. Returns payload length, or -1 on error/close.
 * opcode is written to *opcode_out.
 * buf must be at least max_len bytes. */
int ws_recv_frame(int sock, uint8_t *opcode_out, void *buf, size_t max_len);

/* Send a WebSocket text frame. Returns 0 on success, -1 on error. */
int ws_send_text(int sock, const char *text, size_t len);

/* Send a WebSocket close frame and close the socket. */
void ws_send_close(int sock);
