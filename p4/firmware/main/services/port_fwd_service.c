#include "port_fwd_service.h"
#include "db/db.h"
#include "db/store.h"
#include "esp_log.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "freertos/semphr.h"
#include "lwip/sockets.h"
#include "lwip/netdb.h"
#include "cJSON.h"
#include <string.h>
#include <stdlib.h>
#include <errno.h>

static const char *TAG = "port_fwd";

#define MAX_RULES       16
#define RELAY_BUF_SIZE  4096

typedef struct {
    int    rule_id;
    int    ext_port;
    int    int_port;
    char   target_host[128];
    char   protocol[4];
    bool   enabled;

    TaskHandle_t task_handle;
    volatile bool running;

    /* Traffic counters */
    long   packets_in;
    long   bytes_in;
    long   packets_out;
    long   bytes_out;
} pf_rule_ctx_t;

static pf_rule_ctx_t *s_rules[MAX_RULES] = {0};
static int             s_rule_count = 0;
static SemaphoreHandle_t s_mutex    = NULL;

/* ── relay task (one per active TCP connection) ───────────────────────────── */

typedef struct {
    int            client_fd;
    pf_rule_ctx_t *ctx;
} relay_session_t;

static void relay_task(void *pvParam)
{
    relay_session_t *sess = (relay_session_t *)pvParam;
    pf_rule_ctx_t   *ctx  = sess->ctx;
    int              cfd  = sess->client_fd;
    free(sess);

    /* Connect to target */
    struct addrinfo hints = { .ai_family = AF_INET, .ai_socktype = SOCK_STREAM };
    struct addrinfo *res  = NULL;
    char port_str[8];
    snprintf(port_str, sizeof(port_str), "%d", ctx->int_port);
    int err = getaddrinfo(ctx->target_host, port_str, &hints, &res);
    if (err || !res) {
        ESP_LOGE(TAG, "Cannot resolve %s: %d", ctx->target_host, err);
        close(cfd);
        vTaskDelete(NULL);
        return;
    }

    int tfd = socket(res->ai_family, res->ai_socktype, res->ai_protocol);
    if (tfd < 0 || connect(tfd, res->ai_addr, res->ai_addrlen) != 0) {
        ESP_LOGE(TAG, "Cannot connect to %s:%d", ctx->target_host, ctx->int_port);
        freeaddrinfo(res);
        close(cfd);
        if (tfd >= 0) close(tfd);
        vTaskDelete(NULL);
        return;
    }
    freeaddrinfo(res);

    /* Set non-blocking for select() */
    int flags = fcntl(cfd, F_GETFL, 0); fcntl(cfd, F_SETFL, flags | O_NONBLOCK);
    flags = fcntl(tfd, F_GETFL, 0);     fcntl(tfd, F_SETFL, flags | O_NONBLOCK);

    uint8_t *buf = malloc(RELAY_BUF_SIZE);
    if (!buf) { close(cfd); close(tfd); vTaskDelete(NULL); return; }

    while (ctx->running) {
        fd_set fds;
        FD_ZERO(&fds);
        FD_SET(cfd, &fds);
        FD_SET(tfd, &fds);
        struct timeval tv = { .tv_sec = 1, .tv_usec = 0 };
        int nfds = (cfd > tfd ? cfd : tfd) + 1;
        int sel  = select(nfds, &fds, NULL, NULL, &tv);
        if (sel <= 0) continue;

        if (FD_ISSET(cfd, &fds)) {
            int n = recv(cfd, buf, RELAY_BUF_SIZE, 0);
            if (n <= 0) break;
            send(tfd, buf, n, 0);
            ctx->bytes_in  += n;
            ctx->packets_in++;
        }
        if (FD_ISSET(tfd, &fds)) {
            int n = recv(tfd, buf, RELAY_BUF_SIZE, 0);
            if (n <= 0) break;
            send(cfd, buf, n, 0);
            ctx->bytes_out  += n;
            ctx->packets_out++;
        }
    }

    free(buf);
    close(cfd);
    close(tfd);
    vTaskDelete(NULL);
}

/* ── listener task (one per rule) ────────────────────────────────────────── */

static void listener_task(void *pvParam)
{
    pf_rule_ctx_t *ctx = (pf_rule_ctx_t *)pvParam;

    int lfd = socket(AF_INET, SOCK_STREAM, 0);
    if (lfd < 0) {
        ESP_LOGE(TAG, "socket() failed for rule %d", ctx->rule_id);
        vTaskDelete(NULL);
        return;
    }

    int reuse = 1;
    setsockopt(lfd, SOL_SOCKET, SO_REUSEADDR, &reuse, sizeof(reuse));

    struct sockaddr_in addr = {
        .sin_family      = AF_INET,
        .sin_port        = htons(ctx->ext_port),
        .sin_addr.s_addr = INADDR_ANY,
    };
    if (bind(lfd, (struct sockaddr *)&addr, sizeof(addr)) != 0 ||
        listen(lfd, 4) != 0) {
        ESP_LOGE(TAG, "bind/listen failed for port %d: %s",
                 ctx->ext_port, strerror(errno));
        close(lfd);
        vTaskDelete(NULL);
        return;
    }

    ESP_LOGI(TAG, "Listening on port %d -> %s:%d",
             ctx->ext_port, ctx->target_host, ctx->int_port);

    while (ctx->running) {
        struct timeval tv = { .tv_sec = 1, .tv_usec = 0 };
        fd_set fds;
        FD_ZERO(&fds);
        FD_SET(lfd, &fds);
        if (select(lfd + 1, &fds, NULL, NULL, &tv) <= 0) continue;

        int cfd = accept(lfd, NULL, NULL);
        if (cfd < 0) continue;

        relay_session_t *sess = malloc(sizeof(relay_session_t));
        if (!sess) { close(cfd); continue; }
        sess->client_fd = cfd;
        sess->ctx       = ctx;

        char task_name[32];
        snprintf(task_name, sizeof(task_name), "pf_relay_%d", ctx->rule_id);
        xTaskCreatePinnedToCore(relay_task, task_name, 8192, sess,
                                tskIDLE_PRIORITY + 3, NULL, 1);
    }

    close(lfd);
    vTaskDelete(NULL);
}

/* ── load rules from store ───────────────────────────────────────────────── */

static void stop_all_rules(void)
{
    for (int i = 0; i < s_rule_count; i++) {
        if (s_rules[i]) {
            s_rules[i]->running = false;
            /* Tasks self-delete */
            free(s_rules[i]);
            s_rules[i] = NULL;
        }
    }
    s_rule_count = 0;
}

static void load_and_start_rules(void)
{
    stop_all_rules();

    db_lock();
    cJSON *pf_list = store_get_port_forwards();
    cJSON *item;
    cJSON_ArrayForEach(item, pf_list) {
        if (s_rule_count >= MAX_RULES) break;

        cJSON *enabled_item = cJSON_GetObjectItem(item, "is_enabled");
        if (!enabled_item || !enabled_item->valueint) continue;

        cJSON *ext_port = cJSON_GetObjectItem(item, "external_port_start");
        if (!ext_port || ext_port->valueint == 0) continue;

        pf_rule_ctx_t *ctx = calloc(1, sizeof(pf_rule_ctx_t));
        if (!ctx) continue;
        ctx->rule_id  = cJSON_GetObjectItem(item, "id")->valueint;
        ctx->ext_port = ext_port->valueint;
        cJSON *int_port = cJSON_GetObjectItem(item, "internal_port_start");
        ctx->int_port = int_port ? int_port->valueint : 0;
        const char *host  = cJSON_GetStringValue(cJSON_GetObjectItem(item, "target_host"));
        const char *proto = cJSON_GetStringValue(cJSON_GetObjectItem(item, "protocol"));
        strncpy(ctx->target_host, host  ? host  : "", sizeof(ctx->target_host) - 1);
        strncpy(ctx->protocol,    proto ? proto : "tcp", sizeof(ctx->protocol) - 1);
        ctx->running = true;

        s_rules[s_rule_count++] = ctx;

        char name[32];
        snprintf(name, sizeof(name), "pf_listen_%d", ctx->rule_id);
        xTaskCreatePinnedToCore(listener_task, name, 4096, ctx,
                                tskIDLE_PRIORITY + 3, &ctx->task_handle, 1);
    }
    db_unlock();

    ESP_LOGI(TAG, "Started %d port forward listeners", s_rule_count);
}

/* ── public api ──────────────────────────────────────────────────────────── */

esp_err_t port_fwd_service_init(void)
{
    s_mutex = xSemaphoreCreateMutex();
    load_and_start_rules();
    return ESP_OK;
}

void port_fwd_service_reload_all(void)
{
    xSemaphoreTake(s_mutex, portMAX_DELAY);
    load_and_start_rules();
    xSemaphoreGive(s_mutex);
}

void port_fwd_service_start_rule(int rule_id)  { port_fwd_service_reload_all(); }
void port_fwd_service_stop_rule(int rule_id)   { port_fwd_service_reload_all(); }

int port_fwd_service_get_stats(port_fwd_stats_t *out, int max)
{
    int count = 0;
    xSemaphoreTake(s_mutex, portMAX_DELAY);
    for (int i = 0; i < s_rule_count && count < max; i++) {
        if (!s_rules[i]) continue;
        out[count].rule_id    = s_rules[i]->rule_id;
        out[count].packets_in = s_rules[i]->packets_in;
        out[count].bytes_in   = s_rules[i]->bytes_in;
        out[count].packets_out = s_rules[i]->packets_out;
        out[count].bytes_out  = s_rules[i]->bytes_out;
        count++;
    }
    xSemaphoreGive(s_mutex);
    return count;
}
