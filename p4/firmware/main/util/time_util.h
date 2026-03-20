#pragma once

#include <time.h>
#include <stddef.h>

/** Format time_t as ISO-8601 UTC string: "2024-01-15T10:30:00Z" */
void time_to_iso8601(time_t t, char *buf, size_t len);

/** Parse ISO-8601 UTC string to time_t. Returns 0 on failure. */
time_t iso8601_to_time(const char *s);

/** Current time as ISO-8601 UTC string into buf. */
void time_now_iso8601(char *buf, size_t len);
