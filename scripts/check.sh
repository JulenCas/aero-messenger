#!/usr/bin/env bash
set -euo pipefail
flutter pub get
flutter gen-l10n
dart format --set-exit-if-changed .
flutter analyze
flutter test
npm --prefix functions ci
npm --prefix functions test
