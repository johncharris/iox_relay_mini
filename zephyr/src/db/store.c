#include "store.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>
#include <zephyr/fs/fs.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

LOG_MODULE_REGISTER(store, CONFIG_LOG_DEFAULT_LEVEL);

/* ── file paths ──────────────────────────────────────────────────────────── */

#define PATH_USERS            "/data/users.json"
#define PATH_SESSIONS         "/data/sessions.json"
#define PATH_RELAYS           "/data/relays.json"
#define PATH_RELAY_RULES      "/data/relay_rules.json"
#define PATH_RELAY_EVENTS     "/data/relay_events.csv"
#define PATH_APP_SETTINGS     "/data/app_settings.json"
#define PATH_PORT_FORWARDS    "/data/port_forwards.json"
#define PATH_VOLTAGE_READINGS     "/data/voltage_readings.csv"
#define PATH_TEMPERATURE_READINGS "/data/temperature_readings.csv"

/* ── in-memory tables ────────────────────────────────────────────────────── */

static cJSON *s_users            = NULL;
static cJSON *s_sessions         = NULL;
static cJSON *s_relays           = NULL;
static cJSON *s_relay_rules      = NULL;
static cJSON *s_relay_events     = NULL;
static cJSON *s_settings         = NULL;
static cJSON *s_port_forwards    = NULL;
static cJSON *s_voltage_readings     = NULL;
static cJSON *s_temperature_readings = NULL;

static struct k_mutex s_mutex;

/* ── file I/O helpers (Zephyr FS API) ────────────────────────────────────── */

/** Read entire file into a malloc'd NUL-terminated buffer. Returns NULL if
 *  the file does not exist or is empty. Caller must free(). */
static char *read_file(const char *path, size_t *out_len)
{
    struct fs_dirent entry;
    if (fs_stat(path, &entry) != 0) return NULL;
    if (entry.size == 0) return NULL;

    struct fs_file_t f;
    fs_file_t_init(&f);
    if (fs_open(&f, path, FS_O_READ) != 0) return NULL;

    char *buf = malloc(entry.size + 1);
    if (!buf) { fs_close(&f); return NULL; }
    ssize_t rd = fs_read(&f, buf, entry.size);
    fs_close(&f);
    if (rd <= 0) { free(buf); return NULL; }
    buf[rd] = '\0';
    if (out_len) *out_len = (size_t)rd;
    return buf;
}

/** Write data to a file (create or truncate). */
static int write_file(const char *path, const char *data, size_t len)
{
    struct fs_file_t f;
    fs_file_t_init(&f);
    int ret = fs_open(&f, path, FS_O_CREATE | FS_O_WRITE);
    if (ret != 0) {
        LOG_ERR("Cannot write %s: %d", path, ret);
        return ret;
    }
    fs_truncate(&f, 0);
    fs_seek(&f, 0, FS_SEEK_SET);
    fs_write(&f, data, len);
    fs_close(&f);
    return 0;
}

/** Append data to a file (create if needed). */
static int append_file(const char *path, const char *data, size_t len)
{
    struct fs_file_t f;
    fs_file_t_init(&f);
    int ret = fs_open(&f, path, FS_O_CREATE | FS_O_WRITE | FS_O_APPEND);
    if (ret != 0) {
        LOG_ERR("Cannot append to %s: %d", path, ret);
        return ret;
    }
    fs_write(&f, data, len);
    fs_close(&f);
    return 0;
}

static cJSON *load_json_file(const char *path)
{
    char *buf = read_file(path, NULL);
    if (!buf) return NULL;
    cJSON *json = cJSON_Parse(buf);
    free(buf);
    return json;
}

static void save_json_file(const char *path, cJSON *json)
{
    char *text = cJSON_PrintUnformatted(json);
    if (!text) return;
    write_file(path, text, strlen(text));
    free(text);
}

static cJSON *load_array(const char *path)
{
    cJSON *j = load_json_file(path);
    if (j && cJSON_IsArray(j)) return j;
    if (j) cJSON_Delete(j);
    return cJSON_CreateArray();
}

/* ── CSV helpers for time-series readings ────────────────────────────────── */

static void csv_append_line(const char *path, const char *line)
{
    append_file(path, line, strlen(line));
}

static void csv_ensure_header(const char *path, const char *header)
{
    struct fs_dirent entry;
    if (fs_stat(path, &entry) == 0 && entry.size > 0) return;
    write_file(path, header, strlen(header));
}

/** Helper: iterate lines in a buffer. Returns pointer to start of next line,
 *  or NULL when done. Copies current line into `line_buf`. */
static const char *next_line(const char *buf, char *line_buf, size_t line_max)
{
    if (!buf || !*buf) return NULL;
    const char *nl = strchr(buf, '\n');
    size_t len = nl ? (size_t)(nl - buf) : strlen(buf);
    if (len >= line_max) len = line_max - 1;
    memcpy(line_buf, buf, len);
    line_buf[len] = '\0';
    return nl ? nl + 1 : NULL;
}

static cJSON *load_voltage_csv(const char *path)
{
    cJSON *arr = cJSON_CreateArray();
    size_t sz;
    char *data = read_file(path, &sz);
    if (!data) return arr;

    char line[128];
    const char *p = data;
    bool first = true;
    while ((p = next_line(p, line, sizeof(line))) != NULL || line[0]) {
        if (first) { first = false; if (!p) { break; } continue; }
        int id; char ts[32]; double voltage;
        if (sscanf(line, "%d,%31[^,],%lf", &id, ts, &voltage) == 3) {
            cJSON *vr = cJSON_CreateObject();
            cJSON_AddNumberToObject(vr, "id", id);
            cJSON_AddStringToObject(vr, "timestamp", ts);
            cJSON_AddNumberToObject(vr, "voltage", voltage);
            cJSON_AddItemToArray(arr, vr);
        }
        if (!p) break;
    }
    free(data);
    return arr;
}

static void save_voltage_csv(const char *path, cJSON *arr)
{
    /* Estimate size: header + ~40 bytes per reading */
    int count = cJSON_GetArraySize(arr);
    size_t cap = 64 + count * 48;
    char *buf = malloc(cap);
    if (!buf) { LOG_ERR("OOM saving %s", path); return; }

    int off = snprintf(buf, cap, "id,timestamp,voltage\n");
    cJSON *item;
    cJSON_ArrayForEach(item, arr) {
        off += snprintf(buf + off, cap - off, "%d,%s,%.4f\n",
                cJSON_GetObjectItem(item, "id")->valueint,
                cJSON_GetStringValue(cJSON_GetObjectItem(item, "timestamp")),
                cJSON_GetObjectItem(item, "voltage")->valuedouble);
    }
    write_file(path, buf, off);
    free(buf);
}

static cJSON *load_temperature_csv(const char *path)
{
    cJSON *arr = cJSON_CreateArray();
    size_t sz;
    char *data = read_file(path, &sz);
    if (!data) return arr;

    char line[128];
    const char *p = data;
    bool first = true;
    while ((p = next_line(p, line, sizeof(line))) != NULL || line[0]) {
        if (first) { first = false; if (!p) { break; } continue; }
        int id; char ts[32]; char fi[32] = {0}, fr[32] = {0};
        if (sscanf(line, "%d,%31[^,],%31[^,],%31[^\n]", &id, ts, fi, fr) >= 2) {
            cJSON *tr = cJSON_CreateObject();
            cJSON_AddNumberToObject(tr, "id", id);
            cJSON_AddStringToObject(tr, "timestamp", ts);
            double v;
            if (fi[0] && sscanf(fi, "%lf", &v) == 1)
                cJSON_AddNumberToObject(tr, "internal_temp", v);
            else
                cJSON_AddNullToObject(tr, "internal_temp");
            if (fr[0] && sscanf(fr, "%lf", &v) == 1)
                cJSON_AddNumberToObject(tr, "rtc_temp", v);
            else
                cJSON_AddNullToObject(tr, "rtc_temp");
            cJSON_AddItemToArray(arr, tr);
        }
        if (!p) break;
    }
    free(data);
    return arr;
}

static void save_temperature_csv(const char *path, cJSON *arr)
{
    int count = cJSON_GetArraySize(arr);
    size_t cap = 64 + count * 64;
    char *buf = malloc(cap);
    if (!buf) { LOG_ERR("OOM saving %s", path); return; }

    int off = snprintf(buf, cap, "id,timestamp,internal_temp,rtc_temp\n");
    cJSON *item;
    cJSON_ArrayForEach(item, arr) {
        cJSON *it = cJSON_GetObjectItem(item, "internal_temp");
        cJSON *rt = cJSON_GetObjectItem(item, "rtc_temp");
        off += snprintf(buf + off, cap - off, "%d,%s,",
                cJSON_GetObjectItem(item, "id")->valueint,
                cJSON_GetStringValue(cJSON_GetObjectItem(item, "timestamp")));
        if (it && !cJSON_IsNull(it))
            off += snprintf(buf + off, cap - off, "%.2f", it->valuedouble);
        buf[off++] = ',';
        if (rt && !cJSON_IsNull(rt))
            off += snprintf(buf + off, cap - off, "%.2f", rt->valuedouble);
        buf[off++] = '\n';
    }
    write_file(path, buf, off);
    free(buf);
}

static cJSON *load_events_csv(const char *path)
{
    cJSON *arr = cJSON_CreateArray();
    size_t sz;
    char *data = read_file(path, &sz);
    if (!data) return arr;

    char line[256];
    const char *p = data;
    bool first = true;
    while ((p = next_line(p, line, sizeof(line))) != NULL || line[0]) {
        if (first) { first = false; if (!p) { break; } continue; }

        int id, relay_id, state, trigger_source;
        char ts[32]; int pos = 0;
        if (sscanf(line, "%d,%d,%31[^,],%d,%d%n",
                   &id, &relay_id, ts, &state, &trigger_source, &pos) < 5) {
            if (!p) { break; }
            continue;
        }

        cJSON *ev = cJSON_CreateObject();
        cJSON_AddNumberToObject(ev, "id", id);
        cJSON_AddNumberToObject(ev, "relay_id", relay_id);
        cJSON_AddStringToObject(ev, "timestamp", ts);
        cJSON_AddNumberToObject(ev, "state", state);
        cJSON_AddNumberToObject(ev, "trigger_source", trigger_source);

        const char *rest = line + pos;
        if (*rest == ',') rest++;
        const char *last_comma = strrchr(rest, ',');
        if (last_comma) {
            size_t reason_len = last_comma - rest;
            if (reason_len > 0) {
                char reason[192];
                if (reason_len >= sizeof(reason)) reason_len = sizeof(reason) - 1;
                memcpy(reason, rest, reason_len);
                reason[reason_len] = '\0';
                cJSON_AddStringToObject(ev, "reason", reason);
            } else {
                cJSON_AddNullToObject(ev, "reason");
            }
            const char *rule_str = last_comma + 1;
            int rule_id;
            if (*rule_str && sscanf(rule_str, "%d", &rule_id) == 1)
                cJSON_AddNumberToObject(ev, "rule_id", rule_id);
            else
                cJSON_AddNullToObject(ev, "rule_id");
        } else {
            cJSON_AddNullToObject(ev, "reason");
            cJSON_AddNullToObject(ev, "rule_id");
        }
        cJSON_AddItemToArray(arr, ev);
        if (!p) break;
    }
    free(data);
    return arr;
}

static void save_events_csv(const char *path, cJSON *arr)
{
    int count = cJSON_GetArraySize(arr);
    size_t cap = 128 + count * 256;
    char *buf = malloc(cap);
    if (!buf) { LOG_ERR("OOM saving %s", path); return; }

    int off = snprintf(buf, cap,
                       "id,relay_id,timestamp,state,trigger_source,reason,rule_id\n");
    cJSON *item;
    cJSON_ArrayForEach(item, arr) {
        cJSON *reason = cJSON_GetObjectItem(item, "reason");
        cJSON *rule   = cJSON_GetObjectItem(item, "rule_id");
        off += snprintf(buf + off, cap - off, "%d,%d,%s,%d,%d,",
                cJSON_GetObjectItem(item, "id")->valueint,
                cJSON_GetObjectItem(item, "relay_id")->valueint,
                cJSON_GetStringValue(cJSON_GetObjectItem(item, "timestamp")),
                cJSON_GetObjectItem(item, "state")->valueint,
                cJSON_GetObjectItem(item, "trigger_source")->valueint);
        if (reason && !cJSON_IsNull(reason))
            off += snprintf(buf + off, cap - off, "%s", reason->valuestring);
        buf[off++] = ',';
        if (rule && !cJSON_IsNull(rule))
            off += snprintf(buf + off, cap - off, "%d", rule->valueint);
        buf[off++] = '\n';
    }
    write_file(path, buf, off);
    free(buf);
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

int store_init(void)
{
    k_mutex_init(&s_mutex);

    s_users            = load_array(PATH_USERS);
    s_sessions         = load_array(PATH_SESSIONS);
    s_relays           = load_array(PATH_RELAYS);
    s_relay_rules      = load_array(PATH_RELAY_RULES);
    s_relay_events     = load_events_csv(PATH_RELAY_EVENTS);
    s_port_forwards    = load_array(PATH_PORT_FORWARDS);
    s_voltage_readings     = load_voltage_csv(PATH_VOLTAGE_READINGS);
    s_temperature_readings = load_temperature_csv(PATH_TEMPERATURE_READINGS);

    csv_ensure_header(PATH_RELAY_EVENTS,
                      "id,relay_id,timestamp,state,trigger_source,reason,rule_id\n");
    csv_ensure_header(PATH_VOLTAGE_READINGS, "id,timestamp,voltage\n");
    csv_ensure_header(PATH_TEMPERATURE_READINGS,
                      "id,timestamp,internal_temp,rtc_temp\n");

    s_settings = load_json_file(PATH_APP_SETTINGS);
    if (!s_settings || !cJSON_IsObject(s_settings)) {
        if (s_settings) cJSON_Delete(s_settings);
        s_settings = NULL;
    }

    LOG_INF("Store loaded (users=%d relays=%d rules=%d events=%d pf=%d vr=%d)",
            cJSON_GetArraySize(s_users),
            cJSON_GetArraySize(s_relays),
            cJSON_GetArraySize(s_relay_rules),
            cJSON_GetArraySize(s_relay_events),
            cJSON_GetArraySize(s_port_forwards),
            cJSON_GetArraySize(s_voltage_readings));
    return 0;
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
    cJSON_Delete(s_voltage_readings);     s_voltage_readings = NULL;
    cJSON_Delete(s_temperature_readings); s_temperature_readings = NULL;
}

void store_lock(void)   { k_mutex_lock(&s_mutex, K_FOREVER); }
void store_unlock(void) { k_mutex_unlock(&s_mutex); }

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

void store_clear_relays(void)
{
    cJSON_Delete(s_relays);
    s_relays = cJSON_CreateArray();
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

/* ── relay events (CSV-backed) ───────────────────────────────────────────── */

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

    char line[256];
    int n = snprintf(line, sizeof(line), "%d,%d,%s,%d,%d,",
                     id, relay_id, timestamp, state, trigger_source);
    if (reason)
        n += snprintf(line + n, sizeof(line) - n, "%s", reason);
    n += snprintf(line + n, sizeof(line) - n, ",");
    if (rule_id > 0)
        n += snprintf(line + n, sizeof(line) - n, "%d", rule_id);
    snprintf(line + n, sizeof(line) - n, "\n");
    csv_append_line(PATH_RELAY_EVENTS, line);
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
    if (changed) save_events_csv(PATH_RELAY_EVENTS, s_relay_events);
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
    save_events_csv(PATH_RELAY_EVENTS, s_relay_events);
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
    cJSON_AddStringToObject(s_settings, "wifi_ap_ssid", "IOX-Relay");
    cJSON_AddStringToObject(s_settings, "wifi_ap_password", "ioxrelay");
    cJSON_AddNumberToObject(s_settings, "wifi_ap_channel", 1);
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

/* ── voltage readings (CSV-backed) ───────────────────────────────────────── */

cJSON *store_get_voltage_readings(void) { return s_voltage_readings; }

int store_create_voltage_reading(const char *timestamp, double voltage)
{
    int id = next_id(s_voltage_readings);
    cJSON *vr = cJSON_CreateObject();
    cJSON_AddNumberToObject(vr, "id", id);
    cJSON_AddStringToObject(vr, "timestamp", timestamp);
    cJSON_AddNumberToObject(vr, "voltage", voltage);
    cJSON_AddItemToArray(s_voltage_readings, vr);

    char line[96];
    snprintf(line, sizeof(line), "%d,%s,%.4f\n", id, timestamp, voltage);
    csv_append_line(PATH_VOLTAGE_READINGS, line);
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
    if (changed) save_voltage_csv(PATH_VOLTAGE_READINGS, s_voltage_readings);
}

void store_clear_voltage_readings(void)
{
    cJSON_Delete(s_voltage_readings);
    s_voltage_readings = cJSON_CreateArray();
    save_voltage_csv(PATH_VOLTAGE_READINGS, s_voltage_readings);
}

/* ── temperature readings (CSV-backed) ───────────────────────────────────── */

cJSON *store_get_temperature_readings(void) { return s_temperature_readings; }

int store_create_temperature_reading(const char *timestamp,
                                     double internal_temp, double rtc_temp)
{
    int id = next_id(s_temperature_readings);
    cJSON *tr = cJSON_CreateObject();
    cJSON_AddNumberToObject(tr, "id", id);
    cJSON_AddStringToObject(tr, "timestamp", timestamp);
    if (internal_temp > -999.0)
        cJSON_AddNumberToObject(tr, "internal_temp", internal_temp);
    else
        cJSON_AddNullToObject(tr, "internal_temp");
    if (rtc_temp > -999.0)
        cJSON_AddNumberToObject(tr, "rtc_temp", rtc_temp);
    else
        cJSON_AddNullToObject(tr, "rtc_temp");
    cJSON_AddItemToArray(s_temperature_readings, tr);

    char line[96];
    int n = snprintf(line, sizeof(line), "%d,%s,", id, timestamp);
    if (internal_temp > -999.0)
        n += snprintf(line + n, sizeof(line) - n, "%.2f", internal_temp);
    n += snprintf(line + n, sizeof(line) - n, ",");
    if (rtc_temp > -999.0)
        n += snprintf(line + n, sizeof(line) - n, "%.2f", rtc_temp);
    snprintf(line + n, sizeof(line) - n, "\n");
    csv_append_line(PATH_TEMPERATURE_READINGS, line);
    return id;
}

void store_delete_old_temperature_readings(const char *cutoff_iso)
{
    bool changed = false;
    int idx = 0;
    cJSON *item = s_temperature_readings->child;
    while (item) {
        cJSON *next = item->next;
        const char *ts = cJSON_GetStringValue(cJSON_GetObjectItem(item, "timestamp"));
        if (ts && strcmp(ts, cutoff_iso) < 0) {
            cJSON_DeleteItemFromArray(s_temperature_readings, idx);
            changed = true;
        } else {
            idx++;
        }
        item = next;
    }
    if (changed) save_temperature_csv(PATH_TEMPERATURE_READINGS,
                                       s_temperature_readings);
}

void store_clear_temperature_readings(void)
{
    cJSON_Delete(s_temperature_readings);
    s_temperature_readings = cJSON_CreateArray();
    save_temperature_csv(PATH_TEMPERATURE_READINGS, s_temperature_readings);
}
