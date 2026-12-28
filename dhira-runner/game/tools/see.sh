#!/bin/zsh
# tools/see.sh <seconds> <columns> <args...>: runs the test player and puts its pictures (shots/s*.png) on one sheet, shots/a.jpg
cd "${0:h}/.."; setopt null_glob; mkdir -p shots/old; mv -f shots/s[0-9]*.png shots/old/ 2>/dev/null; T=$1; C=$2; shift 2; tools/try.sh $T shots/a.log --resolution 1600x900 -- "$@"; f=(shots/s[0-9]*.png); (( $#f )) && python3 tools/sheet.py shots/a.jpg $C $((1920/C)) $f
