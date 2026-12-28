#!/bin/bash
# go.sh ROUND [mode]: build, photograph, compare, keep the pictures of the round
W="$(cd "$(dirname "$0")" && pwd)"; M=${2:-light}; cd $W/../src; node --check adventurer_parts.mjs || exit 1
./make.sh adventurer.mjs adventurer $M 2>&1 | grep -i -E 'hole|flat|miss|error|size|broken|empty'
mkdir -p $W/r$1; cp out_adventurer/${M}_*.png $W/r$1/; $W/cmp.sh $M >/dev/null; cd $W
s(){ bash m.sh $M "$@"; }; s a poncho_front face_three_quarter face_side; s b satchel second_satchel boots; s c back hood_and_scarf_back left_hand_outside; s d scarf_and_lacing sleeve right_hand; s e eyes hat_back knees; s f boots_back left_hand face
cd $W/../src; python3 trace.py score out_adventurer/parts_$M --tol 75 --cut $(cat $W/cuts.txt) | grep -v away
