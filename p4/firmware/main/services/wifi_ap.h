#pragma once

#include "esp_err.h"
#include <stdbool.h>

/**
 * Initialise WiFi SoftAP via the ESP32-C6 co-processor (SDIO).
 *
 * Reads SSID, password, and channel from app_settings.  Starts
 * a DHCP server on 192.168.4.0/24.  Non-fatal — returns ESP_FAIL
 * if the C6 is not responding, allowing Ethernet-only operation.
 */
esp_err_t wifi_ap_init(void);

/** Return the AP gateway IP (typically "192.168.4.1"), or NULL if AP inactive. */
const char *wifi_ap_get_ip(void);

/** Return true if the SoftAP is running. */
bool wifi_ap_is_active(void);

/** Return the number of currently connected WiFi stations. */
int wifi_ap_get_client_count(void);
