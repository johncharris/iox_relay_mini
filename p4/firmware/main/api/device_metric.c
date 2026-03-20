#include "device_metric.h"
#include "ws_manager.h"
#include "util/json_helpers.h"
#include "esp_log.h"

static esp_err_t voltage_ws_handler(httpd_req_t *req)
{
    if (req->method == HTTP_GET) {
        int fd = httpd_req_to_sockfd(req);
        ws_manager_add_client(WS_CHANNEL_VOLTAGE, fd);
        return ESP_OK;
    }

    httpd_ws_frame_t frame = {.type = HTTPD_WS_TYPE_TEXT};
    esp_err_t ret = httpd_ws_recv_frame(req, &frame, 0);
    if (ret != ESP_OK) {
        ws_manager_remove_client(WS_CHANNEL_VOLTAGE, httpd_req_to_sockfd(req));
    }
    return ret;
}

const httpd_uri_t uri_device_metric_ws = {
    .uri          = "/ws/device-metric",
    .method       = HTTP_GET,
    .handler      = voltage_ws_handler,
    .is_websocket = true,
};
