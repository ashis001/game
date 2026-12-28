extends Node3D
## What both levels are built with: light, ground pictures, tower, huts. The land itself, and the start, are in level2.gd.
var env: Environment; var sun: DirectionalLight3D; var skym: ShaderMaterial; var hills: Array[ShaderMaterial] = []; var gloom := 0.0; var story: Story; var raid: Raid; const ARENAS := [42.0, 4.0, -62.0]
var hud: Hud; var dhira: Dhira; var gilu: Node3D; var tower: Vector3; var rng := RandomNumberGenerator.new()
# ------------------------------------------------ light and air
func _light() -> void:
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-44, -38, 0); s.light_color = Color(1.0, 0.94, 0.85); s.light_energy = 1.9; s.shadow_enabled = true; s.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; s.directional_shadow_max_distance = 55; s.shadow_bias = 0.04; add_child(s)
	var e := Environment.new(); env = e; sun = s; var sky := Sky.new(); skym = ShaderMaterial.new(); skym.shader = load("res://shaders/sky.gdshader"); skym.set_shader_parameter("sun", s.basis.z); sky.sky_material = skym; sky.radiance_size = Sky.RADIANCE_SIZE_128; sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	e.background_mode = Environment.BG_SKY; e.sky = sky; e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; e.ambient_light_sky_contribution = 0.85; e.ambient_light_color = Color(0.6, 0.72, 0.78); e.ambient_light_energy = 0.85
	e.fog_enabled = true; e.fog_mode = Environment.FOG_MODE_EXPONENTIAL; e.fog_density = 0.0016; e.fog_light_color = Color(0.46, 0.66, 0.82); e.fog_sun_scatter = 0.12; e.fog_height = -6.0; e.fog_height_density = 0.07; e.fog_sky_affect = 0.0
	e.tonemap_mode = Environment.TONE_MAPPER_ACES; e.tonemap_exposure = 0.88; e.glow_enabled = true; e.glow_intensity = 0.18; e.adjustment_enabled = true; e.adjustment_saturation = 1.06; e.adjustment_contrast = 1.02
	var w := WorldEnvironment.new(); w.environment = e; add_child(w)
func set_gloom(v: float) -> void: # 0 = golden morning, 1 = the chariot's shadow
	gloom = v; skym.set_shader_parameter("dark", v); sun.light_energy = lerpf(1.9, 0.35, v); sun.light_color = Color(1.0, 0.94, 0.85).lerp(Color(0.70, 0.76, 0.92), v); env.ambient_light_energy = lerpf(0.85, 1.5, v); env.fog_light_color = Color(0.46, 0.66, 0.82).lerp(Color(0.17, 0.19, 0.23), v)
	for h in hills: h.set_shader_parameter("dark", v)
# ------------------------------------------------ ground
func tex(n: String) -> Texture2D: return load("res://assets/ground/" + n + "_1k.jpg")
func layers(names: Array) -> Texture2DArray: # several pictures of one size and kind stacked into one
	var l: Array[Image] = []; for n in names: l.append(tex(n).get_image())
	var t := Texture2DArray.new(); var e := t.create_from_images(l); if e != OK: push_error("layers %s: %d" % [names, e])
	return t
func _ground() -> void:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/ground.gdshader")
	m.set_shader_parameter("tones", layers(["leafy_grass_diff", "forest_ground_04_diff", "rocky_trail_02_diff", "cliff_side_diff"])); m.set_shader_parameter("soft", load("res://assets/jungle/soft_noise.png")); m.set_shader_parameter("bumps", layers(["leafy_grass_nor_gl", "rocky_trail_02_nor_gl"]))
	for iz in range(-3, 5): # further on the jungle grows (level2.gd)
		for ix in range(-4, 4):
			var x := ix * 32.0; var z := iz * 32.0; var near := ix >= -2 and ix <= 1
			var g := MeshInstance3D.new(); g.mesh = Ridge.tile(x, z, 32.0, 32 if iz == -3 else (40 if near else 14)); g.material_override = m; g.layers = 3; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g)
			if near: g.create_trimesh_collision()
# ------------------------------------------------ plants and rocks
func _parts(n: String) -> Array:
	var r := []; var s: Node = load("res://assets/nature/" + n + ".glb").instantiate()
	for m in s.find_children("*", "MeshInstance3D", true, false): r.append(m.mesh)
	s.free(); return r
func _leaf(mesh: Mesh, sway: float, tint := Color.WHITE) -> void:
	for i in mesh.get_surface_count():
		var o := mesh.surface_get_material(i) as BaseMaterial3D
		if o and (o.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or "lea" in o.resource_name.to_lower()):
			var s := ShaderMaterial.new(); s.shader = load("res://shaders/leaf.gdshader"); s.set_shader_parameter("tex", o.albedo_texture); s.set_shader_parameter("sway", sway); s.set_shader_parameter("tint", tint); s.set_shader_parameter("fresh", 0.8); mesh.surface_set_material(i, s)
func _many(mesh: Mesh, list: Array, far: float, shadow := false) -> void:
	var cells := {} # small groups, so far or hidden ones are not drawn
	for t: Transform3D in list:
		var k := Vector2i((t.origin / 24.0).x, (t.origin / 24.0).z); if not cells.has(k): cells[k] = []
		cells[k].append(t)
	for k in cells:
		var c := Vector3.ZERO; for t: Transform3D in cells[k]: c += t.origin
		c /= cells[k].size(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = cells[k].size()
		for i in cells[k].size(): var t: Transform3D = cells[k][i]; t.origin -= c; mm.set_instance_transform(i, t)
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.position = c; n.visibility_range_end = far; n.visibility_range_end_margin = 4.0; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n)
func _in_arena(x: float, z: float) -> bool:
	for a in ARENAS: if Vector2(x - Ridge.path_x(a), z - a).length() < 9.0: return true
	return false
func _spread(count: int, from: float, to: float, size: Vector2, sink := 0.03, flat := 0.7, tilt := 0.5) -> Array:
	var r := []
	for i in count:
		var z := rng.randf_range(-88.0, 88.0); var d := rng.randf_range(from, to) * (1.0 if rng.randf() < 0.5 else -1.0); var x := Ridge.path_x(z) + d; var n := Ridge.normal(x, z)
		if from > 1.9 and _in_arena(x, z): continue
		if n.y < flat or Vector2(x - tower.x, z - tower.z).length() < 4.5 or Vector2(x - Ridge.path_x(70.0), z - 70.0).length() < 6.0 and from > 2.0: continue
		var s := rng.randf_range(size.x, size.y); var b := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s); var q := Quaternion(Vector3.UP, Vector3.UP.lerp(n, tilt).normalized())
		r.append(Transform3D(Basis(q) * b, Ridge.at(x, z) - Vector3.UP * sink * s))
	return r
func _plants() -> void:
	tower = Ridge.at(Ridge.path_x(-78.0), -78.0)
	var gl := []
	for i in 9000:
		var z := rng.randf_range(-92.0, 90.0); var d := (1.25 + pow(rng.randf(), 1.7) * 15.0) * (1.0 if rng.randf() < 0.5 else -1.0); var x := Ridge.path_x(z) + d; var n := Ridge.normal(x, z)
		if n.y < 0.72 or Vector2(x - tower.x, z - tower.z).length() < 3.2: continue
		gl.append(Transform3D(Basis(Quaternion(Vector3.UP, n)) * Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1.0, rng.randf_range(0.55, 1.35), 1.0)), Ridge.at(x, z) - Vector3.UP * 0.03))
	_many(_tuft(), gl, 38.0)
	for d in [["fern_02", 130, 2.0, 14.0, 0.9, 1.7, 48.0], ["weed_plant_02", 150, 1.2, 9.0, 1.2, 2.2, 30.0], ["calathea_orbifolia_01", 50, 2.2, 12.0, 0.9, 1.6, 45.0], ["anthurium_botany_01", 45, 2.4, 12.0, 0.9, 1.5, 45.0], ["periwinkle_plant", 90, 1.8, 10.0, 0.9, 1.5, 40.0], ["shrub_03", 60, 3.0, 16.0, 1.6, 3.0, 65.0], ["shrub_04", 90, 2.6, 14.0, 2.5, 4.5, 55.0]]:
		for m in _parts(d[0]): _leaf(m, 0.06); _many(m, _spread(d[1], d[2], d[3], Vector2(d[4], d[5])), d[6])
	for m in _parts("pachira_aquatica_01"): _leaf(m, 0.02); _many(m, _spread(26, 4.0, 20.0, Vector2(1.6, 3.4), 0.05, 0.6, 0.1), 95.0, true)
	var trees := _spread(95, 6.5, 44.0, Vector2(1.7, 3.6), 0.08, 0.45, 0.08)
	for m in _parts("island_tree_02"): _leaf(m, 0.008, Color.WHITE); _many(m, trees, 230.0, true)
	var trunk := CylinderShape3D.new(); trunk.radius = 0.62; trunk.height = 4.4
	for t: Transform3D in trees:
		if absf(t.origin.x - Ridge.path_x(t.origin.z)) < 16.0: _block(t.origin, 0.32 * t.basis.get_scale().x, 4.0); _lens(trunk, t)
	for n in ["rock_moss_set_01", "rock_moss_set_02"]:
		for m in _parts(n):
			var hull: Shape3D = m.create_convex_shape(true, true)
			var l := _spread(26, 2.6, 22.0, Vector2(0.5, 1.5), 0.12, 0.35); _many(m, l, 110.0, true)
			for t: Transform3D in l: rocks.append(t * m.get_aabb()); _lens(hull, t); _block(t.origin, 0.6 * t.basis.get_scale().x, 0.7 * t.basis.get_scale().x)
func _tuft() -> ArrayMesh: # one clump of 16 curved blades
	var v := PackedVector3Array(); var c := PackedColorArray(); var r := RandomNumberGenerator.new(); r.seed = 3
	for i in 16:
		var a := r.randf() * TAU; var p := Vector3(r.randf_range(-.32, .32), 0, r.randf_range(-.32, .32)); var h := r.randf_range(0.16, 0.42); var side := Vector3(cos(a), 0, sin(a)) * r.randf_range(0.010, 0.018); var bend := Vector3(-sin(a), 0, cos(a)) * h * r.randf_range(0.2, 0.6); var m := p + Vector3.UP * h * 0.6 + bend * 0.35; var t := p + Vector3.UP * h + bend; var g := r.randf()
		for q in [[p - side, 0.0], [p + side, 0.0], [m - side * 0.7, 0.6], [p + side, 0.0], [m + side * 0.7, 0.6], [m - side * 0.7, 0.6], [m - side * 0.7, 0.6], [m + side * 0.7, 0.6], [t, 1.0]]: v.append(q[0]); c.append(Color(q[1], g, 0))
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_COLOR] = c; var o := ArrayMesh.new(); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var m := ShaderMaterial.new(); m.shader = load("res://shaders/grass.gdshader"); o.surface_set_material(0, m); return o
func _hills() -> void: # far mountains standing in the mist
	for k in 3:
		var v := PackedVector3Array(); var c := PackedColorArray(); var R := 240.0 + k * 190.0; var N := 720; var n := FastNoiseLite.new(); n.seed = 20 + k; n.frequency = 0.0075 - k * 0.0014; n.fractal_octaves = 6; n.fractal_gain = 0.42; var top := []; var H := 46.0 + k * 46.0
		for i in N + 1: var a := TAU * i / N; var p := Vector2(cos(a), sin(a)) * R; top.append(Vector3(p.x, -22.0 + H * (0.55 + n.get_noise_2d(p.x, p.y) * 1.5), p.y))
		for i in N:
			var a: Vector3 = top[i]; var b: Vector3 = top[i + 1]; var a0 := Vector3(a.x, -90, a.z); var b0 := Vector3(b.x, -90, b.z)
			v.append_array([a, b, a0, b, b0, a0]); c.append_array([Color.WHITE, Color.WHITE, Color.BLACK, Color.WHITE, Color.BLACK, Color.BLACK])
		var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_COLOR] = c; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var s := ShaderMaterial.new(); s.shader = load("res://shaders/hills.gdshader"); s.set_shader_parameter("tone", [Color(0.11, 0.31, 0.15), Color(0.10, 0.31, 0.32), Color(0.16, 0.36, 0.52)][k]); s.set_shader_parameter("low", -34.0); s.set_shader_parameter("high", -22.0 + H * 0.42); s.set_shader_parameter("far_", k * 0.07); m.surface_set_material(0, s)
		var i := MeshInstance3D.new(); i.name = "Hill%d" % k; i.mesh = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i); hills.append(s)
var rocks: Array[AABB] = [] # real size of every boulder, so a film camera never stands inside one
func _lens(s: Shape3D, t: Transform3D) -> void: # layer 16: only cameras feel it, at the real size of the boulder or trunk
	var b := StaticBody3D.new(); b.collision_layer = 16; b.collision_mask = 0; var c := CollisionShape3D.new(); c.shape = s; b.add_child(c); var k := t.basis.get_scale().x; b.transform = Transform3D(t.basis.orthonormalized(), t.origin); c.scale = Vector3.ONE * k; add_child(b)
func _block(p: Vector3, r: float, h: float) -> void:
	var b := StaticBody3D.new(); var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = r; s.height = h; c.shape = s; c.position.y = h / 2.0; b.add_child(c); b.position = p; add_child(b)
# ------------------------------------------------ watch tower
var ladders: Array[Dictionary] = []; var mats := {}; var host: Node3D # who gets the poles and boxes
func mat(n: String, scale_ := 1.0, tint := Color.WHITE) -> StandardMaterial3D:
	var k := n + str(scale_) + str(tint)
	if not mats.has(k): var m := StandardMaterial3D.new(); m.albedo_texture = tex(n + "_diff"); m.normal_enabled = true; m.normal_texture = tex(n + "_nor_gl"); m.roughness = 0.85; m.uv1_triplanar = true; m.uv1_scale = Vector3.ONE * scale_; m.albedo_color = tint; mats[k] = m
	return mats[k]
func pole(a: Vector3, b: Vector3, r: float, m: Material, solid := false) -> void:
	var c := CylinderMesh.new(); c.top_radius = r * 0.88; c.bottom_radius = r; c.height = a.distance_to(b); c.radial_segments = 10; c.rings = 1; c.material = m; var i := MeshInstance3D.new(); i.mesh = c; (host if host else self).add_child(i); i.position = (a + b) / 2.0; i.quaternion = Quaternion(Vector3.UP, (b - a).normalized())
	if solid: i.create_convex_collision()
func box(p: Vector3, s: Vector3, m: Material, solid := true, rot := Vector3.ZERO) -> MeshInstance3D:
	var c := BoxMesh.new(); c.size = s; c.material = m; var i := MeshInstance3D.new(); i.mesh = c; i.position = p; i.rotation = rot; (host if host else self).add_child(i); if solid: i.create_convex_collision()
	return i
func _tower() -> void:
	var wood := mat("japanese_zelkova_bark", 1.6, Color(0.60, 0.56, 0.50)); var bam := mat("bamboo_wall", 0.8); var thatch := mat("thatch_roof_angled", 0.9, Color(0.92, 0.84, 0.68)); var stone := mat("mossy_rock", 0.5); var rope := StandardMaterial3D.new(); rope.albedo_color = Color(0.30, 0.24, 0.16); rope.roughness = 1.0
	var o := tower; var H := 7.2; var w := 1.75
	for a in 14: var t := a * TAU / 14.0; box(o + Vector3(cos(t) * 2.7, 0.15, sin(t) * 2.7), Vector3(1.25, 0.9, 0.7), stone, false, Vector3(rng.randf_range(-.1, .1), -t + PI / 2, rng.randf_range(-.1, .1)))
	for x in [-1, 1]:
		for z in [-1, 1]: pole(o + Vector3(x * w * 1.25, -0.6, z * w * 1.25), o + Vector3(x * w, H + 2.7, z * w), 0.15, wood, true)
	for k in 3:
		var y := 0.6 + k * 2.2; var q := w * lerpf(1.23, 1.05, k / 3.0)
		for s in [[Vector3(-q, 0, q), Vector3(-q, 0, -q)], [Vector3(-q, 0, -q), Vector3(q, 0, -q)], [Vector3(q, 0, -q), Vector3(q, 0, q)]]:
			pole(o + s[0] + Vector3.UP * y, o + s[1] + Vector3.UP * (y + 2.0), 0.06, wood); pole(o + s[1] + Vector3.UP * y, o + s[0] + Vector3.UP * (y + 2.0), 0.06, wood); pole(o + s[0] + Vector3.UP * (y + 2.0), o + s[1] + Vector3.UP * (y + 2.0), 0.08, wood)
	for i in 13: box(o + Vector3(-2.16 + i * 0.36, H, -0.2 + rng.randf_range(-.06, .06)), Vector3(0.34, 0.09, 4.1), wood) # floor, open towards the ladder
	for s in [[-2.2, -2.15, 2.2, -2.15], [-2.2, -2.15, -2.2, 1.75], [2.2, -2.15, 2.2, 1.75], [-2.2, 1.75, -0.7, 1.75], [0.7, 1.75, 2.2, 1.75]]:
		var a := o + Vector3(s[0], H, s[1]); var b := o + Vector3(s[2], H, s[3])
		for y in [0.45, 0.95]: pole(a + Vector3.UP * y, b + Vector3.UP * y, 0.05, wood)
		var g := box((a + b) / 2.0 + Vector3.UP * 0.5, Vector3(absf(s[2] - s[0]) + 0.05, 1.0, absf(s[3] - s[1]) + 0.05), bam); g.visible = false
		var n := int(a.distance_to(b) / 0.5)
		for k in n + 1: pole(a.lerp(b, float(k) / n), a.lerp(b, float(k) / n) + Vector3.UP * 1.0, 0.035, wood)
	for r in 4: # thatched roof in four layers
		var c := CylinderMesh.new(); c.radial_segments = 4; c.rings = 1; c.bottom_radius = 4.1 - r * 0.95; c.top_radius = 2.7 - r * 0.9 if r < 3 else 0.05; c.height = 0.85; c.material = thatch; var i := MeshInstance3D.new(); i.mesh = c; i.position = o + Vector3(0, H + 2.75 + r * 0.55, 0); i.rotation.y = PI / 4; add_child(i)
	pole(o + Vector3(0, H + 4.7, 0), o + Vector3(0, H + 6.0, 0), 0.05, wood); var flag := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(1.3, 0.55); pm.orientation = PlaneMesh.FACE_Z; pm.subdivide_width = 8; var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.85, 0.38, 0.08); fm.cull_mode = BaseMaterial3D.CULL_DISABLED; pm.material = fm; flag.mesh = pm; flag.position = o + Vector3(0.68, H + 5.65, 0); add_child(flag)
	var foot := o + Vector3(0, 0, w * 1.25 + 0.55); foot.y = Ridge.height(foot.x, foot.z); var top := o + Vector3(0, H + 0.05, 1.75)
	for x in [-0.33, 0.33]: pole(foot + Vector3(x, -0.3, -0.2), top + Vector3(x, 1.0, 0.12), 0.05, wood)
	var steps := int((top.y - foot.y) / 0.32)
	for k in steps: var a := (foot + Vector3(0, 0, -0.2)).lerp(top + Vector3(0, 0, 0.12), (k + 0.6) / steps); pole(a - Vector3(0.36, 0, 0), a + Vector3(0.36, 0, 0), 0.03, wood)
	ladders.append({"foot": Vector3(foot.x, foot.y, foot.z + 0.12), "top": top, "face": Vector3(0, 0, -1)})
	for x in [-1, 1]: for z in [-1, 1]: for y in [H + 0.05, H - 2.2]: pole(o + Vector3(x * w, y - 0.12, z * w) * Vector3(1, 1, 1), o + Vector3(x * w, y + 0.12, z * w), 0.185, rope)
func _log(z: float) -> void: # a fallen trunk to jump over
	var x := Ridge.path_x(z); var a := Ridge.at(x - 3.6, z + 0.7) + Vector3.UP * 0.16; var b := Ridge.at(x + 3.6, z - 0.7) + Vector3.UP * 0.2; pole(a, b, 0.27, mat("japanese_zelkova_bark", 0.7), true)
# ------------------------------------------------ home glade
func _glade() -> void:
	var wood := mat("japanese_zelkova_bark", 1.6, Color(0.60, 0.56, 0.50)); var bam := mat("bamboo_wall", 0.6); var thatch := mat("thatch_roof_angled", 0.8, Color(0.92, 0.84, 0.68))
	for h in [[-7.5, 72.0, 0.5], [7.0, 77.0, -0.6]]:
		var x: float = Ridge.path_x(h[1]) + h[0]; var p := Ridge.at(x, h[1]) - Vector3.UP * 0.2; var c := CylinderMesh.new(); c.top_radius = 2.1; c.bottom_radius = 2.2; c.height = 2.3; c.radial_segments = 20; c.material = bam; var i := MeshInstance3D.new(); i.mesh = c; i.position = p + Vector3.UP * 1.1; add_child(i); i.create_convex_collision()
		for r in 3: var k := CylinderMesh.new(); k.radial_segments = 20; k.bottom_radius = 3.1 - r * 0.95; k.top_radius = [2.0, 1.05, 0.05][r]; k.height = 0.95; k.material = thatch; var j := MeshInstance3D.new(); j.mesh = k; j.position = p + Vector3.UP * (2.5 + r * 0.68); add_child(j)
		var f := Vector3(-signf(h[0]) * cos(h[2]), 0, -sin(absf(h[2]))).normalized(); box(p + f * 2.17 + Vector3.UP * 0.95, Vector3(0.95, 1.8, 0.12), wood, false, Vector3(0, atan2(f.x, f.z), 0))
# ------------------------------------------------ pictures for checking: godot -- shots=<folder>
func _poses(dir: String) -> void: # pictures of the pole jump and of the leap from the side
	hud.fade.visible = false; hud.pad.visible = false; Bag.path = ""
	while dhira.frozen or raid.film == null: await get_tree().physics_frame
	raid.film.raid.hud.skip = true; for i in 12: await get_tree().physics_frame
	hud.pad.visible = false; hud.auto = true
	for go in ["jump", "leap", "still"]:
		dhira.global_position = Ridge.at(Ridge.path_x(70.0), 70.0) + Vector3.UP * 0.1; dhira.yaw = 0.0; dhira.model.rotation.y = PI; dhira.charge = 100.0; hud.move = Vector2(0, -1) if go == "jump" else Vector2.ZERO; for i in 30: await get_tree().physics_frame
		dhira.cam_free = dhira.fpp; hud.pressed["jump" if go == "still" else go] = true; var o := dhira.global_position + Vector3(0, 0, -1.6 if go != "still" else -0.3)
		for i in 24:
			if not dhira.fpp: dhira.cam.global_position = o + Vector3(4.6, 1.5, 0.0); dhira.cam.look_at(o + Vector3.UP * 1.25); dhira.cam.fov = 48.0
			print("Y %s %d y=%.2f vy=%.2f model=%.2f vault=%.2f far=%.2f loose=%s" % [go, i, dhira.global_position.y - o.y, dhira.velocity.y, dhira.model.position.y, dhira.vault, (dhira.model.global_transform * Vector3(0, 1.02, 0.22)).distance_to(dhira.tip), dhira.loose]); await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(dir + "/%s_%02d.png" % [go, i]); for k in 3: await get_tree().process_frame
		dhira.cam_free = true; hud.move = Vector2.ZERO; for i in 40: await get_tree().physics_frame
	get_tree().quit()
func _shots(dir: String) -> void:
	hud.fade.visible = false;  await get_tree().create_timer(1.0).timeout
	for s in [["start", 66.0, 0.0, -0.16], ["path", 30.0, 0.35, -0.12], ["bend", -20.0, -0.3, -0.05], ["tower", -62.0, 0.0, 0.12], ["valley", -30.0, 1.4, -0.2]]:
		dhira.position = Ridge.at(Ridge.path_x(s[1]), s[1]) + Vector3.UP * 0.1; dhira.yaw = s[2]; dhira.pitch = s[3]; dhira.model.rotation.y = PI + s[2]; await get_tree().create_timer(0.8).timeout; await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(dir + "/" + s[0] + ".png"); print("SHOT ", s[0], " fps ", Engine.get_frames_per_second(), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	get_tree().quit()
