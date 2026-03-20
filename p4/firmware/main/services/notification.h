#pragma once

/* SMTP notification service — stub placeholder.
 * Full implementation can be added once hardware SMTP access is verified. */

/** Send a relay state change notification email (fire and forget). */
void notification_relay_changed(int relay_id, int new_state, const char *reason);
