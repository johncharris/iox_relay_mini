#pragma once

#include <stdbool.h>

typedef struct {
    int  rule_id;
    int  relay_id;
    int  action;
    char addr1[64];
    char addr2[64];
    int  inequality;      /* 0=single, 1=and, 2=or */
    int  frequency_sec;
    int  failures_before_action;
    int  wait_after_action_sec;
} ping_rule_t;

/** Add a ping rule (call before ping_monitor_start). */
void ping_monitor_add(int rule_id, int relay_id, int action,
                      const char *addr1, const char *addr2,
                      int inequality, int frequency_sec,
                      int failures_before_action, int wait_after_action_sec);

/** Start FreeRTOS tasks for all pending ping rules (Core 1). */
void ping_monitor_start(void);

/** Stop and delete all running ping monitor tasks. */
void ping_monitor_stop_all(void);

/** Ping result ring buffer for /api/ping-watch/recent */
typedef struct {
    long long timestamp_ms;
    int       relay_id;
    bool      success;
    char      address[64];
    char      message[128];
} ping_message_t;

#define PING_RING_SIZE 100
void ping_ring_push(const ping_message_t *msg);
int  ping_ring_get_recent(ping_message_t *out, int max);
