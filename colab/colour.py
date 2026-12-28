# Colour a saved shape: python colour.py shape.glb picture_with_alpha.png resolution
import sys, io, time, shutil, threading, subprocess
from pathlib import Path
sys.path.insert(0, "/content/modly/api"); sys.path.insert(0, "/content/trellis2")
from PIL import Image
from generator import Trellis2GGUFGenerator

def watch():                      # print free memory, so a crash shows what ran out
    while True:
        ram = [int(l.split()[1]) for l in open("/proc/meminfo") if l.startswith("MemAvailable")][0] / 1e6
        gpu = subprocess.check_output(["nvidia-smi", "--query-gpu=memory.used", "--format=csv,noheader"]).decode().strip()
        print(f"   mem free {ram:.1f} GB | gpu {gpu}", flush=True)
        time.sleep(10)
threading.Thread(target=watch, daemon=True).start()

def preprocess(self, image_bytes, fg_ratio, force_cpu=False):   # picture is already cut out: no rembg
    im = Image.open(io.BytesIO(image_bytes)).convert("RGBA")
    bg = Image.new("RGBA", im.size, (255, 255, 255, 255)); bg.paste(im, mask=im.split()[3])
    return self._resize_foreground(bg.convert("RGB"), fg_ratio)
Trellis2GGUFGenerator._preprocess = preprocess

mesh, pic, res = sys.argv[1], sys.argv[2], int(sys.argv[3])
work = Path("/content/outputs"); work.mkdir(exist_ok=True)
gen = Trellis2GGUFGenerator(Path("/content/models/trellis2/refine"), work); gen.load()
out = gen.generate(Path(pic).read_bytes(), {"mesh_path": mesh, "texture_resolution": res, "texture_size": 2048},
                   lambda p, m: print(f"[{p:3d}%] {m}", flush=True))
shutil.copy(out, f"/content/coloured_{res}.glb")
print("COLOUR_DONE", f"/content/coloured_{res}.glb", flush=True)
