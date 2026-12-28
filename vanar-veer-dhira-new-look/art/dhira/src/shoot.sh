#!/bin/bash
# shoot.sh <build root> <parts dir> <quality> <samples> <tag>: build, load, sculpt, light, render in one go
export PATH="$HOME/.local/bin:$PATH"; H="$(cd "$(dirname "$0")" && pwd)"; W=$1; P="{\"parts\":\"$2\",\"samples\":$4}"; R="ba --session dhira script.run --root $W --params $P --timeout_ms 120000 --max_heap_mb 4000 --path $H"
node $H/model.mjs $W/$2 $3 | tail -1; for s in load sculpt studio; do $R/$s.js > $W/$s.log 2>&1 || { head -c 900 $W/$s.log; exit 1; }; done
T=$5; V(){ ba --session dhira render.frame --path $W/${T}_$1.png --frame $2 --view "$3" --width $4 --height ${5:-$4} --attach none | head -c 80; echo; }
rm -f $W/$5_*.png
if [ -z "$6" ]; then
V face 2 '{"location":[0,-1.75,1.27],"target":[0,0,1.205],"lens":85}' 950
V front 1 '{"location":[0,-5.6,1.0],"target":[0.06,0,0.76],"lens":100}' 760 1100
V side 3 '{"location":[0,-5.6,1.0],"target":[0.12,0,0.76],"lens":100}' 760 1100
V back 4 '{"location":[0,-5.6,1.15],"target":[-0.06,0,0.76],"lens":100}' 760 1100
ba --session dhira render.contact_sheet --path $W/${T}_sheet.png --images "[\"$W/${T}_front.png\",\"$W/${T}_side.png\",\"$W/${T}_back.png\"]" --cols 3 --tile_width 760 --tile_height 1100 --label_position none | head -c 60; fi
