#pragma once

#include "esp_err.h"

/**
 * Initialise the scheduler. Loads all active rules from the database
 * and starts cron timers and ping monitor tasks.
 * Call after relay_service_init().
 */
esp_err_t scheduler_init(void);

/** Reload all rules (call after a rule is added/updated/deleted). */
void scheduler_reload(void);
