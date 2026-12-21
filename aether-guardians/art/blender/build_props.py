import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import charlib, props
for n, f in props.PROPS.items():
    charlib.reset(); charlib._MATS.clear()
    f()
