class_name Toon
## Stylized look for characters and the weapons they hold: replaces their standard
## materials with the toon shader (banded light, rim light, lighter fog) plus an ink
## outline pass, and gives each character a soft contact shadow so it sits on the ground.
## Materials are shared per (texture, tint, role) and rebuilt each level, when the
## biome's sun direction, fog and rim colour change.

const ROLES := {
	"hero":  {"rim": 0.6, "rim_width": 0.6, "line": 0.013, "floor": 0.46},
	"enemy": {"rim": 0.38, "rim_width": 0.64, "line": 0.011, "floor": 0.44},
	"boss":  {"rim": 0.65, "rim_width": 0.6, "line": 0.009, "floor": 0.5},
	"hero_weapon": {"rim": 0.6, "rim_width": 0.6, "line": 0.013, "floor": 0.5},
	"prop":  {"rim": 0.45, "rim_width": 0.62, "line": 0.010, "floor": 0.55},
}

static var _body: Shader
static var _line: Shader
static var _cache := {}
static var _sun_dir := Vector3(0.3, 0.8, 0.4)
static var _fog_color := Color(0.5, 0.55, 0.6)
static var _fog_density := 0.01
static var _rim_color := Color(1.0, 0.95, 0.85)
static var _shadow_tint := Color(0.62, 0.6, 0.86)
static var _sky_tint := Color(0.72, 0.84, 1.0)
static var _ground_tint := Color(0.42, 0.36, 0.30)
## KayKit palette atlases are swapped for the premium grades made by tools/premium_palette.py.
const PREMIUM := {"knight": "res://assets/characters/knight_premium.png", "skeleton": "res://assets/characters/skeleton_premium.png"}
static var _premium := {}
static var _blob_tex: GradientTexture2D
static var _blob_mat: StandardMaterial3D

## Called once per level by the world after it has set up the sun and fog.
static func setup_level(sun_dir: Vector3, fog_color: Color, fog_density: float, rim: Color, shadow_tint: Color, sky := Color(0.72, 0.84, 1.0), ground := Color(0.42, 0.36, 0.30)) -> void:
	_sky_tint = sky
	_ground_tint = ground
	_sun_dir = sun_dir.normalized()
	_fog_color = fog_color
	# characters keep about half the scenery's haze: depth stays, silhouettes stay crisp
	_fog_density = fog_density * 0.5
	_rim_color = rim
	_shadow_tint = shadow_tint
	_cache.clear()

static func _outlines_on() -> bool:
	return not Settings.is_lite()

## Converts every plain material under `root` (meshes whose `material_override` is set,
## like glowing eyes, are left alone). `tint` multiplies the texture colour.
static func apply(root: Node, role := "enemy", tint := Color.WHITE, line_color := Color(0.06, 0.05, 0.09)) -> void:
	if OS.get_environment("RS_TOON_DEBUG") == "std":
		return
	if _body == null:
		_body = load("res://shaders/toon_character.gdshader")
		_line = load("res://shaders/toon_outline.gdshader")
	var list: Array = root.find_children("*", "MeshInstance3D", true, false)
	if root is MeshInstance3D:
		list.append(root)
	for n in list:
		var mi := n as MeshInstance3D
		if mi.mesh == null or mi.material_override != null:
			continue
		for i in mi.mesh.get_surface_count():
			var base: Material = mi.get_surface_override_material(i)
			if base == null:
				base = mi.mesh.surface_get_material(i)
			if base is ShaderMaterial and (base as ShaderMaterial).shader == _body:
				continue
			if base != null and not base is StandardMaterial3D:
				continue
			mi.set_surface_override_material(i, _material(base as StandardMaterial3D, role, tint, line_color))

static func _material(base: StandardMaterial3D, role: String, tint: Color, line_color: Color) -> ShaderMaterial:
	var tex: Texture2D = _premium_of(base.albedo_texture if base else null, role)
	var col: Color = (base.albedo_color if base else Color.WHITE) * tint
	var glow := Color(0, 0, 0, 0)
	if base and base.emission_enabled:
		glow = base.emission * base.emission_energy_multiplier
	var key := "%s|%s|%s|%s|%s" % [tex.get_rid() if tex else 0, col, role, line_color, glow]
	if _cache.has(key):
		return _cache[key]
	var r: Dictionary = ROLES.get(role, ROLES["enemy"])
	var m := ShaderMaterial.new()
	m.shader = _body
	m.set_shader_parameter("has_tex", tex != null)
	if tex:
		m.set_shader_parameter("albedo_tex", tex)
	m.set_shader_parameter("albedo", col)
	m.set_shader_parameter("shadow_tint", _shadow_tint)
	m.set_shader_parameter("shade_floor", r["floor"])
	m.set_shader_parameter("rim_color", _rim_color)
	m.set_shader_parameter("rim_strength", r["rim"])
	m.set_shader_parameter("rim_width", r["rim_width"])
	m.set_shader_parameter("sun_dir", _sun_dir)
	m.set_shader_parameter("fog_color", _fog_color)
	m.set_shader_parameter("fog_density", _fog_density)
	m.set_shader_parameter("emission_add", glow)
	var dbg := OS.get_environment("RS_TOON_DEBUG")  # test hook for renderer comparisons
	if dbg == "nometal": m.set_shader_parameter("metal_amount", 0.0)
	if dbg == "norim": m.set_shader_parameter("rim_strength", 0.0)
	if dbg == "nofog": m.set_shader_parameter("fog_density", 0.0)
	if dbg == "flat":
		m.set_shader_parameter("metal_amount", 0.0)
		m.set_shader_parameter("rim_strength", 0.0)
		m.set_shader_parameter("fog_density", 0.0)
		m.set_shader_parameter("saturation", 1.0)
	m.set_shader_parameter("light_gain", _light_gain())
	if dbg.begins_with("gain="): m.set_shader_parameter("light_gain", float(dbg.substr(5)))
	m.set_shader_parameter("sky_tint", _sky_tint)
	m.set_shader_parameter("ground_tint", _ground_tint)
	if _outlines_on():
		var o := ShaderMaterial.new()
		o.shader = _line
		o.set_shader_parameter("line_color", line_color)
		o.set_shader_parameter("width", r["line"])
		o.set_shader_parameter("fog_color", _fog_color)
		o.set_shader_parameter("fog_density", _fog_density)
		m.next_pass = o
	_cache[key] = m
	return m

static func _light_gain() -> float:
	var compat := RenderingServer.get_current_rendering_method() == "gl_compatibility"
	return 0.8 if compat else 1.12

static func _premium_of(tex: Texture2D, role := "") -> Texture2D:
	if tex == null or OS.get_environment("RS_TOON_DEBUG") == "orig":
		return tex
	var p := tex.resource_path.to_lower()
	if role == "hero_weapon" and "knight_texture" in p:
		# the hero's sword, axe, staff and shield stay bright silver steel
		if not _premium.has("weapon"):
			_premium["weapon"] = load("res://assets/characters/weapon_premium.png")
		return _premium["weapon"]
	for k in PREMIUM:
		if k + "_texture" in p:
			if not _premium.has(k):
				_premium[k] = load(PREMIUM[k])
			return _premium[k]
	return tex

## Soft dark disc under a character's feet (rides along with the body).
static func add_blob(body: Node3D, radius: float) -> MeshInstance3D:
	if _blob_mat == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		g.colors = PackedColorArray([Color(0, 0, 0, 0.5), Color(0, 0, 0, 0.32), Color(0, 0, 0, 0)])
		_blob_tex = GradientTexture2D.new()
		_blob_tex.gradient = g
		_blob_tex.fill = GradientTexture2D.FILL_RADIAL
		_blob_tex.fill_from = Vector2(0.5, 0.5)
		_blob_tex.fill_to = Vector2(1.0, 0.5)
		_blob_tex.width = 64
		_blob_tex.height = 64
		_blob_mat = StandardMaterial3D.new()
		_blob_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_blob_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_blob_mat.albedo_texture = _blob_tex
		_blob_mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		_blob_mat.render_priority = -1
		_blob_mat.disable_receive_shadows = true
	var mi := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(radius * 2.0, radius * 2.0)
	mi.mesh = q
	mi.material_override = _blob_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position.y = 0.05
	body.add_child(mi)
	return mi
