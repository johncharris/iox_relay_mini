/*
 * WebSocket client manager — channel-based tracking + broadcast.
 *
 * Ported from P4 ws_manager.c: FreeRTOS mutex → k_mutex,
 * httpd_ws_send_frame_async → ws_send_text.
 */

#include "ws_manager.h"
#include "ws_server.h"
#include "db/db.h"
#include "db/store.h"

#include <zephyr/kernel.h>
#include <zephyr/logging/log.h>

#include "cJSON.h"
#include <string.h>
#include <stdlib.h>

LOG_MODULE_REGISTER(ws_manager, CONFIG_LOG_DEFAULT_LEVEL);

#define MAX_CLIENTS_PER_CHANNEL 8

static struct k_mutex s_mutex;

static int s_clients[WS_CHANNEL_COUNT][MAX_CLIENTS_PER_CHANNEL];
static int s_client_count[WS_CHANNEL_COUNT];

void ws_manager_init(void)
{
    k_mutex_init(&s_mutex);
    memset(s_clients, -1, sizeof(s_clients));
    memset(s_client_count, 0, sizeof(s_client_count));
}

void ws_manager_add_client(ws_channel_t channel, int fd)
{
    k_mutex_lock(&s_mutex, K_FOREVER);
    for (int i = 0; i < MAX_CLIENTS_PER_CHANNEL; i++) {
        if (s_clients[channel][i] == -1) {
            s_clients[channel][i] = fd;
            s_client_count[channel]++;
            break;
        }
    }
    k_mutex_unlock(&s_mutex);
    LOG_DBG("WS client %d added to channel %d", fd, channel);
}

void ws_manager_remove_client(ws_channel_t channel, int fd)
{
    k_mutex_lock(&s_mutex, K_FOREVER);
    for (int i = 0; i < MAX_CLIENTS_PER_CHANNEL; i++) {
        if (s_clients[channel][i] == fd) {
            s_clients[channel][i] = -1;
            s_client_count[channel]--;
            break;
        }
    }
    k_mutex_unlock(&s_mutex);
}

void ws_manager_broadcast(ws_channel_t channel, const char *text, size_t len)
{
    if (!text) return;

    k_mutex_lock(&s_mutex, K_FOREVER);
    int fds[MAX_CLIENTS_PER_CHANNEL];
    int count = 0;
    for (int i = 0; i < MAX_CLIENTS_PER_CHANNEL; i++) {
        if (s_clients[channel][i] != -1) {
            fds[count++] = s_clients[channel][i];
        }
    }
    k_mutex_unlock(&s_mutex);

    for (int i = 0; i < count; i++) {
        if (ws_send_text(fds[i], text, len) != 0) {
            LOG_DBG("WS send failed fd=%d, removing", fds[i]);
            ws_manager_remove_client(channel, fds[i]);
        }
    }
}

void ws_relays_broadcast_relay_id(int relay_id)
{
    db_lock();
    cJSON *relay = store_find_relay(relay_id);
    cJSON *j = NULL;

    if (relay) {
        j = cJSON_CreateObject();
        cJSON_AddNumberToObject(j, "id",
            cJSON_GetObjectItem(relay, "id")->valueint);
        cJSON_AddNumberToObject(j, "relayNumber",
            cJSON_GetObjectItem(relay, "relay_number")->valueint);
        cJSON_AddStringToObject(j, "name",
            cJSON_GetStringValue(cJSON_GetObjectItem(relay, "name")) ?: "");
        cJSON_AddNumberToObject(j, "state",
            cJSON_GetObjectItem(relay, "state")->valueint);
        cJSON_AddNumberToObject(j, "gpioPin",
            cJSON_GetObjectItem(relay, "gpio_pin")->valueint);
        cJSON_AddBoolToObject(j, "showCycleOption",
            cJSON_GetObjectItem(relay, "show_cycle_option")->valueint);
        cJSON_AddBoolToObject(j, "showOnOffOption",
            cJSON_GetObjectItem(relay, "show_on_off_option")->valueint);
        cJSON_AddBoolToObject(j, "showOnHomeScreen",
            cJSON_GetObjectItem(relay, "show_on_home_screen")->valueint);
        cJSON_AddNumberToObject(j, "cycleDurationSec",
            cJSON_GetObjectItem(relay, "cycle_duration_sec")->valueint);
        cJSON_AddBoolToObject(j, "redIsEnergized",
            cJSON_GetObjectItem(relay, "red_is_energized")->valueint);
        cJSON_AddStringToObject(j, "onText",
            cJSON_GetStringValue(cJSON_GetObjectItem(relay, "on_text")) ?: "On");
        cJSON_AddStringToObject(j, "offText",
            cJSON_GetStringValue(cJSON_GetObjectItem(relay, "off_text")) ?: "Off");
        cJSON_AddNumberToObject(j, "defaultRelayState",
            cJSON_GetObjectItem(relay, "default_relay_state")->valueint);

        cJSON *cb = cJSON_GetObjectItem(relay, "cycle_button_label");
        if (cb && !cJSON_IsNull(cb))
            cJSON_AddStringToObject(j, "cycleButtonLabel", cb->valuestring);
        else
            cJSON_AddNullToObject(j, "cycleButtonLabel");

        cJSON *ton = cJSON_GetObjectItem(relay, "turn_on_button_label");
        if (ton && !cJSON_IsNull(ton))
            cJSON_AddStringToObject(j, "turnOnButtonLabel", ton->valuestring);
        else
            cJSON_AddNullToObject(j, "turnOnButtonLabel");

        cJSON *toff = cJSON_GetObjectItem(relay, "turn_off_button_label");
        if (toff && !cJSON_IsNull(toff))
            cJSON_AddStringToObject(j, "turnOffButtonLabel", toff->valuestring);
        else
            cJSON_AddNullToObject(j, "turnOffButtonLabel");

        cJSON_AddNullToObject(j, "rules");
    }
    db_unlock();

    if (j) {
        char *text = cJSON_PrintUnformatted(j);
        if (text) {
            ws_manager_broadcast(WS_CHANNEL_RELAYS, text, strlen(text));
            free(text);
        }
        cJSON_Delete(j);
    }
}
