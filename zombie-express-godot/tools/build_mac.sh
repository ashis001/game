#!/bin/bash
# Builds "builds/Zombie Express.app": the packed game plus the installed Godot program as its engine.
set -e; cd "$(dirname "$0")/.."; G=/Applications/Godot.app/Contents/MacOS/Godot; N="Zombie Express"; A="builds/$N.app/Contents"; ICNS=$1
$G --headless --path . --import > /dev/null 2>&1; mkdir -p "$A/MacOS" "$A/Resources"
$G --headless --path . --export-pack Mac "$PWD/$A/Resources/$N.pck" 2>&1 | grep -E "ERROR" || true
lipo "$G" -thin arm64 -output "$A/MacOS/$N"; [ -n "$ICNS" ] && cp "$ICNS" "$A/Resources/icon.icns"
cat > "$A/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>CFBundleExecutable</key><string>$N</string><key>CFBundleName</key><string>$N</string><key>CFBundleIdentifier</key><string>local.zombieexpress.game</string><key>CFBundleIconFile</key><string>icon</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleShortVersionString</key><string>1.0</string><key>CFBundleVersion</key><string>1</string><key>LSMinimumSystemVersion</key><string>13.0</string><key>NSHighResolutionCapable</key><true/><key>LSApplicationCategoryType</key><string>public.app-category.action-games</string></dict></plist>
P
codesign --force --deep -s - "builds/$N.app"; codesign --verify "builds/$N.app" && echo signed
