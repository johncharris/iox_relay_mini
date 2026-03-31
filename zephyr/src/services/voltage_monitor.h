#pragma once

#include <stdbool.h>

// Initialise the voltage monitor. Returns 0 on success.
int voltage_monitor_init(void);

// Get the latest voltage reading. Returns 0.0 if unavailable.
double voltage_monitor_get(void);

// Returns true if the voltage monitor hardware is available.
bool voltage_monitor_is_available(void);

// Start periodic voltage sampling + WS broadcast thread.
void voltage_monitor_start_polling(void);
