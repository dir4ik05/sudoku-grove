#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
case "${1:-test}" in
  store) [[ -s android/key.properties ]] || { echo "Missing android/key.properties"; exit 1; };;
  test) [[ ! -e android/key.properties ]] || { echo 'Signing configuration present. Use store mode explicitly.'; exit 1; };;
  *) echo 'Usage: tool/android.sh [test|store]'; exit 2;;
esac
flutter pub get --enforce-lockfile
flutter build apk --release --no-pub
flutter build appbundle --release --no-pub
python3 tool/check.py "${1:-test}"
