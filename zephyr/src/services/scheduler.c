/*
 * Scheduler — cron-style daily rules via k_timer.
 *
 * Ported from P4: esp_timer → k_timer, ping rules deferred to
 * CONFIG_IOX_PING_MONITOR.
 */

#include "scheduler.h"
#include "relay_service.h"
#include "db/db.h"
#include "db/store.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>

#include "cJSON.h"
#include <string.h>
#include <stdlib.h>
#include <time.h>

LOG_MODULE_REGISTER(scheduler, CONFIG_LOG_DEFAULT_LEVEL);

#define MAX_DAILY_RULES 32

typedef struct {
    int rule_id;
    int relay_id;
    int action;     // 0=cycle, 1=energize, 2=deEnergize
    int hour;
    int minute;
    int days_mask;  // bit i = weekday i (0=Sunday)
} daily_rule_t;

static daily_rule_t s_daily_rules[MAX_DAILY_RULES];
static int s_daily_count;

/* ── cron tick (runs every minute) ───────────────────────────────────────── */

static void cron_tick(struct k_timer *timer)
{
    ARG_UNUSED(timer);

    time_t now = time(NULL);
    struct tm tm;
    localtime_r(&now, &tm);

    for (int i = 0; i < s_daily_count; i++) {
        daily_rule_t *r = &s_daily_rules[i];
        if (tm.tm_hour != r->hour || tm.tm_min != r->minute) continue;
        if (!(r->days_mask & (1 << tm.tm_wday))) continue;

        LOG_INF("Cron: firing rule %d for relay %d action %d",
                r->rule_id, r->relay_id, r->action);
        switch (r->action) {
        case 0: relay_cycle(r->relay_id, TRIGGER_SCHEDULE, r->rule_id, "cron"); break;
        case 1: relay_set_state(r->relay_id, true, TRIGGER_SCHEDULE, r->rule_id, "cron"); break;
        case 2: relay_set_state(r->relay_id, false, TRIGGER_SCHEDULE, r->rule_id, "cron"); break;
        }
    }
}

static K_TIMER_DEFINE(cron_timer, cron_tick, NULL);

/* ── load rules ──────────────────────────────────────────────────────────── */

static void load_rules(void)
{
    s_daily_count = 0;

    db_lock();
    cJSON *rules = store_get_relay_rules();
    cJSON *item;
    cJSON_ArrayForEach(item, rules) {
        cJSON *dis = cJSON_GetObjectItem(item, "disabled");
        if (dis && cJSON_IsTrue(dis)) continue;
        if (dis && cJSON_IsNumber(dis) && dis->valueint != 0) continue;

        int trigger = cJSON_GetObjectItem(item, "trigger")->valueint;

        if (trigger == 0 && s_daily_count < MAX_DAILY_RULES) {
            daily_rule_t *r = &s_daily_rules[s_daily_count++];
            r->rule_id  = cJSON_GetObjectItem(item, "id")->valueint;
            r->relay_id = cJSON_GetObjectItem(item, "relay_id")->valueint;
            r->action   = cJSON_GetObjectItem(item, "action")->valueint;
            r->hour     = cJSON_GetObjectItem(item, "hour")->valueint;
            r->minute   = cJSON_GetObjectItem(item, "minute")->valueint;

            cJSON *days = cJSON_GetObjectItem(item, "days");
            r->days_mask = 0;
            if (days && cJSON_IsArray(days)) {
                cJSON *d;
                cJSON_ArrayForEach(d, days) {
                    if (cJSON_IsNumber(d) && d->valueint >= 0 && d->valueint <= 6)
                        r->days_mask |= 1 << d->valueint;
                }
            } else if (days && cJSON_IsString(days)) {
                const char *p = days->valuestring;
                while (*p) {
                    if (*p >= '0' && *p <= '6') r->days_mask |= 1 << (*p - '0');
                    p++;
                }
            } else {
                r->days_mask = 0x7F; // all days
            }
        }
        // Ping trigger rules handled by ping_monitor when CONFIG_IOX_PING_MONITOR
    }
    db_unlock();

    LOG_INF("Loaded %d daily rules", s_daily_count);
}

/* ── public api ──────────────────────────────────────────────────────────── */

int scheduler_init(void)
{
    load_rules();

    // Start cron timer — fires every 60 seconds
    k_timer_start(&cron_timer, K_SECONDS(60), K_SECONDS(60));

    LOG_INF("Scheduler initialised");
    return 0;
}

void scheduler_reload(void)
{
    load_rules();
}
