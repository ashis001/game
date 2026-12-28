#!/bin/bash
# make.sh <character folder> <work folder> [all|paint|rig] [clip,clip]: builds one character from its src/.
#   src/build.py  makes the H_ and L_ parts          -> <work>/1_parts.blend     (all)
#   bake.py       paints them onto one sheet         -> <work>/2_painted.blend   (all, paint)
#   src/rig.py    skeleton, weights, face shapes     -> <work>/3_rigged.blend    (all, paint, rig)
#   moves.py      movements + check.py, then export  -> <Name>_game.glb and <Name>_rigged.blend in the character folder
# src/clips.txt: the movements, separated by commas. src/size.txt (optional): sheet size, 2048 if missing.
CH="$(cd "$1" && pwd)"; mkdir -p "$2"; W="$(cd "$2" && pwd)"; STAGE="${3:-all}"; K="$(cd "$(dirname "$0")" && pwd)"; B=/Applications/Blender.app/Contents/MacOS/Blender
CL="${4:-$(tr -d ' \n' < "$CH/src/clips.txt")}"; SIZE=2048; [ -f "$CH/src/size.txt" ] && SIZE=$(tr -d ' \n' < "$CH/src/size.txt"); NAME=$(tr -d ' \n' < "$CH/src/name.txt")
export PYTHONPATH="$K"; export PYTHONDONTWRITEBYTECODE=1
run() { local log="$W/log_$1.txt" want="$2"; shift 2; "$@" > "$log" 2>&1; if grep -q "Traceback\|^Error" "$log" || [ ! -f "$want" ]; then echo "FAILED, end of $log:"; grep -v "^\[INFO\|^$" "$log" | tail -12; exit 1; fi; }
if [ "$STAGE" = all ]; then rm -f "${W:?}/1_parts.blend"; run build "$W/1_parts.blend" "$B" -b --factory-startup --python-use-system-env -P "$CH/src/build.py" -- "$W"; grep "^P TOTAL\|^P light" "$W/log_build.txt"; fi
if [ "$STAGE" != rig ]; then rm -f "${W:?}/2_painted.blend"; run paint "$W/2_painted.blend" "$K/gpu.sh" "$B" -b "$W/1_parts.blend" -P "$K/bake.py" -- "$W" "$NAME" "$SIZE"; fi
rm -f "${W:?}/3_rigged.blend"; run rig "$W/3_rigged.blend" "$B" -b "$W/2_painted.blend" --python-use-system-env -P "$CH/src/rig.py" -- "$W"; grep "^P CHECK\|^P RESULT" "$W/log_rig.txt"
i=0; for c in ${CL//,/ }; do
  ( rm -f "${W:?}/4_moves_${c:?}.blend"; "$B" -b "$W/3_rigged.blend" -P "$K/moves.py" -- "$W" "$c" "$CH/src/moves_extra.py" > "$W/log_move_$c.txt" 2>&1; "$B" -b "$W/4_moves_$c.blend" -P "$K/check.py" -- "$c" > "$W/log_check_$c.txt" 2>&1; grep -h "^C " "$W/log_check_$c.txt" || { echo "FAILED $c"; grep -h "Error\|line " "$W/log_move_$c.txt" "$W/log_check_$c.txt" | tail -4; } ) &
  i=$((i+1)); [ $((i%4)) = 0 ] && wait
done; wait
[ -n "$4" ] || { run export "$CH/${NAME}_game.glb" "$B" -b "$W/3_rigged.blend" -P "$K/export.py" -- "$W" "$CH" "$CL"; grep "^X" "$W/log_export.txt"; }
