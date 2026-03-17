# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

IOX Relay Mini is a scaled-down IoT relay control system built with Dart on **Serverpod Mini** (no PostgreSQL dependency). It uses **SQLite via Drift** for persistence and provides a Jaspr web frontend.

### Components
- **iox_relay_mini_server**: Serverpod Mini backend with Drift/SQLite database
- **iox_relay_mini_client**: Generated Serverpod client library
- **iox_relay_mini_jaspr**: Web frontend built with Jaspr framework

### Key Differences from iox_relay_dart (full version)
- **No PostgreSQL/TimescaleDB** - uses SQLite via Drift ORM
- **No Serverpod ORM** - all database operations through Drift
- **No serverpod_auth** - custom authentication with SHA-256 password hashing and session tokens
- **No MQTT/Sparkplug** - removed all industrial protocol integrations
- **No HMI editor** - removed SCADA/HMI functionality
- **No sensors/Modbus** - no analog/digital inputs, no Modbus master/slave
- **No historian** - no time-series data recording (relay events stored in SQLite with 30-day retention)
- **Single user auth** - admin user with password change only
- **4 relay outputs only** - GPIO-controlled relays, no analog/digital inputs

## Development Commands

### Server Development
```bash
cd iox_relay_mini_server

# Run the server
./start.sh                    # Development mode (default)
./start.sh production         # Production mode
dart bin/main.dart             # Direct run

# Generate protocol code after model changes
serverpod generate

# Generate Drift database code after table changes
dart run build_runner build

# Run tests
dart test

# Check for errors
dart analyze
```

### Web Frontend Development (Jaspr)
```bash
cd iox_relay_mini_jaspr

# Development server
jaspr serve                    # Available at http://localhost:8080

# Build for production
jaspr build                    # Output in build/jaspr/

# Analyze code
dart analyze
```

### Building the Project
```bash
# Build web frontend only
./build.sh

# Build web frontend and cross-compile server for ARM64 (Raspberry Pi)
./build.sh --arm64
```

## Architecture

### Database (Drift/SQLite)
- **No PostgreSQL** - all data in a single SQLite file
- Database file: `/opt/iox-relay/data/iox_relay.db` (production) or local directory (development)
- Auto-migration on startup via Drift
- Tables: Relays, RelayRules, RelayEvents, AppSettings, Users, Sessions, PortForwards
- 30-day event retention with daily cleanup

### Drift/Protocol Naming Pattern
Drift generates row classes that conflict with Serverpod protocol classes. Solution:
- Import Drift database with prefix: `import '../database/database.dart' as db;`
- Use converter functions to bridge: `Relay toProtocol(db.RelayRow row)` and `db.RelayCompanion toCompanion(Relay relay)`

### Authentication
- Custom `AuthenticationHandler` registered with Serverpod
- SHA-256 password hashing with salt
- Session tokens stored in SQLite Sessions table
- Default credentials: admin / admin
- Bearer token sent in Authorization header

### Core Data Models (.spy.yaml)
- **Relay**: Physical relay configuration (GPIO pin, state, display options)
- **RelayRule**: Automation rules with time/ping triggers
- **RelayEvent**: Historical state changes
- **Settings**: System configuration (SMTP, notifications, IOX Net)
- **PortForward**: Port forwarding rules
- **AuthResponse**: Login response (token, username, success)

### Key Services
- **RelayService**: GPIO control and relay state management
- **RelaySchedulerService**: Time-based and ping-based automation rules
- **PowerMonitorService**: INA226 voltage/current reading via I2C
- **NotificationService**: SMTP email alerts
- **IoxNetService**: IOX Net VPN management
- **PortForwardingService**: nftables-based port forwarding
- **SeedService**: Default data initialization (admin user, 4 relays, settings)
- **ResetService**: Hardware button factory reset

### API Endpoints
- **AuthEndpoint**: Login, logout, password change, session validation
- **RelaysEndpoint**: CRUD for relays, state changes
- **RelayRulesEndpoint**: Rule management
- **RelayEventsEndpoint**: Event history queries
- **DeviceSettingsEndpoint**: System configuration
- **DeviceMetricEndpoint**: Voltage stream (WebSocket)
- **IoxNetEndpoint**: IOX Net VPN control
- **PingWatchEndpoint**: Real-time ping monitoring (WebSocket)
- **PortForwardingEndpoint**: Port forwarding management
- **ResetEndpoint**: Factory reset

### Frontend Architecture (Jaspr)
- Jaspr client-side web framework
- Custom auth (no serverpod_auth_client dependency)
- Real-time updates via WebSocket streams
- Tailwind CSS for styling
- Pages: Login, Home/Dashboard, Relay Config, Settings, Event History, Ping Watch, Port Forwarding

## Hardware
- **Single Ethernet port** (no WiFi, no secondary interfaces)
- **4 GPIO-controlled relays** (outputs only)
- **INA226** voltage/current sensor via I2C
- Designed for Raspberry Pi CM4

## Code Generation

Two code generation systems:
1. **Serverpod**: `serverpod generate` - generates client/server protocol from `.spy.yaml` models
2. **Drift**: `dart run build_runner build` - generates database code from Drift table definitions

Run `serverpod generate` after modifying `.spy.yaml` model files.
Run `dart run build_runner build` after modifying Drift tables in `database/tables.dart`.

## Important Notes

- Do NOT modify the original `iox_relay_dart` project
- GPIO functionality requires Linux with appropriate permissions
- I2C hardware access requires `/dev/i2c-*` device nodes
- Configuration files are in `config/` directory (development.yaml, production.yaml)
- No Docker containers needed (no PostgreSQL, no Redis)
- Workspace pubspec.yaml at project root manages shared dependencies
- Jaspr package is NOT in the Dart workspace (uses its own build system)
