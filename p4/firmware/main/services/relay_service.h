#pragma once

#include <stdbool.h>
#include "esp_err.h"

/* Trigger sources (matches Dart RelayTriggerSource enum) */
typedef enum {
    TRIGGER_RULE = 0,
    TRIGGER_API  = 1,
} relay_trigger_source_t;

/**
 * Initialise GPIO for all relays.
 * Reads relay configurations from the database.
 * Must be called after db_init() and db_seed().
 */
esp_err_t relay_service_init(void);

/**
 * Set a relay's energized state.
 *  - Updates the database
 *  - Drives the GPIO pin
 *  - Records a RelayEvent
 *  - Broadcasts update over the relay WebSocket
 *
 * @param relay_id      Database row id of the relay
 * @param energized     true = energize, false = de-energize
 * @param source        Who triggered this (rule or API)
 * @param rule_id       Rule that triggered (or -1)
 * @param reason        Optional reason string (may be NULL)
 */
esp_err_t relay_set_state(int relay_id, bool energized,
                          relay_trigger_source_t source,
                          int rule_id, const char *reason);

/**
 * Cycle a relay: flip to opposite state, wait cycle_duration_sec, flip back.
 * Runs in a background FreeRTOS task on Core 1.
 */
esp_err_t relay_cycle(int relay_id, relay_trigger_source_t source,
                      int rule_id, const char *reason);

/** Return the current energized state for a relay (by db id). */
bool relay_get_state(int relay_id);

/** De-energize all relay GPIO pins immediately (used during factory reset). */
void relay_service_all_off(void);
