#!/bin/bash
# Flash the pre-built LittleFS www image to the SAM E70's www partition.
#
# Usage:
#   ./flash_storage.sh              # flash www.bin
#   ./flash_storage.sh --build      # rebuild image from www/ first, then flash
#
# Prerequisites:
#   - SAM E70 Xplained connected via USB debug port
#   - Zephyr SDK OpenOCD available

set -e
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OPENOCD="/home/john/zephyr-sdk-1.0.0/hosttools/sysroots/x86_64-pokysdk-linux/usr/bin/openocd"
OPENOCD_SCRIPTS="/home/john/zephyr-sdk-1.0.0/hosttools/sysroots/x86_64-pokysdk-linux/usr/share/openocd/scripts"
IMAGE="$SCRIPT_DIR/www.bin"

# Flash base = 0x400000, www_partition offset = 0x100000
# Absolute address = 0x400000 + 0x100000 = 0x500000
FLASH_ADDR=0x500000

if [ "$1" = "--build" ]; then
    echo "==> Building LittleFS image from www/..."
    /tmp/lfs-venv/bin/python3 "$SCRIPT_DIR/create_lfs_image.py"
    echo
fi

if [ ! -f "$IMAGE" ]; then
    echo "ERROR: $IMAGE not found. Run create_lfs_image.py first."
    exit 1
fi

echo "==> Flashing www.bin to $FLASH_ADDR (www_partition)..."
"$OPENOCD" \
    -s "$OPENOCD_SCRIPTS" \
    -f board/atmel_same70_xplained.cfg \
    -c "init" \
    -c "reset init" \
    -c "halt" \
    -c "flash write_image erase $IMAGE $FLASH_ADDR" \
    -c "verify_image $IMAGE $FLASH_ADDR" \
    -c "reset run" \
    -c "shutdown"

echo "==> Done. www partition flashed successfully."
