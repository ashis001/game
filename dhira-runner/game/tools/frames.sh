#!/bin/zsh
# tools/frames.sh <film> <out.jpg> <columns> <width> <start> <step> <count>: pictures out of a film on one sheet
S=/private/tmp/claude-501/s/770070771926/scratchpad; mkdir -p $S/fr; d=$S/fr/$RANDOM; mkdir $d; for i in {0..$(( $7 - 1 ))}; do ffmpeg -v error -ss $(( $5 + $6 * i )) -i $1 -frames:v 1 $d/$(printf %03d $i).png < /dev/null; done; python3 "${0:h}/sheet.py" $2 $3 $4 $d/*.png
