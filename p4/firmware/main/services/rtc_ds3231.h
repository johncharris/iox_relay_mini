#pragma once

#include "esp_err.h"
#include <time.h>
#include <stdbool.h>

/**
 * DS3231SN RTC driver (I2C address 0x68).
 *
 * Requires i2c_bus_init() to have been called first.
 * The DS3231SN also contains an on-die temperature sensor
 * (used for crystal compensation) readable via rtc_ds3231_get_temperature().
 */

/** Initialise the DS3231SN on the shared I2C bus. */
esp_err_t rtc_ds3231_init(void);

/** True if the DS3231SN was detected during init. */
bool rtc_ds3231_is_available(void);

/** Read current time from the RTC into a struct tm (UTC). */
esp_err_t rtc_ds3231_get_time(struct tm *out);

/** Write a struct tm (UTC) to the RTC. */
esp_err_t rtc_ds3231_set_time(const struct tm *t);

/** Read the DS3231 on-die temperature in degrees Celsius. */
esp_err_t rtc_ds3231_get_temperature(float *temp_c);

/** Sync the ESP32 system clock from the RTC. Returns ESP_OK on success. */
esp_err_t rtc_ds3231_sync_to_system(void);

/** Write the current ESP32 system time to the RTC. */
esp_err_t rtc_ds3231_sync_from_system(void);
