#!/bin/zsh
# tools/eye.sh: plays camps 1 to 4 in FPP without a window and tells how near enemies come to the camera
cd "${0:h}/.."; for f in 0 1 2 3; do (tools/try.sh ${1:-80} shots/e$f.log --headless --fixed-fps 60 --audio-driver Dummy res://level2.tscn -- play=$PWD/shots/jungle nopics camps=1 secs=150 fpp freed=$f > shots/e$f.txt) & done; wait; for f in 0 1 2 3; do echo "== camp $((f+1))"; grep -E "ERR|EYE|DONE|JUNGLE|OVER" shots/e$f.txt; done
