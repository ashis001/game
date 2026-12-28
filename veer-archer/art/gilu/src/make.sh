#!/bin/bash
# make.sh <work folder> [all|paint|rig]: builds Gilu from nothing: sculpt, light parts, paint, skeleton, movements, checks, export, pictures (about 5 minutes).
#   all: everything. paint: from the light parts on. rig: from the painted parts on.
# The kit's make.sh does not fit him: its movements are for people on two legs.
S="$(cd "$(dirname "$0")" && pwd)"; O="$(cd "$S/.." && pwd)"; K="$(cd "$S/../../kit" && pwd)"; [ -n "$1" ] || { sed -n 2,3p "$0"; exit 1; }
mkdir -p "$1"; W="$(cd "$1" && pwd)"; STAGE="${2:-all}"; B=/Applications/Blender.app/Contents/MacOS/Blender; N=$(cat "$S/name.txt"); CL=$(cat "$S/clips.txt"); SIZE=$(cat "$S/size.txt")
export PYTHONPATH="$K:$S" PYTHONDONTWRITEBYTECODE=1; P=--python-use-system-env
run() { local log="$W/log_$1.txt" want="$2"; shift 2; rm -f "${want:?}"; "$@" > "$log" 2>&1; if grep -q "Traceback\|^Error" "$log" || [ ! -f "$want" ]; then echo "FAILED, end of $log:"; tail -12 "$log"; exit 1; fi; }
if [ "$STAGE" = all ]; then
  mkdir -p "$W/sculpt"; for i in 0 1 2 3 4; do SHARD=$i/5 node "$S/model.mjs" "$W/sculpt" 1 > "$W/log_sculpt$i.txt" 2>&1 & done; wait
  MERGE=1 node "$S/model.mjs" "$W/sculpt" 1 > "$W/log_sculpt.txt" 2>&1 || { echo "FAILED sculpt"; tail -8 "$W"/log_sculpt*.txt; exit 1; }
  run build "$W/1_parts.blend" "$B" -b --factory-startup $P -P "$S/build.py" -- "$W"; grep "^P TOTAL" "$W/log_build.txt"
fi
if [ "$STAGE" != rig ]; then run paint "$W/2_painted.blend" "$K/gpu.sh" "$B" -b "$W/1_parts.blend" -P "$K/bake.py" -- "$W" "$N" "$SIZE"; fi
run rig "$W/3_rigged.blend" "$B" -b "$W/2_painted.blend" $P -P "$S/rig.py" -- "$W"; grep "^P CHECK\|^P RESULT" "$W/log_rig.txt"
rm -f "${W:?}"/log_check_*.txt; i=0; for c in ${CL//,/ }; do
  ( run move_$c "$W/4_moves_$c.blend" "$B" -b "$W/3_rigged.blend" $P -P "$S/moves.py" -- "$W" $c && "$B" -b "$W/4_moves_$c.blend" $P -P "$S/check_moves.py" -- $c > "$W/log_check_$c.txt" 2>&1; grep "^C " "$W/log_check_$c.txt" || echo "FAILED $c" ) & i=$((i+1)); [ $((i%3)) = 0 ] && wait
done; wait
for c in ${CL//,/ }; do grep -q "| pass" "$W/log_check_$c.txt" || { echo "Not exported: $c did not pass"; exit 1; }; done
run export "$O/${N}_game.glb" "$B" -b "$W/3_rigged.blend" $P -P "$K/export.py" -- "$W" "$O" "$CL"; grep "^X" "$W/log_export.txt"
mkdir -p "$O/renders"; for m in look face hands bend; do run pic_$m "$W/pic_$m.png" "$K/gpu.sh" "$B" -b "$W/3_rigged.blend" $P -P "$S/look.py" -- "$W/pic_$m.png" $m; cp "$W/pic_$m.png" "$O/renders/${N}_$m.png"; done
film() { run film_$1 "$W/film_$1.png" "$K/gpu.sh" "$B" -b "$W/4_moves_$1.blend" $P -P "$K/film.py" -- "$W/film_$1.png" $1 $2 $3 320,300 8 $4; } # six moments of each movement
film Idle 4,22,40,72,90,110 15 0,-1.75,.30,0,.03,.165,105; film Run 0,2,4,6,8,10 80 0,-2.0,.22,-.06,.03,.13,95; film Talk 3,12,30,55,70,88 15 0,-1.75,.30,0,.03,.165,105
film Point 8,21,28,40,66,84 0 0,-1.75,.30,.05,.03,.165,105; film Cheer 4,9,13,28,37,43 15 0,-2.0,.32,0,.03,.20,100
/opt/homebrew/bin/ffmpeg -y -v error -i "$W/film_Idle.png" -i "$W/film_Run.png" -i "$W/film_Talk.png" -i "$W/film_Point.png" -i "$W/film_Cheer.png" -filter_complex vstack=5 "$O/renders/${N}_moves.png"; ls "$O/renders"
