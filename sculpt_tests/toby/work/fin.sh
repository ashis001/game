cd /Users/nitishpradhan/Desktop/game/sculpt_tests/toby/src
(./make.sh toby.mjs toby2 final > ../work/final.log 2>&1; grep -iE 'error|size' ../work/final.log) &
THREE=/Users/nitishpradhan/Desktop/game/tiny-frontline/vendor ./web.sh toby.mjs toby2 1.5 --max 180000 --keep Head:3,Eyes:12 2>&1 | grep -iE 'triang|error'; wait
python3 check_all.py web_toby2/toby2.glb --person --max 190000 | sed '/^LOOK/q' | grep -v '^ok'
for f in ../work/parts_old/*.p; do b=$(basename $f); cmp -s $f out_toby2/parts_final/$b || echo "changed: $b"; done
cd ..; O=src/out_toby2
ffmpeg -v error -y -i work/s_face.png -i before_hair/face.png -i $O/final_face.png -filter_complex "[0]scale=850:850[a];[1]scale=850:850[b];[2]scale=850:850[c];[a][b][c]hstack=3" final/hair_sheet_before_after.png
ffmpeg -v error -y -i work/s_side.png -i $O/final_face_side.png -i $O/final_face_3q.png -i $O/final_hair_back.png -filter_complex "[0]scale=850:850[a];[1]scale=850:850[b];[2]scale=850:850[c];[3]scale=850:850[d];[a][b][c][d]hstack=4" final/hair_other_sides.png
