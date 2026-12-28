# stills.sh "s1:0.5,2 s2:1 ..." out.jpg [pct]
cd "$(dirname "$0")"; rm -f st/*.jpg
for x in $1; do blender -b -P shots.py -- ${x%%:*} ${x##*:} ${3:-50} 24 2>&1 | grep -E "Error|error|line [0-9]" ; done
n=$(ls st/*.jpg | wc -l); ffmpeg -v error -y -pattern_type glob -i 'st/*.jpg' -vf "scale=960:-2,tile=2x$(( (n+1)/2 ))" -frames:v 1 $2
