#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
ROOT_DIR="${SCRIPT_DIR:h}"
APP_NAME="MenuTimeZoneClock"
BUNDLE_DIR="${ROOT_DIR}/.build/release/${APP_NAME}.app"
EXECUTABLE="${ROOT_DIR}/.build/release/${APP_NAME}"

cd "${ROOT_DIR}"
swift build -c release

rm -rf "${BUNDLE_DIR}"
mkdir -p "${BUNDLE_DIR}/Contents/MacOS"
cp "${EXECUTABLE}" "${BUNDLE_DIR}/Contents/MacOS/${APP_NAME}"
cp "${ROOT_DIR}/Resources/Info.plist" "${BUNDLE_DIR}/Contents/Info.plist"
chmod +x "${BUNDLE_DIR}/Contents/MacOS/${APP_NAME}"

if command -v codesign >/dev/null 2>&1; then
  codesign --force --sign - "${BUNDLE_DIR}" >/dev/null
fi

echo "${BUNDLE_DIR}"
