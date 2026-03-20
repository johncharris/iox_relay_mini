#include "db.h"
#include "store.h"
#include "esp_log.h"

static const char *TAG = "db";

esp_err_t db_init(void)
{
    esp_err_t ret = store_init();
    if (ret == ESP_OK) {
        ESP_LOGI(TAG, "Flat-file store initialised");
    }
    return ret;
}

void db_lock(void)   { store_lock(); }
void db_unlock(void) { store_unlock(); }

void db_deinit(void) { store_deinit(); }
