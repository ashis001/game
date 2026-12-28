#!/bin/bash
# make.sh <work folder> [Name ...]: builds the army from ../../cc0_models. Without names: all. Each one: rig_army.py (skeleton, faces.py), kit/moves.py with moves_army.py (+ moves_beast.py or moves_pro.py), kit/export.py -> ../<Name>/<Name>_game.glb
# CLIPS=Idle,Walk ./make.sh ... makes only those movements again; NORIG=1 keeps the skeleton
H="$(cd "$(dirname "$0")" && pwd)"; K="$H/../../kit"; mkdir -p "$1"; WW="$(cd "$1" && pwd)"; shift; B=/Applications/Blender.app/Contents/MacOS/Blender; export PYTHONDONTWRITEBYTECODE=1 PYTHONPATH="$K"
[ $# = 0 ] && set -- CaveTroll GoblinShaman Minotaur LizardWarrior Gargoyle Hellhound
one() { n=$1; W="$WW/$n"; mkdir -p "$W" "$H/../$n"; CL=Idle,Walk,Run,Guard,Slash1,Slash2,Slash3,Strike,Hit,Hit2,Taunt,KnockBack,Yield,Cut1,Cut2,Smash,Dash,Combo; case $n in GoblinShaman) CL=${CL/Slash3,/},Cast;; LizardWarrior) CL=${CL/Slash3,/};; Minotaur) CL=$CL,Gore;; CaveTroll) CL=$CL,Slam;; Hellhound) CL=Idle,Walk,Run,Pounce,Bite,Claw,Hit,Yield;; Gargoyle) CL=Idle,Walk,Run,Pounce,Bite,Claw,Hit,Yield,Fly;; esac
  [ -n "$NORIG" ] || { "$B" -b --factory-startup -P "$H/rig_army.py" -- "$W" $n < /dev/null > "$W/rig.log" 2>&1; echo "== $n $(grep '^P RESULT' "$W/rig.log")"; grep "Error" "$W/rig.log"; }
  i=0; L=${CLIPS:-$CL}; for c in ${L//,/ }; do ( "$B" -b "$W/3_rigged.blend" -P "$K/moves.py" -- "$W" $c "$H/moves_army.py" < /dev/null > "$W/m_$c.log" 2>&1; grep -E "Error|^A " "$W/m_$c.log" | sed "s/^/$n $c: /" | grep -v "^$n $c: A" ) & i=$((i+1)); [ $((i%3)) = 0 ] && wait; done; wait
  "$B" -b "$W/3_rigged.blend" -P "$K/export.py" -- "$W" "$H/../$n" $CL < /dev/null > "$W/export.log" 2>&1; grep "^X\|Error" "$W/export.log"; mv -f "$H/../$n/${n}_rigged.blend" "$W/" 2>/dev/null; }
j=0; for n in "$@"; do one $n & j=$((j+1)); [ $((j%3)) = 0 ] && wait; done; wait
