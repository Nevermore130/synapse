#!/bin/bash
# Screenshots of every main screen on a booted simulator, for looking over the UI after a change.
#   native/ios-app/scripts/dev-shots.sh [output folder] [light|dark]
# Reads the simulator from build/sim-udid (written by dev-sim.sh) or SIM_UDID; the app from APP_ID.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
UDID="${SIM_UDID:-$(cat "$ROOT/build/sim-udid")}"
APP_ID="${APP_ID:-com.jettzhang.synapse}"
OUT="${1:-$ROOT/build/shots}"
LOOK="${2:-dark}"
mkdir -p "$OUT"
xcrun simctl ui "$UDID" appearance "$LOOK"

shot() {
  local name="$1"; shift
  xcrun simctl terminate "$UDID" "$APP_ID" >/dev/null 2>&1 || true
  xcrun simctl launch "$UDID" "$APP_ID" "$@" >/dev/null
  sleep "${SHOT_WAIT:-4}"
  xcrun simctl io "$UDID" screenshot "$OUT/$name.png" >/dev/null 2>&1
  echo "$name"
}

shot chat-empty     -pokiScreen chat -pokiChat empty
shot chat-working   -pokiScreen chat -pokiChat working
shot chat-approval  -pokiScreen chat -pokiChat approval
shot chat-handoff   -pokiScreen chat -pokiChat handoff
shot chat-approved  -pokiScreen chat -pokiChat approved
shot chat-failed    -pokiScreen chat -pokiChat failed
shot drawer         -pokiScreen home -pokiSample YES
shot status-card    -pokiScreen statusCard
shot settings       -pokiScreen details -pokiDetailsSample YES
shot settings-end   -pokiScreen details -pokiDetailsSample YES -pokiSettingsEnd YES
shot connection     -pokiScreen hands
shot setup-step     -pokiScreen setup -pokiSetupStep 2
shot models         -pokiScreen model
shot approvals      -pokiScreen rules
shot agents         -pokiScreen connect
shot memory         -pokiScreen memory
shot updates        -pokiScreen updates
shot advanced       -pokiScreen health
shot diagnostics    -pokiScreen debug
shot activity       -pokiScreen activity
shot activity-log   -pokiScreen steps -pokiSample YES
shot session        -pokiScreen session -pokiSample YES
shot voice          -pokiScreen voice
xcrun simctl terminate "$UDID" "$APP_ID" >/dev/null 2>&1 || true
echo "screenshots in $OUT"
