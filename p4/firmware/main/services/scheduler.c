#include "scheduler.h"
#include "relay_service.h"
#include "ping_monitor.h"
#include "db/db.h"
#include "db/store.h"
#include "esp_log.h"
#include "esp_timer.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "cJSON.h"
#include <string.h>
#include <stdlib.h>
#include <time.h>

static const char *TAG = "scheduler";

#define MAX_DAILY_RULES 32

typedef struct {
    int  rule_id;
    int  relay_id;
    int  action;      /* 0=cycle, 1=energize, 2=deEnergize */
    int  hour;
    int  minute;
    int  days_mask;   /* bit i = weekday i (0=Sunday) */
} daily_rule_t;

static daily_rule_t  s_daily_rules[MAX_DAILY_RULES];
static int           s_daily_count = 0;
static esp_timer_handle_t s_cron_timer = NULL;

/* ── cron tick (runs every minute) ──────────────────────────────────────── */

static void cron_tick(void *arg)
{
    time_t now = time(NULL);
    struct tm tm;
    localtime_r(&now, &tm);

    for (int i = 0; i < s_daily_count; i++) {
        daily_rule_t *r = &s_daily_rules[i];
        if (tm.tm_hour != r->hour || tm.tm_min != r->minute) continue;
        if (!(r->days_mask & (1 << tm.tm_wday))) continue;

        ESP_LOGI(TAG, "Cron: firing rule %d for relay %d action %d",
                 r->rule_id, r->relay_id, r->action);
        switch (r->action) {
        case 0: relay_cycle     (r->relay_id, TRIGGER_RULE, r->rule_id, "cron"); break;
        case 1: relay_set_state (r->relay_id, true,  TRIGGER_RULE, r->rule_id, "cron"); break;
        case 2: relay_set_state (r->relay_id, false, TRIGGER_RULE, r->rule_id, "cron"); break;
        }
    }
}

/* ── load rules ──────────────────────────────────────────────────────────── */

static void load_rules(void)
{
    /* Stop any existing ping monitors */
    ping_monitor_stop_all();
    s_daily_count = 0;

    db_lock();
    cJSON *rules = store_get_relay_rules();
    cJSON *item;
    cJSON_ArrayForEach(item, rules) {
        cJSON *dis = cJSON_GetObjectItem(item, "disabled");
        if (dis && cJSON_IsTrue(dis)) continue;
        /* Also skip if disabled is numeric 1 */
        if (dis && cJSON_IsNumber(dis) && dis->valueint != 0) continue;

        int rule_id  = cJSON_GetObjectItem(item, "id")->valueint;
        int relay_id = cJSON_GetObjectItem(item, "relay_id")->valueint;
        int action   = cJSON_GetObjectItem(item, "action")->valueint;
        int trigger  = cJSON_GetObjectItem(item, "trigger")->valueint; /* 0=daily, 1=ping */

        if (trigger == 0 && s_daily_count < MAX_DAILY_RULES) {
            daily_rule_t *r = &s_daily_rules[s_daily_count++];
            r->rule_id  = rule_id;
            r->relay_id = relay_id;
            r->action   = action;
            r->hour     = cJSON_GetObjectItem(item, "hour")->valueint;
            r->minute   = cJSON_GetObjectItem(item, "minute")->valueint;

            /* Parse days JSON array e.g. "[0,1,6]" or actual cJSON array */
            cJSON *days = cJSON_GetObjectItem(item, "days");
            r->days_mask = 0;
            if (days && cJSON_IsArray(days)) {
                cJSON *d;
                cJSON_ArrayForEach(d, days) {
                    if (cJSON_IsNumber(d) && d->valueint >= 0 && d->valueint <= 6)
                        r->days_mask |= 1 << d->valueint;
                }
            } else if (days && cJSON_IsString(days)) {
                /* Legacy: stored as JSON string "[0,1,6]" */
                const char *p = days->valuestring;
                while (*p) {
                    if (*p >= '0' && *p <= '6') r->days_mask |= 1 << (*p - '0');
                    p++;
                }
            } else {
                r->days_mask = 0x7F; /* all days */
            }
        } else if (trigger == 1) {
            /* Ping rule */
            const char *addr1 = cJSON_GetStringValue(cJSON_GetObjectItem(item, "ping_address1"));
            const char *addr2 = cJSON_GetStringValue(cJSON_GetObjectItem(item, "ping_address2"));
            int inequality    = cJSON_GetObjectItem(item, "ping_inequality")->valueint;
            int frequency     = cJSON_GetObjectItem(item, "ping_frequency")->valueint;
            int failures      = cJSON_GetObjectItem(item, "ping_failures_before_action")->valueint;
            int wait_after    = cJSON_GetObjectItem(item, "ping_wait_after_action_sec")->valueint;
            ping_monitor_add(rule_id, relay_id, action,
                             addr1 ? addr1 : "", addr2 ? addr2 : "",
                             inequality, frequency, failures, wait_after);
        }
    }
    db_unlock();

    ping_monitor_start();
    ESP_LOGI(TAG, "Loaded %d daily rules", s_daily_count);
}

/* ── public api ──────────────────────────────────────────────────────────── */

esp_err_t scheduler_init(void)
{
    load_rules();

    /* Cron timer — fires every 60 seconds, aligned to the next minute */
    esp_timer_create_args_t args = {
        .callback = cron_tick,
        .name     = "cron",
    };
    ESP_ERROR_CHECK(esp_timer_create(&args, &s_cron_timer));

    /* Calculate time until next minute boundary */
    time_t now = time(NULL);
    int secs_into_minute = now % 60;
    int delay_secs = 60 - secs_into_minute;
    esp_timer_start_once(s_cron_timer, (int64_t)delay_secs * 1000000LL);

    ESP_LOGI(TAG, "Scheduler initialised (first tick in %d s)", delay_secs);
    return ESP_OK;
}

void scheduler_reload(void)
{
    load_rules();
}

/* Reschedule cron timer for the next minute after each tick */
void scheduler_reschedule_cron(void)
{
    esp_timer_start_once(s_cron_timer, 60LL * 1000000LL);
}
