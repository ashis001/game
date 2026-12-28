#!/bin/bash
# turntable.sh <session name> <out folder>: 10 second video of the model that make.sh loaded (about 2 minutes, run it in the background)
export PATH="$HOME/.local/bin:$PATH"; N=$1; O="$(cd "$2" && pwd)"; mkdir -p "$O/tt"; rm -f "${O:?}/tt"/f_*.png
W=$(node -e 'const p=JSON.parse(require("fs").readFileSync(process.argv[1])),r=2*Math.max(-p.lo[0],p.hi[0],-p.lo[1],p.hi[1]);console.log(2*Math.round(480*Math.min(1.15,Math.max(.62,r/(p.hi[2]-p.lo[2])))))' "$O/parts_final/parts.json")
for i in $(seq 101 160); do ba --session "$N" render.frame --path "$O/tt/f_$i.png" --frame $i --width $W --height 960 --samples 14 --attach none >/dev/null || { echo "frame $i failed"; exit 1; }; done
ffmpeg -y -v error -stream_loop 1 -framerate 12 -start_number 101 -i "$O/tt/f_%d.png" -c:v libx264 -crf 18 -pix_fmt yuv420p -movflags +faststart "$O/turntable.mp4" && ls -la "$O/turntable.mp4"
