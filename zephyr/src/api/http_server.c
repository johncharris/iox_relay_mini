/*
 * Custom socket-based HTTP server for Zephyr.
 *
 * Single listener thread accepts connections. Each connection is handled
 * synchronously: parse request → match route → call handler → close.
 * WebSocket connections are upgraded and kept alive.
 *
 * Supports exact and trailing-wildcard URI patterns.
 */

#include "http_server.h"
#include "ws_server.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/net/socket.h>

#include <string.h>
#include <strings.h>
#include <stdlib.h>
#include <stdio.h>
#include <errno.h>

LOG_MODULE_REGISTER(http_server, CONFIG_LOG_DEFAULT_LEVEL);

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
    return 0;
}

/* ── URI matching ────────────────────────────────────────────────────────── */

// Match URI against pattern. Supports trailing wildcard only.
// "/api/relays" matches "/api/relays" exactly.
// "/api/relays/*" matches "/api/relays/1", "/api/relays/1/cycle", etc.
static bool uri_match(const char *pattern, const char *uri)
{
    size_t plen = strlen(pattern);

    // Trailing wildcard
    if (plen >= 2 && pattern[plen - 1] == '*') {
        size_t prefix_len = plen - 1; // includes the '/'
        return strncmp(pattern, uri, prefix_len) == 0;
    }

    // Exact match
    return strcmp(pattern, uri) == 0;
}

static struct http_route *find_route(int method, const char *uri)
{
    struct http_route *best = NULL;
    size_t best_len = 0;

    for (int i = 0; i < s_route_count; i++) {
        struct http_route *r = &s_routes[i];
        if (r->method != method) continue;
        if (!uri_match(r->pattern, uri)) continue;

        size_t plen = strlen(r->pattern);
        // Prefer longer (more specific) patterns
        if (plen > best_len) {
            best = r;
            best_len = plen;
        }
    }
    return best;
}

/* ── Server state ────────────────────────────────────────────────────────── */

static int s_listen_sock = -1;
static volatile bool s_running;

#define HTTP_THREAD_STACK_SIZE 16384
#define HTTP_THREAD_PRIORITY  5

static K_THREAD_STACK_DEFINE(http_stack, HTTP_THREAD_STACK_SIZE);
static struct k_thread http_thread_data;

/* ── Request parsing ─────────────────────────────────────────────────────── */

#define HTTP_BUF_SIZE 4096

static int parse_method(const char *method_str)
{
    if (strcmp(method_str, "GET")     == 0) return HTTP_GET;
    if (strcmp(method_str, "POST")    == 0) return HTTP_POST;
    if (strcmp(method_str, "PUT")     == 0) return HTTP_PUT;
    if (strcmp(method_str, "PATCH")   == 0) return HTTP_PATCH;
    if (strcmp(method_str, "DELETE")  == 0) return HTTP_DELETE;
    if (strcmp(method_str, "OPTIONS") == 0) return HTTP_OPTIONS;
    return -1;
}

static const char *status_reason(int code)
{
    switch (code) {
    case 200: return "OK";
    case 204: return "No Content";
    case 301: return "Moved Permanently";
    case 304: return "Not Modified";
    case 400: return "Bad Request";
    case 401: return "Unauthorized";
    case 403: return "Forbidden";
    case 404: return "Not Found";
    case 409: return "Conflict";
    case 500: return "Internal Server Error";
    default:  return "OK";
    }
}

/* Read until we have the full header block (\r\n\r\n).
 * Returns total bytes read, or -1 on error. */
static int read_headers(int sock, char *buf, int buf_size)
{
    int total = 0;
    while (total < buf_size - 1) {
        int r = zsock_recv(sock, buf + total, buf_size - 1 - total, 0);
        if (r <= 0) {
            LOG_WRN("recv returned %d (total=%d, errno=%d)", r, total, errno);
            return -1;
        }
        total += r;
        buf[total] = '\0';
        if (strstr(buf, "\r\n\r\n")) return total;
    }
    LOG_WRN("Header buffer full (%d bytes, no \\r\\n\\r\\n)", total);
    return total;
}

static int parse_request(int sock, struct http_request *req)
{
    memset(req, 0, sizeof(*req));
    req->sock = sock;

    char buf[HTTP_BUF_SIZE];
    int total = read_headers(sock, buf, sizeof(buf));
    if (total <= 0) return -1;

    // Find end of headers
    char *header_end = strstr(buf, "\r\n\r\n");
    if (!header_end) return -1;

    // Parse request line
    char method_str[16];
    char full_uri[512];
    if (sscanf(buf, "%15s %511s", method_str, full_uri) != 2) return -1;

    req->method = parse_method(method_str);
    if (req->method < 0) return -1;

    // Split URI and query string
    char *qmark = strchr(full_uri, '?');
    if (qmark) {
        size_t path_len = qmark - full_uri;
        if (path_len >= sizeof(req->uri)) path_len = sizeof(req->uri) - 1;
        memcpy(req->uri, full_uri, path_len);
        req->uri[path_len] = '\0';
        strncpy(req->query, qmark + 1, sizeof(req->query) - 1);
    } else {
        strncpy(req->uri, full_uri, sizeof(req->uri) - 1);
    }

    // Copy headers (between first line and header_end)
    char *first_header = strstr(buf, "\r\n");
    if (first_header) {
        first_header += 2;
        size_t hdr_len = header_end - first_header;
        if (hdr_len >= sizeof(req->headers)) hdr_len = sizeof(req->headers) - 1;
        memcpy(req->headers, first_header, hdr_len);
        req->headers[hdr_len] = '\0';
    }

    // Check Connection header
    char conn_buf[32];
    const char *conn = http_get_header(req, "Connection", conn_buf, sizeof(conn_buf));
    req->keep_alive = conn && (strcasecmp(conn, "keep-alive") == 0);

    // Read body if Content-Length present
    char cl_buf[16];
    const char *cl = http_get_header(req, "Content-Length", cl_buf, sizeof(cl_buf));
    if (cl) {
        req->body_len = atoi(cl);
        if (req->body_len > 0 && req->body_len <= 32768) {
            req->body = malloc(req->body_len + 1);
            if (!req->body) return -1;

            // How much body data is already in the header buffer?
            char *body_start = header_end + 4;
            int already = total - (body_start - buf);
            if (already > req->body_len) already = req->body_len;
            if (already > 0) memcpy(req->body, body_start, already);

            // Read remaining body data
            int remaining = req->body_len - already;
            while (remaining > 0) {
                int r = zsock_recv(sock, req->body + already, remaining, 0);
                if (r <= 0) { free(req->body); req->body = NULL; return -1; }
                already += r;
                remaining -= r;
            }
            req->body[req->body_len] = '\0';
        }
    }

    return 0;
}

/* ── Response helpers ────────────────────────────────────────────────────── */

static const char *CORS_HEADERS =
    "Connection: close\r\n"
    "Access-Control-Allow-Origin: *\r\n"
    "Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS\r\n"
    "Access-Control-Allow-Headers: Content-Type, Authorization\r\n"
    "Access-Control-Max-Age: 86400\r\n";

int http_send_response(struct http_request *req, int status_code,
                       const char *content_type,
                       const char *body, size_t body_len)
{
    char hdr[512];
    int hdr_len = snprintf(hdr, sizeof(hdr),
        "HTTP/1.1 %d %s\r\n"
        "Content-Type: %s\r\n"
        "Content-Length: %zu\r\n"
        "%s"
        "\r\n",
        status_code, status_reason(status_code),
        content_type,
        body_len,
        CORS_HEADERS);

    zsock_send(req->sock, hdr, hdr_len, 0);
    if (body && body_len > 0) {
        zsock_send(req->sock, body, body_len, 0);
    }
    return 0;
}

int http_send_status(struct http_request *req, int status_code)
{
    char hdr[512];
    int hdr_len = snprintf(hdr, sizeof(hdr),
        "HTTP/1.1 %d %s\r\n"
        "%s"
        "Content-Length: 0\r\n"
        "\r\n",
        status_code, status_reason(status_code),
        CORS_HEADERS);
    zsock_send(req->sock, hdr, hdr_len, 0);
    return 0;
}

int http_send_headers(struct http_request *req, int status_code,
                      const char *content_type, size_t content_length)
{
    char hdr[512];
    int hdr_len = snprintf(hdr, sizeof(hdr),
        "HTTP/1.1 %d %s\r\n"
        "Content-Type: %s\r\n"
        "Content-Length: %zu\r\n"
        "%s"
        "\r\n",
        status_code, status_reason(status_code),
        content_type,
        content_length,
        CORS_HEADERS);
    return zsock_send(req->sock, hdr, hdr_len, 0);
}

int http_send_data(struct http_request *req, const char *data, size_t len)
{
    return zsock_send(req->sock, data, len, 0);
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

/* ── Connection handler ──────────────────────────────────────────────────── */

static void handle_connection(int sock)
{
    struct http_request req;
    if (parse_request(sock, &req) != 0) {
        LOG_WRN("parse_request failed (fd %d, errno %d)", sock, errno);
        zsock_close(sock);
        return;
    }

    LOG_INF("%s %s", req.method == HTTP_GET ? "GET" :
                     req.method == HTTP_POST ? "POST" :
                     req.method == HTTP_PUT ? "PUT" :
                     req.method == HTTP_PATCH ? "PATCH" :
                     req.method == HTTP_DELETE ? "DELETE" :
                     req.method == HTTP_OPTIONS ? "OPTIONS" : "?",
            req.uri);

    // CORS preflight: respond to all OPTIONS with 204 + CORS headers
    if (req.method == HTTP_OPTIONS) {
        http_send_status(&req, 204);
        free(req.body);
        zsock_close(sock);
        return;
    }

    struct http_route *route = find_route(req.method, req.uri);
    if (!route) {
        http_send_response(&req, 404, "application/json",
                           "{\"error\":\"Not found\"}", 20);
        free(req.body);
        zsock_close(sock);
        return;
    }

    // WebSocket upgrade
    if (route->websocket) {
        if (ws_upgrade(&req) == 0) {
            req.is_websocket = true;
            route->handler(&req);
            // WebSocket handler returns when connection closes
        }
        free(req.body);
        zsock_close(sock);
        return;
    }

    route->handler(&req);
    free(req.body);
    zsock_close(sock);
}

/* ── Poll-based listener thread ──────────────────────────────────────────── */

#define MAX_PENDING_CLIENTS 8
#define CLIENT_TIMEOUT_MS   3000
#define POLL_TIMEOUT_MS     500

struct pending_client {
    int sock;
    int64_t accepted_at;
};

static struct pending_client s_pending[MAX_PENDING_CLIENTS];

static void http_listener_thread(void *p1, void *p2, void *p3)
{
    ARG_UNUSED(p1); ARG_UNUSED(p2); ARG_UNUSED(p3);

    LOG_INF("Listener thread running, waiting for connections...");

    for (int i = 0; i < MAX_PENDING_CLIENTS; i++) {
        s_pending[i].sock = -1;
    }

    while (s_running) {
        // Build poll set: listen socket + pending clients
        struct zsock_pollfd fds[1 + MAX_PENDING_CLIENTS];
        int slot_map[MAX_PENDING_CLIENTS]; // fds index -> pending slot
        int nfds = 0;

        fds[nfds].fd = s_listen_sock;
        fds[nfds].events = ZSOCK_POLLIN;
        nfds++;

        for (int i = 0; i < MAX_PENDING_CLIENTS; i++) {
            if (s_pending[i].sock >= 0) {
                slot_map[nfds - 1] = i;
                fds[nfds].fd = s_pending[i].sock;
                fds[nfds].events = ZSOCK_POLLIN;
                nfds++;
            }
        }

        int ready = zsock_poll(fds, nfds, POLL_TIMEOUT_MS);
        if (ready < 0) {
            if (s_running) {
                LOG_ERR("poll error: %d (nfds=%d)", errno, nfds);
                // Close all pending to recover from ENOMEM
                for (int i = 0; i < MAX_PENDING_CLIENTS; i++) {
                    if (s_pending[i].sock >= 0) {
                        zsock_close(s_pending[i].sock);
                        s_pending[i].sock = -1;
                    }
                }
                k_sleep(K_MSEC(100));
            }
            continue;
        }

        // Accept new connections
        if (fds[0].revents & ZSOCK_POLLIN) {
            struct sockaddr_in client_addr;
            socklen_t addr_len = sizeof(client_addr);
            int client = zsock_accept(s_listen_sock,
                                      (struct sockaddr *)&client_addr,
                                      &addr_len);
            if (client >= 0) {
                // Find a free slot
                int slot = -1;
                for (int i = 0; i < MAX_PENDING_CLIENTS; i++) {
                    if (s_pending[i].sock < 0) {
                        slot = i;
                        break;
                    }
                }
                if (slot >= 0) {
                    s_pending[slot].sock = client;
                    s_pending[slot].accepted_at = k_uptime_get();
                    LOG_INF("Accepted connection (fd %d, slot %d)",
                            client, slot);
                } else {
                    LOG_WRN("No free slots, rejecting connection");
                    zsock_close(client);
                }
            }
        }

        // Handle clients that have data ready
        for (int i = 1; i < nfds; i++) {
            if (fds[i].revents & (ZSOCK_POLLIN | ZSOCK_POLLHUP | ZSOCK_POLLERR)) {
                int slot = slot_map[i - 1];
                int sock = s_pending[slot].sock;
                s_pending[slot].sock = -1;

                if (fds[i].revents & ZSOCK_POLLIN) {
                    // Set recv timeout for body reads
                    struct timeval tv = { .tv_sec = 5, .tv_usec = 0 };
                    zsock_setsockopt(sock, SOL_SOCKET, SO_RCVTIMEO,
                                    &tv, sizeof(tv));
                    handle_connection(sock);
                } else {
                    // Hung up or error — just close
                    zsock_close(sock);
                }
            }
        }

        // Expire stale pending clients
        int64_t now = k_uptime_get();
        for (int i = 0; i < MAX_PENDING_CLIENTS; i++) {
            if (s_pending[i].sock >= 0 &&
                (now - s_pending[i].accepted_at) > CLIENT_TIMEOUT_MS) {
                LOG_DBG("Timing out idle connection (fd %d)",
                        s_pending[i].sock);
                zsock_close(s_pending[i].sock);
                s_pending[i].sock = -1;
            }
        }
    }
}

/* ── Server lifecycle ────────────────────────────────────────────────────── */

int http_server_start(int port)
{
    s_listen_sock = zsock_socket(AF_INET, SOCK_STREAM, IPPROTO_TCP);
    if (s_listen_sock < 0) {
        LOG_ERR("Failed to create socket: %d", errno);
        return -1;
    }

    int opt = 1;
    zsock_setsockopt(s_listen_sock, SOL_SOCKET, SO_REUSEADDR, &opt, sizeof(opt));

    struct sockaddr_in addr = {
        .sin_family = AF_INET,
        .sin_port   = htons(port),
        .sin_addr   = { .s_addr = htonl(INADDR_ANY) },
    };

    if (zsock_bind(s_listen_sock, (struct sockaddr *)&addr, sizeof(addr)) < 0) {
        LOG_ERR("Bind failed: %d", errno);
        zsock_close(s_listen_sock);
        return -1;
    }

    if (zsock_listen(s_listen_sock, 8) < 0) {
        LOG_ERR("Listen failed: %d", errno);
        zsock_close(s_listen_sock);
        return -1;
    }

    s_running = true;
    k_thread_create(&http_thread_data, http_stack,
                    K_THREAD_STACK_SIZEOF(http_stack),
                    http_listener_thread,
                    NULL, NULL, NULL,
                    HTTP_THREAD_PRIORITY, 0, K_NO_WAIT);

    LOG_INF("HTTP server started on port %d", port);
    return 0;
}

void http_server_stop(void)
{
    s_running = false;
    if (s_listen_sock >= 0) {
        zsock_close(s_listen_sock);
        s_listen_sock = -1;
    }
}
