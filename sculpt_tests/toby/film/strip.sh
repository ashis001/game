# strip.sh out.jpg step shot:dur ... ; small frames over time
cd "$(dirname "$0")"; rm -f st/*.jpg; o=$1; st=$2; shift; shift
for x in $@; do T=$(python3 -c "import sys;d=${x##*:};print(','.join(f'{i*$st:.2f}' for i in range(int(d/$st)+1)))"); blender -b -P shots.py -- ${x%%:*} $T 25 16 2>&1 | grep -E "Error|error|line [0-9]"; done
n=$(ls st/*.jpg | wc -l); ffmpeg -v error -y -pattern_type glob -i 'st/*.jpg' -vf "tile=5x$(( (n+4)/5 ))" -frames:v 1 $o
