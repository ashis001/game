#!/bin/bash
# Builds the signed Google Play file: builds/android/RealmOfShadows.aab
# The upload key lives outside the project. The password is asked for and never saved.
set -e
cd "$(dirname "$0")/.."
KEY="${RS_UPLOAD_KEY:-$HOME/RealmOfShadowsKey/upload.keystore}"
ALIAS="${RS_UPLOAD_ALIAS:-upload}"
GODOT=/Applications/Godot.app/Contents/MacOS/Godot
VER=$("$GODOT" --version | sed -E 's/^([0-9.]+\.[a-z0-9]+)\..*/\1/')
SRC="$HOME/Library/Application Support/Godot/export_templates/$VER/android_source.zip"
OUT=builds/android/RealmOfShadows.aab
[ -f "$KEY" ] || { echo "Upload key not found: $KEY"; exit 1; }
if [ "$(cat android/.build_version 2>/dev/null)" != "$VER" ]; then
  [ -f "$SRC" ] || { echo "Godot Android build files not found: $SRC"; exit 1; }
  mkdir -p android/build
  unzip -qo "$SRC" -d android/build
  # Use the Android tools already installed on this Mac instead of downloading others.
  sed -i '' -e "s/'36.1.0'/'36.0.0'/" -e "s/'29.0.14206865'/'28.2.13676358'/" android/build/config.gradle
  printf '\nandroid.builder.sdkDownload=false\n' >> android/build/gradle.properties
  chmod +x android/build/gradlew
  touch android/build/.gdignore
  printf '%s' "$VER" > android/.build_version
fi
read -r -s -p "Upload key password: " PASS; echo
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$KEY"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="$ALIAS"
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$PASS"
keytool -list -keystore "$KEY" -alias "$ALIAS" -storepass:env GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD >/dev/null 2>&1 \
  || { echo "Wrong password, or no key named '$ALIAS' in $KEY"; exit 1; }
echo "Password and key are correct. Building, about 2 minutes..."
mkdir -p builds/android
rm -f "$OUT"
"$GODOT" --headless --path . --export-release "Google Play" "$OUT" || true
[ -f "$OUT" ] || { echo "Build failed. Check the messages above."; exit 1; }
jarsigner -verify "$OUT" | grep -q "jar verified" || { echo "The file is not signed correctly."; exit 1; }
echo "Done: $PWD/$OUT"
