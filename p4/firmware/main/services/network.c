#include "network.h"
#include "esp_log.h"
#include "esp_eth.h"
#include "esp_eth_mac_esp.h"
#include "esp_eth_phy.h"
#include "esp_netif.h"
#include "esp_event.h"
#include "freertos/FreeRTOS.h"
#include "freertos/event_groups.h"
#include <string.h>
#include "soc/emac_mac_struct.h"

extern emac_mac_dev_t EMAC_MAC;

static const char *TAG = "network";

// Waveshare ESP32-P4-WIFI6-Touch-LCD-4.3 + external LAN8720 RMII module
// RMII data pins: TXD0=34, TXD1=35, TX_EN=49, RXD0=29, RXD1=30, CRS_DV=28
// 50MHz RMII clock input from LAN8720 module on GPIO 50 (EMAC_CLK_EXT_IN)
#define ETH_MDC_GPIO    31
#define ETH_MDIO_GPIO   52
#define ETH_PHY_ADDR    ESP_ETH_PHY_ADDR_AUTO  // scan MDIO bus for the PHY
#define ETH_PHY_RST_GPIO -1    // set to 51 if nRST is wired to GPIO 51

static EventGroupHandle_t s_eth_event_group;
#define ETH_CONNECTED_BIT BIT0

static char s_ip_addr[16] = {0};

static void eth_event_handler(void *arg, esp_event_base_t event_base,
                              int32_t event_id, void *event_data)
{
    switch (event_id) {
    case ETHERNET_EVENT_CONNECTED:
        ESP_LOGI(TAG, "Ethernet link up");
        break;
    case ETHERNET_EVENT_DISCONNECTED:
        ESP_LOGI(TAG, "Ethernet link down");
        memset(s_ip_addr, 0, sizeof(s_ip_addr));
        break;
    case ETHERNET_EVENT_START:
        ESP_LOGI(TAG, "Ethernet started");
        break;
    case ETHERNET_EVENT_STOP:
        ESP_LOGI(TAG, "Ethernet stopped");
        break;
    default:
        break;
    }
}

static void got_ip_event_handler(void *arg, esp_event_base_t event_base,
                                 int32_t event_id, void *event_data)
{
    ip_event_got_ip_t *event = (ip_event_got_ip_t *)event_data;
    snprintf(s_ip_addr, sizeof(s_ip_addr), IPSTR, IP2STR(&event->ip_info.ip));
    ESP_LOGI(TAG, "Got IP: %s", s_ip_addr);
    xEventGroupSetBits(s_eth_event_group, ETH_CONNECTED_BIT);
}

esp_err_t network_init(void)
{
    s_eth_event_group = xEventGroupCreate();

    ESP_ERROR_CHECK(esp_netif_init());
    ESP_ERROR_CHECK(esp_event_loop_create_default());

    esp_netif_config_t netif_cfg = ESP_NETIF_DEFAULT_ETH();
    esp_netif_t *eth_netif = esp_netif_new(&netif_cfg);

    // Internal EMAC — default config already sets correct RMII data pins
    // (TXD0=34, TXD1=35, TX_EN=49, RXD0=29, RXD1=30, CRS_DV=28)
    // and clock input on GPIO 50 (EMAC_CLK_EXT_IN)
    eth_esp32_emac_config_t emac_config = ETH_ESP32_EMAC_DEFAULT_CONFIG();
    emac_config.smi_gpio.mdc_num  = ETH_MDC_GPIO;
    emac_config.smi_gpio.mdio_num = ETH_MDIO_GPIO;

    eth_mac_config_t mac_config = ETH_MAC_DEFAULT_CONFIG();
    esp_eth_mac_t *mac = esp_eth_mac_new_esp32(&emac_config, &mac_config);

    // PHY — external LAN8720 RMII module
    eth_phy_config_t phy_config = ETH_PHY_DEFAULT_CONFIG();
    phy_config.phy_addr       = ETH_PHY_ADDR;
    phy_config.reset_gpio_num = ETH_PHY_RST_GPIO;
    esp_eth_phy_t *phy = esp_eth_phy_new_lan87xx(&phy_config);

    // ESP32-P4 MDC clock fix: default divider is too fast for LAN8720
    // (4.2 MHz vs max 2.5 MHz spec). Mode 4 divides CSR clock by 102 → ~1.76 MHz.
    // Must be set before driver_install, which reads PHY registers.
    // See: https://github.com/espressif/esp-idf/issues/17984
    EMAC_MAC.emacgmiiaddr.miicsrclk = 4;

    esp_eth_config_t eth_config = ETH_DEFAULT_CONFIG(mac, phy);
    esp_eth_handle_t eth_handle = NULL;
    esp_err_t ret = esp_eth_driver_install(&eth_config, &eth_handle);
    if (ret != ESP_OK) {
        ESP_LOGW(TAG, "Ethernet PHY not detected (LAN8720 not connected?) — continuing without Ethernet");
        phy->del(phy);
        mac->del(mac);
        esp_netif_destroy(eth_netif);
        return ESP_OK;
    }

    ESP_ERROR_CHECK(esp_netif_attach(eth_netif,
                                     esp_eth_new_netif_glue(eth_handle)));

    ESP_ERROR_CHECK(esp_event_handler_register(ETH_EVENT, ESP_EVENT_ANY_ID,
                                               &eth_event_handler, NULL));
    ESP_ERROR_CHECK(esp_event_handler_register(IP_EVENT, IP_EVENT_ETH_GOT_IP,
                                               &got_ip_event_handler, NULL));

    ESP_ERROR_CHECK(esp_eth_start(eth_handle));

    // Wait for IP (up to 10 s)
    EventBits_t bits = xEventGroupWaitBits(s_eth_event_group, ETH_CONNECTED_BIT,
                                           pdFALSE, pdFALSE,
                                           pdMS_TO_TICKS(10000));
    if (!(bits & ETH_CONNECTED_BIT)) {
        ESP_LOGW(TAG, "Timed out waiting for IP address — continuing anyway");
    }

    return ESP_OK;
}

const char *network_get_ip(void)
{
    return s_ip_addr[0] ? s_ip_addr : NULL;
}
