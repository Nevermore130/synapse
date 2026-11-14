#!/bin/bash
# Builds Synapse for the iOS Simulator and installs it on the development simulator.
#   native/ios-app/scripts/dev-sim.sh
# The simulator is the one named in build/sim-udid, or SIM_UDID. Needs Xcode, and mise for Rust and XcodeGen
# (mise.toml). The build's output goes to build/sim.log; on a failure its errors are printed.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
cd "$ROOT"
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"
export CARGO_TARGET_DIR="$ROOT/native/launcher/target"
UDID="${SIM_UDID:-$(cat build/sim-udid)}"
APP="build/sim/Build/Products/Debug-iphonesimulator/Synapse.app"

build_launcher() {
  native/launcher/fetch-idevice.sh
  mise exec -- cargo build --release --locked --target aarch64-apple-ios-sim --manifest-path native/launcher/Cargo.toml
}

build_app() {
  native/ios-app/scripts/make-assets.sh
  mise exec -- xcodegen generate --quiet --spec native/ios-app/project.yml
  xcodebuild build -project native/ios-app/Synapse.xcodeproj -scheme Synapse -configuration Debug \
    -destination 'generic/platform=iOS Simulator' -derivedDataPath build/sim \
    CODE_SIGNING_ALLOWED=NO ARCHS=arm64 > build/sim.log 2>&1 || show_build_errors
}

show_build_errors() {
  grep -E "error:|\*\* BUILD FAILED" build/sim.log | sort -u | head -40
  exit 1
}

install_app() {
  xcrun simctl bootstatus "$UDID" -b > /dev/null
  xcrun simctl install "$UDID" "$APP"
}

build_launcher
build_app
install_app
echo "installed $APP on simulator $UDID"
