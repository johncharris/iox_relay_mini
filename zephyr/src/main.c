/*
 * IOX Relay Mini — Zephyr Main Entry Point
 *
 * Boot sequence:
 *   1. Mount LittleFS on /data (storage_partition)
 *   2. Initialise flat-file JSON store and seed default data
 *   3. Start networking (DHCP)
 *   4. Register API routes and start HTTP server
 */

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/fs/fs.h>
#include <zephyr/fs/littlefs.h>
#include <zephyr/storage/flash_map.h>
#include <zephyr/net/net_if.h>
#include <zephyr/net/net_mgmt.h>
#include <zephyr/net/dhcpv4.h>

#include <psa/crypto.h>

#include "db/db.h"
#include "db/seed.h"
#include "api/http_server.h"
#include "api/ws_manager.h"
#include "api/auth.h"
#include "api/device.h"
#include "api/relays.h"
#include "api/relay_rules.h"
#include "api/relay_events.h"
#include "api/settings.h"
#include "api/time_api.h"
#include "api/iox_net.h"
#include "api/port_fwd.h"
#include "api/ping_watch.h"
#include "api/device_metric.h"
#include "api/voltage_hist.h"
#include "api/temperature.h"
#include "api/wifi.h"
#include "api/static_files.h"
#include "services/relay_service.h"
#include "services/scheduler.h"
#include "services/voltage_monitor.h"
#include "services/temp_monitor.h"
#include "services/ping_monitor.h"
#include "services/port_fwd_service.h"
#include "services/wifi_ap.h"

LOG_MODULE_REGISTER(main, CONFIG_LOG_DEFAULT_LEVEL);

/* Network address event signalling */
static K_SEM_DEFINE(got_addr, 0, 1);
static struct net_mgmt_event_callback addr_cb;

static void ipv4_addr_handler(struct net_mgmt_event_callback *cb,
                               uint64_t mgmt_event, struct net_if *iface)
{
    if (mgmt_event == NET_EVENT_IPV4_ADDR_ADD) {
        k_sem_give(&got_addr);
    }
}

/* LittleFS mount for /data on storage_partition (JSON store, read-write) */
FS_LITTLEFS_DECLARE_DEFAULT_CONFIG(data_fs_cfg);

static struct fs_mount_t data_mount = {
    .type = FS_LITTLEFS,
    .fs_data = &data_fs_cfg,
    .storage_dev = (void *)FIXED_PARTITION_ID(storage_partition),
    .mnt_point = "/data",
};

/* LittleFS mount for /www on www_partition (webapp, read-only) */
FS_LITTLEFS_DECLARE_DEFAULT_CONFIG(www_fs_cfg);

static struct fs_mount_t www_mount = {
    .type = FS_LITTLEFS,
    .fs_data = &www_fs_cfg,
    .storage_dev = (void *)FIXED_PARTITION_ID(www_partition),
    .mnt_point = "/www",
};

static int mount_filesystems(void)
{
    int ret = fs_mount(&data_mount);
    if (ret != 0) {
        LOG_ERR("Failed to mount /data: %d", ret);
        return ret;
    }

    struct fs_statvfs stat;
    ret = fs_statvfs("/data", &stat);
    if (ret == 0) {
        LOG_INF("LittleFS /data — %lu/%lu blocks free",
                stat.f_bfree, stat.f_blocks);
    }

    ret = fs_mount(&www_mount);
    if (ret != 0) {
        LOG_WRN("Failed to mount /www: %d (webapp not available)", ret);
        return 0;  // non-fatal, device still works via API
    }

    ret = fs_statvfs("/www", &stat);
    if (ret == 0) {
        LOG_INF("LittleFS /www — %lu/%lu blocks free",
                stat.f_bfree, stat.f_blocks);
    }
    return 0;
}

#if defined(CONFIG_FAT_FILESYSTEM_ELM)
/* FAT mount for SD card — webapp static files */
#include <ff.h>
#include <zephyr/storage/disk_access.h>

static FATFS sd_fat_fs;

static struct fs_mount_t sd_mount = {
    .type = FS_FATFS,
    .fs_data = &sd_fat_fs,
    .mnt_point = "/SD:",
};

static int mount_www_fs(void)
{
    int ret;

    // Debug: try explicit disk init before mount
    ret = disk_access_init("SD");
    LOG_INF("disk_access_init(\"SD\") = %d", ret);

    // SD card may need time after power-on; retry a few times
    for (int attempt = 0; attempt < 5; attempt++) {
        ret = fs_mount(&sd_mount);
        if (ret == 0) {
            break;
        }
        LOG_WRN("SD mount attempt %d failed: %d", attempt + 1, ret);
        k_msleep(200);
    }
    if (ret != 0) {
        LOG_WRN("Failed to mount SD card (webapp not available)");
        return ret;
    }

    struct fs_statvfs stat;
    ret = fs_statvfs("/SD:", &stat);
    if (ret == 0) {
        LOG_INF("SD card mounted at /SD: — %lu/%lu blocks free",
                stat.f_bfree, stat.f_blocks);
    }
    return 0;
}
#endif

int main(void)
{
    LOG_INF("IOX Relay Mini (Zephyr) starting...");

    /* Mount filesystems */
    int ret = mount_filesystems();
    if (ret != 0) {
        LOG_ERR("Cannot mount /data — halting");
        return ret;
    }

#if defined(CONFIG_FAT_FILESYSTEM_ELM)
    mount_www_fs();
#endif

    /* PSA Crypto (needed for SHA-256 in auth) */
    psa_status_t psa_ret = psa_crypto_init();
    if (psa_ret != PSA_SUCCESS) {
        LOG_ERR("Failed to init PSA crypto: %d", psa_ret);
        return -1;
    }

    /* Database */
    ret = db_init();
    if (ret != 0) {
        LOG_ERR("Failed to initialise store: %d", ret);
        return ret;
    }

    ret = db_seed();
    if (ret != 0) {
        LOG_ERR("Failed to seed database: %d", ret);
        return ret;
    }

    LOG_INF("Data layer initialised");

    /* WebSocket manager */
    ws_manager_init();

    /* Relay service (GPIO stubs on native_sim) */
    relay_service_init();

    /* Sensor monitors */
    voltage_monitor_init();
    temp_monitor_init();

    /* Scheduler (cron rules) */
    scheduler_init();

    /* WiFi AP (if available) */
    wifi_ap_init();

    /* Port forwarding */
    port_fwd_service_init();

    /* Register API routes (order matters — more specific before wildcards) */
    auth_register_routes();
    device_register_routes();
    relays_register_routes();
    relay_rules_register_routes();
    relay_events_register_routes();
    settings_register_routes();
    time_api_register_routes();
    iox_net_register_routes();
    port_fwd_register_routes();
    ping_watch_register_routes();
    device_metric_register_routes();
    voltage_hist_register_routes();
    temperature_register_routes();
    wifi_register_routes();
    static_files_register_routes(); // catch-all, must be last

    /* Register for IPv4 address assignment event, then start DHCP */
    net_mgmt_init_event_callback(&addr_cb, ipv4_addr_handler,
                                 NET_EVENT_IPV4_ADDR_ADD);
    net_mgmt_add_event_callback(&addr_cb);

    struct net_if *iface = net_if_get_default();
    if (iface) {
        net_dhcpv4_start(iface);
    }

    LOG_INF("Waiting for network...");
    if (k_sem_take(&got_addr, K_SECONDS(30)) == 0) {
        if (iface) {
            struct in_addr *addr =
                net_if_ipv4_get_global_addr(iface, NET_ADDR_PREFERRED);
            if (addr) {
                char addr_str[NET_IPV4_ADDR_LEN];
                net_addr_ntop(AF_INET, addr, addr_str, sizeof(addr_str));
                LOG_INF("Network ready — IP: %s", addr_str);
            }
        }
    } else {
        LOG_WRN("No IP address after 30s — starting server on 0.0.0.0 anyway");
    }

    /* Start Zephyr HTTP server (port configured via HTTP_SERVICE_DEFINE) */
    int srv_ret = http_server_start();
    if (srv_ret != 0) {
        LOG_ERR("Failed to start HTTP server: %d", srv_ret);
        return srv_ret;
    }

    /* Start sensor polling threads (after server is up) */
    voltage_monitor_start_polling();
    temp_monitor_start_polling();

    LOG_INF("IOX Relay Mini ready");

    /* Keep main thread alive (server runs in its own thread) */
    while (1) {
        k_sleep(K_SECONDS(60));
    }

    return 0;
}
