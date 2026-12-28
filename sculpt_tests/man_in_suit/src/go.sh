#!/bin/bash
export THREE="/Users/nitishpradhan/Desktop/game/tiny-frontline/vendor"; ./web.sh $1.mjs $1 $2 2>&1 | grep -iE "rror|HOLE|FLAT|triangles|not "; shift; shift; python3 look.py "$@"
