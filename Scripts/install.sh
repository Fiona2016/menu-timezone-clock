#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
ROOT_DIR="${SCRIPT_DIR:h}"
APP_NAME="MenuTimeZoneClock"
SOURCE_APP="${ROOT_DIR}/.build/release/${APP_NAME}.app"
TARGET_APP="/Applications/${APP_NAME}.app"
LAUNCH_AGENT="${HOME}/Library/LaunchAgents/local.codex.MenuTimeZoneClock.plist"

"${SCRIPT_DIR}/build-app.sh" >/dev/null

pkill -x "${APP_NAME}" 2>/dev/null || true
rm -rf "${TARGET_APP}"
ditto "${SOURCE_APP}" "${TARGET_APP}"

mkdir -p "${HOME}/Library/LaunchAgents"
cat > "${LAUNCH_AGENT}" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>local.codex.MenuTimeZoneClock</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/open</string>
    <string>${TARGET_APP}</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <false/>
</dict>
</plist>
PLIST

launchctl bootout "gui/$(id -u)" "${LAUNCH_AGENT}" 2>/dev/null || true
launchctl bootstrap "gui/$(id -u)" "${LAUNCH_AGENT}"
launchctl kickstart -k "gui/$(id -u)/local.codex.MenuTimeZoneClock"

echo "${TARGET_APP}"
