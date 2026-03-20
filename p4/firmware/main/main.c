/*
 * IOX Relay P4 — Main Entry Point
 *
 * Boot sequence:
 *   1. Mount LittleFS partitions (www = webapp, data = JSON store)
 *   2. Initialise flat-file JSON store and seed default data
 *   3. Initialise Ethernet and wait for IP
 *   4. Start HTTP server (REST API + WebSocket + static files)
 *   5. Initialise relay service (GPIO)
 *   6. Initialise voltage monitor (INA226 via I2C)
 *   7. Initialise relay scheduler (cron + ping monitors)
 *   8. Initialise port forwarding service
 *
 * Core affinity:
 *   Core 0 — lwIP, Ethernet driver, HTTP server dispatch
 *   Core 1 — Relay service, scheduler, voltage monitor, ping monitor, port fwd
 */

#include "esp_log.h"
#include "esp_err.h"
#include "nvs_flash.h"
#include "esp_sntp.h"
#include "esp_littlefs.h"

#include "db/db.h"
#include "db/seed.h"
#include "api/server.h"
#include "api/ws_manager.h"
#include "services/network.h"
#include "services/relay_service.h"
#include "services/voltage_monitor.h"
#include "services/scheduler.h"
#include "services/port_fwd_service.h"

static const char *TAG = "main";

static esp_err_t mount_littlefs(const char *partition, const char *mount_point)
{
    esp_vfs_littlefs_conf_t conf = {
        .base_path              = mount_point,
        .partition_label        = partition,
        .format_if_mount_failed = true,
        .dont_mount             = false,
    };
    esp_err_t ret = esp_vfs_littlefs_register(&conf);
    if (ret != ESP_OK) {
        ESP_LOGE(TAG, "Failed to mount %s at %s: %s",
                 partition, mount_point, esp_err_to_name(ret));
    } else {
        size_t total = 0, used = 0;
        esp_littlefs_info(partition, &total, &used);
        ESP_LOGI(TAG, "LittleFS '%s' mounted at %s — %zu / %zu bytes used",
                 partition, mount_point, used, total);
    }
    return ret;
}

void app_main(void)
{
    ESP_LOGI(TAG, "IOX Relay P4 starting...");

    /* ── NVS ────────────────────────────────────────────────────────────── */
    esp_err_t ret = nvs_flash_init();
    if (ret == ESP_ERR_NVS_NO_FREE_PAGES || ret == ESP_ERR_NVS_NEW_VERSION_FOUND) {
        ESP_ERROR_CHECK(nvs_flash_erase());
        ret = nvs_flash_init();
    }
    ESP_ERROR_CHECK(ret);

    /* ── File systems ───────────────────────────────────────────────────── */
    ESP_ERROR_CHECK(mount_littlefs("www",  "/www"));
    ESP_ERROR_CHECK(mount_littlefs("data", "/data"));

    /* ── Database ───────────────────────────────────────────────────────── */
    ESP_ERROR_CHECK(db_init());
    ESP_ERROR_CHECK(db_seed());

    /* ── Network (Ethernet) ─────────────────────────────────────────────── */
    ESP_ERROR_CHECK(network_init());

    /* NTP sync */
    esp_sntp_setoperatingmode(SNTP_OPMODE_POLL);
    esp_sntp_setservername(0, "pool.ntp.org");
    esp_sntp_setservername(1, "time.cloudflare.com");
    esp_sntp_init();

    /* ── HTTP server ────────────────────────────────────────────────────── */
    httpd_handle_t server = server_start();
    if (!server) {
        ESP_LOGE(TAG, "HTTP server failed to start — halting");
        return;
    }
    ws_manager_set_server(server);

    /* ── Relay service (GPIO) — Core 1 ─────────────────────────────────── */
    ESP_ERROR_CHECK(relay_service_init());

    /* ── Voltage monitor (INA226 I2C) — Core 1 ─────────────────────────── */
    voltage_monitor_init(); /* non-fatal if hardware absent */

    /* ── Relay scheduler (cron + ping) — Core 1 ────────────────────────── */
    ESP_ERROR_CHECK(scheduler_init());

    /* ── Port forwarding service — Core 1 ──────────────────────────────── */
    port_fwd_service_init();

    ESP_LOGI(TAG, "IOX Relay P4 ready. IP: %s",
             network_get_ip() ? network_get_ip() : "(waiting)");
}
