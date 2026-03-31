/*
 * IOX Relay P4 — Main Entry Point
 *
 * Boot sequence:
 *   1. Mount LittleFS partitions (www = webapp, data = JSON store)
 *   2. Initialise flat-file JSON store and seed default data
 *   3. Initialise Ethernet (LAN8720 RMII) and wait for IP
 *   4. Initialise WiFi AP (ESP32-C6 via SDIO) + NAPT routing
 *   5. Start HTTP server (REST API + WebSocket + static files)
 *   6. Initialise relay service (GPIO)
 *   7. Initialise shared I2C bus (SDA=GPIO7, SCL=GPIO8)
 *   8. Initialise DS3231SN RTC and sync system clock
 *   9. Initialise LCD display (ST7701 MIPI-DSI + GT911 touch via I2C)
 *  10. Initialise voltage monitor (INA226 via I2C)
 *  11. Initialise temperature monitor (ESP32 internal + DS3231)
 *  12. Initialise relay scheduler (cron + ping monitors)
 *  13. Initialise port forwarding service
 *
 * Core affinity:
 *   Core 0 — lwIP, Ethernet driver, WiFi (C6 SDIO), HTTP server dispatch
 *   Core 1 — Relay service, scheduler, voltage monitor, temp monitor,
 *            ping monitor, port fwd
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
#include "services/i2c_bus.h"
#include "services/rtc_ds3231.h"
#include "services/voltage_monitor.h"
#include "services/temp_monitor.h"
#include "services/scheduler.h"
#include "services/port_fwd_service.h"
#include "services/wifi_ap.h"
#include "services/display.h"
#include "services/display_ui.h"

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

    /* ── Network (Ethernet — LAN8720 RMII) ──────────────────────────────── */
    ESP_ERROR_CHECK(network_init());

    /* ── WiFi AP (ESP32-C6 via SDIO) — non-fatal ────────────────────────── */
    if (wifi_ap_init() != ESP_OK) {
        ESP_LOGW(TAG, "WiFi AP not available — Ethernet-only mode");
    }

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

    /* ── Shared I2C bus (SDA=7, SCL=8) ─────────────────────────────────── */
    i2c_bus_init(); /* non-fatal if hardware absent */

    /* ── DS3231SN RTC — sync system clock before NTP kicks in ──────────── */
    if (i2c_bus_get_handle()) {
        if (rtc_ds3231_init() == ESP_OK) {
            rtc_ds3231_sync_to_system();
        }
    }

    /* ── LCD display (ST7701 MIPI-DSI + GT911 touch) ────────────────────── */
    if (display_init() == ESP_OK) {
        display_ui_init();
        display_ui_start();
    } else {
        ESP_LOGW(TAG, "Display not available — headless mode");
    }

    /* ── Voltage monitor (INA226 I2C) — Core 1 ─────────────────────────── */
    voltage_monitor_init(); /* non-fatal if hardware absent */

    /* ── Temperature monitor (ESP32 internal + DS3231) — Core 1 ────────── */
    temp_monitor_init();

    /* ── Relay scheduler (cron + ping) — Core 1 ────────────────────────── */
    ESP_ERROR_CHECK(scheduler_init());

    /* ── Port forwarding service — Core 1 ──────────────────────────────── */
    port_fwd_service_init();

    const char *eth_ip = network_get_ip();
    const char *wifi_ip = wifi_ap_get_ip();
    ESP_LOGI(TAG, "IOX Relay P4 ready. Ethernet: %s | WiFi AP: %s",
             eth_ip ? eth_ip : "(no link)",
             wifi_ip ? wifi_ip : "(inactive)");
}
