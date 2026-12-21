class_name StoryStage
extends Node3D
## The film's world at run time: loads the baked castle and valley, dresses them with
## trees, grass, fire and weather, and turns the golden evening into the burning night.

const A := "res://assets/story/"
const SUN_FROM := Vector3(-0.72, 0.52, 0.50)
const VIOLET := Color(0.65, 0.25, 1.0)

var env: Environment
var sun: DirectionalLight3D
var sky: ShaderMaterial
var land: Node3D                 # everything that disappears during the fall and the void shot
var rift: Node3D
var embers: CPUParticles3D
var petals: CPUParticles3D
var night := 0.0
var _stone: ShaderMaterial
var _glass: ShaderMaterial
var _ground: ShaderMaterial
var _fires: Node3D
var _birds: Array[Node3D] = []
var _wall_tower: Node3D
var _rift_mats: Array = []
var _rift_light: OmniLight3D
var _beam: MeshInstance3D
var _lut_day: ImageTexture3D
var _lut_night: ImageTexture3D
var _t := 0.0
var lite := false
var light := false               # Lite and Smooth phones: fewer trees and blades, no tree shadows
var _puff: ImageTexture
var rich := false                # a machine that can afford volumetric light

func _ready() -> void:
	lite = Settings.is_lite()
	light = lite or int(Settings.get_opt("quality")) == 0
	rich = not Settings.mobile and not light
	_puff = Fx._puff_tex()           # made once, up front: building it mid-scene would stutter
	land = Node3D.new()
	add_child(land)
	_build_light()
	_build_land()
	_build_plants()
	_build_air()
	mood(0.0)

func _process(d: float) -> void:
	_t += d
	for i in _birds.size():
		var b := _birds[i]
		var a := _t * 0.10 + float(b.get_meta("a"))
		var r: float = b.get_meta("r")
		b.position = Vector3(sin(a) * r, float(b.get_meta("y")) + sin(_t * 0.7 + i) * 1.5, -25 + cos(a) * r)
		b.rotation = Vector3(0, a + PI * 0.5, -0.25)

# ---------------- light and weather ----------------

func _build_light() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	sky = ShaderMaterial.new()
	sky.shader = load("res://shaders/sky.gdshader")
	var cn := NoiseTexture2D.new()
	cn.width = 256
	cn.height = 256
	cn.seamless = true
	var fn := FastNoiseLite.new()
	fn.frequency = 0.012
	cn.noise = fn
	sky.set_shader_parameter("cloud_noise", cn)
	var sk := Sky.new()
	sk.sky_material = sky
	sk.radiance_size = Sky.RADIANCE_SIZE_32
	sk.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY
	env.sky = sk
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_sky_contribution = 0.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_white = 7.0
	env.glow_enabled = not lite
	env.glow_intensity = 0.6
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 1.05
	env.fog_enabled = true
	env.fog_aerial_perspective = 0.35
	env.fog_sun_scatter = 0.12
	env.fog_sky_affect = 0.0
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.05
	if rich:
		env.ssao_enabled = true
		env.ssao_radius = 1.4
		env.ssao_intensity = 2.0
		env.volumetric_fog_enabled = true
		env.volumetric_fog_length = 90.0
		env.volumetric_fog_anisotropy = 0.65
		env.volumetric_fog_ambient_inject = 0.1
	if not lite:
		var W = load("res://scripts/world.gd")
		_lut_day = W.make_lut("warm")
		_lut_night = W.make_lut("inferno")
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	add_child(sun)
	sun.look_at_from_position(SUN_FROM, Vector3.ZERO)
	sun.shadow_enabled = bool(Settings.get_opt("shadows"))
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if rich else DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_blur = 1.4
	sun.light_angular_distance = 0.6 if rich else 0.0
	shadow_reach(60.0)
	Toon.setup_level(SUN_FROM, Color(0.9, 0.66, 0.5), 0.003, Color(1.0, 0.80, 0.55), Color(0.66, 0.62, 0.84))

func shadow_reach(m: float) -> void:
	sun.directional_shadow_max_distance = m

## 0 = golden evening, 1 = the night the castle burns.
func mood(k: float) -> void:
	night = k
	var mix := func(a: Color, b: Color) -> Color: return a.lerp(b, k)
	sky.set_shader_parameter("top_color", mix.call(Color(0.10, 0.27, 0.64), Color(0.02, 0.02, 0.06)))
	sky.set_shader_parameter("horizon_color", mix.call(Color(0.98, 0.74, 0.55), Color(0.40, 0.12, 0.07)))
	sky.set_shader_parameter("ground_color", mix.call(Color(0.40, 0.32, 0.26), Color(0.06, 0.03, 0.05)))
	sky.set_shader_parameter("sun_tint", mix.call(Color(1.0, 0.70, 0.40), Color(0.45, 0.20, 0.42)))
	sky.set_shader_parameter("cloud_cover", lerpf(0.50, 0.78, k))
	env.fog_light_color = mix.call(Color(0.78, 0.70, 0.74), Color(0.20, 0.08, 0.08))
	env.fog_density = lerpf(0.0011, 0.0075, k)
	env.ambient_light_color = mix.call(Color(0.60, 0.70, 0.95), Color(0.31, 0.35, 0.60))
	env.ambient_light_energy = lerpf(0.75, 0.6, k)
	env.tonemap_exposure = lerpf(1.12, 1.22, k)
	if rich:
		env.volumetric_fog_density = lerpf(0.0022, 0.011, k)
		env.volumetric_fog_albedo = mix.call(Color(1.0, 0.86, 0.7), Color(0.55, 0.42, 0.5))
	if not lite:
		env.adjustment_color_correction = _lut_day if k < 0.5 else _lut_night
	sun.light_color = mix.call(Color(1.0, 0.82, 0.58), Color(0.52, 0.62, 1.0))
	sun.light_energy = lerpf(2.5, 0.95, k)
	for m in [_stone, _glass, _ground]:
		if m:
			m.set_shader_parameter("night", k)
	for m in Toon._cache.values():    # characters carry their own copy of fog and rim colours
		m.set_shader_parameter("fog_color", env.fog_light_color)
		m.set_shader_parameter("fog_density", env.fog_density * 0.5)
		m.set_shader_parameter("rim_color", mix.call(Color(1.0, 0.80, 0.55), Color(1.0, 0.50, 0.28)))
		if m.next_pass:
			m.next_pass.set_shader_parameter("fog_color", env.fog_light_color)

func night_falls(time: float) -> void:
	create_tween().tween_method(mood, night, 1.0, time)
	petals.emitting = false
	for b in _birds:
		b.visible = false

# ---------------- the land ----------------

func _mat(path: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(path)
	return m

func _mesh(m: Mesh, shadows := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	if not shadows:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	land.add_child(mi)
	return mi

func _dress(m: ArrayMesh) -> ArrayMesh:
	var cloth := _mat("res://shaders/story_cloth.gdshader")
	for i in m.get_surface_count():
		m.surface_set_material(i, {"stone": _stone, "glass": _glass, "cloth": cloth}[m.surface_get_name(i)])
	return m

func _build_land() -> void:
	_stone = _mat("res://shaders/story_stone.gdshader")
	_glass = _mat("res://shaders/story_window.gdshader")
	_ground = _mat("res://shaders/story_ground.gdshader")
	var nt := NoiseTexture2D.new()
	nt.width = 256
	nt.height = 256
	nt.seamless = true
	nt.generate_mipmaps = true
	var fn := FastNoiseLite.new()
	fn.frequency = 0.02
	nt.noise = fn
	_ground.set_shader_parameter("noise_tex", nt)
	var g := _mesh(load(A + "land.res"), false)
	g.material_override = _ground
	_mesh(_dress(load(A + "castle.res")))
	_wall_tower = _mesh(_dress(load(A + "fallen_tower.res")))
	_wall_tower.position = StorySet.FALL_AT
	var lake := PlaneMesh.new()
	lake.size = Vector2(700, 700)
	var w := _mesh(lake, false)
	w.material_override = _mat("res://shaders/story_water.gdshader")
	w.position = Vector3(0, -19.5, -30)
	# the village below the gate
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var spots: Array = []
	while spots.size() < 26:
		var p := Vector2(rng.randf_range(-62, 62), rng.randf_range(44, 108))
		if absf(p.x) < 7.0 or StorySet.height(p.x, p.y) < -18.6:
			continue
		if spots.all(func(q): return (q.origin as Vector3).distance_to(Vector3(p.x, q.origin.y, p.y)) > 10.5):
			spots.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), Vector3(p.x, StorySet.height(p.x, p.y), p.y)))
	_many(_dress(load(A + "house.res")), spots)

func _many(m: Mesh, xf: Array, shadows := true) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	if not shadows:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	land.add_child(mi)
	return mi

func _build_plants() -> void:
	var W: Node3D = load("res://scripts/world.gd").new()     # borrowed for its plant meshes, never added
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	var kinds := ["Tree_4_A", "Tree_4_B", "Tree_4_C", "Tree_1_A", "Tree_2_B", "Tree_3_A"]
	var bins := {}
	for k in kinds:
		bins[k] = []
	var want := (200 if lite else 300) if light else 620
	for i in want:
		var a := rng.randf() * TAU
		var r := rng.randf_range(52, 190)
		var p := Vector2(sin(a) * r, cos(a) * r - 14.0)
		var h := StorySet.height(p.x, p.y)
		if h < -18.8 or h > 30.0 or (absf(p.x) < 9.0 and p.y > 0.0) or (p.y > 40.0 and p.y < 112.0 and absf(p.x) < 60.0 and rng.randf() < 0.75):
			continue
		# pines climb the hills, broadleaf trees keep to the valley
		var k: String = kinds[rng.randi() % 3] if rng.randf() < 0.45 + h * 0.03 else kinds[3 + rng.randi() % 3]
		bins[k].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(1.5, 2.5)), Vector3(p.x, h - 0.3, p.y)))
	for d in [[-20, -13], [-21, -3], [-21, 17], [20, -12], [21, -2], [19, 12], [21, 17]]:
		bins[kinds[3 + rng.randi() % 3]].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(1.2, 1.6)), Vector3(d[0], -0.1, d[1])))
	for k in kinds:
		if not bins[k].is_empty():
			var pine: bool = k.begins_with("Tree_4")
			var m: Mesh = W._kk_mesh(k, "pine" if pine else "tree")
			for s in m.get_surface_count():
				var sm := m.surface_get_material(s) as ShaderMaterial
				sm.set_shader_parameter("leaf_tint", Color(0.16, 0.34, 0.17) if pine else Color(0.46, 0.55, 0.15))
				sm.set_shader_parameter("near_fade", 0.5)
			_many(m, bins[k], not light)
	# lawn inside the walls: blades and wild flowers
	var gm := _mat("res://shaders/grass.gdshader")
	var nt := NoiseTexture2D.new()
	nt.width = 128
	nt.height = 128
	nt.seamless = true
	gm.set_shader_parameter("wind_noise", nt)
	gm.set_shader_parameter("base_color", Color(0.09, 0.17, 0.03))
	gm.set_shader_parameter("mid_color", Color(0.26, 0.40, 0.08))
	gm.set_shader_parameter("tip_color", Color(0.66, 0.70, 0.24))
	gm.set_shader_parameter("fade_start", 34.0)
	gm.set_shader_parameter("fade_end", 48.0)
	var near: Array = []
	var far: Array = []
	for i in ((1800 if lite else 3200) if light else 9000):
		var p := Vector2(rng.randf_range(-24, 24), rng.randf_range(-17.5, 22))
		var rd := p.length()
		if rd < 8.2 or absf(p.x) < 3.1 or (absf(p.x) < 7.2 and p.y < -12.0):
			continue
		var s := rng.randf_range(0.6, 1.15)
		(near if rd < 15.0 and not light else far).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.8, 1.3), s)), Vector3(p.x, -0.05, p.y)))
	for pair in [[near, false], [far, true]]:
		if not pair[0].is_empty():
			var m: ArrayMesh = W._clump_mesh(pair[1])
			m.surface_set_material(0, gm)
			_many(m, pair[0], false)
	for k in ["Flower_1_Clump", "Flower_3_Clump"]:
		var xs: Array = []
		for i in (30 if light else 110):
			var a := rng.randf() * TAU
			var p := Vector2(sin(a), cos(a)) * rng.randf_range(8.8, 19.0)
			if absf(p.x) > 3.6 and p.y > -12.0:
				xs.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.9, 1.5)), Vector3(p.x, 0, p.y)))
		_many(W._prepared_mesh(k, "flower"), xs, false)
	W.free()

# ---------------- air: birds, petals, embers, smoke, fire ----------------

func _drift(mat: Material, size: Vector2, amount: int, life: float, box: Vector3) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = size
	q.material = mat
	p.mesh = q
	p.amount = amount
	p.lifetime = life
	p.preprocess = life
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = box
	p.gravity = Vector3.ZERO
	p.angular_velocity_min = -120.0
	p.angular_velocity_max = 120.0
	p.angle_max = 360.0
	p.particle_flag_rotate_y = true
	land.add_child(p)
	return p

func _build_air() -> void:
	var pm := StandardMaterial3D.new()
	pm.albedo_color = Color(1.0, 0.72, 0.74)
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	petals = _drift(pm, Vector2(0.055, 0.04), 40 if lite else 130, 8.0, Vector3(16, 4, 12))
	petals.position = Vector3(-6, 5, 1)
	petals.direction = Vector3(1, -0.25, 0.2)
	petals.spread = 25.0
	petals.initial_velocity_min = 0.7
	petals.initial_velocity_max = 1.6
	petals.gravity = Vector3(0, -0.12, 0)
	embers = _drift(_spark_mat(), Vector2(0.09, 0.09), 70 if lite else 240, 5.0, Vector3(16, 1, 16))
	embers.position = Vector3(0, 0.5, 2)
	embers.direction = Vector3(0.3, 1, 0)
	embers.spread = 30.0
	embers.initial_velocity_min = 0.8
	embers.initial_velocity_max = 2.4
	embers.emitting = false
	embers.visible = false
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.0, 1.0]:
		for q in [[Vector3(0, 0, -0.25), 0.0], [Vector3(0.9 * s, 0.0, -0.05), 1.0], [Vector3(0, 0, 0.25), 0.0]]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(q[1], 0))
			st.add_vertex(q[0])
	var bm := st.commit()
	var sh := Shader.new()
	sh.code = "shader_type spatial;render_mode unshaded,cull_disabled;void vertex(){VERTEX.y+=UV.x*sin(TIME*8.0+MODEL_MATRIX[3].y*3.0)*0.45;}void fragment(){ALBEDO=vec3(0.10,0.09,0.12);}"
	var bmat := ShaderMaterial.new()
	bmat.shader = sh
	for i in 14:
		var b := _mesh(bm, false)
		b.material_override = bmat
		b.set_meta("a", i * 0.09 + (2.4 if i % 2 else 0.0))
		b.set_meta("r", 44.0 + (i * 7) % 11)
		b.set_meta("y", 34.0 + (i * 5) % 13)
		b.scale = Vector3.ONE * 1.3
		_birds.append(b)
	for s in [-1.0, 1.0]:
		for z in StorySet.BRAZIERS:
			var f: Node3D = load("res://scripts/fire.gd").new().setup(0.75, false, 1.6 if z > 0.0 and z < 12.0 and not lite else 0.0)
			land.add_child(f)
			f.position = Vector3(4.7 * s, 1.9, z)

func _spark_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_texture = Fx.glow_dot()
	m.albedo_color = Color(4.0, 1.5, 0.35)
	m.disable_fog = true
	return m

## Warm ash from the burning roofs, falling like snow.
func _ash() -> void:
	var m := _spark_mat()
	m.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	m.albedo_color = Color(0.45, 0.40, 0.42, 0.8)
	var p := _drift(m, Vector2(0.05, 0.05), 60 if lite else 200, 7.0, Vector3(14, 4, 14))
	p.position = Vector3(0, 5, 4)
	p.direction = Vector3(0.4, -1, 0.1)
	p.initial_velocity_min = 0.4
	p.initial_velocity_max = 0.9

func _plume(pos: Vector3, size: float, age := 8.0) -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = _puff
	m.billboard_keep_scale = true
	m.disable_fog = true
	var p := CPUParticles3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	q.material = m
	p.mesh = q
	p.amount = 12 if light else 34
	p.lifetime = 8.0
	p.preprocess = age
	p.direction = Vector3(0.35, 1, 0.1)
	p.spread = 9.0
	p.gravity = Vector3(0.5, 0.2, 0)
	p.initial_velocity_min = size * 0.55
	p.initial_velocity_max = size * 0.8
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = size * 0.2
	p.angle_max = 360.0
	p.angular_velocity_max = 14.0
	p.scale_amount_min = size * 1.3
	p.scale_amount_max = size * 2.0
	var cv := Curve.new()
	cv.add_point(Vector2(0, 0.35))
	cv.add_point(Vector2(1, 1.0))
	p.scale_amount_curve = cv
	var g := Gradient.new()
	g.set_color(0, Color(1.0, 0.36, 0.10, 0.0))
	g.set_color(1, Color(0.10, 0.08, 0.10, 0.0))
	g.add_point(0.08, Color(0.60, 0.25, 0.14, 0.42))
	g.add_point(0.30, Color(0.34, 0.16, 0.12, 0.55))
	g.add_point(0.7, Color(0.15, 0.10, 0.12, 0.4))
	p.color_ramp = g
	_fires.add_child(p)
	p.position = pos

## The castle catches fire.
func burn() -> void:
	if _fires:
		return
	_fires = Node3D.new()
	land.add_child(_fires)
	# [place, flame height, light]
	for f in [[Vector3(-4.5, 22.5, -20.5), 6.0, 0.0], [Vector3(5.0, 23.0, -20.6), 5.0, 0.0], [Vector3(-14, 14, -26.6), 7.5, 5.0], [Vector3(14.5, 14, -26.6), 6.0, 5.0],
			[Vector3(10.2, 27, -18.4), 5.0, 0.0], [Vector3(-19, 20, -25.4), 5.0, 0.0], [Vector3(-11.5, 0, -13.5), 2.6, 3.0], [Vector3(12.5, 0, -9.0), 2.2, 3.0],
			[Vector3(-13, 0, 9), 2.4, 3.0], [Vector3(14, 0, 13), 2.4, 0.0], [Vector3(3, 48, -34), 6.0, 0.0]]:
		var n: Node3D = load("res://scripts/fire.gd").new().setup(f[1], false, 0.0 if lite else f[2])
		_fires.add_child(n)
		n.position = f[0]
		for q in n.find_children("*", "MeshInstance3D", true, false):     # large flames stay orange
			if q.mesh is QuadMesh and q.mesh.material is ShaderMaterial:
				q.mesh.material.set_shader_parameter("intensity", 0.55)
	for p in [[Vector3(-9, 22, -28), 7.0], [Vector3(11, 22, -28), 6.0], [Vector3(2, 48, -38), 6.5], [Vector3(-24, 8, 4), 5.0]]:
		_plume(p[0], p[1])
	_ash()
	embers.visible = true
	embers.emitting = true

## A stretch of the wall gives way.
func topple() -> void:
	var t := create_tween().set_parallel(true)
	t.tween_property(_wall_tower, "rotation", Vector3(-0.34, 0.1, -0.42), 2.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_property(_wall_tower, "position:y", -19.0, 2.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).set_delay(0.45)
	get_tree().create_timer(0.7).timeout.connect(func():
		for k in 3:
			_plume(StorySet.FALL_AT + Vector3(3.5, 0.5, -6 + k * 5), 6.0, 0.9))
	for i in 9:
		get_tree().create_timer(0.1 + i * 0.22).timeout.connect(func():
			var at := StorySet.FALL_AT + Vector3(randf_range(1, 6), randf_range(0, 3), randf_range(-5, 5))
			Fx.dust(at, 12, 5.5, 5.0)
			Fx.debris(at + Vector3(0, 3, 0), 12, 9.0)
			Fx.sparks(at + Vector3(0, 4, 0), Color(1.0, 0.5, 0.15), 14, 8.0, 0.2))

# ---------------- the rift ----------------

## The sky tears first, high over the gate; then the wound reaches the ground.
func tear_sky(at: Vector3, radius: float) -> void:
	rift = Node3D.new()
	add_child(rift)
	rift.position = at
	_rift_quad(Vector3(0, radius * 0.92, 0), radius * 2.5, Vector3(0, PI, 0), 1.0)
	var eye := Vector3(0, 50, 62)      # the wound in the sky, leaning over the castle
	_rift_quad(eye, 92.0, Vector3(0.62, PI, 0), 0.5)
	var c := CylinderMesh.new()
	c.top_radius = 7.0
	c.bottom_radius = 1.4
	c.height = eye.length()
	c.cap_top = false
	c.cap_bottom = false
	c.radial_segments = 24
	_beam = MeshInstance3D.new()
	_beam.mesh = c
	var sh := Shader.new()
	sh.code = "shader_type spatial;render_mode unshaded,blend_add,cull_disabled,depth_draw_never,shadows_disabled;uniform float k=0.0;void fragment(){float f=pow(abs(dot(normalize(NORMAL),normalize(VIEW))),2.5);float s=0.6+0.4*sin(UV.x*50.0+TIME*3.0)*sin(UV.x*23.0-TIME*2.0+UV.y*6.0);ALBEDO=vec3(0.50,0.20,1.0)*f*s*k*(0.35+UV.y*0.4);}"
	var m := ShaderMaterial.new()
	m.shader = sh
	_beam.material_override = m
	_beam.position = eye * 0.5 + Vector3(0, radius * 0.4, 0)
	_beam.rotation.x = atan2(eye.z, eye.y)
	rift.add_child(_beam)
	_rift_light = OmniLight3D.new()
	_rift_light.light_color = VIOLET
	_rift_light.omni_range = 18.0
	_rift_light.position = Vector3(0, radius * 0.9, -1.5)
	_rift_light.light_energy = 0.0
	rift.add_child(_rift_light)
	_open(1, 0.85, 1.2)
	get_tree().create_timer(0.9).timeout.connect(func():
		_open(0, 0.8, 0.8)
		create_tween().tween_property(_rift_light, "light_energy", 7.0, 0.6))
	create_tween().tween_method(func(v: float): m.set_shader_parameter("k", v), 0.0, 1.0, 0.9).set_delay(0.6)

func _rift_quad(pos: Vector3, size: float, rot: Vector3, spin: float) -> void:
	var q := QuadMesh.new()
	q.size = Vector2.ONE * size
	var m := _mat("res://shaders/story_rift.gdshader")
	m.set_shader_parameter("color", VIOLET)
	m.set_shader_parameter("spin", spin)
	m.set_shader_parameter("open", 0.0)
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.material_override = m
	mi.position = pos
	mi.rotation = rot
	rift.add_child(mi)
	_rift_mats.append(m)

func _open(i: int, to: float, time: float) -> void:
	var m: ShaderMaterial = _rift_mats[i]
	create_tween().tween_method(func(v: float): m.set_shader_parameter("open", v), float(m.get_shader_parameter("open")), to, time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func close_rift(to: float, time: float) -> void:
	_open(0, to, time)
	_open(1, to * 0.6, time)

## A bolt somewhere in the sky: the whole castle is lit for a blink.
func lightning(at: Vector3, cam_pos: Vector3) -> void:
	var pts: Array = Fx._bolt_points(at + Vector3(randf_range(-14, 14), 90, 0), at, 14, 4.5)
	var mi := MeshInstance3D.new()
	mi.mesh = Fx._bolt_mesh(pts, 0.55, cam_pos)
	mi.material_override = Fx.glow_material(Color(0.75, 0.70, 1.0), 7.0)
	(mi.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	add_child(mi)
	var base := sun.light_energy
	var amb := env.ambient_light_energy
	sun.light_energy = base + 2.6
	env.ambient_light_energy = amb + 0.7
	var t := create_tween()
	t.tween_interval(0.07)
	t.tween_callback(func(): mi.visible = false; sun.light_energy = base)
	t.tween_interval(0.06)
	t.tween_callback(func(): mi.visible = true; sun.light_energy = base + 1.8)
	t.tween_interval(0.09)
	t.tween_callback(mi.queue_free)
	t.tween_property(sun, "light_energy", base, 0.35)
	t.parallel().tween_property(env, "ambient_light_energy", amb, 0.35)
