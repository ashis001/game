#!/bin/bash
# make.sh <model.mjs> <session name> <draft|light|final> [out folder]: shape, load, sculpt, light, photograph
# draft: seconds, no light. light: real light at small size, for judging materials. final: full size, saves the .blend
# SHOTS="face,match,sides" ./make.sh ... photographs just those
# ONLY=Head,Crown ./make.sh ... rebuilds just those parts and keeps the rest from the last run of the same mode
set -e; export PATH="$HOME/.local/bin:$PATH"; H="$(cd "$(dirname "$0")" && pwd)"; M=$1; N=$2; MODE=${3:-draft}; O=${4:-$H/out_$N}; mkdir -p "$O"; O="$(cd "$O" && pwd)"
if [ $MODE = final ]; then Q=1; F=true; S=40; elif [ $MODE = light ]; then Q=1.3; F=true; S=20; else Q=1.5; F=false; S=16; fi
PD=parts_$MODE; J=${JOBS:-5}; for i in $(seq 0 $((J-1))); do SHARD=$i/$J node "$M" "$O/$PD" $Q & P="$P $!"; done; for p in $P; do wait $p || exit 1; done; MERGE=1 node "$M" "$O/$PD" $Q; rm -f "${O:?}/${MODE:?}"_*.png
R(){ ba --session "$N" script.run --root "$O" --path "$H/$1" --params "$2" --timeout_ms 170000 --max_heap_mb 4000 > "$O/$1.log" 2>&1 || { head -c 1200 "$O/$1.log"; echo; exit 1; }; }
R load.js "{\"parts\":\"$PD\",\"samples\":$S}"; R shoot.js "{\"parts\":\"$PD\",\"out\":\"$O\",\"final\":$F,\"quick\":$([ $MODE = light ] && echo true || echo false),\"shots\":\"$SHOTS\",\"tag\":\"$MODE\"}"
# side by side with the reference: reference | model | the two laid over each other
node -e 'const m=JSON.parse(require("fs").readFileSync(process.argv[1])).match||[];m.forEach((x,i)=>console.log([i,x.image,x.crop[2]+":"+x.crop[3]+":"+x.crop[0]+":"+x.crop[1]].join(" ")))' "$O/$PD/parts.json" | while read I IMG CR; do W="$O/${MODE}_match${I}"; [ -f "${W}_raw.png" ] || continue; [ -f "$H/$IMG" ] || { echo "no sheet at $H/$IMG, so no overlay"; continue; }; ffmpeg -nostdin -y -v error -i "$H/$IMG" -i "${W}_raw.png" -filter_complex "[0]crop=$CR,scale=-2:760,format=rgb24[a];[1]format=rgb24[b];[a][b]scale2ref[a2][b2];[a2]split[a3][a4];[b2]split[b3][b4];[a4][b4]blend=all_expr='(A+B)/2'[c];[a3][b3][c]hstack=3" "$W.png"; done
if [ $MODE = final ]; then ba --session "$N" session.save --path "$O/$N.blend" --compress true | head -c 160; echo; fi
ls "$O"/$MODE*.png
