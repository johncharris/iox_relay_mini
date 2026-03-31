#pragma once

#include <stdbool.h>

// Initialise temperature monitoring. Returns 0 on success.
int temp_monitor_init(void);

// Get internal die temperature (Celsius). Returns NaN if unavailable.
double temp_monitor_get_internal(void);

// Returns true if an on-chip temp sensor is available.
bool temp_monitor_is_available(void);

// Start periodic temperature sampling + storage thread.
void temp_monitor_start_polling(void);
