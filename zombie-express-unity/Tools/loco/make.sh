#!/bin/sh
# Builds the locomotive: model + paint + bake in Baku, then a Unity-ready FBX with stock Blender.
# Needs Baku (https://github.com/anomalyco/baku) and Blender 5.3. A new Baku session spends
# several minutes compiling GPU kernels before its first bake, then about a minute per build, so keep it
# warm while iterating: KEEP=1 Tools/loco/make.sh [texture size]
set -e
SES=${SES:-locomake}
HERE=$(cd "$(dirname "$0")" && pwd); SIZE=${1:-2048}; BA=${BA:-$HOME/.local/bin/ba}
BLENDER=${BLENDER:-/Applications/Blender.app/Contents/MacOS/Blender}
OUT="$HERE/../../Assets/ZombieExpress/Resources/Models/ArmoredLocomotive"; TMP=$(mktemp -d)
"$BA" --session "$SES" script.run --path "$HERE/build.js" --timeout_ms 60000 > "$TMP/build.json"
"$BA" --session "$SES" session.save --path "$TMP/loco.blend" > /dev/null
"$BA" --session "$SES" script.run --path "$HERE/paint.js" --params "{\"dir\":\"$HERE\",\"out\":\"$TMP\",\"size\":$SIZE,\"samples\":16}" --timeout_ms 900000 > "$TMP/paint.json" &
"$BLENDER" -b "$TMP/loco.blend" -P "$HERE/export.py" -- "$OUT" 2>&1 | grep -E "EXPORTED|Error"
wait $!
python3 "$HERE/pack.py" "$TMP" "$OUT"
[ -n "$KEEP" ] || "$BA" --session "$SES" session.shutdown > /dev/null
rm -rf "$TMP"; ls -la "$OUT"
