#!/bin/zsh
# tools/clips.sh <out folder> <Name> <Clip,Clip> [n=10] [side]: strips of movements -> <out>/clips_<Name>.jpg
cd "${0:h}/.."; mkdir -p $1; tools/try.sh 40 $1/log_$2 --resolution 720x720 --audio-driver Dummy res://tools/clips.tscn -- "$@" | grep -E "ERR|TIME"
