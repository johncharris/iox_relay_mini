#pragma once
#include "esp_http_server.h"

/* Catch-all handler: serves files from LittleFS /www partition */
extern const httpd_uri_t uri_static_files;
