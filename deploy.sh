#!/bin/bash

# Deploy IOX Relay Mini to target device via SSH
# Usage: ./deploy.sh [host]

set -e

TARGET_HOST="${1:-root@192.168.123.100}"
TARGET_PATH="/opt/iox-relay"
SERVER_BUILD="iox_relay_mini_server/build"
WEB_STATIC="iox_relay_mini_server/web/static"

# Verify build artifacts exist
if [ ! -f "$SERVER_BUILD/iox_relay_mini_server_arm32" ]; then
    echo "ERROR: ARM32 binary not found. Run './build.sh --arm' first."
    exit 1
fi

if [ ! -f "$WEB_STATIC/index.html" ]; then
    echo "ERROR: Web assets not found. Run './build.sh' first."
    exit 1
fi

echo "=== Deploying IOX Relay Mini to $TARGET_HOST ==="

echo "Stopping service..."
ssh "$TARGET_HOST" "/etc/init.d/S98iox-relay stop" 2>/dev/null || true
ssh "$TARGET_HOST" "rm -f /var/run/iox_relay_mini_server.pid"

echo "Uploading server binary..."
scp "$SERVER_BUILD/iox_relay_mini_server_arm32" "$TARGET_HOST:$TARGET_PATH/iox_relay_mini_server"
ssh "$TARGET_HOST" "chmod +x $TARGET_PATH/iox_relay_mini_server"

echo "Uploading web assets..."
ssh "$TARGET_HOST" "rm -rf $TARGET_PATH/web/static && mkdir -p $TARGET_PATH/web/static"
scp -r "$WEB_STATIC/"* "$TARGET_HOST:$TARGET_PATH/web/static/"

echo "Starting service..."
ssh "$TARGET_HOST" "/etc/init.d/S98iox-relay start"

sleep 3

echo "Verifying..."
ssh "$TARGET_HOST" "ps aux | grep '[i]ox_relay_mini_server'" && echo "Deploy complete!" || echo "WARNING: Service may not be running"
