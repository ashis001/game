#!/bin/bash
# last.sh ROUND: final build of the character and the group, exports, checks
S="$(cd "$(dirname "$0")/.." && pwd)"; cd $S/src; mkdir -p ../work/r$1
./make.sh adventurer.mjs adventurer final 2>&1 | grep -i -E 'hole|flat|error|size|miss'; cp out_adventurer/final_*.png ../work/r$1/; ../work/cmp.sh final >/dev/null
python3 trace.py score out_adventurer/parts_final --tol 75 --cut $(cat ../work/cuts.txt) | grep -E 'match|widest|wider'
Blender -b out_adventurer/adventurer.blend --python ../work/under.py -- $S/work 2>&1 | grep -i error
Blender -b out_adventurer/adventurer.blend --python-expr "import bpy;o=bpy.data.objects.get('Backdrop');o and bpy.data.objects.remove(o);print('OBJ',len([x for x in bpy.data.objects if x.type=='MESH']),'materials',len(bpy.data.materials),'missing',[i.name for i in bpy.data.images if i.source=='FILE' and not i.has_data]);bpy.ops.export_scene.gltf(filepath='$S/models/adventurer_full.glb',export_yup=True)" 2>&1 | grep -E 'Error|OBJ'
bash web.sh adventurer.mjs adventurer 1 --max 99500 --keep Head:3,Scarf:3,Embroidery:3,Hair:2 2>&1 | grep triangles; cp web_adventurer/adventurer.glb ../models/
python3 check_all.py ../models/adventurer_full.glb --max 3000000 --person > ../work/chk_full.txt; python3 check_all.py ../models/adventurer.glb --max 100000 --person > ../work/chk.txt; grep -E 'FAULT|RESULT' ../work/chk_full.txt ../work/chk.txt
./make.sh group.mjs group final 2>&1 | grep -i -E 'hole|error|size|miss'
cd ../work; ffmpeg -v error -y -i under_soles.png -i under_up_the_poncho.png -i under_hat_underside.png -filter_complex hstack=3,scale=1800:-1 under.png; bash m.sh final a poncho_front knees sleeve
