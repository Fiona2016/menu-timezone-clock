#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="${0:A:h}"
ROOT_DIR="${SCRIPT_DIR:h}"
APP_PATH="${ROOT_DIR}/.build/release/MenuTimeZoneClock.app"

cd "${ROOT_DIR}"
"${SCRIPT_DIR}/build-app.sh" >/dev/null
pkill -x MenuTimeZoneClock 2>/dev/null || true
sleep 1
open "${APP_PATH}"
sleep 2

PROCESS_COUNT="$(pgrep -x MenuTimeZoneClock | wc -l | tr -d ' ')"

if [[ "${PROCESS_COUNT}" != "1" ]]; then
  echo "Expected one MenuTimeZoneClock process after launch, found ${PROCESS_COUNT}."
  exit 1
fi

open "${APP_PATH}"
sleep 1
PROCESS_COUNT="$(pgrep -x MenuTimeZoneClock | wc -l | tr -d ' ')"

if [[ "${PROCESS_COUNT}" != "1" ]]; then
  echo "Expected one MenuTimeZoneClock process after duplicate launch, found ${PROCESS_COUNT}."
  exit 1
fi

echo "MenuTimeZoneClock process count: ${PROCESS_COUNT}"
