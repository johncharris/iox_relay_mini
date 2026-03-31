/*
 * Temperature monitor — reads die temperature via Zephyr sensor API.
 *
 * When CONFIG_IOX_TEMP_SENSOR is enabled, reads from a devicetree
 * temperature sensor node. Otherwise, returns stub values.
 *
 * No external RTC temperature — the DS3231 is gone. If the chip has
 * an integrated RTC counter (CONFIG_IOX_RTC), that's handled separately.
 */

#include "temp_monitor.h"
#include "db/db.h"
#include "db/store.h"
#include "api/ws_manager.h"
#include "util/time_util.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>

#include "cJSON.h"
#include <math.h>
#include <string.h>
#include <time.h>

LOG_MODULE_REGISTER(temp_mon, CONFIG_LOG_DEFAULT_LEVEL);

#if IS_ENABLED(CONFIG_IOX_TEMP_SENSOR)

#include <zephyr/drivers/sensor.h>

static const struct device *temp_dev;
static bool s_available;

int temp_monitor_init(void)
{
    temp_dev = DEVICE_DT_GET_OR_NULL(DT_ALIAS(die_temp));
    if (!temp_dev || !device_is_ready(temp_dev)) {
        LOG_WRN("Die temperature sensor not available");
        s_available = false;
        return 0;
    }
    s_available = true;
    LOG_INF("Temperature sensor initialised");
    return 0;
}

double temp_monitor_get_internal(void)
{
    if (!s_available) return NAN;

    struct sensor_value val;
    int ret = sensor_sample_fetch(temp_dev);
    if (ret < 0) return NAN;

    ret = sensor_channel_get(temp_dev, SENSOR_CHAN_DIE_TEMP, &val);
    if (ret < 0) return NAN;

    return sensor_value_to_double(&val);
}

bool temp_monitor_is_available(void)
{
    return s_available;
}

#else /* !CONFIG_IOX_TEMP_SENSOR */

int temp_monitor_init(void)
{
    LOG_INF("Temperature sensor disabled");
    return 0;
}

double temp_monitor_get_internal(void)
{
    return NAN;
}

bool temp_monitor_is_available(void)
{
    return false;
}

#endif /* CONFIG_IOX_TEMP_SENSOR */

/* ── Periodic sampling thread ────────────────────────────────────────────── */

#define TEMP_POLL_INTERVAL_SEC 10
#define TEMP_STORE_INTERVAL_SEC 300

static void temp_poll_thread(void *p1, void *p2, void *p3)
{
    ARG_UNUSED(p1); ARG_UNUSED(p2); ARG_UNUSED(p3);
    int store_counter = 0;

    while (1) {
        k_sleep(K_SECONDS(TEMP_POLL_INTERVAL_SEC));

        if (!temp_monitor_is_available()) continue;

        double temp = temp_monitor_get_internal();
        if (isnan(temp)) continue;

        // Broadcast to WebSocket
        cJSON *j = cJSON_CreateObject();
        cJSON_AddNumberToObject(j, "internalTemp", temp);
        cJSON_AddNullToObject(j, "rtcTemp");
        char *text = cJSON_PrintUnformatted(j);
        if (text) {
            ws_manager_broadcast(WS_CHANNEL_TEMPERATURE, text, strlen(text));
            free(text);
        }
        cJSON_Delete(j);

        // Store periodically (no RTC temp — pass 0.0 as placeholder)
        store_counter += TEMP_POLL_INTERVAL_SEC;
        if (store_counter >= TEMP_STORE_INTERVAL_SEC) {
            store_counter = 0;
            char ts[32];
            time_to_iso8601(time(NULL), ts, sizeof(ts));
            db_lock();
            store_create_temperature_reading(ts, temp, 0.0);
            db_unlock();
        }
    }
}

#define TEMP_THREAD_STACK_SIZE 2048
static K_THREAD_STACK_DEFINE(temp_stack, TEMP_THREAD_STACK_SIZE);
static struct k_thread temp_thread_data;

void temp_monitor_start_polling(void)
{
    if (!temp_monitor_is_available()) return;

    k_thread_create(&temp_thread_data, temp_stack,
                    K_THREAD_STACK_SIZEOF(temp_stack),
                    temp_poll_thread,
                    NULL, NULL, NULL,
                    9, 0, K_NO_WAIT);
    LOG_INF("Temperature polling started (every %ds, store every %ds)",
            TEMP_POLL_INTERVAL_SEC, TEMP_STORE_INTERVAL_SEC);
}
