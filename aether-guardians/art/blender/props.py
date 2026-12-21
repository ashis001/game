"""Static environment props."""
import math
from charlib import Char

STEEL = (0.55, 0.58, 0.64); DARKM = (0.13, 0.14, 0.17); GLASS = (0.12, 0.25, 0.4); CORE = (0.45, 0.85, 1.0); WHITE = (0.82, 0.85, 0.9)

def spire():
    c = Char("spire"); c.target_tris = 40000
    # stepped base (octagonal tiers)
    for i, (r, h, z) in enumerate(((7.0, 1.2, 0.6), (5.6, 1.4, 1.9), (4.4, 1.6, 3.4))):
        c.cyl("base", r, r * 0.94, h, (0, 0, z), (0, 0, 22.5), DARKM if i % 2 == 0 else STEEL, seg=8, subd=0, smooth=False)
        c.cyl("base", r * 0.95, r * 0.95, 0.12, (0, 0, z + h * 0.5 + 0.02), (0, 0, 22.5), CORE, mat="glow", seg=8, subd=0, smooth=False)
    # buttresses
    for i in range(4):
        a = math.radians(45 + 90 * i)
        x, y = math.cos(a), math.sin(a)
        c.box("base", (1.0, 3.6, 9.0), (x * 3.4, y * 3.4, 7.5), (14 * -y, 14 * x, math.degrees(a) - 90), STEEL, bevel=0.15, subd=1, taper=(0.4, 0.5, 1, 1))
        c.box("base", (0.25, 0.3, 7.0), (x * 3.95, y * 3.95, 7.3), (14 * -y, 14 * x, math.degrees(a) - 90), CORE, mat="glow", bevel=0.05, subd=0)
    # main shaft: tapered hex column with glass panels
    c.cyl("tower", 2.6, 1.5, 16.0, (0, 0, 12.0), (0, 0, 0), DARKM, seg=6, subd=0, smooth=False)
    for i in range(6):
        a = math.radians(30 + 60 * i)
        c.box("tower", (1.8, 0.12, 13.0), (math.cos(a) * 2.0, math.sin(a) * 2.0, 11.5), (-5 * 0, 0, math.degrees(a) + 90), GLASS, bevel=0.05, subd=0,
              taper=(0.62, 1, 1, 1))
        c.box("tower", (0.12, 0.2, 14.5), (math.cos(a + 0.52) * 2.15, math.sin(a + 0.52) * 2.15, 12.0), (0, 0, math.degrees(a)), STEEL, bevel=0.03, subd=0)
    # core chamber: glowing sphere in a cage
    c.ball("core", 1.7, (0, 0, 21.5), (1, 1, 1.15), color=CORE, mat="glow", seg=32, rings=20, subd=0)
    for i in range(8):
        a = math.radians(45 * i)
        c.box("tower", (0.22, 0.22, 4.6), (math.cos(a) * 2.0, math.sin(a) * 2.0, 21.5), (0, 0, math.degrees(a)), STEEL, bevel=0.06, subd=1)
    c.cyl("tower", 2.3, 1.3, 0.6, (0, 0, 19.0), (0, 0, 0), STEEL, seg=24)
    c.cyl("tower", 1.3, 2.3, 0.6, (0, 0, 24.0), (0, 0, 0), STEEL, seg=24)
    # crown spike
    c.cyl("tower", 1.1, 0.08, 7.0, (0, 0, 27.8), (0, 0, 0), DARKM, seg=6, subd=0, smooth=False)
    for i in range(3):
        a = math.radians(120 * i)
        c.box("tower", (0.15, 1.2, 5.0), (math.cos(a) * 0.9, math.sin(a) * 0.9, 27.0), (0, 10, math.degrees(a)), STEEL, bevel=0.04, subd=0, taper=(0.2, 0.3, 1, 1))
    c.ball("tower", 0.35, (0, 0, 31.4), color=CORE, mat="glow", seg=16, rings=10, subd=0)
    # energy conduits running up the shaft (animated by shader in game)
    for i in range(3):
        a = math.radians(120 * i)
        c.box("conduit", (0.28, 0.28, 15.0), (math.cos(a) * 2.45, math.sin(a) * 2.45, 11.0), (0, 0, math.degrees(a)), CORE, mat="glow", bevel=0.05, subd=0)
    # rotating rings (separate objects)
    c.ring("ring1", 4.2, 0.18, (0, 0, 21.5), (0, 0, 0), STEEL, seg=64, sseg=10)
    for i in range(12):
        a = math.radians(30 * i)
        c.box("ring1", (0.5, 0.3, 0.4), (math.cos(a) * 4.2, math.sin(a) * 4.2, 21.5), (0, 0, math.degrees(a)), CORE, mat="glow", bevel=0.05, subd=0)
    c.ring("ring2", 5.4, 0.12, (0, 0, 21.5), (0, 0, 0), WHITE, seg=72, sseg=8)
    for i in range(6):
        a = math.radians(60 * i)
        c.box("ring2", (0.7, 0.2, 0.25), (math.cos(a) * 5.4, math.sin(a) * 5.4, 21.5), (0, 0, math.degrees(a) + 90), STEEL, bevel=0.04, subd=0)
    c.ring("ring3", 3.0, 0.1, (0, 0, 14.0), (0, 0, 0), CORE, mat="glow", seg=48, sseg=8)
    c.build_static(OUT + "spire.glb")

def car():
    c = Char("car"); c.target_tris = 3000
    BODY = (0.55, 0.12, 0.1); BURNT = (0.08, 0.075, 0.07)
    c.box("car", (1.9, 4.2, 0.7), (0, 0, 0.65), (0, 0, 0), BODY, bevel=0.15, subd=1, taper=(1, 1, 1, 1))
    c.box("car", (1.7, 2.2, 0.6), (0, 0.2, 1.25), (0, 0, 0), GLASS, bevel=0.12, subd=1, taper=(0.85, 0.8, 1, 1))
    c.box("car", (1.0, 1.4, 0.04), (0.2, -0.6, 1.02), (0, 0, 20), BURNT, bevel=0.02, subd=0)
    for x in (1, -1):
        for y in (1.35, -1.35):
            c.cyl("car", 0.38, 0.38, 0.28, (0.92 * x, y, 0.38), (0, 90, 0), BURNT, seg=14, subd=0)
    c.box("car", (1.6, 0.06, 0.12), (0, -2.1, 0.6), (0, 0, 0), (1, 0.8, 0.5), mat="glow", bevel=0.02, subd=0)
    c.build_static(OUT + "car.glb")

def barrier():
    c = Char("barrier"); c.target_tris = 1500
    c.box("barrier", (3.0, 0.6, 1.0), (0, 0, 0.5), (0, 0, 0), (0.62, 0.62, 0.6), bevel=0.06, subd=1, taper=(0.6, 1, 1, 1))
    for i in range(3):
        c.box("barrier", (0.5, 0.62, 0.15), (-1.0 + i * 1.0, 0, 0.75), (0, 0, 0), (0.85, 0.55, 0.1), bevel=0.02, subd=0)
    c.build_static(OUT + "barrier.glb")

def lamp():
    c = Char("lamp"); c.target_tris = 1200
    c.cyl("lamp", 0.12, 0.08, 6.0, (0, 0, 3.0), (0, 0, 0), DARKM, seg=10, subd=0)
    c.box("lamp", (0.15, 1.6, 0.15), (0, -0.7, 6.0), (0, 0, 0), DARKM, bevel=0.03, subd=0)
    c.box("lamp", (0.4, 0.7, 0.12), (0, -1.4, 5.9), (0, 0, 0), STEEL, bevel=0.04, subd=1)
    c.box("lamp", (0.3, 0.6, 0.03), (0, -1.4, 5.83), (0, 0, 0), (0.6, 0.95, 1.0), mat="glow", bevel=0.01, subd=0)
    c.build_static(OUT + "lamp.glb")

def portal():
    c = Char("portal"); c.target_tris = 8000
    c.ring("frame", 4.0, 0.45, (0, 0, 4.6), (90, 0, 0), DARKM, seg=48, sseg=12)
    for i in range(8):
        a = math.radians(45 * i)
        c.box("frame", (0.6, 1.2, 1.4), (math.cos(a) * 4.2, 0, 4.6 + math.sin(a) * 4.2), (0, -math.degrees(a), 0), STEEL, bevel=0.08, subd=1)
        c.box("frame", (0.2, 1.25, 0.6), (math.cos(a) * 4.7, 0, 4.6 + math.sin(a) * 4.7), (0, -math.degrees(a), 0), WHITE, mat="glow", bevel=0.03, subd=0)
    for x in (1, -1):
        c.box("frame", (1.6, 2.4, 1.2), (3.6 * x, 0, 0.6), (0, 0, 0), DARKM, bevel=0.1, subd=1)
    c.build_static(OUT + "portal.glb")

import os
OUT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "assets", "props")) + "/"
os.makedirs(OUT, exist_ok=True)
PROPS = {"spire": spire, "car": car, "barrier": barrier, "lamp": lamp, "portal": portal}
