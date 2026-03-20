#pragma once

#include "esp_err.h"

/**
 * Insert default data if the tables are empty:
 *  - admin user (username=admin, password=admin)
 *  - 4 relays (GPIO pins 4,5,6,7 by default — adjust to match hardware)
 *  - 1 row in app_settings
 */
esp_err_t db_seed(void);
