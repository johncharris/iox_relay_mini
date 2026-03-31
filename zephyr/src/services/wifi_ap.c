// WiFi AP service — Zephyr WiFi management API.
// Guarded by CONFIG_IOX_WIFI_AP. When disabled, provides stubs.

#include "wifi_ap.h"
#include "db/db.h"
#include "db/store.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>

#include "cJSON.h"
#include <string.h>

LOG_MODULE_REGISTER(wifi_ap, CONFIG_LOG_DEFAULT_LEVEL);

#define DEFAULT_SSID     "IOX-Relay"
#define DEFAULT_PASSWORD "ioxrelay"
#define DEFAULT_CHANNEL  1

#if IS_ENABLED(CONFIG_IOX_WIFI_AP)

#include <zephyr/net/wifi_mgmt.h>
#include <zephyr/net/net_if.h>
#include <zephyr/net/net_mgmt.h>
#include <zephyr/net/dhcpv4_server.h>

static bool s_ap_active;
static struct net_if *s_ap_iface;
static char s_ip_str[16];

static struct net_mgmt_event_callback s_wifi_cb;

static void wifi_event_handler(struct net_mgmt_event_callback *cb,
                               uint32_t mgmt_event, struct net_if *iface)
{
    if (mgmt_event == NET_EVENT_WIFI_AP_STA_CONNECTED) {
        LOG_INF("WiFi station connected");
    } else if (mgmt_event == NET_EVENT_WIFI_AP_STA_DISCONNECTED) {
        LOG_INF("WiFi station disconnected");
    }
}

int wifi_ap_init(void)
{
    char ssid[33] = DEFAULT_SSID;
    char password[64] = DEFAULT_PASSWORD;
    int channel = DEFAULT_CHANNEL;

    db_lock();
    cJSON *settings = store_get_settings();
    if (settings) {
        cJSON *s = cJSON_GetObjectItem(settings, "wifi_ap_ssid");
        if (s && s->valuestring && s->valuestring[0])
            snprintf(ssid, sizeof(ssid), "%s", s->valuestring);
        cJSON *p = cJSON_GetObjectItem(settings, "wifi_ap_password");
        if (p && p->valuestring && p->valuestring[0])
            snprintf(password, sizeof(password), "%s", p->valuestring);
        cJSON *c = cJSON_GetObjectItem(settings, "wifi_ap_channel");
        if (c && cJSON_IsNumber(c) && c->valueint >= 1 && c->valueint <= 13)
            channel = c->valueint;
    }
    db_unlock();

    // Find WiFi interface
    s_ap_iface = net_if_get_wifi(0);
    if (!s_ap_iface) {
        LOG_WRN("No WiFi interface found — AP disabled");
        return -1;
    }

    // Register event handler
    net_mgmt_init_event_callback(&s_wifi_cb, wifi_event_handler,
                                 NET_EVENT_WIFI_AP_STA_CONNECTED |
                                 NET_EVENT_WIFI_AP_STA_DISCONNECTED);
    net_mgmt_add_event_callback(&s_wifi_cb);

    // Configure AP
    struct wifi_connect_req_params params = {
        .ssid = (uint8_t *)ssid,
        .ssid_length = strlen(ssid),
        .psk = (uint8_t *)password,
        .psk_length = strlen(password),
        .channel = WIFI_CHANNEL_ANY,
        .security = WIFI_SECURITY_TYPE_PSK,
        .band = WIFI_FREQ_BAND_2_4_GHZ,
    };

    if (strlen(password) < 8) {
        params.security = WIFI_SECURITY_TYPE_NONE;
        params.psk_length = 0;
        LOG_WRN("WiFi password too short for WPA2 — running open AP");
    }

    params.channel = channel;

    int ret = net_mgmt(NET_REQUEST_WIFI_AP_ENABLE, s_ap_iface,
                       &params, sizeof(params));
    if (ret < 0) {
        LOG_ERR("Failed to enable WiFi AP: %d", ret);
        return ret;
    }

    s_ap_active = true;
    LOG_INF("WiFi AP started — SSID: %s, channel: %d", ssid, channel);
    return 0;
}

const char *wifi_ap_get_ip(void)
{
    if (!s_ap_active || !s_ap_iface) return NULL;
    struct net_if_ipv4 *ipv4 = s_ap_iface->config.ip.ipv4;
    if (!ipv4) return NULL;
    struct in_addr *addr = &ipv4->unicast[0].ipv4.address.in_addr;
    snprintf(s_ip_str, sizeof(s_ip_str), "%d.%d.%d.%d",
             addr->s4_addr[0], addr->s4_addr[1],
             addr->s4_addr[2], addr->s4_addr[3]);
    return s_ip_str;
}

bool wifi_ap_is_active(void)
{
    return s_ap_active;
}

int wifi_ap_get_client_count(void)
{
    if (!s_ap_active) return 0;
    // Zephyr doesn't provide a direct API for connected station count.
    // Would need to track via connect/disconnect events.
    return 0;
}

#else // !CONFIG_IOX_WIFI_AP

int wifi_ap_init(void)
{
    LOG_INF("WiFi AP disabled");
    return 0;
}

const char *wifi_ap_get_ip(void) { return NULL; }
bool wifi_ap_is_active(void) { return false; }
int wifi_ap_get_client_count(void) { return 0; }

#endif // CONFIG_IOX_WIFI_AP
