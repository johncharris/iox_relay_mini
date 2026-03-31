#pragma once

// Initialise port forwarding service. Loads rules and starts listeners.
int port_fwd_service_init(void);

// Reload all rules (stop existing, start new).
void port_fwd_service_reload_all(void);

// Start/stop individual rules (currently just reloads all).
void port_fwd_service_start_rule(int rule_id);
void port_fwd_service_stop_rule(int rule_id);

typedef struct {
    int  rule_id;
    long packets_in;
    long packets_out;
    long bytes_in;
    long bytes_out;
} port_fwd_stats_t;

// Get traffic stats for all active rules. Returns count written.
int port_fwd_service_get_stats(port_fwd_stats_t *out, int max);
