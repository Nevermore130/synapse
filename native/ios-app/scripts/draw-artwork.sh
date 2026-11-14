#!/bin/bash
# Draws Synapse's artwork with the app's own drawing code (Shared/SynapseMark.swift):
#   native/ios-app/scripts/draw-artwork.sh icon|mark <output.png> <side in pixels>
# The drawing tool is compiled into build/tools, and again whenever one of its sources is newer.
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
TOOL="$HERE/../../build/tools/draw-artwork"
SOURCES=("$HERE/Shared/SynapsePalette.swift" "$HERE/Shared/CoreLook.swift" "$HERE/Shared/SynapseMark.swift" "$HERE/scripts/draw-artwork.swift")

tool_is_stale() {
  [ -x "$TOOL" ] || return 0
  local source
  for source in "${SOURCES[@]}"; do
    [ "$source" -nt "$TOOL" ] && return 0
  done
  return 1
}

if tool_is_stale; then
  mkdir -p "$(dirname "$TOOL")"
  xcrun --sdk macosx swiftc -parse-as-library "${SOURCES[@]}" -o "$TOOL"
fi
exec "$TOOL" "$@"
