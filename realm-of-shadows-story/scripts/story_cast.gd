class_name StoryCast
## The people in the opening story. Everyone shares the knight's body and animations; the
## royal family get their own colours plus gowns, hair, crowns and a beard built in code.

const KNIGHT := "res://assets/characters/Knight.glb"
const GEAR := ["1H_Sword_Offhand", "Badge_Shield", "Rectangle_Shield", "Round_Shield", "Spike_Shield", "1H_Sword", "2H_Sword", "Knight_Helmet"]
const LOOPS := ["Idle", "Walking_A", "Walking_B", "Walking_Backwards", "Running_A", "Running_B", "Jump_Idle", "Unarmed_Idle", "2H_Melee_Idle", "Blocking", "Walking_D_Skeletons", "Running_C", "Idle_Combat", "Cheer"]
const GOLD := Color(1.0, 0.74, 0.22)

static func prince() -> Node3D:
	var n := _person("", 0.80)
	_show(n, "1H_Sword")
	_finish(n, "hero")
	return n

static func king() -> Node3D:
	var n := _person("king", 0.86)
	_show(n, "1H_Sword")
	var head := _bone(n, "head")
	var hair := Color(0.80, 0.77, 0.73)
	_blob(head, Vector3(0, 0.02, 0.30), Vector3(0.37, 0.27, 0.25), hair)
	_blob(head, Vector3(0, -0.16, 0.36), Vector3(0.20, 0.20, 0.16), hair)
	for s in [-1.0, 1.0]:
		var m := _blob(head, Vector3(0.13 * s, 0.215, 0.50), Vector3(0.17, 0.055, 0.07), hair)
		m.rotation.z = -0.22 * s
	crown(head, 0.50, 0.26, 0.96)
	_finish(n, "hero")
	return n

static func queen() -> Node3D:
	var n := _person("queen", 0.78)
	_lady(n, Color(0.10, 0.47, 0.42), Color(0.46, 0.19, 0.10), 0.62)
	crown(_bone(n, "head"), 0.44, 0.22, 1.10)
	_finish(n, "hero")
	return n

static func princess() -> Node3D:
	var n := _person("princess", 0.72)
	_lady(n, Color(0.95, 0.52, 0.64), Color(0.93, 0.72, 0.36), 0.40)
	crown(_bone(n, "head"), 0.40, 0.15, 1.06)
	_finish(n, "hero")
	return n

static func skeleton(kind: String, weapon: String, size := 0.78, tint := Color.WHITE, eye := Color(1.0, 0.78, 0.42), glow := 2.2) -> Node3D:
	var n := _load("res://assets/characters/Skeleton_%s.glb" % kind, size)
	if weapon != "":
		_bone(n, "handslot.r").add_child(load("res://assets/weapons/%s.gltf" % weapon).instantiate())
	for mi in n.find_children("*Eyes", "MeshInstance3D", true, false):
		mi.material_override = Fx.glow_material(eye, glow)
	Toon.apply(n, "boss" if size > 1.2 else "enemy", tint)
	Toon.add_blob(n, 0.5 * size / 0.78)
	return n

static func varkhul() -> Node3D:
	var n := skeleton("Warrior", "Skeleton_Axe", 1.95, Color(0.55, 0.5, 0.6), Color(1.0, 0.25, 0.1), 6.0)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.25, 0.1)
	l.light_energy = 1.6
	l.omni_range = 7.0
	l.position.y = 2.4
	n.add_child(l)
	return n

static func play(n: Node3D, clip: String, blend := 0.2, speed := 1.0) -> void:
	var ap: AnimationPlayer = n.get_meta("ap")
	if ap.has_animation(clip):
		ap.play(clip, blend, speed)

## A glowing heirloom on a gold ring: she wears it, then it is all he has left of her.
static func pendant(size := 1.0) -> Node3D:
	var n := Node3D.new()
	var ring := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.075
	t.outer_radius = 0.105
	t.rings = 20
	t.ring_segments = 6
	ring.mesh = t
	ring.rotation.x = PI * 0.5
	ring.set_surface_override_material(0, _mat(GOLD))
	n.add_child(ring)
	var gem := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.062
	s.height = 0.14
	s.radial_segments = 6
	s.rings = 3
	gem.mesh = s
	var gm := _mat(Color(0.20, 0.62, 0.95))
	gm.emission_enabled = true
	gm.emission = Color(0.12, 0.50, 0.85)
	gm.emission_energy_multiplier = 1.0
	gem.set_surface_override_material(0, gm)
	n.add_child(gem)
	# the loop it hangs from, and a soft halo
	var loop := ring.duplicate()
	loop.scale = Vector3.ONE * 0.28
	loop.position.y = 0.118
	n.add_child(loop)
	Toon.apply(n, "prop")
	var halo := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2.ONE * 0.55
	var hm := StandardMaterial3D.new()
	hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	hm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	hm.billboard_keep_scale = true
	hm.albedo_texture = Fx.glow_dot()
	hm.albedo_color = Color(0.25, 0.65, 1.0, 0.55)
	halo.mesh = q
	halo.material_override = hm
	n.add_child(halo)
	n.scale = Vector3.ONE * size
	return n

static func bone_of(n: Node3D, bone: String) -> BoneAttachment3D:
	return _bone(n, bone)

# ---------------- building blocks ----------------

static func _load(file: String, size: float) -> Node3D:
	var root := Node3D.new()
	var m: Node3D = load(file).instantiate()
	m.scale = Vector3.ONE * size
	root.add_child(m)
	var ap: AnimationPlayer = m.find_child("AnimationPlayer", true, false)
	for c in LOOPS:
		if ap.has_animation(c):
			ap.get_animation(c).loop_mode = Animation.LOOP_LINEAR
	root.set_meta("ap", ap)
	root.set_meta("size", size)
	return root

static func _person(look: String, size: float) -> Node3D:
	var n := _load(KNIGHT, size)
	for g in GEAR:
		n.find_child(g, true, false).visible = false
	if look != "":
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = load("res://assets/story/%s.png" % look)
		for mi in n.find_children("Knight_*", "MeshInstance3D", true, false):
			mi.set_surface_override_material(0, mat)
	return n

static func _finish(n: Node3D, role: String) -> void:
	Toon.apply(n, role)
	Toon.add_blob(n, 0.55)

static func _show(n: Node3D, part: String, on := true) -> void:
	n.find_child(part, true, false).visible = on

static func _bone(n: Node3D, bone: String) -> BoneAttachment3D:
	var sk: Skeleton3D = n.find_child("Skeleton3D", true, false)
	var b := BoneAttachment3D.new()
	b.bone_name = bone
	sk.add_child(b)
	return b

static func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	return m

static func _add(parent: Node3D, mesh: Mesh, c: Color, pos := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.set_surface_override_material(0, _mat(c))
	parent.add_child(mi)
	return mi

static func _blob(parent: Node3D, pos: Vector3, r: Vector3, c: Color) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = 1.0
	s.height = 2.0
	s.radial_segments = 14
	s.rings = 8
	var mi := _add(parent, s, c, pos)
	mi.scale = r
	return mi

## Gown over the knight's hidden armour, long hair over the short cut. Rest heights of the
## bones are subtracted so every profile below is written in plain model height.
static func _lady(n: Node3D, cloth: Color, hair: Color, hair_end: float) -> void:
	for p in ["Knight_Body", "Knight_LegLeft", "Knight_LegRight", "Knight_Cape"]:
		_show(n, p, false)
	var chest := _bone(n, "chest")
	var hips := _bone(n, "hips")
	var cy := 0.9726
	var hy := 0.4057
	var trim := Color(1.0, 0.86, 0.52)
	_add(chest, lathe([Vector2(0.17, 1.30), Vector2(0.30, 1.24), Vector2(0.335, 1.12), Vector2(0.31, 0.95), Vector2(0.27, 0.80), Vector2(0.28, 0.70)], cy), cloth)
	_add(chest, lathe([Vector2(0.15, 1.33), Vector2(0.26, 1.31), Vector2(0.31, 1.25), Vector2(0.29, 1.22)], cy), trim)
	_add(hips, lathe([Vector2(0.27, 0.84), Vector2(0.33, 0.74), Vector2(0.43, 0.55), Vector2(0.52, 0.32), Vector2(0.60, 0.08)], hy, 0.035), cloth)
	_add(hips, lathe([Vector2(0.60, 0.09), Vector2(0.625, 0.07), Vector2(0.625, 0.015), Vector2(0.58, 0.0)], hy, 0.035), trim)
	_add(hips, lathe([Vector2(0.275, 0.85), Vector2(0.305, 0.82), Vector2(0.315, 0.77), Vector2(0.29, 0.74)], hy), trim)
	var head := _bone(n, "head")
	_add(head, hair_mesh(hair_end), hair)
	_blob(head, Vector3(0, 0.155, 0.475), Vector3(0.085, 0.030, 0.03), Color(0.80, 0.30, 0.33))

## Surface of revolution from (radius, height) points, top to bottom; `folds` ripples the hem.
static func lathe(profile: Array, base_y: float, folds := 0.0, segs := 28) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows := profile.size()
	for i in rows:
		var p: Vector2 = profile[i]
		for s in segs + 1:
			var a := TAU * s / segs
			var r := p.x + sin(a * 7.0) * folds * (float(i) / (rows - 1))
			st.add_vertex(Vector3(sin(a) * r, p.y - base_y, cos(a) * r))
	_grid(st, rows, segs + 1)
	st.generate_normals()
	return st.commit()

static func _grid(st: SurfaceTool, rows: int, cols: int, flip := false, base := 0) -> void:
	for i in rows - 1:
		for s in cols - 1:
			var a := base + i * cols + s
			var b := a + cols
			var q := [a, a + 1, b, a + 1, b + 1, b]
			if flip:
				q.reverse()
			for k in q:
				st.add_index(k)

## Long hair: a shell over the head that parts around the face and falls down the back.
## Built as an outer and an inner skin so it is solid from every side.
static func hair_mesh(end_y: float) -> ArrayMesh:
	var prof := [Vector3(0.02, 2.40, 0.0), Vector3(0.30, 2.36, 0.0), Vector3(0.47, 2.25, 0.0), Vector3(0.565, 2.08, 0.0),
		Vector3(0.600, 1.90, 0.0), Vector3(0.625, 1.72, 0.50), Vector3(0.625, 1.66, 0.95), Vector3(0.615, 1.60, 1.12), Vector3(0.60, 1.38, 1.22),
		Vector3(0.56, 1.15, 1.45), Vector3(0.50, end_y + 0.18, 1.75), Vector3(0.36, end_y, 2.1)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cols := 29
	for skin in 2:
		for i in prof.size():
			var p: Vector3 = prof[i]
			for s in cols:
				var a: float = lerp(p.z, TAU - p.z, float(s) / (cols - 1))
				var wave: float = sin(a * 9.0) * 0.018 * clampf((2.1 - p.y) * 2.0, 0.0, 1.0)
				var r: float = (p.x + wave) * (1.0 if skin == 0 else 0.93)
				st.add_vertex(Vector3(sin(a) * r, p.y - 1.2414, cos(a) * r * 0.96 - 0.01))
		_grid(st, prof.size(), cols, skin == 1, skin * prof.size() * cols)
	st.generate_normals()
	return st.commit()

static func crown(parent: Node3D, r: float, h: float, y: float) -> Node3D:
	var root := Node3D.new()
	root.position.y = y
	parent.add_child(root)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 16
	for skin in 2:
		var rr := r * (1.0 if skin == 0 else 0.92)
		for row in 2:
			for s in n + 1:
				var a := TAU * s / n
				var top := h * (1.0 if s % 2 == 0 else 0.5)
				var rad := rr * (1.1 if row == 0 else 1.0)
				st.add_vertex(Vector3(sin(a) * rad, top if row == 0 else 0.0, cos(a) * rad))
		_grid(st, 2, n + 1, skin == 1, skin * 2 * (n + 1))
	st.generate_normals()
	_add(root, st.commit(), GOLD)
	for i in 4:
		var a := TAU * i / 4.0
		_blob(root, Vector3(sin(a) * r * 1.05, h * 0.36, cos(a) * r * 1.05), Vector3.ONE * 0.05, Color(0.85, 0.10, 0.18) if i % 2 == 0 else Color(0.2, 0.5, 0.95))
	return root
