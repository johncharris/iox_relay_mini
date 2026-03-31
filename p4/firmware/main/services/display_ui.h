#pragma once

#include "lvgl.h"

/**
 * Build the read-only status UI (header, relay cards, metrics).
 * Must be called after display_init() with the LVGL lock held
 * or from within the adapter context.
 */
void display_ui_init(void);

/**
 * Start a periodic timer that refreshes the UI with live data
 * (relay states, IP, voltage, temperature, uptime, rule count).
 */
void display_ui_start(void);
