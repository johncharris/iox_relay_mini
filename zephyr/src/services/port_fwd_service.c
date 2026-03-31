// Port forwarding service — TCP proxy via BSD sockets.
// Guarded by CONFIG_IOX_PORT_FORWARD. When disabled, provides stubs.

#include "port_fwd_service.h"
#include "db/db.h"
#include "db/store.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>

#include "cJSON.h"
#include <string.h>
#include <stdlib.h>

LOG_MODULE_REGISTER(port_fwd, CONFIG_LOG_DEFAULT_LEVEL);

#if IS_ENABLED(CONFIG_IOX_PORT_FORWARD)

#include <zephyr/net/socket.h>

#define MAX_RULES      CONFIG_IOX_PORT_FWD_MAX_RULES
#define RELAY_BUF_SIZE 4096

typedef struct {
    int    rule_id;
    int    ext_port;
    int    int_port;
    char   target_host[128];
    volatile bool running;

    long   packets_in;
    long   bytes_in;
    long   packets_out;
    long   bytes_out;
} pf_rule_ctx_t;

static pf_rule_ctx_t *s_rules[MAX_RULES];
static int s_rule_count;
static struct k_mutex s_mutex;

// ── relay thread (one per accepted connection) ───────────────────────────

#define RELAY_STACK_SIZE 4096

static void relay_thread_fn(void *p1, void *p2, void *p3)
{
    int cfd = (int)(intptr_t)p1;
    pf_rule_ctx_t *ctx = (pf_rule_ctx_t *)p2;
    ARG_UNUSED(p3);

    struct zsock_addrinfo hints = {
        .ai_family = AF_INET,
        .ai_socktype = SOCK_STREAM,
    };
    struct zsock_addrinfo *res = NULL;
    char port_str[8];
    snprintf(port_str, sizeof(port_str), "%d", ctx->int_port);
    if (zsock_getaddrinfo(ctx->target_host, port_str, &hints, &res) != 0 || !res) {
        LOG_ERR("Cannot resolve %s", ctx->target_host);
        zsock_close(cfd);
        return;
    }

    int tfd = zsock_socket(res->ai_family, res->ai_socktype, res->ai_protocol);
    if (tfd < 0 || zsock_connect(tfd, res->ai_addr, res->ai_addrlen) != 0) {
        LOG_ERR("Cannot connect to %s:%d", ctx->target_host, ctx->int_port);
        zsock_freeaddrinfo(res);
        zsock_close(cfd);
        if (tfd >= 0) zsock_close(tfd);
        return;
    }
    zsock_freeaddrinfo(res);

    uint8_t *buf = k_malloc(RELAY_BUF_SIZE);
    if (!buf) { zsock_close(cfd); zsock_close(tfd); return; }

    struct zsock_pollfd pfds[2] = {
        { .fd = cfd, .events = ZSOCK_POLLIN },
        { .fd = tfd, .events = ZSOCK_POLLIN },
    };

    while (ctx->running) {
        int ret = zsock_poll(pfds, 2, 1000);
        if (ret <= 0) continue;

        if (pfds[0].revents & ZSOCK_POLLIN) {
            int n = zsock_recv(cfd, buf, RELAY_BUF_SIZE, 0);
            if (n <= 0) break;
            zsock_send(tfd, buf, n, 0);
            ctx->bytes_in += n;
            ctx->packets_in++;
        }
        if (pfds[1].revents & ZSOCK_POLLIN) {
            int n = zsock_recv(tfd, buf, RELAY_BUF_SIZE, 0);
            if (n <= 0) break;
            zsock_send(cfd, buf, n, 0);
            ctx->bytes_out += n;
            ctx->packets_out++;
        }
    }

    k_free(buf);
    zsock_close(cfd);
    zsock_close(tfd);
}

// ── listener thread (one per rule) ───────────────────────────────────────

#define LISTENER_STACK_SIZE 2048

// Pre-allocate stacks for listeners
static K_THREAD_STACK_ARRAY_DEFINE(listener_stacks, MAX_RULES, LISTENER_STACK_SIZE);
static struct k_thread listener_threads[MAX_RULES];

// Dynamic relay thread stacks (limited pool)
#define MAX_RELAY_THREADS CONFIG_IOX_PORT_FWD_MAX_RELAY_THREADS
static K_THREAD_STACK_ARRAY_DEFINE(relay_stacks, MAX_RELAY_THREADS, RELAY_STACK_SIZE);
static struct k_thread relay_thread_data[MAX_RELAY_THREADS];
static bool relay_slot_used[MAX_RELAY_THREADS];
static struct k_mutex relay_slot_mutex;

static int alloc_relay_slot(void)
{
    k_mutex_lock(&relay_slot_mutex, K_FOREVER);
    for (int i = 0; i < MAX_RELAY_THREADS; i++) {
        if (!relay_slot_used[i]) {
            relay_slot_used[i] = true;
            k_mutex_unlock(&relay_slot_mutex);
            return i;
        }
    }
    k_mutex_unlock(&relay_slot_mutex);
    return -1;
}

static void listener_thread_fn(void *p1, void *p2, void *p3)
{
    ARG_UNUSED(p2); ARG_UNUSED(p3);
    pf_rule_ctx_t *ctx = (pf_rule_ctx_t *)p1;

    int lfd = zsock_socket(AF_INET, SOCK_STREAM, 0);
    if (lfd < 0) {
        LOG_ERR("socket() failed for rule %d", ctx->rule_id);
        return;
    }

    int reuse = 1;
    zsock_setsockopt(lfd, SOL_SOCKET, SO_REUSEADDR, &reuse, sizeof(reuse));

    struct sockaddr_in addr = {
        .sin_family = AF_INET,
        .sin_port = htons(ctx->ext_port),
        .sin_addr.s_addr = INADDR_ANY,
    };
    if (zsock_bind(lfd, (struct sockaddr *)&addr, sizeof(addr)) != 0 ||
        zsock_listen(lfd, 4) != 0) {
        LOG_ERR("bind/listen failed for port %d", ctx->ext_port);
        zsock_close(lfd);
        return;
    }

    LOG_INF("Forwarding port %d -> %s:%d",
            ctx->ext_port, ctx->target_host, ctx->int_port);

    while (ctx->running) {
        struct zsock_pollfd pfd = { .fd = lfd, .events = ZSOCK_POLLIN };
        if (zsock_poll(&pfd, 1, 1000) <= 0) continue;

        int cfd = zsock_accept(lfd, NULL, NULL);
        if (cfd < 0) continue;

        int slot = alloc_relay_slot();
        if (slot < 0) {
            LOG_WRN("No relay thread slots available");
            zsock_close(cfd);
            continue;
        }

        k_thread_create(&relay_thread_data[slot],
                        relay_stacks[slot], RELAY_STACK_SIZE,
                        relay_thread_fn,
                        (void *)(intptr_t)cfd, ctx, (void *)(intptr_t)slot,
                        6, 0, K_NO_WAIT);
    }

    zsock_close(lfd);
}

// ── load rules ───────────────────────────────────────────────────────────

static void stop_all_rules(void)
{
    for (int i = 0; i < s_rule_count; i++) {
        if (s_rules[i]) {
            s_rules[i]->running = false;
            k_thread_join(&listener_threads[i], K_SECONDS(5));
            k_free(s_rules[i]);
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

        pf_rule_ctx_t *ctx = k_calloc(1, sizeof(pf_rule_ctx_t));
        if (!ctx) continue;
        ctx->rule_id = cJSON_GetObjectItem(item, "id")->valueint;
        ctx->ext_port = ext_port->valueint;
        cJSON *int_port = cJSON_GetObjectItem(item, "internal_port_start");
        ctx->int_port = int_port ? int_port->valueint : 0;
        const char *host = cJSON_GetStringValue(cJSON_GetObjectItem(item, "target_host"));
        strncpy(ctx->target_host, host ? host : "", sizeof(ctx->target_host) - 1);
        ctx->running = true;

        s_rules[s_rule_count] = ctx;

        k_thread_create(&listener_threads[s_rule_count],
                        listener_stacks[s_rule_count], LISTENER_STACK_SIZE,
                        listener_thread_fn, ctx, NULL, NULL,
                        7, 0, K_NO_WAIT);
        s_rule_count++;
    }
    db_unlock();

    LOG_INF("Started %d port forward listeners", s_rule_count);
}

// ── public api ───────────────────────────────────────────────────────────

int port_fwd_service_init(void)
{
    k_mutex_init(&s_mutex);
    k_mutex_init(&relay_slot_mutex);
    load_and_start_rules();
    return 0;
}

void port_fwd_service_reload_all(void)
{
    k_mutex_lock(&s_mutex, K_FOREVER);
    load_and_start_rules();
    k_mutex_unlock(&s_mutex);
}

void port_fwd_service_start_rule(int rule_id)
{
    ARG_UNUSED(rule_id);
    port_fwd_service_reload_all();
}

void port_fwd_service_stop_rule(int rule_id)
{
    ARG_UNUSED(rule_id);
    port_fwd_service_reload_all();
}

int port_fwd_service_get_stats(port_fwd_stats_t *out, int max)
{
    int count = 0;
    k_mutex_lock(&s_mutex, K_FOREVER);
    for (int i = 0; i < s_rule_count && count < max; i++) {
        if (!s_rules[i]) continue;
        out[count].rule_id = s_rules[i]->rule_id;
        out[count].packets_in = s_rules[i]->packets_in;
        out[count].bytes_in = s_rules[i]->bytes_in;
        out[count].packets_out = s_rules[i]->packets_out;
        out[count].bytes_out = s_rules[i]->bytes_out;
        count++;
    }
    k_mutex_unlock(&s_mutex);
    return count;
}

#else // !CONFIG_IOX_PORT_FORWARD

int port_fwd_service_init(void)
{
    LOG_INF("Port forwarding disabled");
    return 0;
}

void port_fwd_service_reload_all(void) {}
void port_fwd_service_start_rule(int rule_id) { ARG_UNUSED(rule_id); }
void port_fwd_service_stop_rule(int rule_id) { ARG_UNUSED(rule_id); }

int port_fwd_service_get_stats(port_fwd_stats_t *out, int max)
{
    ARG_UNUSED(out); ARG_UNUSED(max);
    return 0;
}

#endif // CONFIG_IOX_PORT_FORWARD
