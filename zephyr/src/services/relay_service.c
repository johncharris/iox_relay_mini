/*
 * Relay service — GPIO control via devicetree, stub on native_sim.
 *
 * Expects a "relays" node with gpio-leds compatible in the devicetree.
 * If no relay nodes exist, state is tracked in the JSON store only.
 */

#include "relay_service.h"
#include "db/db.h"
#include "db/store.h"
#include "api/ws_manager.h"
#include "util/time_util.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/drivers/gpio.h>

#include "cJSON.h"
#include <string.h>
#include <time.h>

LOG_MODULE_REGISTER(relay_service, CONFIG_LOG_DEFAULT_LEVEL);

/* ── GPIO specs from devicetree ────────────────────────────────────────── */

#define RELAY_NODE DT_PATH(relays)

#if DT_NODE_EXISTS(RELAY_NODE)

#define RELAY_GPIO_SPEC(node_id) GPIO_DT_SPEC_GET(node_id, gpios),
static const struct gpio_dt_spec relay_gpios[] = {
    DT_FOREACH_CHILD(RELAY_NODE, RELAY_GPIO_SPEC)
};
#define NUM_RELAY_GPIOS ARRAY_SIZE(relay_gpios)
#define HAS_RELAY_GPIO 1

#else

#define NUM_RELAY_GPIOS 0
#define HAS_RELAY_GPIO 0

#endif

/* ── GPIO helpers ──────────────────────────────────────────────────────── */

static void gpio_set_relay(int relay_id, bool energized)
{
#if HAS_RELAY_GPIO
    // relay_id is 1-based (from database), array is 0-based
    int idx = relay_id - 1;
    if (idx >= 0 && idx < (int)NUM_RELAY_GPIOS) {
        gpio_pin_set_dt(&relay_gpios[idx], energized ? 1 : 0);
    }
#else
    ARG_UNUSED(relay_id);
    ARG_UNUSED(energized);
#endif
}

/* ── Public API ────────────────────────────────────────────────────────── */

void relay_set_state(int relay_id, bool energized, int trigger_source,
                     int rule_id, const char *reason)
{
    int new_state = energized ? 1 : 0;

    gpio_set_relay(relay_id, energized);

    db_lock();
    store_set_relay_state(relay_id, new_state);

    char ts[32];
    time_to_iso8601(time(NULL), ts, sizeof(ts));
    store_create_relay_event(relay_id, ts, new_state, trigger_source,
                             reason ? reason : "", rule_id);
    db_unlock();

    LOG_INF("Relay %d → %s (trigger=%d)", relay_id,
            energized ? "ON" : "OFF", trigger_source);

    ws_relays_broadcast_relay_id(relay_id);
}

/* Cycle thread data */
struct cycle_data {
    int relay_id;
    int trigger_source;
    int rule_id;
    int duration_sec;
};

#define CYCLE_STACK_SIZE 2048
static K_THREAD_STACK_DEFINE(cycle_stack, CYCLE_STACK_SIZE);
static struct k_thread cycle_thread_data;

static void cycle_thread_fn(void *p1, void *p2, void *p3)
{
    struct cycle_data *cd = (struct cycle_data *)p1;
    ARG_UNUSED(p2); ARG_UNUSED(p3);

    relay_set_state(cd->relay_id, true, cd->trigger_source,
                    cd->rule_id, "cycle start");
    k_sleep(K_SECONDS(cd->duration_sec));
    relay_set_state(cd->relay_id, false, cd->trigger_source,
                    cd->rule_id, "cycle end");
    k_free(cd);
}

void relay_cycle(int relay_id, int trigger_source, int rule_id,
                 const char *reason)
{
    int duration = 30;
    db_lock();
    cJSON *relay = store_find_relay(relay_id);
    if (relay) {
        cJSON *cd = cJSON_GetObjectItem(relay, "cycle_duration_sec");
        if (cd) duration = cd->valueint;
    }
    db_unlock();

    struct cycle_data *cd = k_malloc(sizeof(*cd));
    if (!cd) { LOG_ERR("OOM for cycle data"); return; }
    cd->relay_id = relay_id;
    cd->trigger_source = trigger_source;
    cd->rule_id = rule_id;
    cd->duration_sec = duration;

    k_thread_create(&cycle_thread_data, cycle_stack,
                    K_THREAD_STACK_SIZEOF(cycle_stack),
                    cycle_thread_fn, cd, NULL, NULL,
                    7, 0, K_NO_WAIT);
}

void relay_service_all_off(void)
{
#if HAS_RELAY_GPIO
    for (int i = 0; i < (int)NUM_RELAY_GPIOS; i++) {
        gpio_pin_set_dt(&relay_gpios[i], 0);
    }
#endif

    db_lock();
    store_reset_relay_states();
    db_unlock();
    LOG_INF("All relays turned off");
}

int relay_service_init(void)
{
#if HAS_RELAY_GPIO
    for (int i = 0; i < (int)NUM_RELAY_GPIOS; i++) {
        if (!gpio_is_ready_dt(&relay_gpios[i])) {
            LOG_ERR("GPIO for relay %d not ready", i + 1);
            continue;
        }
        int ret = gpio_pin_configure_dt(&relay_gpios[i], GPIO_OUTPUT_INACTIVE);
        if (ret < 0) {
            LOG_ERR("Failed to configure GPIO for relay %d: %d", i + 1, ret);
        }
    }
    LOG_INF("Relay service initialised (%d GPIOs)", (int)NUM_RELAY_GPIOS);

    // Restore default relay states from database
    db_lock();
    cJSON *relays = store_get_relays();
    cJSON *r;
    cJSON_ArrayForEach(r, relays) {
        cJSON *def = cJSON_GetObjectItem(r, "default_relay_state");
        cJSON *id = cJSON_GetObjectItem(r, "id");
        if (def && id && def->valueint != 0) {
            int relay_id = id->valueint;
            gpio_set_relay(relay_id, true);
            store_set_relay_state(relay_id, 1);
            LOG_INF("Relay %d: restored default state ON", relay_id);
        }
    }
    db_unlock();
#else
    LOG_INF("Relay service initialised (stub — no GPIO)");
#endif

    return 0;
}
