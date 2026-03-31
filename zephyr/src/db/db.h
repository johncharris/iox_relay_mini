#pragma once

/**
 * Initialise the flat-file JSON store.
 * Must be called after the data directory is available.
 */
int  db_init(void);

/** Acquire the store mutex. */
void db_lock(void);

/** Release the store mutex. */
void db_unlock(void);

/** Close the store and release resources. */
void db_deinit(void);
