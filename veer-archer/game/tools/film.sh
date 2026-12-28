#!/bin/zsh
# tools/film.sh <out.avi> <game arguments...>: records in 1920x1080. Movies ignore --resolution, so a temporary override.cfg sets the size.
cd "${0:h}/.."; o=$1; shift; printf '[display]\nwindow/size/viewport_width=1920\nwindow/size/viewport_height=1080\nwindow/stretch/scale=1.5\n' > override.cfg
trap 'mv -f override.cfg shots/override_used.cfg' EXIT INT TERM
LINES_=2000 tools/try.sh ${LIMIT:-580} shots/film.log --audio-driver Dummy --fixed-fps 30 --write-movie $o "$@" | grep -E "ERR|BOW|EYE|DONE|OVER|FILM"
