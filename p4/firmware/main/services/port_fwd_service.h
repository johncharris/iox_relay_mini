#pragma once

#include "esp_err.h"

/**
 * Start listener tasks for all enabled port forwarding rules.
 * Each rule gets a FreeRTOS task that accepts TCP connections on
 * the external port and proxies them to targetHost:internalPort.
 * Call after network_init().
 */
esp_err_t port_fwd_service_init(void);

/** Start/stop/reload a single rule by database id. */
void port_fwd_service_start_rule(int rule_id);
void port_fwd_service_stop_rule(int rule_id);
void port_fwd_service_reload_all(void);

typedef struct {
    int  rule_id;
    long packets_in;
    long packets_out;
    long bytes_in;
    long bytes_out;
} port_fwd_stats_t;

/** Get traffic stats for all active rules. Returns count written. */
int port_fwd_service_get_stats(port_fwd_stats_t *out, int max);
