#!/usr/bin/env python3
"""Create a LittleFS image containing webapp files for the www partition.

Usage:
    python3 create_lfs_image.py

Generates www.bin (320KB) with files at the root:
    /index.html.gz
    /main.dart.js.gz
    /styles.css.gz
    /chart.min.js.gz
    /styles.tw.css.gz
"""

import os
import sys

try:
    from littlefs import LittleFS
except ImportError:
    print("ERROR: littlefs-python not installed. Run:")
    print("  pip install littlefs-python")
    sys.exit(1)

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
WWW_DIR = os.path.join(SCRIPT_DIR, "www")
OUTPUT = os.path.join(SCRIPT_DIR, "www.bin")

# Must match the flash/partition parameters:
BLOCK_SIZE = 8192       # erase-block-size = 0x2000
BLOCK_COUNT = 40        # 320KB / 8KB = 40 blocks
READ_SIZE = 16
PROG_SIZE = 16

def main():
    fs = LittleFS(
        block_size=BLOCK_SIZE,
        block_count=BLOCK_COUNT,
        read_size=READ_SIZE,
        prog_size=PROG_SIZE,
    )

    total = 0
    for fname in sorted(os.listdir(WWW_DIR)):
        src = os.path.join(WWW_DIR, fname)
        if not os.path.isfile(src):
            continue
        data = open(src, "rb").read()
        dst = f"/{fname}"
        with fs.open(dst, "wb") as f:
            f.write(data)
        total += len(data)
        print(f"  {dst} ({len(data)} bytes)")

    # Write the image
    with open(OUTPUT, "wb") as f:
        f.write(fs.context.buffer)

    img_size = os.path.getsize(OUTPUT)
    print(f"\nImage: {OUTPUT}")
    print(f"  Files: {total} bytes")
    print(f"  Image: {img_size} bytes ({img_size // 1024} KB)")
    print(f"  Partition: {BLOCK_SIZE * BLOCK_COUNT} bytes ({BLOCK_SIZE * BLOCK_COUNT // 1024} KB)")
    used_blocks = sum(1 for i in range(BLOCK_COUNT)
                      if fs.context.buffer[i*BLOCK_SIZE:(i+1)*BLOCK_SIZE] != b'\xff' * BLOCK_SIZE)
    print(f"  Blocks used: {used_blocks}/{BLOCK_COUNT}")

if __name__ == "__main__":
    main()
