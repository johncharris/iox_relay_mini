// WiFi AP API — uses wifi_ap service when available, stubs otherwise.
#include "wifi.h"
#include "http_server.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"
#include "services/wifi_ap.h"

#include "cJSON.h"

static int wifi_status_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    cJSON *j = cJSON_CreateObject();
    cJSON_AddBoolToObject(j, "active", wifi_ap_is_active());
    const char *ip = wifi_ap_get_ip();
    if (ip)
        cJSON_AddStringToObject(j, "ip", ip);
    else
        cJSON_AddNullToObject(j, "ip");
    cJSON_AddNumberToObject(j, "clients", wifi_ap_get_client_count());
    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static int wifi_config_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    cJSON *body = http_parse_json_body(req);
    if (!body) return 0;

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
    return http_send_result(req, true, "WiFi config saved. Reboot to apply changes.");
}

static int wifi_clients_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    cJSON *arr = cJSON_CreateArray();
    int ret = http_send_json(req, 200, arr);
    cJSON_Delete(arr);
    return ret;
}

void wifi_register_routes(void)
{
    http_server_register("/api/wifi/status", HTTP_GET, wifi_status_handler, false);
    http_server_register("/api/wifi/config", HTTP_PUT, wifi_config_handler, false);
    http_server_register("/api/wifi/clients", HTTP_GET, wifi_clients_handler, false);
}
