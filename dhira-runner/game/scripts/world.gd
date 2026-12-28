class_name World extends Node3D
## Ground, water, sky and everything drawn beside the path. It grows in front of the camera and is taken away behind it.
const WATER := -3.7
var sky: MeshInstance3D; var back: Node3D; var strips := []; var clouds := []; var sun: DirectionalLight3D; var water: MeshInstance3D; var gaps: Array = [] # [from, to]
var rows := []; var bits := []; var ground := {}; var gmat: ShaderMaterial; var rng := RandomNumberGenerator.new(); var rain: CPUParticles3D; var flies: CPUParticles3D; var petals: CPUParticles3D; var now := {}
static func h(x: float) -> float: return 1.05 * sin(x * 0.045) + 0.45 * sin(x * 0.11 + 2.0) - 0.41
func _ready() -> void:
	rng.seed = 7; gmat = ShaderMaterial.new(); gmat.shader = load("res://shaders/ground.gdshader"); gmat.set_shader_parameter("path", Art.tex("path")); gmat.set_shader_parameter("earth", Art.tex("earth"))
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; e.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED; e.tonemap_mode = Environment.TONE_MAPPER_LINEAR; e.glow_enabled = true; e.glow_intensity = 0.32; e.glow_bloom = 0.03; e.glow_hdr_threshold = 1.0; e.adjustment_enabled = true; e.adjustment_saturation = 1.06; e.adjustment_contrast = 1.03; env.environment = e; add_child(env)
	sun = DirectionalLight3D.new(); sun.rotation = Vector3(deg_to_rad(-50), deg_to_rad(212), 0); sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sun.directional_shadow_max_distance = 34.0; sun.shadow_blur = 0.7; sun.shadow_opacity = 0.92; add_child(sun)
	sky = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1500, 580); sky.mesh = q; var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/sky.gdshader"); sm.render_priority = -100; sky.material_override = sm; sky.extra_cull_margin = 9999.0; add_child(sky)
	back = Node3D.new(); add_child(back)
	for s in [["mount0", -190.0, 230.0, 0.42, 0.0, -90], ["mount1", -105.0, 140.0, 0.24, 0.0, -80], ["wood0", -50.0, 92.0, 0.12, 0.0, -70], ["wood1", -23.0, 46.0, 0.03, 0.0, -60]]:
		var a := Art.info(s[0]); var high: float = s[2] * a[5] / a[4]; var m := MeshInstance3D.new(); var p := QuadMesh.new(); p.size = Vector2(absf(s[1]) * 7.0 + 90.0, high); m.mesh = p; var t := ShaderMaterial.new(); t.shader = load("res://shaders/strip.gdshader"); t.set_shader_parameter("art", Art.tex(s[0])); t.set_shader_parameter("metres", s[2]); t.set_shader_parameter("haze", s[3]); t.render_priority = s[5]; m.material_override = t
		m.position = Vector3(0, high * 0.5 + {"mount0": -14.0, "mount1": -9.0, "wood0": -6.0, "wood1": -7.4}[s[0]], s[1]); m.extra_cull_margin = 999.0; back.add_child(m); strips.append(m)
	for i in 7: var c := Art.piece("cloud%d" % (i % 3), rng.randf_range(16, 30)); c.position = Vector3(i * 70.0 - 180.0, rng.randf_range(34, 78), -170.0 + i); back.add_child(c); clouds.append(c); for m in c.get_children(): var t := ShaderMaterial.new(); t.shader = load("res://shaders/cloud.gdshader"); t.set_shader_parameter("art", Art.tex("cloud%d" % (i % 3))); t.render_priority = -85; m.material_override = t
	water = MeshInstance3D.new(); var w := PlaneMesh.new(); w.size = Vector2(260, 90); water.mesh = w; var wm := ShaderMaterial.new(); wm.shader = load("res://shaders/water.gdshader"); wm.set_shader_parameter("art", Art.tex("water")); water.material_override = wm; water.position = Vector3(0, WATER, -20); add_child(water)
	rows = [{"n": "edge", "x": -14.0, "z": [1.55, 2.05], "step": [0.9, 2.0]}, {"n": "low", "x": -16.0, "z": [-3.0, -4.6], "step": [0.8, 1.9]}, {"n": "low", "x": -16.0, "z": [-5.2, -7.6], "step": [1.0, 2.3]}, {"n": "tree", "x": -18.0, "z": [-6.0, -8.5], "step": [4.6, 8.0]}, {"n": "tree", "x": -24.0, "z": [-11.0, -15.5], "step": [4.0, 9.0]}, {"n": "near", "x": 16.0, "z": [4.7, 5.4], "step": [15.0, 30.0]}, {"n": "pond", "x": -10.0, "z": [4.5, 9.0], "step": [4.0, 9.0]}]
	rain = _bits("drop", 260, 0.55, Vector3(16, 0.5, 5), Vector3(-2.0, -17, 0), 0.0, 0.10, Vector3(0.18, 1.6, 1)); flies = _bits("glow", 46, 5.0, Vector3(13, 2.2, 5), Vector3(0, 0.25, 0), 0.7, 0.30, Vector3.ONE); petals = _bits("bit2", 26, 7.0, Vector3(16, 1.0, 5), Vector3(-1.3, -0.8, 0.2), 0.7, 0.16, Vector3.ONE)
func _bits(n: String, count: int, life: float, box: Vector3, v: Vector3, spread: float, size: float, stretch: Vector3) -> CPUParticles3D:
	var p := CPUParticles3D.new(); p.amount = count; p.lifetime = life; p.preprocess = life; p.local_coords = false; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; p.emission_box_extents = box; p.gravity = Vector3.ZERO; p.direction = v.normalized(); p.spread = spread * 70.0; p.initial_velocity_min = v.length() * 0.8; p.initial_velocity_max = v.length() * 1.2
	var q := QuadMesh.new(); q.size = Vector2(size * stretch.x, size * stretch.y); p.mesh = q; p.scale_amount_min = 0.5; p.scale_amount_max = 1.2; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture = Art.tex(n); m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.vertex_color_use_as_albedo = true
	if n == "glow": m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.albedo_color = Color(1.0, 0.92, 0.45); var g := Gradient.new(); g.colors = [Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0.3), Color(1, 1, 1, 1), Color(1, 1, 1, 0)]; g.offsets = [0.0, 0.25, 0.5, 0.75, 1.0]; p.color_ramp = g
	if n == "bit2": p.angular_velocity_min = -160; p.angular_velocity_max = 160; p.angle_max = 360; p.damping_max = 0.2
	if n == "drop": m.albedo_color = Color(1, 1, 1, 0.55)
	p.material_override = m; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p.extra_cull_margin = 60.0; add_child(p); return p
func in_gap(x: float, room := 0.0) -> bool:
	for g in gaps: if x > g[0] - room and x < g[1] + room: return true
	return false
func is_lake(x: float) -> bool: return Places.at(x).name == "Moon Lake"
func _chunk(i: int) -> void: # 12 m of ground, cut where a gap is
	var a := i * 12.0; var cuts := [a, a + 12.0]
	for g in gaps: for e in g: if e > a and e < a + 12.0: cuts.append(e)
	cuts.sort(); var lake := is_lake(a + 6.0); var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var any := false
	for c in cuts.size() - 1:
		var p: float = cuts[c]; var q: float = cuts[c + 1]; if q - p < 0.02 or in_gap((p + q) * 0.5): continue
		any = true; var n := maxi(1, int(ceil((q - p) / 0.75))); var Z := [2.2, 0.0, -2.6, -4.9] if lake else [2.2, 0.0, -2.6, -4.9, -9.0, -16.0]
		for k in n:
			var x0 := lerpf(p, q, k / float(n)); var x1 := lerpf(p, q, (k + 1) / float(n))
			for r in Z.size() - 1: _quad(s, Vector3(x0, _y(x0, Z[r]), Z[r]), Vector3(x1, _y(x1, Z[r]), Z[r]), Vector3(x1, _y(x1, Z[r + 1]), Z[r + 1]), Vector3(x0, _y(x0, Z[r + 1]), Z[r + 1]), 0.0)
			_quad(s, Vector3(x0, h(x0) - 5.6, 2.2), Vector3(x1, h(x1) - 5.6, 2.2), Vector3(x1, h(x1), 2.2), Vector3(x0, h(x0), 2.2), 1.0)
		for e in [p, q]: if in_gap(e + (0.05 if e == q else -0.05)): for r in Z.size() - 1: _quad(s, Vector3(e, h(e) - 5.6, Z[r]), Vector3(e, h(e) - 5.6, Z[r + 1]), Vector3(e, _y(e, Z[r + 1]), Z[r + 1]), Vector3(e, _y(e, Z[r]), Z[r]), 0.8)
	if not lake and is_lake(a - 6.0): for r in [[-4.9, -9.0], [-9.0, -16.0]]: any = true; _quad(s, Vector3(a, h(a) - 5.6, r[0]), Vector3(a, h(a) - 5.6, r[1]), Vector3(a, _y(a, r[1]), r[1]), Vector3(a, _y(a, r[0]), r[0]), 0.8)
	var m := MeshInstance3D.new()
	if any: m.mesh = s.commit(); m.material_override = gmat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m); ground[i] = m
func _y(x: float, z: float) -> float: return h(x) + (0.0 if z > -3.0 else (-z - 3.0) * 0.055 + sin(x * 0.21 + z) * 0.12)
func _quad(s: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, kind: float) -> void:
	for v in [[a, 1.0], [c, 0.0], [b, 1.0], [a, 1.0], [d, 0.0], [c, 0.0]]: s.set_color(Color(kind, 0, 0)); s.set_uv(Vector2(0, v[1])); s.set_normal(Vector3.UP); s.add_vertex(v[0])
func grow(cam: Vector3, feet: Vector3, dt: float) -> void:
	var x := cam.x
	for i in range(int(floor((x - 26.0) / 12.0)), int(floor((x + 62.0) / 12.0)) + 1): if not ground.has(i): _chunk(i)
	for i in ground.keys(): if i * 12.0 + 12.0 < x - 26.0: ground[i].queue_free(); ground.erase(i)
	for r in rows:
		while r.x < x + (62.0 if r.n != "near" else 24.0): _place(r); r.x += rng.randf_range(r.step[0], r.step[1])
	for i in range(bits.size() - 1, -1, -1): if bits[i].position.x < x - 21.0: bits[i].queue_free(); bits.remove_at(i)
	while gaps.size() > 0 and gaps[0][1] < x - 40.0: gaps.pop_front()
	back.position = Vector3(x, cam.y * 0.55 - 1.4, 0); sky.position = Vector3(x + 150.0, cam.y + 70.0, -400.0); water.position.x = x
	for c in clouds: c.position.x -= dt * 0.5; if c.position.x < -170.0: c.position.x += 490.0
	for i in clouds.size(): clouds[i].position.x -= (x - _last) * 0.03
	_last = x; paint(feet.x); RenderingServer.global_shader_parameter_set("g_feet", feet)
	rain.position = Vector3(x + 6.0, cam.y + 5.5, 0); flies.position = Vector3(x + 5.0, cam.y - 1.0, -1); petals.position = Vector3(x + 9.0, cam.y + 3.5, 0)
var _last := 0.0
func paint(x: float) -> void:
	now = Places.mix(x); for n in ["mul", "sun", "shade", "fog"]: var c: Color = now[n]; RenderingServer.global_shader_parameter_set("g_" + n, Vector3(c.r, c.g, c.b))
	RenderingServer.global_shader_parameter_set("g_mist", now.mist); RenderingServer.global_shader_parameter_set("g_glow", now.glow); var m: ShaderMaterial = sky.material_override; for n in ["top", "mid", "low", "orb"]: var c: Color = now[n]; m.set_shader_parameter(n, Vector3(c.r, c.g, c.b))
	m.set_shader_parameter("night", now.night); m.set_shader_parameter("at", now.at); rain.emitting = now.rain > 0.4; flies.emitting = now.night > 0.4; petals.emitting = now.night < 0.5 and now.rain < 0.5
func _place(r: Dictionary) -> void:
	var x: float = r.x; var pl := Places.at(x); var z := rng.randf_range(r.z[1], r.z[0]); var n := ""; var o := {"flip": rng.randf() < 0.5}; var y := _y(x, z); var k := rng.randf_range(0.85, 1.15)
	match r.n:
		"pond":
			if rng.randf() < 0.6: n = "lotus"; y = WATER + 0.02; k *= 1.2
			else: n = ["taro", "rock1", "grass0"][rng.randi() % 3]; y = WATER - 0.25
		"near":
			n = ["near0", "near1"][rng.randi() % 2]; y = h(x) - 1.75; o.sway = 0.10; o.tint = Color(0.62, 0.72, 0.74); var p := Art.piece(n, 1.75 * k, o); p.position = Vector3(x, y, z); add_child(p); bits.append(p); return
		"edge":
			n = ["grass0", "grass1", "flowers", "grass0", "fern", "grass2"][rng.randi() % 6]; k *= 0.42; o.sway = 0.09; o.push = 1.0; y -= 0.05
		"low":
			n = pl.low_[rng.randi() % pl.low_.size()]; o.sway = 0.0 if n.begins_with("rock") or n == "lamp" else 0.10; o.shadow = z > -5.0; y -= 0.06
		"tree":
			n = pl.rare[rng.randi() % pl.rare.size()] if rng.randf() < 0.08 else pl.trees[rng.randi() % pl.trees.size()]
			if n == "combs": n = "mango"
			if n == "crag" and z > -9.0: n = pl.trees[0]
			var stone: bool = n in ["arch", "pillar", "crag", "hut", "hut2", "lamp"]; o.sway = 0.0 if stone else (0.20 if n.begins_with("bamboo") or n == "palm" else 0.13); o.shadow = z > -9.0; o.gap = 1.1; y -= 0.12; if stone and n != "hut" and n != "hut2": z = maxf(z, -11.0)
			var w: float = {"hut": 4.2, "hut2": 4.2, "banyan": 6.5}.get(n, 0.0); r.x += w; x = r.x - w * 0.5; y = _y(x, z) - 0.12
	if is_lake(x) and z < -4.7:
		if r.n == "tree" and z > -10.0: return
		if r.n == "low": n = "lotus" if rng.randf() < 0.65 else "taro"; o.shadow = false; r.x += 1.5
		y = WATER - 0.05
	var room: float = {"tree": 1.6, "low": 0.7, "edge": 0.4}.get(r.n, -99.0); if in_gap(x, room + (2.4 if n.begins_with("hut") or n == "arch" else 0.0)): return
	if n in ["lamp", "hut", "hut2"]: o.glow = 1.0
	if r.n == "tree" and z < -10.0: o.tint = Color(0.86, 0.93, 0.95)
	elif r.n in ["low", "tree"]: var v := rng.randf_range(0.92, 1.06); o.tint = Color(v, v * rng.randf_range(0.97, 1.03), v)
	if n in ["hut", "hut2"]: o.flip = false
	var q := Art.piece(n, Places.HIGH.get(n, 1.0) * k, o); q.position = Vector3(x, y, z); add_child(q); bits.append(q)
