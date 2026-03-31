#pragma once

#include <stdbool.h>

// Trigger sources for relay events
#define TRIGGER_API       0
#define TRIGGER_SCHEDULE  1
#define TRIGGER_PING      2
#define TRIGGER_BOOT      3

// Set a relay state (energized=true means ON).
void relay_set_state(int relay_id, bool energized, int trigger_source,
                     int rule_id, const char *reason);

// Cycle a relay (turn on, wait cycle_duration_sec, turn off).
void relay_cycle(int relay_id, int trigger_source, int rule_id,
                 const char *reason);

// Turn all relays off.
void relay_service_all_off(void);

// Initialise relay GPIO (or stubs on native_sim).
int relay_service_init(void);
