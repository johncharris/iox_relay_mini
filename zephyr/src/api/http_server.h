#pragma once

#include <stdbool.h>
#include <stddef.h>

/* ── HTTP methods ────────────────────────────────────────────────────────── */

#define HTTP_GET     0
#define HTTP_POST    1
#define HTTP_PUT     2
#define HTTP_PATCH   3
#define HTTP_DELETE  4
#define HTTP_OPTIONS 5

/* ── Request / Response ──────────────────────────────────────────────────── */

struct http_request {
    int    sock;                  /* client socket fd */
    int    method;                /* HTTP_GET, HTTP_POST, etc. */
    char   uri[256];              /* request URI (path only, no query) */
    char   query[256];            /* query string (after '?') */
    char  *body;                  /* allocated request body (NULL if none) */
    int    body_len;
    char   headers[2048];         /* raw headers for extraction */
    bool   is_websocket;          /* set after upgrade */
    bool   keep_alive;            /* Connection: keep-alive */
};

typedef int (*http_handler_t)(struct http_request *req);

/* ── Route registration ──────────────────────────────────────────────────── */

#define HTTP_MAX_ROUTES 64

struct http_route {
    const char     *pattern;      /* URI pattern (exact or trailing wildcard) */
    int             method;
    http_handler_t  handler;
    bool            websocket;    /* if true, upgrade before calling handler */
};

/* Register a route. Returns 0 on success, -1 if table full. */
int http_server_register(const char *pattern, int method,
                         http_handler_t handler, bool websocket);

/* ── Server lifecycle ────────────────────────────────────────────────────── */

/* Start the HTTP server on the given port. Spawns listener thread.
 * Returns 0 on success. */
int http_server_start(int port);

/* Stop the server and close all connections. */
void http_server_stop(void);

/* ── Response helpers ────────────────────────────────────────────────────── */

/* Send a raw HTTP response with headers. */
int http_send_response(struct http_request *req, int status_code,
                       const char *content_type,
                       const char *body, size_t body_len);

/* Send a response with no body (e.g. 204). */
int http_send_status(struct http_request *req, int status_code);

/* Send response data in chunks (for large bodies). */
int http_send_headers(struct http_request *req, int status_code,
                      const char *content_type, size_t content_length);
int http_send_data(struct http_request *req, const char *data, size_t len);

/* ── Header helpers ──────────────────────────────────────────────────────── */

/* Get a header value. Returns NULL if not found. Result points into
 * req->headers — do NOT free. Copies into buf, returns buf. */
const char *http_get_header(struct http_request *req, const char *name,
                            char *buf, size_t buf_len);

/* Get a query parameter value. Caller must free() the result. */
char *http_get_query_param(struct http_request *req, const char *key);

/* Extract trailing integer from URI, e.g. /api/relays/42 -> 42.
 * Returns -1 if no trailing integer. */
int http_uri_last_int(struct http_request *req);
