class_name Mats
## Shared materials (cached so identical surfaces batch), plus helpers to re-skin imported .glb models.

static var _cache := {}
const CHAR := preload("res://shaders/char.gdshader")
const GLOW := preload("res://shaders/glow.gdshader")
const FLASH := preload("res://shaders/flash.gdshader")

static func char_mat(kind: String, rim: Color, glow_tint := Color.WHITE) -> Material:
	var key := "%s_%s_%s" % [kind, rim.to_html(), glow_tint.to_html()]
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	if kind == "glow":
		m.shader = GLOW
		m.set_shader_parameter("tint", glow_tint)
		m.set_shader_parameter("energy", 2.4)
	else:
		m.shader = CHAR
		m.set_shader_parameter("metallic", 0.72 if kind == "metal" else 0.05)
		m.set_shader_parameter("roughness", 0.34 if kind == "metal" else 0.62)
		m.set_shader_parameter("rim_color", rim)
		m.set_shader_parameter("rim_strength", 0.55)
	_cache[key] = m
	return m

static func flash_mat(col := Color(1, 1, 1, 0.55)) -> Material:
	var key := "flash_" + col.to_html()
	if _cache.has(key):
		return _cache[key]
	var m := ShaderMaterial.new()
	m.shader = FLASH
	m.set_shader_parameter("color", col)
	_cache[key] = m
	return m

## Replace the Blender materials ("metal"/"suit"/"glow") on every mesh under root.
static func reskin(root: Node, rim: Color, glow_tint := Color.WHITE, shadows := true) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		out.append(m)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in m.mesh.get_surface_count():
			var src := m.mesh.surface_get_material(i)
			var nm := src.resource_name if src else "metal"
			var kind := "glow" if nm.begins_with("glow") else ("suit" if nm.begins_with("suit") else "metal")
			m.set_surface_override_material(i, char_mat(kind, rim, glow_tint))
	return out

static func std(col: Color, rough := 0.8, metal := 0.0, emission := Color.BLACK, e_energy := 1.0) -> StandardMaterial3D:
	var key := "std_%s_%s_%s_%s_%s" % [col.to_html(), rough, metal, emission.to_html(), e_energy]
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	m.metallic = metal
	if emission != Color.BLACK:
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = e_energy
	_cache[key] = m
	return m

static func unshaded(col: Color, additive := false) -> StandardMaterial3D:
	var key := "un_%s_%s" % [col.to_html(), additive]
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = col
	if col.a < 1.0 or additive:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = false
	_cache[key] = m
	return m

static func shader(path: String, params := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(path)
	for k in params:
		m.set_shader_parameter(k, params[k])
	return m
