#!/usr/bin/env bash
# Build the P4 webapp, strip unneeded files, and gzip compress.
# Output goes to www/ — copy contents to a FAT-formatted SD card.
# Usage: ./build_www.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
WEBAPP_DIR="$SCRIPT_DIR/../p4/webapp"
WWW_DIR="$SCRIPT_DIR/www"

echo "=== Building webapp ==="
cd "$WEBAPP_DIR"
dart pub get

echo "=== Building Tailwind CSS ==="
tailwindcss -i web/styles.tw.css -o web/styles.css --minify

jaspr build

echo "=== Copying build output ==="
rm -rf "$WWW_DIR"
mkdir -p "$WWW_DIR"
cp -r build/jaspr/* "$WWW_DIR/"

echo "=== Removing packages directory ==="
rm -rf "$WWW_DIR/packages"

echo "=== Gzip compressing files ==="
find "$WWW_DIR" -type f \( -name '*.html' -o -name '*.js' -o -name '*.css' -o -name '*.json' -o -name '*.svg' -o -name '*.wasm' \) | while read -r file; do
    gzip -9 "$file"
    echo "  gzipped: ${file#$WWW_DIR/}"
done

echo "=== Result ==="
du -sh "$WWW_DIR"
echo "Files:"
find "$WWW_DIR" -type f | sort | while read -r f; do
    size=$(stat -c%s "$f")
    echo "  $(printf '%7d' "$size") ${f#$WWW_DIR/}"
done

echo ""
echo "=== Done ==="
echo "Copy the contents of www/ to a FAT-formatted SD card:"
echo "  cp -r www/* /media/sdcard/"
