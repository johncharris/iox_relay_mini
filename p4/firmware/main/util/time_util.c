#include "time_util.h"
#include <string.h>
#include <stdio.h>
#include <stdlib.h>

void time_to_iso8601(time_t t, char *buf, size_t len)
{
    struct tm tm_info;
    gmtime_r(&t, &tm_info);
    strftime(buf, len, "%Y-%m-%dT%H:%M:%SZ", &tm_info);
}

void time_now_iso8601(char *buf, size_t len)
{
    time_to_iso8601(time(NULL), buf, len);
}

time_t iso8601_to_time(const char *s)
{
    if (!s || !*s) return 0;
    struct tm tm_info = {0};
    if (sscanf(s, "%d-%d-%dT%d:%d:%d",
               &tm_info.tm_year, &tm_info.tm_mon,  &tm_info.tm_mday,
               &tm_info.tm_hour, &tm_info.tm_min,  &tm_info.tm_sec) != 6) {
        return 0;
    }
    tm_info.tm_year -= 1900;
    tm_info.tm_mon  -= 1;
    /* mktime interprets as local time; since ESP defaults to UTC, this works.
     * If TZ is set, temporarily override to UTC. */
    char *old_tz = getenv("TZ");
    setenv("TZ", "UTC0", 1);
    tzset();
    time_t result = mktime(&tm_info);
    if (old_tz) setenv("TZ", old_tz, 1);
    else        unsetenv("TZ");
    tzset();
    return result;
}
