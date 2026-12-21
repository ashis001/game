#!/bin/bash
# Builds, signs and checks the App Store version. Needs an Apple account in Xcode.
# Usage: bash tools/build_appstore.sh            (build + sign, no upload)
#        bash tools/build_appstore.sh --upload   (also send the build to App Store Connect)
# Raise application/version in the "App Store" preset before each new upload.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-/Applications/Godot.app/Contents/MacOS/Godot}"
TEAM=F3LVJA8HB8
OUT="$PWD/builds/appstore"
mkdir -p "$OUT"; touch "$PWD/builds/.gdignore"
"$GODOT" --headless --path . --export-release "App Store" "$OUT/RealmOfShadows.ipa"
PLIST="$OUT/RealmOfShadows/RealmOfShadows-Info.plist"
# The game uses neither camera nor photos: drop the empty permission texts Apple rejects.
for k in NSCameraUsageDescription NSPhotoLibraryUsageDescription; do
  /usr/libexec/PlistBuddy -c "Delete :$k" "$PLIST" 2>/dev/null || true
done
[ -n "$(/usr/libexec/PlistBuddy -c 'Print :NSMicrophoneUsageDescription' "$PLIST")" ] || { echo "Microphone text is empty"; exit 1; }
xcodebuild -project "$OUT/RealmOfShadows.xcodeproj" -scheme RealmOfShadows -configuration Release \
  -destination generic/platform=iOS -archivePath "$OUT/RealmOfShadows.xcarchive" \
  DEVELOPMENT_TEAM=$TEAM CODE_SIGNING_ALLOWED=NO archive
# The archive is unsigned on purpose: the export below signs it for the App Store,
# so no development certificate is needed on this Mac.
DEST=export; [ "${1:-}" = "--upload" ] && DEST=upload
cat > "$OUT/options.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>method</key><string>app-store-connect</string>
<key>destination</key><string>$DEST</string>
<key>teamID</key><string>$TEAM</string>
<key>signingStyle</key><string>automatic</string>
<key>manageAppVersionAndBuildNumber</key><false/>
</dict></plist>
P
xcodebuild -exportArchive -archivePath "$OUT/RealmOfShadows.xcarchive" -exportOptionsPlist "$OUT/options.plist" \
  -exportPath "$OUT/signed" -allowProvisioningUpdates
echo "Done ($DEST)."
