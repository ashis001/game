#!/bin/bash
# b.sh [coarseness]: build, pictures, comparison
export THREE=/Users/nitishpradhan/Desktop/game/tiny-frontline/vendor; cd /Users/nitishpradhan/Desktop/game/sculpt_tests/cozy_alien_forager/src
node --check forager.mjs || exit 1
HEIGHT=1650 ./web.sh forager.mjs forager ${1:-1.5} 2>&1 | grep -E "HOLE|FLAT|rror|triang|BACK|cannot|surfaces"
python3 ../work/cmp.py ../work/c.png --shoot
