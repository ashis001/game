#!/bin/zsh
# poses.sh: pictures of the pole jump, the leap and a jump on the spot, 0.05 s apart -> shots/poses.png
cd ${0:A:h}/..; G=/Applications/Godot.app/Contents/MacOS/Godot; mkdir -p shots/poses
$G --path . --audio-driver Dummy --resolution 1280x720 --fixed-fps 60 -- poses=$PWD/shots/poses $1 > shots/poses.log 2>&1 & P=$!; for i in {1..45}; do sleep 1; kill -0 $P 2>/dev/null || break; grep -q "SCRIPT ERROR" shots/poses.log && { sleep 1; break; }; done; kill $P 2>/dev/null && echo STOPPED
if grep -q "SCRIPT ERROR" shots/poses.log; then grep -A3 "SCRIPT ERROR" shots/poses.log | head -8; exit 1; fi; python3 tools/sheet_poses.py
