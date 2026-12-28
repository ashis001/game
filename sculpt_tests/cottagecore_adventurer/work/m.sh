#!/bin/bash
# m.sh MODE out a b c : close-ups side by side
O=$(dirname $0); M=$1; o=$2; shift 2; I=""; for i in $@; do I="$I -i $O/../src/out_adventurer/${M}_$i.png"; done; ffmpeg -y -v error $I -filter_complex "hstack=$#" $O/$o.png
