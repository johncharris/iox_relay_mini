/*
 * Auth service — ported from P4.
 *
 * Changes:
 *   - mbedtls_sha256() → psa_hash_compute(PSA_ALG_SHA_256)
 *   - esp_fill_random() → sys_rand_get()
 *   - ESP_LOGI → LOG_INF
 */

#include "auth_service.h"
#include "db/db.h"
#include "db/store.h"
#include "util/time_util.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/random/random.h>
#include <psa/crypto.h>

#include <string.h>
#include <stdio.h>
#include <time.h>

LOG_MODULE_REGISTER(auth_service, CONFIG_LOG_DEFAULT_LEVEL);

#define SESSION_TTL_DAYS 30

/* ── helpers ─────────────────────────────────────────────────────────────── */

static void sha256_hex(const char *input, char out[65])
{
    uint8_t hash[32];
    size_t hash_len = 0;
    psa_status_t status = psa_hash_compute(PSA_ALG_SHA_256,
                     (const uint8_t *)input, strlen(input),
                     hash, sizeof(hash), &hash_len);
    if (status != PSA_SUCCESS) {
        LOG_ERR("psa_hash_compute failed: %d (hash_len=%zu)", status, hash_len);
    }
    for (int i = 0; i < 32; i++) {
        snprintf(out + i * 2, 3, "%02x", hash[i]);
    }
    out[64] = '\0';
}

static void generate_token(char out[65])
{
    uint8_t bytes[32];
    sys_rand_get(bytes, sizeof(bytes));
    for (int i = 0; i < 32; i++) {
        snprintf(out + i * 2, 3, "%02x", bytes[i]);
    }
    out[64] = '\0';
}

/* ── public api ──────────────────────────────────────────────────────────── */

int auth_login(const char *username, const char *password, char token_out[65])
{
    char pw_hash[65];
    sha256_hex(password, pw_hash);

    LOG_INF("Login attempt: user=%s hash=%.16s...", username, pw_hash);

    db_lock();

    cJSON *user = store_find_user(username, pw_hash);
    if (!user) {
        LOG_WRN("No matching user found");
        db_unlock();
        return -1;
    }
    int user_id = cJSON_GetObjectItem(user, "id")->valueint;

    generate_token(token_out);

    time_t now = time(NULL);
    time_t expires = now + SESSION_TTL_DAYS * 24 * 3600;
    char now_str[32], exp_str[32];
    time_to_iso8601(now, now_str, sizeof(now_str));
    time_to_iso8601(expires, exp_str, sizeof(exp_str));

    store_create_session(user_id, token_out, now_str, exp_str);

    /* Clean up expired sessions while we have the lock */
    store_delete_expired_sessions(now_str);

    db_unlock();
    LOG_INF("Login OK for user_id=%d", user_id);
    return user_id;
}

bool auth_logout(const char *token)
{
    db_lock();
    bool found = store_delete_session(token);
    db_unlock();
    return found;
}

int auth_validate_token(const char *token)
{
    if (!token || !*token) return -1;

    char now_str[32];
    time_to_iso8601(time(NULL), now_str, sizeof(now_str));

    db_lock();
    cJSON *sess = store_find_session(token, now_str);
    int uid = -1;
    if (sess) {
        uid = cJSON_GetObjectItem(sess, "user_id")->valueint;
    }
    db_unlock();
    return uid;
}

bool auth_change_password(int user_id,
                          const char *current_password,
                          const char *new_password)
{
    char cur_hash[65], new_hash[65];
    sha256_hex(current_password, cur_hash);
    sha256_hex(new_password, new_hash);

    db_lock();

    cJSON *user = store_find_user_by_id(user_id);
    bool ok = false;
    if (user) {
        const char *stored = cJSON_GetStringValue(
            cJSON_GetObjectItem(user, "password_hash"));
        if (stored && strcmp(stored, cur_hash) == 0) {
            store_update_user_password(user_id, new_hash);
            ok = true;
        }
    }

    db_unlock();
    return ok;
}

void auth_clean_expired_sessions(void)
{
    char now_str[32];
    time_to_iso8601(time(NULL), now_str, sizeof(now_str));

    db_lock();
    store_delete_expired_sessions(now_str);
    db_unlock();
}
