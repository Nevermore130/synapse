#!/bin/bash
# Makes the asset catalogs (macOS, needs swiftc). They are generated, not checked in. Run before xcodegen.
# - The app icon and the launch screen's mark are drawn by scripts/draw-artwork.swift with the code that
#   draws Synapse's mark in the app, so there is no picture of it to keep in step. The icon is a
#   full-bleed 1024 image (iOS applies its own corner mask), listed again for the dark appearance,
#   because iOS makes its own darker version of an icon that has no dark entry.
# - The accent colour is Synapse's cyan and the launch screen's ground the page's near black
#   (Palette.signal and Palette.ink, Shared/SynapsePalette.swift).
# - The provider logos and the proxy apps' icons come from the folders beside the code.
set -euo pipefail
HERE="$(cd "$(dirname "$0")/.." && pwd)"
INFO='"info":{"version":1,"author":"synapse"}'

catalog() { rm -rf "$1"; mkdir -p "$1"; echo "{$INFO}" > "$1/Contents.json"; }

colour() { # <catalog> <name> <red> <green> <blue>, each 0x00 to 0xFF
  mkdir -p "$1/$2.colorset"
  echo "{\"colors\":[{\"idiom\":\"universal\",\"color\":{\"color-space\":\"srgb\",\"components\":{\"red\":\"$3\",\"green\":\"$4\",\"blue\":\"$5\",\"alpha\":\"1.000\"}}}],$INFO}" > "$1/$2.colorset/Contents.json"
}

DRAW="$(mktemp -d)/draw-artwork"
xcrun --sdk macosx swiftc -parse-as-library \
  "$HERE/Shared/SynapsePalette.swift" "$HERE/Shared/CoreLook.swift" "$HERE/Shared/SynapseMark.swift" \
  "$HERE/scripts/draw-artwork.swift" -o "$DRAW"

app_icon() {
  local set="$1/AppIcon.appiconset"
  mkdir -p "$set"
  "$DRAW" icon "$set/icon-1024.png" 1024
  echo "{\"images\":[{\"filename\":\"icon-1024.png\",\"idiom\":\"universal\",\"platform\":\"ios\",\"size\":\"1024x1024\"},{\"appearances\":[{\"appearance\":\"luminosity\",\"value\":\"dark\"}],\"filename\":\"icon-1024.png\",\"idiom\":\"universal\",\"platform\":\"ios\",\"size\":\"1024x1024\"}],$INFO}" > "$set/Contents.json"
}

# The launch screen (Synapse/LaunchScreen.storyboard) shows before any of the app's code runs, so it
# takes the mark as a picture, 136 points at 3x, and its ground as a named colour.
launch_screen() {
  mkdir -p "$1/LaunchMark.imageset"
  "$DRAW" mark "$1/LaunchMark.imageset/mark@3x.png" 408
  echo "{\"images\":[{\"filename\":\"mark@3x.png\",\"idiom\":\"universal\",\"scale\":\"3x\"}],$INFO}" > "$1/LaunchMark.imageset/Contents.json"
  colour "$1" LaunchGround 0x04 0x07 0x0C
}

# Provider logos (Synapse/ProviderIcons, see its README) as vector template images.
provider_logos() {
  local svg name
  for svg in "$HERE"/Synapse/ProviderIcons/*.svg; do
    name="Provider-$(basename "$svg" .svg)"
    mkdir -p "$1/$name.imageset"
    cp "$svg" "$1/$name.imageset/logo.svg"
    echo "{\"images\":[{\"filename\":\"logo.svg\",\"idiom\":\"universal\"}],$INFO,\"properties\":{\"preserves-vector-representation\":true,\"template-rendering-intent\":\"template\"}}" > "$1/$name.imageset/Contents.json"
  done
}

# Proxy apps' own App Store icons (Synapse/ProxyIcons, see its README) beside their names in Setup.
proxy_icons() {
  local png name
  for png in "$HERE"/Synapse/ProxyIcons/*.png; do
    name="Proxy-$(basename "$png" .png)"
    mkdir -p "$1/$name.imageset"
    cp "$png" "$1/$name.imageset/icon@3x.png"
    echo "{\"images\":[{\"filename\":\"icon@3x.png\",\"idiom\":\"universal\",\"scale\":\"3x\"}],$INFO}" > "$1/$name.imageset/Contents.json"
  done
}

# Apps' own App Store icons (Synapse/AppIcons) are not in the catalogue: the build copies the PNGs into
# the app and AppIconStore reads them there, so a stale catalogue cannot drop one.
APP="$HERE/Synapse/Assets.xcassets"
catalog "$APP"
app_icon "$APP"
colour "$APP" AccentColor 0x19 0xE6 0xFF
launch_screen "$APP"
provider_logos "$APP"
proxy_icons "$APP"

# The widget draws the calling agent's logo on the Live Activity.
WIDGET="$HERE/SynapseWidgets/Assets.xcassets"
catalog "$WIDGET"
provider_logos "$WIDGET"

echo "assets in $APP and $WIDGET"
