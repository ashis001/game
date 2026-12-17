extends Node3D
const FIRE := preload("res://scripts/fire.gd")
## Builds the Whispering Grove: terrain, blade grass, forest, rocks, ruins, sky.

const NATURE := "res://assets/nature/"
const TEX := "res://assets/nature/textures/"
const PROPS := "res://assets/props/"
const KF := "res://assets/kaykit_forest/"
const KM := "res://assets/kaykit_medieval/"
## KayKit Forest Nature Pack (CC0) models by role.
const KK_TREES := ["Tree_1_A", "Tree_1_B", "Tree_1_C", "Tree_2_A", "Tree_2_B", "Tree_2_C", "Tree_2_D", "Tree_3_A", "Tree_3_B", "Tree_3_C"]
const KK_PINES := ["Tree_4_A", "Tree_4_B", "Tree_4_C"]
const KK_DEAD := ["Tree_Bare_1_B", "Tree_Bare_1_C", "Tree_Bare_2_B", "Tree_Bare_2_C"]
const KK_ROCKS_SMALL := ["Rock_1_D", "Rock_1_E", "Rock_2_B", "Rock_2_C", "Rock_3_A", "Rock_3_C", "Rock_3_E", "Rock_3_F"]
const KK_ROCKS_BIG := ["Rock_1_G", "Rock_1_H", "Rock_1_J", "Rock_1_K", "Rock_2_E", "Rock_2_G", "Rock_3_G", "Rock_3_J", "Rock_3_K", "Rock_3_M"]
const KK_BUSHES := ["Bush_1_C", "Bush_1_D", "Bush_1_E", "Bush_2_B", "Bush_2_C", "Bush_2_D", "Bush_3_A", "Bush_3_B", "Bush_4_B", "Bush_4_C", "Bush_4_D"]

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
var destruct: Node3D                # breakable scenery (scripts/destruct.gd)
var _cs_at := {}                    # collider of each scattered tree/rock, by its base position

func _okey(p: Vector3) -> Vector3i:
	return Vector3i(roundi(p.x * 10.0), roundi(p.y * 10.0), roundi(p.z * 10.0))

## Loot from broken scenery goes through the game's normal drops.
func game_drop(kind: String, amount: int, pos: Vector3) -> void:
	var g := get_parent()
	if g and g.has_method("_drop"):
		g._drop(kind, amount, pos)

func build(q) -> void:
	quality = int(q) if typeof(q) == TYPE_INT else (2 if q else 1)
	if Terrain.PATH.is_empty():
		Terrain.generate(Terrain.level)
	_rng.seed = Terrain.seed_value + 4242
	lite = Settings.is_lite()
	# a full lawn on every preset: more clumps, short draw distance keeps phones and tablets smooth
	grass_density = 1.3 if lite else [2.2, 2.6, 3.0][quality]
	grass_density *= Terrain.biome.get("grass", 1.0)
	destruct = load("res://scripts/destruct.gd").new()
	destruct.world = self
	add_child(destruct)
	_build_environment()
	_build_terrain()
	_build_forest()
	_build_rocks_and_flora()
	_build_ruins()
	_build_theme_props()
	_build_grass()
	if Terrain.land_style == "marsh":
		_build_water()
	_build_bounds()
	_build_fires()
	_build_ground_smoke()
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
	sky_mat.set_shader_parameter("night", B.get("sky_night", B["night"]))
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
	# less flat fill light: shapes and shadows read, the sky still tints the shade
	env.ambient_light_energy = B["ambient"] * 0.7
	env.ambient_light_sky_contribution = 0.95
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	# filmic AgX tonemapping (keeps highlights from clipping like a real camera)
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.15 if B["night"] < 0.5 else 1.3
	env.tonemap_white = 6.0
	env.glow_enabled = quality >= 1
	env.glow_normalized = true
	env.glow_intensity = 0.75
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
	env.ssao_enabled = quality >= 1
	env.ssao_radius = 1.4
	env.ssao_intensity = 2.6
	env.ssao_power = 1.6
	env.ssao_detail = 0.6
	env.ssao_light_affect = 0.15
	env.ssil_enabled = false
	# studio colour grade
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 1.02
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
	sun.light_energy = B["sun_energy"] * 1.12
	sun.light_angular_distance = 0.8
	sun.light_volumetric_fog_energy = 1.6
	sun.shadow_enabled = bool(Settings.get_opt("shadows"))
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.2
	sun.shadow_blur = 1.2
	# stylized characters read this level's light: rim from the sky glow, shadows tinted by the sky
	var sky_h: Color = B["sky_horizon"]
	var rim := sky_h.lerp(Color(1.0, 0.96, 0.88), 0.55).lightened(0.15)
	if B["night"] > 0.5:
		rim = Color(0.62, 0.8, 1.0)
	var shadow_tint := Color(0.74, 0.72, 0.84).lerp(B["sky_top"], 0.12)
	var sky_top: Color = B["sky_top"]
	var ground_c: Color = B["ground_b"]
	Toon.setup_level(Basis.from_euler(Vector3(deg_to_rad(B["sun_pitch"]), deg_to_rad(B["sun_yaw"]), 0.0)).z, B["fog_color"], env.fog_density, rim, shadow_tint, sky_top.lerp(sky_h, 0.4).lightened(0.2), ground_c.lerp(B["dirt_b"], 0.5))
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
		# bright open-world grades: lifted shadows, rich colour, gentle contrast
		"vivid":
			shadows = Color(0.0, 0.02, 0.05); highs = Color(0.03, 0.02, -0.02); sat = 1.22; curve = 0.12
		"golden":
			shadows = Color(0.0, 0.01, 0.05); highs = Color(0.06, 0.03, -0.04); sat = 1.18; curve = 0.12
		"dusk":
			shadows = Color(0.02, 0.0, 0.07); highs = Color(0.04, 0.02, 0.03); sat = 1.12; curve = 0.1
		"inferno":
			# deep cool shadows against the fire so the lava and embers pop instead of everything going orange
			shadows = Color(-0.02, -0.01, 0.06); highs = Color(0.05, 0.0, -0.05); sat = 1.05; curve = 0.24
		"crisp":
			shadows = Color(-0.01, 0.02, 0.06); highs = Color(0.02, 0.02, 0.03); sat = 1.08; curve = 0.1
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

## KayKit nature material: one shared atlas; leaves get the biome colour, wind and a
## near-camera fade (rocks never fade, so they stay solid to the touch and the eye).
func _kk_mat(role: String) -> ShaderMaterial:
	var key := "kk_" + role
	if _mat_cache.has(key):
		return _mat_cache[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/kaykit_nature.gdshader")
	m.set_shader_parameter("albedo_tex", load(KF + "forest_texture.png"))
	var leaf: Color = Terrain.biome["leaf"]
	match role:
		"pine":
			leaf = Terrain.biome["pine"]
		"bush":
			leaf = Terrain.biome["bush"]
	m.set_shader_parameter("leaf_tint", leaf)
	var night: float = Terrain.biome.get("night", 0.0)
	m.set_shader_parameter("bark_tint", Color(0.58, 0.5, 0.46) if role == "dead" else Color(0.82, 0.72, 0.66))
	m.set_shader_parameter("rock_tint", Color(0.92, 0.95, 0.9).lerp(Color(0.7, 0.78, 0.85), night))
	if role == "rock":
		# rocks dissolve only when the camera is almost inside them
		m.set_shader_parameter("near_fade", 1.8)
		m.set_shader_parameter("fade_leaves_only", 0.0)
		m.set_shader_parameter("sway", 0.0)
	elif role == "bush":
		m.set_shader_parameter("sway", 0.03)
		m.set_shader_parameter("near_fade", 2.8)
	elif role == "dead":
		m.set_shader_parameter("sway", 0.02)
	_mat_cache[key] = m
	return m

func _kk_mesh(model: String, role: String) -> Mesh:
	var key := "kkmesh_" + model + role
	if _mat_cache.has(key):
		return _mat_cache[key]
	var scene: Node = load(KF + model + "_Color1.gltf").instantiate()
	var src: MeshInstance3D = scene.find_children("*", "MeshInstance3D", true, false)[0]
	var mesh: Mesh = src.mesh.duplicate()
	for i in mesh.get_surface_count():
		mesh.surface_set_material(i, _kk_mat(role))
	scene.free()
	_mat_cache[key] = mesh
	return mesh

## Scatter instances in map tiles so the GPU only draws tiles that are on screen and
## within `range_end` metres (one giant MultiMesh is never culled: it always covers the view).
func _scatter(mesh: Mesh, xforms: Array, shadows: bool, range_end: float, cell := 24.0, breakable := "", look := {}) -> void:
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
		if breakable != "" and destruct:
			var i := 0
			for x in cells[key]:
				var t: Transform3D = x
				if max(abs(t.origin.x), abs(t.origin.z)) < Terrain.PLAY_HALF + 6.0:
					destruct.register_instance(breakable, mesh, mmi, i, t, _cs_at.get(_okey(t.origin)), look)
				i += 1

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
	var buckets := {}
	var roles := {}
	for k in KK_TREES:
		roles[k] = "tree"
	for k in KK_PINES:
		roles[k] = "pine"
	for k in KK_DEAD:
		roles[k] = "dead"
	for k in roles:
		buckets[k] = []
	var body := StaticBody3D.new()
	add_child(body)
	var attempts := 0
	var forest_cap := int(520 * Terrain.biome.get("forest", 1.0))
	while attempts < 9000 and tree_spots.size() < forest_cap:
		attempts += 1
		var p := Vector2(_rng.randf_range(-86, 86), _rng.randf_range(-86, 86))
		var edge: float = max(abs(p.x), abs(p.y))
		var spacing: float = 3.4 if edge > 60.0 else 4.8
		if not _placement_ok(p, 4.2, spacing):
			continue
		tree_spots.append(p)
		var model: String
		var dead: float = Terrain.biome["dead_trees"] + (0.2 if p.y < -40.0 else 0.0)
		if _rng.randf() < dead:
			model = KK_DEAD[_rng.randi() % KK_DEAD.size()]
		elif _rng.randf() < Terrain.biome["pines"]:
			model = KK_PINES[_rng.randi() % KK_PINES.size()]
		else:
			model = KK_TREES[_rng.randi() % KK_TREES.size()]
		# big trees ring the map edge; the play area gets the smaller, readable ones
		var s := _rng.randf_range(0.9, 1.25) * (1.15 if edge > 60.0 else 1.0)
		var basis := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * s)
		var pos := Terrain.ground(p) - Vector3(0, 0.15, 0)
		buckets[model].append(Transform3D(basis, pos))
		if edge < Terrain.PLAY_HALF + 4.0:
			var cs := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = 0.36 * s
			cyl.height = 5.0
			cs.shape = cyl
			cs.position = pos + Vector3(0, 2.4, 0)
			body.add_child(cs)
			_cs_at[_okey(pos)] = cs
	for model in buckets:
		if buckets[model].size() > 0:
			var look := {"leaf": Terrain.biome["pine"] if roles[model] == "pine" else Terrain.biome["leaf"]}
			if roles[model] == "dead":
				look = {"leaf": Color(0.5, 0.4, 0.3), "stump": Color(0.36, 0.3, 0.26)}
			_scatter(_kk_mesh(model, roles[model]), buckets[model], true, _range("tree"), 28.0, "tree", look)

func _build_rocks_and_flora() -> void:
	var body := StaticBody3D.new()
	add_child(body)
	var rock_buckets := {}
	for k in KK_ROCKS_SMALL + KK_ROCKS_BIG:
		rock_buckets[k] = []
	var flora := {"Flower_1_Clump": [], "Flower_3_Clump": []}
	for k in KK_BUSHES:
		flora[k] = []
	for i in 260:
		var p := Vector2(_rng.randf_range(-80, 80), _rng.randf_range(-80, 80))
		if Terrain.path_distance(p) < 3.0 or Terrain.arena_mask(p.x, p.y) > 0.0 or Terrain.wet(p):
			continue
		var big := _rng.randf() < 0.3
		var k: String = KK_ROCKS_BIG[_rng.randi() % KK_ROCKS_BIG.size()] if big else KK_ROCKS_SMALL[_rng.randi() % KK_ROCKS_SMALL.size()]
		var s := _rng.randf_range(0.75, 1.1) if big else _rng.randf_range(0.7, 1.3)
		var basis := Basis(Vector3.UP, _rng.randf() * TAU).rotated(Vector3.RIGHT, _rng.randf_range(-0.12, 0.12)).scaled(Vector3.ONE * s)
		var pos := Terrain.ground(p) - Vector3(0, 0.12 * s, 0)
		rock_buckets[k].append(Transform3D(basis, pos))
		if big and max(abs(p.x), abs(p.y)) < Terrain.PLAY_HALF:
			var aabb := _kk_mesh(k, "rock").get_aabb()
			var cs := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = 0.4 * max(aabb.size.x, aabb.size.z) * s
			cyl.height = aabb.size.y * s
			cs.shape = cyl
			cs.position = pos + Vector3(0, cyl.height * 0.5, 0)
			body.add_child(cs)
			_cs_at[_okey(pos)] = cs
	for k in rock_buckets:
		if rock_buckets[k].size() > 0:
			_scatter(_kk_mesh(k, "rock"), rock_buckets[k], true, _range("rock"), 24.0, "rock_big" if k in KK_ROCKS_BIG else "rock_small")

	var fk: Array = flora.keys()
	for i in 900:
		var p := Vector2(_rng.randf_range(-74, 74), _rng.randf_range(-74, 74))
		if Terrain.path_distance(p) < 2.2 or Terrain.arena_mask(p.x, p.y) > 0.0 or Terrain.wet(p):
			continue
		var k: String = fk[_rng.randi() % fk.size()]
		var s := _rng.randf_range(0.8, 1.5) if not k.begins_with("Bush") else _rng.randf_range(0.7, 1.15)
		var basis := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * s)
		flora[k].append(Transform3D(basis, Terrain.ground(p)))
	for k in flora:
		if flora[k].is_empty():
			continue
		if k.begins_with("Bush"):
			_scatter(_kk_mesh(k, "bush"), flora[k], quality >= 2, _range("bush"), 20.0, "bush", {"leaf": Terrain.biome["bush"]})
		else:
			_scatter(_prepared_mesh(k, "flower"), flora[k], false, _range("flower"), 20.0, "flower", {"leaf": Color(1.0, 0.75, 0.85)})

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

## KayKit Medieval Hexagon Pack (CC0) building or prop, at the pack's own proportions:
## one hex tile = `KM_SCALE` metres, so a barrel stays barrel-sized beside a house.
const KM_SCALE := 4.6
func spawn_kk(file: String, parent: Node3D, local_pos: Vector3, yaw: float, collide := true, scale_mul := 1.0) -> Node3D:
	var n: Node3D = load(KM + file + ".gltf").instantiate()
	parent.add_child(n)
	n.position = local_pos
	n.rotation.y = yaw
	n.scale = Vector3.ONE * KM_SCALE * scale_mul
	for g in n.find_children("*", "GeometryInstance3D", true, false):
		(g as GeometryInstance3D).visibility_range_end = 90.0
	if collide:
		var aabb := AABB()
		var first := true
		for m in n.find_children("*", "MeshInstance3D", true, false):
			var a: AABB = (m as MeshInstance3D).get_aabb()
			aabb = a if first else aabb.merge(a)
			first = false
		var b := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = aabb.size * 0.88
		cs.shape = box
		cs.position = aabb.get_center()
		b.add_child(cs)
		n.add_child(b)
	return n

## Marsh maps: one animated water sheet (waves, ripples, sky reflection, shore foam).
## Water depth is baked from the terrain into a small texture the shader reads.
func _build_water() -> void:
	const RES := 192
	const MAX_DEPTH := 1.0
	var img := Image.create(RES, RES, false, Image.FORMAT_L8)
	var span := Terrain.HALF * 2.0
	for y in RES:
		for x in RES:
			var p := Vector2(-Terrain.HALF + (x + 0.5) / RES * span, -Terrain.HALF + (y + 0.5) / RES * span)
			var d: float = Terrain.WATER_LEVEL - Terrain.height(p.x, p.y)
			img.set_pixel(x, y, Color(clamp(d / MAX_DEPTH, 0.0, 1.0), 0, 0))
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(span, span)
	pm.subdivide_width = 60 if lite else 140
	pm.subdivide_depth = pm.subdivide_width
	mi.mesh = pm
	var m := ShaderMaterial.new()
	var B := Terrain.biome
	if B.get("theme", "") == "lava":
		_build_lava(mi, pm, m, img, span, MAX_DEPTH)
		return
	m.shader = load("res://shaders/water.gdshader")
	var sky_h: Color = B["sky_horizon"]
	var sky_t: Color = B["sky_top"]
	var leaf: Color = B["leaf"]
	m.set_shader_parameter("sky_color", sky_t.lerp(sky_h, 0.3).lightened(0.25))
	m.set_shader_parameter("shallow_color", B.get("water_shallow", Color(0.24, 0.62, 0.60).lerp(leaf, 0.1)))
	m.set_shader_parameter("deep_color", B.get("water_deep", Color(0.04, 0.26, 0.36).lerp(sky_t, 0.12)))
	m.set_shader_parameter("depth_tex", ImageTexture.create_from_image(img))
	m.set_shader_parameter("map_half", float(Terrain.HALF))
	m.set_shader_parameter("max_depth", MAX_DEPTH)
	m.set_shader_parameter("lite", lite)
	for k in ["ripple_a", "ripple_b"]:
		var nt := NoiseTexture2D.new()
		var fn := FastNoiseLite.new()
		fn.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		fn.frequency = 0.03 if k == "ripple_a" else 0.05
		fn.seed = 11 if k == "ripple_a" else 29
		nt.noise = fn
		nt.seamless = true
		nt.as_normal_map = true
		nt.bump_strength = 6.0
		nt.width = 256
		nt.height = 256
		nt.generate_mipmaps = true
		m.set_shader_parameter(k, nt)
	var foam := NoiseTexture2D.new()
	var ffn := FastNoiseLite.new()
	ffn.frequency = 0.06
	foam.noise = ffn
	foam.seamless = true
	foam.width = 128
	foam.height = 128
	m.set_shader_parameter("foam_noise", foam)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position.y = Terrain.WATER_LEVEL
	add_child(mi)

## Cinder Caldera: the lakes are molten lava (glowing, with heat shimmer embers rising off it).
func _build_lava(mi: MeshInstance3D, pm: PlaneMesh, m: ShaderMaterial, img: Image, span: float, max_depth: float) -> void:
	m.shader = load("res://shaders/lava.gdshader")
	m.set_shader_parameter("depth_tex", ImageTexture.create_from_image(img))
	m.set_shader_parameter("map_half", float(Terrain.HALF))
	m.set_shader_parameter("max_depth", max_depth)
	for k in ["flow_a", "flow_b"]:
		var nt := NoiseTexture2D.new()
		var fn := FastNoiseLite.new()
		fn.noise_type = FastNoiseLite.TYPE_CELLULAR if k == "flow_a" else FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		fn.frequency = 0.05 if k == "flow_a" else 0.04
		fn.seed = 7 if k == "flow_a" else 41
		nt.noise = fn
		nt.seamless = true
		nt.width = 256
		nt.height = 256
		nt.generate_mipmaps = true
		m.set_shader_parameter(k, nt)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position.y = Terrain.WATER_LEVEL + 0.05
	add_child(mi)
	# embers drifting up off the molten lakes, and warm light pooled over them
	var rng := RandomNumberGenerator.new()
	rng.seed = Terrain.seed_value + 77
	var placed := 0
	for i in 400:
		if placed >= (6 if lite else 14):
			break
		var p := Vector2(rng.randf_range(-75, 75), rng.randf_range(-75, 75))
		if Terrain.height(p.x, p.y) > Terrain.WATER_LEVEL - 0.4:
			continue
		placed += 1
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.45, 0.15)
		l.light_energy = 2.2
		l.omni_range = 11.0
		l.position = Vector3(p.x, Terrain.WATER_LEVEL + 1.2, p.y)
		add_child(l)
		if not lite:
			var f: Node3D = FIRE.new().setup(0.9, true, 0.0)
			f.parts = "es"
			f.position = Vector3(p.x, Terrain.WATER_LEVEL, p.y)
			add_child(f)

# ---------------- world themes (water, lava, crystal) ----------------

const THEMES := "res://assets/themes/"
## [prop, count, scale min, scale max, collision radius (0 = walk through), where]
## where: "land" (dry ground off the path), "edge" (scattered right beside the path),
## "shore" (dry or shallow water), "water" (only in the lakes)
const THEME_PROPS := {
	"water": [
		["palm_tree", 150, 0.85, 1.3, 0.4, "land"],
		["sea_rock", 45, 0.7, 1.4, 0.8, "shore"],
		["coral_branch", 70, 0.8, 1.5, 0.0, "shore"],
		["coral_brain", 45, 0.7, 1.4, 0.0, "shore"],
		["kelp", 60, 0.8, 1.3, 0.0, "water"],
		["seashell", 45, 0.6, 1.1, 0.0, "edge"],
		["starfish", 60, 0.7, 1.3, 0.0, "edge"],
		["shipwreck_mast", 4, 1.0, 1.2, 0.5, "shore"],
	],
	"lava": [
		["charred_tree", 130, 0.85, 1.25, 0.4, "land"],
		["obsidian_spire", 45, 0.7, 1.4, 0.9, "land"],
		["lava_boulder", 70, 0.7, 1.4, 0.6, "shore"],
		["magma_crystal", 55, 0.6, 1.3, 0.0, "land"],
		["volcanic_vent", 10, 0.9, 1.3, 1.1, "land"],
		["bone_pile", 45, 0.7, 1.2, 0.0, "edge"],
	],
	"crystal": [
		["crystal_tree", 95, 0.85, 1.25, 0.45, "land"],
		["glow_mushroom", 60, 0.7, 1.3, 0.45, "land"],
		["crystal_cluster", 65, 0.6, 1.3, 0.6, "land"],
		["crystal_shard_small", 110, 0.7, 1.4, 0.0, "edge"],
		["rune_monolith", 12, 0.9, 1.1, 0.8, "land"],
	],
}

## How each themed prop breaks under the sword: [kind, look]. "" = it can't be broken.
const THEME_BREAK := {
	"palm_tree": ["tree", {"leaf": Color(0.36, 0.76, 0.3), "stump": Color(0.62, 0.46, 0.28)}],
	"shipwreck_mast": ["tree", {"leaf": Color(0.92, 0.88, 0.8), "stump": Color(0.5, 0.36, 0.22)}],
	"sea_rock": ["rock_big", {}],
	"coral_branch": ["crystal", {"glow": Color(1.0, 0.5, 0.6), "leaf": Color(1.0, 0.6, 0.65)}],
	"coral_brain": ["crystal", {"glow": Color(0.7, 0.45, 1.0)}],
	"kelp": ["bush", {"leaf": Color(0.3, 0.62, 0.26)}],
	"seashell": ["small", {"leaf": Color(1.0, 0.86, 0.82)}],
	"starfish": ["small", {"leaf": Color(1.0, 0.6, 0.3)}],
	"charred_tree": ["tree", {"leaf": Color(1.0, 0.45, 0.15), "stump": Color(0.13, 0.1, 0.09)}],
	"obsidian_spire": ["rock_big", {}],
	"lava_boulder": ["rock_big", {}],
	"magma_crystal": ["crystal", {"glow": Color(1.0, 0.45, 0.15)}],
	"bone_pile": ["small", {"leaf": Color(0.92, 0.9, 0.82)}],
	"crystal_tree": ["tree", {"leaf": Color(0.6, 0.85, 1.0), "stump": Color(0.42, 0.36, 0.52)}],
	"glow_mushroom": ["tree", {"leaf": Color(0.62, 0.42, 0.95), "stump": Color(0.86, 0.86, 0.8)}],
	"crystal_cluster": ["crystal", {"glow": Color(0.55, 0.8, 1.0)}],
	"crystal_shard_small": ["crystal", {"glow": Color(0.7, 0.6, 1.0)}],
}

func _build_theme_props() -> void:
	var theme: String = Terrain.biome.get("theme", "")
	if not THEME_PROPS.has(theme):
		return
	var body := StaticBody3D.new()
	add_child(body)
	var lights := 0
	for spec in THEME_PROPS[theme]:
		var file: String = THEMES + theme + "/" + spec[0] + ".glb"
		if not ResourceLoader.exists(file):
			continue
		var mesh := _glb_mesh(file)
		var xforms: Array = []
		var want: int = int(spec[1] * (0.6 if lite else 1.0))
		var where: String = spec[5]
		var big: bool = spec[4] > 0.0
		var tries := 0
		while xforms.size() < want and tries < want * 40:
			tries += 1
			var p := Vector2(_rng.randf_range(-84, 84), _rng.randf_range(-84, 84))
			if Terrain.arena_mask(p.x, p.y) > 0.0 or Terrain.clearing_blend(p) > 0.05:
				continue
			var pd := Terrain.path_distance(p)
			var h := Terrain.height(p.x, p.y)
			var wet := Terrain.land_style == "marsh" and h < Terrain.WATER_LEVEL + 0.2
			match where:
				"land":
					if pd < 4.2 or wet:
						continue
				"edge":
					if pd < 2.6 or pd > 9.0 or wet:
						continue
				"shore":
					if pd < 4.0 or h < Terrain.WATER_LEVEL - 0.7:
						continue
				"water":
					if not wet or h < Terrain.WATER_LEVEL - 0.85:
						continue
			var spacing := 3.6 if big else 1.2
			var crowded := false
			if big:
				for t in tree_spots:
					if t.distance_squared_to(p) < spacing * spacing:
						crowded = true
						break
			if crowded:
				continue
			if big:
				tree_spots.append(p)
			var sc := _rng.randf_range(spec[2], spec[3]) * (1.12 if max(abs(p.x), abs(p.y)) > 60.0 else 1.0)
			var basis := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * sc)
			var pos := Vector3(p.x, h - 0.1 * sc, p.y)
			xforms.append(Transform3D(basis, pos))
			if big and max(abs(p.x), abs(p.y)) < Terrain.PLAY_HALF + 4.0:
				var cs := CollisionShape3D.new()
				var cyl := CylinderShape3D.new()
				cyl.radius = spec[4] * sc
				cyl.height = 4.0
				cs.shape = cyl
				cs.position = pos + Vector3(0, 2.0, 0)
				body.add_child(cs)
				_cs_at[_okey(pos)] = cs
			# a little light of their own for the glowing kinds, near the path where it shows
			if theme != "water" and lights < (6 if lite else 16) and pd < 14.0 and spec[0] in ["magma_crystal", "volcanic_vent", "crystal_cluster", "glow_mushroom", "rune_monolith"]:
				lights += 1
				var l := OmniLight3D.new()
				l.light_color = Color(1.0, 0.45, 0.15) if theme == "lava" else Color(0.5, 0.75, 1.0)
				l.light_energy = 1.6
				l.omni_range = 6.0
				l.position = pos + Vector3(0, 1.2, 0)
				add_child(l)
		if xforms.size() > 0:
			var kind := "tree" if big and spec[1] > 80 else ("rock" if big else "bush")
			var br: Array = THEME_BREAK.get(spec[0], ["", {}])
			_scatter(mesh, xforms, big, _range(kind), 28.0 if kind == "tree" else 24.0, br[0], br[1])

## A Blender-made prop flattened into one mesh (every part and material kept) so it can be
## drawn thousands of times with MultiMesh.
func _glb_mesh(file: String) -> Mesh:
	var key := "glb_" + file
	if _mat_cache.has(key):
		return _mat_cache[key]
	var scene: Node3D = load(file).instantiate()
	var out := ArrayMesh.new()
	for mi in scene.find_children("*", "MeshInstance3D", true, false):
		var xf := Transform3D.IDENTITY
		var n: Node = mi
		while n != scene and n is Node3D:
			xf = (n as Node3D).transform * xf
			n = n.get_parent()
		var src: Mesh = (mi as MeshInstance3D).mesh
		for i in src.get_surface_count():
			var st := SurfaceTool.new()
			st.create_from(src, i)
			var arr := st.commit_to_arrays()
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			for v in verts.size():
				verts[v] = xf * verts[v]
			arr[Mesh.ARRAY_VERTEX] = verts
			if arr[Mesh.ARRAY_NORMAL] != null:
				var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
				for v in norms.size():
					norms[v] = (xf.basis * norms[v]).normalized()
				arr[Mesh.ARRAY_NORMAL] = norms
			arr[Mesh.ARRAY_TANGENT] = null
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			var mat: Material = (mi as MeshInstance3D).get_active_material(i)
			out.surface_set_material(out.get_surface_count() - 1, mat)
	scene.free()
	_mat_cache[key] = out
	return out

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
		var fire: Node3D = FIRE.new().setup(0.55, true, 2.2)
		fire.position = g + Vector3(0, 2.05, 0)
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

## simple = the distant version: fewer blades, one triangle each (same look from 13 m away).
func _clump_mesh(simple := false) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r := RandomNumberGenerator.new()
	r.seed = 9
	var blades := 14 if simple else 22
	for b in blades:
		var ang := r.randf() * TAU
		var off := Vector2(r.randf_range(-0.55, 0.55), r.randf_range(-0.55, 0.55))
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
		if simple:
			pts[0][0] = base - side * wid * 1.5
			pts[1][0] = base + side * wid * 1.5
		var tris := [[0, 1, 4]] if simple else [[0, 1, 2], [1, 3, 2], [2, 3, 4]]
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
	var g_range: float = 18.0 if lite else [28.0, 32.0, 38.0][quality]
	grass_material.set_shader_parameter("fade_start", g_range * 0.6)
	grass_material.set_shader_parameter("fade_end", g_range - 1.0)
	var mesh := _clump_mesh()
	mesh.surface_set_material(0, grass_material)
	var far_mesh := _clump_mesh(true)
	far_mesh.surface_set_material(0, grass_material)
	const NEAR := 13.0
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
				mmi.visibility_range_end = NEAR
				var far := _multimesh(far_mesh, xforms, false)
				far.position = center
				far.visibility_range_begin = NEAR
				far.visibility_range_end = g_range
			cz += chunk
		cx += chunk

## Godot's ball/tube/capsule/ring shapes default to thousands of triangles (a 64x32 ball is 4,224):
## far more than a small stylized prop or effect needs. Cut them to a detail that fits their size.
static func trim_primitive(m: Mesh) -> void:
	if m is SphereMesh:
		var sp := m as SphereMesh
		var big: float = maxf(sp.radius, sp.height * 0.5)
		sp.radial_segments = mini(sp.radial_segments, 10 if big < 0.35 else (16 if big < 1.5 else 24))
		sp.rings = mini(sp.rings, 5 if big < 0.35 else (8 if big < 1.5 else 12))
	elif m is CylinderMesh:
		var cy := m as CylinderMesh
		var big: float = maxf(cy.top_radius, cy.bottom_radius)
		cy.radial_segments = mini(cy.radial_segments, 10 if big < 0.35 else (16 if big < 1.5 else 24))
		cy.rings = mini(cy.rings, 1)
	elif m is CapsuleMesh:
		var cp := m as CapsuleMesh
		cp.radial_segments = mini(cp.radial_segments, 12)
		cp.rings = mini(cp.rings, 4)
	elif m is TorusMesh:
		var t := m as TorusMesh
		t.rings = mini(t.rings, 24)
		t.ring_segments = mini(t.ring_segments, 8)

static func trim_all(root: Node) -> void:
	for n in root.find_children("*", "MeshInstance3D", true, false):
		if (n as MeshInstance3D).mesh is PrimitiveMesh:
			trim_primitive((n as MeshInstance3D).mesh)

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
	var petal_mesh: Mesh = null
	match kind:
		"pollen":
			p.amount = 90
			p.lifetime = 9.0
			p.direction = Vector3(1, 0.2, 0.3)
			p.spread = 60
			p.initial_velocity_min = 0.1
			p.initial_velocity_max = 0.4
			p.gravity = Vector3(0, -0.02, 0)
			p.scale_amount_min = 0.02
			p.scale_amount_max = 0.03
			col.a = 0.28
			m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		"leaves":
			# tumbling 3D petals from the Stylized Nature MegaKit, tinted to autumn leaves
			p.amount = 90
			p.lifetime = 7.0
			p.direction = Vector3(0.6, -1, 0.2)
			p.spread = 25
			p.initial_velocity_min = 0.6
			p.initial_velocity_max = 1.2
			p.gravity = Vector3(0.25, -0.35, 0.1)
			p.particle_flag_rotate_y = true
			p.angle_min = -180
			p.angle_max = 180
			p.angular_velocity_min = -160
			p.angular_velocity_max = 160
			p.scale_amount_min = 0.16
			p.scale_amount_max = 0.28
			m.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
			m.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			m.alpha_scissor_threshold = 0.5
			m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER
			m.albedo_texture = load("res://assets/vfx/Flowers.png")
			petal_mesh = _petal_mesh()
			col = Color(1.0, 0.62, 0.3, 1.0)
		"fireflies":
			# small soft glows that twinkle; they fade out before they get near the lens,
			# so none can fill the screen as a big white ball
			p.amount = 70
			p.lifetime = 6.0
			p.direction = Vector3(0, 1, 0)
			p.spread = 180
			p.initial_velocity_min = 0.1
			p.initial_velocity_max = 0.35
			p.gravity = Vector3.ZERO
			p.scale_amount_min = 0.025
			p.scale_amount_max = 0.05
			p.emission_box_extents = Vector3(18, 2.5, 18)
			m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			m.albedo_texture = Fx.glow_dot()
			m.distance_fade_min_distance = 2.2
			m.distance_fade_max_distance = 5.0
			col = Color(col.r * 1.7, col.g * 1.7, col.b * 1.7, 1.0)
		"ash":
			# glowing embers and grey ash flakes drifting up and across on the hot wind
			p.amount = 160
			p.lifetime = 7.0
			p.direction = Vector3(0.4, 1, 0.2)
			p.spread = 50
			p.initial_velocity_min = 0.3
			p.initial_velocity_max = 0.9
			p.gravity = Vector3(0.15, 0.08, 0.05)
			p.scale_amount_min = 0.02
			p.scale_amount_max = 0.05
			m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			m.albedo_texture = Fx.glow_dot()
			col = Color(1.6, 0.6, 0.15, 1.0)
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
	if kind == "fireflies":
		# twinkle: a few slow pulses over each firefly's life
		ramp = Gradient.new()
		ramp.offsets = PackedFloat32Array([0.0, 0.15, 0.3, 0.45, 0.6, 0.75, 1.0])
		ramp.colors = PackedColorArray([Color(col, 0.0), Color(col, 1.0), Color(col, 0.25), Color(col, 0.9), Color(col, 0.2), Color(col, 0.8), Color(col, 0.0)])
	p.color_ramp = ramp
	if petal_mesh:
		var pm: Mesh = petal_mesh.duplicate()
		pm.surface_set_material(0, m)
		p.mesh = pm
	else:
		q.material = m
		p.mesh = q
	add_child(p)
	p.emitting = true
	ambient = p

func _petal_mesh() -> Mesh:
	var s: Node = load("res://assets/vfx/Petal_3.gltf").instantiate()
	var mesh: Mesh = null
	for mi in s.find_children("*", "MeshInstance3D", true, false):
		mesh = (mi as MeshInstance3D).mesh
		break
	s.free()
	return mesh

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


# ---------------- fire and ground smoke ----------------

## A campfire (ring of stones, crossed logs, real flame) at the edge of every camp, and in
## the Ember Wood smouldering patches of burning ground along the path.
func _build_fires() -> void:
	var log_mat := StandardMaterial3D.new()
	log_mat.albedo_color = Color(0.28, 0.17, 0.1)
	log_mat.roughness = 0.9
	var char_mat := StandardMaterial3D.new()
	char_mat.albedo_color = Color(0.08, 0.06, 0.05)
	char_mat.emission_enabled = true
	char_mat.emission = Color(1.0, 0.3, 0.05)
	char_mat.emission_energy_multiplier = 0.8
	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.45, 0.43, 0.42)
	stone_mat.roughness = 0.95
	for k in Terrain.CAMPS:
		var c: Vector2 = Terrain.CLEARINGS[k][0]
		var r: float = Terrain.CLEARINGS[k][1]
		var p := c + Vector2(r * 0.55, -r * 0.35)
		var g := Terrain.ground(p)
		var root := Node3D.new()
		add_child(root)
		root.position = g
		for i in 9:
			var a := TAU * i / 9.0
			var st := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.2
			sm.height = 0.28
			sm.material = stone_mat
			st.mesh = sm
			st.position = Vector3(cos(a) * 0.75, 0.06, sin(a) * 0.75)
			st.scale = Vector3(1.0 + randf() * 0.3, 1.0, 0.8 + randf() * 0.3)
			root.add_child(st)
		for i in 4:
			var lg := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.08
			cm.bottom_radius = 0.1
			cm.height = 1.1
			cm.material = log_mat if i % 2 == 0 else char_mat
			lg.mesh = cm
			lg.position = Vector3(0, 0.22, 0)
			lg.rotation = Vector3(deg_to_rad(68), i * PI / 2.0 + 0.3, 0)
			root.add_child(lg)
		var f: Node3D = FIRE.new().setup(1.1, true, 3.2)
		f.position = Vector3(0, 0.15, 0)
		root.add_child(f)
	if Terrain.biome.get("name", "") == "Ember Wood":
		var path: Array = Terrain.PATH
		for i in range(2, path.size() - 2, 3):
			var pp: Vector2 = path[i] + Vector2(_rng.randf_range(-9, 9), _rng.randf_range(-6, 6))
			var f2: Node3D = FIRE.new().setup(_rng.randf_range(0.45, 0.8), true, 1.4)
			f2.position = Terrain.ground(pp)
			add_child(f2)

## Low smoke that rolls slowly across the ground: big soft puffs, very faint, blending into
## the terrain (proximity fade), drifting with the wind. Tinted to the level's fog colour.
func _build_ground_smoke() -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.billboard_keep_scale = true
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = FIRE.smoke_tex()
	mat.proximity_fade_enabled = true
	mat.proximity_fade_distance = 1.5
	mat.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	mat.distance_fade_min_distance = 1.5
	mat.distance_fade_max_distance = 6.0
	var fog: Color = Terrain.biome.get("fog_color", Color(0.8, 0.8, 0.85))
	var tint := fog.lerp(Color(0.85, 0.85, 0.88), 0.4)
	var spots: Array = []
	for k in Terrain.CLEARINGS:
		spots.append(Terrain.CLEARINGS[k][0])
	var path: Array = Terrain.PATH
	for i in range(1, path.size() - 1, 2):
		spots.append(path[i])
	var count := 0
	for p in spots:
		if Settings.is_lite() and count % 2 == 1:
			count += 1
			continue
		count += 1
		var e := CPUParticles3D.new()
		e.amount = 7
		e.lifetime = 14.0
		e.preprocess = 14.0
		var q := QuadMesh.new()
		q.material = mat
		e.mesh = q
		e.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		e.emission_box_extents = Vector3(9, 0.3, 9)
		e.direction = Vector3(1, 0, 0.3)
		e.spread = 30.0
		e.initial_velocity_min = 0.25
		e.initial_velocity_max = 0.6
		e.gravity = Vector3.ZERO
		e.angle_min = -180.0
		e.angle_max = 180.0
		e.angular_velocity_min = -6.0
		e.angular_velocity_max = 6.0
		e.scale_amount_min = 4.0
		e.scale_amount_max = 7.0
		var ramp := Gradient.new()
		ramp.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
		ramp.colors = PackedColorArray([Color(tint, 0.0), Color(tint, 0.26), Color(tint, 0.2), Color(tint, 0.0)])
		e.color_ramp = ramp
		e.position = Terrain.ground(p) + Vector3(0, 0.5, 0)
		e.visibility_aabb = AABB(Vector3(-16, -2, -16), Vector3(32, 6, 32))
		add_child(e)
