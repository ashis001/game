W=work; c(){ ffmpeg -v error -y -i toby_sheet.png -vf "crop=$1,scale=iw*${2}:ih*${2}:flags=lanczos" $W/$3.png; }
c 160:170:95:135 5 s_face & c 160:170:515:135 5 s_side & c 160:170:325:135 5 s_34 & c 130:140:943:580 5 s_hair & c 230:240:60:280 4 s_body & c 150:240:515:280 4 s_bodyside & c 170:90:90:625 6 s_shoes & c 140:90:535:625 6 s_shoeside & c 130:90:1070:600 6 s_shoes2 & wait
ffmpeg -v error -y -i $W/s_face.png -i $W/s_side.png -i $W/s_34.png -filter_complex hstack=3 $W/S1.png
ffmpeg -v error -y -i $W/s_body.png -i $W/s_bodyside.png -filter_complex hstack=2 $W/S2.png
ffmpeg -v error -y -i $W/s_shoes.png -i $W/s_shoeside.png -i $W/s_shoes2.png -filter_complex hstack=3 $W/S3.png
