#!/bin/bash
# final.sh <build root>: full-quality build, saved model, picture sheet, then turntable video
export PATH="$HOME/.local/bin:$PATH"; H="$(cd "$(dirname "$0")" && pwd)"; O="$H/.."; W=$1
"$H/shoot.sh" $W dhira 1 40 fin nosheet || exit 1
V(){ ba --session dhira render.frame --path $W/fin_$1.png --frame $2 --view "$3" --width $4 --height $5 --samples ${6:-40} --attach none >/dev/null || echo "FAILED $1"; }
B='"lens":100}'
V front 1 "{\"location\":[0,-5.6,1.0],\"target\":[0.06,0,0.76],$B" 760 1140; V turn 2 "{\"location\":[0,-5.6,1.0],\"target\":[0.05,0,0.76],$B" 760 1140
V side 3 "{\"location\":[0,-5.6,1.0],\"target\":[0.12,0,0.76],$B" 760 1140; V back 4 "{\"location\":[0,-5.6,1.15],\"target\":[-0.06,0,0.76],$B" 760 1140
V face 2 '{"location":[0,-1.75,1.27],"target":[0,0,1.205],"lens":85}' 1200 1200; V face2 5 '{"location":[0,-1.75,1.27],"target":[0,0,1.205],"lens":85}' 1200 1200
rm -f $W/fin_sheet.png; ba --session dhira render.contact_sheet --path $W/fin_sheet.png --images "[\"$W/fin_front.png\",\"$W/fin_turn.png\",\"$W/fin_side.png\",\"$W/fin_back.png\"]" --cols 4 --tile_width 760 --tile_height 1140 --label_position none >/dev/null
rm -f "$O/Dhira_sculpt.blend"; ba --session dhira session.save --path "$O/Dhira_sculpt.blend" --compress true | head -c 200; echo; echo STILLS_DONE
