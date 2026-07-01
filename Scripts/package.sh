#!/bin/zsh
set -euo pipefail

# Builds the release .app bundle and zips it into dist/ for sharing.
SCRIPT_DIR="${0:A:h}"
ROOT_DIR="${SCRIPT_DIR:h}"
APP_NAME="MenuTimeZoneClock"
SOURCE_APP="${ROOT_DIR}/.build/release/${APP_NAME}.app"
DIST_DIR="${ROOT_DIR}/dist"
ZIP_PATH="${DIST_DIR}/${APP_NAME}.app.zip"

"${SCRIPT_DIR}/build-app.sh" >/dev/null

mkdir -p "${DIST_DIR}"
rm -f "${ZIP_PATH}"

# ditto -c -k preserves the bundle structure and resource forks in the zip.
ditto -c -k --sequesterRsrc --keepParent "${SOURCE_APP}" "${ZIP_PATH}"

echo "${ZIP_PATH}"
