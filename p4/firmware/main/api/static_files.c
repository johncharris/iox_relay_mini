#include "static_files.h"
#include "esp_log.h"
#include "esp_vfs.h"
#include <fcntl.h>
#include <string.h>
#include <sys/stat.h>

static const char *TAG    = "static";
static const char *WWW_ROOT = "/www";

#define FILE_PATH_MAX  (ESP_VFS_PATH_MAX + 512 + 16)
#define SCRATCH_SIZE   8192

static char s_scratch[SCRATCH_SIZE];

// Set content type based on the original filename (before .gz suffix)
static void set_content_type(httpd_req_t *req, const char *path)
{
    size_t len = strlen(path);
    // Strip .gz suffix for type detection
    if (len > 3 && strcmp(path + len - 3, ".gz") == 0) len -= 3;
    if      (len > 5  && strncmp(path + len - 5,  ".html", 5) == 0) httpd_resp_set_type(req, "text/html; charset=utf-8");
    else if (len > 3  && strncmp(path + len - 3,  ".css",  3) == 0) httpd_resp_set_type(req, "text/css");
    else if (len > 3  && strncmp(path + len - 3,  ".js",   3) == 0) httpd_resp_set_type(req, "application/javascript");
    else if (len > 4  && strncmp(path + len - 4,  ".json", 4) == 0) httpd_resp_set_type(req, "application/json");
    else if (len > 4  && strncmp(path + len - 4,  ".png",  4) == 0) httpd_resp_set_type(req, "image/png");
    else if (len > 4  && strncmp(path + len - 4,  ".ico",  4) == 0) httpd_resp_set_type(req, "image/x-icon");
    else if (len > 4  && strncmp(path + len - 4,  ".svg",  4) == 0) httpd_resp_set_type(req, "image/svg+xml");
    else if (len > 5  && strncmp(path + len - 5,  ".wasm", 5) == 0) httpd_resp_set_type(req, "application/wasm");
    else                                                               httpd_resp_set_type(req, "application/octet-stream");
}

static esp_err_t static_handler(httpd_req_t *req)
{
    char filepath[FILE_PATH_MAX];
    const char *uri = req->uri;

    /* Route all non-API, non-WS paths to index.html (SPA fallback) */
    if (strncmp(uri, "/api/", 5) == 0 || strncmp(uri, "/ws/", 4) == 0) {
        return httpd_resp_send_err(req, HTTPD_404_NOT_FOUND, "Not found");
    }

    /* Serve index.html for root and all paths without a file extension
     * so the Jaspr SPA router handles client-side navigation */
    bool is_file = strchr(uri + 1, '.') != NULL;

    if (!is_file || strcmp(uri, "/") == 0) {
        snprintf(filepath, sizeof(filepath), "%s/index.html", WWW_ROOT);
    } else {
        snprintf(filepath, sizeof(filepath), "%s%s", WWW_ROOT, uri);
    }

    // Check for file: try .gz first, then uncompressed, then SPA fallback
    struct stat st;
    bool use_gzip = false;
    char gz_path[FILE_PATH_MAX + 4];

    snprintf(gz_path, sizeof(gz_path), "%s.gz", filepath);
    if (stat(gz_path, &st) == 0) {
        use_gzip = true;
    } else if (stat(filepath, &st) != 0) {
        // Neither original nor .gz exists — SPA fallback to index.html
        snprintf(filepath, sizeof(filepath), "%s/index.html", WWW_ROOT);
        snprintf(gz_path, sizeof(gz_path), "%s.gz", filepath);
        if (stat(gz_path, &st) == 0) {
            use_gzip = true;
        }
    }

    int fd = open(use_gzip ? gz_path : filepath, O_RDONLY);
    if (fd < 0) {
        ESP_LOGE(TAG, "File not found: %s", filepath);
        return httpd_resp_send_err(req, HTTPD_404_NOT_FOUND, "File not found");
    }

    set_content_type(req, use_gzip ? gz_path : filepath);
    if (use_gzip) {
        httpd_resp_set_hdr(req, "Content-Encoding", "gzip");
    }

    // Cache static assets (JS, CSS, WASM) aggressively
    if (is_file) {
        httpd_resp_set_hdr(req, "Cache-Control", "public, max-age=86400");
    }

    ssize_t n;
    do {
        n = read(fd, s_scratch, SCRATCH_SIZE);
        if (n > 0) {
            esp_err_t err = httpd_resp_send_chunk(req, s_scratch, n);
            if (err != ESP_OK) {
                close(fd);
                return err;
            }
        }
    } while (n > 0);

    close(fd);
    return httpd_resp_send_chunk(req, NULL, 0);
}

const httpd_uri_t uri_static_files = {
    .uri     = "/*",
    .method  = HTTP_GET,
    .handler = static_handler,
};
