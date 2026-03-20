#pragma once

#include "esp_err.h"

/**
 * Initialise the flat-file JSON store.
 * Must be called after the 'data' LittleFS partition is mounted.
 */
esp_err_t db_init(void);

/** Acquire the store mutex. Always call before accessing store data. */
void db_lock(void);

/** Release the store mutex. */
void db_unlock(void);

/** Close the store and release resources. */
void db_deinit(void);
