#include "wifi_ap.h"
#include "db/db.h"
#include "db/store.h"
#include "esp_log.h"
#include "esp_wifi.h"
#include "esp_netif.h"
#include "esp_event.h"
#if CONFIG_LWIP_IPV4_NAPT
#include "lwip/lwip_napt.h"
#endif
#include <string.h>

static const char *TAG = "wifi_ap";

#define DEFAULT_SSID     "IOX-Relay"
#define DEFAULT_PASSWORD "ioxrelay"
#define DEFAULT_CHANNEL  1
#define MAX_STATIONS     4

static bool s_ap_active = false;
static esp_netif_t *s_ap_netif = NULL;

static void wifi_event_handler(void *arg, esp_event_base_t event_base,
                               int32_t event_id, void *event_data)
{
    if (event_id == WIFI_EVENT_AP_STACONNECTED) {
        wifi_event_ap_staconnected_t *ev = (wifi_event_ap_staconnected_t *)event_data;
        ESP_LOGI(TAG, "Station connected — AID=%d", ev->aid);
    } else if (event_id == WIFI_EVENT_AP_STADISCONNECTED) {
        wifi_event_ap_stadisconnected_t *ev = (wifi_event_ap_stadisconnected_t *)event_data;
        ESP_LOGI(TAG, "Station disconnected — AID=%d", ev->aid);
    }
}

esp_err_t wifi_ap_init(void)
{
    // Read WiFi settings from store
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

    // Create default WiFi AP netif
    s_ap_netif = esp_netif_create_default_wifi_ap();
    if (!s_ap_netif) {
        ESP_LOGE(TAG, "Failed to create AP netif");
        return ESP_FAIL;
    }

    // Initialise WiFi (on ESP32-P4 this goes through esp_wifi_remote to C6)
    wifi_init_config_t cfg = WIFI_INIT_CONFIG_DEFAULT();
    esp_err_t ret = esp_wifi_init(&cfg);
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "esp_wifi_init failed: %s — WiFi AP disabled", esp_err_to_name(ret));
        return ESP_FAIL;
    }

    ESP_ERROR_CHECK(esp_event_handler_instance_register(
        WIFI_EVENT, ESP_EVENT_ANY_ID, &wifi_event_handler, NULL, NULL));

    // Configure SoftAP
    wifi_config_t wifi_config = {
        .ap = {
            .channel        = (uint8_t)channel,
            .max_connection = MAX_STATIONS,
            .authmode       = WIFI_AUTH_WPA2_PSK,
            .pmf_cfg        = { .required = true },
        },
    };
    strlcpy((char *)wifi_config.ap.ssid, ssid, sizeof(wifi_config.ap.ssid));
    wifi_config.ap.ssid_len = strlen(ssid);
    strlcpy((char *)wifi_config.ap.password, password, sizeof(wifi_config.ap.password));

    // If password is too short for WPA2, fall back to open
    if (strlen(password) < 8) {
        wifi_config.ap.authmode = WIFI_AUTH_OPEN;
        wifi_config.ap.password[0] = '\0';
        ESP_LOGW(TAG, "WiFi password too short for WPA2 — running open AP");
    }

    ESP_ERROR_CHECK(esp_wifi_set_mode(WIFI_MODE_AP));
    ESP_ERROR_CHECK(esp_wifi_set_config(WIFI_IF_AP, &wifi_config));

    ret = esp_wifi_start();
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "esp_wifi_start failed: %s — WiFi AP disabled", esp_err_to_name(ret));
        return ESP_FAIL;
    }

    s_ap_active = true;

#if CONFIG_LWIP_IPV4_NAPT
    // Enable NAPT so WiFi clients can reach the Ethernet network
    esp_netif_ip_info_t ip_info;
    if (esp_netif_get_ip_info(s_ap_netif, &ip_info) == ESP_OK) {
        ip_napt_enable(ip_info.ip.addr, 1);
        ESP_LOGI(TAG, "NAPT enabled on AP interface");
    }
#endif

    ESP_LOGI(TAG, "WiFi AP started — SSID: %s, channel: %d", ssid, channel);
    return ESP_OK;
}

const char *wifi_ap_get_ip(void)
{
    static char ip_str[16];
    if (!s_ap_active || !s_ap_netif) return NULL;

    esp_netif_ip_info_t ip_info;
    if (esp_netif_get_ip_info(s_ap_netif, &ip_info) == ESP_OK) {
        snprintf(ip_str, sizeof(ip_str), IPSTR, IP2STR(&ip_info.ip));
        return ip_str;
    }
    return NULL;
}

bool wifi_ap_is_active(void)
{
    return s_ap_active;
}

int wifi_ap_get_client_count(void)
{
    if (!s_ap_active) return 0;

    wifi_sta_list_t sta_list;
    if (esp_wifi_ap_get_sta_list(&sta_list) == ESP_OK) {
        return sta_list.num;
    }
    return 0;
}
