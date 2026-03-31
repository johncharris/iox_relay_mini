/*
 * Voltage monitor — reads supply voltage via ADC + voltage divider.
 *
 * When CONFIG_IOX_VOLTAGE_ADC is enabled, reads from a devicetree ADC
 * channel. Otherwise, returns stub values.
 *
 * The voltage divider ratio is configured via devicetree or defaults to
 * a 10:1 ratio (e.g., 100k/10k divider for 0–33V range on a 3.3V ADC).
 */

#include "voltage_monitor.h"
#include "db/db.h"
#include "db/store.h"
#include "api/ws_manager.h"
#include "util/time_util.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>

#include "cJSON.h"
#include <stdbool.h>
#include <stdio.h>
#include <time.h>

LOG_MODULE_REGISTER(voltage_mon, CONFIG_LOG_DEFAULT_LEVEL);

#if IS_ENABLED(CONFIG_IOX_VOLTAGE_ADC)

#include <zephyr/drivers/adc.h>

/* ADC channel from devicetree — boards define this as:
 *   / { voltage_divider: voltage-divider {
 *       compatible = "voltage-divider";
 *       io-channels = <&adc0 0>;
 *       full-ohms = <110000>;
 *       output-ohms = <10000>;
 *   }; };
 *
 * For now, use a direct ADC channel reference.
 * Real boards override via overlay.
 */
#define ADC_NODE     DT_ALIAS(voltage_adc)
#define ADC_CHANNEL  DT_IO_CHANNELS_INPUT(ADC_NODE)

static const struct device *adc_dev;
static struct adc_channel_cfg channel_cfg;
static int16_t adc_buf;
static bool s_available;

// Voltage divider ratio: V_in = V_adc * (R1 + R2) / R2
// Default: 100k + 10k → ratio = 11.0
static double s_divider_ratio = 11.0;

int voltage_monitor_init(void)
{
    adc_dev = DEVICE_DT_GET(DT_IO_CHANNELS_CTLR(ADC_NODE));
    if (!device_is_ready(adc_dev)) {
        LOG_WRN("ADC device not ready");
        return -1;
    }

    channel_cfg = (struct adc_channel_cfg){
        .gain = ADC_GAIN_1,
        .reference = ADC_REF_INTERNAL,
        .acquisition_time = ADC_ACQ_TIME_DEFAULT,
        .channel_id = ADC_CHANNEL,
    };

    int ret = adc_channel_setup(adc_dev, &channel_cfg);
    if (ret < 0) {
        LOG_ERR("ADC channel setup failed: %d", ret);
        return ret;
    }

    s_available = true;
    LOG_INF("Voltage monitor initialised (ADC ch%d, ratio=%.1f)",
            ADC_CHANNEL, s_divider_ratio);
    return 0;
}

double voltage_monitor_get(void)
{
    if (!s_available) return 0.0;

    struct adc_sequence seq = {
        .channels = BIT(ADC_CHANNEL),
        .buffer = &adc_buf,
        .buffer_size = sizeof(adc_buf),
        .resolution = 12,
    };

    int ret = adc_read(adc_dev, &seq);
    if (ret < 0) {
        LOG_WRN("ADC read failed: %d", ret);
        return 0.0;
    }

    // Convert raw ADC value to voltage
    // Assuming 12-bit ADC with 3.3V reference
    double v_adc = (adc_buf / 4095.0) * 3.3;
    return v_adc * s_divider_ratio;
}

bool voltage_monitor_is_available(void)
{
    return s_available;
}

#else /* !CONFIG_IOX_VOLTAGE_ADC */

int voltage_monitor_init(void)
{
    LOG_INF("Voltage monitor disabled (no ADC)");
    return 0;
}

double voltage_monitor_get(void)
{
    return 0.0;
}

bool voltage_monitor_is_available(void)
{
    return false;
}

#endif /* CONFIG_IOX_VOLTAGE_ADC */

/* ── Periodic sampling thread ────────────────────────────────────────────── */

#define VOLTAGE_POLL_INTERVAL_SEC 2
#define VOLTAGE_STORE_INTERVAL_SEC 60

static void voltage_poll_thread(void *p1, void *p2, void *p3)
{
    ARG_UNUSED(p1); ARG_UNUSED(p2); ARG_UNUSED(p3);
    int store_counter = 0;

    while (1) {
        k_sleep(K_SECONDS(VOLTAGE_POLL_INTERVAL_SEC));

        if (!voltage_monitor_is_available()) continue;

        double voltage = voltage_monitor_get();

        // Broadcast to WebSocket clients
        cJSON *j = cJSON_CreateObject();
        cJSON_AddNumberToObject(j, "voltage", voltage);
        char *text = cJSON_PrintUnformatted(j);
        if (text) {
            ws_manager_broadcast(WS_CHANNEL_VOLTAGE, text, strlen(text));
            free(text);
        }
        cJSON_Delete(j);

        // Store periodically
        store_counter += VOLTAGE_POLL_INTERVAL_SEC;
        if (store_counter >= VOLTAGE_STORE_INTERVAL_SEC) {
            store_counter = 0;
            char ts[32];
            time_to_iso8601(time(NULL), ts, sizeof(ts));
            db_lock();
            store_create_voltage_reading(ts, voltage);
            db_unlock();
        }
    }
}

#define VOLTAGE_THREAD_STACK_SIZE 2048
static K_THREAD_STACK_DEFINE(voltage_stack, VOLTAGE_THREAD_STACK_SIZE);
static struct k_thread voltage_thread_data;

void voltage_monitor_start_polling(void)
{
    if (!voltage_monitor_is_available()) return;

    k_thread_create(&voltage_thread_data, voltage_stack,
                    K_THREAD_STACK_SIZEOF(voltage_stack),
                    voltage_poll_thread,
                    NULL, NULL, NULL,
                    8, 0, K_NO_WAIT);
    LOG_INF("Voltage polling started (every %ds, store every %ds)",
            VOLTAGE_POLL_INTERVAL_SEC, VOLTAGE_STORE_INTERVAL_SEC);
}
