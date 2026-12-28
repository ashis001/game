#!/bin/bash
# compare.sh <picture> <crop x,y,w,h from the match entry> <..._match0_raw.png> <x,y,w,h to look at> <out.png>
# the same window of the drawing and of the model, side by side, four times enlarged, with the same grid (one square = 25 picture pixels)
IFS=, read -r CX CY CW CH <<< "$2"; IFS=, read -r X Y W H <<< "$4"; G="scale=$((W*4)):$((H*4)),drawgrid=w=100:h=100:t=1:c=white@0.3"
ffmpeg -y -v error -i "$1" -i "$3" -filter_complex "[0]crop=$W:$H:$X:$Y,$G[a];[1]scale=$CW:$CH,crop=$W:$H:$((X-CX)):$((Y-CY)),$G[b];[a][b]hstack" "$5" && echo "$5"
