#!/usr/bin/env bash
# Practice 14 Level 5 — build the obfuscated, split-per-ABI release with the
# prod environment and archive the arm64 APK together with its symbols.
#   tool/build_release.sh
set -euo pipefail

version=$(grep -E '^version:' pubspec.yaml | awk '{print $2}')
out="releases/${version}"

if [ ! -f android/key.properties ]; then
  echo "android/key.properties is missing — see NOTES.md (Practice 14, Level 2)." >&2
  exit 1
fi

flutter build apk --release --split-per-abi \
  --obfuscate --split-debug-info=build/symbols \
  --dart-define-from-file=env/prod.json

mkdir -p "$out"
cp build/app/outputs/flutter-apk/app-arm64-v8a-release.apk "$out/"
rm -rf "$out/symbols"
cp -R build/symbols "$out/symbols"

echo "Archived $out:"
ls -lh "$out"
du -sh "$out/symbols"
keytool -printcert -jarfile "$out/app-arm64-v8a-release.apk" | head -5
