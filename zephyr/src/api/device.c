/*
 * Device API endpoints — uptime, product-info, reboot, reset.
 */

#include "device.h"
#include "http_server.h"
#include "db/db.h"
#include "db/store.h"
#include "services/relay_service.h"
#include "util/json_helpers.h"
#include "util/time_util.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/sys/reboot.h>

#include "cJSON.h"
#include <time.h>

LOG_MODULE_REGISTER(api_device, CONFIG_LOG_DEFAULT_LEVEL);

// Uptime — kernel uptime in seconds (reliable regardless of wall clock)
static int handle_uptime(struct http_request *req)
{
    int64_t uptime_sec = k_uptime_get() / 1000;
    cJSON *j = cJSON_CreateNumber((double)uptime_sec);
    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static int handle_product_info(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    cJSON *j = cJSON_CreateObject();
    cJSON_AddStringToObject(j, "productName", "IOX Relay Mini");
    cJSON_AddStringToObject(j, "productVersion", "1.0.0");
    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static int handle_reboot(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    LOG_INF("Reboot requested via API");
    http_send_result(req, true, "Rebooting in 5 seconds");
    k_sleep(K_SECONDS(5));
    sys_reboot(0);
    return 0;
}

static int handle_reset(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    LOG_INF("Factory reset requested via API");

    db_lock();
    store_clear_events(NULL, 0);
    store_clear_relay_rules();
    store_clear_sessions();
    store_clear_port_forwards();
    store_clear_voltage_readings();
    store_clear_temperature_readings();
    store_reset_settings();
    store_reset_admin_password(
        "8c6976e5b5410415bde908bd4dee15dfb167a9c873fc4bb8a81f6f2ab448a918");
    store_clear_relays();
    db_unlock();

    relay_service_all_off();

    http_send_result(req, true, "Factory reset complete — rebooting in 5 seconds");
    k_sleep(K_SECONDS(5));
    sys_reboot(0);
    return 0;
}

void device_register_routes(void)
{
    http_server_register("/api/device/uptime", HTTP_GET, handle_uptime, false);
    http_server_register("/api/device/product-info", HTTP_GET, handle_product_info, false);
    http_server_register("/api/device/reboot", HTTP_POST, handle_reboot, false);
    http_server_register("/api/device/reset", HTTP_POST, handle_reset, false);
}
