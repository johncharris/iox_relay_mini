#include "ping_monitor.h"
#include "relay_service.h"
#include "api/ws_manager.h"
#include "esp_log.h"
#include "esp_ping.h"
#include "ping/ping_sock.h"
#include "lwip/inet.h"
#include "lwip/ip_addr.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "freertos/semphr.h"
#include "cJSON.h"
#include <string.h>
#include <stdlib.h>
#include <time.h>

static const char *TAG = "ping_mon";

#define MAX_PING_RULES  16

/* ── ring buffer ─────────────────────────────────────────────────────────── */

static ping_message_t s_ring[PING_RING_SIZE];
static int             s_ring_head = 0;
static int             s_ring_count = 0;
static SemaphoreHandle_t s_ring_mutex = NULL;

void ping_ring_push(const ping_message_t *msg)
{
    if (!s_ring_mutex) s_ring_mutex = xSemaphoreCreateMutex();
    xSemaphoreTake(s_ring_mutex, portMAX_DELAY);
    s_ring[s_ring_head % PING_RING_SIZE] = *msg;
    s_ring_head++;
    if (s_ring_count < PING_RING_SIZE) s_ring_count++;
    xSemaphoreGive(s_ring_mutex);

    /* Broadcast over WebSocket */
    cJSON *j = cJSON_CreateObject();
    cJSON_AddNumberToObject(j, "timestamp",  (double)msg->timestamp_ms);
    cJSON_AddNumberToObject(j, "relayId",    msg->relay_id);
    cJSON_AddBoolToObject  (j, "success",    msg->success);
    cJSON_AddStringToObject(j, "address",    msg->address);
    cJSON_AddStringToObject(j, "message",    msg->message);
    char *text = cJSON_PrintUnformatted(j);
    cJSON_Delete(j);
    if (text) {
        ws_manager_broadcast(WS_CHANNEL_PING, text, strlen(text));
        free(text);
    }
}

int ping_ring_get_recent(ping_message_t *out, int max)
{
    if (!s_ring_mutex) return 0;
    xSemaphoreTake(s_ring_mutex, portMAX_DELAY);
    int count = s_ring_count < max ? s_ring_count : max;
    for (int i = 0; i < count; i++) {
        int idx = ((s_ring_head - 1 - i) + PING_RING_SIZE) % PING_RING_SIZE;
        out[i] = s_ring[idx];
    }
    xSemaphoreGive(s_ring_mutex);
    return count;
}

/* ── ping task ───────────────────────────────────────────────────────────── */

typedef struct {
    ping_rule_t rule;
    TaskHandle_t task_handle;
    volatile bool running;
} ping_task_ctx_t;

static ping_task_ctx_t *s_tasks[MAX_PING_RULES];
static int               s_task_count = 0;

static bool do_ping(const char *addr)
{
    ip_addr_t target_addr;
    if (!ipaddr_aton(addr, &target_addr)) {
        ESP_LOGW(TAG, "Invalid address: %s", addr);
        return false;
    }

    esp_ping_config_t config = ESP_PING_DEFAULT_CONFIG();
    config.target_addr = target_addr;
    config.count       = 1;
    config.timeout_ms  = 5000;

    esp_ping_handle_t ping = NULL;
    bool success = false;

    esp_ping_callbacks_t cbs = {0};
    esp_err_t err = esp_ping_new_session(&config, &cbs, &ping);
    if (err != ESP_OK || !ping) {
        ESP_LOGW(TAG, "Ping session failed for %s: %s", addr, esp_err_to_name(err));
        return false;
    }
    esp_ping_start(ping);
    vTaskDelay(pdMS_TO_TICKS(6000)); /* wait for result */

    uint32_t received = 0;
    esp_ping_get_profile(ping, ESP_PING_PROF_REPLY, &received, sizeof(received));
    success = (received > 0);

    esp_ping_stop(ping);
    esp_ping_delete_session(ping);
    return success;
}

static void ping_task(void *pvParam)
{
    ping_task_ctx_t *ctx = (ping_task_ctx_t *)pvParam;
    ping_rule_t     *r   = &ctx->rule;

    int  fail_count    = 0;
    bool in_wait_after = false;
    int  wait_counter  = 0;

    while (ctx->running) {
        bool result1 = false, result2 = false;

        result1 = do_ping(r->addr1);
        if (r->inequality >= 1 && r->addr2[0]) result2 = do_ping(r->addr2);

        bool failed;
        switch (r->inequality) {
        case 1:  failed = !result1 && !result2; break; /* and: both must succeed */
        case 2:  failed = !result1 && !result2; break; /* or:  either must succeed */
        default: failed = !result1;             break; /* single */
        }

        ping_message_t msg = {
            .timestamp_ms = (long long)time(NULL) * 1000,
            .relay_id     = r->relay_id,
            .success      = !failed,
        };
        strncpy(msg.address, r->addr1, sizeof(msg.address) - 1);
        snprintf(msg.message, sizeof(msg.message), "%s - %s",
                 r->addr1, failed ? "unreachable" : "reachable");
        ping_ring_push(&msg);

        if (!in_wait_after) {
            if (failed) {
                fail_count++;
                if (fail_count >= r->failures_before_action) {
                    ESP_LOGI(TAG, "Rule %d: ping threshold reached, firing action %d",
                             r->rule_id, r->action);
                    switch (r->action) {
                    case 0: relay_cycle    (r->relay_id, TRIGGER_RULE, r->rule_id, "ping"); break;
                    case 1: relay_set_state(r->relay_id, true,  TRIGGER_RULE, r->rule_id, "ping"); break;
                    case 2: relay_set_state(r->relay_id, false, TRIGGER_RULE, r->rule_id, "ping"); break;
                    }
                    fail_count    = 0;
                    in_wait_after = true;
                    wait_counter  = r->wait_after_action_sec;
                }
            } else {
                fail_count = 0;
            }
        } else {
            wait_counter -= r->frequency_sec;
            if (wait_counter <= 0) in_wait_after = false;
        }

        vTaskDelay(pdMS_TO_TICKS(r->frequency_sec * 1000));
    }

    vTaskDelete(NULL);
}

/* ── public api ──────────────────────────────────────────────────────────── */

static ping_rule_t s_pending[MAX_PING_RULES];
static int         s_pending_count = 0;

void ping_monitor_add(int rule_id, int relay_id, int action,
                      const char *addr1, const char *addr2,
                      int inequality, int frequency_sec,
                      int failures_before_action, int wait_after_action_sec)
{
    if (s_pending_count >= MAX_PING_RULES) return;
    ping_rule_t *r = &s_pending[s_pending_count++];
    r->rule_id                 = rule_id;
    r->relay_id                = relay_id;
    r->action                  = action;
    r->inequality              = inequality;
    r->frequency_sec           = frequency_sec > 0 ? frequency_sec : 30;
    r->failures_before_action  = failures_before_action > 0 ? failures_before_action : 1;
    r->wait_after_action_sec   = wait_after_action_sec;
    strncpy(r->addr1, addr1 ? addr1 : "", sizeof(r->addr1) - 1);
    strncpy(r->addr2, addr2 ? addr2 : "", sizeof(r->addr2) - 1);
}

void ping_monitor_start(void)
{
    for (int i = 0; i < s_pending_count; i++) {
        ping_task_ctx_t *ctx = calloc(1, sizeof(ping_task_ctx_t));
        if (!ctx) continue;
        ctx->rule    = s_pending[i];
        ctx->running = true;
        s_tasks[s_task_count++] = ctx;

        char name[32];
        snprintf(name, sizeof(name), "ping_%d", ctx->rule.rule_id);
        xTaskCreatePinnedToCore(ping_task, name, 6144, ctx,
                                tskIDLE_PRIORITY + 2, &ctx->task_handle, 1 /* Core 1 */);
    }
    s_pending_count = 0;
    ESP_LOGI(TAG, "Started %d ping monitor tasks", s_task_count);
}

void ping_monitor_stop_all(void)
{
    for (int i = 0; i < s_task_count; i++) {
        if (s_tasks[i]) {
            s_tasks[i]->running = false;
            /* Task will self-delete on next iteration */
            s_tasks[i] = NULL;
        }
    }
    s_task_count    = 0;
    s_pending_count = 0;
}
