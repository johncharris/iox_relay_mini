#include "relays.h"
#include "ws_manager.h"
#include "services/relay_service.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"
#include "esp_log.h"
#include <string.h>
#include <stdlib.h>

__attribute__((unused)) static const char *TAG = "relays_ep";

/* ── helpers ─────────────────────────────────────────────────────────────── */

/** Convert a store relay object to API JSON (camelCase keys). */
static cJSON *relay_to_api_json(cJSON *r)
{
    cJSON *j = cJSON_CreateObject();
    cJSON_AddNumberToObject(j, "id",               cJSON_GetObjectItem(r, "id")->valueint);
    cJSON_AddNumberToObject(j, "relayNumber",       cJSON_GetObjectItem(r, "relay_number")->valueint);
    cJSON_AddStringToObject(j, "name",              cJSON_GetStringValue(cJSON_GetObjectItem(r, "name")) ?: "");
    cJSON_AddNumberToObject(j, "state",             cJSON_GetObjectItem(r, "state")->valueint);
    cJSON_AddNumberToObject(j, "gpioPin",           cJSON_GetObjectItem(r, "gpio_pin")->valueint);
    cJSON_AddBoolToObject  (j, "showCycleOption",   cJSON_GetObjectItem(r, "show_cycle_option")->valueint);
    cJSON_AddBoolToObject  (j, "showOnOffOption",   cJSON_GetObjectItem(r, "show_on_off_option")->valueint);
    cJSON_AddBoolToObject  (j, "showOnHomeScreen",  cJSON_GetObjectItem(r, "show_on_home_screen")->valueint);
    cJSON_AddNumberToObject(j, "cycleDurationSec",  cJSON_GetObjectItem(r, "cycle_duration_sec")->valueint);
    cJSON_AddBoolToObject  (j, "redIsEnergized",    cJSON_GetObjectItem(r, "red_is_energized")->valueint);
    cJSON_AddStringToObject(j, "onText",            cJSON_GetStringValue(cJSON_GetObjectItem(r, "on_text")) ?: "On");
    cJSON_AddStringToObject(j, "offText",           cJSON_GetStringValue(cJSON_GetObjectItem(r, "off_text")) ?: "Off");
    cJSON_AddNumberToObject(j, "defaultRelayState", cJSON_GetObjectItem(r, "default_relay_state")->valueint);

    cJSON *cb = cJSON_GetObjectItem(r, "cycle_button_label");
    (cb && !cJSON_IsNull(cb)) ? cJSON_AddStringToObject(j, "cycleButtonLabel", cb->valuestring)
                              : cJSON_AddNullToObject(j, "cycleButtonLabel");
    cJSON *ton = cJSON_GetObjectItem(r, "turn_on_button_label");
    (ton && !cJSON_IsNull(ton)) ? cJSON_AddStringToObject(j, "turnOnButtonLabel", ton->valuestring)
                                : cJSON_AddNullToObject(j, "turnOnButtonLabel");
    cJSON *toff = cJSON_GetObjectItem(r, "turn_off_button_label");
    (toff && !cJSON_IsNull(toff)) ? cJSON_AddStringToObject(j, "turnOffButtonLabel", toff->valuestring)
                                  : cJSON_AddNullToObject(j, "turnOffButtonLabel");
    /* Attach rules for this relay */
    int relay_id = cJSON_GetObjectItem(r, "id")->valueint;
    cJSON *rules_arr = cJSON_CreateArray();
    cJSON *all_rules = store_get_relay_rules();
    cJSON *rule;
    cJSON_ArrayForEach(rule, all_rules) {
        cJSON *rid = cJSON_GetObjectItem(rule, "relay_id");
        if (rid && rid->valueint == relay_id) {
            cJSON *rj = cJSON_CreateObject();
            cJSON_AddNumberToObject(rj, "id",                       cJSON_GetObjectItem(rule, "id")->valueint);
            cJSON_AddNumberToObject(rj, "relayId",                  rid->valueint);
            cJSON_AddNumberToObject(rj, "action",                   cJSON_GetObjectItem(rule, "action")->valueint);
            cJSON_AddNumberToObject(rj, "trigger",                  cJSON_GetObjectItem(rule, "trigger")->valueint);
            cJSON_AddNumberToObject(rj, "hour",                     cJSON_GetObjectItem(rule, "hour")->valueint);
            cJSON_AddNumberToObject(rj, "minute",                   cJSON_GetObjectItem(rule, "minute")->valueint);
            cJSON_AddNumberToObject(rj, "weekDay",                  cJSON_GetObjectItem(rule, "week_day")->valueint);
            cJSON *dis = cJSON_GetObjectItem(rule, "disabled");
            cJSON_AddBoolToObject  (rj, "disabled",                 dis ? dis->valueint : 0);
            cJSON *days = cJSON_GetObjectItem(rule, "days");
            if (days && cJSON_IsArray(days)) {
                cJSON_AddItemToObject(rj, "days", cJSON_Duplicate(days, true));
            } else if (days && cJSON_IsString(days)) {
                cJSON *parsed = cJSON_Parse(days->valuestring);
                cJSON_AddItemToObject(rj, "days", parsed ? parsed : cJSON_CreateArray());
            } else {
                cJSON_AddNullToObject(rj, "days");
            }
            cJSON_AddNumberToObject(rj, "pingInequality",           cJSON_GetObjectItem(rule, "ping_inequality")->valueint);
            cJSON_AddStringToObject(rj, "pingAddress1",  cJSON_GetStringValue(cJSON_GetObjectItem(rule, "ping_address1")) ?: "");
            cJSON_AddStringToObject(rj, "pingAddress2",  cJSON_GetStringValue(cJSON_GetObjectItem(rule, "ping_address2")) ?: "");
            cJSON_AddNumberToObject(rj, "pingFrequency",            cJSON_GetObjectItem(rule, "ping_frequency")->valueint);
            cJSON_AddNumberToObject(rj, "pingFailuresBeforeAction", cJSON_GetObjectItem(rule, "ping_failures_before_action")->valueint);
            cJSON_AddNumberToObject(rj, "pingWaitAfterActionSeconds", cJSON_GetObjectItem(rule, "ping_wait_after_action_sec")->valueint);
            cJSON_AddNumberToObject(rj, "retryCount",               cJSON_GetObjectItem(rule, "retry_count")->valueint);
            cJSON_AddItemToArray(rules_arr, rj);
        }
    }
    cJSON_AddItemToObject(j, "rules", rules_arr);
    return j;
}

/* ── GET /api/relays ─────────────────────────────────────────────────────── */

static esp_err_t get_all_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    db_lock();
    cJSON *relays = store_get_relays();
    cJSON *arr = cJSON_CreateArray();
    cJSON *item;
    cJSON_ArrayForEach(item, relays) {
        cJSON_AddItemToArray(arr, relay_to_api_json(item));
    }
    db_unlock();

    esp_err_t ret = http_send_json(req, 200, arr);
    cJSON_Delete(arr);
    return ret;
}

/* ── GET /api/relays/by-number/:n ────────────────────────────────────────── */

static esp_err_t get_by_number_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    int n = http_uri_last_int(req);

    db_lock();
    cJSON *relay = store_find_relay_by_number(n);
    cJSON *j = relay ? relay_to_api_json(relay) : NULL;
    db_unlock();

    if (!j) return http_send_error(req, 404, "Relay not found");
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

/* ── PUT /api/relays/:id ─────────────────────────────────────────────────── */

static esp_err_t update_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    int id = http_uri_last_int(req);

    cJSON *body = http_parse_json_body(req);
    if (!body) return ESP_OK;

    /* Build store-format update object */
    cJSON *upd = cJSON_CreateObject();
    cJSON *name = cJSON_GetObjectItem(body, "name");
    cJSON_AddStringToObject(upd, "name", cJSON_GetStringValue(name) ?: "");
    cJSON_AddNumberToObject(upd, "show_cycle_option",   cJSON_IsTrue(cJSON_GetObjectItem(body, "showCycleOption"))  ? 1 : 0);
    cJSON_AddNumberToObject(upd, "show_on_off_option",  cJSON_IsTrue(cJSON_GetObjectItem(body, "showOnOffOption"))  ? 1 : 0);
    cJSON_AddNumberToObject(upd, "show_on_home_screen", cJSON_IsTrue(cJSON_GetObjectItem(body, "showOnHomeScreen")) ? 1 : 0);
    cJSON *cds = cJSON_GetObjectItem(body, "cycleDurationSec");
    cJSON_AddNumberToObject(upd, "cycle_duration_sec", cds ? (int)cds->valuedouble : 30);
    cJSON_AddNumberToObject(upd, "red_is_energized", cJSON_IsTrue(cJSON_GetObjectItem(body, "redIsEnergized")) ? 1 : 0);
    cJSON_AddStringToObject(upd, "on_text",  cJSON_GetStringValue(cJSON_GetObjectItem(body, "onText"))  ?: "On");
    cJSON_AddStringToObject(upd, "off_text", cJSON_GetStringValue(cJSON_GetObjectItem(body, "offText")) ?: "Off");
    cJSON *drs = cJSON_GetObjectItem(body, "defaultRelayState");
    cJSON_AddNumberToObject(upd, "default_relay_state", drs ? (int)drs->valuedouble : 0);
    const char *cbl = cJSON_GetStringValue(cJSON_GetObjectItem(body, "cycleButtonLabel"));
    cbl ? cJSON_AddStringToObject(upd, "cycle_button_label", cbl)
        : cJSON_AddNullToObject(upd, "cycle_button_label");
    const char *ton = cJSON_GetStringValue(cJSON_GetObjectItem(body, "turnOnButtonLabel"));
    ton ? cJSON_AddStringToObject(upd, "turn_on_button_label", ton)
        : cJSON_AddNullToObject(upd, "turn_on_button_label");
    const char *toff = cJSON_GetStringValue(cJSON_GetObjectItem(body, "turnOffButtonLabel"));
    toff ? cJSON_AddStringToObject(upd, "turn_off_button_label", toff)
         : cJSON_AddNullToObject(upd, "turn_off_button_label");

    db_lock();
    store_update_relay(id, upd);
    db_unlock();

    cJSON_Delete(upd);
    cJSON_Delete(body);
    ws_relays_broadcast_relay_id(id);

    /* Return updated relay */
    db_lock();
    cJSON *relay = store_find_relay(id);
    cJSON *j = relay ? relay_to_api_json(relay) : NULL;
    db_unlock();

    if (!j) return http_send_error(req, 404, "Relay not found");
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

// POST /api/relays/:id/state  AND  /api/relays/:id/cycle
// httpd_uri_match_wildcard only supports wildcard at end of a pattern,
// so we use a single /api/relays/ POST handler and dispatch by suffix.

static esp_err_t relay_post_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    const char *uri = req->uri;
    int id = -1;
    const char *suffix = NULL;

    /* Parse /api/relays/<id>/<action> */
    sscanf(uri, "/api/relays/%d", &id);
    if (id < 0) return http_send_error(req, 400, "Invalid relay id");

    /* Find the action suffix after the id */
    char prefix[32];
    snprintf(prefix, sizeof(prefix), "/api/relays/%d/", id);
    if (strncmp(uri, prefix, strlen(prefix)) == 0) {
        suffix = uri + strlen(prefix);
    }

    if (!suffix) return http_send_error(req, 400, "Missing action (state or cycle)");

    if (strcmp(suffix, "state") == 0) {
        cJSON *body = http_parse_json_body(req);
        if (!body) return ESP_OK;

        cJSON *en_item = cJSON_GetObjectItem(body, "energized");
        bool energized = cJSON_IsTrue(en_item);
        const char *reason = cJSON_GetStringValue(cJSON_GetObjectItem(body, "reason"));

        cJSON_Delete(body);
        relay_set_state(id, energized, TRIGGER_API, -1, reason);

        cJSON *j = cJSON_CreateObject();
        cJSON_AddBoolToObject(j, "success", true);
        esp_err_t ret = http_send_json(req, 200, j);
        cJSON_Delete(j);
        return ret;
    }

    if (strcmp(suffix, "cycle") == 0) {
        cJSON *body = NULL;
        const char *reason = NULL;
        if (req->content_len > 0) {
            body  = http_parse_json_body(req);
            if (body) reason = cJSON_GetStringValue(cJSON_GetObjectItem(body, "reason"));
        }

        relay_cycle(id, TRIGGER_API, -1, reason);
        if (body) cJSON_Delete(body);

        cJSON *j = cJSON_CreateObject();
        cJSON_AddBoolToObject(j, "success", true);
        esp_err_t ret = http_send_json(req, 200, j);
        cJSON_Delete(j);
        return ret;
    }

    return http_send_error(req, 404, "Unknown action");
}

/* ── WS /ws/relays ───────────────────────────────────────────────────────── */

static esp_err_t relays_ws_handler(httpd_req_t *req)
{
    if (req->method == HTTP_GET) {
        /* New client connected (handshake already done by framework) */
        int fd = httpd_req_to_sockfd(req);
        ws_manager_add_client(WS_CHANNEL_RELAYS, fd);

        /* Send all current relays immediately after connect */
        db_lock();
        cJSON *relays = store_get_relays();
        cJSON *item;
        cJSON_ArrayForEach(item, relays) {
            cJSON *j = relay_to_api_json(item);
            char  *text = cJSON_PrintUnformatted(j);
            cJSON_Delete(j);
            if (text) {
                httpd_ws_frame_t frame = {
                    .type    = HTTPD_WS_TYPE_TEXT,
                    .payload = (uint8_t *)text,
                    .len     = strlen(text),
                    .final   = true,
                };
                httpd_ws_send_frame(req, &frame);
                free(text);
            }
        }
        db_unlock();
        return ESP_OK;
    }

    /* Handle incoming frames (ping/close) */
    httpd_ws_frame_t frame = {.type = HTTPD_WS_TYPE_TEXT};
    esp_err_t ret = httpd_ws_recv_frame(req, &frame, 0);
    if (ret != ESP_OK) {
        int fd = httpd_req_to_sockfd(req);
        ws_manager_remove_client(WS_CHANNEL_RELAYS, fd);
    }
    return ret;
}

const httpd_uri_t uri_relays_get_all = {
    .uri     = "/api/relays",
    .method  = HTTP_GET,
    .handler = get_all_handler,
};
const httpd_uri_t uri_relays_get_by_number = {
    .uri     = "/api/relays/by-number/*",
    .method  = HTTP_GET,
    .handler = get_by_number_handler,
};
const httpd_uri_t uri_relays_update = {
    .uri     = "/api/relays/*",
    .method  = HTTP_PUT,
    .handler = update_handler,
};
const httpd_uri_t uri_relays_post = {
    .uri     = "/api/relays/*",
    .method  = HTTP_POST,
    .handler = relay_post_handler,
};
const httpd_uri_t uri_relays_ws = {
    .uri        = "/ws/relays",
    .method     = HTTP_GET,
    .handler    = relays_ws_handler,
    .is_websocket = true,
};
