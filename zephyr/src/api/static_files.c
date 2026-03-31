/*
 * Static file server — serves webapp from filesystem.
 * On native_sim: serves from /data/www/ on the LittleFS mount.
 * On boards with SD card: serves from /SD: (FAT filesystem).
 * Otherwise: serves from /data/www on internal flash.
 */

#include "static_files.h"
#include "http_server.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/fs/fs.h>

#include <string.h>
#include <stdio.h>

LOG_MODULE_REGISTER(static_files, CONFIG_LOG_DEFAULT_LEVEL);

#if defined(CONFIG_FAT_FILESYSTEM_ELM)
#define WWW_ROOT "/SD:/www"
#else
#define WWW_ROOT "/data/www"
#endif
#define SCRATCH_SIZE 4096

static void set_content_type(const char *path, char *type_buf, size_t buf_len)
{
    size_t len = strlen(path);
    // Strip .gz suffix for type detection
    if (len > 3 && strcmp(path + len - 3, ".gz") == 0) len -= 3;

    if      (len > 5 && strncmp(path + len - 5, ".html", 5) == 0)
        strncpy(type_buf, "text/html; charset=utf-8", buf_len);
    else if (len > 3 && strncmp(path + len - 3, ".css", 3) == 0)
        strncpy(type_buf, "text/css", buf_len);
    else if (len > 3 && strncmp(path + len - 3, ".js", 3) == 0)
        strncpy(type_buf, "application/javascript", buf_len);
    else if (len > 5 && strncmp(path + len - 5, ".json", 5) == 0)
        strncpy(type_buf, "application/json", buf_len);
    else if (len > 4 && strncmp(path + len - 4, ".png", 4) == 0)
        strncpy(type_buf, "image/png", buf_len);
    else if (len > 4 && strncmp(path + len - 4, ".ico", 4) == 0)
        strncpy(type_buf, "image/x-icon", buf_len);
    else if (len > 4 && strncmp(path + len - 4, ".svg", 4) == 0)
        strncpy(type_buf, "image/svg+xml", buf_len);
    else if (len > 5 && strncmp(path + len - 5, ".wasm", 5) == 0)
        strncpy(type_buf, "application/wasm", buf_len);
    else
        strncpy(type_buf, "application/octet-stream", buf_len);
}

static int static_handler(struct http_request *req)
{
    const char *uri = req->uri;

    // Don't serve API or WS routes
    if (strncmp(uri, "/api/", 5) == 0 || strncmp(uri, "/ws/", 4) == 0)
        return http_send_response(req, 404, "application/json",
                                  "{\"error\":\"Not found\"}", 20);

    // SPA fallback: serve index.html for paths without a file extension
    bool is_file = strchr(uri + 1, '.') != NULL;
    char filepath[256];

    if (!is_file || strcmp(uri, "/") == 0)
        snprintf(filepath, sizeof(filepath), "%s/index.html", WWW_ROOT);
    else
        snprintf(filepath, sizeof(filepath), "%s%s", WWW_ROOT, uri);

    // Try .gz first, then uncompressed, then SPA fallback
    struct fs_dirent entry;
    char gz_path[260];
    bool use_gzip = false;

    snprintf(gz_path, sizeof(gz_path), "%s.gz", filepath);
    if (fs_stat(gz_path, &entry) == 0) {
        use_gzip = true;
    } else if (fs_stat(filepath, &entry) != 0) {
        // SPA fallback
        snprintf(filepath, sizeof(filepath), "%s/index.html", WWW_ROOT);
        snprintf(gz_path, sizeof(gz_path), "%s.gz", filepath);
        if (fs_stat(gz_path, &entry) == 0)
            use_gzip = true;
        else if (fs_stat(filepath, &entry) != 0)
            return http_send_response(req, 404, "text/plain",
                                      "File not found", 14);
    }

    if (!use_gzip)
        fs_stat(filepath, &entry);

    const char *serve_path = use_gzip ? gz_path : filepath;
    struct fs_file_t f;
    fs_file_t_init(&f);
    if (fs_open(&f, serve_path, FS_O_READ) != 0)
        return http_send_response(req, 500, "text/plain",
                                  "Cannot open file", 16);

    char type_buf[48];
    set_content_type(serve_path, type_buf, sizeof(type_buf));

    // Build response header (including gzip encoding if applicable)
    char hdr[512];
    int hdr_len;
    if (use_gzip) {
        hdr_len = snprintf(hdr, sizeof(hdr),
            "HTTP/1.1 200 OK\r\n"
            "Content-Type: %s\r\n"
            "Content-Length: %zu\r\n"
            "Content-Encoding: gzip\r\n"
            "Cache-Control: public, max-age=86400\r\n"
            "\r\n",
            type_buf, (size_t)entry.size);
    } else {
        hdr_len = snprintf(hdr, sizeof(hdr),
            "HTTP/1.1 200 OK\r\n"
            "Content-Type: %s\r\n"
            "Content-Length: %zu\r\n"
            "%s"
            "\r\n",
            type_buf, (size_t)entry.size,
            is_file ? "Cache-Control: public, max-age=86400\r\n" : "");
    }
    http_send_data(req, hdr, hdr_len);

    // Stream file data
    char scratch[SCRATCH_SIZE];
    ssize_t n;
    while ((n = fs_read(&f, scratch, sizeof(scratch))) > 0) {
        http_send_data(req, scratch, n);
    }
    fs_close(&f);
    return 0;
}

// Captive portal handlers
static int captive_204_handler(struct http_request *req)
{
    return http_send_status(req, 204);
}

static int captive_apple_handler(struct http_request *req)
{
    const char *body = "<HTML><HEAD><TITLE>Success</TITLE></HEAD><BODY>Success</BODY></HTML>";
    return http_send_response(req, 200, "text/html", body, strlen(body));
}

// CORS preflight handler
static int cors_options_handler(struct http_request *req)
{
    return http_send_status(req, 204);
}

void static_files_register_routes(void)
{
    // Captive portal
    http_server_register("/generate_204", HTTP_GET, captive_204_handler, false);
    http_server_register("/gen_204", HTTP_GET, captive_204_handler, false);
    http_server_register("/hotspot-detect.html", HTTP_GET, captive_apple_handler, false);

    // CORS preflight
    http_server_register("/api/*", HTTP_OPTIONS, cors_options_handler, false);

    // Static files catch-all — must be registered last
    http_server_register("/*", HTTP_GET, static_handler, false);
}
