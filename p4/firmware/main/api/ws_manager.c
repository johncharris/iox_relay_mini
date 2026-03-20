#include "ws_manager.h"
#include "db/db.h"
#include "db/store.h"
#include "esp_log.h"
#include "freertos/FreeRTOS.h"
#include "freertos/semphr.h"
#include "cJSON.h"
#include <string.h>
#include <stdlib.h>

static const char *TAG = "ws_mgr";
#define MAX_CLIENTS_PER_CHANNEL 8

static httpd_handle_t s_server = NULL;
static SemaphoreHandle_t s_mutex = NULL;

static int s_clients[WS_CHANNEL_COUNT][MAX_CLIENTS_PER_CHANNEL];
static int s_client_count[WS_CHANNEL_COUNT];

void ws_manager_set_server(httpd_handle_t server)
{
    s_server = server;
    if (!s_mutex) s_mutex = xSemaphoreCreateMutex();
    memset(s_clients, -1, sizeof(s_clients));
    memset(s_client_count, 0, sizeof(s_client_count));
}

void ws_manager_add_client(ws_channel_t channel, int fd)
{
    xSemaphoreTake(s_mutex, portMAX_DELAY);
    for (int i = 0; i < MAX_CLIENTS_PER_CHANNEL; i++) {
        if (s_clients[channel][i] == -1) {
            s_clients[channel][i] = fd;
            s_client_count[channel]++;
            break;
        }
    }
    xSemaphoreGive(s_mutex);
    ESP_LOGD(TAG, "WS client %d added to channel %d", fd, channel);
}

void ws_manager_remove_client(ws_channel_t channel, int fd)
{
    xSemaphoreTake(s_mutex, portMAX_DELAY);
    for (int i = 0; i < MAX_CLIENTS_PER_CHANNEL; i++) {
        if (s_clients[channel][i] == fd) {
            s_clients[channel][i] = -1;
            s_client_count[channel]--;
            break;
        }
    }
    xSemaphoreGive(s_mutex);
}

void ws_manager_broadcast(ws_channel_t channel, const char *text, size_t len)
{
    if (!s_server || !text) return;

    xSemaphoreTake(s_mutex, portMAX_DELAY);
    int fds[MAX_CLIENTS_PER_CHANNEL];
    int count = 0;
    for (int i = 0; i < MAX_CLIENTS_PER_CHANNEL; i++) {
        if (s_clients[channel][i] != -1) fds[count++] = s_clients[channel][i];
    }
    xSemaphoreGive(s_mutex);

    httpd_ws_frame_t frame = {
        .type    = HTTPD_WS_TYPE_TEXT,
        .payload = (uint8_t *)text,
        .len     = len,
        .final   = true,
    };

    for (int i = 0; i < count; i++) {
        esp_err_t err = httpd_ws_send_frame_async(s_server, fds[i], &frame);
        if (err != ESP_OK) {
            ESP_LOGD(TAG, "WS send failed fd=%d, removing", fds[i]);
            ws_manager_remove_client(channel, fds[i]);
        }
    }
}

/* Build relay JSON and broadcast to the relay channel */
void ws_relays_broadcast_relay_id(int relay_id)
{
    db_lock();
    cJSON *relay = store_find_relay(relay_id);
    cJSON *j = NULL;

    if (relay) {
        j = cJSON_CreateObject();
        cJSON_AddNumberToObject(j, "id",                cJSON_GetObjectItem(relay, "id")->valueint);
        cJSON_AddNumberToObject(j, "relayNumber",       cJSON_GetObjectItem(relay, "relay_number")->valueint);
        cJSON_AddStringToObject(j, "name",   cJSON_GetStringValue(cJSON_GetObjectItem(relay, "name")) ?: "");
        cJSON_AddNumberToObject(j, "state",             cJSON_GetObjectItem(relay, "state")->valueint);
        cJSON_AddNumberToObject(j, "gpioPin",           cJSON_GetObjectItem(relay, "gpio_pin")->valueint);
        cJSON_AddBoolToObject  (j, "showCycleOption",   cJSON_GetObjectItem(relay, "show_cycle_option")->valueint);
        cJSON_AddBoolToObject  (j, "showOnOffOption",   cJSON_GetObjectItem(relay, "show_on_off_option")->valueint);
        cJSON_AddBoolToObject  (j, "showOnHomeScreen",  cJSON_GetObjectItem(relay, "show_on_home_screen")->valueint);
        cJSON_AddNumberToObject(j, "cycleDurationSec",  cJSON_GetObjectItem(relay, "cycle_duration_sec")->valueint);
        cJSON_AddBoolToObject  (j, "redIsEnergized",    cJSON_GetObjectItem(relay, "red_is_energized")->valueint);
        cJSON_AddStringToObject(j, "onText",  cJSON_GetStringValue(cJSON_GetObjectItem(relay, "on_text")) ?: "On");
        cJSON_AddStringToObject(j, "offText", cJSON_GetStringValue(cJSON_GetObjectItem(relay, "off_text")) ?: "Off");
        cJSON_AddNumberToObject(j, "defaultRelayState", cJSON_GetObjectItem(relay, "default_relay_state")->valueint);
        cJSON *cb = cJSON_GetObjectItem(relay, "cycle_button_label");
        if (cb && !cJSON_IsNull(cb)) cJSON_AddStringToObject(j, "cycleButtonLabel", cb->valuestring);
        else cJSON_AddNullToObject(j, "cycleButtonLabel");
        cJSON *ton = cJSON_GetObjectItem(relay, "turn_on_button_label");
        if (ton && !cJSON_IsNull(ton)) cJSON_AddStringToObject(j, "turnOnButtonLabel", ton->valuestring);
        else cJSON_AddNullToObject(j, "turnOnButtonLabel");
        cJSON *toff = cJSON_GetObjectItem(relay, "turn_off_button_label");
        if (toff && !cJSON_IsNull(toff)) cJSON_AddStringToObject(j, "turnOffButtonLabel", toff->valuestring);
        else cJSON_AddNullToObject(j, "turnOffButtonLabel");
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
