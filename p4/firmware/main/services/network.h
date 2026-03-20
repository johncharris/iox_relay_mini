#pragma once

#include "esp_err.h"

/**
 * Initialise Ethernet (EMAC + external PHY) and start DHCP.
 *
 * PHY model and MDC/MDIO GPIO pins are configured here.
 * Verify against the Waveshare ESP32-P4 schematic before flashing:
 *   Common pin assignments on Waveshare P4 boards:
 *     MDC  = GPIO 31
 *     MDIO = GPIO 52
 *     PHY  = RTL8201 or LAN8720 (check via `idf.py menuconfig`)
 *
 * Blocks until IP address is obtained (or times out after 10 s).
 */
esp_err_t network_init(void);

/** Return current IPv4 address as a string, or NULL if not connected. */
const char *network_get_ip(void);
