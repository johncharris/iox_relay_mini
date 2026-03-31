#pragma once

#include "cJSON.h"
#include <stdbool.h>

/*
 * Flat-file store — replaces SQLite.
 *
 * Each "table" is a cJSON array held in RAM and persisted to a filesystem
 * mount.  All access is protected by a single Zephyr mutex.
 *
 * JSON files (full rewrite on every mutation):
 *   /data/users.json          /data/sessions.json
 *   /data/relays.json         /data/relay_rules.json
 *   /data/app_settings.json   /data/port_forwards.json
 *
 * CSV files (append-only for new records, full rewrite only on retention
 * cleanup):
 *   /data/relay_events.csv
 *   /data/voltage_readings.csv
 *   /data/temperature_readings.csv
 */

/* ── lifecycle ────────────────────────────────────────────────────────────── */

int  store_init(void);
void store_deinit(void);

/* ── locking (same API as old db_lock/db_unlock) ─────────────────────────── */

void store_lock(void);
void store_unlock(void);

/* ── users ────────────────────────────────────────────────────────────────── */

cJSON *store_find_user(const char *username, const char *password_hash);
cJSON *store_find_user_by_id(int id);
cJSON *store_get_users(void);
int    store_create_user(const char *username, const char *password_hash,
                         const char *created_at);
void   store_update_user_password(int user_id, const char *new_hash);
void   store_reset_admin_password(const char *hash);

/* ── sessions ─────────────────────────────────────────────────────────────── */

int    store_create_session(int user_id, const char *token,
                            const char *created_at, const char *expires_at);
cJSON *store_find_session(const char *token, const char *now_iso);
bool   store_delete_session(const char *token);
void   store_delete_expired_sessions(const char *now_iso);
void   store_clear_sessions(void);

/* ── relays ───────────────────────────────────────────────────────────────── */

cJSON *store_get_relays(void);
cJSON *store_find_relay(int id);
cJSON *store_find_relay_by_number(int number);
int    store_create_relay(cJSON *fields);
void   store_update_relay(int id, cJSON *updates);
void   store_set_relay_state(int relay_id, int state);
void   store_reset_relay_states(void);
void   store_clear_relays(void);

/* ── relay rules ──────────────────────────────────────────────────────────── */

cJSON *store_get_relay_rules(void);
cJSON *store_find_relay_rule(int id);
int    store_create_relay_rule(cJSON *fields);
void   store_update_relay_rule(int id, cJSON *fields);
void   store_delete_relay_rule(int id);
void   store_clear_relay_rules(void);

/* ── relay events ─────────────────────────────────────────────────────────── */

cJSON *store_get_relay_events(void);
int    store_create_relay_event(int relay_id, const char *timestamp,
                                int state, int trigger_source,
                                const char *reason, int rule_id);
void   store_delete_old_events(const char *cutoff_iso);
void   store_clear_events(const int *relay_ids, int relay_id_count);

/* ── app settings ─────────────────────────────────────────────────────────── */

cJSON *store_get_settings(void);
void   store_update_settings(cJSON *updates);
void   store_reset_settings(void);

/* ── port forwards ────────────────────────────────────────────────────────── */

cJSON *store_get_port_forwards(void);
cJSON *store_find_port_forward(int id);
int    store_create_port_forward(cJSON *fields);
void   store_update_port_forward(int id, cJSON *fields);
void   store_delete_port_forward(int id);
void   store_set_port_forward_enabled(int id, int enabled);
void   store_clear_port_forwards(void);

/* ── voltage readings ─────────────────────────────────────────────────────── */

cJSON *store_get_voltage_readings(void);
int    store_create_voltage_reading(const char *timestamp, double voltage);
void   store_delete_old_voltage_readings(const char *cutoff_iso);
void   store_clear_voltage_readings(void);

/* ── temperature readings ─────────────────────────────────────────────────── */

cJSON *store_get_temperature_readings(void);
int    store_create_temperature_reading(const char *timestamp,
                                        double internal_temp, double rtc_temp);
void   store_delete_old_temperature_readings(const char *cutoff_iso);
void   store_clear_temperature_readings(void);
