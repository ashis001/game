projection: REQUIRED (character likeness; 4-view turnaround).
camera: orthographic (turnaround sheet) — 4 axis-aligned ortho cameras: front(+Z looks -Z), back, left(+X), right(-X).
  Pixel scale: 502 px/m at 1.78 m figure; front center x=175 (crop), sole y=911. camera_front.json = FOV~1deg proxy for ortho.
de-light: run at strength 0.25 (projection/front_delit.png) for evidence; DECISION: the drawn cel shading IS the target
  anime style, so the isolated views are used as albedo un-delit and the runtime material is unlit (MeshBasic/toon),
  avoiding double shading. Recorded as an intentional deviation.
bake: multi-view projection done in the three.js factory (normal-weighted blend of the 4 views), then baked into UV
  texture in-browser for GLB export (bake_projected_texture.py supports one view only).
