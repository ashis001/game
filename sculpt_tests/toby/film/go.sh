cd "$(dirname "$0")"; f=$1; shift; for s in $@; do blender -b -P $f -- $s full 100 24 2>&1 | grep -E "FRAME|Error|error" | sort -u | tail -9; done; echo DONE $@
