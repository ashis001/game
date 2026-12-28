#!/bin/zsh
# tools/rigview.sh <out folder> <Name,Name> [hands|face] [clip=Idle at=0.5]: close pictures of demons, stacked in <out>/all.jpg
cd "${0:h}/.."; o=$1; w=$2; shift 2; mkdir -p $o; tools/try.sh 40 $o/log --resolution 1280x1280 --audio-driver Dummy res://tools/rigview.tscn -- out=$o who=$w $@ | grep -E "ERR|TIME"; i=(); for n in ${(s:,:)w}; do i+=(-i $o/rv_$n.jpg); done; n=$(( ${#i} / 2 )); if (( n > 1 )); then ffmpeg -v error -y $i -filter_complex vstack=$n $o/all.jpg; else cp $o/rv_$w.jpg $o/all.jpg; fi
