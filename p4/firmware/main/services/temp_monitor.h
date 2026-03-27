#pragma once

#include "esp_err.h"

/**
 * Temperature monitor — reads the ESP32-P4 internal temperature sensor
 * and the DS3231SN on-die temperature every 10 seconds.
 *
 * Broadcasts readings via the WS_CHANNEL_TEMPERATURE WebSocket channel
 * and stores them to the JSON store every 5 minutes.
 */

/** Initialise sensors and start the monitoring task on Core 1. */
esp_err_t temp_monitor_init(void);

/** Return the most recent ESP32 internal temperature (°C), or 0 if unavailable. */
float temp_monitor_get_internal(void);

/** Return the most recent DS3231 temperature (°C), or 0 if unavailable. */
float temp_monitor_get_rtc(void);
