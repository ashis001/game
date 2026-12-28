#!/bin/bash
# gpu.sh <command...>: waits for one of two picture slots, then runs the command. Every render and every bake goes through this:
# three at once run out of graphics memory and leave black or missing pictures without an error.
Q="${KIT_GPU_DIR:-/private/tmp/claude-501/s/879438041728/scratchpad/gpu}"; mkdir -p "$Q"
while :; do
  for n in 1 2; do
    d="$Q/slot$n"
    if mkdir "$d" 2>/dev/null; then echo $$ > "$d/pid"; trap 'rm -f "$d/pid"; rmdir "$d"' EXIT; "$@"; exit $?; fi
    p=$(cat "$d/pid" 2>/dev/null); if [ -n "$p" ] && ! kill -0 "$p" 2>/dev/null; then rm -f "$d/pid"; rmdir "$d" 2>/dev/null; fi
  done
  sleep 1
done
