#pragma once

#include "esp_http_server.h"

// GET /api/temperature/current — current internal + RTC temps
extern const httpd_uri_t uri_temperature_current;

// GET /api/temperature/history — historical temperature readings
extern const httpd_uri_t uri_temperature_history;

// GET /api/rtc/time — read DS3231 RTC time
extern const httpd_uri_t uri_rtc_get_time;

// POST /api/rtc/sync — sync RTC <-> system clock
extern const httpd_uri_t uri_rtc_sync;

// WS /ws/temperature — temperature WebSocket
extern const httpd_uri_t uri_temperature_ws;
