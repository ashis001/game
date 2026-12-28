#!/bin/zsh
# tools/tour.sh: pictures of level 2, put together on one sheet (shots/jungle/sheet.jpg)
cd "${0:h}/.."; tools/try.sh 110 shots/j1.log --resolution 1280x720 --audio-driver Dummy res://level2.tscn -- shots=$PWD/shots/jungle; cd shots/jungle
ffmpeg -v error -y -i start.png -i trail.png -i camp.png -i treasure.png -i pool.png -i above.png -filter_complex "[0][1]hstack[a];[2][3]hstack[b];[4][5]hstack[c];[a][b][c]vstack=inputs=3,scale=1920:-1" -frames:v 1 sheet.jpg
