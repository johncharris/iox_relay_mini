// Display driver — ST7701 MIPI-DSI + GT911 touch + LVGL via esp_lv_adapter
//
// Hardware: Waveshare ESP32-P4-WIFI6-Touch-LCD-4.3
//   Panel:  ST7701, 480x800, MIPI-DSI 2-lane
//   Touch:  GT911 on shared I2C bus (GPIO7/8), RST=GPIO23
//   Backlight: GPIO26 LEDC PWM (inverted)

#include "display.h"
#include "i2c_bus.h"

#include "esp_log.h"
#include "esp_check.h"
#include "esp_ldo_regulator.h"
#include "driver/ledc.h"
#include "esp_lcd_panel_ops.h"
#include "esp_lcd_panel_io.h"
#include "esp_lcd_mipi_dsi.h"
#include "esp_lcd_st7701.h"
#include "esp_lcd_touch_gt911.h"
#include "esp_lv_adapter.h"
#include "driver/i2c_master.h"
#include "driver/gpio.h"

static const char *TAG = "display";

// ── Hardware configuration ──────────────────────────────────────────────────

#define SCREEN_WIDTH            480
#define SCREEN_HEIGHT           800

#define DSI_LANE_NUM            2
#define DSI_LANE_BITRATE_MBPS   500
#define DPI_CLK_MHZ             30
#define LCD_HSYNC_BP            42
#define LCD_HSYNC_PW            12
#define LCD_HSYNC_FP            42
#define LCD_VSYNC_BP            2
#define LCD_VSYNC_PW            8
#define LCD_VSYNC_FP            60
#define LCD_RST_GPIO            27
#define LCD_BL_GPIO             26
#define LCD_BL_EN_GPIO          33
#define DSI_PHY_LDO_CHAN        3
#define DSI_PHY_LDO_VOLTAGE_MV  2500

#define TP_RST_GPIO             23
#define TP_INT_GPIO             (-1)

// ── ST7701 vendor init commands (Waveshare 4.3") ────────────────────────────

static const st7701_lcd_init_cmd_t st7701_init_cmds[] = {
    {0xFF, (uint8_t[]){0x77, 0x01, 0x00, 0x00, 0x13}, 5, 0},
    {0xEF, (uint8_t[]){0x08}, 1, 0},
    {0xFF, (uint8_t[]){0x77, 0x01, 0x00, 0x00, 0x10}, 5, 0},
    {0xC0, (uint8_t[]){0x63, 0x00}, 2, 0},
    {0xC1, (uint8_t[]){0x0D, 0x02}, 2, 0},
    {0xC2, (uint8_t[]){0x17, 0x08}, 2, 0},
    {0xCC, (uint8_t[]){0x10}, 1, 0},
    {0xB0, (uint8_t[]){0x40, 0xC9, 0x94, 0x0E, 0x10, 0x05, 0x0B, 0x09,
                       0x08, 0x26, 0x04, 0x52, 0x10, 0x69, 0x6B, 0x69}, 16, 0},
    {0xB1, (uint8_t[]){0x40, 0xD2, 0x98, 0x0C, 0x92, 0x07, 0x09, 0x08,
                       0x07, 0x25, 0x02, 0x0E, 0x0C, 0x6E, 0x78, 0x55}, 16, 0},
    {0xFF, (uint8_t[]){0x77, 0x01, 0x00, 0x00, 0x11}, 5, 0},
    {0xB0, (uint8_t[]){0x5D}, 1, 0},
    {0xB1, (uint8_t[]){0x4E}, 1, 0},
    {0xB2, (uint8_t[]){0x87}, 1, 0},
    {0xB3, (uint8_t[]){0x80}, 1, 0},
    {0xB5, (uint8_t[]){0x4E}, 1, 0},
    {0xB7, (uint8_t[]){0x85}, 1, 0},
    {0xB8, (uint8_t[]){0x21}, 1, 0},
    {0xB9, (uint8_t[]){0x10, 0x1F}, 2, 0},
    {0xBB, (uint8_t[]){0x03}, 1, 0},
    {0xBC, (uint8_t[]){0x00}, 1, 0},
    {0xC1, (uint8_t[]){0x78}, 1, 0},
    {0xC2, (uint8_t[]){0x78}, 1, 0},
    {0xD0, (uint8_t[]){0x88}, 1, 0},
    {0xE0, (uint8_t[]){0x00, 0x3A, 0x02}, 3, 0},
    {0xE1, (uint8_t[]){0x04, 0xA0, 0x00, 0xA0, 0x05, 0xA0, 0x00, 0xA0,
                       0x00, 0x40, 0x40}, 11, 0},
    {0xE2, (uint8_t[]){0x30, 0x00, 0x40, 0x40, 0x32, 0xA0, 0x00, 0xA0,
                       0x00, 0xA0, 0x00, 0xA0, 0x00}, 13, 0},
    {0xE3, (uint8_t[]){0x00, 0x00, 0x33, 0x33}, 4, 0},
    {0xE4, (uint8_t[]){0x44, 0x44}, 2, 0},
    {0xE5, (uint8_t[]){0x09, 0x2E, 0xA0, 0xA0, 0x0B, 0x30, 0xA0, 0xA0,
                       0x05, 0x2A, 0xA0, 0xA0, 0x07, 0x2C, 0xA0, 0xA0}, 16, 0},
    {0xE6, (uint8_t[]){0x00, 0x00, 0x33, 0x33}, 4, 0},
    {0xE7, (uint8_t[]){0x44, 0x44}, 2, 0},
    {0xE8, (uint8_t[]){0x08, 0x2D, 0xA0, 0xA0, 0x0A, 0x2F, 0xA0, 0xA0,
                       0x04, 0x29, 0xA0, 0xA0, 0x06, 0x2B, 0xA0, 0xA0}, 16, 0},
    {0xEB, (uint8_t[]){0x00, 0x00, 0x4E, 0x4E, 0x00, 0x00, 0x00}, 7, 0},
    {0xEC, (uint8_t[]){0x08, 0x01}, 2, 0},
    {0xED, (uint8_t[]){0xB0, 0x2B, 0x98, 0xA4, 0x56, 0x7F, 0xFF, 0xFF,
                       0xFF, 0xFF, 0xF7, 0x65, 0x4A, 0x89, 0xB2, 0x0B}, 16, 0},
    {0xEF, (uint8_t[]){0x08, 0x08, 0x08, 0x45, 0x3F, 0x54}, 6, 0},
    {0xFF, (uint8_t[]){0x77, 0x01, 0x00, 0x00, 0x00}, 5, 0},
    {0x11, (uint8_t[]){0x00}, 0, 120},
    {0x29, (uint8_t[]){0x00}, 0, 0},
};

// ── Backlight (LEDC PWM) ────────────────────────────────────────────────────

static void backlight_init(void)
{
    const ledc_timer_config_t bl_timer = {
        .speed_mode      = LEDC_LOW_SPEED_MODE,
        .duty_resolution = LEDC_TIMER_10_BIT,
        .timer_num       = LEDC_TIMER_1,
        .freq_hz         = 5000,
        .clk_cfg         = LEDC_AUTO_CLK,
    };
    ESP_ERROR_CHECK(ledc_timer_config(&bl_timer));

    const ledc_channel_config_t bl_channel = {
        .gpio_num   = LCD_BL_GPIO,
        .speed_mode = LEDC_LOW_SPEED_MODE,
        .channel    = LEDC_CHANNEL_1,
        .intr_type  = LEDC_INTR_DISABLE,
        .timer_sel  = LEDC_TIMER_1,
        .duty       = 0,
        .hpoint     = 0,
        .flags      = { .output_invert = 1 },
    };
    ESP_ERROR_CHECK(ledc_channel_config(&bl_channel));
}

static void backlight_set(int percent)
{
    if (percent > 100) percent = 100;
    if (percent < 0)   percent = 0;
    uint32_t duty = (1023 * percent) / 100;
    ledc_set_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_1, duty);
    ledc_update_duty(LEDC_LOW_SPEED_MODE, LEDC_CHANNEL_1);
}

// ── Touch callback for LVGL ─────────────────────────────────────────────────

static esp_lcd_touch_handle_t s_touch;

static void touchpad_read(lv_indev_t *indev, lv_indev_data_t *data)
{
    static int16_t last_x, last_y;
    esp_lcd_touch_point_data_t point;
    uint8_t count = 0;

    esp_lcd_touch_read_data(s_touch);
    if (esp_lcd_touch_get_data(s_touch, &point, &count, 1) == ESP_OK && count > 0) {
        data->state   = LV_INDEV_STATE_PRESSED;
        data->point.x = point.x;
        data->point.y = point.y;
        last_x = point.x;
        last_y = point.y;
    } else {
        data->state   = LV_INDEV_STATE_RELEASED;
        data->point.x = last_x;
        data->point.y = last_y;
    }
}

// ── Public API ──────────────────────────────────────────────────────────────

esp_err_t display_init(void)
{
    ESP_LOGI(TAG, "Initialising display (ST7701 MIPI-DSI + GT911 touch)...");

    // BL_EN must be high for backlight to work
    gpio_config_t bl_en_cfg = {
        .pin_bit_mask = 1ULL << LCD_BL_EN_GPIO,
        .mode         = GPIO_MODE_OUTPUT,
    };
    gpio_config(&bl_en_cfg);
    gpio_set_level(LCD_BL_EN_GPIO, 1);

    // Backlight off during init
    backlight_init();

    // MIPI-DSI PHY power (LDO)
    esp_ldo_channel_handle_t ldo_mipi_phy = NULL;
    esp_ldo_channel_config_t ldo_cfg = {
        .chan_id    = DSI_PHY_LDO_CHAN,
        .voltage_mv = DSI_PHY_LDO_VOLTAGE_MV,
    };
    ESP_RETURN_ON_ERROR(esp_ldo_acquire_channel(&ldo_cfg, &ldo_mipi_phy),
                        TAG, "MIPI DSI PHY LDO failed");

    // MIPI-DSI bus
    esp_lcd_dsi_bus_handle_t mipi_dsi_bus;
    esp_lcd_dsi_bus_config_t bus_cfg = {
        .bus_id          = 0,
        .num_data_lanes  = DSI_LANE_NUM,
        .phy_clk_src     = MIPI_DSI_PHY_CLK_SRC_DEFAULT,
        .lane_bit_rate_mbps = DSI_LANE_BITRATE_MBPS,
    };
    ESP_RETURN_ON_ERROR(esp_lcd_new_dsi_bus(&bus_cfg, &mipi_dsi_bus),
                        TAG, "DSI bus create failed");

    // DBI (command) interface
    esp_lcd_panel_io_handle_t mipi_dbi_io;
    esp_lcd_dbi_io_config_t dbi_cfg = {
        .virtual_channel = 0,
        .lcd_cmd_bits    = 8,
        .lcd_param_bits  = 8,
    };
    ESP_RETURN_ON_ERROR(esp_lcd_new_panel_io_dbi(mipi_dsi_bus, &dbi_cfg, &mipi_dbi_io),
                        TAG, "DBI IO create failed");

    // DPI (video data) panel config
    esp_lcd_dpi_panel_config_t dpi_cfg = {
        .virtual_channel    = 0,
        .dpi_clk_src        = MIPI_DSI_DPI_CLK_SRC_DEFAULT,
        .dpi_clock_freq_mhz = DPI_CLK_MHZ,
        .pixel_format       = LCD_COLOR_PIXEL_FORMAT_RGB565,
        .num_fbs            = 3,
        .video_timing = {
            .h_size            = SCREEN_WIDTH,
            .v_size            = SCREEN_HEIGHT,
            .hsync_pulse_width = LCD_HSYNC_PW,
            .hsync_back_porch  = LCD_HSYNC_BP,
            .hsync_front_porch = LCD_HSYNC_FP,
            .vsync_pulse_width = LCD_VSYNC_PW,
            .vsync_back_porch  = LCD_VSYNC_BP,
            .vsync_front_porch = LCD_VSYNC_FP,
        },
        .flags = { .use_dma2d = true },
    };

    // ST7701 panel driver
    esp_lcd_panel_handle_t panel;
    st7701_vendor_config_t vendor_cfg = {
        .init_cmds      = st7701_init_cmds,
        .init_cmds_size = sizeof(st7701_init_cmds) / sizeof(st7701_init_cmds[0]),
        .mipi_config = {
            .dsi_bus    = mipi_dsi_bus,
            .dpi_config = &dpi_cfg,
        },
        .flags = { .use_mipi_interface = 1 },
    };
    esp_lcd_panel_dev_config_t lcd_cfg = {
        .reset_gpio_num  = LCD_RST_GPIO,
        .rgb_ele_order   = LCD_RGB_ELEMENT_ORDER_RGB,
        .bits_per_pixel  = 16,
        .vendor_config   = &vendor_cfg,
    };
    ESP_RETURN_ON_ERROR(esp_lcd_new_panel_st7701(mipi_dbi_io, &lcd_cfg, &panel),
                        TAG, "ST7701 panel create failed");
    ESP_RETURN_ON_ERROR(esp_lcd_panel_reset(panel), TAG, "Panel reset failed");
    ESP_RETURN_ON_ERROR(esp_lcd_panel_init(panel), TAG, "Panel init failed");
    ESP_LOGI(TAG, "ST7701 panel initialised (%dx%d)", SCREEN_WIDTH, SCREEN_HEIGHT);

    // LVGL via esp_lv_adapter
    esp_lv_adapter_config_t adapter_cfg = ESP_LV_ADAPTER_DEFAULT_CONFIG();
    ESP_RETURN_ON_ERROR(esp_lv_adapter_init(&adapter_cfg),
                        TAG, "LVGL adapter init failed");

    esp_lv_adapter_display_config_t disp_cfg = {
        .panel    = panel,
        .panel_io = mipi_dbi_io,
        .profile = {
            .interface             = ESP_LV_ADAPTER_PANEL_IF_MIPI_DSI,
            .rotation              = ESP_LV_ADAPTER_ROTATE_0,
            .hor_res               = SCREEN_WIDTH,
            .ver_res               = SCREEN_HEIGHT,
            .buffer_height         = 50,
            .use_psram             = true,
            .enable_ppa_accel      = false,
            .require_double_buffer = false,
        },
        .tear_avoid_mode = ESP_LV_ADAPTER_TEAR_AVOID_MODE_TRIPLE_FULL,
    };
    lv_display_t *display = esp_lv_adapter_register_display(&disp_cfg);
    if (!display) {
        ESP_LOGE(TAG, "Failed to register LVGL display");
        return ESP_FAIL;
    }

    // GT911 touch — reuse the shared I2C bus from i2c_bus_get_handle()
    i2c_master_bus_handle_t i2c_bus = i2c_bus_get_handle();
    if (i2c_bus) {
        esp_lcd_panel_io_handle_t tp_io = NULL;
        esp_lcd_panel_io_i2c_config_t tp_io_cfg = ESP_LCD_TOUCH_IO_I2C_GT911_CONFIG();
        tp_io_cfg.scl_speed_hz = 400000;
        esp_err_t err = esp_lcd_new_panel_io_i2c(i2c_bus, &tp_io_cfg, &tp_io);
        if (err == ESP_OK) {
            esp_lcd_touch_io_gt911_config_t gt911_cfg = {
                .dev_addr = (uint8_t)tp_io_cfg.dev_addr,
            };
            esp_lcd_touch_config_t tp_cfg = {
                .x_max        = SCREEN_WIDTH,
                .y_max        = SCREEN_HEIGHT,
                .rst_gpio_num = TP_RST_GPIO,
                .int_gpio_num = TP_INT_GPIO,
                .levels       = { .reset = 0, .interrupt = 0 },
                .driver_data  = &gt911_cfg,
            };
            err = esp_lcd_touch_new_i2c_gt911(tp_io, &tp_cfg, &s_touch);
        }
        if (err != ESP_OK) {
            ESP_LOGW(TAG, "GT911 touch init failed (0x%x) — continuing without touch", err);
            s_touch = NULL;
        } else {
            ESP_LOGI(TAG, "GT911 touch initialised");
        }
    } else {
        ESP_LOGW(TAG, "I2C bus not available — skipping touch");
    }

    // Start LVGL adapter background task
    ESP_RETURN_ON_ERROR(esp_lv_adapter_start(), TAG, "LVGL adapter start failed");

    // Register touch input device (after adapter start so LVGL is running)
    if (s_touch) {
        esp_lv_adapter_lock(-1);
        lv_indev_t *indev = lv_indev_create();
        lv_indev_set_type(indev, LV_INDEV_TYPE_POINTER);
        lv_indev_set_read_cb(indev, touchpad_read);
        esp_lv_adapter_unlock();
    }

    // Backlight on
    vTaskDelay(pdMS_TO_TICKS(200));
    backlight_set(100);

    ESP_LOGI(TAG, "Display ready (LVGL + esp_lv_adapter)");
    return ESP_OK;
}
