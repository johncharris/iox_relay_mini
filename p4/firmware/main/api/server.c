#include "server.h"
#include "auth.h"
#include "relays.h"
#include "relay_rules.h"
#include "relay_events.h"
#include "settings.h"
#include "time_api.h"
#include "device.h"
#include "iox_net.h"
#include "port_fwd.h"
#include "ping_watch.h"
#include "device_metric.h"
#include "voltage_hist.h"
#include "temperature.h"
#include "wifi.h"
#include "static_files.h"
#include "esp_log.h"
#include <string.h>

static const char *TAG = "server";

// Captive portal handler — Android/iOS check these URLs to detect internet.
// Returning 204 tells the OS "connectivity is fine", preventing the
// "no internet" warning that causes phones to prefer cellular data.
static esp_err_t captive_portal_handler(httpd_req_t *req)
{
    httpd_resp_set_status(req, "204 No Content");
    httpd_resp_send(req, NULL, 0);
    return ESP_OK;
}

// Android connectivity check
static const httpd_uri_t uri_captive_generate204 = {
    .uri      = "/generate_204",
    .method   = HTTP_GET,
    .handler  = captive_portal_handler,
};

// Android alternate connectivity check
static const httpd_uri_t uri_captive_gen204 = {
    .uri      = "/gen_204",
    .method   = HTTP_GET,
    .handler  = captive_portal_handler,
};

// Apple connectivity check — expects 200 with "Success" body
static esp_err_t apple_captive_handler(httpd_req_t *req)
{
    httpd_resp_set_type(req, "text/html");
    httpd_resp_sendstr(req, "<HTML><HEAD><TITLE>Success</TITLE></HEAD><BODY>Success</BODY></HTML>");
    return ESP_OK;
}

static const httpd_uri_t uri_captive_apple = {
    .uri      = "/hotspot-detect.html",
    .method   = HTTP_GET,
    .handler  = apple_captive_handler,
};

// CORS preflight handler — responds to OPTIONS on any /api/ path
static esp_err_t cors_options_handler(httpd_req_t *req)
{
    httpd_resp_set_hdr(req, "Access-Control-Allow-Origin", "*");
    httpd_resp_set_hdr(req, "Access-Control-Allow-Methods", "GET, POST, PUT, PATCH, DELETE, OPTIONS");
    httpd_resp_set_hdr(req, "Access-Control-Allow-Headers", "Content-Type, Authorization");
    httpd_resp_set_hdr(req, "Access-Control-Max-Age", "86400");
    httpd_resp_set_status(req, "204 No Content");
    httpd_resp_send(req, NULL, 0);
    return ESP_OK;
}

static const httpd_uri_t uri_cors_options = {
    .uri      = "/api/*",
    .method   = HTTP_OPTIONS,
    .handler  = cors_options_handler,
};

httpd_handle_t server_start(void)
{
    httpd_config_t config = HTTPD_DEFAULT_CONFIG();
    config.max_uri_handlers = 56;
    config.stack_size        = 8192;
    config.task_priority     = tskIDLE_PRIORITY + 5;
    config.core_id           = 0;   /* Core 0: network I/O */
    config.max_open_sockets  = 16;
    config.uri_match_fn      = httpd_uri_match_wildcard;
    config.lru_purge_enable  = true;

    httpd_handle_t server = NULL;
    if (httpd_start(&server, &config) != ESP_OK) {
        ESP_LOGE(TAG, "Failed to start HTTP server");
        return NULL;
    }

    /* Captive portal — prevent phones from flagging "no internet" */
    httpd_register_uri_handler(server, &uri_captive_generate204);
    httpd_register_uri_handler(server, &uri_captive_gen204);
    httpd_register_uri_handler(server, &uri_captive_apple);

    /* CORS preflight */
    httpd_register_uri_handler(server, &uri_cors_options);

    /* Auth */
    httpd_register_uri_handler(server, &uri_auth_login);
    httpd_register_uri_handler(server, &uri_auth_logout);
    httpd_register_uri_handler(server, &uri_auth_validate);
    httpd_register_uri_handler(server, &uri_auth_change_password);

    /* Relays */
    httpd_register_uri_handler(server, &uri_relays_get_all);
    httpd_register_uri_handler(server, &uri_relays_get_by_number);
    httpd_register_uri_handler(server, &uri_relays_update);
    httpd_register_uri_handler(server, &uri_relays_post);
    httpd_register_uri_handler(server, &uri_relays_ws);

    /* Relay rules */
    httpd_register_uri_handler(server, &uri_rules_get_all);
    httpd_register_uri_handler(server, &uri_rules_create);
    httpd_register_uri_handler(server, &uri_rules_update);
    httpd_register_uri_handler(server, &uri_rules_delete);

    /* Relay events */
    httpd_register_uri_handler(server, &uri_events_get);
    httpd_register_uri_handler(server, &uri_events_clear);

    /* Settings */
    httpd_register_uri_handler(server, &uri_settings_get);
    httpd_register_uri_handler(server, &uri_settings_set_general);
    httpd_register_uri_handler(server, &uri_settings_set_smtp);
    httpd_register_uri_handler(server, &uri_settings_test_smtp);

    /* Time */
    httpd_register_uri_handler(server, &uri_time_get);
    httpd_register_uri_handler(server, &uri_time_set_timezone);
    httpd_register_uri_handler(server, &uri_time_set_clock);

    /* Device */
    httpd_register_uri_handler(server, &uri_device_uptime);
    httpd_register_uri_handler(server, &uri_device_product_info);
    httpd_register_uri_handler(server, &uri_device_reboot);
    httpd_register_uri_handler(server, &uri_device_reset);

    /* IOX Net (stubs) */
    httpd_register_uri_handler(server, &uri_iox_net_status);
    httpd_register_uri_handler(server, &uri_iox_net_start);
    httpd_register_uri_handler(server, &uri_iox_net_stop);
    httpd_register_uri_handler(server, &uri_iox_net_disable);
    httpd_register_uri_handler(server, &uri_iox_net_enable);

    /* Port forwarding */
    httpd_register_uri_handler(server, &uri_port_fwd_list);
    httpd_register_uri_handler(server, &uri_port_fwd_create);
    httpd_register_uri_handler(server, &uri_port_fwd_update);
    httpd_register_uri_handler(server, &uri_port_fwd_delete);
    httpd_register_uri_handler(server, &uri_port_fwd_toggle);

    /* Ping watch */
    httpd_register_uri_handler(server, &uri_ping_recent);
    httpd_register_uri_handler(server, &uri_ping_ws);

    /* Device metric (voltage WebSocket) */
    httpd_register_uri_handler(server, &uri_device_metric_ws);

    /* Voltage history */
    httpd_register_uri_handler(server, &uri_voltage_history);
    httpd_register_uri_handler(server, &uri_voltage_history_csv);

    /* Temperature + RTC */
    httpd_register_uri_handler(server, &uri_temperature_current);
    httpd_register_uri_handler(server, &uri_temperature_history);
    httpd_register_uri_handler(server, &uri_rtc_get_time);
    httpd_register_uri_handler(server, &uri_rtc_sync);
    httpd_register_uri_handler(server, &uri_temperature_ws);

    /* WiFi AP */
    httpd_register_uri_handler(server, &uri_wifi_status);
    httpd_register_uri_handler(server, &uri_wifi_config);
    httpd_register_uri_handler(server, &uri_wifi_clients);

    /* Static files — catch-all, must be last */
    httpd_register_uri_handler(server, &uri_static_files);

    ESP_LOGI(TAG, "HTTP server started on port 80");
    return server;
}
