#pragma once

#include <stdbool.h>

/**
 * Attempt to authenticate username/password.
 * On success, creates a session and writes the 64-char hex token into
 * token_out (must be at least 65 bytes).
 * Returns the user_id on success, or -1 on failure.
 */
int auth_login(const char *username, const char *password, char token_out[65]);

/**
 * Invalidate the session identified by token.
 * Returns true if a session was deleted.
 */
bool auth_logout(const char *token);

/**
 * Validate a bearer token.
 * Returns the user_id (>0) if valid and not expired, -1 otherwise.
 */
int auth_validate_token(const char *token);

/**
 * Change password for the given user_id.
 * current_password must match the stored hash.
 * Returns true on success.
 */
bool auth_change_password(int user_id,
                          const char *current_password,
                          const char *new_password);

/** Remove all expired sessions (called periodically). */
void auth_clean_expired_sessions(void);
