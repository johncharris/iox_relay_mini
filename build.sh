#!/bin/bash

# Build script for IOX Relay Mini project
# Builds the Jaspr web application and optionally cross-compiles the server

set -e

# Parse command line arguments
BUILD_ARM=false
BUILD_ARM64=false
HELP=false

for arg in "$@"; do
    case $arg in
        --arm)
            BUILD_ARM=true
            shift
            ;;
        --arm64)
            BUILD_ARM64=true
            shift
            ;;
        --help|-h)
            HELP=true
            shift
            ;;
        *)
            echo "Unknown option: $arg"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

if [ "$HELP" = true ]; then
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Build script for IOX Relay Mini project"
    echo "Builds the Jaspr web application and optionally cross-compiles the server"
    echo ""
    echo "OPTIONS:"
    echo "  --arm      Cross-compile the server for Linux ARM32 (armv7l)"
    echo "  --arm64    Cross-compile the server for Linux ARM64 (aarch64)"
    echo "  --help,-h  Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                # Build web frontend only"
    echo "  $0 --arm          # Build web frontend and cross-compile server for ARM32"
    echo "  $0 --arm64        # Build web frontend and cross-compile server for ARM64"
    exit 0
fi

echo "=== IOX Relay Mini Build Script ==="

# Build Jaspr web application
echo "Building Jaspr application..."
cd iox_relay_mini_jaspr
jaspr build

echo "Creating web directory in server..."
mkdir -p ../iox_relay_mini_server/web/static

echo "Cleaning existing files..."
rm -rf ../iox_relay_mini_server/web/static/*

echo "Copying built files to server..."
cp -r build/jaspr/* ../iox_relay_mini_server/web/static/

cd ..

# Cross-compile for ARM32
if [ "$BUILD_ARM" = true ]; then
    echo ""
    echo "Cross-compiling server for Linux ARM32..."
    cd iox_relay_mini_server
    mkdir -p build

    dart compile exe bin/main.dart -o build/iox_relay_mini_server_arm32 \
        --target-os=linux --target-arch=arm

    echo "ARM32 server executable: iox_relay_mini_server/build/iox_relay_mini_server_arm32"
    cd ..
fi

# Cross-compile for ARM64
if [ "$BUILD_ARM64" = true ]; then
    echo ""
    echo "Cross-compiling server for Linux ARM64..."
    cd iox_relay_mini_server
    mkdir -p build

    dart compile exe bin/main.dart -o build/iox_relay_mini_server_arm64 \
        --target-os=linux --target-arch=arm64

    echo "ARM64 server executable: iox_relay_mini_server/build/iox_relay_mini_server_arm64"
    cd ..
fi

echo ""
echo "Build completed successfully!"
echo "Web files are available in: iox_relay_mini_server/web/static/"
