// Display UI — read-only status dashboard styled like the IOX Relay web app
//
// Layout (480x800 portrait):
//   Header bar      — device name, Ethernet IP, WiFi AP status
//   Relay cards     — 2x2 grid showing relay state and name
//   Metrics section — voltage, temperature, uptime, active rules

#include "display_ui.h"
#include "esp_log.h"
#include "esp_timer.h"
#include "esp_lv_adapter.h"
#include "cJSON.h"

#include "db/store.h"
#include "services/network.h"
#include "services/wifi_ap.h"
#include "services/relay_service.h"
#include "services/voltage_monitor.h"
#include "services/temp_monitor.h"

static const char *TAG = "display_ui";

// ── Colors (matching web app dark theme) ────────────────────────────────────

#define COL_BG          lv_color_hex(0x1a1f2e)
#define COL_CARD_BG     lv_color_hex(0x252b3b)
#define COL_HEADER      lv_color_hex(0x01589B)
#define COL_ACCENT      lv_color_hex(0x3b82f6)
#define COL_TEXT_PRI    lv_color_hex(0xffffff)
#define COL_TEXT_SEC    lv_color_hex(0x9ca3af)
#define COL_RELAY_OFF   lv_color_hex(0x6b7280)
#define COL_RELAY_ON    lv_color_hex(0x16a34a)
#define COL_DIVIDER     lv_color_hex(0x374151)
#define COL_METRIC_BG   lv_color_hex(0x1f2537)

// ── Layout constants ────────────────────────────────────────────────────────

#define SCREEN_W        480
#define SCREEN_H        800
#define HEADER_H        130
#define CARD_GAP        12
#define CARD_W          ((SCREEN_W - CARD_GAP * 3) / 2)   // ~216
#define CARD_H          160
#define CARD_GRID_TOP   (HEADER_H + 16)
#define METRICS_TOP     (CARD_GRID_TOP + CARD_H * 2 + CARD_GAP * 3 + 8)
#define MAX_RELAYS      4

#define REFRESH_MS      2000

// ── Widget references for refresh ────────────���──────────────────────────────

static lv_obj_t *lbl_eth_ip;
static lv_obj_t *lbl_wifi_status;
static lv_obj_t *lbl_voltage;
static lv_obj_t *lbl_temperature;
static lv_obj_t *lbl_uptime;
static lv_obj_t *lbl_rules;

typedef struct {
    lv_obj_t *card;
    lv_obj_t *lbl_state;
    lv_obj_t *lbl_name;
    lv_obj_t *indicator;
    int       relay_id;
    char      name[32];
} relay_card_t;

static relay_card_t relay_cards[MAX_RELAYS];
static int relay_count;

static esp_timer_handle_t s_refresh_timer;

// ── Helpers ─────────────────────────────────────────────────────────────────

static void format_uptime(char *buf, size_t len)
{
    int64_t us = esp_timer_get_time();
    int secs = (int)(us / 1000000);
    int days = secs / 86400; secs %= 86400;
    int hrs  = secs / 3600;  secs %= 3600;
    int mins = secs / 60;
    if (days > 0)
        snprintf(buf, len, "%dd %dh %dm", days, hrs, mins);
    else if (hrs > 0)
        snprintf(buf, len, "%dh %dm", hrs, mins);
    else
        snprintf(buf, len, "%dm %ds", mins, secs % 60);
}

static int count_active_rules(void)
{
    int count = 0;
    store_lock();
    cJSON *rules = store_get_relay_rules();
    if (rules) {
        cJSON *r;
        cJSON_ArrayForEach(r, rules) {
            cJSON *enabled = cJSON_GetObjectItem(r, "enabled");
            if (cJSON_IsTrue(enabled)) count++;
        }
    }
    store_unlock();
    return count;
}

// ── Build UI ───────────────────────────────────────���────────────────────────

static lv_obj_t *make_card(lv_obj_t *parent, int x, int y, int w, int h)
{
    lv_obj_t *card = lv_obj_create(parent);
    lv_obj_set_size(card, w, h);
    lv_obj_set_pos(card, x, y);
    lv_obj_set_style_bg_color(card, COL_CARD_BG, 0);
    lv_obj_set_style_bg_opa(card, LV_OPA_COVER, 0);
    lv_obj_set_style_border_width(card, 0, 0);
    lv_obj_set_style_radius(card, 12, 0);
    lv_obj_set_style_pad_all(card, 12, 0);
    lv_obj_clear_flag(card, LV_OBJ_FLAG_SCROLLABLE);
    return card;
}

static void build_header(lv_obj_t *scr)
{
    lv_obj_t *hdr = lv_obj_create(scr);
    lv_obj_set_size(hdr, SCREEN_W, HEADER_H);
    lv_obj_set_pos(hdr, 0, 0);
    lv_obj_set_style_bg_color(hdr, COL_HEADER, 0);
    lv_obj_set_style_bg_opa(hdr, LV_OPA_COVER, 0);
    lv_obj_set_style_border_width(hdr, 0, 0);
    lv_obj_set_style_radius(hdr, 0, 0);
    lv_obj_set_style_pad_left(hdr, 20, 0);
    lv_obj_set_style_pad_top(hdr, 16, 0);
    lv_obj_clear_flag(hdr, LV_OBJ_FLAG_SCROLLABLE);

    // Device name
    lv_obj_t *title = lv_label_create(hdr);
    lv_label_set_text(title, "IOX Relay");
    lv_obj_set_style_text_font(title, &lv_font_montserrat_24, 0);
    lv_obj_set_style_text_color(title, COL_TEXT_PRI, 0);
    lv_obj_set_pos(title, 0, 0);

    // Ethernet IP line
    lbl_eth_ip = lv_label_create(hdr);
    lv_label_set_text(lbl_eth_ip, "Ethernet: --");
    lv_obj_set_style_text_font(lbl_eth_ip, &lv_font_montserrat_16, 0);
    lv_obj_set_style_text_color(lbl_eth_ip, lv_color_hex(0xbfdbfe), 0);
    lv_obj_set_pos(lbl_eth_ip, 0, 36);

    // WiFi AP status line
    lbl_wifi_status = lv_label_create(hdr);
    lv_label_set_text(lbl_wifi_status, "WiFi AP: --");
    lv_obj_set_style_text_font(lbl_wifi_status, &lv_font_montserrat_14, 0);
    lv_obj_set_style_text_color(lbl_wifi_status, lv_color_hex(0x93c5fd), 0);
    lv_obj_set_pos(lbl_wifi_status, 0, 62);
}

static void build_relay_cards(lv_obj_t *scr)
{
    // Read relay names from store once
    relay_count = 0;
    store_lock();
    cJSON *relays = store_get_relays();
    if (relays) {
        cJSON *r;
        cJSON_ArrayForEach(r, relays) {
            if (relay_count >= MAX_RELAYS) break;
            relay_card_t *rc = &relay_cards[relay_count];
            cJSON *jid   = cJSON_GetObjectItem(r, "id");
            cJSON *jname = cJSON_GetObjectItem(r, "name");
            rc->relay_id = jid ? jid->valueint : (relay_count + 1);
            const char *name = (jname && jname->valuestring) ? jname->valuestring : "Relay";
            snprintf(rc->name, sizeof(rc->name), "%s", name);
            relay_count++;
        }
    }
    store_unlock();

    for (int i = 0; i < relay_count; i++) {
        int col = i % 2;
        int row = i / 2;
        int x = CARD_GAP + col * (CARD_W + CARD_GAP);
        int y = CARD_GRID_TOP + row * (CARD_H + CARD_GAP);

        relay_card_t *rc = &relay_cards[i];
        rc->card = make_card(scr, x, y, CARD_W, CARD_H);

        // State indicator circle
        rc->indicator = lv_obj_create(rc->card);
        lv_obj_set_size(rc->indicator, 16, 16);
        lv_obj_set_style_radius(rc->indicator, LV_RADIUS_CIRCLE, 0);
        lv_obj_set_style_bg_color(rc->indicator, COL_RELAY_OFF, 0);
        lv_obj_set_style_bg_opa(rc->indicator, LV_OPA_COVER, 0);
        lv_obj_set_style_border_width(rc->indicator, 0, 0);
        lv_obj_set_pos(rc->indicator, 0, 0);

        // Relay name
        rc->lbl_name = lv_label_create(rc->card);
        lv_label_set_text(rc->lbl_name, rc->name);
        lv_obj_set_style_text_font(rc->lbl_name, &lv_font_montserrat_20, 0);
        lv_obj_set_style_text_color(rc->lbl_name, COL_TEXT_PRI, 0);
        lv_obj_set_pos(rc->lbl_name, 24, -2);

        // State text
        rc->lbl_state = lv_label_create(rc->card);
        lv_label_set_text(rc->lbl_state, "OFF");
        lv_obj_set_style_text_font(rc->lbl_state, &lv_font_montserrat_24, 0);
        lv_obj_set_style_text_color(rc->lbl_state, COL_RELAY_OFF, 0);
        lv_obj_align(rc->lbl_state, LV_ALIGN_CENTER, 0, 16);
    }
}

static lv_obj_t *make_metric_row(lv_obj_t *parent, const char *icon, int y)
{
    lv_obj_t *icon_lbl = lv_label_create(parent);
    lv_label_set_text(icon_lbl, icon);
    lv_obj_set_style_text_font(icon_lbl, &lv_font_montserrat_16, 0);
    lv_obj_set_style_text_color(icon_lbl, COL_ACCENT, 0);
    lv_obj_set_pos(icon_lbl, 20, y);

    lv_obj_t *val = lv_label_create(parent);
    lv_label_set_text(val, "--");
    lv_obj_set_style_text_font(val, &lv_font_montserrat_16, 0);
    lv_obj_set_style_text_color(val, COL_TEXT_PRI, 0);
    lv_obj_set_pos(val, 48, y);
    return val;
}

static void build_metrics(lv_obj_t *scr)
{
    // Divider line
    lv_obj_t *div = lv_obj_create(scr);
    lv_obj_set_size(div, SCREEN_W - 32, 1);
    lv_obj_set_pos(div, 16, METRICS_TOP - 8);
    lv_obj_set_style_bg_color(div, COL_DIVIDER, 0);
    lv_obj_set_style_bg_opa(div, LV_OPA_COVER, 0);
    lv_obj_set_style_border_width(div, 0, 0);
    lv_obj_set_style_radius(div, 0, 0);
    lv_obj_clear_flag(div, LV_OBJ_FLAG_SCROLLABLE);

    // Metrics panel
    lv_obj_t *panel = lv_obj_create(scr);
    lv_obj_set_size(panel, SCREEN_W - 24, SCREEN_H - METRICS_TOP - 12);
    lv_obj_set_pos(panel, 12, METRICS_TOP);
    lv_obj_set_style_bg_color(panel, COL_METRIC_BG, 0);
    lv_obj_set_style_bg_opa(panel, LV_OPA_COVER, 0);
    lv_obj_set_style_border_width(panel, 0, 0);
    lv_obj_set_style_radius(panel, 12, 0);
    lv_obj_set_style_pad_all(panel, 0, 0);
    lv_obj_clear_flag(panel, LV_OBJ_FLAG_SCROLLABLE);

    int row_h = 36;
    int start_y = 16;

    // Using simple text symbols instead of LV_SYMBOL since we don't need icon fonts
    lbl_voltage     = make_metric_row(panel, "V", start_y);
    lbl_temperature = make_metric_row(panel, "T", start_y + row_h);
    lbl_uptime      = make_metric_row(panel, "U", start_y + row_h * 2);
    lbl_rules       = make_metric_row(panel, "R", start_y + row_h * 3);
}

// ── Refresh ──────���──────────────────────────────────────────────────────────

static void refresh_ui(void)
{
    char buf[64];

    // Ethernet IP
    const char *eth_ip = network_get_ip();
    snprintf(buf, sizeof(buf), "Ethernet: %s", eth_ip ? eth_ip : "No link");
    lv_label_set_text(lbl_eth_ip, buf);

    // WiFi AP
    if (wifi_ap_is_active()) {
        int clients = wifi_ap_get_client_count();
        const char *ap_ip = wifi_ap_get_ip();
        snprintf(buf, sizeof(buf), "WiFi AP: %s (%d client%s)",
                 ap_ip ? ap_ip : "192.168.4.1",
                 clients, clients == 1 ? "" : "s");
    } else {
        snprintf(buf, sizeof(buf), "WiFi AP: Inactive");
    }
    lv_label_set_text(lbl_wifi_status, buf);

    // Relay cards
    for (int i = 0; i < relay_count; i++) {
        relay_card_t *rc = &relay_cards[i];
        bool on = relay_get_state(rc->relay_id);

        lv_label_set_text(rc->lbl_state, on ? "ON" : "OFF");
        lv_obj_set_style_text_color(rc->lbl_state,
                                    on ? COL_RELAY_ON : COL_RELAY_OFF, 0);
        lv_obj_set_style_bg_color(rc->indicator,
                                  on ? COL_RELAY_ON : COL_RELAY_OFF, 0);
    }

    // Voltage
    float volts = voltage_monitor_get_latest();
    if (volts > 0.01f)
        snprintf(buf, sizeof(buf), "Voltage: %.1f V", volts);
    else
        snprintf(buf, sizeof(buf), "Voltage: --");
    lv_label_set_text(lbl_voltage, buf);

    // Temperature
    float t_int = temp_monitor_get_internal();
    float t_rtc = temp_monitor_get_rtc();
    if (t_int > 0.01f && t_rtc > 0.01f)
        snprintf(buf, sizeof(buf), "CPU: %.0f C  /  RTC: %.0f C", t_int, t_rtc);
    else if (t_int > 0.01f)
        snprintf(buf, sizeof(buf), "CPU: %.0f C", t_int);
    else
        snprintf(buf, sizeof(buf), "Temp: --");
    lv_label_set_text(lbl_temperature, buf);

    // Uptime
    char uptime_str[32];
    format_uptime(uptime_str, sizeof(uptime_str));
    snprintf(buf, sizeof(buf), "Uptime: %s", uptime_str);
    lv_label_set_text(lbl_uptime, buf);

    // Active rules
    int active = count_active_rules();
    snprintf(buf, sizeof(buf), "Rules: %d active", active);
    lv_label_set_text(lbl_rules, buf);
}

static void refresh_timer_cb(void *arg)
{
    (void)arg;
    esp_lv_adapter_lock(-1);
    refresh_ui();
    esp_lv_adapter_unlock();
}

// ── Public API ────────────────────────────────────────���─────────────────────

void display_ui_init(void)
{
    esp_lv_adapter_lock(-1);

    lv_obj_t *scr = lv_scr_act();
    lv_obj_set_style_bg_color(scr, COL_BG, 0);
    lv_obj_set_style_bg_opa(scr, LV_OPA_COVER, 0);
    lv_obj_clear_flag(scr, LV_OBJ_FLAG_SCROLLABLE);

    build_header(scr);
    build_relay_cards(scr);
    build_metrics(scr);

    // Initial data fill
    refresh_ui();

    esp_lv_adapter_unlock();

    ESP_LOGI(TAG, "Status UI built");
}

void display_ui_start(void)
{
    const esp_timer_create_args_t timer_args = {
        .callback        = refresh_timer_cb,
        .name            = "disp_refresh",
        .skip_unhandled_events = true,
    };
    ESP_ERROR_CHECK(esp_timer_create(&timer_args, &s_refresh_timer));
    ESP_ERROR_CHECK(esp_timer_start_periodic(s_refresh_timer, REFRESH_MS * 1000));
    ESP_LOGI(TAG, "Display refresh started (%d ms)", REFRESH_MS);
}
