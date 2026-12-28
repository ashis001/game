#!/bin/bash
# quick look: views.sh <parts-root> <parts-dir> <out.png> <set: body|face|detail> [preset]
export PATH="$HOME/.local/bin:$PATH"; S=dhira; H="$(cd "$(dirname "$0")" && pwd)"
case $4 in
 body) V='[{"label":"front","location":[0,-5.2,0.95],"target":[0.05,0,0.76],"lens":85},{"label":"three quarter","location":[-3.2,-4.0,1.35],"target":[0.03,0.02,0.76],"lens":85},{"label":"side","location":[5.2,0.05,0.95],"target":[0,0.1,0.76],"lens":85},{"label":"back","location":[1.6,4.9,1.3],"target":[0.03,0.08,0.76],"lens":85}]'; T="--cols 4 --tile_width 380 --tile_height 640";;
 face) V='[{"label":"front","location":[0,-1.5,1.25],"target":[0,0,1.24],"lens":85},{"label":"three quarter","location":[-0.9,-1.2,1.3],"target":[0,0,1.24],"lens":85},{"label":"side","location":[1.5,-0.1,1.25],"target":[0,0,1.24],"lens":85},{"label":"back","location":[0.5,1.42,1.35],"target":[0,0,1.22],"lens":85}]'; T="--cols 2 --tile_width 640 --tile_height 620";;
 detail) V='[{"label":"hand palm side","location":[0.12,-0.62,0.55],"target":[0.45,-0.02,0.55],"lens":85},{"label":"hand back","location":[1.05,-0.35,0.66],"target":[0.45,-0.02,0.55],"lens":85},{"label":"feet","location":[-0.35,-1.0,0.5],"target":[0,-0.02,0.12],"lens":70},{"label":"conch and scarf","location":[-0.15,-1.0,0.98],"target":[0,-0.05,0.93],"lens":85}]'; T="--cols 2 --tile_width 640 --tile_height 560";;
esac
[ -n "$2" ] && { ba --session $S script.run --path "$H/load.js" --root "$1" --params "{\"parts\":\"$2\"}" --timeout_ms 120000 --max_heap_mb 3000 >/tmp/ba_load.log 2>&1 || { head -c 1500 /tmp/ba_load.log; exit 1; }; }
rm -f "$3"; ba --session $S render.contact_sheet --path "$3" --views "$V" --preset ${5:-workbench} $T 2>&1 | head -c 300
