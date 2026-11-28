#!/bin/sh
# Regenerates the app icon: packaging/AppIcon.icns and docs/images/icon.png (drawn by scripts/make_icon.swift)
set -eu
cd "$(dirname "$0")/.."
SET=$(mktemp -d)/AppIcon.iconset; mkdir -p "$SET"
for n in 16 32 128 256 512; do
  swift scripts/make_icon.swift "$SET/icon_${n}x${n}.png" "$n"
  swift scripts/make_icon.swift "$SET/icon_${n}x${n}@2x.png" "$((n * 2))"
done
iconutil -c icns "$SET" -o packaging/AppIcon.icns
cp "$SET/icon_128x128@2x.png" docs/images/icon.png
rm -rf "$(dirname "$SET")"
echo "wrote packaging/AppIcon.icns and docs/images/icon.png"
