#include "store.h"
#include "esp_log.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static const char *TAG = "store";

/* ── file paths ──────────────────────────────────────────────────────────── */

#define PATH_USERS            "/data/users.json"
#define PATH_SESSIONS         "/data/sessions.json"
#define PATH_RELAYS           "/data/relays.json"
#define PATH_RELAY_RULES      "/data/relay_rules.json"
#define PATH_RELAY_EVENTS     "/data/relay_events.json"
#define PATH_APP_SETTINGS     "/data/app_settings.json"
#define PATH_PORT_FORWARDS    "/data/port_forwards.json"
#define PATH_VOLTAGE_READINGS "/data/voltage_readings.json"

/* ── in-memory tables ────────────────────────────────────────────────────── */

static cJSON *s_users            = NULL;
static cJSON *s_sessions         = NULL;
static cJSON *s_relays           = NULL;
static cJSON *s_relay_rules      = NULL;
static cJSON *s_relay_events     = NULL;
static cJSON *s_settings         = NULL;  /* single object, not array */
static cJSON *s_port_forwards    = NULL;
static cJSON *s_voltage_readings = NULL;

static SemaphoreHandle_t s_mutex = NULL;

/* ── file I/O helpers ────────────────────────────────────────────────────── */

static cJSON *load_json_file(const char *path)
{
    FILE *f = fopen(path, "r");
    if (!f) return NULL;

    fseek(f, 0, SEEK_END);
    long sz = ftell(f);
    fseek(f, 0, SEEK_SET);
    if (sz <= 0) { fclose(f); return NULL; }

    char *buf = malloc(sz + 1);
    if (!buf) { fclose(f); return NULL; }
    fread(buf, 1, sz, f);
    buf[sz] = '\0';
    fclose(f);

    cJSON *json = cJSON_Parse(buf);
    free(buf);
    return json;
}

static void save_json_file(const char *path, cJSON *json)
{
    char *text = cJSON_PrintUnformatted(json);
    if (!text) return;
    FILE *f = fopen(path, "w");
    if (f) {
        fputs(text, f);
        fclose(f);
    } else {
        ESP_LOGE(TAG, "Cannot write %s", path);
    }
    free(text);
}

static cJSON *load_array(const char *path)
{
    cJSON *j = load_json_file(path);
    if (j && cJSON_IsArray(j)) return j;
    if (j) cJSON_Delete(j);
    return cJSON_CreateArray();
}

/* ── ID helpers ──────────────────────────────────────────────────────────── */

static int next_id(cJSON *arr)
{
    int max_id = 0;
    cJSON *item;
    cJSON_ArrayForEach(item, arr) {
        cJSON *id_item = cJSON_GetObjectItem(item, "id");
        if (id_item && id_item->valueint > max_id)
            max_id = id_item->valueint;
    }
    return max_id + 1;
}

static cJSON *find_by_id(cJSON *arr, int id)
{
    cJSON *item;
    cJSON_ArrayForEach(item, arr) {
        cJSON *id_item = cJSON_GetObjectItem(item, "id");
        if (id_item && id_item->valueint == id)
            return item;
    }
    return NULL;
}

static void delete_by_id(cJSON *arr, int id)
{
    int idx = 0;
    cJSON *item;
    cJSON_ArrayForEach(item, arr) {
        cJSON *id_item = cJSON_GetObjectItem(item, "id");
        if (id_item && id_item->valueint == id) {
            cJSON_DeleteItemFromArray(arr, idx);
            return;
        }
        idx++;
    }
}

/** Merge src fields into dst object (overwrite existing keys). */
static void merge_objects(cJSON *dst, cJSON *src)
{
    cJSON *field;
    cJSON_ArrayForEach(field, src) {
        cJSON *dup = cJSON_Duplicate(field, true);
        if (cJSON_GetObjectItem(dst, field->string))
            cJSON_ReplaceItemInObject(dst, field->string, dup);
        else
            cJSON_AddItemToObject(dst, field->string, dup);
    }
}

/* ── lifecycle ───────────────────────────────────────────────────────────── */

esp_err_t store_init(void)
{
    s_mutex = xSemaphoreCreateMutex();
    if (!s_mutex) return ESP_ERR_NO_MEM;

    s_users            = load_array(PATH_USERS);
    s_sessions         = load_array(PATH_SESSIONS);
    s_relays           = load_array(PATH_RELAYS);
    s_relay_rules      = load_array(PATH_RELAY_RULES);
    s_relay_events     = load_array(PATH_RELAY_EVENTS);
    s_port_forwards    = load_array(PATH_PORT_FORWARDS);
    s_voltage_readings = load_array(PATH_VOLTAGE_READINGS);

    /* Settings is a single object, not an array */
    s_settings = load_json_file(PATH_APP_SETTINGS);
    if (!s_settings || !cJSON_IsObject(s_settings)) {
        if (s_settings) cJSON_Delete(s_settings);
        s_settings = NULL;  /* will be created by seed */
    }

    ESP_LOGI(TAG, "Store loaded (users=%d relays=%d rules=%d events=%d pf=%d vr=%d)",
             cJSON_GetArraySize(s_users),
             cJSON_GetArraySize(s_relays),
             cJSON_GetArraySize(s_relay_rules),
             cJSON_GetArraySize(s_relay_events),
             cJSON_GetArraySize(s_port_forwards),
             cJSON_GetArraySize(s_voltage_readings));
    return ESP_OK;
}

void store_deinit(void)
{
    cJSON_Delete(s_users);            s_users = NULL;
    cJSON_Delete(s_sessions);         s_sessions = NULL;
    cJSON_Delete(s_relays);           s_relays = NULL;
    cJSON_Delete(s_relay_rules);      s_relay_rules = NULL;
    cJSON_Delete(s_relay_events);     s_relay_events = NULL;
    cJSON_Delete(s_settings);         s_settings = NULL;
    cJSON_Delete(s_port_forwards);    s_port_forwards = NULL;
    cJSON_Delete(s_voltage_readings); s_voltage_readings = NULL;
}

void store_lock(void)   { xSemaphoreTake(s_mutex, portMAX_DELAY); }
void store_unlock(void) { xSemaphoreGive(s_mutex); }

/* ── users ───────────────────────────────────────────────────────────────── */

cJSON *store_find_user(const char *username, const char *password_hash)
{
    cJSON *item;
    cJSON_ArrayForEach(item, s_users) {
        const char *u = cJSON_GetStringValue(cJSON_GetObjectItem(item, "username"));
        const char *p = cJSON_GetStringValue(cJSON_GetObjectItem(item, "password_hash"));
        if (u && p && strcmp(u, username) == 0 && strcmp(p, password_hash) == 0)
            return item;
    }
    return NULL;
}

cJSON *store_find_user_by_id(int id)
{
    return find_by_id(s_users, id);
}

cJSON *store_get_users(void) { return s_users; }

int store_create_user(const char *username, const char *password_hash,
                      const char *created_at)
{
    int id = next_id(s_users);
    cJSON *user = cJSON_CreateObject();
    cJSON_AddNumberToObject(user, "id", id);
    cJSON_AddStringToObject(user, "username", username);
    cJSON_AddStringToObject(user, "password_hash", password_hash);
    cJSON_AddStringToObject(user, "created_at", created_at);
    cJSON_AddItemToArray(s_users, user);
    save_json_file(PATH_USERS, s_users);
    return id;
}

void store_update_user_password(int user_id, const char *new_hash)
{
    cJSON *user = find_by_id(s_users, user_id);
    if (user) {
        cJSON_ReplaceItemInObject(user, "password_hash",
                                  cJSON_CreateString(new_hash));
        save_json_file(PATH_USERS, s_users);
    }
}

void store_reset_admin_password(const char *hash)
{
    cJSON *item;
    cJSON_ArrayForEach(item, s_users) {
        const char *u = cJSON_GetStringValue(cJSON_GetObjectItem(item, "username"));
        if (u && strcmp(u, "admin") == 0) {
            cJSON_ReplaceItemInObject(item, "password_hash",
                                      cJSON_CreateString(hash));
            save_json_file(PATH_USERS, s_users);
            return;
        }
    }
}

/* ── sessions ────────────────────────────────────────────────────────────── */

int store_create_session(int user_id, const char *token,
                         const char *created_at, const char *expires_at)
{
    int id = next_id(s_sessions);
    cJSON *s = cJSON_CreateObject();
    cJSON_AddNumberToObject(s, "id", id);
    cJSON_AddNumberToObject(s, "user_id", user_id);
    cJSON_AddStringToObject(s, "token", token);
    cJSON_AddStringToObject(s, "created_at", created_at);
    cJSON_AddStringToObject(s, "expires_at", expires_at);
    cJSON_AddItemToArray(s_sessions, s);
    save_json_file(PATH_SESSIONS, s_sessions);
    return id;
}

cJSON *store_find_session(const char *token, const char *now_iso)
{
    cJSON *item;
    cJSON_ArrayForEach(item, s_sessions) {
        const char *t = cJSON_GetStringValue(cJSON_GetObjectItem(item, "token"));
        const char *exp = cJSON_GetStringValue(cJSON_GetObjectItem(item, "expires_at"));
        if (t && exp && strcmp(t, token) == 0 && strcmp(exp, now_iso) > 0)
            return item;
    }
    return NULL;
}

bool store_delete_session(const char *token)
{
    int idx = 0;
    cJSON *item;
    cJSON_ArrayForEach(item, s_sessions) {
        const char *t = cJSON_GetStringValue(cJSON_GetObjectItem(item, "token"));
        if (t && strcmp(t, token) == 0) {
            cJSON_DeleteItemFromArray(s_sessions, idx);
            save_json_file(PATH_SESSIONS, s_sessions);
            return true;
        }
        idx++;
    }
    return false;
}

void store_delete_expired_sessions(const char *now_iso)
{
    bool changed = false;
    int idx = 0;
    cJSON *item = s_sessions->child;
    while (item) {
        cJSON *next = item->next;
        const char *exp = cJSON_GetStringValue(cJSON_GetObjectItem(item, "expires_at"));
        if (exp && strcmp(exp, now_iso) < 0) {
            cJSON_DeleteItemFromArray(s_sessions, idx);
            changed = true;
        } else {
            idx++;
        }
        item = next;
    }
    if (changed) save_json_file(PATH_SESSIONS, s_sessions);
}

void store_clear_sessions(void)
{
    cJSON_Delete(s_sessions);
    s_sessions = cJSON_CreateArray();
    save_json_file(PATH_SESSIONS, s_sessions);
}

/* ── relays ──────────────────────────────────────────────────────────────── */

cJSON *store_get_relays(void) { return s_relays; }

cJSON *store_find_relay(int id)
{
    return find_by_id(s_relays, id);
}

cJSON *store_find_relay_by_number(int number)
{
    cJSON *item;
    cJSON_ArrayForEach(item, s_relays) {
        cJSON *rn = cJSON_GetObjectItem(item, "relay_number");
        if (rn && rn->valueint == number) return item;
    }
    return NULL;
}

int store_create_relay(cJSON *fields)
{
    int id = next_id(s_relays);
    cJSON *relay = cJSON_Duplicate(fields, true);
    cJSON_AddNumberToObject(relay, "id", id);
    cJSON_AddItemToArray(s_relays, relay);
    save_json_file(PATH_RELAYS, s_relays);
    return id;
}

void store_update_relay(int id, cJSON *updates)
{
    cJSON *relay = find_by_id(s_relays, id);
    if (!relay) return;
    merge_objects(relay, updates);
    save_json_file(PATH_RELAYS, s_relays);
}

void store_set_relay_state(int relay_id, int state)
{
    cJSON *relay = find_by_id(s_relays, relay_id);
    if (!relay) return;
    cJSON_ReplaceItemInObject(relay, "state", cJSON_CreateNumber(state));
    save_json_file(PATH_RELAYS, s_relays);
}

void store_reset_relay_states(void)
{
    cJSON *item;
    cJSON_ArrayForEach(item, s_relays) {
        cJSON_ReplaceItemInObject(item, "state", cJSON_CreateNumber(0));
    }
    save_json_file(PATH_RELAYS, s_relays);
}

/* ── relay rules ─────────────────────────────────────────────────────────── */

cJSON *store_get_relay_rules(void) { return s_relay_rules; }

cJSON *store_find_relay_rule(int id) { return find_by_id(s_relay_rules, id); }

int store_create_relay_rule(cJSON *fields)
{
    int id = next_id(s_relay_rules);
    cJSON *rule = cJSON_Duplicate(fields, true);
    cJSON_AddNumberToObject(rule, "id", id);
    cJSON_AddItemToArray(s_relay_rules, rule);
    save_json_file(PATH_RELAY_RULES, s_relay_rules);
    return id;
}

void store_update_relay_rule(int id, cJSON *fields)
{
    cJSON *rule = find_by_id(s_relay_rules, id);
    if (!rule) return;
    merge_objects(rule, fields);
    save_json_file(PATH_RELAY_RULES, s_relay_rules);
}

void store_delete_relay_rule(int id)
{
    delete_by_id(s_relay_rules, id);
    save_json_file(PATH_RELAY_RULES, s_relay_rules);
}

void store_clear_relay_rules(void)
{
    cJSON_Delete(s_relay_rules);
    s_relay_rules = cJSON_CreateArray();
    save_json_file(PATH_RELAY_RULES, s_relay_rules);
}

/* ── relay events ────────────────────────────────────────────────────────── */

cJSON *store_get_relay_events(void) { return s_relay_events; }

int store_create_relay_event(int relay_id, const char *timestamp,
                             int state, int trigger_source,
                             const char *reason, int rule_id)
{
    int id = next_id(s_relay_events);
    cJSON *ev = cJSON_CreateObject();
    cJSON_AddNumberToObject(ev, "id", id);
    cJSON_AddNumberToObject(ev, "relay_id", relay_id);
    cJSON_AddStringToObject(ev, "timestamp", timestamp);
    cJSON_AddNumberToObject(ev, "state", state);
    cJSON_AddNumberToObject(ev, "trigger_source", trigger_source);
    if (reason)
        cJSON_AddStringToObject(ev, "reason", reason);
    else
        cJSON_AddNullToObject(ev, "reason");
    if (rule_id > 0)
        cJSON_AddNumberToObject(ev, "rule_id", rule_id);
    else
        cJSON_AddNullToObject(ev, "rule_id");
    cJSON_AddItemToArray(s_relay_events, ev);
    save_json_file(PATH_RELAY_EVENTS, s_relay_events);
    return id;
}

void store_delete_old_events(const char *cutoff_iso)
{
    bool changed = false;
    int idx = 0;
    cJSON *item = s_relay_events->child;
    while (item) {
        cJSON *next = item->next;
        const char *ts = cJSON_GetStringValue(cJSON_GetObjectItem(item, "timestamp"));
        if (ts && strcmp(ts, cutoff_iso) < 0) {
            cJSON_DeleteItemFromArray(s_relay_events, idx);
            changed = true;
        } else {
            idx++;
        }
        item = next;
    }
    if (changed) save_json_file(PATH_RELAY_EVENTS, s_relay_events);
}

void store_clear_events(const int *relay_ids, int relay_id_count)
{
    if (!relay_ids || relay_id_count == 0) {
        cJSON_Delete(s_relay_events);
        s_relay_events = cJSON_CreateArray();
    } else {
        int idx = 0;
        cJSON *item = s_relay_events->child;
        while (item) {
            cJSON *next = item->next;
            int rid = cJSON_GetObjectItem(item, "relay_id")->valueint;
            bool match = false;
            for (int i = 0; i < relay_id_count; i++) {
                if (relay_ids[i] == rid) { match = true; break; }
            }
            if (match) {
                cJSON_DeleteItemFromArray(s_relay_events, idx);
            } else {
                idx++;
            }
            item = next;
        }
    }
    save_json_file(PATH_RELAY_EVENTS, s_relay_events);
}

/* ── app settings ────────────────────────────────────────────────────────── */

cJSON *store_get_settings(void) { return s_settings; }

void store_update_settings(cJSON *updates)
{
    if (!s_settings) {
        s_settings = cJSON_CreateObject();
    }
    merge_objects(s_settings, updates);
    save_json_file(PATH_APP_SETTINGS, s_settings);
}

void store_reset_settings(void)
{
    if (s_settings) cJSON_Delete(s_settings);
    s_settings = cJSON_CreateObject();
    cJSON_AddNumberToObject(s_settings, "id", 1);
    cJSON_AddStringToObject(s_settings, "name", "IOX Relay");
    cJSON_AddStringToObject(s_settings, "description", "");
    cJSON_AddStringToObject(s_settings, "maintainer_contact_info", "");
    cJSON_AddStringToObject(s_settings, "location", "");
    cJSON_AddStringToObject(s_settings, "smtp_host", "");
    cJSON_AddNumberToObject(s_settings, "smtp_port", 587);
    cJSON_AddStringToObject(s_settings, "smtp_username", "");
    cJSON_AddStringToObject(s_settings, "smtp_password", "");
    cJSON_AddStringToObject(s_settings, "smtp_from_email", "");
    cJSON_AddStringToObject(s_settings, "smtp_from_name", "");
    cJSON_AddNumberToObject(s_settings, "smtp_use_tls", 0);
    cJSON_AddNumberToObject(s_settings, "smtp_use_start_tls", 1);
    cJSON_AddNumberToObject(s_settings, "relay_notification_enabled", 0);
    cJSON_AddStringToObject(s_settings, "relay_notification_email", "");
    cJSON_AddNumberToObject(s_settings, "relay_notification_prevent_duplicates", 1);
    cJSON_AddNumberToObject(s_settings, "relay_notification_cooldown_minutes", 5);
    cJSON_AddNumberToObject(s_settings, "device_restart_notification_enabled", 0);
    cJSON_AddStringToObject(s_settings, "device_restart_notification_email", "");
    cJSON_AddNumberToObject(s_settings, "voltage_notification_enabled", 0);
    cJSON_AddStringToObject(s_settings, "voltage_notification_email", "");
    cJSON_AddNumberToObject(s_settings, "voltage_high_threshold", 14.0);
    cJSON_AddNumberToObject(s_settings, "voltage_low_threshold", 10.0);
    cJSON_AddNumberToObject(s_settings, "iox_net_enabled", 0);
    cJSON_AddNullToObject(s_settings, "device_start_time");
    save_json_file(PATH_APP_SETTINGS, s_settings);
}

/* ── port forwards ───────────────────────────────────────────────────────── */

cJSON *store_get_port_forwards(void) { return s_port_forwards; }

cJSON *store_find_port_forward(int id) { return find_by_id(s_port_forwards, id); }

int store_create_port_forward(cJSON *fields)
{
    int id = next_id(s_port_forwards);
    cJSON *pf = cJSON_Duplicate(fields, true);
    cJSON_AddNumberToObject(pf, "id", id);
    cJSON_AddItemToArray(s_port_forwards, pf);
    save_json_file(PATH_PORT_FORWARDS, s_port_forwards);
    return id;
}

void store_update_port_forward(int id, cJSON *fields)
{
    cJSON *pf = find_by_id(s_port_forwards, id);
    if (!pf) return;
    merge_objects(pf, fields);
    save_json_file(PATH_PORT_FORWARDS, s_port_forwards);
}

void store_delete_port_forward(int id)
{
    delete_by_id(s_port_forwards, id);
    save_json_file(PATH_PORT_FORWARDS, s_port_forwards);
}

void store_set_port_forward_enabled(int id, int enabled)
{
    cJSON *pf = find_by_id(s_port_forwards, id);
    if (!pf) return;
    cJSON_ReplaceItemInObject(pf, "is_enabled", cJSON_CreateNumber(enabled));
    save_json_file(PATH_PORT_FORWARDS, s_port_forwards);
}

void store_clear_port_forwards(void)
{
    cJSON_Delete(s_port_forwards);
    s_port_forwards = cJSON_CreateArray();
    save_json_file(PATH_PORT_FORWARDS, s_port_forwards);
}

/* ── voltage readings ────────────────────────────────────────────────────── */

cJSON *store_get_voltage_readings(void) { return s_voltage_readings; }

int store_create_voltage_reading(const char *timestamp, double voltage)
{
    int id = next_id(s_voltage_readings);
    cJSON *vr = cJSON_CreateObject();
    cJSON_AddNumberToObject(vr, "id", id);
    cJSON_AddStringToObject(vr, "timestamp", timestamp);
    cJSON_AddNumberToObject(vr, "voltage", voltage);
    cJSON_AddItemToArray(s_voltage_readings, vr);
    save_json_file(PATH_VOLTAGE_READINGS, s_voltage_readings);
    return id;
}

void store_delete_old_voltage_readings(const char *cutoff_iso)
{
    bool changed = false;
    int idx = 0;
    cJSON *item = s_voltage_readings->child;
    while (item) {
        cJSON *next = item->next;
        const char *ts = cJSON_GetStringValue(cJSON_GetObjectItem(item, "timestamp"));
        if (ts && strcmp(ts, cutoff_iso) < 0) {
            cJSON_DeleteItemFromArray(s_voltage_readings, idx);
            changed = true;
        } else {
            idx++;
        }
        item = next;
    }
    if (changed) save_json_file(PATH_VOLTAGE_READINGS, s_voltage_readings);
}

void store_clear_voltage_readings(void)
{
    cJSON_Delete(s_voltage_readings);
    s_voltage_readings = cJSON_CreateArray();
    save_json_file(PATH_VOLTAGE_READINGS, s_voltage_readings);
}
