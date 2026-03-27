#pragma once

#include "driver/i2c_master.h"
#include "esp_err.h"

/**
 * Initialise the shared I2C master bus (SDA=GPIO7, SCL=GPIO8, 100 kHz).
 * Safe to call multiple times — only the first call creates the bus.
 */
esp_err_t i2c_bus_init(void);

/** Return the shared I2C bus handle (NULL if not initialised). */
i2c_master_bus_handle_t i2c_bus_get_handle(void);
