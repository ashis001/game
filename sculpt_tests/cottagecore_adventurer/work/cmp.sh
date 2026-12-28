#!/bin/bash
# cmp.sh MODE : all sheet-beside-model windows of the brief, into work/cmp_*.png
W="$(cd "$(dirname "$0")" && pwd)"; S=$W/../src; R=$W/../reference; M=${1:-light}; O=$S/out_adventurer
F(){ $S/compare.sh $R/sheet.png 143,128,306,427 $O/${M}_match0_raw.png $2 $W/cmp_$1.png; }
D(){ $S/compare.sh $R/sheet_mirrored.png 564,128,206,427 $O/${M}_match1_raw.png $2 $W/cmp_$1.png; }
B(){ $S/compare.sh $R/sheet.png 893,128,306,427 $O/${M}_match2_raw.png $2 $W/cmp_$1.png; }
F face 236,176,120,100; F hat 200,130,194,110; F scarf 232,246,130,122; F poncho 180,280,236,170; F hand_r 143,330,90,80; F hand_l 360,330,88,80; F bag 325,360,85,90; F legs 226,400,140,100; F boots 226,490,140,60
D side_head 566,130,200,150; D side_mid 590,270,160,175; D side_low 610,430,110,118
B back_top 950,130,196,160; B back_mid 893,270,306,185; B back_low 976,430,146,118
