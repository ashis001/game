#!/bin/bash
F="--fill 327,304 356,307 334,370 356,371"
python3 parts.py test ../parts.md web_man/parts/parts.json web_man/man.glb ../work/test $F 2>&1 | tail -1 & python3 check_all.py web_man/man.glb 2>&1 | grep -E "FAULT|RESULT|FLOAT|HOLE" & wait
awk -F'|' '{print $2,"|",$4,"|",$5,"|",$6,"|",$7,"|",substr($10,1,90)}' ../work/test/result.md
