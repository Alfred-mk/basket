#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter is required. Install Flutter and add its bin directory to PATH." >&2
  exit 1
fi
# Generate the platform launchers using the locally installed Flutter SDK.
# Flutter create does not overwrite existing files unless --overwrite is supplied.
flutter create --project-name basket --org com.palvatech --platforms=android,ios,web .
flutter pub get
echo
echo "Ready. Run flutter analyze, flutter test, and flutter run."
