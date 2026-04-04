#include "seed.h"
#include "db.h"
#include "store.h"

#include <zephyr/logging/log.h>
#include <psa/crypto.h>
#include "cJSON.h"
#include <stdio.h>
#include <string.h>
#include <time.h>

LOG_MODULE_REGISTER(seed, CONFIG_LOG_DEFAULT_LEVEL);

/* Relay GPIO pins — placeholder values, real pins come from devicetree */
static const int RELAY_GPIO_PINS[4] = {20, 21, 24, 25};

static void sha256_hex(const char *input, char out_hex[65])
{
    unsigned char hash[32];
    size_t hash_len = 0;
    psa_status_t status = psa_hash_compute(PSA_ALG_SHA_256,
                     (const uint8_t *)input, strlen(input),
                     hash, sizeof(hash), &hash_len);
    if (status != PSA_SUCCESS) {
        LOG_ERR("psa_hash_compute failed: %d", status);
    }
    for (int i = 0; i < 32; i++) {
        snprintf(out_hex + i * 2, 3, "%02x", hash[i]);
    }
    out_hex[64] = '\0';
}

int db_seed(void)
{
    db_lock();

    char now[32];
    time_t t = time(NULL);
    struct tm tm_info;
    gmtime_r(&t, &tm_info);
    strftime(now, sizeof(now), "%Y-%m-%dT%H:%M:%SZ", &tm_info);

    /* admin user */
    if (cJSON_GetArraySize(store_get_users()) == 0) {
        char pw_hash[65];
        sha256_hex("admin", pw_hash);
        store_create_user("admin", pw_hash, now);
        LOG_INF("Seeded default admin user (hash=%.16s...)", pw_hash);
    }

    /* relays */
    if (cJSON_GetArraySize(store_get_relays()) == 0) {
        const char *names[4] = {"Relay 1", "Relay 2", "Relay 3", "Relay 4"};
        for (int i = 0; i < 4; i++) {
            cJSON *r = cJSON_CreateObject();
            cJSON_AddNumberToObject(r, "relay_number", i + 1);
            cJSON_AddStringToObject(r, "name", names[i]);
            cJSON_AddNumberToObject(r, "state", 0);
            cJSON_AddNumberToObject(r, "gpio_pin", RELAY_GPIO_PINS[i]);
            cJSON_AddNumberToObject(r, "show_cycle_option", 1);
            cJSON_AddNumberToObject(r, "show_on_off_option", 0);
            cJSON_AddNumberToObject(r, "show_on_home_screen", 1);
            cJSON_AddNumberToObject(r, "cycle_duration_sec", 30);
            cJSON_AddNumberToObject(r, "red_is_energized", 1);
            cJSON_AddStringToObject(r, "on_text", "On");
            cJSON_AddStringToObject(r, "off_text", "Off");
            cJSON_AddNumberToObject(r, "default_relay_state", 0);
            cJSON_AddNullToObject(r, "cycle_button_label");
            cJSON_AddNullToObject(r, "turn_on_button_label");
            cJSON_AddNullToObject(r, "turn_off_button_label");
            store_create_relay(r);
            cJSON_Delete(r);
        }
        LOG_INF("Seeded 4 default relays");
    }

    /* app settings */
    if (!store_get_settings()) {
        store_reset_settings();
        cJSON *upd = cJSON_CreateObject();
        cJSON_AddStringToObject(upd, "device_start_time", now);
        store_update_settings(upd);
        cJSON_Delete(upd);
        LOG_INF("Seeded default app settings");
    }

    db_unlock();
    return 0;
}
