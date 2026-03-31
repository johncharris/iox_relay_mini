#include "settings.h"
#include "http_server.h"
#include "db/db.h"
#include "db/store.h"
#include "util/json_helpers.h"

#include <zephyr/logging/log.h>
#include "cJSON.h"
#include <string.h>

LOG_MODULE_REGISTER(api_settings, CONFIG_LOG_DEFAULT_LEVEL);

static cJSON *settings_to_api_json(cJSON *s)
{
    cJSON *j = cJSON_CreateObject();
    cJSON_AddNumberToObject(j, "id", cJSON_GetObjectItem(s, "id")->valueint);
    cJSON_AddStringToObject(j, "name", cJSON_GetStringValue(cJSON_GetObjectItem(s, "name")) ?: "");
    cJSON_AddStringToObject(j, "description", cJSON_GetStringValue(cJSON_GetObjectItem(s, "description")) ?: "");
    cJSON_AddStringToObject(j, "maintainerContactInfo", cJSON_GetStringValue(cJSON_GetObjectItem(s, "maintainer_contact_info")) ?: "");
    cJSON_AddStringToObject(j, "location", cJSON_GetStringValue(cJSON_GetObjectItem(s, "location")) ?: "");
    cJSON_AddStringToObject(j, "smtpHost", cJSON_GetStringValue(cJSON_GetObjectItem(s, "smtp_host")) ?: "");
    cJSON_AddNumberToObject(j, "smtpPort", cJSON_GetObjectItem(s, "smtp_port")->valueint);
    cJSON_AddStringToObject(j, "smtpUsername", cJSON_GetStringValue(cJSON_GetObjectItem(s, "smtp_username")) ?: "");
    cJSON_AddStringToObject(j, "smtpPassword", cJSON_GetStringValue(cJSON_GetObjectItem(s, "smtp_password")) ?: "");
    cJSON_AddStringToObject(j, "smtpFromEmail", cJSON_GetStringValue(cJSON_GetObjectItem(s, "smtp_from_email")) ?: "");
    cJSON_AddStringToObject(j, "smtpFromName", cJSON_GetStringValue(cJSON_GetObjectItem(s, "smtp_from_name")) ?: "");
    cJSON_AddBoolToObject(j, "smtpUseTls", cJSON_GetObjectItem(s, "smtp_use_tls")->valueint);
    cJSON_AddBoolToObject(j, "smtpUseStartTls", cJSON_GetObjectItem(s, "smtp_use_start_tls")->valueint);
    cJSON_AddBoolToObject(j, "relayNotificationEnabled", cJSON_GetObjectItem(s, "relay_notification_enabled")->valueint);
    cJSON_AddStringToObject(j, "relayNotificationEmail", cJSON_GetStringValue(cJSON_GetObjectItem(s, "relay_notification_email")) ?: "");
    cJSON_AddBoolToObject(j, "relayNotificationPreventDuplicates", cJSON_GetObjectItem(s, "relay_notification_prevent_duplicates")->valueint);
    cJSON_AddNumberToObject(j, "relayNotificationCooldownMinutes", cJSON_GetObjectItem(s, "relay_notification_cooldown_minutes")->valueint);
    cJSON_AddBoolToObject(j, "deviceRestartNotificationEnabled", cJSON_GetObjectItem(s, "device_restart_notification_enabled")->valueint);
    cJSON_AddStringToObject(j, "deviceRestartNotificationEmail", cJSON_GetStringValue(cJSON_GetObjectItem(s, "device_restart_notification_email")) ?: "");
    cJSON_AddBoolToObject(j, "voltageNotificationEnabled", cJSON_GetObjectItem(s, "voltage_notification_enabled")->valueint);
    cJSON_AddStringToObject(j, "voltageNotificationEmail", cJSON_GetStringValue(cJSON_GetObjectItem(s, "voltage_notification_email")) ?: "");
    cJSON_AddNumberToObject(j, "voltageHighThreshold", cJSON_GetObjectItem(s, "voltage_high_threshold")->valuedouble);
    cJSON_AddNumberToObject(j, "voltageLowThreshold", cJSON_GetObjectItem(s, "voltage_low_threshold")->valuedouble);
    cJSON_AddBoolToObject(j, "ioxNetEnabled", cJSON_GetObjectItem(s, "iox_net_enabled")->valueint);
    cJSON *dst = cJSON_GetObjectItem(s, "device_start_time");
    (dst && !cJSON_IsNull(dst))
        ? cJSON_AddStringToObject(j, "deviceStartTime", dst->valuestring)
        : cJSON_AddNullToObject(j, "deviceStartTime");
    return j;
}

static int get_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    db_lock();
    cJSON *s = store_get_settings();
    cJSON *j = s ? settings_to_api_json(s) : NULL;
    db_unlock();
    if (!j) return http_send_error(req, 500, "No settings row");
    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static int set_general_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    cJSON *body = http_parse_json_body(req);
    if (!body) return 0;
    cJSON *upd = cJSON_CreateObject();
    cJSON_AddStringToObject(upd, "name", cJSON_GetStringValue(cJSON_GetObjectItem(body, "name")) ?: "");
    cJSON_AddStringToObject(upd, "description", cJSON_GetStringValue(cJSON_GetObjectItem(body, "description")) ?: "");
    cJSON_AddStringToObject(upd, "maintainer_contact_info", cJSON_GetStringValue(cJSON_GetObjectItem(body, "maintainerContactInfo")) ?: "");
    cJSON_AddStringToObject(upd, "location", cJSON_GetStringValue(cJSON_GetObjectItem(body, "location")) ?: "");
    db_lock();
    store_update_settings(upd);
    db_unlock();
    cJSON_Delete(upd);
    cJSON_Delete(body);
    return http_send_result(req, true, "General settings saved");
}

static int set_smtp_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    cJSON *body = http_parse_json_body(req);
    if (!body) return 0;

    cJSON *upd = cJSON_CreateObject();
    cJSON_AddStringToObject(upd, "smtp_host", cJSON_GetStringValue(cJSON_GetObjectItem(body, "smtpHost")) ?: "");
    cJSON *sp = cJSON_GetObjectItem(body, "smtpPort");
    cJSON_AddNumberToObject(upd, "smtp_port", sp ? (int)sp->valuedouble : 0);
    cJSON_AddStringToObject(upd, "smtp_username", cJSON_GetStringValue(cJSON_GetObjectItem(body, "smtpUsername")) ?: "");
    cJSON_AddStringToObject(upd, "smtp_password", cJSON_GetStringValue(cJSON_GetObjectItem(body, "smtpPassword")) ?: "");
    cJSON_AddStringToObject(upd, "smtp_from_email", cJSON_GetStringValue(cJSON_GetObjectItem(body, "smtpFromEmail")) ?: "");
    cJSON_AddStringToObject(upd, "smtp_from_name", cJSON_GetStringValue(cJSON_GetObjectItem(body, "smtpFromName")) ?: "");
    cJSON_AddNumberToObject(upd, "smtp_use_tls", cJSON_IsTrue(cJSON_GetObjectItem(body, "smtpUseTls")) ? 1 : 0);
    cJSON_AddNumberToObject(upd, "smtp_use_start_tls", cJSON_IsTrue(cJSON_GetObjectItem(body, "smtpUseStartTls")) ? 1 : 0);
    cJSON_AddNumberToObject(upd, "relay_notification_enabled", cJSON_IsTrue(cJSON_GetObjectItem(body, "relayNotificationEnabled")) ? 1 : 0);
    cJSON_AddStringToObject(upd, "relay_notification_email", cJSON_GetStringValue(cJSON_GetObjectItem(body, "relayNotificationEmail")) ?: "");
    cJSON_AddNumberToObject(upd, "relay_notification_prevent_duplicates", cJSON_IsTrue(cJSON_GetObjectItem(body, "relayNotificationPreventDuplicates")) ? 1 : 0);
    cJSON *rncm = cJSON_GetObjectItem(body, "relayNotificationCooldownMinutes");
    cJSON_AddNumberToObject(upd, "relay_notification_cooldown_minutes", rncm ? (int)rncm->valuedouble : 0);
    cJSON_AddNumberToObject(upd, "device_restart_notification_enabled", cJSON_IsTrue(cJSON_GetObjectItem(body, "deviceRestartNotificationEnabled")) ? 1 : 0);
    cJSON_AddStringToObject(upd, "device_restart_notification_email", cJSON_GetStringValue(cJSON_GetObjectItem(body, "deviceRestartNotificationEmail")) ?: "");
    cJSON_AddNumberToObject(upd, "voltage_notification_enabled", cJSON_IsTrue(cJSON_GetObjectItem(body, "voltageNotificationEnabled")) ? 1 : 0);
    cJSON_AddStringToObject(upd, "voltage_notification_email", cJSON_GetStringValue(cJSON_GetObjectItem(body, "voltageNotificationEmail")) ?: "");
    cJSON *vht = cJSON_GetObjectItem(body, "voltageHighThreshold");
    cJSON_AddNumberToObject(upd, "voltage_high_threshold", vht ? vht->valuedouble : 0.0);
    cJSON *vlt = cJSON_GetObjectItem(body, "voltageLowThreshold");
    cJSON_AddNumberToObject(upd, "voltage_low_threshold", vlt ? vlt->valuedouble : 0.0);

    db_lock();
    store_update_settings(upd);
    db_unlock();
    cJSON_Delete(upd);
    cJSON_Delete(body);
    return http_send_result(req, true, "SMTP settings saved");
}

static int test_smtp_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    return http_send_result(req, false, "SMTP test not yet supported");
}

void settings_register_routes(void)
{
    http_server_register("/api/settings", HTTP_GET, get_handler, false);
    http_server_register("/api/settings/general", HTTP_PUT, set_general_handler, false);
    http_server_register("/api/settings/smtp", HTTP_PUT, set_smtp_handler, false);
    http_server_register("/api/settings/test-smtp", HTTP_POST, test_smtp_handler, false);
}
