#pragma once

#include "esp_err.h"
#include "esp_http_server.h"

/** Start the HTTP server and register all URI handlers. Returns the server handle. */
httpd_handle_t server_start(void);
