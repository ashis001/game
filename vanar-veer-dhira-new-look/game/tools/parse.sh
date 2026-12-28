#!/bin/zsh
# tools/parse.sh: reads every script and prints each mistake once (run after adding a class)
cd "${0:h}/.."; /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --import 2>&1 | grep -A1 "SCRIPT ERROR" | grep -v "^--" | paste - - | grep -v "depended" | cut -c1-220 | sort -u | head -12
