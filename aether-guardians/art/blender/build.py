"""blender -b -P art/blender/build.py -- <name|all> [--render DIR]"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import importlib, charlib, anims, heroes
for m in (charlib, anims, heroes):
    importlib.reload(m)
try:
    import enemies
    importlib.reload(enemies)
    ALL = dict(heroes.HEROES, **enemies.ENEMIES)
except ImportError:
    ALL = dict(heroes.HEROES)

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
names = argv[0].split(",") if argv else ["all"]
render_dir = argv[argv.index("--render") + 1] if "--render" in argv else None
if names == ["all"]:
    names = list(ALL.keys())
root = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
out_dir = os.path.join(root, "assets", "characters")
os.makedirs(out_dir, exist_ok=True)
for n in names:
    charlib.reset()
    charlib._MATS.clear()
    c = ALL[n]()
    arm, body = c.build(os.path.join(out_dir, n + ".glb"))
    if "--portrait" in argv and n in heroes.HEROES:
        pd = os.path.join(root, "assets", "portraits"); os.makedirs(pd, exist_ok=True)
        charlib.render_portrait(arm, body, os.path.join(pd, n + ".png"), h=2.2 if n == "skyblade" else 1.55)
    if render_dir:
        os.makedirs(render_dir, exist_ok=True)
        shots = (("idle", 1),) if "--quick" in argv else (("idle", 1),) + tuple((x, y) for x, y in [("attack", 13), ("ultimate", 40)] if x in c.anims)
        for a, f in shots:
            charlib.render_sheet(arm, body, os.path.join(render_dir, "%s_%s.png" % (n, a)), a, f)
