class_name MaterialLib
extends Node

static var _cache: Dictionary = {}


static func make_ground_blend_mat() -> ShaderMaterial:
	var key := "ground_blend_mat"
	if _cache.has(key):
		return _cache[key]
	var sh: Shader = load("res://shaders/ground_blend.gdshader")
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("tex_concrete", load("res://assets/textures/concrete_albedo.jpg"))
	sm.set_shader_parameter("tex_asphalt", load("res://assets/textures/asphalt_albedo.jpg"))
	sm.set_shader_parameter("tex_dirt", load("res://assets/textures/rust_albedo.jpg"))
	sm.set_shader_parameter("tex_normal", load("res://assets/textures/concrete_normal.jpg"))
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = 0.035
	n.fractal_octaves = 4
	var nt := NoiseTexture2D.new()
	nt.width = 256
	nt.height = 256
	nt.seamless = true
	nt.noise = n
	sm.set_shader_parameter("splat_noise", nt)
	_cache[key] = sm
	return sm


static func get_pbr_tex(name: String, uv_scale: float = 0.35, rough_mult: float = 1.0, metal: float = 0.05, tint: Color = Color.WHITE) -> StandardMaterial3D:
	var key := "%s_%.2f_%.2f_%.2f_%s" % [name, uv_scale, rough_mult, metal, tint.to_html()]
	if _cache.has(key):
		return _cache[key]

	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	var alb_path := "res://assets/textures/%s_albedo.jpg" % name
	var nrm_path := "res://assets/textures/%s_normal.jpg" % name
	var rgh_path := "res://assets/textures/%s_rough.jpg" % name

	if ResourceLoader.exists(alb_path):
		m.albedo_texture = load(alb_path)
	if ResourceLoader.exists(nrm_path):
		m.normal_enabled = true
		m.normal_texture = load(nrm_path)
		m.normal_scale = 0.85
	if ResourceLoader.exists(rgh_path):
		m.roughness_texture = load(rgh_path)
	m.roughness = rough_mult
	m.metallic = metal
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	_cache[key] = m
	return m


static func make_noise_mat(col_a: Color, col_b: Color, freq: float = 0.08, rough: float = 0.88, metal: float = 0.05, uv_scale: float = 4.0) -> StandardMaterial3D:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq
	n.fractal_octaves = 4

	var img := n.get_image(256, 256, false, false, false)
	var alb := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	for y in 256:
		for x in 256:
			alb.set_pixel(x, y, col_a.lerp(col_b, img.get_pixel(x, y).r))
	alb.generate_mipmaps()

	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(alb)
	m.normal_enabled = true
	m.normal_texture = ImageTexture.create_from_image(img)
	m.normal_scale = 0.65
	m.roughness = rough
	m.metallic = metal
	m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
	return m


static func fix_vertex_color_mats(node: Node, rough: float = 0.76, metal: float = 0.12) -> void:
	if node is MeshInstance3D and node.mesh != null:
		for s in node.mesh.get_surface_count():
			var base_m: Material = node.mesh.surface_get_material(s)
			var m: StandardMaterial3D
			if base_m is StandardMaterial3D:
				m = base_m.duplicate() as StandardMaterial3D
			else:
				m = StandardMaterial3D.new()
			m.vertex_color_use_as_albedo = true
			m.roughness = rough
			m.metallic = metal
			node.set_surface_override_material(s, m)
	for c in node.get_children():
		fix_vertex_color_mats(c, rough, metal)


static func make_pbr(col: Color, rough: float = 0.6, metal: float = 0.2, emissive: bool = false, em_energy: float = 1.6) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emissive:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = em_energy
	return m
