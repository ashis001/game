class_name EdibleProp
extends Node3D

const VisualFX = preload("res://scripts/visual_fx.gd")

signal swallowed(prop: EdibleProp, by_hole: Node3D)

enum Kind { CONE, CRATE, DONUT, BENCH, CAR, TREE, HOUSE, TOWER, MAGNET_BOOST }

var kind: Kind = Kind.CONE
var tier: int = 1
var required_radius: float = 0.75
var points: int = 10
var mass_gain: float = 0.08
var is_boost: bool = false
var is_being_swallowed: bool = false
var primary_color: Color = Color(1.0, 0.5, 0.2)
var drive_dir: Vector3 = Vector3.ZERO
var drive_speed: float = 0.0

var _visual_root: Node3D
var _spin_part: Node3D
var _bob_time: float = 0.0
var _bonk_cd: float = 0.0


func setup(p_kind: Kind, pos: Vector3, p_drive_dir: Vector3 = Vector3.ZERO) -> void:
	kind = p_kind
	position = pos
	drive_dir = p_drive_dir
	_bob_time = randf() * TAU

	_visual_root = Node3D.new()
	add_child(_visual_root)

	# Soft grounded contact shadow disc under every prop
	var shadow_disc := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2.4, 2.4)
	shadow_disc.mesh = quad
	shadow_disc.rotation_degrees.x = -90.0
	shadow_disc.position.y = 0.018
	var sh_mat := StandardMaterial3D.new()
	sh_mat.albedo_texture = VisualFX.make_shadow_disc_texture()
	sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sh_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow_disc.material_override = sh_mat
	add_child(shadow_disc)

	match kind:
		Kind.CONE:
			tier = 1
			required_radius = 0.65
			points = 10
			mass_gain = 0.07
			primary_color = Color(1.0, 0.42, 0.08)
			_build_cone()
		Kind.CRATE:
			tier = 1
			required_radius = 0.78
			points = 15
			mass_gain = 0.09
			_build_crate()
		Kind.DONUT:
			tier = 2
			required_radius = 1.05
			points = 28
			mass_gain = 0.13
			primary_color = Color(1.0, 0.38, 0.68)
			_build_donut()
		Kind.BENCH:
			tier = 2
			required_radius = 1.15
			points = 32
			mass_gain = 0.14
			primary_color = Color(0.76, 0.48, 0.24)
			_build_bench()
		Kind.CAR:
			tier = 3
			required_radius = 1.52
			points = 65
			mass_gain = 0.24
			if drive_dir.length() > 0.1:
				drive_speed = randf_range(3.2, 4.6)
				rotation.y = atan2(drive_dir.x, drive_dir.z)
			_build_car()
		Kind.TREE:
			tier = 4
			required_radius = 2.02
			points = 115
			mass_gain = 0.34
			primary_color = Color(0.22, 0.74, 0.36)
			_build_tree()
		Kind.HOUSE:
			tier = 5
			required_radius = 2.6
			points = 220
			mass_gain = 0.5
			primary_color = Color(0.92, 0.30, 0.26)
			_build_house()
		Kind.TOWER:
			tier = 6
			required_radius = 3.25
			points = 500
			mass_gain = 0.75
			primary_color = Color(1.0, 0.84, 0.2)
			_build_tower()
		Kind.MAGNET_BOOST:
			tier = 1
			required_radius = 0.5
			points = 50
			mass_gain = 0.06
			is_boost = true
			primary_color = Color(1.0, 0.85, 0.15)
			_build_boost_orb()

	if drive_dir.length() <= 0.1 and not is_boost:
		rotation.y = randf() * TAU

	_visual_root.scale = Vector3.ONE * 0.01
	var tw := create_tween()
	tw.tween_property(_visual_root, "scale", Vector3.ONE, 0.28) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	if _bonk_cd > 0.0:
		_bonk_cd -= delta
	if is_being_swallowed:
		return

	_bob_time += delta * 2.8
	if is_instance_valid(_spin_part):
		_spin_part.rotation.y += delta * 2.6
	if is_boost:
		_visual_root.rotation.y += delta * 2.2
		_visual_root.position.y = 0.62 + sin(_bob_time * 1.2) * 0.20
	elif kind == Kind.DONUT:
		_visual_root.rotation.y += delta * 1.5
		_visual_root.position.y = sin(_bob_time) * 0.06
	elif kind == Kind.TREE:
		_visual_root.rotation.z = sin(_bob_time * 0.8) * 0.035
	elif drive_speed > 0.0:
		_visual_root.position.y = absf(sin(_bob_time * 3.5)) * 0.035
		position += drive_dir * drive_speed * delta
		if absf(position.x) > 26.5 or absf(position.z) > 26.5:
			drive_dir = -drive_dir
			rotation.y = atan2(drive_dir.x, drive_dir.z)


func pull_toward(target_pos: Vector3, strength: float, delta: float) -> void:
	if is_being_swallowed:
		return
	var dir := target_pos - global_position
	dir.y = 0.0
	var dist := dir.length()
	if dist > 0.01:
		var n := dir / dist
		global_position += n * strength * delta
		_visual_root.rotation.y += delta * 6.5
		_visual_root.rotation.x = lerpf(_visual_root.rotation.x, 0.28, 1.0 - exp(-10.0 * delta))


func play_bonk() -> bool:
	if _bonk_cd > 0.0 or is_being_swallowed:
		return false
	_bonk_cd = 0.45
	var tw := create_tween()
	tw.tween_property(_visual_root, "scale", Vector3(1.16, 0.84, 1.16), 0.08) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_visual_root, "scale", Vector3.ONE, 0.18) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return true


func begin_suction(hole_node: Node3D) -> void:
	if is_being_swallowed:
		return
	is_being_swallowed = true
	swallowed.emit(self, hole_node)

	var mid_pos := hole_node.global_position + Vector3(0.0, 0.34, 0.0)
	var end_pos := hole_node.global_position + Vector3(0.0, -1.05, 0.0)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "global_position", mid_pos, 0.09) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_visual_root, "rotation:y", _visual_root.rotation.y + TAU * 1.4, 0.24)
	tw.chain().set_parallel(true)
	tw.tween_property(self, "global_position", end_pos, 0.16) \
		.set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tw.tween_property(_visual_root, "scale", Vector3.ONE * 0.04, 0.16) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(queue_free)


func _mat(color: Color, emissive: bool = false, rough: float = 0.40, metal: float = 0.05) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	if emissive:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 1.45
	return m


func _add_part(mesh: Mesh, mat: Material, pos: Vector3, rot_deg: Vector3 = Vector3.ZERO, parent_node: Node3D = null) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	if parent_node != null:
		parent_node.add_child(mi)
	else:
		_visual_root.add_child(mi)


func _build_cone() -> void:
	var base := BoxMesh.new()
	base.size = Vector3(0.68, 0.10, 0.68)
	_add_part(base, _mat(Color(0.18, 0.20, 0.24), false, 0.7), Vector3(0, 0.05, 0))

	var cone := CylinderMesh.new()
	cone.top_radius = 0.06
	cone.bottom_radius = 0.27
	cone.height = 0.76
	_add_part(cone, _mat(primary_color, false, 0.32), Vector3(0, 0.43, 0))

	var white_mat := _mat(Color(0.98, 0.98, 0.99), false, 0.25)
	var stripe1 := CylinderMesh.new()
	stripe1.top_radius = 0.185
	stripe1.bottom_radius = 0.22
	stripe1.height = 0.14
	_add_part(stripe1, white_mat, Vector3(0, 0.33, 0))

	var stripe2 := CylinderMesh.new()
	stripe2.top_radius = 0.115
	stripe2.bottom_radius = 0.145
	stripe2.height = 0.12
	_add_part(stripe2, white_mat, Vector3(0, 0.56, 0))


func _build_crate() -> void:
	var palette := [Color(0.94, 0.68, 0.26), Color(0.32, 0.76, 0.94), Color(0.94, 0.38, 0.54)]
	primary_color = palette[randi() % palette.size()]
	var inner := BoxMesh.new()
	inner.size = Vector3(0.76, 0.76, 0.76)
	_add_part(inner, _mat(primary_color.darkened(0.14), false, 0.55), Vector3(0, 0.42, 0))

	var frame_mat := _mat(primary_color.lightened(0.12), false, 0.45)
	var h_bar := BoxMesh.new()
	h_bar.size = Vector3(0.88, 0.14, 0.88)
	_add_part(h_bar, frame_mat, Vector3(0, 0.12, 0))
	_add_part(h_bar, frame_mat, Vector3(0, 0.72, 0))

	var metal_mat := _mat(Color(0.72, 0.76, 0.82), false, 0.25, 0.65)
	var post := BoxMesh.new()
	post.size = Vector3(0.14, 0.84, 0.14)
	for px in [-0.36, 0.36]:
		for pz in [-0.36, 0.36]:
			_add_part(post, metal_mat, Vector3(px, 0.42, pz))


func _build_donut() -> void:
	var icings := [Color(1.0, 0.38, 0.68), Color(0.35, 0.82, 1.0), Color(0.55, 0.32, 0.20)]
	primary_color = icings[randi() % icings.size()]
	var dough := TorusMesh.new()
	dough.inner_radius = 0.24
	dough.outer_radius = 0.64
	_add_part(dough, _mat(Color(0.92, 0.70, 0.42), false, 0.55), Vector3(0, 0.58, 0), Vector3(70, 0, 0))

	var icing := TorusMesh.new()
	icing.inner_radius = 0.26
	icing.outer_radius = 0.62
	_add_part(icing, _mat(primary_color, false, 0.22), Vector3(0, 0.64, 0.04), Vector3(70, 0, 0))

	var sp_colors := [Color(1, 0.9, 0.2), Color(0.3, 0.95, 0.5), Color(1, 1, 1), Color(0.4, 0.85, 1)]
	var sp := BoxMesh.new()
	sp.size = Vector3(0.06, 0.06, 0.16)
	for i in 8:
		var a := float(i) * TAU / 8.0
		var r := 0.44
		_add_part(sp, _mat(sp_colors[i % sp_colors.size()]), Vector3(cos(a) * r, 0.66 + sin(a) * 0.14, 0.18 + sin(a) * 0.16), Vector3(45, float(i) * 40.0, 20))


func _build_bench() -> void:
	var wood := _mat(primary_color, false, 0.6)
	var iron := _mat(Color(0.18, 0.20, 0.25), false, 0.35, 0.6)
	var slat := BoxMesh.new()
	slat.size = Vector3(1.56, 0.09, 0.18)
	_add_part(slat, wood, Vector3(0, 0.45, -0.14))
	_add_part(slat, wood, Vector3(0, 0.45, 0.12))
	_add_part(slat, wood, Vector3(0, 0.72, -0.26), Vector3(75, 0, 0))
	_add_part(slat, wood, Vector3(0, 0.92, -0.30), Vector3(75, 0, 0))

	var leg := BoxMesh.new()
	leg.size = Vector3(0.12, 0.52, 0.58)
	_add_part(leg, iron, Vector3(-0.62, 0.26, -0.02))
	_add_part(leg, iron, Vector3(0.62, 0.26, -0.02))


func _build_car() -> void:
	var colors := [Color(0.96, 0.26, 0.32), Color(0.18, 0.62, 1.0), Color(1.0, 0.78, 0.16), Color(0.28, 0.84, 0.48)]
	primary_color = colors[randi() % colors.size()]
	var body_mat := _mat(primary_color, false, 0.24, 0.25)
	var glass_mat := _mat(Color(0.68, 0.90, 1.0), false, 0.12, 0.4)
	var tire_mat := _mat(Color(0.12, 0.13, 0.16), false, 0.8)
	var rim_mat := _mat(Color(0.85, 0.88, 0.94), false, 0.2, 0.8)

	var body := BoxMesh.new()
	body.size = Vector3(1.42, 0.52, 2.40)
	_add_part(body, body_mat, Vector3(0, 0.46, 0))

	var cabin := BoxMesh.new()
	cabin.size = Vector3(1.20, 0.44, 1.24)
	_add_part(cabin, body_mat, Vector3(0, 0.92, -0.12))

	var glass := BoxMesh.new()
	glass.size = Vector3(1.22, 0.34, 1.10)
	_add_part(glass, glass_mat, Vector3(0, 0.90, -0.10))

	var bumper := BoxMesh.new()
	bumper.size = Vector3(1.46, 0.16, 0.16)
	_add_part(bumper, rim_mat, Vector3(0, 0.28, 1.22))
	_add_part(bumper, rim_mat, Vector3(0, 0.28, -1.22))

	var wheel := CylinderMesh.new()
	wheel.top_radius = 0.28
	wheel.bottom_radius = 0.28
	wheel.height = 0.20
	var hub := CylinderMesh.new()
	hub.top_radius = 0.15
	hub.bottom_radius = 0.15
	hub.height = 0.22
	for wx in [-0.72, 0.72]:
		for wz in [-0.72, 0.72]:
			_add_part(wheel, tire_mat, Vector3(wx, 0.28, wz), Vector3(0, 0, 90))
			_add_part(hub, rim_mat, Vector3(wx, 0.28, wz), Vector3(0, 0, 90))

	var head_mat := _mat(Color(1.0, 0.95, 0.72), true)
	var tail_mat := _mat(Color(1.0, 0.2, 0.2), true)
	var light_box := BoxMesh.new()
	light_box.size = Vector3(0.24, 0.14, 0.08)
	_add_part(light_box, head_mat, Vector3(-0.44, 0.48, 1.20))
	_add_part(light_box, head_mat, Vector3(0.44, 0.48, 1.20))
	_add_part(light_box, tail_mat, Vector3(-0.44, 0.48, -1.20))
	_add_part(light_box, tail_mat, Vector3(0.44, 0.48, -1.20))


func _build_tree() -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.22
	trunk.bottom_radius = 0.38
	trunk.height = 1.15
	_add_part(trunk, _mat(Color(0.52, 0.33, 0.18), false, 0.75), Vector3(0, 0.575, 0))

	var c1 := CylinderMesh.new()
	c1.top_radius = 0.08
	c1.bottom_radius = 1.32
	c1.height = 1.35
	_add_part(c1, _mat(Color(0.20, 0.68, 0.34), false, 0.55), Vector3(0, 1.55, 0))

	var c2 := CylinderMesh.new()
	c2.top_radius = 0.06
	c2.bottom_radius = 1.04
	c2.height = 1.20
	_add_part(c2, _mat(Color(0.26, 0.78, 0.40), false, 0.52), Vector3(0, 2.25, 0))

	var c3 := CylinderMesh.new()
	c3.top_radius = 0.03
	c3.bottom_radius = 0.72
	c3.height = 1.0
	_add_part(c3, _mat(Color(0.34, 0.86, 0.48), false, 0.48), Vector3(0, 2.90, 0))


func _build_house() -> void:
	var wall_colors := [Color(0.98, 0.93, 0.82), Color(0.86, 0.94, 1.0), Color(1.0, 0.88, 0.9)]
	var plinth := BoxMesh.new()
	plinth.size = Vector3(2.65, 0.24, 2.65)
	_add_part(plinth, _mat(Color(0.62, 0.64, 0.68), false, 0.8), Vector3(0, 0.12, 0))

	var walls := BoxMesh.new()
	walls.size = Vector3(2.40, 1.90, 2.40)
	_add_part(walls, _mat(wall_colors[randi() % wall_colors.size()], false, 0.6), Vector3(0, 1.19, 0))

	var roof := PrismMesh.new()
	roof.size = Vector3(2.85, 1.25, 2.85)
	_add_part(roof, _mat(primary_color, false, 0.45), Vector3(0, 2.75, 0))

	var chimney := BoxMesh.new()
	chimney.size = Vector3(0.42, 0.85, 0.42)
	_add_part(chimney, _mat(Color(0.72, 0.32, 0.26), false, 0.7), Vector3(0.72, 3.0, -0.55))

	var door := BoxMesh.new()
	door.size = Vector3(0.56, 0.95, 0.14)
	_add_part(door, _mat(Color(0.45, 0.28, 0.18), false, 0.5), Vector3(0, 0.72, 1.22))

	var win_mat := _mat(Color(0.78, 0.95, 1.0), true)
	var win := BoxMesh.new()
	win.size = Vector3(0.46, 0.46, 0.14)
	for side_z in [1.22, -1.22]:
		_add_part(win, win_mat, Vector3(-0.68, 1.46, side_z))
		_add_part(win, win_mat, Vector3(0.68, 1.46, side_z))


func _build_tower() -> void:
	var plinth := BoxMesh.new()
	plinth.size = Vector3(3.4, 0.5, 3.4)
	_add_part(plinth, _mat(Color(0.22, 0.28, 0.40), false, 0.5), Vector3(0, 0.25, 0))

	var base := BoxMesh.new()
	base.size = Vector3(2.8, 3.6, 2.8)
	var tower_mat := StandardMaterial3D.new()
	tower_mat.albedo_texture = VisualFX.make_window_grid_texture(Color(0.22, 0.42, 0.84), Color(0.78, 0.95, 1.0))
	tower_mat.emission_enabled = true
	tower_mat.emission_texture = tower_mat.albedo_texture
	tower_mat.emission_energy_multiplier = 0.35
	tower_mat.roughness = 0.32
	_add_part(base, tower_mat, Vector3(0, 2.3, 0))

	var spire := CylinderMesh.new()
	spire.top_radius = 0.08
	spire.bottom_radius = 1.45
	spire.height = 1.9
	_add_part(spire, _mat(primary_color, true, 0.2, 0.7), Vector3(0, 5.0, 0))

	_spin_part = Node3D.new()
	_spin_part.position = Vector3(0, 4.4, 0)
	_visual_root.add_child(_spin_part)
	var halo := TorusMesh.new()
	halo.inner_radius = 1.65
	halo.outer_radius = 1.85
	_add_part(halo, _mat(Color(1.0, 0.92, 0.35), true), Vector3.ZERO, Vector3(25, 0, 0), _spin_part)


func _build_boost_orb() -> void:
	var core := SphereMesh.new()
	core.radius = 0.48
	core.height = 0.96
	_add_part(core, _mat(primary_color, true, 0.15, 0.4), Vector3.ZERO)

	_spin_part = Node3D.new()
	_visual_root.add_child(_spin_part)
	var ring1 := TorusMesh.new()
	ring1.inner_radius = 0.58
	ring1.outer_radius = 0.70
	_add_part(ring1, _mat(Color(0.25, 0.95, 1.0), true), Vector3.ZERO, Vector3(65, 0, 0), _spin_part)
	var ring2 := TorusMesh.new()
	ring2.inner_radius = 0.68
	ring2.outer_radius = 0.76
	_add_part(ring2, _mat(Color(1.0, 0.42, 0.92), true), Vector3.ZERO, Vector3(-55, 45, 0), _spin_part)
