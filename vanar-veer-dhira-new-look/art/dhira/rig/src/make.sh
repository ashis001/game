#!/bin/bash
# Builds Dhira's game version from the sculpt. Usage: make.sh <work folder> [mesh|paint|rig]
#   mesh = everything (about 2 minutes)    paint = all but the mesh    rig = skeleton, movements, checks and export only (about 30 seconds)
set -e
WORK="$1"
STAGE="${2:-mesh}"
SRC="$(cd "$(dirname "$0")" && pwd)"
RIG="$(dirname "$SRC")"
BLENDER=/Applications/Blender.app/Contents/MacOS/Blender
mkdir -p "$WORK"
if [ "$STAGE" != "rig" ] && [ "$STAGE" != "paint" ]; then
  "$BLENDER" -b "$RIG/../Dhira_sculpt.blend" -P "$SRC/1_light_mesh.py" -- "$WORK" > "$WORK/log1.txt" 2>&1
fi
if [ "$STAGE" != "rig" ]; then
  "$BLENDER" -b "$WORK/1_light.blend" -P "$SRC/2_textures.py" -- "$WORK" 2048 > "$WORK/log2.txt" 2>&1
fi
"$BLENDER" -b "$WORK/2_textured.blend" -P "$SRC/3_skeleton.py" -- "$WORK" > "$WORK/log3.txt" 2>&1
for c in Idle Walk Run Jump StaffCombo BlowConch; do
  ( "$BLENDER" -b "$WORK/3_rigged.blend" -P "$SRC/4_moves.py" -- "$WORK" "$c" > "$WORK/log4_$c.txt" 2>&1
    "$BLENDER" -b "$WORK/4_moves_$c.blend" -P "$SRC/check_moves.py" -- "$c" > "$WORK/check_$c.txt" 2>&1 ) &
done
wait
"$BLENDER" -b "$WORK/3_rigged.blend" -P "$SRC/5_export.py" -- "$WORK" "$RIG" > "$WORK/log5.txt" 2>&1
grep -h "^C \|^X \|^R .*faces\|Error\|not valid" "$WORK"/log3.txt "$WORK"/log4_*.txt "$WORK"/check_*.txt "$WORK"/log5.txt
