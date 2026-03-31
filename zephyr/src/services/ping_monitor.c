// Ping monitor — ICMP ping threads for relay automation rules.
// Guarded by CONFIG_IOX_PING_MONITOR. When disabled, provides stubs.

#include "ping_monitor.h"
#include "relay_service.h"
#include "api/ws_manager.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>

#include "cJSON.h"
#include <string.h>
#include <stdlib.h>
#include <time.h>

LOG_MODULE_REGISTER(ping_mon, CONFIG_LOG_DEFAULT_LEVEL);

#define MAX_PING_RULES CONFIG_IOX_PING_MAX_RULES

// ── ring buffer ──────────────────────────────────────────────────────────

static ping_message_t s_ring[PING_RING_SIZE];
static int s_ring_head;
static int s_ring_count;
static struct k_mutex s_ring_mutex;

void ping_ring_push(const ping_message_t *msg)
{
    k_mutex_lock(&s_ring_mutex, K_FOREVER);
    s_ring[s_ring_head % PING_RING_SIZE] = *msg;
    s_ring_head++;
    if (s_ring_count < PING_RING_SIZE) s_ring_count++;
    k_mutex_unlock(&s_ring_mutex);

    // Broadcast over WebSocket
    cJSON *j = cJSON_CreateObject();
    cJSON_AddNumberToObject(j, "timestamp", (double)msg->timestamp_ms);
    cJSON_AddNumberToObject(j, "relayId", msg->relay_id);
    cJSON_AddBoolToObject(j, "success", msg->success);
    cJSON_AddStringToObject(j, "address", msg->address);
    cJSON_AddStringToObject(j, "message", msg->message);
    char *text = cJSON_PrintUnformatted(j);
    cJSON_Delete(j);
    if (text) {
        ws_manager_broadcast(WS_CHANNEL_PING, text, strlen(text));
        free(text);
    }
}

int ping_ring_get_recent(ping_message_t *out, int max)
{
    k_mutex_lock(&s_ring_mutex, K_FOREVER);
    int count = s_ring_count < max ? s_ring_count : max;
    for (int i = 0; i < count; i++) {
        int idx = ((s_ring_head - 1 - i) + PING_RING_SIZE) % PING_RING_SIZE;
        out[i] = s_ring[idx];
    }
    k_mutex_unlock(&s_ring_mutex);
    return count;
}

#if IS_ENABLED(CONFIG_IOX_PING_MONITOR)

#include <zephyr/net/socket.h>
#include <zephyr/net/net_ip.h>

// ── ICMP ping via raw socket ─────────────────────────────────────────────

struct icmp_echo_hdr {
    uint8_t  type;
    uint8_t  code;
    uint16_t checksum;
    uint16_t id;
    uint16_t seq;
};

static uint16_t icmp_checksum(const void *data, int len)
{
    const uint16_t *p = data;
    uint32_t sum = 0;
    for (int i = 0; i < len / 2; i++) sum += p[i];
    if (len & 1) sum += ((const uint8_t *)data)[len - 1];
    while (sum >> 16) sum = (sum & 0xFFFF) + (sum >> 16);
    return ~(uint16_t)sum;
}

static bool do_ping(const char *addr)
{
    struct zsock_addrinfo hints = { .ai_family = AF_INET };
    struct zsock_addrinfo *res = NULL;
    if (zsock_getaddrinfo(addr, NULL, &hints, &res) != 0 || !res) {
        LOG_WRN("Cannot resolve: %s", addr);
        return false;
    }

    int sock = zsock_socket(AF_INET, SOCK_RAW, IPPROTO_ICMP);
    if (sock < 0) {
        LOG_WRN("Cannot create raw socket for ping");
        zsock_freeaddrinfo(res);
        return false;
    }

    struct zsock_pollfd pfd = { .fd = sock, .events = ZSOCK_POLLIN };
    struct sockaddr_in *dst = (struct sockaddr_in *)res->ai_addr;
    static uint16_t seq_nr;

    struct icmp_echo_hdr echo = {
        .type = 8, // ICMP Echo Request
        .code = 0,
        .id = htons(0x1234),
        .seq = htons(++seq_nr),
    };
    echo.checksum = icmp_checksum(&echo, sizeof(echo));

    zsock_sendto(sock, &echo, sizeof(echo), 0,
                 (struct sockaddr *)dst, sizeof(*dst));

    bool success = false;
    if (zsock_poll(&pfd, 1, 5000) > 0 && (pfd.revents & ZSOCK_POLLIN)) {
        uint8_t buf[128];
        int n = zsock_recv(sock, buf, sizeof(buf), 0);
        // IP header (20 bytes) + ICMP reply with type=0
        if (n >= 28 && buf[20] == 0) {
            success = true;
        }
    }

    zsock_close(sock);
    zsock_freeaddrinfo(res);
    return success;
}

// ── ping task ────────────────────────────────────────────────────────────

typedef struct {
    ping_rule_t rule;
    volatile bool running;
} ping_task_ctx_t;

static ping_task_ctx_t *s_tasks[MAX_PING_RULES];
static int s_task_count;

#define PING_STACK_SIZE 4096
static K_THREAD_STACK_ARRAY_DEFINE(ping_stacks, MAX_PING_RULES, PING_STACK_SIZE);
static struct k_thread ping_threads[MAX_PING_RULES];

static void ping_task(void *p1, void *p2, void *p3)
{
    ARG_UNUSED(p2); ARG_UNUSED(p3);
    ping_task_ctx_t *ctx = (ping_task_ctx_t *)p1;
    ping_rule_t *r = &ctx->rule;

    int fail_count = 0;
    bool in_wait_after = false;
    int wait_counter = 0;

    while (ctx->running) {
        bool result1 = do_ping(r->addr1);
        bool result2 = false;
        if (r->inequality >= 1 && r->addr2[0]) {
            result2 = do_ping(r->addr2);
        }

        bool failed;
        switch (r->inequality) {
        case 1:  failed = !result1 && !result2; break;
        case 2:  failed = !result1 && !result2; break;
        default: failed = !result1; break;
        }

        ping_message_t msg = {
            .timestamp_ms = (long long)time(NULL) * 1000,
            .relay_id = r->relay_id,
            .success = !failed,
        };
        strncpy(msg.address, r->addr1, sizeof(msg.address) - 1);
        snprintf(msg.message, sizeof(msg.message), "%s - %s",
                 r->addr1, failed ? "unreachable" : "reachable");
        ping_ring_push(&msg);

        if (!in_wait_after) {
            if (failed) {
                fail_count++;
                if (fail_count >= r->failures_before_action) {
                    LOG_INF("Rule %d: ping threshold reached, action %d",
                            r->rule_id, r->action);
                    switch (r->action) {
                    case 0: relay_cycle(r->relay_id, TRIGGER_PING, r->rule_id, "ping"); break;
                    case 1: relay_set_state(r->relay_id, true, TRIGGER_PING, r->rule_id, "ping"); break;
                    case 2: relay_set_state(r->relay_id, false, TRIGGER_PING, r->rule_id, "ping"); break;
                    }
                    fail_count = 0;
                    in_wait_after = true;
                    wait_counter = r->wait_after_action_sec;
                }
            } else {
                fail_count = 0;
            }
        } else {
            wait_counter -= r->frequency_sec;
            if (wait_counter <= 0) in_wait_after = false;
        }

        k_sleep(K_SECONDS(r->frequency_sec));
    }
}

// ── pending rules ────────────────────────────────────────────────────────

static ping_rule_t s_pending[MAX_PING_RULES];
static int s_pending_count;

void ping_monitor_add(int rule_id, int relay_id, int action,
                      const char *addr1, const char *addr2,
                      int inequality, int frequency_sec,
                      int failures_before_action, int wait_after_action_sec)
{
    if (s_pending_count >= MAX_PING_RULES) return;
    ping_rule_t *r = &s_pending[s_pending_count++];
    r->rule_id = rule_id;
    r->relay_id = relay_id;
    r->action = action;
    r->inequality = inequality;
    r->frequency_sec = frequency_sec > 0 ? frequency_sec : 30;
    r->failures_before_action = failures_before_action > 0 ? failures_before_action : 1;
    r->wait_after_action_sec = wait_after_action_sec;
    strncpy(r->addr1, addr1 ? addr1 : "", sizeof(r->addr1) - 1);
    strncpy(r->addr2, addr2 ? addr2 : "", sizeof(r->addr2) - 1);
}

void ping_monitor_start(void)
{
    for (int i = 0; i < s_pending_count && s_task_count < MAX_PING_RULES; i++) {
        ping_task_ctx_t *ctx = k_calloc(1, sizeof(ping_task_ctx_t));
        if (!ctx) continue;
        ctx->rule = s_pending[i];
        ctx->running = true;
        s_tasks[s_task_count] = ctx;

        k_thread_create(&ping_threads[s_task_count],
                        ping_stacks[s_task_count], PING_STACK_SIZE,
                        ping_task, ctx, NULL, NULL,
                        7, 0, K_NO_WAIT);
        s_task_count++;
    }
    s_pending_count = 0;
    LOG_INF("Started %d ping monitor threads", s_task_count);
}

void ping_monitor_stop_all(void)
{
    for (int i = 0; i < s_task_count; i++) {
        if (s_tasks[i]) {
            s_tasks[i]->running = false;
            k_thread_join(&ping_threads[i], K_SECONDS(10));
            k_free(s_tasks[i]);
            s_tasks[i] = NULL;
        }
    }
    s_task_count = 0;
    s_pending_count = 0;
}

#else // !CONFIG_IOX_PING_MONITOR

void ping_monitor_add(int rule_id, int relay_id, int action,
                      const char *addr1, const char *addr2,
                      int inequality, int frequency_sec,
                      int failures_before_action, int wait_after_action_sec)
{
    ARG_UNUSED(rule_id); ARG_UNUSED(relay_id); ARG_UNUSED(action);
    ARG_UNUSED(addr1); ARG_UNUSED(addr2); ARG_UNUSED(inequality);
    ARG_UNUSED(frequency_sec); ARG_UNUSED(failures_before_action);
    ARG_UNUSED(wait_after_action_sec);
}

void ping_monitor_start(void) {}
void ping_monitor_stop_all(void) {}

#endif // CONFIG_IOX_PING_MONITOR

static int ring_mutex_init(void)
{
    k_mutex_init(&s_ring_mutex);
    return 0;
}
SYS_INIT(ring_mutex_init, APPLICATION, CONFIG_APPLICATION_INIT_PRIORITY);
