#!/bin/zsh
# tools/camps.sh: the test player frees camps 1, 2, 3 and 4 at the same time, without a window
cd "${0:h}/.."; for f in 0 1 2 3; do (tools/try.sh ${1:-80} shots/f$f.log --headless --fixed-fps 60 --audio-driver Dummy res://level2.tscn -- play=$PWD/shots/jungle nopics camps=1 secs=150 freed=$f > shots/f$f.txt) & done; wait; for f in 0 1 2 3; do echo "== camp $((f+1))"; tail -n +2 shots/f$f.txt | grep -v "^SLOW" | head -20; done
