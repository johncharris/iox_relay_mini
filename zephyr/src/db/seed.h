#pragma once

/**
 * Insert default data if the tables are empty:
 *  - admin user (username=admin, password=admin)
 *  - 4 relays
 *  - 1 row in app_settings
 */
int db_seed(void);
