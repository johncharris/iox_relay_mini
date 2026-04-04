cmake_minimum_required(VERSION 3.20.0)
find_package(Zephyr REQUIRED HINTS $ENV{ZEPHYR_BASE})
project(iox_relay_mini)

# Vendored cJSON
target_sources(app PRIVATE lib/cJSON/cJSON.c)
target_include_directories(app PRIVATE lib/cJSON)

target_sources(app PRIVATE
  src/main.c

  # Database
  src/db/store.c
  src/db/seed.c
  src/db/db.c

  # Utilities
  src/util/time_util.c
  src/util/json_helpers.c

  # HTTP server framework
  src/api/http_server.c
  src/api/ws_server.c
  src/api/ws_manager.c

  # API endpoints
  src/api/auth.c
  src/api/device.c
  src/api/relays.c
  src/api/relay_rules.c
  src/api/relay_events.c
  src/api/settings.c
  src/api/time_api.c
  src/api/iox_net.c
  src/api/port_fwd.c
  src/api/ping_watch.c
  src/api/device_metric.c
  src/api/voltage_hist.c
  src/api/temperature.c
  src/api/wifi.c
  src/api/static_files.c

  # Services
  src/services/auth_service.c
  src/services/relay_service.c
  src/services/scheduler.c
  src/services/voltage_monitor.c
  src/services/temp_monitor.c
  src/services/ping_monitor.c
  src/services/port_fwd_service.c
  src/services/wifi_ap.c
)

target_include_directories(app PRIVATE src)

# Zephyr HTTP server iterable section for resource registration
zephyr_linker_sources(SECTIONS sections-rom.ld)
