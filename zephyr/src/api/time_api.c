#include "time_api.h"
#include "http_server.h"
#include "util/json_helpers.h"
#include "util/time_util.h"

#include <zephyr/logging/log.h>
#include "cJSON.h"
#include <time.h>
#include <sys/time.h>
#include <stdlib.h>
#include <string.h>

LOG_MODULE_REGISTER(api_time, CONFIG_LOG_DEFAULT_LEVEL);

static int time_get_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;

    time_t now = time(NULL);
    char now_str[32];
    time_to_iso8601(now, now_str, sizeof(now_str));

    const char *tz = getenv("TZ");
    if (!tz) tz = "UTC";

    cJSON *j = cJSON_CreateObject();
    cJSON_AddStringToObject(j, "timeZone", tz);
    cJSON_AddBoolToObject(j, "ntp", false); // TODO: check SNTP status
    cJSON_AddStringToObject(j, "dateTime", now_str);
    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static int set_timezone_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    cJSON *body = http_parse_json_body(req);
    if (!body) return 0;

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
    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

static int set_clock_handler(struct http_request *req)
{
    if (http_authenticate(req) < 0) return 0;
    cJSON *body = http_parse_json_body(req);
    if (!body) return 0;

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

    struct timespec ts = { .tv_sec = t, .tv_nsec = 0 };
    clock_settime(CLOCK_REALTIME, &ts);
    cJSON_Delete(body);

    cJSON *j = cJSON_CreateObject();
    cJSON_AddNumberToObject(j, "status", 200);
    cJSON_AddStringToObject(j, "message", "Clock set");
    int ret = http_send_json(req, 200, j);
    cJSON_Delete(j);
    return ret;
}

void time_api_register_routes(void)
{
    http_server_register("/api/time", HTTP_GET, time_get_handler, false);
    http_server_register("/api/time/timezone", HTTP_PUT, set_timezone_handler, false);
    http_server_register("/api/time/clock", HTTP_PUT, set_clock_handler, false);
}
