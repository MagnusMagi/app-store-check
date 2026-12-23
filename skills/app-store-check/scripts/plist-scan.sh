#!/bin/bash
# Compares the permission APIs referenced by an app's code and libraries with its Info.plist purpose strings.
# Usage: plist-scan.sh <project dir | built .app> [Info.plist, or a JSON file with the same keys]
# A hit is a text match: a lead to verify, not proof that Apple will reject the build.
set -u
export LC_ALL=C  # byte matching: safe on binaries
T=${1:?usage: plist-scan.sh <project dir | .app> [Info.plist]}; T=${T%/}; PL=${2:-}
[ -d "$T" ] || { echo "not a directory: $T" >&2; exit 2; }

# API regex <space> accepted keys (any one is enough)
MAP='CLLocationManager NSLocationWhenInUseUsageDescription
requestAlwaysAuthorization NSLocationAlwaysAndWhenInUseUsageDescription
AVCaptureDevice|VNDocumentCameraViewController|DataScannerViewController|UIImagePickerController NSCameraUsageDescription
AVAudioRecorder|requestRecordPermission|AVMediaTypeAudio|for:[[:space:]]*\.audio NSMicrophoneUsageDescription
PHPhotoLibrary|PHAsset NSPhotoLibraryUsageDescription|NSPhotoLibraryAddUsageDescription
UIImageWriteToSavedPhotosAlbum NSPhotoLibraryAddUsageDescription
CNContactStore NSContactsUsageDescription
EKEventStore NSCalendarsFullAccessUsageDescription|NSCalendarsWriteOnlyAccessUsageDescription|NSCalendarsUsageDescription
requestFullAccessToReminders|EKEntityTypeReminder NSRemindersFullAccessUsageDescription|NSRemindersUsageDescription
CMMotionActivityManager|CMPedometer|CMAltimeter NSMotionUsageDescription
CBCentralManager|CBPeripheralManager NSBluetoothAlwaysUsageDescription
LAContext NSFaceIDUsageDescription
ATTrackingManager NSUserTrackingUsageDescription
SFSpeechRecognizer NSSpeechRecognitionUsageDescription
HKHealthStore NSHealthShareUsageDescription|NSHealthUpdateUsageDescription
MPMediaLibrary|MPMediaQuery|MusicAuthorization NSAppleMusicUsageDescription
HMHomeManager NSHomeKitUsageDescription
NFCNDEFReaderSession|NFCTagReaderSession NFCReaderUsageDescription
INPreferences NSSiriUsageDescription
NWBrowser|NetServiceBrowser NSLocalNetworkUsageDescription'

if [ -z "$PL" ]; then case "$T" in
  *.app) PL="$T/Info.plist"; [ -f "$PL" ] || PL="$T/Contents/Info.plist" ;;
  *) PL=$(find "$T" -maxdepth 4 -name Info.plist -not -path '*/Pods/*' -not -path '*/node_modules/*' -not -path '*/build/*' -not -path '*Tests/*' | head -1) ;;
esac; fi
[ -f "$PL" ] || { echo "no Info.plist found: pass one as the second argument" >&2; exit 2; }
KEYS=$( { plutil -p "$PL" 2>/dev/null || cat "$PL"; } | grep -oE '(NS|NFC)[A-Za-z]+UsageDescription' | sort -u)
echo "plist: $PL"

HITS=$(mktemp); trap 'rm -f "$HITS"' EXIT
ALL=$(printf '%s\n' "$MAP" | sed 's/ [^ ]*$//' | paste -sd'|' -)
case "$T" in
  *.app) find "$T" -type f -not -name '*.jsbundle' -not -name '*.js' -print0 ;;
  *) for d in "$T" "$T/ios" "$T/ios/Pods" "$T/macos" "$T/ios/.symlinks/plugins" "$T"/node_modules/*/{ios,apple} "$T"/node_modules/@*/*/{ios,apple}; do
       [ -d "$d" ] || continue
       # each root skips what another root covers; symlinks are followed for pnpm and Flutter plugins
       find -L "$d" \( -name node_modules -o -name build -o -name .git -o -path "$d/ios" -o -path "$d/macos" -o -path "$d/Pods" -o -path "$d/.symlinks" \) -prune -o \
         -type f \( -name '*.swift' -o -name '*.m' -o -name '*.mm' -o -name '*.h' -o -name '*.a' -o -perm +111 \) -print0 2>/dev/null
     done ;;
esac | ALL="$ALL" xargs -0 perl -0777 -ne 'print "$ARGV\n" if /$ENV{ALL}/o' 2>/dev/null | sort -u > "$HITS"

known=''; found=''  # keys in MAP / keys whose API was found
while read -r line; do
  want=${line##* }; api=${line% *}; known="$known|$want"
  libs=$(tr '\n' '\0' < "$HITS" | xargs -0 grep -lE "$api" 2>/dev/null \
    | sed -E "s#^$T/##; s#^(node_modules/(@[^/]+/)?[^/]+|ios/Pods/[^/]+|ios/\.symlinks/plugins/[^/]+|Frameworks/[^/]+|PlugIns/[^/]+)/.*#\1#" | sort -u | head -8 | paste -sd, -)
  [ -n "$libs" ] || continue
  found="$found|$want"
  if printf '%s\n' "$KEYS" | grep -qxE "$want"; then s=ok; else s=MISSING; fi
  printf '%-8s %s  <- %s  [%s]\n' "$s" "$want" "$libs" "$api"
done <<< "$MAP"
for k in $KEYS; do
  case "$known|" in *"|$k|"*) ;; *) continue ;; esac
  case "$found|" in *"|$k|"*) ;; *) echo "UNUSED?  $k  (no matching API found)" ;; esac
done
