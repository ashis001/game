class_name Room extends Node3D
## What stands in a place of the jungle: raider camp, treasure glade, mango grove, pool, old stones.
var lv; var cell: Vector2i; var kind := ""; var mid := Vector3.ZERO; var fires: Array[Node3D] = []; var flags: Array[MeshInstance3D] = []; var r := RandomNumberGenerator.new(); var exits: Array[float] = []
static func build(l, c: Vector2i) -> Room:
	var o := Room.new(); o.lv = l; o.cell = c; o.kind = Wild.kind(c); var p := Wild.spot(c); o.mid = Vector3(p.x, Wild.plain(p), p.y); o.r.seed = hash(c) + Wild.seed_; l.add_child(o); l.host = o; o.set_meta("cell", c)
	for w in Wild.ways(c): var t := Wild.trail(c, w); var d := t[6] - t[0]; o.exits.append(atan2(d.y, d.x))
	if o.has_method("_" + o.kind): o.call("_" + o.kind)
	l.host = null; return o
func done() -> bool: return Bag.wild.done.has(cell)
func _free_side(a: float, gap := 0.55) -> bool: # not in the middle of a trail
	for e in exits: if absf(angle_difference(a, e)) < gap: return false
	return true
func _on(a: float, d: float) -> Vector3: return Ridge.at(mid.x + cos(a) * d, mid.z + sin(a) * d)
func _model(n: String, part: int, p: Vector3, s: Vector3, turn: float, solid := 0.0) -> void:
	var l: Array = lv.meshes[n] if lv.meshes.has(n) else lv._parts(n); if not lv.meshes.has(n): lv.meshes[n] = l
	var m := MeshInstance3D.new(); m.mesh = l[part % l.size()]; m.position = p; m.rotation.y = turn; m.scale = s; add_child(m); if solid > 0.0: _block(p, solid, 2.0)
func _block(p: Vector3, rad: float, h: float) -> void: var b := StaticBody3D.new(); b.collision_layer = 17; var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = rad; s.height = h; c.shape = s; b.add_child(c); b.position = p + Vector3.UP * h / 2.0; add_child(b)
func _camp() -> void:
	var wood: Material = lv.mat("japanese_zelkova_bark", 1.6, Color(0.60, 0.56, 0.50)); var thatch: Material = lv.mat("thatch_roof_angled", 0.9, Color(0.80, 0.70, 0.52)); var n := 0; var a := r.randf() * TAU
	for i in 40: # shelters made of poles and thatch
		a += 0.31; if n >= 3 or not _free_side(a, 0.62): continue
		n += 1; var p := _on(a, 9.6); var f := (mid - p); f.y = 0; f = f.normalized(); var s := f.cross(Vector3.UP); a += 0.75
		for q in [-1.25, 1.25]: lv.pole(p + s * q + f * 1.1 - Vector3.UP * 0.2, p + s * q + f * 1.1 + Vector3.UP * 2.2, 0.06, wood); lv.pole(p + s * q - f * 1.2 - Vector3.UP * 0.3, p + s * q + f * 1.35 + Vector3.UP * 2.3, 0.05, wood)
		lv.pole(p + s * -1.5 + f * 1.1 + Vector3.UP * 2.15, p + s * 1.5 + f * 1.1 + Vector3.UP * 2.15, 0.06, wood); var t: MeshInstance3D = lv.box(p - f * 0.05 + Vector3.UP * 1.18, Vector3(3.1, 0.14, 3.3), thatch, false); t.basis = Basis(s, (Vector3.UP * 0.75 - f * 0.66).normalized(), s.cross((Vector3.UP * 0.75 - f * 0.66).normalized())); _block(p - f * 0.6, 1.1, 1.6); var b := StaticBody3D.new(); b.collision_layer = 16; var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(3.4, 2.9, 3.3); cs.shape = bs; b.add_child(cs); b.basis = Basis(s, Vector3.UP, s.cross(Vector3.UP)); b.position = p + Vector3.UP * 1.3; add_child(b) # only the camera stops here
	for i in 26: # sharpened stakes, open towards the trails
		var b := i * TAU / 26.0; if not _free_side(b, 0.42) or r.randf() < 0.25: continue
		var p := _on(b, 11.8); var out := Vector3(cos(b), 0, sin(b)); lv.pole(p - Vector3.UP * 0.3 - out * 0.2, p + Vector3.UP * r.randf_range(1.2, 1.7) + out * 0.75, 0.07, wood)
	for e in exits: for s in [-0.33, 0.33]: _flag(_on(e + s, 10.2), Vector3(-sin(e), 0, cos(e)), wood)
	var stone: Material = lv.mat("mossy_rock", 0.9); var fa := a + 0.4
	while not _free_side(fa, 0.5) and fa < a + 9.0: fa += 0.3
	var c := _on(fa, 7.4); for i in 9: var b := i * TAU / 9.0; lv.box(c + Vector3(cos(b), 0.05, sin(b)) * Vector3(0.8, 1, 0.8), Vector3(0.36, 0.3, 0.26), stone, false, Vector3(r.randf(), b, r.randf()))
	for i in 4: var b := i * 0.8; lv.pole(c + Vector3(cos(b), 0.0, sin(b)) * 0.6, c - Vector3(cos(b), -0.35, sin(b)) * 0.5, 0.07, lv.mat("japanese_zelkova_bark", 1.6, Color(0.20, 0.17, 0.15)))
	if not done():
		var h := Node3D.new(); add_child(h); h.position = c + Vector3.UP * 0.25; Blaze.fire(h, 26, 0.95, 0.8, 1.9, 0.28); var l := OmniLight3D.new(); l.light_color = Color(1.0, 0.55, 0.2); l.light_energy = 3.0; l.omni_range = 9.0; l.position.y = 0.8; h.add_child(l); fires.append(h)
	var dr := _on(fa + 0.5, 7.6); var skin := StandardMaterial3D.new(); skin.albedo_color = Color(0.80, 0.68, 0.48); skin.roughness = 0.8; lv.pole(dr, dr + Vector3.UP * 1.0, 0.55, lv.mat("japanese_zelkova_bark", 0.8, Color(0.62, 0.36, 0.26))); lv.pole(dr + Vector3.UP * 0.97, dr + Vector3.UP * 1.03, 0.56, skin); _block(dr, 0.6, 1.0) # the war drum
func _flag(p: Vector3, across: Vector3, wood: Material) -> void:
	lv.pole(p - Vector3.UP * 0.3, p + Vector3.UP * 3.9, 0.06, wood); lv.pole(p + Vector3.UP * 3.6 - across * 0.55, p + Vector3.UP * 3.6 + across * 0.55, 0.035, wood); var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.0, 2.0); m.mesh = q; var s := StandardMaterial3D.new(); s.albedo_texture = load("res://assets/jungle/flag_%s.png" % ("free" if done() else "raid")); s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; s.cull_mode = BaseMaterial3D.CULL_DISABLED; s.roughness = 0.9; m.material_override = s
	add_child(m); m.position = p + Vector3.UP * 2.58; m.rotation.y = atan2(-across.z, across.x); flags.append(m)
func freed() -> void: # the camp belongs to the jungle again
	for h in fires: lv.hunt.burst(h.global_position, 24, 1.4, 0.9, 1.6, Color(0.75, 0.75, 0.72, 0.4), 1.2); h.queue_free()
	fires.clear()
	for m in flags: var w := create_tween(); w.tween_property(m, "scale:y", 0.02, 0.35); w.tween_callback(func(): m.material_override.albedo_texture = load("res://assets/jungle/flag_free.png")); w.tween_property(m, "scale:y", 1.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
func _stones_ring(n: int, d: float, tall: float) -> void:
	for i in n: var a := i * TAU / n + 0.2; if _free_side(a, 0.30): var s := r.randf_range(0.8, 1.25); _model("rock_face_02", 0, _on(a, d) - Vector3.UP * 0.35, Vector3(0.30, tall / 2.48 * s, 0.34), a + r.randf_range(-.4, .4), 0.5)
func _treasure() -> void:
	_stones_ring(7, 5.4, 1.7)
	if not done(): lv.hunt.treasure(self, mid, {"coins": 60 + 6 * int(Bag.wild.freed), "mango": 1, "cell": cell})
func _stones() -> void:
	_stones_ring(9, 7.4, 2.9); _model("rock_moss_set_02", 5, mid - Vector3.UP * 0.1, Vector3(1.5, 0.8, 1.5), 0.6, 1.2)
	for i in 6: var a := r.randf() * TAU; Loot.place(lv.hunt, "pot", _on(a, r.randf_range(2.6, 5.5))).set_meta("cell", cell)
func _fruit() -> void:
	for i in 3:
		var a := i * TAU / 3.0 + 0.5
		while not _free_side(a, 0.6) and a < 20.0: a += 0.35
		_tree(_on(a, 6.8), a)
	if done(): return
	for i in 5: var l := Loot.place(lv.hunt, "mango", _on(r.randf() * TAU, r.randf_range(1.0, 5.0))); l.amount = 20; l.set_meta("cell", cell)
func _tree(p: Vector3, a: float) -> void:
	for k in 3: _model("island_tree_02", k, p - Vector3.UP * 0.1, Vector3.ONE * 1.9, a)
	_block(p, 0.55, 3.0)
func _pool() -> void:
	var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(12.6, 12.6); m.mesh = q; var s := ShaderMaterial.new(); s.shader = load("res://shaders/water.gdshader"); m.material_override = s; m.position = mid - Vector3.UP * 0.42; add_child(m)
	var pad := StandardMaterial3D.new(); pad.albedo_color = Color(0.22, 0.52, 0.16); pad.roughness = 0.5; var pink := StandardMaterial3D.new(); pink.albedo_color = Color(1.0, 0.62, 0.78); pink.emission_enabled = true; pink.emission = Color(0.5, 0.2, 0.3); pink.emission_energy_multiplier = 0.4
	for i in 22:
		var a := r.randf() * TAU; var d := r.randf_range(1.0, 4.6); var o := Vector3(mid.x + cos(a) * d, mid.y - 0.40, mid.z + sin(a) * d); var c := MeshInstance3D.new(); var y := CylinderMesh.new(); var w := r.randf_range(0.18, 0.42); y.top_radius = w; y.bottom_radius = w * 0.9; y.height = 0.015; y.radial_segments = 14; y.rings = 0; y.material = pad; c.mesh = y; c.position = o; add_child(c)
		if i % 4 == 0: for k in 12: var b := k * TAU / 6.0 + (0.5 if k > 5 else 0.0); var e := MeshInstance3D.new(); var z := SphereMesh.new(); z.radius = 0.055; z.height = 0.30; z.radial_segments = 6; z.rings = 4; z.material = pink; e.mesh = z; e.position = o + Vector3(cos(b), 0, sin(b)) * (0.10 if k < 6 else 0.05) + Vector3.UP * 0.13; e.rotation = Vector3(sin(b) * (0.7 if k < 6 else 0.25), 0, -cos(b) * (0.7 if k < 6 else 0.25)); add_child(e) # lotus
	for i in 34: # ferns and broad leaves lean over the water
		var a := r.randf() * TAU; if not _free_side(a, 0.30): continue
		_model(["fern_02", "calathea_orbifolia_01", "fern_02", "shrub_03"][i % 4], r.randi() % 3, _on(a, r.randf_range(5.6, 7.2)) - Vector3.UP * 0.05, Vector3.ONE * r.randf_range(1.1, 2.3), r.randf() * TAU)
	for i in 12: var a := i * TAU / 12.0 + r.randf() * 0.2; _model("rock_moss_set_01" if i % 3 == 0 else "rock_moss_set_02", r.randi() % 6, _on(a, r.randf_range(5.9, 6.6)) - Vector3.UP * 0.2, Vector3.ONE * r.randf_range(0.3, 0.6), a)
