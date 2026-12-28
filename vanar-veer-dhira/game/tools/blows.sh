#!/bin/zsh
# tools/blows.sh [list] [fpp] [step=2]: photographs the demons' attacks in the jungle, Dhira standing still -> shots/blows/<kind>_<move>.jpg   list: kind:Move,kind:Move (see ART in foe.gd)
cd "${0:h}/.."; mkdir -p shots/blows; L=${1:-soldier:Cut1,lizard:Cut1}
tools/try.sh 100 shots/blows_${L//[:,]/_}$2.log --resolution 1280x720 --audio-driver Dummy --fixed-fps 60 res://level2.tscn -- shots=none cost_ blows=$L out=$PWD/shots/blows ${@:2} | grep -vE "^Godot|^Metal|^SLOW"
