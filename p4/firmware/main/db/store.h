#pragma once

#include "esp_err.h"
#include "cJSON.h"
#include "freertos/FreeRTOS.h"
#include "freertos/semphr.h"
#include <stdbool.h>

/*
 * Flat-file store — replaces SQLite.
 *
 * Each "table" is a cJSON array held in RAM and persisted on the LittleFS
 * /data/ partition.  All access is protected by a single FreeRTOS mutex.
 *
 * JSON files (full rewrite on every mutation):
 *   /data/users.json          /data/sessions.json
 *   /data/relays.json         /data/relay_rules.json
 *   /data/app_settings.json   /data/port_forwards.json
 *
 * CSV files (append-only for new records, full rewrite only on retention
 * cleanup — a failed write corrupts at most the last line):
 *   /data/relay_events.csv
 *   /data/voltage_readings.csv
 *   /data/temperature_readings.csv
 */

/* ── lifecycle ────────────────────────────────────────────────────────────── */

esp_err_t store_init(void);
void      store_deinit(void);

/* ── locking (same API as old db_lock/db_unlock) ─────────────────────────── */

void store_lock(void);
void store_unlock(void);

/* ── users ────────────────────────────────────────────────────────────────── */

/** Find user by username+password_hash.  Returns user JSON (not a copy) or NULL. */
cJSON *store_find_user(const char *username, const char *password_hash);

/** Find user by id.  Returns user JSON or NULL. */
cJSON *store_find_user_by_id(int id);

/** Return the users array. */
cJSON *store_get_users(void);

/** Create a user.  Persists.  Returns new id. */
int store_create_user(const char *username, const char *password_hash,
                      const char *created_at);

/** Update password_hash for a user id.  Persists. */
void store_update_user_password(int user_id, const char *new_hash);

/** Reset admin password to a known hash. Persists. */
void store_reset_admin_password(const char *hash);

/* ── sessions ─────────────────────────────────────────────────────────────── */

/** Create a new session row.  Persists.  Returns the new id. */
int  store_create_session(int user_id, const char *token,
                          const char *created_at, const char *expires_at);

/** Find session by token where expires_at > now_iso.  Returns session JSON or NULL. */
cJSON *store_find_session(const char *token, const char *now_iso);

/** Delete session by token.  Returns true if found. Persists. */
bool store_delete_session(const char *token);

/** Delete all sessions where expires_at < now_iso.  Persists. */
void store_delete_expired_sessions(const char *now_iso);

/** Delete all sessions. Persists. */
void store_clear_sessions(void);

/* ── relays ───────────────────────────────────────────────────────────────── */

/** Return the relays cJSON array (not a copy — read only while locked). */
cJSON *store_get_relays(void);

/** Find relay by id. */
cJSON *store_find_relay(int id);

/** Find relay by relay_number. */
cJSON *store_find_relay_by_number(int number);

/** Create a relay from JSON fields.  Persists.  Returns new id. */
int store_create_relay(cJSON *fields);

/** Merge fields from `updates` into relay with given id.  Persists. */
void store_update_relay(int id, cJSON *updates);

/** Set relay state field.  Persists. */
void store_set_relay_state(int relay_id, int state);

/** Reset all relay states to 0.  Persists. */
void store_reset_relay_states(void);

/** Delete all relays (they will be re-seeded on next boot).  Persists. */
void store_clear_relays(void);

/* ── relay rules ──────────────────────────────────────────────────────────── */

cJSON *store_get_relay_rules(void);
cJSON *store_find_relay_rule(int id);

/** Create a new rule from JSON fields.  Persists.  Returns the new id. */
int  store_create_relay_rule(cJSON *fields);

/** Replace rule fields (except id).  Persists. */
void store_update_relay_rule(int id, cJSON *fields);

/** Delete rule.  Persists. */
void store_delete_relay_rule(int id);

/** Delete all rules. Persists. */
void store_clear_relay_rules(void);

/* ── relay events ─────────────────────────────────────────────────────────── */

cJSON *store_get_relay_events(void);

/** Add an event.  Persists.  Returns the new id. */
int  store_create_relay_event(int relay_id, const char *timestamp,
                              int state, int trigger_source,
                              const char *reason, int rule_id);

/** Delete events older than cutoff ISO timestamp.  Persists. */
void store_delete_old_events(const char *cutoff_iso);

/** Delete events, optionally filtered by a NULL-terminated array of relay ids.
 *  Pass NULL for relay_ids to delete all.  Persists. */
void store_clear_events(const int *relay_ids, int relay_id_count);

/* ── app settings ─────────────────────────────────────────────────────────── */

/** Return the single settings object (not a copy — read only while locked). */
cJSON *store_get_settings(void);

/** Merge fields into settings.  Persists. */
void store_update_settings(cJSON *updates);

/** Reset settings to defaults.  Persists. */
void store_reset_settings(void);

/* ── port forwards ────────────────────────────────────────────────────────── */

cJSON *store_get_port_forwards(void);
cJSON *store_find_port_forward(int id);
int   store_create_port_forward(cJSON *fields);
void  store_update_port_forward(int id, cJSON *fields);
void  store_delete_port_forward(int id);
void  store_set_port_forward_enabled(int id, int enabled);
void  store_clear_port_forwards(void);

/* ── voltage readings ─────────────────────────────────────────────────────── */

cJSON *store_get_voltage_readings(void);
int   store_create_voltage_reading(const char *timestamp, double voltage);
void  store_delete_old_voltage_readings(const char *cutoff_iso);
void  store_clear_voltage_readings(void);

/* ── temperature readings ─────────────────────────────────────────────────── */

cJSON *store_get_temperature_readings(void);
int   store_create_temperature_reading(const char *timestamp,
                                       double internal_temp, double rtc_temp);
void  store_delete_old_temperature_readings(const char *cutoff_iso);
void  store_clear_temperature_readings(void);
