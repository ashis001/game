"""
Derives the grey, weathered texture variants the reference look needs from the Poly Haven CC0 sources
(the originals are strongly orange or brown, while the reference reads as gunmetal and grey concrete).
A material tint can only darken or shift hue; it cannot desaturate, so the variants are baked here.

  out name            source                      what changes
  metal_grey          metal_plate_02              70% desaturated, cooled: gunmetal locomotive / car steel
  corrugated_grey     rusty_corrugated_iron       65% desaturated, rust kept in the darks: canopies and roofs
  concrete_grey       concrete_floor_damaged_01   85% desaturated, lifted to a mid grey: platforms and apron
  ballast             gravel_stones               slightly warmed and lifted: track ballast

Each variant gets an _albedo.jpg and a copy of the source _normal.jpg (and _rough.jpg where present).
Usage: python3 Tools/derive_textures.py   (writes to SourceTextures/, then syncs the runtime subset into Resources/Textures/)
"""
import os, shutil
import numpy as np
from PIL import Image

_ZE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "Assets", "ZombieExpress")
T = os.path.join(_ZE, "SourceTextures")                 # full texture library, read by the tools (not shipped)
RUNTIME = os.path.join(_ZE, "Resources", "Textures")    # the subset the game loads by name at runtime
RUNTIME_SET = ("grass_ground", "forest_ground_04", "ballast", "concrete_grey", "rust", "wood")

VARIANTS = {
    # name: (source, desaturate 0..1, target mean luminance 0..1 or None, rgb multiplier, keep rust in darks 0..1)
    "metal_grey": ("metal_plate_02", 0.7, 0.36, (0.97, 1.0, 1.04), 0.0),
    "corrugated_grey": ("rusty_corrugated_iron", 0.9, 0.34, (1.0, 1.0, 1.03), 0.12),
    "concrete_grey": ("concrete_floor_damaged_01", 0.85, 0.46, (1.0, 1.0, 0.98), 0.0),
    "brick_worn": ("red_brick_03", 0.35, 0.36, (1.0, 0.97, 0.95), 0.0),
    "plaster_worn": ("plastered_stone_wall", 0.3, 0.42, (1.0, 1.0, 1.0), 0.0),
    "rust_brown": ("rust_coarse_01", 0.45, 0.3, (1.02, 1.0, 0.96), 0.0),
    "ballast": ("gravel_stones", 0.1, 0.42, (1.05, 1.0, 0.92), 0.0),
}


def srgb_to_lin(c): return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def lin_to_srgb(c): return np.where(c <= 0.0031308, c * 12.92, 1.055 * np.power(np.clip(c, 0, None), 1 / 2.4) - 0.055)


def derive(name, src, desat, mean, mult, rust_keep):
    img = np.asarray(Image.open(os.path.join(T, src + "_albedo.jpg")).convert("RGB"), dtype=np.float64) / 255.0
    lin = srgb_to_lin(img)
    lum = (lin @ np.array([0.2126, 0.7152, 0.0722]))[..., None]
    amount = np.full_like(lum, desat)
    if rust_keep > 0:   # keep saturation where the surface is dark and warm (rust streaks), grey the bare metal
        warm = np.clip((lin[..., 0:1] - lin[..., 2:3]) * 4.0, 0, 1)
        dark = np.clip(1.0 - lum * 3.0, 0, 1)
        amount = amount * (1 - rust_keep * warm * dark)
    out = lin * (1 - amount) + lum * amount
    out = out * np.array(mult)
    if mean is not None:
        cur = float((out @ np.array([0.2126, 0.7152, 0.0722])).mean())
        out = out * (srgb_to_lin(np.array(mean)) / max(cur, 1e-4))
    res = (np.clip(lin_to_srgb(np.clip(out, 0, 1)), 0, 1) * 255 + 0.5).astype(np.uint8)
    Image.fromarray(res, "RGB").save(os.path.join(T, name + "_albedo.jpg"), quality=90)
    for kind in ("normal", "rough"):
        s = os.path.join(T, f"{src}_{kind}.jpg")
        if os.path.exists(s): shutil.copyfile(s, os.path.join(T, f"{name}_{kind}.jpg"))
    print(name, "from", src, "mean rgb", tuple(int(v) for v in res.reshape(-1, 3).mean(0)))


def sync_runtime():
    """Copy the textures the game loads at runtime (terrain layers, Art.Pbr) into Resources/Textures."""
    os.makedirs(RUNTIME, exist_ok=True)
    for name in RUNTIME_SET:
        for kind in ("albedo", "normal"):
            src = os.path.join(T, f"{name}_{kind}.jpg")
            if os.path.exists(src): shutil.copyfile(src, os.path.join(RUNTIME, f"{name}_{kind}.jpg"))
    print("runtime textures synced:", ", ".join(RUNTIME_SET))


if __name__ == "__main__":
    for k, v in VARIANTS.items(): derive(k, *v)
    sync_runtime()
