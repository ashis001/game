class_name Art
## Drawn pictures as pieces of the world. A tree is 3 to 4 cut-outs at different depths, like a pop-up book.
static var meta := {}; static var mats := {}; static var cards := {}
static var pics := {} # kept, so that a picture drawn by hand on the screen is not thrown away
static func tex(n: String) -> Texture2D:
	if not pics.has(n): pics[n] = load("res://assets/world/%s.png" % n)
	return pics[n]
static func info(n: String) -> Array:
	if meta.is_empty(): meta = JSON.parse_string(FileAccess.get_file_as_string("res://assets/world/meta.json"))
	return meta[n]
static func mat(n: String) -> ShaderMaterial:
	if not mats.has(n): var m := ShaderMaterial.new(); m.shader = load("res://shaders/drawn.gdshader"); m.set_shader_parameter("art", tex(n)); mats[n] = m
	return mats[n]
static func slices(n: String) -> Array:
	info("log"); if meta.has(n): return [n]
	var l := []; for i in 4: if meta.has("%s_%d" % [n, i]): l.append("%s_%d" % [n, i])
	return l
static func card(tint: Color, sway: float, glow: float, push: float) -> ArrayMesh: # a flat square with its own numbers inside
	var c := Color(snappedf(tint.r, 0.03), snappedf(tint.g, 0.03), snappedf(tint.b, 0.03)); var k := "%s %.3f %.1f %.1f" % [c, sway, glow, push]
	if cards.has(k): return cards[k]
	var l := c.srgb_to_linear(); var v := Color(l.r / 1.1, l.g / 1.1, l.b / 1.1, push); var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-0.5, 0.5, 0), Vector3(0.5, 0.5, 0), Vector3(0.5, -0.5, 0), Vector3(-0.5, -0.5, 0)]); a[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
	a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]); var n := Vector2(sway, glow); a[Mesh.ARRAY_TEX_UV2] = PackedVector2Array([n, n, n, n]); a[Mesh.ARRAY_COLOR] = PackedColorArray([v, v, v, v]); a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); cards[k] = m; return m
static func piece(n: String, high: float, o := {}) -> Node3D: # high: metres from the foot to the top of the picture. o: flip, tint, sway, glow, gap, shadow, push
	var root := Node3D.new(); var l := slices(n); var many := l.size() > 1
	for i in l.size():
		var a: Array = info(l[i]); var k: float = high / a[5]; var m := MeshInstance3D.new(); m.material_override = mat(l[i]); var fl := -1.0 if o.get("flip", false) else 1.0; var layer := int(String(l[i]).right(1)) if many else 0
		m.scale = Vector3(a[2] * k * fl, a[3] * k, 1); m.position = Vector3((a[0] + a[2] * 0.5 - a[4] * 0.5) * k * fl, (a[5] - a[1] - a[3] * 0.5) * k, (layer - 1) * o.get("gap", 0.75) * (0.6 if layer == 0 else 1.0) if many else 0.0)
		m.mesh = card(o.get("tint", Color.WHITE), o.get("sway", 0.0) * (1.0 if not many or layer != 1 else 0.25), o.get("glow", 0.0), o.get("push", 0.0))
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if o.get("shadow", false) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(m)
	return root
static func toon(m: MeshInstance3D, line := 0.012, bright := 1.0) -> ShaderMaterial: # paint a solid body like the drawings, with an ink line round it
	var t := ShaderMaterial.new(); t.shader = load("res://shaders/toon.gdshader"); var old := m.get_active_material(0) as BaseMaterial3D
	if old and old.albedo_texture: t.set_shader_parameter("skin", old.albedo_texture); t.set_shader_parameter("has_skin", true)
	if old and old.normal_texture: t.set_shader_parameter("bump", old.normal_texture); t.set_shader_parameter("has_bump", true)
	t.set_shader_parameter("bright", bright)
	if line > 0.0: var k := ShaderMaterial.new(); k.shader = load("res://shaders/ink.gdshader"); k.set_shader_parameter("width", line); t.next_pass = k
	m.material_override = t; return t
static func paint(c: Color, line := 0.010) -> ShaderMaterial: # for simple shapes without colours of their own
	var t := ShaderMaterial.new(); t.shader = load("res://shaders/toon.gdshader"); t.set_shader_parameter("paint", c)
	if line > 0.0: var k := ShaderMaterial.new(); k.shader = load("res://shaders/ink.gdshader"); k.set_shader_parameter("width", line); t.next_pass = k
	return t
static func light(a: Array, most: int) -> PackedInt32Array: # the same body with fewer triangles, for things that stay small on screen
	var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a); im.generate_lods(60.0, 25.0, []); var best: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for i in im.get_surface_lod_count(0):
		var l := im.get_surface_lod_indices(0, i)
		if best.size() > most * 3: best = l
	print("LIGHT ", a[Mesh.ARRAY_INDEX].size() / 3, " > ", best.size() / 3); return best
static var drop_mesh: ArrayMesh
static func drop() -> ArrayMesh: # a drop of honey, turned on a lathe
	if drop_mesh: return drop_mesh
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var p := []; for i in 15: var t := i / 14.0 * PI; p.append(Vector2(sin(t) * pow(sin(t * 0.5), 1.4) * 0.17, cos(t) * 0.22))
	for i in 14:
		for j in 14:
			var q := []; for w in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]: var a: float = w[1] / 14.0 * TAU; q.append(Vector3(cos(a) * p[w[0]].x, p[w[0]].y, sin(a) * p[w[0]].x))
			for k in [0, 1, 2, 0, 2, 3]: s.set_color(Color(1.0, 0.70, 0.16).lerp(Color(0.93, 0.47, 0.05), smoothstep(4.0, 12.0, i)).srgb_to_linear()); s.set_smooth_group(0); s.add_vertex(q[k])
	s.generate_normals(); drop_mesh = s.commit(); drop_mesh.surface_set_material(0, paint(Color.WHITE, 0.012)); return drop_mesh
static func shade(size: float) -> MeshInstance3D: # the soft dark spot under a body
	var m := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(size, size * 0.62); m.mesh = p; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.albedo_texture = tex("glow"); s.albedo_color = Color(0.05, 0.08, 0.12, 0.62); m.material_override = s; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return m
