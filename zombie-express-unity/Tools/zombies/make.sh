#!/bin/bash
# Tools/zombies/make.sh <folder with the unpacked MakeHuman packs> [Zombie names...]     (about 4 minutes for all eight)
set -e; cd "$(dirname "$0")/../.."; PACKS="$(cd "$1" && pwd)"; shift
B="${BLENDER:-/Applications/Blender.app/Contents/MacOS/Blender}"; M="$PWD/Assets/ZombieExpress/Resources/Models"; T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
[ $# -gt 0 ] || set -- ZombieWorker ZombieOld ZombieWoman ZombieRunner ZombieBrute ZombieSpitter ZombieExploder ZombieScreamer
"$B" -b --python-exit-code 1 -P Tools/zombies/clips.py -- "$M" "$T/clips.npz" > "$T/clips.log" 2>&1 || { tail -5 "$T/clips.log"; exit 1; }
export B M T PACKS
printf '%s\n' "$@" | xargs -P 2 -I{} bash -c '"$B" -b --python-exit-code 1 -P Tools/zombies/make.py -- {} "$PACKS" "$T/clips.npz" "$M" > "$T/{}.log" 2>&1 && grep "^Z" "$T/{}.log" || { echo "FAILED {}"; tail -5 "$T/{}.log"; exit 1; }'
