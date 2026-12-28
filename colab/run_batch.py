# Make shapes, then colour them. Run with the venv Python:
#   /content/trellis2/venv/bin/python /content/run_batch.py
# Shape jobs: name -> picture. Colour jobs: (output name, shape name, picture).
import sys, time, shutil, gc
from pathlib import Path
sys.path.insert(0, "/content/modly/api"); sys.path.insert(0, "/content/trellis2")
from generator import Trellis2GGUFGenerator
import trimesh

C = Path("/content")
SHAPES = {"adventurer": C/"adventurer_front.png", "toby": C/"toby_front.png"}
COLOURS = [("adventurer", "adventurer", C/"adventurer_front.png"),
           ("toby", "toby", C/"toby_front.png"),
           ("toby_red_outfit", "toby", C/"toby_red_outfit.png")]
GAME_FACES = 60000
OUT = C/"final"; OUT.mkdir(exist_ok=True)
work = C/"outputs"; work.mkdir(exist_ok=True)
prog = lambda p, m: print(f"   [{p:3d}%] {m}", flush=True)
t0 = time.time()
stamp = lambda: f"{time.time()-t0:5.0f}s"

need = [n for n in SHAPES if not (OUT/f"{n}_shape_full.glb").exists()]
if need:
    gen = Trellis2GGUFGenerator(C/"models/trellis2/generate", work); gen.load()
    for n in need:
        print(stamp(), "SHAPE", n, flush=True)
        p = gen.generate(SHAPES[n].read_bytes(), {"gguf_quant": "Q5_K_M", "pipeline_type": "1024_cascade", "remesh_resolution": 768}, prog)
        shutil.copy(p, OUT/f"{n}_shape_full.glb")
    gen.unload(); del gen; gc.collect()

for n in SHAPES:
    g = OUT/f"{n}_shape_game.glb"
    if not g.exists():
        m = trimesh.load(OUT/f"{n}_shape_full.glb", force="mesh")
        s = m.simplify_quadric_decimation(face_count=GAME_FACES)
        s.export(g); print(stamp(), "DECIMATED", n, len(m.faces), "->", len(s.faces), flush=True)

ref = Trellis2GGUFGenerator(C/"models/trellis2/refine", work); ref.load()
for out, shape, img in COLOURS:
    print(stamp(), "COLOUR", out, flush=True)
    p = ref.generate(img.read_bytes(), {"mesh_path": str(OUT/f"{shape}_shape_game.glb"), "texture_resolution": 1024, "texture_size": 2048}, prog)
    shutil.copy(p, OUT/f"{out}_coloured.glb")
print(stamp(), "ALL_DONE", sorted(x.name for x in OUT.iterdir()), flush=True)
