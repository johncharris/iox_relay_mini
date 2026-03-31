#pragma once

// Initialise the scheduler. Loads rules and starts cron timer.
int scheduler_init(void);

// Reload all rules (call after a rule is added/updated/deleted).
void scheduler_reload(void);
