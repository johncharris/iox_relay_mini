/*
 * HTTP server bridge — adapts Zephyr's native HTTP server to the
 * application's internal route-table / handler API.
 *
 * Architecture:
 *   - HTTP_SERVICE_DEFINE on port 80 with a dynamic fallback for static files
 *   - /api/*  dynamic resource  -> internal route dispatch
 *   - /ws/*   websocket resources -> spawned handler threads
 *   - Fallback (static files + SPA + captive portal)
 */

#include "http_server.h"
#include "ws_server.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/net/http/server.h>
#include <zephyr/net/http/service.h>

#include <string.h>
#include <strings.h>
#include <stdlib.h>
#include <stdio.h>

LOG_MODULE_REGISTER(http_server, CONFIG_LOG_DEFAULT_LEVEL);

/* ── WS handler slots (populated by http_server_register) ────────────────── */

http_handler_t s_ws_handler_relays;
http_handler_t s_ws_handler_device_metric;
http_handler_t s_ws_handler_ping;
http_handler_t s_ws_handler_temperature;

/* ── Route table ─────────────────────────────────────────────────────────── */

static struct http_route s_routes[HTTP_MAX_ROUTES];
static int s_route_count;

int http_server_register(const char *pattern, int method,
                         http_handler_t handler, bool websocket)
{
    if (s_route_count >= HTTP_MAX_ROUTES) {
        LOG_ERR("Route table full (max %d)", HTTP_MAX_ROUTES);
        return -1;
    }
    struct http_route *r = &s_routes[s_route_count++];
    r->pattern   = pattern;
    r->method    = method;
    r->handler   = handler;
    r->websocket = websocket;

    // Track WS handlers for the Zephyr WS setup callback
    if (websocket) {
        if (strcmp(pattern, "/ws/relays") == 0) s_ws_handler_relays = handler;
        else if (strcmp(pattern, "/ws/device-metric") == 0) s_ws_handler_device_metric = handler;
        else if (strcmp(pattern, "/ws/ping-watch") == 0) s_ws_handler_ping = handler;
        else if (strcmp(pattern, "/ws/temperature") == 0) s_ws_handler_temperature = handler;
    }

    return 0;
}

/* ── URI matching (same logic as original) ───────────────────────────────── */

static bool uri_match(const char *pattern, const char *uri)
{
    size_t plen = strlen(pattern);

    // Trailing wildcard
    if (plen >= 2 && pattern[plen - 1] == '*') {
        size_t prefix_len = plen - 1;
        return strncmp(pattern, uri, prefix_len) == 0;
    }

    return strcmp(pattern, uri) == 0;
}

static struct http_route *find_route(int method, const char *uri)
{
    struct http_route *best = NULL;
    size_t best_len = 0;

    for (int i = 0; i < s_route_count; i++) {
        struct http_route *r = &s_routes[i];
        if (r->method != method) continue;
        if (r->websocket) continue;  // WS handled by Zephyr resources
        if (!uri_match(r->pattern, uri)) continue;

        size_t plen = strlen(r->pattern);
        if (plen > best_len) {
            best = r;
            best_len = plen;
        }
    }
    return best;
}

/* ── Captured header registration ────────────────────────────────────────── */

HTTP_SERVER_REGISTER_HEADER_CAPTURE(hdr_authorization, "Authorization");

/* ── Status code mapping ─────────────────────────────────────────────────── */

static enum http_status int_to_status(int code)
{
    // The enum values match the integer codes directly
    return (enum http_status)code;
}

/* ── CORS headers (added to every API response) ──────────────────────────── */

static const struct http_header s_cors_hdrs[] = {
    { .name = "Access-Control-Allow-Origin",  .value = "*" },
    { .name = "Access-Control-Allow-Methods", .value = "GET, POST, PUT, PATCH, DELETE, OPTIONS" },
    { .name = "Access-Control-Allow-Headers", .value = "Content-Type, Authorization" },
    { .name = "Access-Control-Max-Age",       .value = "86400" },
};
#define CORS_HDR_COUNT 4

/* ── Per-request state (protected by holder — one client at a time) ────── */

static struct {
    char *body;
    int   body_len;
    int   body_cap;
    char *resp_alloc;  // tracks response allocation for freeing
    struct http_header resp_hdrs[8];  // must outlive callback return
    int resp_hdr_count;
} s_api;

static void api_state_reset(void)
{
    free(s_api.body);
    free(s_api.resp_alloc);
    memset(&s_api, 0, sizeof(s_api));
}

static void api_body_append(const uint8_t *data, size_t len)
{
    if (len == 0) return;
    int needed = s_api.body_len + (int)len;
    if (needed > s_api.body_cap) {
        int new_cap = needed + 256;
        if (new_cap > 32768) new_cap = 32768;
        char *nb = realloc(s_api.body, new_cap + 1);
        if (!nb) { LOG_ERR("OOM accumulating body"); return; }
        s_api.body = nb;
        s_api.body_cap = new_cap;
    }
    memcpy(s_api.body + s_api.body_len, data, len);
    s_api.body_len += (int)len;
    s_api.body[s_api.body_len] = '\0';
}

/* ── Response helpers ────────────────────────────────────────────────────── */

int http_send_response(struct http_request *req, int status_code,
                       const char *content_type,
                       const char *body, size_t body_len)
{
    if (!req->_resp_ctx) {
        LOG_WRN("http_send_response called without response context");
        return -1;
    }

    // Free any previous allocation
    free(req->_resp_body_alloc);
    req->_resp_body_alloc = NULL;

    // Copy body so caller can free immediately after this returns
    if (body && body_len > 0) {
        req->_resp_body_alloc = malloc(body_len);
        if (!req->_resp_body_alloc) {
            LOG_ERR("OOM allocating %zu byte response", body_len);
            return -1;
        }
        memcpy(req->_resp_body_alloc, body, body_len);
    }

    // Build response header array in static storage (survives callback return)
    int h = 0;
    for (int i = 0; i < CORS_HDR_COUNT && h < 7; i++) {
        s_api.resp_hdrs[h++] = s_cors_hdrs[i];
    }
    if (content_type && h < 8) {
        s_api.resp_hdrs[h].name  = "Content-Type";
        s_api.resp_hdrs[h].value = content_type;
        h++;
    }
    s_api.resp_hdr_count = h;

    req->_resp_ctx->status       = int_to_status(status_code);
    req->_resp_ctx->headers      = s_api.resp_hdrs;
    req->_resp_ctx->header_count = h;
    req->_resp_ctx->body         = (const uint8_t *)req->_resp_body_alloc;
    req->_resp_ctx->body_len     = body_len;
    req->_resp_ctx->final_chunk  = true;

    return 0;
}

int http_send_status(struct http_request *req, int status_code)
{
    if (!req->_resp_ctx) return -1;

    int h = 0;
    for (int i = 0; i < CORS_HDR_COUNT && h < 7; i++) {
        s_api.resp_hdrs[h++] = s_cors_hdrs[i];
    }
    s_api.resp_hdr_count = h;

    req->_resp_ctx->status       = int_to_status(status_code);
    req->_resp_ctx->headers      = s_api.resp_hdrs;
    req->_resp_ctx->header_count = h;
    req->_resp_ctx->body         = NULL;
    req->_resp_ctx->body_len     = 0;
    req->_resp_ctx->final_chunk  = true;

    return 0;
}

/* ── Header helpers ──────────────────────────────────────────────────────── */

const char *http_get_header(struct http_request *req, const char *name,
                            char *buf, size_t buf_len)
{
    size_t name_len = strlen(name);
    const char *p = req->headers;

    while (*p) {
        if (strncasecmp(p, name, name_len) == 0 && p[name_len] == ':') {
            const char *val = p + name_len + 1;
            while (*val == ' ') val++;
            const char *end = strstr(val, "\r\n");
            if (!end) end = val + strlen(val);
            size_t vlen = end - val;
            if (vlen >= buf_len) vlen = buf_len - 1;
            memcpy(buf, val, vlen);
            buf[vlen] = '\0';
            return buf;
        }
        const char *next = strstr(p, "\r\n");
        if (!next) break;
        p = next + 2;
    }
    return NULL;
}

char *http_get_query_param(struct http_request *req, const char *key)
{
    if (!req->query[0]) return NULL;

    size_t key_len = strlen(key);
    const char *p = req->query;

    while (*p) {
        if (strncmp(p, key, key_len) == 0 && p[key_len] == '=') {
            const char *val = p + key_len + 1;
            const char *end = strchr(val, '&');
            size_t vlen = end ? (size_t)(end - val) : strlen(val);
            char *result = malloc(vlen + 1);
            if (!result) return NULL;
            memcpy(result, val, vlen);
            result[vlen] = '\0';
            return result;
        }
        const char *amp = strchr(p, '&');
        if (!amp) break;
        p = amp + 1;
    }
    return NULL;
}

int http_uri_last_int(struct http_request *req)
{
    const char *last_slash = strrchr(req->uri, '/');
    if (!last_slash || *(last_slash + 1) == '\0') return -1;
    return atoi(last_slash + 1);
}

/* ── API dispatch bridge ─────────────────────────────────────────────────── */

static int api_dynamic_cb(struct http_client_ctx *client,
                          enum http_transaction_status status,
                          const struct http_request_ctx *request_ctx,
                          struct http_response_ctx *response_ctx,
                          void *user_data)
{
    // Terminal: clean up
    if (status == HTTP_SERVER_TRANSACTION_ABORTED ||
        status == HTTP_SERVER_TRANSACTION_COMPLETE) {
        api_state_reset();
        return 0;
    }

    // Accumulate body for methods that carry a body
    if (client->method != HTTP_GET && client->method != HTTP_DELETE &&
        client->method != HTTP_OPTIONS) {
        if (request_ctx->data && request_ctx->data_len > 0) {
            api_body_append(request_ctx->data, request_ctx->data_len);
        }
    }

    if (status == HTTP_SERVER_REQUEST_DATA_MORE) {
        return 0;  // Wait for more data
    }

    // ── DATA_FINAL: dispatch to handler ──

    // Parse URL from client->url_buffer
    char uri[256] = {0};
    char query[256] = {0};
    const char *url = (const char *)client->url_buffer;
    const char *qmark = strchr(url, '?');
    if (qmark) {
        size_t path_len = qmark - url;
        if (path_len >= sizeof(uri)) path_len = sizeof(uri) - 1;
        memcpy(uri, url, path_len);
        strncpy(query, qmark + 1, sizeof(query) - 1);
    } else {
        strncpy(uri, url, sizeof(uri) - 1);
    }

    LOG_INF("%s %s", http_method_str(client->method), uri);

    // CORS preflight: respond immediately
    if (client->method == HTTP_OPTIONS) {
        static struct http_header opts_hdrs[CORS_HDR_COUNT];
        for (int i = 0; i < CORS_HDR_COUNT; i++) {
            opts_hdrs[i] = s_cors_hdrs[i];
        }
        response_ctx->status       = HTTP_204_NO_CONTENT;
        response_ctx->headers      = opts_hdrs;
        response_ctx->header_count = CORS_HDR_COUNT;
        response_ctx->body         = NULL;
        response_ctx->body_len     = 0;
        response_ctx->final_chunk  = true;
        return 0;
    }

    // Find matching route
    struct http_route *route = find_route(client->method, uri);
    if (!route) {
        static const char err404[] = "{\"error\":\"Not found\"}";
        response_ctx->status       = HTTP_404_NOT_FOUND;
        response_ctx->body         = (const uint8_t *)err404;
        response_ctx->body_len     = sizeof(err404) - 1;
        response_ctx->final_chunk  = true;
        return 0;
    }

    // Build http_request for the handler
    struct http_request req;
    memset(&req, 0, sizeof(req));
    req.method    = client->method;
    req.body      = s_api.body;
    req.body_len  = s_api.body_len;
    req._resp_ctx = response_ctx;
    strncpy(req.uri, uri, sizeof(req.uri) - 1);
    strncpy(req.query, query, sizeof(req.query) - 1);

    // Reconstruct headers string from captured headers + content-length
    int offset = 0;
    if (client->content_len > 0) {
        offset += snprintf(req.headers + offset,
                           sizeof(req.headers) - offset,
                           "Content-Length: %zu\r\n", client->content_len);
    }
    for (size_t i = 0; i < request_ctx->header_count; i++) {
        offset += snprintf(req.headers + offset,
                           sizeof(req.headers) - offset,
                           "%s: %s\r\n",
                           request_ctx->headers[i].name,
                           request_ctx->headers[i].value);
    }

    // Dispatch
    route->handler(&req);

    // Track response allocation for cleanup on COMPLETE
    s_api.resp_alloc = req._resp_body_alloc;

    // If handler didn't set a response, send 500
    if (!response_ctx->final_chunk && response_ctx->body_len == 0 &&
        response_ctx->status == 0) {
        response_ctx->status      = HTTP_500_INTERNAL_SERVER_ERROR;
        response_ctx->final_chunk = true;
    }

    return 0;
}

/* ── WebSocket thread pool ───────────────────────────────────────────────── */

#define WS_THREAD_STACK_SIZE 8192
#define MAX_WS_THREADS       4

struct ws_thread_ctx {
    struct http_request req;
    http_handler_t      handler;
    struct k_thread     thread;
    volatile bool       busy;
};

static K_THREAD_STACK_ARRAY_DEFINE(ws_stacks, MAX_WS_THREADS, WS_THREAD_STACK_SIZE);
static struct ws_thread_ctx ws_ctx[MAX_WS_THREADS];

static void ws_thread_entry(void *p1, void *p2, void *p3)
{
    ARG_UNUSED(p2); ARG_UNUSED(p3);
    struct ws_thread_ctx *ctx = (struct ws_thread_ctx *)p1;

    LOG_INF("WS thread started for %s (sock %d)", ctx->req.uri, ctx->req.sock);
    ctx->handler(&ctx->req);

    ws_close(ctx->req.sock);
    ctx->busy = false;
    LOG_INF("WS thread ended (sock %d)", ctx->req.sock);
}

/* ── Shared WS setup callback ────────────────────────────────────────────── */

static int ws_setup_cb(int ws_socket, struct http_request_ctx *request_ctx,
                       void *user_data)
{
    http_handler_t *handler_ptr = (http_handler_t *)user_data;
    http_handler_t handler = handler_ptr ? *handler_ptr : NULL;
    if (!handler) {
        LOG_ERR("WS setup: no handler registered");
        return -1;
    }

    // Determine URI from handler pointer
    const char *uri = "unknown";
    if (handler_ptr == &s_ws_handler_relays)        uri = "/ws/relays";
    else if (handler_ptr == &s_ws_handler_device_metric) uri = "/ws/device-metric";
    else if (handler_ptr == &s_ws_handler_ping)     uri = "/ws/ping-watch";
    else if (handler_ptr == &s_ws_handler_temperature)   uri = "/ws/temperature";

    // Extract query string from request_ctx->data (e.g. "?token=abc")
    char query[256] = {0};
    if (request_ctx->data && request_ctx->data_len > 0) {
        const char *p = (const char *)request_ctx->data;
        size_t len = request_ctx->data_len;
        if (p[0] == '?') { p++; len--; }
        if (len >= sizeof(query)) len = sizeof(query) - 1;
        memcpy(query, p, len);
    }

    LOG_INF("WS upgrade: %s (sock %d)", uri, ws_socket);

    // Find a free thread slot
    int slot = -1;
    for (int i = 0; i < MAX_WS_THREADS; i++) {
        if (!ws_ctx[i].busy) { slot = i; break; }
    }
    if (slot < 0) {
        LOG_WRN("No free WS thread slots, rejecting %s", uri);
        return -1;
    }

    struct ws_thread_ctx *ctx = &ws_ctx[slot];
    memset(&ctx->req, 0, sizeof(ctx->req));
    ctx->req.sock = ws_socket;
    ctx->req.is_websocket = true;
    ctx->req.method = HTTP_GET;
    strncpy(ctx->req.uri, uri, sizeof(ctx->req.uri) - 1);
    strncpy(ctx->req.query, query, sizeof(ctx->req.query) - 1);
    ctx->handler = handler;
    ctx->busy = true;

    k_thread_create(&ctx->thread, ws_stacks[slot],
                    WS_THREAD_STACK_SIZE, ws_thread_entry,
                    ctx, NULL, NULL, 5, 0, K_NO_WAIT);

    return 0;  // Accept connection — handler thread takes ownership
}

/* ── Zephyr HTTP service & resource definitions ──────────────────────────── */

// Fallback resource (static files) — defined in static_files.c
extern struct http_resource_detail_dynamic static_files_fallback_detail;

static uint16_t s_http_port = 80;

HTTP_SERVICE_DEFINE(iox_http, NULL, &s_http_port,
                    CONFIG_HTTP_SERVER_MAX_CLIENTS,
                    CONFIG_HTTP_SERVER_MAX_CLIENTS, NULL,
                    (struct http_resource_detail *)&static_files_fallback_detail,
                    NULL);

// API catch-all: matches /api/* via wildcard
static struct http_resource_detail_dynamic api_detail = {
    .common = {
        .type = HTTP_RESOURCE_TYPE_DYNAMIC,
        .bitmask_of_supported_http_methods =
            BIT(HTTP_GET) | BIT(HTTP_POST) | BIT(HTTP_PUT) |
            BIT(HTTP_PATCH) | BIT(HTTP_DELETE) | BIT(HTTP_OPTIONS),
    },
    .cb = api_dynamic_cb,
    .user_data = NULL,
};
HTTP_RESOURCE_DEFINE(res_api, iox_http, "/api/*", &api_detail);

// WebSocket resources — one per endpoint
static uint8_t ws_buf_relays[512];
static struct http_resource_detail_websocket ws_detail_relays = {
    .common = {
        .type = HTTP_RESOURCE_TYPE_WEBSOCKET,
        .bitmask_of_supported_http_methods = BIT(HTTP_GET),
    },
    .cb = ws_setup_cb,
    .data_buffer = ws_buf_relays,
    .data_buffer_len = sizeof(ws_buf_relays),
    .user_data = &s_ws_handler_relays,
};
HTTP_RESOURCE_DEFINE(res_ws_relays, iox_http, "/ws/relays", &ws_detail_relays);

static uint8_t ws_buf_device_metric[512];
static struct http_resource_detail_websocket ws_detail_device_metric = {
    .common = {
        .type = HTTP_RESOURCE_TYPE_WEBSOCKET,
        .bitmask_of_supported_http_methods = BIT(HTTP_GET),
    },
    .cb = ws_setup_cb,
    .data_buffer = ws_buf_device_metric,
    .data_buffer_len = sizeof(ws_buf_device_metric),
    .user_data = &s_ws_handler_device_metric,
};
HTTP_RESOURCE_DEFINE(res_ws_metric, iox_http,
                     "/ws/device-metric", &ws_detail_device_metric);

static uint8_t ws_buf_ping[512];
static struct http_resource_detail_websocket ws_detail_ping = {
    .common = {
        .type = HTTP_RESOURCE_TYPE_WEBSOCKET,
        .bitmask_of_supported_http_methods = BIT(HTTP_GET),
    },
    .cb = ws_setup_cb,
    .data_buffer = ws_buf_ping,
    .data_buffer_len = sizeof(ws_buf_ping),
    .user_data = &s_ws_handler_ping,
};
HTTP_RESOURCE_DEFINE(res_ws_ping, iox_http, "/ws/ping-watch", &ws_detail_ping);

static uint8_t ws_buf_temp[512];
static struct http_resource_detail_websocket ws_detail_temp = {
    .common = {
        .type = HTTP_RESOURCE_TYPE_WEBSOCKET,
        .bitmask_of_supported_http_methods = BIT(HTTP_GET),
    },
    .cb = ws_setup_cb,
    .data_buffer = ws_buf_temp,
    .data_buffer_len = sizeof(ws_buf_temp),
    .user_data = &s_ws_handler_temperature,
};
HTTP_RESOURCE_DEFINE(res_ws_temp, iox_http, "/ws/temperature", &ws_detail_temp);
