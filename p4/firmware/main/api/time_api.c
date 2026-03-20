#include "time_api.h"
#include "util/json_helpers.h"
#include "util/time_util.h"
#include "esp_sntp.h"
#include "esp_log.h"
#include <time.h>
#include <string.h>
#include <stdlib.h>

static const char *TAG = "time_ep";

static esp_err_t time_get_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;

    time_t now = time(NULL);
    char now_str[32];
    time_to_iso8601(now, now_str, sizeof(now_str));

    /* Timezone: read TZ env var or default to UTC */
    const char *tz = getenv("TZ");
    if (!tz) tz = "UTC";

    cJSON *j = cJSON_CreateObject();
    cJSON_AddStringToObject(j, "timeZone", tz);
    cJSON_AddBoolToObject  (j, "ntp", esp_sntp_enabled());
    cJSON_AddStringToObject(j, "dateTime", now_str);
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static esp_err_t set_timezone_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    cJSON *body = http_parse_json_body(req);
    if (!body) return ESP_OK;

    const char *tz = cJSON_GetStringValue(cJSON_GetObjectItem(body, "timezone"));
    if (!tz || !*tz) {
        cJSON_Delete(body);
        return http_send_error(req, 400, "timezone required");
    }
    setenv("TZ", tz, 1);
    tzset();
    cJSON_Delete(body);

    cJSON *j = cJSON_CreateObject();
    cJSON_AddNumberToObject(j, "status", 200);
    cJSON_AddStringToObject(j, "message", "Timezone set");
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static esp_err_t set_clock_handler(httpd_req_t *req)
{
    if (http_authenticate(req) < 0) return ESP_OK;
    cJSON *body = http_parse_json_body(req);
    if (!body) return ESP_OK;

    const char *dt_str = cJSON_GetStringValue(cJSON_GetObjectItem(body, "dateTime"));
    if (!dt_str) {
        cJSON_Delete(body);
        return http_send_error(req, 400, "dateTime required");
    }

    time_t t = iso8601_to_time(dt_str);
    if (t == 0) {
        cJSON_Delete(body);
        return http_send_error(req, 400, "Invalid dateTime format");
    }

    struct timeval tv = { .tv_sec = t, .tv_usec = 0 };
    settimeofday(&tv, NULL);
    cJSON_Delete(body);

    cJSON *j = cJSON_CreateObject();
    cJSON_AddNumberToObject(j, "status", 200);
    cJSON_AddStringToObject(j, "message", "Clock set");
    esp_err_t ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

const httpd_uri_t uri_time_get          = { .uri="/api/time",               .method=HTTP_GET, .handler=time_get_handler          };
const httpd_uri_t uri_time_set_timezone = { .uri="/api/time/timezone",       .method=HTTP_PUT, .handler=set_timezone_handler      };
const httpd_uri_t uri_time_set_clock    = { .uri="/api/time/clock",          .method=HTTP_PUT, .handler=set_clock_handler         };
