#!/bin/bash
cd /Users/nitishpradhan/Desktop/game/sculpt_tests/cozy_alien_forager/src; J=web_forager/parts/parts.json;G=${1:-web_forager/forager.glb}
python3 parts.py test ../parts.md $J $G ../work/pt --tol 40 >../work/pt.txt 2>&1 &
python3 close.py ../parts.md $J $G ../work/cl ${@:2} >../work/cl.txt 2>&1 &
wait; tail -3 ../work/pt.txt; tail -3 ../work/cl.txt
