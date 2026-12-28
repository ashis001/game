#!/bin/bash
# z.sh W:H:X:Y scale out
ffmpeg -y -v error -i /Users/nitishpradhan/Desktop/game/sculpt_tests/cozy_alien_forager/reference/sheet.png -vf "crop=$1,scale=$2*iw:-1:flags=lanczos" $3
