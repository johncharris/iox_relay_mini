/*
 * Static file fallback handler — serves webapp from filesystem.
 *
 * Registered as the Zephyr HTTP service fallback (res_fallback).
 * Handles: static files from /www, SPA fallback, captive portal.
 *
 * Uses Zephyr's dynamic handler callback with streaming support
 * for large files (reads in 4 KB chunks).
 */

#include "static_files.h"
#include "http_server.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/fs/fs.h>
#include <zephyr/net/http/server.h>

#include <string.h>
#include <stdio.h>

LOG_MODULE_REGISTER(static_files, CONFIG_LOG_DEFAULT_LEVEL);

#if DT_NODE_EXISTS(DT_NODELABEL(www_partition))
#define WWW_ROOT "/www"
#elif defined(CONFIG_FAT_FILESYSTEM_ELM)
#define WWW_ROOT "/SD:/www"
#else
#define WWW_ROOT "/data/www"
#endif

#define CHUNK_SIZE 4096

/* ── Content type detection ──────────────────────────────────────────────── */

static const char *detect_content_type(const char *path)
{
    size_t len = strlen(path);
    // Strip .gz suffix for type detection
    if (len > 3 && strcmp(path + len - 3, ".gz") == 0) len -= 3;

    if (len > 5 && strncmp(path + len - 5, ".html", 5) == 0)
        return "text/html; charset=utf-8";
    if (len > 4 && strncmp(path + len - 4, ".css", 4) == 0)
        return "text/css";
    if (len > 3 && strncmp(path + len - 3, ".js", 3) == 0)
        return "application/javascript";
    if (len > 5 && strncmp(path + len - 5, ".json", 5) == 0)
        return "application/json";
    if (len > 4 && strncmp(path + len - 4, ".png", 4) == 0)
        return "image/png";
    if (len > 4 && strncmp(path + len - 4, ".ico", 4) == 0)
        return "image/x-icon";
    if (len > 4 && strncmp(path + len - 4, ".svg", 4) == 0)
        return "image/svg+xml";
    if (len > 5 && strncmp(path + len - 5, ".wasm", 5) == 0)
        return "application/wasm";
    return "application/octet-stream";
}

/* ── Fallback handler state (protected by holder — one client at a time) ── */

static struct {
    struct fs_file_t file;
    bool file_open;
    bool use_gzip;
    const char *content_type;
} s_sf;

static uint8_t s_chunk_buf[CHUNK_SIZE];

/* ── Captive portal responses ────────────────────────────────────────────── */

static const char captive_apple_body[] =
    "<HTML><HEAD><TITLE>Success</TITLE></HEAD><BODY>Success</BODY></HTML>";

/* ── Fallback dynamic handler ────────────────────────────────────────────── */

static int fallback_cb(struct http_client_ctx *client,
                       enum http_transaction_status status,
                       const struct http_request_ctx *request_ctx,
                       struct http_response_ctx *response_ctx,
                       void *user_data)
{
    // Terminal: clean up open file
    if (status == HTTP_SERVER_TRANSACTION_ABORTED ||
        status == HTTP_SERVER_TRANSACTION_COMPLETE) {
        if (s_sf.file_open) {
            fs_close(&s_sf.file);
            s_sf.file_open = false;
        }
        return 0;
    }

    // Streaming continuation — read next chunk
    if (s_sf.file_open) {
        ssize_t n = fs_read(&s_sf.file, s_chunk_buf, sizeof(s_chunk_buf));
        if (n <= 0) {
            fs_close(&s_sf.file);
            s_sf.file_open = false;
            response_ctx->body = NULL;
            response_ctx->body_len = 0;
            response_ctx->final_chunk = true;
            return 0;
        }
        response_ctx->body = s_chunk_buf;
        response_ctx->body_len = n;
        response_ctx->final_chunk = ((size_t)n < sizeof(s_chunk_buf));
        if (response_ctx->final_chunk) {
            fs_close(&s_sf.file);
            s_sf.file_open = false;
        }
        return 0;
    }

    // Wait for FINAL before processing
    if (status != HTTP_SERVER_REQUEST_DATA_FINAL) {
        return 0;
    }

    // Only serve GET
    if (client->method != HTTP_GET) {
        response_ctx->status = HTTP_405_METHOD_NOT_ALLOWED;
        response_ctx->final_chunk = true;
        return 0;
    }

    // Parse URI from url_buffer
    const char *url = (const char *)client->url_buffer;
    char uri[256] = {0};
    const char *qmark = strchr(url, '?');
    if (qmark) {
        size_t plen = qmark - url;
        if (plen >= sizeof(uri)) plen = sizeof(uri) - 1;
        memcpy(uri, url, plen);
    } else {
        strncpy(uri, url, sizeof(uri) - 1);
    }

    // Captive portal handlers
    if (strcmp(uri, "/generate_204") == 0 || strcmp(uri, "/gen_204") == 0) {
        response_ctx->status = HTTP_204_NO_CONTENT;
        response_ctx->final_chunk = true;
        return 0;
    }
    if (strcmp(uri, "/hotspot-detect.html") == 0) {
        static struct http_header ct_html = {
            .name = "Content-Type",
            .value = "text/html"
        };
        response_ctx->status = HTTP_200_OK;
        response_ctx->headers = &ct_html;
        response_ctx->header_count = 1;
        response_ctx->body = (const uint8_t *)captive_apple_body;
        response_ctx->body_len = sizeof(captive_apple_body) - 1;
        response_ctx->final_chunk = true;
        return 0;
    }

    // Don't serve /api/ or /ws/ paths (should have been caught by resources)
    if (strncmp(uri, "/api/", 5) == 0 || strncmp(uri, "/ws/", 4) == 0) {
        static const char err[] = "{\"error\":\"Not found\"}";
        response_ctx->status = HTTP_404_NOT_FOUND;
        response_ctx->body = (const uint8_t *)err;
        response_ctx->body_len = sizeof(err) - 1;
        response_ctx->final_chunk = true;
        return 0;
    }

    // Determine filesystem path
    bool is_file = strchr(uri + 1, '.') != NULL;
    char filepath[256];
    if (!is_file || strcmp(uri, "/") == 0) {
        snprintf(filepath, sizeof(filepath), "%s/index.html", WWW_ROOT);
    } else {
        snprintf(filepath, sizeof(filepath), "%s%s", WWW_ROOT, uri);
    }

    // Try .gz first, then uncompressed, then SPA fallback
    struct fs_dirent entry;
    char gz_path[260];
    bool use_gzip = false;

    snprintf(gz_path, sizeof(gz_path), "%s.gz", filepath);
    if (fs_stat(gz_path, &entry) == 0) {
        use_gzip = true;
    } else if (fs_stat(filepath, &entry) != 0) {
        // SPA fallback: serve index.html for unrecognized routes
        snprintf(filepath, sizeof(filepath), "%s/index.html", WWW_ROOT);
        snprintf(gz_path, sizeof(gz_path), "%s.gz", filepath);
        if (fs_stat(gz_path, &entry) == 0) {
            use_gzip = true;
        } else if (fs_stat(filepath, &entry) != 0) {
            static const char nf[] = "File not found";
            response_ctx->status = HTTP_404_NOT_FOUND;
            response_ctx->body = (const uint8_t *)nf;
            response_ctx->body_len = sizeof(nf) - 1;
            response_ctx->final_chunk = true;
            return 0;
        }
    }

    if (!use_gzip) {
        fs_stat(filepath, &entry);
    }

    // Open the file
    const char *serve_path = use_gzip ? gz_path : filepath;
    fs_file_t_init(&s_sf.file);
    if (fs_open(&s_sf.file, serve_path, FS_O_READ) != 0) {
        static const char oerr[] = "Cannot open file";
        response_ctx->status = HTTP_500_INTERNAL_SERVER_ERROR;
        response_ctx->body = (const uint8_t *)oerr;
        response_ctx->body_len = sizeof(oerr) - 1;
        response_ctx->final_chunk = true;
        return 0;
    }
    s_sf.file_open = true;
    s_sf.use_gzip = use_gzip;
    s_sf.content_type = detect_content_type(serve_path);

    // Set response headers
    static struct http_header resp_hdrs[3];
    int hcount = 0;
    resp_hdrs[hcount++] = (struct http_header){
        .name = "Content-Type", .value = s_sf.content_type
    };
    if (use_gzip) {
        resp_hdrs[hcount++] = (struct http_header){
            .name = "Content-Encoding", .value = "gzip"
        };
    }
    if (is_file) {
        resp_hdrs[hcount++] = (struct http_header){
            .name = "Cache-Control", .value = "public, max-age=86400"
        };
    }

    response_ctx->status = HTTP_200_OK;
    response_ctx->headers = resp_hdrs;
    response_ctx->header_count = hcount;

    // Read first chunk
    ssize_t n = fs_read(&s_sf.file, s_chunk_buf, sizeof(s_chunk_buf));
    if (n <= 0) {
        fs_close(&s_sf.file);
        s_sf.file_open = false;
        response_ctx->body = NULL;
        response_ctx->body_len = 0;
        response_ctx->final_chunk = true;
        return 0;
    }

    response_ctx->body = s_chunk_buf;
    response_ctx->body_len = n;
    response_ctx->final_chunk = ((size_t)n < sizeof(s_chunk_buf));
    if (response_ctx->final_chunk) {
        fs_close(&s_sf.file);
        s_sf.file_open = false;
    }

    return 0;
}

/* ── Exported fallback detail (referenced by http_server.c) ──────────────── */

struct http_resource_detail_dynamic static_files_fallback_detail = {
    .common = {
        .type = HTTP_RESOURCE_TYPE_DYNAMIC,
        .bitmask_of_supported_http_methods = BIT(HTTP_GET),
    },
    .cb = fallback_cb,
    .user_data = NULL,
};

/* Route registration stub — captive portal routes are handled inline
 * in the fallback handler now, so this is a no-op. */
void static_files_register_routes(void)
{
    // Captive portal + static files are handled by the fallback resource.
    // No routes to register in the internal table.
}
