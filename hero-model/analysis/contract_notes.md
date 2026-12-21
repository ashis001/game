Read reconstruction.md + likeness_maximization.md.
Route decision: projection-first. The sheet supplies 4 near-orthographic views (front/left/right/back),
so unseen regions are OBSERVED, not inferred. Plan: procedural parametric body+garment shells sized from
the 4 silhouettes (head-units measured), then multi-view orthographic projection of the isolated views
(front/back/left/right, blended by normal) baked into UVs. Cel shading in the drawing is the target style,
so de-lighting is partial (flatten baked shadow bands only where they would double-shade); final material
is unlit/toon-ramped to keep the anime look in Godot.
