#!/bin/zsh
# tools/apk.sh: builds the phone test file builds/android/VanarVeerDhira.apk (fast release engine; the ready-made Android file on this Mac is really 4.7.1, which works; signed with Godot's ordinary test key; Google Play needs a private key and an .aab instead)
cd "${0:h}/.."; mkdir -p builds/android
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$HOME/Library/Application Support/Godot/keystores/debug.keystore" GODOT_ANDROID_KEYSTORE_RELEASE_USER=androiddebugkey GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=android
/Applications/Godot.app/Contents/MacOS/Godot --headless --path . --export-release Android builds/android/VanarVeerDhira.apk 2>&1 | grep -iE "error|warn|DONE" | grep -v "image index\|jpeg" ; ls -la builds/android
