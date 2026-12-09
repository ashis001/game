extends Node3D
## Builds the Whispering Grove: terrain, blade grass, forest, rocks, ruins, sky.

const NATURE := "res://assets/nature/"
const TEX := "res://assets/nature/textures/"
const PROPS := "res://assets/props/"

var grass_material: ShaderMaterial
var grass_density := 2.4
var tree_spots: Array[Vector2] = []
var sun: DirectionalLight3D
var env: Environment
var world_env: WorldEnvironment
var quality := 2          # 0 low, 1 medium, 2 high
var lite := false         # Lite preset: even sparser than quality 0
var _mat_cache := {}
var _rng := RandomNumberGenerator.new()
var _bark_mats: Array = []

func build(q) -> void:
	quality = int(q) if typeof(q) == TYPE_INT else (2 if q else 1)
	if Terrain.PATH.is_empty():
		Terrain.generate(Terrain.level)
	_rng.seed = Terrain.seed_value + 4242
	lite = Settings.is_lite()
	grass_density = 0.45 if lite else [0.7, 1.3, 2.2][quality]
	_build_environment()
	_build_terrain()
	_build_forest()
	_build_rocks_and_flora()
	_build_ruins()
	_build_grass()
	if Terrain.land_style == "marsh":
		_build_water()
	_build_bounds()
	if not lite:
		_build_ambient_particles()

# ---------------- sky, light, fog, grading ----------------

func _build_environment() -> void:
	var B: Dictionary = Terrain.biome
	world_env = WorldEnvironment.new()
	env = Environment.new()
	var sky_mat := ShaderMaterial.new()
	sky_mat.shader = load("res://shaders/sky.gdshader")
	sky_mat.set_shader_parameter("top_color", B["sky_top"])
	sky_mat.set_shader_parameter("horizon_color", B["sky_horizon"])
	sky_mat.set_shader_parameter("ground_color", B["ground"])
	sky_mat.set_shader_parameter("sun_tint", B["sun_color"])
	sky_mat.set_shader_parameter("cloud_cover", B["clouds"])
	sky_mat.set_shader_parameter("night", B["night"])
	var cn := NoiseTexture2D.new()
	cn.width = 256
	cn.height = 256
	cn.seamless = true
	cn.generate_mipmaps = true
	var cfn := FastNoiseLite.new()
	cfn.frequency = 0.012
	cfn.fractal_octaves = 4
	cn.noise = cfn
	sky_mat.set_shader_parameter("cloud_noise", cn)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	sky.process_mode = Sky.PROCESS_MODE_QUALITY if quality >= 2 else Sky.PROCESS_MODE_INCREMENTAL
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = B["ambient"]
	env.ambient_light_sky_contribution = 0.9
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	# filmic AgX tonemapping (keeps highlights from clipping like a real camera)
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.05 if B["night"] < 0.5 else 1.25
	env.tonemap_white = 6.0
	env.glow_enabled = quality >= 1
	env.glow_normalized = true
	env.glow_intensity = 0.65
	env.glow_strength = 1.0
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 0.9
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
	for i in 7:
		env.set_glow_level(i, 1.0 if i in [1, 2, 3, 4] else 0.0)
	# depth fog + aerial perspective
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_EXPONENTIAL
	env.fog_light_color = B["fog_color"]
	env.fog_light_energy = 1.0
	env.fog_sun_scatter = 0.35
	# a touch more haze on lighter presets hides where distant scenery stops drawing
	env.fog_density = B["fog_density"] * (1.6 if lite else [1.35, 1.15, 1.0][quality])
	env.fog_sky_affect = 0.35
	env.fog_aerial_perspective = 0.35
	env.fog_height = -2.0
	env.fog_height_density = 0.06
	# volumetric fog = light shafts through the canopy (Forward+ only, ignored on mobile)
	env.volumetric_fog_enabled = quality >= 2
	env.volumetric_fog_density = B["vol_fog"]
	env.volumetric_fog_albedo = B["fog_color"].lightened(0.3)
	env.volumetric_fog_anisotropy = 0.65
	env.volumetric_fog_length = 48.0
	env.volumetric_fog_detail_spread = 1.5
	env.volumetric_fog_sky_affect = 0.0
	env.volumetric_fog_ambient_inject = 0.25
	env.volumetric_fog_temporal_reprojection_enabled = true
	# contact shadows / ambient occlusion
	env.ssao_enabled = quality >= 2
	env.ssao_radius = 1.4
	env.ssao_intensity = 2.2
	env.ssao_power = 1.6
	env.ssao_detail = 0.6
	env.ssao_light_affect = 0.15
	env.ssil_enabled = false
	# studio colour grade
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.06
	env.adjustment_saturation = 1.08
	env.adjustment_color_correction = make_lut(B["grade"])
	world_env.environment = env
	var ca := CameraAttributesPractical.new()
	ca.dof_blur_far_enabled = quality >= 2
	ca.dof_blur_far_distance = 38.0
	ca.dof_blur_far_transition = 28.0
	ca.dof_blur_amount = 0.05
	world_env.camera_attributes = ca
	add_child(world_env)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(B["sun_pitch"], B["sun_yaw"], 0)
	sun.light_color = B["sun_color"]
	sun.light_energy = B["sun_energy"]
	sun.light_angular_distance = 0.8
	sun.light_volumetric_fog_energy = 1.6
	sun.shadow_enabled = bool(Settings.get_opt("shadows"))
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.2
	sun.shadow_blur = 1.2
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if quality >= 2 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_blend_splits = quality >= 2
	sun.directional_shadow_max_distance = 60.0 if quality >= 2 else 38.0
	add_child(sun)
	RenderingServer.directional_shadow_atlas_set_size(4096 if quality >= 2 else 2048, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM if quality >= 2 else RenderingServer.SHADOW_QUALITY_SOFT_LOW)
	# soft fill light from the opposite side so shadowed faces keep form (studio "bounce")
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-20, B["sun_yaw"] + 180.0, 0)
	fill.light_color = B["sky_top"].lerp(Color.WHITE, 0.4)
	fill.light_energy = 0.28
	fill.light_specular = 0.0
	fill.shadow_enabled = false
	add_child(fill)

## Builds a 3D colour-grading LUT (filmic S-curve + split toning) for a named look.
static func make_lut(look: String) -> ImageTexture3D:
	var N := 16
	var shadows := Color(0.0, 0.0, 0.0)
	var highs := Color(0.0, 0.0, 0.0)
	var sat := 1.0
	var curve := 0.18
	match look:
		"warm":
			shadows = Color(-0.02, 0.01, 0.04); highs = Color(0.05, 0.02, -0.04); sat = 1.06
		"sunset":
			shadows = Color(-0.01, -0.01, 0.06); highs = Color(0.08, 0.02, -0.06); sat = 1.1; curve = 0.22
		"night":
			shadows = Color(-0.02, 0.02, 0.07); highs = Color(-0.02, 0.03, 0.06); sat = 0.85; curve = 0.2
		"cold":
			shadows = Color(-0.02, 0.0, 0.05); highs = Color(0.01, 0.02, 0.03); sat = 0.9; curve = 0.14
	var imgs: Array[Image] = []
	for bi in N:
		var img := Image.create(N, N, false, Image.FORMAT_RGB8)
		for gi in N:
			for ri in N:
				var c := Color(ri / float(N - 1), gi / float(N - 1), bi / float(N - 1))
				var l := c.r * 0.2126 + c.g * 0.7152 + c.b * 0.0722
				# S-curve contrast around mid grey
				var r: float = c.r + curve * (c.r - 0.5) * (1.0 - abs(c.r - 0.5) * 2.0)
				var g: float = c.g + curve * (c.g - 0.5) * (1.0 - abs(c.g - 0.5) * 2.0)
				var b: float = c.b + curve * (c.b - 0.5) * (1.0 - abs(c.b - 0.5) * 2.0)
				var o := Color(r, g, b)
				var nl := o.r * 0.2126 + o.g * 0.7152 + o.b * 0.0722
				o = Color(nl, nl, nl).lerp(o, sat)
				var ws: float = clamp(1.0 - l * 2.0, 0.0, 1.0)
				var wh: float = clamp(l * 2.0 - 1.0, 0.0, 1.0)
				o.r += shadows.r * ws + highs.r * wh
				o.g += shadows.g * ws + highs.g * wh
				o.b += shadows.b * ws + highs.b * wh
				img.set_pixel(ri, gi, Color(clamp(o.r, 0, 1), clamp(o.g, 0, 1), clamp(o.b, 0, 1)))
		imgs.append(img)
	var t := ImageTexture3D.new()
	t.create(Image.FORMAT_RGB8, N, N, N, false, imgs)
	return t

# ---------------- terrain ----------------

func _build_terrain() -> void:
	var n := Terrain.HALF * 2 + 1
	var heights := PackedFloat32Array()
	heights.resize(n * n)
	for zi in n:
		for xi in n:
			heights[zi * n + xi] = Terrain.height(float(xi - Terrain.HALF), float(zi - Terrain.HALF))
	var mat := _terrain_material()
	# the ground is cut into 30 m tiles: off-screen tiles are skipped, and a light only
	# re-draws the few tiles it reaches instead of the whole island
	var T := 30
	var z0 := 0
	while z0 < n - 1:
		var x0 := 0
		while x0 < n - 1:
			var x1 := mini(x0 + T, n - 1)
			var z1 := mini(z0 + T, n - 1)
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var w := x1 - x0 + 1
			for zi in range(z0, z1 + 1):
				for xi in range(x0, x1 + 1):
					var x := float(xi - Terrain.HALF)
					var z := float(zi - Terrain.HALF)
					# smooth normal from neighbouring heights (identical on both sides of a tile seam)
					var hl := heights[zi * n + maxi(xi - 1, 0)]
					var hr := heights[zi * n + mini(xi + 1, n - 1)]
					var hd := heights[maxi(zi - 1, 0) * n + xi]
					var hu := heights[mini(zi + 1, n - 1) * n + xi]
					st.set_normal(Vector3(hl - hr, 2.0, hd - hu).normalized())
					st.set_color(Color(Terrain.path_mask(x, z), Terrain.arena_mask(x, z), 0, 1))
					st.set_uv(Vector2(x, z) * 0.1)
					st.add_vertex(Vector3(x, heights[zi * n + xi], z))
			for zi in z1 - z0:
				for xi in x1 - x0:
					var i := zi * w + xi
					st.add_index(i)
					st.add_index(i + 1)
					st.add_index(i + w)
					st.add_index(i + 1)
					st.add_index(i + w + 1)
					st.add_index(i + w)
			var mi := MeshInstance3D.new()
			mi.mesh = st.commit()
			mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mi)
			x0 = x1
		z0 += T

	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var hm := HeightMapShape3D.new()
	hm.map_width = n
	hm.map_depth = n
	hm.map_data = heights
	cs.shape = hm
	body.add_child(cs)
	add_child(body)

func _terrain_material() -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	var cheap := quality == 0
	mat.shader = load("res://shaders/terrain_low.gdshader" if cheap else "res://shaders/terrain.gdshader")
	var nt := NoiseTexture2D.new()
	nt.width = 256
	nt.height = 256
	nt.seamless = true
	nt.generate_mipmaps = true
	var fn := FastNoiseLite.new()
	fn.frequency = 0.02
	nt.noise = fn
	mat.set_shader_parameter("noise_tex", nt)
	mat.set_shader_parameter("rock_tex", load(TEX + "Rocks.png"))
	if cheap:
		var Bc: Dictionary = Terrain.biome
		for k in [["grass_a", "ground_a"], ["grass_b", "ground_b"], ["dirt_a", "dirt_a"], ["dirt_b", "dirt_b"]]:
			mat.set_shader_parameter(k[0], Bc[k[1]])
		mat.set_shader_parameter("wet", 0.35 if Bc["night"] > 0.5 else 0.0)
		return mat
	var nn := NoiseTexture2D.new()
	nn.width = 256
	nn.height = 256
	nn.seamless = true
	nn.as_normal_map = true
	nn.bump_strength = 6.0
	nn.generate_mipmaps = true
	var nfn := FastNoiseLite.new()
	nfn.frequency = 0.08
	nfn.fractal_octaves = 3
	nn.noise = nfn
	mat.set_shader_parameter("detail_normal", nn)
	var Bm: Dictionary = Terrain.biome
	mat.set_shader_parameter("grass_a", Bm["ground_a"])
	mat.set_shader_parameter("grass_b", Bm["ground_b"])
	mat.set_shader_parameter("dirt_a", Bm["dirt_a"])
	mat.set_shader_parameter("dirt_b", Bm["dirt_b"])
	mat.set_shader_parameter("wet", 0.35 if Bm["night"] > 0.5 else 0.0)
	return mat

# ---------------- materials for Quaternius models ----------------

func _foliage_mat(tex_name: String, tint := Color.WHITE) -> ShaderMaterial:
	var key := "fol_" + tex_name + str(tint)
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/foliage.gdshader")
	m.set_shader_parameter("albedo_tex", load(TEX + tex_name))
	m.set_shader_parameter("tint", tint)
	_mat_cache[key] = m
	return m

func _std_mat(tex_name: String, tint := Color.WHITE) -> StandardMaterial3D:
	var key := "std_" + tex_name + str(tint)
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(TEX + tex_name)
	m.albedo_color = tint
	m.roughness = 0.9
	if tex_name.contains("Bark"):
		m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
		m.distance_fade_min_distance = 1.2
		m.distance_fade_max_distance = 2.6
	_mat_cache[key] = m
	return m

func _material_for(surface_name: String, family: String) -> Material:
	var s := surface_name.to_lower()
	if s.contains("bark") or s.contains("trunk") or s.contains("wood"):
		return _std_mat(("PineTree_Bark.png" if family == "pine" else "NormalTree_Bark.png"), Color(0.85, 0.8, 0.75) if family != "dead" else Color(0.55, 0.5, 0.48))
	if s.contains("rock"):
		return _std_mat("Rocks.png", Color(0.82, 0.9, 0.78))
	if s.contains("flower"):
		return _foliage_mat("Flowers.png")
	if s.contains("grass"):
		return _foliage_mat("Grass.png")
	if s.contains("leaves") or s.contains("leaf") or s.contains("bush"):
		match family:
			"pine":
				return _foliage_mat("PineTree_Leaves.png", Terrain.biome["pine"])
			"bush":
				return _foliage_mat("Bush_Leaves.png", Terrain.biome["bush"])
			_:
				return _foliage_mat("NormalTree_Leaves.png", Terrain.biome["leaf"])
	return _std_mat("Rocks.png", Color(0.6, 0.55, 0.5))

func _prepared_mesh(model: String, family: String) -> Mesh:
	var key := "mesh_" + model
	if _mat_cache.has(key):
		return _mat_cache[key]
	var scene: Node = load(NATURE + model + ".fbx").instantiate()
	var src: MeshInstance3D = scene.find_children("*", "MeshInstance3D", true, false)[0]
	var mesh: Mesh = src.mesh.duplicate()
	for i in mesh.get_surface_count():
		var old := mesh.surface_get_material(i)
		mesh.surface_set_material(i, _material_for(old.resource_name if old else "", family))
	scene.free()
	_mat_cache[key] = mesh
	return mesh

## Scatter instances in map tiles so the GPU only draws tiles that are on screen and
## within `range_end` metres (one giant MultiMesh is never culled: it always covers the view).
func _scatter(mesh: Mesh, xforms: Array, shadows: bool, range_end: float, cell := 24.0) -> void:
	var cells := {}
	for x in xforms:
		var t: Transform3D = x
		var key := Vector2i(floori(t.origin.x / cell), floori(t.origin.z / cell))
		if not cells.has(key):
			cells[key] = []
		cells[key].append(t)
	for key in cells:
		var center := Vector3((key.x + 0.5) * cell, 0, (key.y + 0.5) * cell)
		var local: Array = []
		for x in cells[key]:
			var t: Transform3D = x
			t.origin -= center
			local.append(t)
		var mmi := _multimesh(mesh, local, shadows)
		mmi.position = center
		mmi.visibility_range_end = range_end
		mmi.visibility_range_end_margin = 4.0

## How far (metres) each kind of scenery is drawn, per graphics preset.
func _range(kind: String) -> float:
	var r: Dictionary = {"tree": [62.0, 85.0, 130.0], "rock": [48.0, 70.0, 110.0], "bush": [30.0, 42.0, 60.0], "flower": [20.0, 28.0, 40.0]}
	return r[kind][quality] * (0.75 if lite else 1.0)

func _multimesh(mesh: Mesh, xforms: Array, shadows := true) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)
	return mmi

func _placement_ok(p: Vector2, min_path: float, min_spacing: float) -> bool:
	if Terrain.path_distance(p) < min_path:
		return false
	if Terrain.clearing_blend(p) > 0.05 or Terrain.wet(p):
		return false
	for t in tree_spots:
		if t.distance_squared_to(p) < min_spacing * min_spacing:
			return false
	return true

# ---------------- forest ----------------

func _build_forest() -> void:
	var families := {
		"NormalTree_1": "normal", "NormalTree_2": "normal", "NormalTree_3": "normal",
		"PineTree_1": "pine", "PineTree_2": "pine", "PineTree_3": "pine",
		"DeadTree_1": "dead", "DeadTree_2": "dead",
	}
	var buckets := {}
	for k in families:
		buckets[k] = []
	var keys: Array = families.keys()
	var body := StaticBody3D.new()
	add_child(body)
	var attempts := 0
	while attempts < 9000 and tree_spots.size() < 520:
		attempts += 1
		var p := Vector2(_rng.randf_range(-86, 86), _rng.randf_range(-86, 86))
		var edge: float = max(abs(p.x), abs(p.y))
		var spacing: float = 3.2 if edge > 60.0 else 4.6
		if not _placement_ok(p, 4.2, spacing):
			continue
		tree_spots.append(p)
		var model: String
		var r := _rng.randf()
		var dead: float = Terrain.biome["dead_trees"] + (0.2 if p.y < -40.0 else 0.0)
		if r < dead:
			model = keys[6 + _rng.randi() % 2]
		elif _rng.randf() < Terrain.biome["pines"]:
			model = keys[3 + _rng.randi() % 3]
		else:
			model = keys[_rng.randi() % 3]
		var s := _rng.randf_range(0.85, 1.45)
		var basis := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * s)
		var pos := Terrain.ground(p) - Vector3(0, 0.15, 0)
		buckets[model].append(Transform3D(basis, pos))
		if edge < Terrain.PLAY_HALF + 4.0:
			var cs := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = 0.38 * s
			cyl.height = 5.0
			cs.shape = cyl
			cs.position = pos + Vector3(0, 2.4, 0)
			body.add_child(cs)
	for model in buckets:
		if buckets[model].size() > 0:
			_scatter(_prepared_mesh(model, families[model]), buckets[model], true, _range("tree"), 28.0)

func _build_rocks_and_flora() -> void:
	var body := StaticBody3D.new()
	add_child(body)
	var rock_buckets := {"Rock_1": [], "Rock_2": [], "Rock_3": [], "Rock_4": []}
	var flora := {"Bush": [], "Bush_Large": [], "Bush_Flowers": [], "Flower_1_Clump": [], "Flower_3_Clump": [], "Plant_1": []}
	var rk: Array = rock_buckets.keys()
	for i in 260:
		var p := Vector2(_rng.randf_range(-80, 80), _rng.randf_range(-80, 80))
		if Terrain.path_distance(p) < 3.0 or Terrain.arena_mask(p.x, p.y) > 0.0 or Terrain.wet(p):
			continue
		var big := _rng.randf() < 0.3
		var s := _rng.randf_range(1.6, 3.4) if big else _rng.randf_range(0.6, 1.3)
		var basis := Basis(Vector3.UP, _rng.randf() * TAU).rotated(Vector3.RIGHT, _rng.randf_range(-0.2, 0.2)).scaled(Vector3.ONE * s)
		var pos := Terrain.ground(p) - Vector3(0, 0.1 * s, 0)
		rock_buckets[rk[_rng.randi() % rk.size()]].append(Transform3D(basis, pos))
		if big and max(abs(p.x), abs(p.y)) < Terrain.PLAY_HALF:
			var cs := CollisionShape3D.new()
			var sph := SphereShape3D.new()
			sph.radius = 0.42 * s
			cs.shape = sph
			cs.position = pos + Vector3(0, 0.25 * s, 0)
			body.add_child(cs)
	for k in rock_buckets:
		_scatter(_prepared_mesh(k, "rock"), rock_buckets[k], true, _range("rock"))

	var fk: Array = flora.keys()
	for i in 900:
		var p := Vector2(_rng.randf_range(-74, 74), _rng.randf_range(-74, 74))
		if Terrain.path_distance(p) < 2.2 or Terrain.arena_mask(p.x, p.y) > 0.0 or Terrain.wet(p):
			continue
		var k: String = fk[_rng.randi() % fk.size()]
		var s := _rng.randf_range(0.8, 1.5)
		var basis := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * s)
		flora[k].append(Transform3D(basis, Terrain.ground(p)))
	for k in flora:
		var fam := "bush" if k.begins_with("Bush") or k.begins_with("Plant") else "flower"
		_scatter(_prepared_mesh(k, fam), flora[k], k.begins_with("Bush") and quality >= 2, _range(fam), 20.0)

# ---------------- ruins / boss arena ----------------

func _fit(node: Node3D, target_h: float) -> void:
	var aabb := AABB()
	var first := true
	for m in node.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var a: AABB = mi.transform * mi.get_aabb()
		aabb = a if first else aabb.merge(a)
		first = false
	if aabb.size.y > 0.01:
		node.scale = Vector3.ONE * (target_h / aabb.size.y)

func spawn_prop(file: String, pos: Vector3, yaw: float, target_h: float, collide := Vector3.ZERO) -> Node3D:
	var n: Node3D = load(PROPS + file).instantiate()
	add_child(n)
	_fit(n, target_h)
	if not file.begins_with("torch") and not file.begins_with("banner") and not file.begins_with("chest"):
		_tint_prop(n, Color(0.6, 0.64, 0.58))
	n.position = pos
	n.rotation.y = yaw
	if collide != Vector3.ZERO:
		var b := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = collide
		cs.shape = box
		cs.position = Vector3(0, collide.y * 0.5, 0)
		b.add_child(cs)
		b.position = pos
		b.rotation.y = yaw
		add_child(b)
	return n

## Marsh maps: one big shallow water sheet (a single draw call) tinted to the biome's sky.
func _build_water() -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(Terrain.HALF * 2, Terrain.HALF * 2)
	mi.mesh = pm
	var m := StandardMaterial3D.new()
	var sky: Color = Terrain.biome["sky_horizon"]
	m.albedo_color = Color(sky.r * 0.35, sky.g * 0.45, sky.b * 0.55, 0.78)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.metallic = 0.3
	m.roughness = 0.08
	m.specular = 0.9
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position.y = Terrain.WATER_LEVEL
	add_child(mi)

func _build_ruins() -> void:
	var c: Vector2 = Terrain.CLEARINGS["arena"][0]
	var ring := 15.5
	for i in 14:
		var a := TAU * float(i) / 14.0
		if abs(wrapf(a - PI * 0.5, -PI, PI)) < 0.45:
			continue
		var p := c + Vector2(cos(a), sin(a)) * ring
		var g := Terrain.ground(p)
		if i % 3 == 1:
			spawn_prop("wall_broken.glb", g - Vector3(0, 0.2, 0), -a + PI * 0.5, 3.4, Vector3(4.0, 3.0, 1.0))
		else:
			spawn_prop("pillar_decorated.glb", g - Vector3(0, 0.1, 0), _rng.randf() * TAU, 4.8, Vector3(1.2, 4.5, 1.2))
	for i in 4:
		var a := TAU * (float(i) + 0.5) / 4.0
		var p := c + Vector2(cos(a), sin(a)) * 11.5
		var g := Terrain.ground(p)
		spawn_prop("torch_lit.glb", g, 0.0, 2.2)
		var light := OmniLight3D.new()
		light.light_color = Color(1.0, 0.55, 0.2)
		light.light_energy = 2.2
		light.omni_range = 7.0
		light.position = g + Vector3(0, 2.4, 0)
		add_child(light)
		var fire := CPUParticles3D.new()
		fire.amount = 14
		fire.lifetime = 0.6
		fire.direction = Vector3.UP
		fire.spread = 15.0
		fire.initial_velocity_min = 0.6
		fire.initial_velocity_max = 1.2
		fire.gravity = Vector3(0, 0.6, 0)
		fire.scale_amount_min = 0.08
		fire.scale_amount_max = 0.16
		var fm := StandardMaterial3D.new()
		fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fm.albedo_color = Color(1.0, 0.6, 0.2)
		fm.emission_enabled = true
		fm.emission = Color(1.0, 0.45, 0.1)
		fm.emission_energy_multiplier = 3.0
		fm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		fm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		fm.albedo_texture = soft_dot()
		fm.vertex_color_use_as_albedo = true
		var q := QuadMesh.new()
		q.size = Vector2(1, 1)
		q.material = fm
		fire.mesh = q
		fire.color_ramp = _fade_ramp(Color(1, 0.8, 0.3), Color(1, 0.2, 0.05, 0))
		fire.position = g + Vector3(0, 2.15, 0)
		add_child(fire)
	for i in 3:
		var a := PI * 1.5 + (float(i) - 1.0) * 0.5
		var p := c + Vector2(cos(a), sin(a)) * 17.0
		spawn_prop("banner_red.glb", Terrain.ground(p), -a - PI * 0.5, 3.6)
	# ruined gate at the secret grove, hiding treasure
	var sc: Vector2 = Terrain.CLEARINGS["secret"][0]
	for i in 5:
		var a := TAU * float(i) / 5.0 + 0.3
		var p := sc + Vector2(cos(a), sin(a)) * 6.0
		spawn_prop("pillar_decorated.glb", Terrain.ground(p) - Vector3(0, 0.3, 0), _rng.randf() * TAU, 3.6, Vector3(1.0, 3.5, 1.0))

static var _dot: GradientTexture2D

static func soft_dot() -> GradientTexture2D:
	if _dot:
		return _dot
	_dot = GradientTexture2D.new()
	_dot.fill = GradientTexture2D.FILL_RADIAL
	_dot.fill_from = Vector2(0.5, 0.5)
	_dot.fill_to = Vector2(1.0, 0.5)
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	_dot.gradient = g
	_dot.width = 64
	_dot.height = 64
	return _dot

func _tint_prop(node: Node, tint: Color) -> void:
	for m in node.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(i)
			if mat is StandardMaterial3D:
				var d: StandardMaterial3D = mat.duplicate()
				d.albedo_color = d.albedo_color * tint
				mi.set_surface_override_material(i, d)

func _fade_ramp(a: Color, b: Color) -> Gradient:
	var g := Gradient.new()
	g.set_color(0, a)
	g.set_color(1, b)
	return g

# ---------------- grass ----------------

func _clump_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := RandomNumberGenerator.new()
	r.seed = 9
	var blades := 14
	for b in blades:
		var ang := r.randf() * TAU
		var off := Vector2(r.randf_range(-0.48, 0.48), r.randf_range(-0.48, 0.48))
		var hgt := r.randf_range(0.3, 0.72)
		var wid := r.randf_range(0.022, 0.04)
		var lean := r.randf_range(0.05, 0.25)
		var dir := Vector3(cos(ang), 0, sin(ang))
		var side := Vector3(-dir.z, 0, dir.x)
		var dry := 1.0 if r.randf() < 0.18 else 0.0
		var col := Color(dry, 0, 0, r.randf())
		var base := Vector3(off.x, 0, off.y)
		var nrm := dir
		var pts := [
			[base - side * wid, 0.0], [base + side * wid, 0.0],
			[base - side * wid * 0.7 + Vector3(0, hgt * 0.5, 0) + dir * lean * 0.25 * hgt, 0.5],
			[base + side * wid * 0.7 + Vector3(0, hgt * 0.5, 0) + dir * lean * 0.25 * hgt, 0.5],
			[base + Vector3(0, hgt, 0) + dir * lean * hgt, 1.0],
		]
		var tris := [[0, 1, 2], [1, 3, 2], [2, 3, 4]]
		for t in tris:
			for idx in t:
				st.set_color(col)
				st.set_normal(nrm)
				st.set_uv(Vector2(0.5, pts[idx][1]))
				st.add_vertex(pts[idx][0])
	st.index()
	return st.commit()

func _build_grass() -> void:
	grass_material = ShaderMaterial.new()
	grass_material.shader = load("res://shaders/grass.gdshader")
	var nt := NoiseTexture2D.new()
	nt.width = 128
	nt.height = 128
	nt.seamless = true
	var fn := FastNoiseLite.new()
	fn.frequency = 0.03
	nt.noise = fn
	grass_material.set_shader_parameter("wind_noise", nt)
	grass_material.set_shader_parameter("base_color", Terrain.biome["grass_base"])
	grass_material.set_shader_parameter("mid_color", Terrain.biome["grass_mid"])
	grass_material.set_shader_parameter("tip_color", Terrain.biome["grass_tip"])
	# blades shrink away just before their tile stops drawing, so there is no visible pop
	var g_range: float = 15.0 if lite else [24.0, 30.0, 36.0][quality]
	grass_material.set_shader_parameter("fade_start", g_range * 0.6)
	grass_material.set_shader_parameter("fade_end", g_range - 1.0)
	var mesh := _clump_mesh()
	mesh.surface_set_material(0, grass_material)
	var chunk := 12.0
	var lim := Terrain.PLAY_HALF + 6.0
	var cx := -lim
	while cx < lim:
		var cz := -lim
		while cz < lim:
			var xforms: Array = []
			var count := int(chunk * chunk * grass_density)
			for i in count:
				var x := cx + _rng.randf() * chunk
				var z := cz + _rng.randf() * chunk
				var pm := Terrain.path_mask(x, z)
				if pm > 0.35 or Terrain.arena_mask(x, z) > 0.1:
					continue
				if Terrain.normal_at(x, z).y < 0.8 or (Terrain.land_style == "marsh" and Terrain.height(x, z) < Terrain.WATER_LEVEL + 0.1):
					continue
				var s := _rng.randf_range(0.75, 1.3) * (1.0 - pm) * (1.0 - Terrain.clearing_blend(Vector2(x, z)) * 0.35)
				var basis := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(s, s * _rng.randf_range(0.85, 1.25), s))
				xforms.append(Transform3D(basis, Vector3(x, Terrain.height(x, z) - 0.03, z)))
			if xforms.size() > 0:
				var center := Vector3(cx + chunk * 0.5, 0, cz + chunk * 0.5)
				for i in xforms.size():
					xforms[i].origin -= center
				var mmi := _multimesh(mesh, xforms, false)
				mmi.position = center
				mmi.visibility_range_end = 15.0 if lite else [24.0, 30.0, 36.0][quality]
			cz += chunk
		cx += chunk

func set_player_position(p: Vector3) -> void:
	if grass_material:
		grass_material.set_shader_parameter("player_pos", p)

# ---------------- bounds ----------------

func _build_bounds() -> void:
	var body := StaticBody3D.new()
	# invisible map-edge walls live on layer 3 so they stop characters but never
	# pull the camera's spring arm in (the arm only collides with layer 1)
	body.collision_layer = 4
	body.collision_mask = 0
	add_child(body)
	var L := Terrain.PLAY_HALF
	for d in [Vector3(L, 0, 0), Vector3(-L, 0, 0), Vector3(0, 0, L), Vector3(0, 0, -L)]:
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(1, 60, L * 2.2) if d.x != 0 else Vector3(L * 2.2, 60, 1)
		cs.shape = box
		cs.position = d
		body.add_child(cs)

# ---------------- ambient particles (follow the camera) ----------------

var ambient: CPUParticles3D

func _build_ambient_particles() -> void:
	var B: Dictionary = Terrain.biome
	var kind: String = B["particle"]
	var p := CPUParticles3D.new()
	p.name = "Ambient"
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(18, 6, 18)
	var q := QuadMesh.new()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = soft_dot()
	m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	m.distance_fade_min_distance = 0.6
	m.distance_fade_max_distance = 2.5
	var col: Color = B["motes"]
	match kind:
		"pollen":
			p.amount = 140
			p.lifetime = 9.0
			p.direction = Vector3(1, 0.2, 0.3)
			p.spread = 60
			p.initial_velocity_min = 0.1
			p.initial_velocity_max = 0.4
			p.gravity = Vector3(0, -0.02, 0)
			p.scale_amount_min = 0.02
			p.scale_amount_max = 0.045
			col.a = 0.55
			m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		"leaves":
			p.amount = 90
			p.lifetime = 7.0
			p.direction = Vector3(0.6, -1, 0.2)
			p.spread = 25
			p.initial_velocity_min = 0.6
			p.initial_velocity_max = 1.2
			p.gravity = Vector3(0.25, -0.35, 0.1)
			p.angular_velocity_min = -180
			p.angular_velocity_max = 180
			p.scale_amount_min = 0.08
			p.scale_amount_max = 0.14
			m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
			m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
			m.albedo_texture = _leaf_tex()
			col = Color(1.0, 0.55, 0.2, 1.0)
		"fireflies":
			p.amount = 70
			p.lifetime = 6.0
			p.direction = Vector3(0, 1, 0)
			p.spread = 180
			p.initial_velocity_min = 0.1
			p.initial_velocity_max = 0.35
			p.gravity = Vector3.ZERO
			p.scale_amount_min = 0.05
			p.scale_amount_max = 0.09
			p.emission_box_extents = Vector3(18, 2.5, 18)
			m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			col = Color(col.r * 3.0, col.g * 3.0, col.b * 3.0, 1.0)
		"snow":
			p.amount = 260
			p.lifetime = 6.0
			p.direction = Vector3(0.2, -1, 0.1)
			p.spread = 15
			p.initial_velocity_min = 0.8
			p.initial_velocity_max = 1.4
			p.gravity = Vector3(0.1, -0.4, 0)
			p.scale_amount_min = 0.025
			p.scale_amount_max = 0.05
			col.a = 0.85
	if quality == 0:
		p.amount = int(p.amount * 0.5)
	p.preprocess = p.lifetime
	var ramp := Gradient.new()
	ramp.set_color(0, Color(col, 0.0))
	ramp.add_point(0.2, col)
	ramp.add_point(0.8, col)
	ramp.set_color(ramp.get_point_count() - 1, Color(col, 0.0))
	p.color_ramp = ramp
	q.material = m
	p.mesh = q
	add_child(p)
	p.emitting = true
	ambient = p

func _leaf_tex() -> GradientTexture2D:
	var t := GradientTexture2D.new()
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.95, 0.75)
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.add_point(0.75, Color(0.8, 0.8, 0.8, 1))
	g.set_color(g.get_point_count() - 1, Color(1, 1, 1, 0))
	t.gradient = g
	t.width = 32
	t.height = 32
	return t

func follow_camera(cam_pos: Vector3) -> void:
	if ambient:
		ambient.global_position = cam_pos

# ---------------- level-end portal ----------------

func build_portal(pos: Vector3) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.global_position = pos
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.25
	tm.outer_radius = 1.5
	tm.rings = 48
	tm.ring_segments = 12
	ring.mesh = tm
	ring.material_override = Fx.glow_material(Color(0.45, 0.8, 1.0), 5.0)
	ring.rotation.x = PI * 0.5
	ring.position.y = 1.7
	n.add_child(ring)
	var disc := MeshInstance3D.new()
	var dm := SphereMesh.new()
	dm.radius = 1.3
	dm.height = 2.6
	disc.mesh = dm
	disc.scale = Vector3(1, 1, 0.08)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	sm.albedo_color = Color(0.3, 0.6, 1.0, 0.55)
	sm.albedo_texture = soft_dot()
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	disc.material_override = sm
	disc.position.y = 1.7
	n.add_child(disc)
	var l := OmniLight3D.new()
	l.light_color = Color(0.45, 0.75, 1.0)
	l.light_energy = 3.0
	l.omni_range = 9.0
	l.position.y = 1.7
	n.add_child(l)
	var sp := Fx.trail_particles(Color(0.5, 0.85, 1.0))
	sp.amount = 50
	sp.lifetime = 1.4
	sp.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	sp.emission_ring_axis = Vector3(0, 0, 1)
	sp.emission_ring_radius = 1.4
	sp.emission_ring_inner_radius = 1.2
	sp.emission_ring_height = 0.1
	sp.gravity = Vector3(0, 0.6, 0)
	sp.position.y = 1.7
	n.add_child(sp)
	sp.emitting = true
	n.scale = Vector3.ONE * 0.01
	var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector3.ONE, 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var spin := ring.create_tween().set_loops()
	spin.tween_property(ring, "rotation:z", TAU, 4.0).from(0.0)
	return n
