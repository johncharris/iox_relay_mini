#include "notification.h"
#include "esp_log.h"

static const char *TAG = "notification";

void notification_relay_changed(int relay_id, int new_state, const char *reason)
{
    /* TODO: implement SMTP notification when mail credentials are configured */
    ESP_LOGD(TAG, "Relay %d → %d (%s) — notification stub",
             relay_id, new_state, reason ? reason : "");
}
