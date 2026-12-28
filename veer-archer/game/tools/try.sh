#!/bin/zsh
# tools/try.sh <seconds> <log> <godot arguments...>: runs the game and stops it when the time is over. Prints each error once.
cd "${0:h}/.."; T=$1; L=$2; shift 2; /Applications/Godot.app/Contents/MacOS/Godot --path . "$@" > $L 2>&1 & p=$!; n=0
while kill -0 $p 2>/dev/null && (( n < T * 4 )); do sleep .25; n=$((n+1)); done; kill -0 $p 2>/dev/null && { echo "TIME OVER"; kill $p; }
grep -vE "^\s*$|leaked|cleanup|still in use|clear \(core" $L | cut -c1-240 | awk '!s[$0]++' | head -${LINES_:-45}
