#pragma once

#include <stdbool.h>

// Initialise WiFi SoftAP. Returns 0 on success, negative on failure.
int wifi_ap_init(void);

// Return the AP gateway IP string, or NULL if inactive.
const char *wifi_ap_get_ip(void);

// Return true if the SoftAP is running.
bool wifi_ap_is_active(void);

// Return the number of connected WiFi stations.
int wifi_ap_get_client_count(void);
