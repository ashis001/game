class_name Vale extends RefCounted
## The painted look of the ridge (level 1): meadow, trees, rocks, lotus lake, stream with waterfall and bridge, hills. All shapes and pictures are our own (tools/vale/*.py).
var lv: Node3D; var brush: Texture2D; var r := RandomNumberGenerator.new(); var gloomy: Array[ShaderMaterial] = []; var cache := {}
static var mirrors := true
static func make(l: Node3D) -> Vale: var v := Vale.new(); v.lv = l; v.r.seed = 5; v.brush = load("res://assets/vale/brush.png"); return v
func paint(shader: String, set_ := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/vale_%s.gdshader" % shader); m.set_shader_parameter("brush", brush); for k: String in set_: m.set_shader_parameter(k, set_[k])
	return m
func pic(n: String) -> Texture2D: return load("res://assets/vale/" + n + ".png")
func shape(n: String, dress: Dictionary) -> ArrayMesh: # a mesh with our own materials: surface name -> material
	var s: Node = load("res://assets/vale/" + n + ".glb").instantiate(); var m: ArrayMesh = (s.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh.duplicate(); s.free()
	for i in m.get_surface_count(): m.surface_set_material(i, dress[m.surface_get_material(i).resource_name])
	return m
func leaf(t: String, deep: Color, mid: Color, high: Color, more := {}) -> ShaderMaterial: var d := {"tex": pic(t), "deep": deep, "mid": mid, "high": high}; d.merge(more); return paint("leaf", d)
# ------------------------------------------------ ground
func ground() -> void:
	Ridge.deep = true; var m := paint("ground", {"path_": pic("path")}); earth = m
	for iz in range(-3, 5):
		for ix in range(-4, 4):
			var near := ix >= -2 and ix <= 1; var g := MeshInstance3D.new(); g.mesh = Ridge.tile(ix * 32.0, iz * 32.0, 32.0, 32 if iz == -3 else ((64 if iz in [-1, 1] and ix in [-1, 0] else 40) if near else 14)); g.material_override = m; g.layers = 3; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lv.add_child(g)
			if near: g.create_trimesh_collision()
	Ridge.deep = false
# ------------------------------------------------ water
func water() -> void:
	Ridge.deep = true; var o := Ridge.path_x(Ridge.LAKE.y) + Ridge.LAKE.x; var toward: Vector3 = lv.sun.basis.z
	var a := paint("water", {"flow": 0.0, "sun": toward, "mirror": 1.0 if mirrors else 0.0}); var b := paint("water", {"flow": 1.0, "sun": toward, "mirror": 1.0 if mirrors else 0.0}); gloomy.append_array([a, b])
	_sheet(Rect2(o - 12.0, Ridge.LAKE.y - 14.0, 24.0, 28.0), 0.4, a, false); var x := Ridge.path_x(Ridge.STREAM); _sheet(Rect2(x - 26.0, Ridge.STREAM - 8.0, 48.0, 14.0), 0.35, b, true); Ridge.deep = false
	_fall(); _bridge()
func _sheet(area: Rect2, s: float, m: Material, running: bool) -> void:
	var w := int(area.size.x / s) + 1; var h := int(area.size.y / s) + 1; var v := PackedVector3Array(); var c := PackedColorArray(); var u := PackedVector2Array(); var dry := PackedByteArray(); var ix := PackedInt32Array(); var px := Ridge.path_x(Ridge.STREAM)
	for j in h: for i in w:
		var x := area.position.x + i * s; var z := area.position.y + j * s; var d := Ridge.depth(x, z); var y := Ridge.stream_y(x, z) if running else Ridge.lake_y(); var white := 0.0
		if running and d > -1.0: white = clampf((Ridge.stream_y(x + 0.6, z) - y) / 0.6 * 0.9, 0.0, 1.0) + smoothstep(3.6, 1.2, Vector2(x - px - 17.6, z + 30.2).length()) * 0.55
		v.append(Vector3(x, y, z)); c.append(Color(clampf(d / 0.6, 0.0, 1.0), clampf(white, 0.0, 1.0), 0)); u.append(Vector2(x, z)); dry.append(int(d < -0.10))
	for j in h - 1: for i in w - 1: var k := j * w + i; if dry[k] + dry[k + 1] + dry[k + w] + dry[k + w + 1] < 4: ix.append_array([k, k + 1, k + w, k + 1, k + w + 1, k + w])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = ix; var e := ArrayMesh.new(); e.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); e.surface_set_material(0, m); var n := MeshInstance3D.new(); n.name = "Stream" if running else "Lake"; n.mesh = e; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lv.add_child(n)
func _fall() -> void: # from the lip of the cliff down into the pool
	var x := Ridge.path_x(Ridge.STREAM); var y := Ridge.stream_y(x + 14.0, -29.5); var foot := Vector3(x + 17.9, y, -30.2); var out := Vector3(-1, 0, 0.30).normalized(); var side := Vector3(-out.z, 0, out.x); var v := PackedVector3Array(); var n := PackedVector3Array(); var u := PackedVector2Array(); var c := PackedColorArray(); var ix := PackedInt32Array(); var top := 8.3
	for j in 15: for i in 7:
		var t := j / 14.0; var w := lerpf(1.25, 1.75, t); var p := foot - out * (1.9 * pow(1.0 - t, 2.2) + (0.9 if j == 0 else 0.0)) + Vector3.UP * (top * (1.0 - pow(t, 1.35)) - 0.1) + side * (i / 6.0 - 0.5) * 2.0 * w; v.append(p); n.append(out); u.append(Vector2(i / 6.0, t * top)); c.append(Color(smoothstep(0.75, 1.0, t), 0, 0))
	for j in 14: for i in 6: var k := j * 7 + i; ix.append_array([k, k + 1, k + 7, k + 1, k + 8, k + 7])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = n; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_INDEX] = ix; var e := ArrayMesh.new(); e.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var m := paint("fall"); gloomy.append(m); e.surface_set_material(0, m); var i := MeshInstance3D.new(); i.name = "Fall"; i.mesh = e; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lv.add_child(i)
	_mist(foot + out * 0.5, Vector3(1.6, 0.2, 1.6), 26, 1.5, 0.55, 1.0); _mist(foot + out * 1.5 + Vector3.UP, Vector3(2.6, 1.0, 2.6), 12, 3.4, 0.16, 0.25)
func _mist(p: Vector3, box: Vector3, many: int, size: float, a: float, up: float) -> void:
	var m := CPUParticles3D.new(); m.amount = many; m.lifetime = 2.6; m.preprocess = 2.6; m.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; m.emission_box_extents = box; m.gravity = Vector3(0, -0.25, 0); m.direction = Vector3.UP; m.spread = 50.0; m.initial_velocity_min = 0.2 * up; m.initial_velocity_max = 0.9 * up; m.scale_amount_min = 0.5; m.scale_amount_max = 1.2; var cv := Curve.new(); cv.add_point(Vector2(0, 0.35)); cv.add_point(Vector2(1, 1)); m.scale_amount_curve = cv
	var g := Gradient.new(); g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, a), Color(1, 1, 1, 0)]); g.offsets = PackedFloat32Array([0.0, 0.25, 1.0]); m.color_ramp = g; var q := QuadMesh.new(); q.size = Vector2(size, size); var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.vertex_color_use_as_albedo = true; s.albedo_color = Color(0.90, 0.96, 1.0); var t := GradientTexture2D.new(); t.width = 64; t.height = 64; t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(1.0, 0.5); t.gradient = Gradient.new(); t.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)]); s.albedo_texture = t; q.material = s; m.mesh = q; m.position = p; m.visibility_range_end = 90.0; lv.add_child(m)
func _bridge() -> void: # planks on two beams, posts with rope
	var wood: Material = lv.mat("wood", 0.5, Color(0.95, 0.92, 0.88)); var dark: Material = lv.mat("wood", 0.5, Color(0.62, 0.56, 0.52)); var planks := [wood, lv.mat("wood", 0.45, Color(0.78, 0.76, 0.74)), lv.mat("wood", 0.55, Color(1.12, 1.04, 0.96)), lv.mat("wood", 0.4, Color(0.88, 0.80, 0.74))]; var z0 := Ridge.STREAM - 4.6; var z1 := Ridge.STREAM + 4.6; var n := 26; var v := PackedVector3Array(); var last: Array = []
	for i in n:
		var z := lerpf(z0, z1, (i + 0.5) / n); var x := Ridge.path_x(z); var p := Vector3(x, Ridge.height(x, z) - 0.02 + r.randf_range(-0.012, 0.012), z); var s := (Ridge.height(x, z + 0.2) - Ridge.height(x, z - 0.2)) / 0.4; lv.box(p, Vector3(3.5 + r.randf_range(-0.16, 0.16), 0.09, (z1 - z0) / n * 0.86), planks[r.randi() % 4], false, Vector3(-atan(s), r.randf_range(-0.012, 0.012), 0))
	for i in 13:
		var z := lerpf(z0 - 0.3, z1 + 0.3, i / 12.0); var x := Ridge.path_x(z); var y := Ridge.height(x, z) + 0.03; var l := Vector3(x - 1.78, y, z); var q := Vector3(x + 1.78, y, z)
		if not last.is_empty(): v.append_array([last[0], last[1], l, last[1], q, l]); for k in 2: var a: Vector3 = last[k]; var b: Vector3 = [l, q][k]; lv.pole(a - Vector3(0, 0.20, 0), b - Vector3(0, 0.20, 0), 0.13, dark)
		if i % 3 == 0: for e: Vector3 in [l, q]: lv.pole(e - Vector3(0, 1.5, 0), e + Vector3(0, 0.86, 0), 0.085, dark); lv.pole(e + Vector3(0, 0.80, 0), e + Vector3(0, 0.93, 0), 0.115, wood)
		if i % 3 == 0 and i > 0: for sx in [-1.78, 1.78]:
			var a := Vector3(Ridge.path_x(z - 2.45) + sx, Ridge.height(Ridge.path_x(z - 2.45), z - 2.45) + 0.76, z - 2.45); var b := Vector3(x + sx, y + 0.73, z); var c := (a + b) / 2.0 - Vector3(0, 0.16, 0); lv.pole(a, c, 0.030, wood); lv.pole(c, b, 0.030, wood)
		last = [l, q]
	var body := StaticBody3D.new(); var shape_ := CollisionShape3D.new(); var f := ConcavePolygonShape3D.new(); f.backface_collision = true; f.set_faces(v); shape_.shape = f; body.add_child(shape_); lv.add_child(body)
# ------------------------------------------------ what grows
var trees := []
var earth: ShaderMaterial # the ground of both levels
func _tree(n: String, dress: Dictionary, fall: Color) -> ArrayMesh: # for level 2: the same trees, and where their leaves let go
	var m := shape(n, dress); var b := m.get_aabb(); var c := b.get_center(); m.set_meta("tops", [Vector4(c.x, b.end.y * 0.80, c.z, minf(b.size.x, b.size.z) * 0.36)]); m.set_meta("fall", fall); return m
func seeds() -> Array: # level 2 grows from the plants of level 1. For each kind: how many tries in one square of 32 m, metres kept free beside the trail, size, how far it is seen
	var bark := paint("bark", {"tone": Color(0.52, 0.40, 0.32)}); var pale := paint("bark", {"tone": Color(0.66, 0.57, 0.48)}); var dark := paint("bark", {"tone": Color(0.40, 0.29, 0.26)})
	var fresh := leaf("leaves", Color(0.11, 0.24, 0.20), Color(0.30, 0.43, 0.18), Color(0.68, 0.71, 0.33)); var cool := leaf("small_leaves", Color(0.09, 0.21, 0.21), Color(0.21, 0.37, 0.23), Color(0.53, 0.65, 0.37)); var olive := leaf("leaves", Color(0.14, 0.24, 0.17), Color(0.38, 0.46, 0.16), Color(0.77, 0.73, 0.30)); var pink := leaf("petals", Color(0.44, 0.21, 0.32), Color(0.80, 0.46, 0.54), Color(0.99, 0.82, 0.80)); var gold := leaf("petals", Color(0.42, 0.27, 0.10), Color(0.83, 0.58, 0.16), Color(0.99, 0.86, 0.42)); var lime := leaf("small_leaves", Color(0.13, 0.28, 0.16), Color(0.40, 0.55, 0.15), Color(0.80, 0.82, 0.32))
	var strand := leaf("long_leaves", Color(0.12, 0.27, 0.16), Color(0.37, 0.52, 0.16), Color(0.76, 0.80, 0.32), {"cut": 0.4}); var g := Color(0.52, 0.58, 0.22); var y := Color(0.72, 0.62, 0.24); var ro := Color(0.96, 0.66, 0.70); var go := Color(0.95, 0.74, 0.28)
	var m: Dictionary = lv.meshes; m["giant"] = [_tree("tree0", {"bark": bark, "leaf": fresh}, g), _tree("tree1", {"bark": pale, "leaf": cool}, g), _tree("tree4", {"bark": pale, "leaf": olive}, y), _tree("tree0", {"bark": dark, "leaf": olive}, y), _tree("tree3", {"bark": dark, "leaf": cool}, g), _tree("willow", {"bark": bark, "leaf": lime, "strand": strand}, y), _tree("tree2", {"bark": dark, "leaf": pink}, ro), _tree("tree2", {"bark": bark, "leaf": gold}, go)]
	m["small"] = [_tree("tree5", {"bark": bark, "leaf": lime}, g), _tree("tree2", {"bark": dark, "leaf": fresh}, g), _tree("tree5", {"bark": pale, "leaf": olive}, y), _tree("tree2", {"bark": dark, "leaf": pink}, ro)]
	var small := {"flutter": 0.6}; var b0 := leaf("small_leaves", Color(0.10, 0.23, 0.19), Color(0.27, 0.41, 0.19), Color(0.62, 0.68, 0.33), small); var b1 := leaf("leaves", Color(0.14, 0.26, 0.16), Color(0.41, 0.50, 0.19), Color(0.80, 0.77, 0.37), small); var b2 := leaf("petals", Color(0.38, 0.17, 0.30), Color(0.76, 0.36, 0.50), Color(0.98, 0.74, 0.76), small)
	m["bush"] = [shape("bush0", {"leaf": b0}), shape("bush2", {"leaf": b0}), shape("bush1", {"leaf": b1}), shape("bush1", {"leaf": b2})]
	var stone := paint("rock"); m["rock"] = []; for i in 4: m.rock.append(shape("rock%d" % i, {"stone": stone}))
	m["boulder"] = m.rock; m["crag"] = m.rock # no cliffs here: their backs are flat, they only work inside a hillside
	lv.hulls["rock"] = m.rock.map(func(q: Mesh): return q.create_convex_shape(true, true)); lv.hulls["crag"] = lv.hulls.rock
	lv.hulls["boulder"] = lv.hulls.rock
	m["grass"] = [shape("grass", {"plant": paint("plant", {"far_": 34.0})})]; m["grass_far"] = [shape("grass_far", {"plant": paint("plant", {"far_": 74.0})})]; m["fern"] = [shape("fern", {"plant": paint("plant", {"far_": 52.0, "leaf_": Color(0.36, 0.56, 0.20), "still": 0.0})})]
	var wing := PlaneMesh.new(); wing.size = Vector2(0.15, 0.12); wing.subdivide_width = 1; wing.material = paint("butterfly"); m["wing"] = [wing]
	m["reeds"] = [shape("reeds", {"plant": paint("plant", {"far_": 85.0, "leaf_": Color(0.42, 0.56, 0.20)})})]; m["lotus"] = [shape("lotus", {"plant": paint("plant", {"far_": 95.0, "still": 1.0, "leaf_": Color(0.22, 0.47, 0.25), "petal": Color(0.94, 0.45, 0.62), "petal2": Color(1.0, 0.86, 0.88)})})]
	var o := []; var add := func(n: String, count: int, open: float, a: float, b: float, far: float, shadow: bool, sink: float, tilt: float, more := {}) -> void: var q := {"name": n, "count": count, "open": open, "size": Vector2(a, b), "far": far, "shadow": shadow, "sink": sink, "tilt": tilt, "parts": m[n].size()}; q.merge(more); o.append(q)
	add.call("crag", 2, 11.0, 3.0, 4.6, 230.0, true, 0.22, 0.15, {"apart": 7.0, "stone": true, "thin": 0.3, "pick": [0, 1, 3]})
	add.call("giant", 24, 5.4, 0.85, 1.35, 150.0, true, 0.05, 0.06, {"apart": 6.0, "trunk": 0.4, "stem": [0.42, 0.38, 0.32, 0.42, 0.79, 0.44, 0.32, 0.32], "pick": [0, 0, 0, 1, 1, 1, 2, 2, 3, 3, 4, 5, 6, 7]})
	add.call("small", 13, 3.4, 0.75, 1.35, 110.0, true, 0.05, 0.08, {"apart": 2.8, "trunk": 0.2, "stem": [0.17, 0.32, 0.17, 0.32], "pick": [0, 0, 0, 1, 1, 2, 2, 3]})
	add.call("boulder", 4, 6.0, 1.3, 2.6, 150.0, true, 0.14, 0.30, {"apart": 3.0, "stone": true, "pick": [0, 1, 3]}) # not the long flat rock2: it would lie across the trail
	add.call("rock", 9, 2.9, 0.45, 1.25, 80.0, true, 0.10, 0.5, {"stone": true, "pick": [0, 1, 3]})
	add.call("bush", 26, 2.8, 0.8, 1.6, 78.0, true, 0.06, 0.3, {"apart": 1.6, "pick": [0, 0, 0, 1, 1, 2, 2, 3]})
	add.call("fern", 26, 1.5, 0.8, 1.5, 48.0, false, 0.02, 0.6)
	add.call("grass", 1650, 1.15, 0.70, 1.30, 36.0, false, 0.02, 0.6, {"thin": 0.35})
	add.call("grass_far", 300, 1.4, 0.9, 1.4, 70.0, false, 0.02, 0.6)
	for f in [["daisy", Color(0.95, 0.94, 0.90), Color(0.99, 0.88, 0.80), 1.0], ["bell", Color(0.30, 0.42, 0.86), Color(0.52, 0.42, 0.85), 3.0], ["rosy", Color(0.92, 0.42, 0.55), Color(0.98, 0.66, 0.60), 5.0]]: m[f[0]] = [shape("daisy" if f[0] == "rosy" else f[0], {"plant": paint("plant", {"far_": 40.0, "petal": f[1], "petal2": f[2]})})]; add.call(f[0], 90, 0.8, 0.8, 1.25, 42.0, false, 0.02, 0.6, {"patch": f[3], "rare": 0.10})
	add.call("wing", 3, 0.6, 1.0, 1.0, 34.0, false, 0.0, 0.0); return o
func pool(o: Vector3, level: float) -> MeshInstance3D: # a round lotus pool: the same water as the lake
	var v := PackedVector3Array(); var c := PackedColorArray(); var ix := PackedInt32Array()
	for j in 13: for i in 33: var a := TAU * i / 32.0; var d := j * 0.48; v.append(Vector3(cos(a) * d, 0, sin(a) * d)); c.append(Color(clampf((1.0 - smoothstep(2.5, 6.0, d) - level) / 0.6, 0.0, 1.0), 0, 0))
	for j in 12: for i in 32: var k := j * 33 + i; ix.append_array([k, k + 33, k + 1, k + 1, k + 33, k + 34])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_TEX_UV] = PackedVector2Array(Array(v).map(func(q: Vector3): return Vector2(o.x + q.x, o.z + q.z))); a[Mesh.ARRAY_INDEX] = ix; var e := ArrayMesh.new(); e.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); e.surface_set_material(0, paint("water", {"flow": 0.0, "sun": lv.sun.basis.z, "mirror": 1.0 if mirrors else 0.0})); var n := MeshInstance3D.new(); n.mesh = e; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return n
func plants() -> void:
	Ridge.deep = true; lv.tower = Ridge.at(Ridge.path_x(-78.0), -78.0); _trees(); _stones(); _meadow(); _shore(); Ridge.deep = false
func _stand(mesh: Mesh, list: Array, wide: float) -> void: # trees: picture, shadow, and a trunk nobody can walk through
	lv._many(mesh, list, 230.0, true); var trunk := CylinderShape3D.new(); trunk.radius = wide * 1.1; trunk.height = 6.0
	for t: Transform3D in list: trees.append(t.origin); if absf(t.origin.x - Ridge.path_x(t.origin.z)) < 24.0: lv._block(t.origin, wide * 1.05 * t.basis.get_scale().x, 4.0); lv._lens(trunk, t)
func _put(d: float, z: float, size: float, turn := -1.0, sink := 0.05) -> Transform3D: return Transform3D(Basis(Vector3.UP, turn if turn >= 0.0 else r.randf() * TAU).scaled(Vector3.ONE * size), Ridge.at(Ridge.path_x(z) + d, z) - Vector3.UP * sink * size)
func _apart(list: Array, gap: float) -> Array: # crowns need room; nothing big in front of the lake, the waterfall and the arenas
	var o := []
	for t: Transform3D in list:
		var p := t.origin; var d := p.x - Ridge.path_x(p.z); if Ridge.stream(p.x, p.z) < 5.5 or Ridge.lake(p.x, p.z) < 1.35 or (d > 3.0 and d < 22.0 and p.z > -30.0 and p.z < -17.0) or (d < 0.0 and p.z > 40.0 and p.z < 70.0 and d > -24.0): continue
		var ok := true; for q: Vector3 in trees: if Vector2(q.x - p.x, q.z - p.z).length() < gap: ok = false; break
		if ok: trees.append(p); o.append(t)
	return o
func _trees() -> void:
	var bark := paint("bark", {"tone": Color(0.52, 0.40, 0.32)}); var pale := paint("bark", {"tone": Color(0.66, 0.57, 0.48)}); var dark := paint("bark", {"tone": Color(0.40, 0.29, 0.26)})
	var fresh := leaf("leaves", Color(0.11, 0.24, 0.20), Color(0.30, 0.43, 0.18), Color(0.68, 0.71, 0.33)); var cool := leaf("small_leaves", Color(0.09, 0.21, 0.21), Color(0.21, 0.37, 0.23), Color(0.53, 0.65, 0.37)); var olive := leaf("leaves", Color(0.14, 0.24, 0.17), Color(0.38, 0.46, 0.16), Color(0.77, 0.73, 0.30)); var pink := leaf("petals", Color(0.44, 0.21, 0.32), Color(0.80, 0.46, 0.54), Color(0.99, 0.82, 0.80)); var gold := leaf("petals", Color(0.42, 0.27, 0.10), Color(0.83, 0.58, 0.16), Color(0.99, 0.86, 0.42)); var lime := leaf("small_leaves", Color(0.13, 0.28, 0.16), Color(0.40, 0.55, 0.15), Color(0.80, 0.82, 0.32))
	_stand(shape("tree3", {"bark": dark, "leaf": cool}), [_put(12.5, 58.0, 1.0, 0.6), _put(-13.0, 9.0, 0.95), _put(12.5, -47.0, 1.05)], 0.75)
	_stand(shape("willow", {"bark": bark, "leaf": lime, "strand": leaf("long_leaves", Color(0.12, 0.27, 0.16), Color(0.37, 0.52, 0.16), Color(0.76, 0.80, 0.32), {"cut": 0.4})}), [_put(-14.5, 39.5, 1.0, 2.0), _put(-11.5, -21.5, 0.85, 0.5)], 0.42)
	_stand(shape("tree2", {"bark": dark, "leaf": pink}), [_put(-7.0, 66.5, 0.95, 1.0), _put(8.5, 36.0, 1.0), _put(-8.0, -36.0, 1.0), _put(9.5, 12.0, 0.9)], 0.30)
	_stand(shape("tree2", {"bark": bark, "leaf": gold}), [_put(-9.5, 24.0, 0.95), _put(9.0, -12.0, 1.0), _put(-12.5, -52.0, 1.0)], 0.30)
	for k in [["tree0", fresh, bark, 34, 7.5, 40.0, 0.85, 1.30, 4.6, 0.40], ["tree1", cool, pale, 30, 9.0, 46.0, 0.80, 1.25, 4.8, 0.36], ["tree4", olive, pale, 16, 8.5, 34.0, 0.85, 1.20, 5.4, 0.30], ["tree2", fresh, dark, 30, 6.5, 30.0, 0.80, 1.20, 4.0, 0.30], ["tree5", lime, bark, 44, 5.0, 26.0, 0.75, 1.35, 2.6, 0.16], ["tree0", olive, dark, 26, 14.0, 60.0, 1.0, 1.5, 5.0, 0.40]]: _stand(shape(k[0], {"bark": k[2], "leaf": k[1]}), _apart(lv._spread(k[3], k[4], k[5], Vector2(k[6], k[7]), 0.05, 0.42, 0.06), k[8]), k[9])
	var small := {"flutter": 0.6}; var b0 := leaf("small_leaves", Color(0.10, 0.23, 0.19), Color(0.27, 0.41, 0.19), Color(0.62, 0.68, 0.33), small); var b1 := leaf("leaves", Color(0.14, 0.26, 0.16), Color(0.41, 0.50, 0.19), Color(0.80, 0.77, 0.37), small); var b2 := leaf("petals", Color(0.38, 0.17, 0.30), Color(0.76, 0.36, 0.50), Color(0.98, 0.74, 0.76), small)
	for k in [["bush0", b0, 75, 3.6, 22.0, 0.8, 1.5], ["bush2", b0, 46, 5.0, 34.0, 0.9, 1.7], ["bush1", b1, 60, 3.0, 18.0, 0.8, 1.5], ["bush1", b2, 26, 3.4, 16.0, 0.8, 1.3]]: lv._many(shape(k[0], {"leaf": k[1]}), lv._spread(k[2], k[3], k[4], Vector2(k[5], k[6]), 0.06, 0.55, 0.3), 90.0, true)
func _hard(mesh: Mesh, list: Array, block := true) -> void: # stones: seen, felt by the camera, and in the way
	lv._many(mesh, list, 160.0, true); var hull: Shape3D = mesh.create_convex_shape(true, true)
	for t: Transform3D in list: lv.rocks.append(t * mesh.get_aabb()); lv._lens(hull, t); if block: lv._block(t.origin - Vector3.UP * 0.3, 0.72 * t.basis.get_scale().x, 1.3 * t.basis.get_scale().x)
func _stones() -> void:
	var m := paint("rock"); var x := Ridge.path_x(Ridge.STREAM); var kinds := []; for i in 4: kinds.append(shape("rock%d" % i, {"stone": m}))
	var near := [[], [], [], []]
	for i in 4: near[i].append_array(lv._spread(15, 3.4, 15.0, Vector2(0.45, 1.25), 0.10, 0.45)); near[i].append_array(lv._spread(14, 14.0, 40.0, Vector2(1.4, 3.4), 0.14, 0.30))
	var lake := Vector2(Ridge.path_x(Ridge.LAKE.y) + Ridge.LAKE.x, Ridge.LAKE.y)
	for a in [[-0.75, 1.0], [-0.95, 0.6], [2.2, 1.2], [2.45, 0.7], [3.3, 1.3], [3.55, 0.8], [-2.2, 1.1], [-2.0, 0.6], [1.25, 0.55]]: # groups round the lake
		var q := Vector2(cos(a[0]), sin(a[0])) * Ridge.LAKE_R; var e := 1.12; near[r.randi() % 4].append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * a[1]), Ridge.at(lake.x + q.x * e, lake.y + q.y * e) - Vector3.UP * 0.12))
	for a in [[-3.4, 2.7, 0.65], [3.3, 3.0, 0.75], [-3.6, -3.0, 0.8], [3.5, -3.3, 0.6], [6.5, 3.4, 0.9], [7.5, -3.2, 1.0], [-6.8, 3.0, 0.8], [-7.6, -2.9, 0.7], [10.0, 3.7, 1.1], [11.0, -5.0, 1.2], [15.0, 3.8, 1.0], [16.8, 1.6, 0.9], [14.4, -7.0, 1.3], [-9.8, 2.2, 0.9], [-10.2, -2.4, 1.0], [5.0, 0.5, 0.42], [-5.4, -0.6, 0.38], [9.4, -1.6, 0.5]]: near[r.randi() % 4].append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * a[2]), Ridge.at(x + a[0], Ridge.STREAM + a[1]) - Vector3.UP * 0.15 * a[2]))
	for i in 4: _hard(kinds[i], near[i].filter(func(t: Transform3D) -> bool: return t.origin.z > -79.0 or absf(t.origin.x - Ridge.walk_x(t.origin.z)) > 7.0)) # level 2 begins behind the tower: its way stays free
	var y := Ridge.stream_y(x + 14.0, -29.5) - 0.7; var wall := [[], [], []] # cliffs: which, across, along, turn, size, lift
	for a in [[2, 21.4, -31.2, -1.27, 1.0, 0.0], [0, 20.6, -39.0, -1.05, 1.05, 0.0], [1, 20.8, -23.6, -1.75, 1.1, 0.0], [0, 27.0, -20.0, -1.6, 1.3, 1.0], [2, 28.0, -37.0, -1.3, 1.2, 1.0], [1, 16.6, -44.5, -0.7, 0.9, 0.4]]: wall[a[0]].append(Transform3D(Basis(Vector3.UP, a[3]).scaled(Vector3.ONE * a[4]), Vector3(x + a[1], y + a[5], a[2])))
	for a in [[0, 21.0, 60.0, -1.5, 1.3], [1, 19.0, 46.0, -1.7, 1.2], [2, 25.0, 30.0, -1.5, 1.2], [0, 20.0, 20.0, -1.4, 1.2], [1, 19.5, -2.0, -1.6, 1.3], [2, 26.0, 6.0, -1.5, 1.1], [0, 18.5, -60.0, -1.5, 1.1]]: var h := Ridge.at(Ridge.path_x(a[2]) + a[1], a[2]); wall[a[0]].append(Transform3D(Basis(Vector3.UP, a[3]).scaled(Vector3.ONE * a[4]), h - Vector3.UP * 1.6))
	for i in 3:
		var c := shape("cliff%d" % i, {"stone": m}); lv._many(c, wall[i], 260.0, true); var hull: Shape3D = c.create_convex_shape(true, true)
		for t: Transform3D in wall[i]: lv.rocks.append(t * c.get_aabb()); var b := StaticBody3D.new(); b.collision_layer = 17; b.collision_mask = 0; var s := CollisionShape3D.new(); s.shape = hull; s.scale = Vector3.ONE * t.basis.get_scale().x; b.add_child(s); b.transform = Transform3D(t.basis.orthonormalized(), t.origin); lv.add_child(b)
func _meadow() -> void: # thick near the path, thinner out on the slopes; flowers in drifts of one colour
	var near := []; var far := []; var white := []; var blue := []; var rosy := []; var fern_ := []; var n := FastNoiseLite.new(); n.frequency = 0.07; n.seed = 9
	for i in 15000:
		var z := r.randf_range(-92.0, 88.0); var d := (1.35 + pow(r.randf(), 1.55) * 19.0) * (1.0 if r.randf() < 0.5 else -1.0); var x := Ridge.path_x(z) + d; var h := Ridge.height(x, z); var g := Vector3(h - Ridge.height(x + 0.5, z), 0.5, h - Ridge.height(x, z + 0.5)).normalized()
		if g.y < 0.76 or Vector2(x - lv.tower.x, z - lv.tower.z).length() < 3.2: continue
		if (z > 38.0 and z < 68.0 and Ridge.depth(x, z) > -0.24) or (z > -40.0 and z < -16.0 and Ridge.depth(x, z) > -0.24): continue
		var s := r.randf_range(0.70, 1.25) * (0.62 if absf(d) < 2.0 else 1.0) * (1.0 + 0.35 * n.get_noise_2d(x * 0.6, z * 0.6)); var t := Transform3D(Basis(Quaternion(Vector3.UP, Vector3.UP.lerp(g, 0.6).normalized())) * Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(s, s * r.randf_range(0.8, 1.2), s)), Vector3(x, h - 0.02, z)); near.append(t); if i % 2 == 0: far.append(t)
		var k := n.get_noise_2d(x, z); if i % 5 == 0 and k > 0.20: (white if n.get_noise_2d(x * 0.4 + 90.0, z * 0.4) > 0.06 else (blue if n.get_noise_2d(x * 0.4, z * 0.4 + 70.0) > 0.0 else rosy)).append(Transform3D(t.basis.orthonormalized().scaled(Vector3.ONE * r.randf_range(0.8, 1.25)), t.origin))
		if i % 40 == 7: fern_.append(Transform3D(t.basis.orthonormalized().scaled(Vector3.ONE * r.randf_range(0.8, 1.5)), t.origin))
	var gm := paint("plant", {"far_": 34.0}); lv._many(shape("grass", {"plant": gm}), near, 42.0); lv._many(shape("grass_far", {"plant": paint("plant", {"far_": 78.0})}), far, 86.0, false, 26.0)
	for q in [["daisy", white, Color(0.95, 0.94, 0.90), Color(0.99, 0.88, 0.80)], ["bell", blue, Color(0.30, 0.42, 0.86), Color(0.52, 0.42, 0.85)], ["daisy", rosy, Color(0.92, 0.42, 0.55), Color(0.98, 0.66, 0.60)]]: lv._many(shape(q[0], {"plant": paint("plant", {"far_": 40.0, "petal": q[2], "petal2": q[3]})}), q[1], 48.0)
	var wing := PlaneMesh.new(); wing.size = Vector2(0.15, 0.12); wing.subdivide_width = 1; wing.material = paint("butterfly"); var fly := []; var spots: Array = white + blue + rosy; for i in 46: if spots.size() > 0: fly.append(Transform3D(Basis.IDENTITY, (spots[r.randi() % spots.size()] as Transform3D).origin))
	lv._many(wing, fly, 34.0)
	lv._many(shape("fern", {"plant": paint("plant", {"far_": 52.0, "leaf_": Color(0.36, 0.56, 0.20), "still": 0.0})}), fern_, 58.0)
func _shore() -> void: # reeds and lotus
	var reeds := []; var pads := []; var lake := Vector2(Ridge.path_x(Ridge.LAKE.y) + Ridge.LAKE.x, Ridge.LAKE.y)
	for i in 150:
		var a := r.randf() * TAU; var gap := sin(a * 2.0 + 0.9) + sin(a * 5.0) * 0.5; if gap < 0.15: continue
		var q := Vector2(cos(a), sin(a)) * Ridge.LAKE_R * r.randf_range(0.93, 1.12); if q.x > 4.5: continue
		reeds.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.7, 1.15)), Ridge.at(lake.x + q.x, lake.y + q.y) - Vector3.UP * 0.03))
	for i in 70: var x := Ridge.path_x(Ridge.STREAM) + r.randf_range(-9.0, 13.0); var z := Ridge.STREAM + r.randf_range(-5.0, 5.0); if absf(x - Ridge.path_x(z)) > 2.6 and absf(Ridge.depth(x, z) + 0.05) < 0.14: reeds.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.5, 0.85)), Ridge.at(x, z)))
	for g in [[-0.55, 0.45, 9], [0.45, 0.55, 8], [-0.2, -0.62, 7], [0.55, -0.15, 5]]: for i in g[2]: var q := Vector2(g[0], g[1]) * Ridge.LAKE_R + Vector2(r.randfn(0, 1.1), r.randfn(0, 1.1)); if Ridge.lake(lake.x + q.x, lake.y + q.y) < 0.86: pads.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(0.8, 1.15)), Vector3(lake.x + q.x, Ridge.lake_y() + 0.015, lake.y + q.y)))
	lv._many(shape("reeds", {"plant": paint("plant", {"far_": 85.0, "leaf_": Color(0.42, 0.56, 0.20)})}), reeds, 90.0, true); lv._many(shape("lotus", {"plant": paint("plant", {"far_": 95.0, "still": 1.0, "leaf_": Color(0.22, 0.47, 0.25), "petal": Color(0.94, 0.45, 0.62), "petal2": Color(1.0, 0.86, 0.88)})}), pads, 100.0)
# ------------------------------------------------ far hills: soft wooded backs, each row paler and bluer
func hills() -> void:
	for k in 5:
		var v := PackedVector3Array(); var c := PackedColorArray(); var R: float = [150.0, 215.0, 310.0, 440.0, 640.0][k]; var N := 900; var n := FastNoiseLite.new(); n.seed = 40 + k; n.frequency = [0.0100, 0.0075, 0.0055, 0.0040, 0.0030][k]; n.fractal_octaves = 3; n.fractal_gain = 0.38; var top := []; var H: float = [-14.0, 3.0, 26.0, 56.0, 98.0][k]; var amp: float = [16.0, 24.0, 40.0, 66.0, 104.0][k]; var grain: float = [0.55, 0.75, 1.0, 1.35, 1.8][k]
		for i in N + 1: var a := TAU * i / N; var p := Vector2(cos(a), sin(a)) * R; var bump := absf(sin(a * R / (5.2 * grain) + n.get_noise_2d(p.x * 9.0, p.y * 9.0) * 4.0)) * 2.1 * grain; top.append(Vector3(p.x, H + n.get_noise_2d(p.x, p.y) * amp + bump, p.y))
		for i in N:
			var a: Vector3 = top[i]; var b: Vector3 = top[i + 1]; var a0 := Vector3(a.x, -90, a.z); var b0 := Vector3(b.x, -90, b.z); var far := 14; var e := clampf(((top[(i + far) % N] as Vector3).y - (top[(i - far + N) % N] as Vector3).y) / (TAU * R * 28.0 / N) * -1.6, -1.0, 1.0)
			v.append_array([a, b, a0, b, b0, a0]); c.append_array([Color(1, e, 0), Color(1, e, 0), Color(0, e, 0), Color(1, e, 0), Color(0, e, 0), Color(0, e, 0)])
		var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = v; arr[Mesh.ARRAY_COLOR] = c; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); var s := paint("hills", {"tone": [Color(0.24, 0.42, 0.20), Color(0.23, 0.43, 0.28), Color(0.27, 0.47, 0.42), Color(0.35, 0.54, 0.60), Color(0.46, 0.63, 0.76)][k], "low": -46.0, "high": H + amp * 0.12, "far_": [0.05, 0.14, 0.24, 0.36, 0.50][k], "grain": grain, "sun": lv.sun.basis.z}); m.surface_set_material(0, s)
		var i := MeshInstance3D.new(); i.name = "Hill%d" % k; i.mesh = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lv.add_child(i); lv.hills.append(s)
