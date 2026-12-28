class_name Mats
## Materials by name: data/materials.json holds tint (linear), smoothness, metal and tiling texture for every ZE_* material.
static var _table := {}
static var _cache := {}
static var _foliage: Shader = preload("res://shaders/foliage.gdshader")

static func table() -> Dictionary:
	if _table.is_empty():
		for m in JSON.parse_string(FileAccess.get_file_as_string("res://data/materials.json")).materials: _table[m.name] = m
	return _table

static func tex(n: String, kind: String) -> Texture2D:
	for e in [".jpg", ".png"]:
		var p := "res://textures/%s_%s%s" % [n, kind, e]
		if ResourceLoader.exists(p): return load(p)
	return null

static func ze(n: String) -> Material:
	if _cache.has(n): return _cache[n]
	var d: Dictionary = table().get(n, {})
	if d.is_empty(): push_warning("material " + n); return StandardMaterial3D.new()
	var m: Material
	if n in ["Grass", "Leaves", "Bark"]:
		var s := ShaderMaterial.new(); s.shader = _foliage; m = s
		s.set_shader_parameter("albedo_tex", tex(d.tex, "albedo"))
		s.set_shader_parameter("tint", Vector3(d.tint[0], d.tint[1], d.tint[2]))
		s.set_shader_parameter("clip_alpha", n == "Leaves")
		s.set_shader_parameter("cutoff", 0.35)
		s.set_shader_parameter("bend", 0.42 if n == "Grass" else 0.028)
		s.set_shader_parameter("flutter", 0.05 if n == "Leaves" else 0.0)
		s.set_shader_parameter("up_normal", 0.8 if n == "Grass" else 0.0)
		s.set_shader_parameter("translucency", 0.0 if n == "Bark" else 0.55)
		s.set_shader_parameter("variation", 0.0 if n == "Bark" else 0.4)
		s.set_shader_parameter("dissolve", n != "Grass")
	else:
		var s := StandardMaterial3D.new(); m = s
		s.resource_name = "ZE_" + n
		s.albedo_color = G.col(d.tint)
		s.metallic = d.metal
		s.roughness = 1.0 - d.smooth
		s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if RenderingServer.get_current_rendering_method() == "mobile" else BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if d.tex != "":
			s.albedo_texture = tex(d.tex, "albedo")
			s.normal_enabled = true; s.normal_texture = tex(d.tex, "normal")
		if d.has("maps"):
			var b: String = "res://" + ("models/" if n == "Loco" else "characters/") + d.maps
			s.albedo_texture = load(b + "_albedo.png")
			s.normal_enabled = true; s.normal_texture = load(b + "_normal.png")
			s.metallic = 1.0; s.roughness = 1.0
			s.metallic_texture = load(b + "_mask.png"); s.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
			if n != "Loco": s.rim_enabled = true; s.rim = 0.55; s.rim_tint = 0.35
			s.roughness_texture = load(b + "_mask.png"); s.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		if d.has("emission"):
			s.emission_enabled = true
			var e := Vector3(d.emission[0], d.emission[1], d.emission[2]); var k := maxf(e[e.max_axis_index()], 0.001)
			s.emission = G.col(e / k); s.emission_energy_multiplier = k
		if d.get("twoSided", false): s.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cache[n] = m
	return m

## Foliage scanned with its own texture: same wind shader.
static func leafy(src: BaseMaterial3D) -> Material:
	var s := ShaderMaterial.new(); s.shader = _foliage
	s.set_shader_parameter("albedo_tex", src.albedo_texture)
	var c := src.albedo_color.srgb_to_linear()
	s.set_shader_parameter("tint", Vector3(c.r, c.g, c.b) * Vector3(0.72, 0.85, 0.62))
	s.set_shader_parameter("clip_alpha", false)
	s.set_shader_parameter("bend", 0.25); s.set_shader_parameter("up_normal", 0.45)
	return s

static func solid(c: Color, rough := 0.8, metal := 0.0, glow := 0.0) -> StandardMaterial3D:
	var k := "%s%s%s%s" % [c, rough, metal, glow]
	if _cache.has(k): return _cache[k]
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = rough; m.metallic = metal
	if glow > 0: m.emission_enabled = true; m.emission = c; m.emission_energy_multiplier = glow
	_cache[k] = m
	return m

## Unshaded card (smoke, mist, beams, rings).
static func card(tex_: Texture2D, c: Color, additive: bool, billboard := true, soft := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = tex_; m.albedo_color = c
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_receive_shadows = true; m.disable_fog = additive
	if additive: m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	if billboard: m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.billboard_keep_scale = true
	if soft > 0: m.proximity_fade_enabled = true; m.proximity_fade_distance = soft
	return m
