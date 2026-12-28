#!/bin/bash
# web.sh <model.mjs> <name> [coarseness 1.5] [more for web.mjs: --max 60000 --keep Head:3]: shapes, .glb, web page and picture sheet, without Baku or Blender
# three.js: put three.module.js and three.core.js (npm package "three", folder build) in vendor/ beside this file, or set THREE=/their/folder. Browser: set CHROME when it is not found.
# Without three.js or a browser you still get the .glb and a sheet drawn by snap.mjs.
# The model file lies beside kit.mjs. Everything is written to web_<name>/ in this folder, whatever folder you call it from: bash /path/web.sh model.mjs NAME 1.5
set -e; H="$(cd "$(dirname "$0")" && pwd)"; M=$1; N=$2; Q=${3:-1.5}; shift; shift; [ $# -gt 0 ] && shift; O="$H/web_$N"
[ -f "$M" ] || M="$H/$(basename "$M")"; [ -f "$M" ] || { echo "web.sh: no model file $(basename "$M") here or in $H"; exit 1; }
[ -f "$(dirname "$M")/kit.mjs" ] || { echo "web.sh: put $M into the toolkit folder $H, beside kit.mjs, because it imports ./kit.mjs"; exit 1; }
mkdir -p "$O"; T=${THREE:-$H/vendor}; [ -f "$T/three.core.js" ] || T=
J=${JOBS:-5}; for i in $(seq 0 $((J-1))); do SHARD=$i/$J node "$M" "$O/parts" $Q & P="$P $!"; done; for p in $P; do wait $p || exit 1; done; MERGE=1 node "$M" "$O/parts" $Q
node "$H/web.mjs" "$O/parts" "$O/$N" $T "$@"
C=$CHROME; for c in "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" "$(command -v google-chrome || true)" "$(command -v chromium || true)" "$(command -v chromium-browser || true)"; do [ -z "$C" ] && [ -x "$c" ] && C=$c; done
rm -f "$O/sheet.png"; if [ -n "$T" ] && [ -n "$C" ]; then "$C" --headless=new --user-data-dir="$O/browser" --no-first-run --screenshot="$O/sheet.png" --window-size=1600,${HEIGHT:-1200} --virtual-time-budget=15000 "file://$O/$N.html#sheet" >"$O/browser.log" 2>&1 || true; fi
[ -s "$O/sheet.png" ] || node "$H/snap.mjs" "$O/$N.glb" "$O/sheet.png" $(node -e 'for(const c of JSON.parse(require("fs").readFileSync(process.argv[1])).closeups)console.log([...c.at,c.size,c.turn||0].join(","))' "$O/parts/parts.json")
ls "$O/$N".* "$O/sheet.png"
