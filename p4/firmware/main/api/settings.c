#include "settings.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"
#include "esp_log.h"
#include <string.h>

static const char *TAG = "settings_ep";

static cJSON *settings_to_api_json(cJSON *s)
{
    cJSON *j = cJSON_CreateObject();
    cJSON_AddNumberToObject(j, "id", cJSON_GetObjectItem(s, "id")->valueint);
    cJSON_AddStringToObject(j, "name",             cJSON_GetStringValue(cJSON_GetObjectItem(s, "name")) ?: "");
    cJSON_AddStringToObject(j, "description",      cJSON_GetStringValue(cJSON_GetObjectItem(s, "description")) ?: "");
    cJSON_AddStringToObject(j, "maintainerContactInfo", cJSON_GetStringValue(cJSON_GetObjectItem(s, "maintainer_contact_info")) ?: "");
    cJSON_AddStringToObject(j, "location",         cJSON_GetStringValue(cJSON_GetObjectItem(s, "location")) ?: "");
    cJSON_AddStringToObject(j, "smtpHost",         cJSON_GetStringValue(cJSON_GetObjectItem(s, "smtp_host")) ?: "");
    cJSON_AddNumberToObject(j, "smtpPort",         cJSON_GetObjectItem(s, "smtp_port")->valueint);
    cJSON_AddStringToObject(j, "smtpUsername",     cJSON_GetStringValue(cJSON_GetObjectItem(s, "smtp_username")) ?: "");
    cJSON_AddStringToObject(j, "smtpPassword",     cJSON_GetStringValue(cJSON_GetObjectItem(s, "smtp_password")) ?: "");
    cJSON_AddStringToObject(j, "smtpFromEmail",    cJSON_GetStringValue(cJSON_GetObjectItem(s, "smtp_from_email")) ?: "");
    cJSON_AddStringToObject(j, "smtpFromName",     cJSON_GetStringValue(cJSON_GetObjectItem(s, "smtp_from_name")) ?: "");
    cJSON_AddBoolToObject  (j, "smtpUseTls",       cJSON_GetObjectItem(s, "smtp_use_tls")->valueint);
    cJSON_AddBoolToObject  (j, "smtpUseStartTls",  cJSON_GetObjectItem(s, "smtp_use_start_tls")->valueint);
    cJSON_AddBoolToObject  (j, "relayNotificationEnabled",        cJSON_GetObjectItem(s, "relay_notification_enabled")->valueint);
    cJSON_AddStringToObject(j, "relayNotificationEmail",          cJSON_GetStringValue(cJSON_GetObjectItem(s, "relay_notification_email")) ?: "");
    cJSON_AddBoolToObject  (j, "relayNotificationPreventDuplicates", cJSON_GetObjectItem(s, "relay_notification_prevent_duplicates")->valueint);
    cJSON_AddNumberToObject(j, "relayNotificationCooldownMinutes", cJSON_GetObjectItem(s, "relay_notification_cooldown_minutes")->valueint);
    cJSON_AddBoolToObject  (j, "deviceRestartNotificationEnabled", cJSON_GetObjectItem(s, "device_restart_notification_enabled")->valueint);
    cJSON_AddStringToObject(j, "deviceRestartNotificationEmail",   cJSON_GetStringValue(cJSON_GetObjectItem(s, "device_restart_notification_email")) ?: "");
    cJSON_AddBoolToObject  (j, "voltageNotificationEnabled",      cJSON_GetObjectItem(s, "voltage_notification_enabled")->valueint);
    cJSON_AddStringToObject(j, "voltageNotificationEmail",        cJSON_GetStringValue(cJSON_GetObjectItem(s, "voltage_notification_email")) ?: "");
    cJSON_AddNumberToObject(j, "voltageHighThreshold",            cJSON_GetObjectItem(s, "voltage_high_threshold")->valuedouble);
    cJSON_AddNumberToObject(j, "voltageLowThreshold",             cJSON_GetObjectItem(s, "voltage_low_threshold")->valuedouble);
    cJSON_AddBoolToObject  (j, "ioxNetEnabled",                   cJSON_GetObjectItem(s, "iox_net_enabled")->valueint);
    cJSON *dst = cJSON_GetObjectItem(s, "device_start_time");
    (dst && !cJSON_IsNull(dst))
        ? cJSON_AddStringToObject(j, "deviceStartTime", dst->valuestring)
        : cJSON_AddNullToObject(j, "deviceStartTime");
    return j;
}

static esp_err_t get_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    db_lock();
    cJSON *s = store_get_settings();
    cJSON *j = s ? settings_to_api_json(s) : NULL;
    db_unlock();

    if (!j) return http_send_error(req, 500, "No settings row");
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static esp_err_t set_general_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    cJSON *body = http_parse_json_body(req);
    if (!body) return ESP_OK;

    cJSON *upd = cJSON_CreateObject();
    cJSON_AddStringToObject(upd, "name",                    cJSON_GetStringValue(cJSON_GetObjectItem(body,"name"))         ?: "");
    cJSON_AddStringToObject(upd, "description",             cJSON_GetStringValue(cJSON_GetObjectItem(body,"description"))  ?: "");
    cJSON_AddStringToObject(upd, "maintainer_contact_info", cJSON_GetStringValue(cJSON_GetObjectItem(body,"maintainerContactInfo")) ?: "");
    cJSON_AddStringToObject(upd, "location",                cJSON_GetStringValue(cJSON_GetObjectItem(body,"location"))     ?: "");

    db_lock();
    store_update_settings(upd);
    db_unlock();

    cJSON_Delete(upd);
    cJSON_Delete(body);
    return http_send_result(req, true, "General settings saved");
}

static esp_err_t set_smtp_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    cJSON *body = http_parse_json_body(req);
    if (!body) return ESP_OK;

#define GETS(key) cJSON_GetStringValue(cJSON_GetObjectItem(body, key)) ?: ""
#define GETN(key) ({ cJSON *_i = cJSON_GetObjectItem(body,key); _i ? (int)_i->valuedouble : 0; })
#define GETB(key) cJSON_IsTrue(cJSON_GetObjectItem(body, key)) ? 1 : 0
#define GETD(key) ({ cJSON *_i = cJSON_GetObjectItem(body,key); _i ? _i->valuedouble : 0.0; })

    cJSON *upd = cJSON_CreateObject();
    cJSON_AddStringToObject(upd, "smtp_host",       GETS("smtpHost"));
    cJSON_AddNumberToObject(upd, "smtp_port",       GETN("smtpPort"));
    cJSON_AddStringToObject(upd, "smtp_username",   GETS("smtpUsername"));
    cJSON_AddStringToObject(upd, "smtp_password",   GETS("smtpPassword"));
    cJSON_AddStringToObject(upd, "smtp_from_email", GETS("smtpFromEmail"));
    cJSON_AddStringToObject(upd, "smtp_from_name",  GETS("smtpFromName"));
    cJSON_AddNumberToObject(upd, "smtp_use_tls",    GETB("smtpUseTls"));
    cJSON_AddNumberToObject(upd, "smtp_use_start_tls", GETB("smtpUseStartTls"));
    cJSON_AddNumberToObject(upd, "relay_notification_enabled",            GETB("relayNotificationEnabled"));
    cJSON_AddStringToObject(upd, "relay_notification_email",              GETS("relayNotificationEmail"));
    cJSON_AddNumberToObject(upd, "relay_notification_prevent_duplicates", GETB("relayNotificationPreventDuplicates"));
    cJSON_AddNumberToObject(upd, "relay_notification_cooldown_minutes",   GETN("relayNotificationCooldownMinutes"));
    cJSON_AddNumberToObject(upd, "device_restart_notification_enabled",   GETB("deviceRestartNotificationEnabled"));
    cJSON_AddStringToObject(upd, "device_restart_notification_email",     GETS("deviceRestartNotificationEmail"));
    cJSON_AddNumberToObject(upd, "voltage_notification_enabled",          GETB("voltageNotificationEnabled"));
    cJSON_AddStringToObject(upd, "voltage_notification_email",            GETS("voltageNotificationEmail"));
    cJSON_AddNumberToObject(upd, "voltage_high_threshold",                GETD("voltageHighThreshold"));
    cJSON_AddNumberToObject(upd, "voltage_low_threshold",                 GETD("voltageLowThreshold"));

#undef GETS
#undef GETN
#undef GETB
#undef GETD

    db_lock();
    store_update_settings(upd);
    db_unlock();

    cJSON_Delete(upd);
    cJSON_Delete(body);
    return http_send_result(req, true, "SMTP settings saved");
}

static esp_err_t test_smtp_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    /* SMTP test not implemented on embedded — return informational response */
    cJSON *j = cJSON_CreateObject();
    cJSON_AddBoolToObject  (j, "success", false);
    cJSON_AddStringToObject(j, "message", "SMTP test not yet supported on this hardware");
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

const httpd_uri_t uri_settings_get         = { .uri="/api/settings",            .method=HTTP_GET,  .handler=get_handler          };
const httpd_uri_t uri_settings_set_general = { .uri="/api/settings/general",    .method=HTTP_PUT,  .handler=set_general_handler  };
const httpd_uri_t uri_settings_set_smtp    = { .uri="/api/settings/smtp",       .method=HTTP_PUT,  .handler=set_smtp_handler     };
const httpd_uri_t uri_settings_test_smtp   = { .uri="/api/settings/test-smtp",  .method=HTTP_POST, .handler=test_smtp_handler    };
