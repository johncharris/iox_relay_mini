# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

IOX Relay Mini is an IoT relay control system with two independent target platforms:

- **Raspberry Pi** (`iox_relay_mini_server` + `iox_relay_mini_jaspr`): Dart/Serverpod Mini backend with Drift/SQLite, Jaspr frontend
- **ESP32-P4** (`p4/firmware` + `p4/webapp`): C/ESP-IDF firmware with flat-file JSON store + LittleFS, same Jaspr frontend rebuilt as plain REST/WebSocket (no Serverpod)

Do not modify `iox_relay_mini_jaspr` for P4 changes — `p4/webapp` is a separate standalone copy with its own package name (`iox_relay_p4_webapp`).

---

## Raspberry Pi Stack

### Development Commands
```bash
# Server
cd iox_relay_mini_server
./start.sh                   # dev mode (config/development.yaml)
./start.sh production        # production mode
dart test                    # run tests
dart analyze
serverpod generate           # after editing .spy.yaml models
dart run build_runner build  # after editing Drift tables in database/tables.dart

# Frontend
cd iox_relay_mini_jaspr
jaspr serve                  # http://localhost:8080
jaspr build                  # output: build/jaspr/
dart analyze

# Full build (frontend + ARM64 cross-compile)
./build.sh --arm64
```

### Architecture

**Database**: Single SQLite file via Drift ORM. Tables: `relays`, `relay_rules`, `relay_events`, `app_settings`, `users`, `sessions`, `port_forwards`. Database at `/opt/iox-relay/data/iox_relay.db` (production).

**Drift/Serverpod naming conflict**: Drift generates row classes with the same names as Serverpod protocol classes. Always import the database with a prefix (`import '../database/database.dart' as db;`) and use explicit converter functions (`Relay toProtocol(db.RelayRow row)`).

**Auth**: Custom `AuthenticationHandler` with SHA-256 password hashing. Bearer token stored in SQLite sessions table. Default credentials: `admin`/`admin`.

**Code generation**: Two systems — `serverpod generate` for `.spy.yaml` protocol models, `dart run build_runner build` for Drift table changes.

**Workspace**: `pubspec.yaml` at repo root is a Dart workspace covering `iox_relay_mini_server` and `iox_relay_mini_client`. `iox_relay_mini_jaspr` is intentionally NOT in the workspace (Jaspr has its own build system).

---

## ESP32-P4 Stack (`p4/`)

### Development Commands

**Always source ESP-IDF before any firmware build:**
```bash
source /home/john/src/esp/v5.5.2/esp-idf/export.sh
```

```bash
# Firmware build & flash (Waveshare ESP32-P4-ETH uses /dev/ttyACM0)
cd p4/firmware
idf.py build
idf.py -p /dev/ttyACM0 flash monitor
idf.py menuconfig    # adjust sdkconfig

# Webapp (standalone Dart package — NOT in the workspace pubspec.yaml)
cd p4/webapp
dart pub get
dart analyze
jaspr build          # output: build/jaspr/

# Full P4 build pipeline
cd p4/webapp && jaspr build
cp -r build/jaspr/* ../firmware/www/
cd ../firmware && idf.py build
```

### Firmware Architecture (`p4/firmware/`)

**Boot sequence** (`main/main.c`): mount LittleFS (`www` + `data`) → `db_init()` + `db_seed()` → `network_init()` (Ethernet LAN8720 RMII + DHCP) → `wifi_ap_init()` (ESP32-C6 SoftAP + NAPT) → SNTP → HTTP server → relay service (GPIO) → voltage monitor (INA226 I2C) → scheduler → port forward service.

**Core pinning**: Core 0 handles lwIP/Ethernet/WiFi (C6 SDIO)/HTTP dispatch. Core 1 handles relay GPIO, scheduler, voltage monitor, ping monitor, JSON store writes, SMTP, port forward relay tasks.

**Database (flat-file JSON store)**: NOT SQLite — `store.c` holds 8 cJSON arrays/objects in RAM, each backed by a JSON file on the `/data/` LittleFS partition (e.g., `/data/relays.json`, `/data/users.json`). All access protected by a single FreeRTOS mutex (`db_lock()` / `db_unlock()`). Mutations write the entire file synchronously. `app_settings` is a single JSON object; all others are arrays with auto-incrementing `id` fields.

**Source layout**:
- `main/db/` — JSON store init, seed (default admin user, 4 relays, default settings)
- `main/api/` — `server.c` registers all URI handlers; one `.c/.h` pair per endpoint group
- `main/services/` — hardware drivers and background tasks (relay GPIO, INA226, ping ICMP, SMTP, port-forward TCP proxy, Ethernet, WiFi AP)
- `main/util/` — cJSON helpers, ISO8601 ↔ `time_t`

**HTTP server (`esp_http_server`)**: Uses `httpd_uri_match_wildcard` for URI matching. **Critical limitation**: wildcard `*` only works at the END of URI patterns. Patterns like `/api/foo/*/bar` are treated as literal strings. For endpoints needing mid-path IDs (e.g., `/api/relays/:id/cycle`), register a single wildcard handler at `/api/relays/*` and parse the suffix in the handler via `sscanf()` + `strncmp()`. Handler count limit is `max_uri_handlers` (currently 48) — exceeding it silently drops registrations.

**WebSockets**: `ws_manager` maintains per-channel client fd lists (max 8 per channel). Three WS endpoints: `/ws/relays` (relay state changes), `/ws/device-metric` (voltage, 2s poll), `/ws/ping-watch`. Token passed as `?token=` query param. When `is_websocket = true`, ESP-IDF handles the WS handshake on the initial GET automatically — do NOT call `httpd_ws_recv_frame()` during the handshake GET.

**Port forwarding**: Application-layer TCP proxy (lwIP sockets, not nftables). One FreeRTOS listener task per enabled rule on Core 1. Max 16 active rules.

**IOX Net**: Stubbed — all endpoints return `success: false` with a "pending" message.

**Flash partitions** (`partitions.csv`):
| Label | Size | Purpose |
|-------|------|---------|
| nvs | 32 KB | Boot config, NVS settings |
| factory | 4 MB | Firmware binary |
| www | 8 MB | LittleFS: Jaspr webapp |
| data | 12 MB | LittleFS: JSON store files |

**Managed components** (`idf_component.yml`): `joltwallet/littlefs`, `espressif/esp_wifi_remote` (pulls in `esp_hosted` for C6 SDIO WiFi).

**C compiler flags**: `-Werror=comment` is enabled. Avoid `/*` sequences inside `/* */` block comments (e.g., writing `/api/relays/*` in a block comment triggers this). Use `//` line comments for URI patterns containing wildcards.

### Webapp Architecture (`p4/webapp/`)

Package name: `iox_relay_p4_webapp`. Jaspr `client` mode only (no SSR). All imports use this package name — never `iox_relay_mini_jaspr` or `iox_relay_mini_client`.

**API layer**:
- `lib/api/api_client.dart` — singleton `ApiClient.instance`; derives base URL from `window.location` (same host:port as the page); for local dev, localhost redirects to device IP; token stored via `setToken()`
- `lib/api/api_service.dart` — all typed static methods (`ApiService.getRelays()`, etc.)
- `lib/api/models.dart` — plain Dart model classes with `fromJson`/`toJson`; no Serverpod dependency

**Auth flow** (`lib/serverpod_client.dart`): On startup, reads persisted Bearer token from `localStorage` via `JasprAuthKeyProvider`, calls `ApiClient.instance.setToken()`, then initializes `SessionManager` which validates the token via `ApiService.validateSession()`.

**Connection monitoring** (`lib/services/connection_service.dart`): Heartbeat pings `/api/device/uptime` every 10s. After 5+ consecutive failures, backs off to 30s. App shows `NotConnectedScreen` when disconnected.

**WebSocket auth**: Token passed as `?token=<value>` query parameter (not a header).

**Enum serialization**: Enums use `.name` for serialization (e.g., `RelayAction.energize.name`), and `values.firstWhere((e) => e.name == value)` for parsing. `PingInequality` uses trailing underscore variants (`and_`, `or_`) because `and`/`or` are Dart reserved keywords.

**`PortForward` model**: `externalPortEnd` and `internalPortEnd` are non-nullable `int` (0 or equal to start = single port). Use `end > start` to detect ranges.

**Routing** (`lib/app.dart`): Shell route wraps `MainLayout` around all routes except `/login`. Dynamic relay routes: `/relay1`–`/relay4`. Router redirect guard checks `sessionManager.isSignedIn` and `ConnectionService.isConnected`.

---

## Hardware (both platforms)
- 4 GPIO-controlled relay outputs only (no analog/digital inputs)
- INA226 voltage/current sensor via I2C (SDA=GPIO7, SCL=GPIO8, addr=0x40 on P4)
- Raspberry Pi CM4 (original) / Waveshare ESP32-P4-WIFI6-Touch-LCD-4.3 (P4 variant, 32MB flash, 32MB PSRAM)
- P4 Ethernet: External LAN8720 RMII module — TXD0=34, TXD1=35, TX_EN=49, RXD0=29, RXD1=30, CRS_DV=28, REF_CLK=50, MDC=31, MDIO=52, nRST=51, PHY addr 0
- P4 WiFi: Onboard ESP32-C6-MINI via SDIO (CLK=18, CMD=19, D0-D3=14-17, RST=54) — SoftAP mode with NAPT routing to Ethernet
- P4 Display: 4.3" MIPI-DSI LCD + GT911 touch (I2C 0x5D on shared bus) — reserved for future use
