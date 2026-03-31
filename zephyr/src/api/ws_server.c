/*
 * WebSocket upgrade handshake and frame read/write.
 *
 * Implements RFC 6455 server-side:
 *   - SHA-1 accept key computation
 *   - Frame parsing (masked client → server)
 *   - Frame sending (unmasked server → client)
 */

#include "ws_server.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/net/socket.h>

#include <psa/crypto.h>
#include <string.h>
#include <stdlib.h>
#include <stdio.h>

LOG_MODULE_REGISTER(ws_server, CONFIG_LOG_DEFAULT_LEVEL);

/* RFC 6455 magic GUID */
static const char *WS_GUID = "258EAFA5-E914-47DA-95CA-5AB4085D9882";

/* ── Base64 encode (minimal, for SHA-1 output only) ──────────────────────── */

static const char b64_table[] =
    "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

static void base64_encode(const uint8_t *in, size_t in_len,
                           char *out, size_t out_size)
{
    size_t i = 0, o = 0;
    while (i < in_len && o + 4 < out_size) {
        uint32_t val = (uint32_t)in[i++] << 16;
        if (i < in_len) val |= (uint32_t)in[i++] << 8;
        if (i < in_len) val |= in[i++];

        out[o++] = b64_table[(val >> 18) & 0x3F];
        out[o++] = b64_table[(val >> 12) & 0x3F];
        out[o++] = (i > in_len + 1) ? '=' : b64_table[(val >> 6) & 0x3F];
        out[o++] = (i > in_len)     ? '=' : b64_table[val & 0x3F];
    }
    out[o] = '\0';
}

/* ── SHA-1 via PSA Crypto ────────────────────────────────────────────────── */

static int sha1_hash(const uint8_t *data, size_t len,
                     uint8_t out[20])
{
    size_t hash_len;
    psa_status_t ret = psa_hash_compute(PSA_ALG_SHA_1, data, len,
                                        out, 20, &hash_len);
    return (ret == PSA_SUCCESS && hash_len == 20) ? 0 : -1;
}

/* ── WebSocket upgrade ───────────────────────────────────────────────────── */

int ws_upgrade(struct http_request *req)
{
    // Extract Sec-WebSocket-Key header
    char key_buf[64];
    const char *ws_key = http_get_header(req, "Sec-WebSocket-Key",
                                          key_buf, sizeof(key_buf));
    if (!ws_key) {
        LOG_ERR("Missing Sec-WebSocket-Key");
        return -1;
    }

    // Compute accept key: SHA-1(key + GUID) → base64
    char concat[128];
    snprintf(concat, sizeof(concat), "%s%s", ws_key, WS_GUID);

    uint8_t sha1[20];
    if (sha1_hash((const uint8_t *)concat, strlen(concat), sha1) != 0) {
        LOG_ERR("SHA-1 failed");
        return -1;
    }

    char accept[32];
    base64_encode(sha1, 20, accept, sizeof(accept));

    // Send upgrade response
    char response[256];
    int rlen = snprintf(response, sizeof(response),
        "HTTP/1.1 101 Switching Protocols\r\n"
        "Upgrade: websocket\r\n"
        "Connection: Upgrade\r\n"
        "Sec-WebSocket-Accept: %s\r\n"
        "\r\n", accept);

    if (zsock_send(req->sock, response, rlen, 0) < 0) {
        LOG_ERR("Failed to send WS upgrade response");
        return -1;
    }

    LOG_DBG("WebSocket upgraded on fd %d", req->sock);
    return 0;
}

/* ── Frame receive (RFC 6455 §5.2) ───────────────────────────────────────── */

static int recv_exact(int sock, void *buf, size_t len)
{
    size_t total = 0;
    while (total < len) {
        int r = zsock_recv(sock, (uint8_t *)buf + total, len - total, 0);
        if (r <= 0) return -1;
        total += r;
    }
    return 0;
}

int ws_recv_frame(int sock, uint8_t *opcode_out, void *buf, size_t max_len)
{
    uint8_t hdr[2];
    if (recv_exact(sock, hdr, 2) != 0) return -1;

    uint8_t opcode = hdr[0] & 0x0F;
    bool masked = (hdr[1] & 0x80) != 0;
    uint64_t payload_len = hdr[1] & 0x7F;

    if (payload_len == 126) {
        uint8_t ext[2];
        if (recv_exact(sock, ext, 2) != 0) return -1;
        payload_len = ((uint16_t)ext[0] << 8) | ext[1];
    } else if (payload_len == 127) {
        uint8_t ext[8];
        if (recv_exact(sock, ext, 8) != 0) return -1;
        payload_len = 0;
        for (int i = 0; i < 8; i++) {
            payload_len = (payload_len << 8) | ext[i];
        }
    }

    uint8_t mask_key[4] = {0};
    if (masked) {
        if (recv_exact(sock, mask_key, 4) != 0) return -1;
    }

    if (payload_len > max_len) {
        LOG_WRN("WS frame too large: %llu > %zu", payload_len, max_len);
        return -1;
    }

    if (payload_len > 0) {
        if (recv_exact(sock, buf, payload_len) != 0) return -1;
        if (masked) {
            uint8_t *p = (uint8_t *)buf;
            for (uint64_t i = 0; i < payload_len; i++) {
                p[i] ^= mask_key[i & 3];
            }
        }
    }

    *opcode_out = opcode;

    // Handle ping automatically
    if (opcode == WS_OP_PING) {
        // Send pong with same payload
        uint8_t pong_hdr[2] = { 0x80 | WS_OP_PONG, (uint8_t)payload_len };
        zsock_send(sock, pong_hdr, 2, 0);
        if (payload_len > 0) {
            zsock_send(sock, buf, payload_len, 0);
        }
        // Recurse to get next real frame
        return ws_recv_frame(sock, opcode_out, buf, max_len);
    }

    return (int)payload_len;
}

/* ── Frame send (unmasked, server → client) ──────────────────────────────── */

int ws_send_text(int sock, const char *text, size_t len)
{
    uint8_t hdr[10];
    int hdr_len = 0;

    hdr[0] = 0x80 | WS_OP_TEXT; // FIN + TEXT
    if (len < 126) {
        hdr[1] = (uint8_t)len;
        hdr_len = 2;
    } else if (len < 65536) {
        hdr[1] = 126;
        hdr[2] = (uint8_t)(len >> 8);
        hdr[3] = (uint8_t)(len & 0xFF);
        hdr_len = 4;
    } else {
        hdr[1] = 127;
        for (int i = 0; i < 8; i++) {
            hdr[9 - i] = (uint8_t)(len >> (i * 8));
        }
        hdr_len = 10;
    }

    if (zsock_send(sock, hdr, hdr_len, 0) < 0) return -1;
    if (len > 0 && zsock_send(sock, text, len, 0) < 0) return -1;
    return 0;
}

void ws_send_close(int sock)
{
    uint8_t frame[2] = { 0x80 | WS_OP_CLOSE, 0 };
    zsock_send(sock, frame, 2, 0);
}
