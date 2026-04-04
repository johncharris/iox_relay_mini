#pragma once

#include <stdbool.h>
#include <stddef.h>

/*
 * HTTP methods — provided by Zephyr's enum http_method:
 *   HTTP_GET, HTTP_POST, HTTP_PUT, HTTP_PATCH, HTTP_DELETE, HTTP_OPTIONS
 * (from <zephyr/net/http/method.h> included transitively)
 */
#include <zephyr/net/http/server.h>
#include <zephyr/net/http/service.h>

/* ── Request / Response ──────────────────────────────────────────────────── */

struct http_request {
    int    sock;                  /* WS socket fd (not used for plain HTTP) */
    int    method;                /* enum http_method value */
    char   uri[256];              /* request URI (path only, no query) */
    char   query[256];            /* query string (after '?') */
    char  *body;                  /* allocated request body (NULL if none) */
    int    body_len;
    char   headers[2048];         /* reconstructed "Name: value\r\n" for header lookup */
    bool   is_websocket;          /* set for WebSocket connections */
    bool   keep_alive;

    /* Bridge internals — set by Zephyr callback, used by response helpers */
    struct http_response_ctx *_resp_ctx;
    char  *_resp_body_alloc;      /* malloc'd response body copy */
};

typedef int (*http_handler_t)(struct http_request *req);

/* ── Route registration ──────────────────────────────────────────────────── */

#define HTTP_MAX_ROUTES 64

struct http_route {
    const char     *pattern;      /* URI pattern (exact or trailing wildcard) */
    int             method;
    http_handler_t  handler;
    bool            websocket;    /* if true, this is a WebSocket handler */
};

/* Register a route for internal dispatch. Returns 0 on success, -1 if full. */
int http_server_register(const char *pattern, int method,
                         http_handler_t handler, bool websocket);

/*
 * Server lifecycle is managed by Zephyr's http_server_start() / http_server_stop()
 * from <zephyr/net/http/server.h>.  Do NOT re-declare them here.
 */

/* ── Response helpers ────────────────────────────────────────────────────── */

/* Send a complete HTTP response with body. Body is copied internally. */
int http_send_response(struct http_request *req, int status_code,
                       const char *content_type,
                       const char *body, size_t body_len);

/* Send a response with no body (e.g. 204). */
int http_send_status(struct http_request *req, int status_code);

/* ── Header helpers ──────────────────────────────────────────────────────── */

/* Get a header value. Copies into buf, returns buf. NULL if not found. */
const char *http_get_header(struct http_request *req, const char *name,
                            char *buf, size_t buf_len);

/* Get a query parameter value. Caller must free() the result. */
char *http_get_query_param(struct http_request *req, const char *key);

/* Extract trailing integer from URI, e.g. /api/relays/42 -> 42.
 * Returns -1 if no trailing integer. */
int http_uri_last_int(struct http_request *req);
