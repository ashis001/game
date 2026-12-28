#!/bin/bash
# turntable.sh <build root>: 360 degree video of the model loaded in the session
export PATH="$HOME/.local/bin:$PATH"; W=$1; mkdir -p $W/tt; rm -f $W/tt/f_*.png
for i in $(seq 101 160); do ba --session dhira render.frame --path $W/tt/f_$i.png --frame $i --view '{"location":[0,-5.6,1.05],"target":[0,0,0.77],"lens":92}' --width 720 --height 960 --samples 14 --attach none >/dev/null || echo "fail $i"; done
ffmpeg -y -v error -stream_loop 1 -framerate 12 -start_number 101 -i $W/tt/f_%d.png -c:v libx264 -crf 18 -pix_fmt yuv420p -movflags +faststart "$(dirname "$0")/../renders/Dhira_turntable.mp4"
