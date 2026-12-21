class_name Models
## Loads models once, gives their shared meshes the game's materials, and places them by real-world size.
static var _scenes := {}
static var _mesh := {}
static var _tints := {}

static func _fix(mesh: Mesh, model: String) -> void:
	for i in mesh.get_surface_count():
		var m := mesh.surface_get_material(i)
		if m == null: continue
		var n := m.resource_name
		if n.contains("."): n = n.get_slice(".", 0)
		if n.begins_with("ZE_"): mesh.surface_set_material(i, Mats.ze(n.substr(3)))
		elif model.begins_with("FOL_"): mesh.surface_set_material(i, Mats.leafy(m))

static func scene(path: String, model: String) -> PackedScene:
	if _scenes.has(path): return _scenes[path]
	var ps: PackedScene = load(path)
	var s := ps.instantiate()
	for mi in s.find_children("*", "MeshInstance3D", true, false): _fix(mi.mesh, model)
	s.free()
	_scenes[path] = ps
	return ps

static func path_of(n: String) -> String:
	return "res://models/ArmoredLocomotive/ArmoredLocomotive.fbx" if n == "ArmoredLocomotive" else "res://models/%s.glb" % n

## The single joined mesh of a static model.
static func mesh(n: String) -> Mesh:
	if not _mesh.has(n):
		var s := scene(path_of(n), n).instantiate()
		_mesh[n] = s.find_children("*", "MeshInstance3D", true, false)[0].mesh
		s.free()
	return _mesh[n]

static func bounds(root: Node3D) -> AABB:
	var out := AABB(); var first := true
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var t := Transform3D.IDENTITY; var n: Node = mi
		while n != root: t = n.transform * t; n = n.get_parent()
		var b: AABB = t * mi.get_aabb()
		out = b if first else out.merge(b); first = false
	return out

## Static model, bottom-centred at pos, scaled so its length (or height) equals size.
static func place(n: String, parent: Node3D, pos: Vector3, rot_y: float, size: float, by_height := false, tint = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); mi.mesh = mesh(n); mi.name = n
	var a := mi.mesh.get_aabb().size
	var s := size / maxf(0.0001, a.y if by_height else maxf(a.x, a.z))
	if size < 0: s = -size                      # negative: the model's own metres times this
	mi.transform = Transform3D(Basis(Vector3.UP, rot_y).scaled(Vector3.ONE * s), pos)
	if tint != null:
		for i in mi.mesh.get_surface_count(): mi.set_surface_override_material(i, tinted(mi.mesh.surface_get_material(i), tint))
	parent.add_child(mi)
	return mi

static func tinted(m: Material, t: Vector3) -> Material:
	if not m is BaseMaterial3D: return m
	var k := [m, t]
	if not _tints.has(k):
		var d := m.duplicate() as BaseMaterial3D
		var c := d.albedo_color.srgb_to_linear()
		d.albedo_color = Color(c.r * t.x, c.g * t.y, c.b * t.z, c.a).linear_to_srgb()
		_tints[k] = d
	return _tints[k]

## Model kept as a node tree (moving parts), inside a wrapper with the same placement rule.
static func tree(n: String, parent: Node3D, pos: Vector3, rot_y: float, size: float) -> Node3D:
	var wrap := Node3D.new(); wrap.name = n; parent.add_child(wrap)
	var inst: Node3D = scene(path_of(n), n).instantiate(); wrap.add_child(inst)
	var b := bounds(wrap); var s := size / maxf(b.size.x, b.size.z)
	inst.scale = Vector3.ONE * s
	inst.position = Vector3(-(b.position.x + b.size.x / 2) * s, -b.position.y * s, -(b.position.z + b.size.z / 2) * s)
	wrap.position = pos; wrap.rotation.y = rot_y
	return wrap

static func box_body(parent: Node3D, size: Vector3, pos: Vector3, rot: Vector3, layer: int) -> StaticBody3D:
	var b := StaticBody3D.new(); b.collision_layer = layer; b.collision_mask = 0
	var c := CollisionShape3D.new(); var s := BoxShape3D.new(); s.size = size; c.shape = s
	b.add_child(c); b.position = pos; b.rotation = rot; parent.add_child(b)
	return b
