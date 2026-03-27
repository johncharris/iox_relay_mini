#include "relay_service.h"
#include "db/db.h"
#include "db/store.h"
#include "util/time_util.h"
#include "esp_log.h"
#include "driver/gpio.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include <string.h>
#include <stdlib.h>

static const char *TAG = "relay_svc";

#define MAX_RELAYS 4

typedef struct {
    int  id;
    int  gpio_pin;
    bool energized;
    int  cycle_duration_sec;
} relay_info_t;

static relay_info_t s_relays[MAX_RELAYS];
static int          s_relay_count = 0;

/* Forward declaration — ws_manager.h included here would create a circular dep */
extern void ws_relays_broadcast_relay_id(int relay_id);

/* ── gpio ───────────────────────────────────────────────────────────────── */

static void gpio_set(int pin, bool energized)
{
    gpio_config_t cfg = {
        .pin_bit_mask = 1ULL << pin,
        .mode         = GPIO_MODE_OUTPUT,
        .pull_up_en   = GPIO_PULLUP_DISABLE,
        .pull_down_en = GPIO_PULLDOWN_DISABLE,
        .intr_type    = GPIO_INTR_DISABLE,
    };
    gpio_config(&cfg);
    gpio_set_level(pin, energized ? 1 : 0);
}

/* ── init ───────────────────────────────────────────────────────────────── */

esp_err_t relay_service_init(void)
{
    db_lock();
    cJSON *relays = store_get_relays();

    s_relay_count = 0;
    cJSON *item;
    cJSON_ArrayForEach(item, relays) {
        if (s_relay_count >= MAX_RELAYS) break;
        relay_info_t *r = &s_relays[s_relay_count++];
        r->id                 = cJSON_GetObjectItem(item, "id")->valueint;
        r->gpio_pin           = cJSON_GetObjectItem(item, "gpio_pin")->valueint;
        r->energized          = cJSON_GetObjectItem(item, "state")->valueint == 1;
        r->cycle_duration_sec = cJSON_GetObjectItem(item, "cycle_duration_sec")->valueint;
    }
    db_unlock();

    for (int i = 0; i < s_relay_count; i++) {
        gpio_set(s_relays[i].gpio_pin, s_relays[i].energized);
        ESP_LOGI(TAG, "Relay %d (GPIO %d) -> %s",
                 s_relays[i].id, s_relays[i].gpio_pin,
                 s_relays[i].energized ? "ON" : "OFF");
    }

    return ESP_OK;
}

/* ── state change ───────────────────────────────────────────────────────── */

esp_err_t relay_set_state(int relay_id, bool energized,
                          relay_trigger_source_t source,
                          int rule_id, const char *reason)
{
    /* Drive GPIO */
    for (int i = 0; i < s_relay_count; i++) {
        if (s_relays[i].id == relay_id) {
            s_relays[i].energized = energized;
            gpio_set(s_relays[i].gpio_pin, energized);
            break;
        }
    }

    char now[32];
    time_now_iso8601(now, sizeof(now));

    db_lock();

    /* Update relay state */
    store_set_relay_state(relay_id, energized ? 1 : 0);

    /* Insert relay event */
    store_create_relay_event(relay_id, now, energized ? 1 : 0,
                             (int)source, reason, rule_id);

    /* 30-day retention */
    char cutoff[32];
    time_t cutoff_t = time(NULL) - 30 * 24 * 3600;
    time_to_iso8601(cutoff_t, cutoff, sizeof(cutoff));
    store_delete_old_events(cutoff);

    db_unlock();

    /* Broadcast over WebSocket */
    ws_relays_broadcast_relay_id(relay_id);

    ESP_LOGI(TAG, "Relay %d -> %s (src=%d)", relay_id, energized ? "ON" : "OFF", source);
    return ESP_OK;
}

/* ── cycle ──────────────────────────────────────────────────────────────── */

typedef struct {
    int relay_id;
    relay_trigger_source_t source;
    int rule_id;
    char *reason;
} cycle_args_t;

static void cycle_task(void *pvParam)
{
    cycle_args_t *args = (cycle_args_t *)pvParam;

    bool current = relay_get_state(args->relay_id);
    relay_set_state(args->relay_id, !current, args->source, args->rule_id, args->reason);

    /* Find cycle duration */
    int dur = 30;
    db_lock();
    cJSON *relay = store_find_relay(args->relay_id);
    if (relay) {
        cJSON *cds = cJSON_GetObjectItem(relay, "cycle_duration_sec");
        if (cds) dur = cds->valueint;
    }
    db_unlock();

    vTaskDelay(pdMS_TO_TICKS(dur * 1000));
    relay_set_state(args->relay_id, current, args->source, args->rule_id, "cycle-return");

    if (args->reason) free(args->reason);
    free(args);
    vTaskDelete(NULL);
}

esp_err_t relay_cycle(int relay_id, relay_trigger_source_t source,
                      int rule_id, const char *reason)
{
    cycle_args_t *args = malloc(sizeof(cycle_args_t));
    if (!args) return ESP_ERR_NO_MEM;
    args->relay_id = relay_id;
    args->source   = source;
    args->rule_id  = rule_id;
    args->reason   = reason ? strdup(reason) : NULL;

    xTaskCreatePinnedToCore(cycle_task, "relay_cycle", 4096, args,
                            tskIDLE_PRIORITY + 3, NULL, 1 /* Core 1 */);
    return ESP_OK;
}

bool relay_get_state(int relay_id)
{
    for (int i = 0; i < s_relay_count; i++) {
        if (s_relays[i].id == relay_id) return s_relays[i].energized;
    }
    return false;
}

void relay_service_all_off(void)
{
    for (int i = 0; i < s_relay_count; i++) {
        s_relays[i].energized = false;
        gpio_set(s_relays[i].gpio_pin, false);
    }
    ESP_LOGI(TAG, "All relay GPIOs de-energized");
}
