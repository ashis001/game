#!/bin/bash
# One-step TRELLIS.2 GGUF install for Colab (about 5-10 min). Run: !bash /content/setup.sh
cd /content
[ -d modly ] || git clone -q --depth 1 https://github.com/lightningpixel/modly.git modly
[ -d trellis2 ] || git clone -q --depth 1 https://github.com/lightningpixel/modly-trellis2-gguf-extension.git trellis2
pip -q install uv
# Colab's Python is too new for the GPU wheels (cp310-cp312), so use a Python 3.12 venv
[ -x trellis2/venv/bin/pip ] || uv venv -q --python 3.12 --seed trellis2/venv
SM=$(nvidia-smi --query-gpu=compute_cap --format=csv,noheader | head -1 | tr -d .)
echo "GPU sm=$SM"
trellis2/venv/bin/python trellis2/setup.py python3 /content/trellis2 $SM 126 2>&1 | grep -E '\[setup\]|ERROR'
trellis2/venv/bin/pip -q install fast-simplification
echo SETUP_FINISHED
