#!/bin/zsh
# pictures of level 1 from the player's camera: tools/vale/look.sh <folder>
cd ${0:A:h}/../..; mkdir -p $1; perl -e 'alarm 170; exec @ARGV' /Applications/Godot.app/Contents/MacOS/Godot --path . --resolution 1280x720 res://level1.tscn -- shots=$1 look 2>&1 | grep -vE "^$|Metal|Godot Engine|GDScript backtrace|^ +(1|2|3)? +\|" | sort | uniq -c | sort -rn | cut -c1-230 | head -${2:-22}
