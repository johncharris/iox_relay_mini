#include "db.h"
#include "store.h"

#include <zephyr/logging/log.h>

LOG_MODULE_REGISTER(db, CONFIG_LOG_DEFAULT_LEVEL);

int db_init(void)
{
    int ret = store_init();
    if (ret == 0) {
        LOG_INF("Flat-file store initialised");
    }
    return ret;
}

void db_lock(void)   { store_lock(); }
void db_unlock(void) { store_unlock(); }

void db_deinit(void) { store_deinit(); }
