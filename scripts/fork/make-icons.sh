#!/bin/bash
# Redraws every checked-in icon outside the iPhone app (Synapse Setup for the desktop) from Synapse's
# mark, at the sizes the files already have. The iPhone app's own icon is made at build time
# (native/ios-app/scripts/make-assets.sh). Run it again whenever the mark changes:
#   scripts/fork/make-icons.sh
# macOS only: it needs swiftc for the drawing, and sips and iconutil for the sizes and containers.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$ROOT"
WORK="$(mktemp -d)"
MASTER="$WORK/icon-1024.png"
native/ios-app/scripts/draw-artwork.sh icon "$MASTER" 1024

resized() { # <side in pixels> <output.png>
  sips -z "$1" "$1" "$MASTER" --out "$2" > /dev/null
}

redraw_at_its_own_size() { # <existing.png>
  resized "$(sips -g pixelWidth "$1" | awk '/pixelWidth/ { print $2 }')" "$1"
}

icns() { # <output.icns>
  local set="$WORK/Synapse.iconset" points
  rm -rf "$set" && mkdir -p "$set"
  for points in 16 32 128 256 512; do
    resized "$points" "$set/icon_${points}x${points}.png"
    resized "$((points * 2))" "$set/icon_${points}x${points}@2x.png"
  done
  iconutil -c icns "$set" -o "$1"
}

ico() { # <output.ico>
  resized 256 "$WORK/icon-256.png"
  sips -s format ico "$WORK/icon-256.png" --out "$1" > /dev/null
}

for png in desktop/app/src-tauri/icons/*.png desktop/app/public/icon.png desktop/mac/Resources/AppIcon-1024.png; do
  redraw_at_its_own_size "$png"
done
icns desktop/app/src-tauri/icons/icon.icns
icns desktop/mac/Resources/AppIcon.icns
ico desktop/app/src-tauri/icons/icon.ico
echo "redrew the desktop icons from Synapse's mark"
