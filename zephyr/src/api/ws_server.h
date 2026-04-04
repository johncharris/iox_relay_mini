#pragma once

#include <stddef.h>
#include <stdint.h>

/* WebSocket opcodes (same values as RFC 6455 / Zephyr websocket_opcode) */
#define WS_OP_TEXT   0x1
#define WS_OP_BIN    0x2
#define WS_OP_CLOSE  0x8
#define WS_OP_PING   0x9
#define WS_OP_PONG   0xA

/* Read a WebSocket frame. Returns payload length, or -1 on error/close.
 * opcode is written to *opcode_out. */
int ws_recv_frame(int sock, uint8_t *opcode_out, void *buf, size_t max_len);

/* Send a WebSocket text frame. Returns 0 on success, -1 on error. */
int ws_send_text(int sock, const char *text, size_t len);

/* Close and unregister a WebSocket connection. */
void ws_close(int sock);
