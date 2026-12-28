#!/bin/sh
# tools/build.sh [esbuild path] [crazygames|y8|gamedistribution|playgama]
# Packs the game into three files. CrazyGames goes to ../tiny-bastion-build, the others to ../tiny-bastion-<portal> plus a zip.
# Y8 and GameDistribution need their ids in portals.json first.
cd "$(dirname "$0")/.." && ES=${1:-esbuild} && P=${2:-crazygames} || exit 1
[ "$P" = crazygames ] && OUT=../tiny-bastion-build || OUT=../tiny-bastion-$P
IDS=$(python3 -c "import json,sys;d=json.load(open('portals.json')).get('$P',{});print(json.dumps(d));sys.stderr.write('' if all(d.values()) else 'WARNING: ids for $P are missing in portals.json, ads will not work\n')")
mkdir -p "$OUT"
$ES src/main.js --bundle --minify --format=esm --target=es2021 --alias:three=./vendor/three.module.js --alias:three/addons=./vendor/addons "--define:__PORTAL__=\"$P\"" "--define:__PORTAL_IDS__=$IDS" --outfile="$OUT/game.js" || exit 1
OUT="$OUT" python3 - <<'PY'
import re,os
t=open('index.html').read()
t=re.sub(r'<script type="importmap">.*?</script>\s*','',t,flags=re.S).replace('./src/main.js','./game.js')
if os.environ['OUT'].endswith('playgama'):
    import json
    # their script must be the first in <head>, and nothing may show before it has started
    t=t.replace('<head>','<head>\n<script src="https://bridge.playgama.com/v2/stable/playgama-bridge.js"></script>\n<style>body.waiting>*{visibility:hidden!important}</style>',1).replace('<body','<body class="waiting"',1)
    json.dump({"platforms":{},"advertisement":{"interstitial":{"placements":[{"id":"level_completed"}]}}},open(os.environ['OUT']+'/playgama-bridge-config.json','w'),indent=2)
open(os.environ['OUT']+'/index.html','w').write(t)
PY
cp CREDITS.txt "$OUT/" && du -ch "$OUT"/* | tail -5
[ "$P" = crazygames ] || python3 -c "
import zipfile
with zipfile.ZipFile('$OUT.zip','w',zipfile.ZIP_DEFLATED) as z:
    [z.write('$OUT/'+f,f) for f in sorted(__import__('os').listdir('$OUT'))]"
