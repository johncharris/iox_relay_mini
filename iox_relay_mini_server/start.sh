#!/bin/bash

# Startup script for IOX Relay Mini Server
# No database migrations needed - Drift/SQLite auto-migrates

set -e

echo "========================================="
echo "IOX Relay Mini Server Startup"
echo "========================================="

# Determine mode (defaults to development for local development)
# Usage: ./start.sh [development|production]
MODE="${1:-development}"
echo "Running in $MODE mode"
dart bin/main.dart --mode "$MODE"
