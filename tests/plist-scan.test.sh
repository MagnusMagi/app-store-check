#!/bin/bash
# Self-check for plist-scan.sh: a library that references an API without its key, one with it, and a leftover key.
set -eu
S="$(cd "$(dirname "$0")/.." && pwd)/skills/app-store-check/scripts/plist-scan.sh"
D=$(mktemp -d); trap 'rm -rf "$D"' EXIT
mkdir -p "$D/my app/ios/App" "$D/my app/node_modules/geo/ios" "$D/my app/node_modules/@x/cam/ios"
A="$D/my app"
echo 'let m = CLLocationManager()' > "$A/node_modules/geo/ios/Geo.swift"
echo 'let c = VNDocumentCameraViewController()' > "$A/node_modules/@x/cam/ios/Cam.swift"
echo '<plist><dict><key>NSCameraUsageDescription</key><string>a</string><key>NSContactsUsageDescription</key><string>b</string></dict></plist>' > "$A/ios/App/Info.plist"
OUT=$("$S" "$A")
check() { printf '%s\n' "$OUT" | grep -qE "$1" || { echo "FAIL: $1"; printf '%s\n' "$OUT"; exit 1; }; }
check '^MISSING +NSLocationWhenInUseUsageDescription +<- node_modules/geo '
check '^ok +NSCameraUsageDescription +<- node_modules/@x/cam '
check '^UNUSED\? +NSContactsUsageDescription'
if "$S" "$D/none" 2>/dev/null; then echo "FAIL: missing dir accepted"; exit 1; fi
# The checklist total quoted in the docs matches the checklist.
R="$(cd "$(dirname "$0")/.." && pwd)"
N=$(sed '/^## Apple sources/,$d' "$R/skills/app-store-check/checklist.md" | grep -c '^- ')
for f in README.md assets/banner.svg .claude-plugin/plugin.json; do
  grep -q "$N checks" "$R/$f" || { echo "FAIL: $f does not say $N checks"; exit 1; }
done
echo ok
