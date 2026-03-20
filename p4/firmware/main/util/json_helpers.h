#pragma once

#include "esp_http_server.h"
#include "cJSON.h"
#include <stdbool.h>

/**
 * Read the full request body into a newly-allocated buffer.
 * Caller must free() the returned pointer.
 * Returns NULL on failure.
 */
char *http_read_body(httpd_req_t *req);

/**
 * Parse a JSON body from the request.
 * Returns NULL on parse error (also sends 400 to client).
 * Caller must cJSON_Delete() the result.
 */
cJSON *http_parse_json_body(httpd_req_t *req);

/** Send a JSON object response with the given HTTP status code. */
esp_err_t http_send_json(httpd_req_t *req, int status_code, cJSON *json);

/** Send a JSON error object: {"error": message} */
esp_err_t http_send_error(httpd_req_t *req, int status_code, const char *message);

/** Send a JSON success: {"success": true/false, "message": message} */
esp_err_t http_send_result(httpd_req_t *req, bool success, const char *message);

/**
 * Validate Bearer token from Authorization header.
 * Returns the user_id (>0) on success, or -1 and sends 401 on failure.
 */
int http_authenticate(httpd_req_t *req);

/** Get a string query parameter value. Returns NULL if not present. Caller frees. */
char *http_get_query_param(httpd_req_t *req, const char *key);

/** Extract :id suffix from URI like /api/relays/42 */
int http_uri_last_int(httpd_req_t *req);
