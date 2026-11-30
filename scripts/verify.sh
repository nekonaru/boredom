#!/usr/bin/env bash
# One-command local verification for Boredom.
# Runs the analyzer, the full test suite, and a release APK build.
# Usage: bash scripts/verify.sh
set -euo pipefail

cd "$(dirname "$0")/.."

echo "== analyze =="
flutter analyze

echo "== test =="
flutter test

echo "== build release APK =="
flutter build apk --release --split-per-abi

echo "== verify: done =="
