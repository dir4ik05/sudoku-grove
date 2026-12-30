#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ ${1:-} == format ]]; then dart format lib packages/game_core/lib test tool; exit; fi
flutter pub get --enforce-lockfile
dart format --output=none --set-exit-if-changed lib packages/game_core/lib test tool
flutter analyze --no-pub
args=()
if [[ ${1:-} == screens ]]; then args+=(--dart-define=CAPTURE=true); fi
flutter test --no-pub -r expanded "${args[@]}"
