#pragma once

#include "esp_err.h"

/**
 * Initialise the INA226 over I2C and start the voltage polling task.
 * Polls every 2 seconds. Broadcasts voltage readings via WebSocket.
 * Stores readings in the voltage_readings SQLite table.
 *
 * I2C configuration (adjust to match hardware):
 *   SDA = GPIO 7   SCL = GPIO 8   INA226 addr = 0x40
 */
esp_err_t voltage_monitor_init(void);

/** Return the most recent voltage reading in volts (0.0 if not available). */
float voltage_monitor_get_latest(void);
