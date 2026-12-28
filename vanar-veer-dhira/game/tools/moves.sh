#!/bin/zsh
# tools/moves.sh [list] [fpp]: photographs finishing moves in the jungle -> shots/moves/<kind>_<move>.jpg
cd "${0:h}/.."; mkdir -p shots/moves; L=${1:-soldier:slam,lizard:launch,shaman:kick,hound:bat,gargoyle:launch}
tools/try.sh 75 shots/moves_${L//[:,]/_}$2.log --resolution 1280x720 --audio-driver Dummy --fixed-fps 30 res://level2.tscn -- shots=none cost_ finish=$L out=$PWD/shots/moves ${@:2} | grep -vE "^Godot|^Metal|^SLOW"
