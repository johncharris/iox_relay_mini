#include "wifi.h"
#include "util/json_helpers.h"
#include "services/wifi_ap.h"
#include "db/db.h"
#include "db/store.h"
#include "esp_wifi.h"
#include "esp_log.h"
#include <string.h>

static const char *TAG = "wifi_ep";

// GET /api/wifi/status
static esp_err_t wifi_status_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    cJSON *j = cJSON_CreateObject();
    cJSON_AddBoolToObject(j, "active", wifi_ap_is_active());

    const char *ip = wifi_ap_get_ip();
    if (ip)
        cJSON_AddStringToObject(j, "ip", ip);
    else
        cJSON_AddNullToObject(j, "ip");

    cJSON_AddNumberToObject(j, "clients", wifi_ap_get_client_count());

    // Include current config from settings
    db_lock();
    cJSON *settings = store_get_settings();
    if (settings) {
        cJSON *s = cJSON_GetObjectItem(settings, "wifi_ap_ssid");
        if (s && s->valuestring)
            cJSON_AddStringToObject(j, "ssid", s->valuestring);
        cJSON *c = cJSON_GetObjectItem(settings, "wifi_ap_channel");
        if (c && cJSON_IsNumber(c))
            cJSON_AddNumberToObject(j, "channel", c->valueint);
    }
    db_unlock();

    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

// PUT /api/wifi/config  body: {"ssid": "...", "password": "...", "channel": N}
static esp_err_t wifi_config_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    cJSON *body = http_parse_json_body(req);
    if (!body) return ESP_OK;

    cJSON *updates = cJSON_CreateObject();

    cJSON *ssid = cJSON_GetObjectItem(body, "ssid");
    if (ssid && ssid->valuestring && ssid->valuestring[0])
        cJSON_AddStringToObject(updates, "wifi_ap_ssid", ssid->valuestring);

    cJSON *password = cJSON_GetObjectItem(body, "password");
    if (password && password->valuestring)
        cJSON_AddStringToObject(updates, "wifi_ap_password", password->valuestring);

    cJSON *channel = cJSON_GetObjectItem(body, "channel");
    if (channel && cJSON_IsNumber(channel) && channel->valueint >= 1 && channel->valueint <= 13)
        cJSON_AddNumberToObject(updates, "wifi_ap_channel", channel->valueint);

    db_lock();
    store_update_settings(updates);
    db_unlock();

    cJSON_Delete(updates);
    cJSON_Delete(body);

    ESP_LOGI(TAG, "WiFi AP config updated — reboot to apply");
    return http_send_result(req, true, "WiFi config saved. Reboot to apply changes.");
}

// GET /api/wifi/clients
static esp_err_t wifi_clients_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    cJSON *arr = cJSON_CreateArray();

    if (wifi_ap_is_active()) {
        wifi_sta_list_t sta_list;
        if (esp_wifi_ap_get_sta_list(&sta_list) == ESP_OK) {
            for (int i = 0; i < sta_list.num; i++) {
                cJSON *client = cJSON_CreateObject();
                char mac[18];
                snprintf(mac, sizeof(mac), "%02x:%02x:%02x:%02x:%02x:%02x",
                         sta_list.sta[i].mac[0], sta_list.sta[i].mac[1],
                         sta_list.sta[i].mac[2], sta_list.sta[i].mac[3],
                         sta_list.sta[i].mac[4], sta_list.sta[i].mac[5]);
                cJSON_AddStringToObject(client, "mac", mac);
                cJSON_AddItemToArray(arr, client);
            }
        }
    }

    esp_err_t ret = http_send_json(req, 200, arr);
    cJSON_Delete(arr);
    return ret;
}

const httpd_uri_t uri_wifi_status  = { .uri="/api/wifi/status",  .method=HTTP_GET, .handler=wifi_status_handler  };
const httpd_uri_t uri_wifi_config  = { .uri="/api/wifi/config",  .method=HTTP_PUT, .handler=wifi_config_handler  };
const httpd_uri_t uri_wifi_clients = { .uri="/api/wifi/clients", .method=HTTP_GET, .handler=wifi_clients_handler };
