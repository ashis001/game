#!/bin/zsh
# check.sh: import, then automatic players at the same time, one for each part of the level, and a lazy one that must lose.
# check.sh full: one player goes through the whole level without a stop (about 100 s).
cd ${0:A:h}/..; G=/Applications/Godot.app/Contents/MacOS/Godot; mkdir -p shots/fight
$G --headless --path . --import > shots/import.log 2>&1; if grep -q "SCRIPT ERROR" shots/import.log; then grep -E -A1 "SCRIPT ERROR" shots/import.log | head -12; exit 1; fi
run(){ $G --path . --audio-driver Dummy --resolution 1280x720 -- play=$PWD/shots/fight ${=2} > shots/$1.log 2>&1 & local P=$!; for i in {1..${3:-110}}; do sleep 1; kill -0 $P 2>/dev/null || break; grep -q "SCRIPT ERROR" shots/$1.log && { sleep 1; break; }; done; kill $P 2>/dev/null && echo STOPPED $1; }
if [[ $1 == full ]]; then L=(full); run full "" 140 & wait
else L=(f0 f1 f2 lazy); run f0 until=0 & run f1 "fight=1 until=1 fpp" & run f2 "fight=2 storm" & run lazy lazy & wait; fi
for l in $L; do echo "== $l"; grep DONE shots/$l.log; grep -A2 ERROR shots/$l.log | grep -vE "PagedAllocator|still in use|resource.cpp|^--" | sort -u | head -6; done
