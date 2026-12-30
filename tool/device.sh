#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
device="${1:?Pass serial from adb devices}"
adb -s "$device" install -r build/app/outputs/flutter-apk/app-release.apk
adb -s "$device" shell am start -W -n ru.bykovgames.sudoku/.MainActivity
mkdir -p dist
sleep "${CAPTURE_DELAY:-5}"
adb -s "$device" exec-out screencap -p >dist/android.png
adb -s "$device" shell pidof ru.bykovgames.sudoku
