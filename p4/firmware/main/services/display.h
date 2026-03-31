#pragma once

#include "esp_err.h"

/**
 * Initialise the 4.3" MIPI-DSI LCD (ST7701) and GT911 touch controller,
 * then start LVGL via esp_lv_adapter.
 *
 * Must be called after i2c_bus_init() (touch shares the I2C bus).
 * Non-fatal — returns ESP_FAIL if the display hardware is not responding.
 */
esp_err_t display_init(void);
