#pragma once

#include "api/http_server.h"
#include "cJSON.h"
#include <stdbool.h>

/* Read the full request body into a newly-allocated buffer.
 * Caller must free() the returned pointer. Returns NULL on failure. */
char *http_read_body(struct http_request *req);

/* Parse a JSON body from the request.
 * Returns NULL on parse error (also sends 400 to client).
 * Caller must cJSON_Delete() the result. */
cJSON *http_parse_json_body(struct http_request *req);

/* Send a JSON object response with the given HTTP status code. */
int http_send_json(struct http_request *req, int status_code, cJSON *json);

/* Send a JSON error object: {"error": message} */
int http_send_error(struct http_request *req, int status_code,
                    const char *message);

/* Send a JSON success: {"success": true/false, "message": message} */
int http_send_result(struct http_request *req, bool success,
                     const char *message);

/* Validate Bearer token from Authorization header or ?token= query param.
 * Returns the user_id (>0) on success, or -1 and sends 401 on failure. */
int http_authenticate(struct http_request *req);
