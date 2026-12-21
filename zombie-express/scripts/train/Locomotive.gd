class_name Locomotive
extends Node3D

const MatLib = preload("res://scripts/core/MaterialLib.gd")

signal departed()
signal arrived()

var is_moving := false
var speed := 0.0
var _armor_plates: Array = []
var _steam: GPUParticles3D
var _turret_head: Node3D
var _turret_cd := 0.0
var _base_x := -6.0


func _ready() -> void:
	_build_locomotive()
	InventoryManager.train_stats_changed.connect(_sync_visual_upgrades)
	_sync_visual_upgrades()


func _process(delta: float) -> void:
	if is_moving:
		position.x += speed * delta
		return
	_update_turret(delta)


func _update_turret(delta: float) -> void:
	if not is_instance_valid(_turret_head):
		return
	if _turret_cd > 0.0:
		_turret_cd -= delta
		return
	var best: Node3D = null
	var best_d := 16.0
	for z in get_tree().get_nodes_in_group("zombies"):
		if is_instance_valid(z) and z.state != z.State.DEAD:
			var d := _turret_head.global_position.distance_to(z.global_position)
			if d < best_d:
				best_d = d
				best = z
	if best != null:
		var dir := (best.global_position - _turret_head.global_position)
		dir.y = 0.0
		if dir.length() > 0.1:
			_turret_head.rotation.y = atan2(dir.x, dir.z)
			_turret_cd = 0.55
			best.take_damage(16.0 + float(InventoryManager.train_engine_lv) * 3.0, false)
			_spawn_turret_tracer(_turret_head.global_position + Vector3(0, 0.3, 0), best.global_position + Vector3(0, 1.0, 0))


func _spawn_turret_tracer(from_pt: Vector3, to_pt: Vector3) -> void:
	var dist := from_pt.distance_to(to_pt)
	if dist < 0.2:
		return
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.06, 0.06, dist)
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.78, 0.25)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.72, 0.2)
	m.emission_energy_multiplier = 3.5
	mi.material_override = m
	get_parent().add_child(mi)
	mi.global_position = (from_pt + to_pt) * 0.5
	mi.look_at(to_pt, Vector3.UP)
	var tw := create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, 0.07)
	tw.tween_callback(mi.queue_free)


func depart_and_arrive() -> void:
	if is_moving:
		return
	if InventoryManager.train_fuel < 15.0:
		return
	InventoryManager.train_fuel = maxf(InventoryManager.train_fuel - 15.0, 0.0)
	InventoryManager.train_stats_changed.emit()
	AudioManager.play_train_horn()
	is_moving = true
	var tw := create_tween()
	tw.tween_property(self, "speed", 16.0 + float(InventoryManager.train_engine_lv) * 2.0, 1.4) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await tw.finished
	departed.emit()
	position.x = -36.0
	var tw2 := create_tween()
	tw2.tween_property(self, "position:x", _base_x, 1.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await tw2.finished
	speed = 0.0
	is_moving = false
	arrived.emit()


func _sync_visual_upgrades() -> void:
	for p in _armor_plates:
		if is_instance_valid(p):
			p.visible = InventoryManager.train_armor_lv >= 2


func _build_locomotive() -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	add_child(body)
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(26.5, 3.8, 3.4)
	col.shape = bs
	col.position = Vector3(7.5, 1.9, 0)
	body.add_child(col)

	var loco_scene: PackedScene = load("res://assets/train/locomotive.glb")
	if loco_scene != null:
		var inst := loco_scene.instantiate()
		inst.scale = Vector3.ONE * 1.25
		inst.position = Vector3(0.0, 0.12, 0.0)
		add_child(inst)
		_apply_weathered_iron(inst)

	var iron := MatLib.get_pbr_tex("rust", 0.5, 0.50, 0.78, Color(0.54, 0.57, 0.62))
	var wood := MatLib.get_pbr_tex("wood", 0.45, 0.88, 0.05, Color(0.60, 0.54, 0.46))
	var box_iron := MatLib.get_pbr_tex("corrugated_iron", 0.4, 0.60, 0.58, Color(0.52, 0.56, 0.50))
	var dark_slit := MatLib.make_pbr(Color(0.10, 0.12, 0.14), 0.2, 0.6)

	# 1. Real PolyFork 3D Coal Tender behind Engine
	_add_box(Vector3(1.0, 0.25, 0.45), Vector3(5.2, 0.85, 0.0), iron)
	var tender_sc: PackedScene = load("res://assets/polyfork/coal-tender-0e3647.glb")
	if tender_sc != null:
		var t_inst := tender_sc.instantiate()
		t_inst.position = Vector3(7.3, 0.0, 0.0)
		t_inst.rotation_degrees.y = -90.0
		t_inst.scale = Vector3.ONE * 0.72
		add_child(t_inst)
		MatLib.fix_vertex_color_mats(t_inst, 0.62, 0.45)
	else:
		_add_box(Vector3(4.2, 1.6, 2.8), Vector3(7.4, 1.55, 0.0), iron)
		_add_wheels(6.2, 8.6, iron)

	# 2. Armored Boxcar (with steel ribs & recessed slit windows instead of giant yellow square)
	_add_box(Vector3(0.9, 0.25, 0.45), Vector3(9.8, 0.85, 0.0), iron)
	_add_box(Vector3(5.8, 2.7, 3.0), Vector3(12.8, 2.1, 0.0), box_iron)
	_add_box(Vector3(6.1, 0.25, 3.2), Vector3(12.8, 3.5, 0.0), iron)
	for rx in [10.4, 12.8, 15.2]:
		_add_box(Vector3(0.18, 2.6, 3.10), Vector3(rx, 2.1, 0.0), iron)
	for wx in [11.6, 14.0]:
		_add_box(Vector3(0.65, 0.32, 3.06), Vector3(wx, 2.55, 0.0), dark_slit)
	_add_wheels(11.0, 14.6, iron)

	# 3. Defensive Turret Flatcar
	_add_box(Vector3(0.9, 0.25, 0.45), Vector3(16.0, 0.85, 0.0), iron)
	_add_box(Vector3(5.4, 0.45, 2.9), Vector3(18.8, 0.95, 0.0), iron)
	_add_box(Vector3(5.0, 0.12, 2.6), Vector3(18.8, 1.22, 0.0), wood)
	_add_wheels(17.2, 20.4, iron)

	_turret_head = Node3D.new()
	_turret_head.position = Vector3(18.8, 1.6, 0.0)
	add_child(_turret_head)
	var base_m := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.55
	bm.bottom_radius = 0.65
	bm.height = 0.65
	base_m.mesh = bm
	base_m.material_override = iron
	_turret_head.add_child(base_m)
	var barrel := MeshInstance3D.new()
	var bbm := BoxMesh.new()
	bbm.size = Vector3(0.22, 0.22, 1.6)
	barrel.mesh = bbm
	barrel.material_override = iron
	barrel.position = Vector3(0, 0.22, 0.75)
	_turret_head.add_child(barrel)

	# Warm Headlight SpotLight3D at the front (-X)
	var spot := SpotLight3D.new()
	spot.position = Vector3(-4.9, 2.3, 0.0)
	spot.rotation_degrees = Vector3(-8.0, 90.0, 0.0)
	spot.light_color = Color(1.0, 0.88, 0.58)
	spot.light_energy = 10.0
	spot.spot_range = 32.0
	spot.spot_angle = 36.0
	spot.spot_attenuation = 1.0
	add_child(spot)

	var cab_light := OmniLight3D.new()
	cab_light.position = Vector3(2.8, 2.6, 0.0)
	cab_light.light_color = Color(1.0, 0.65, 0.30)
	cab_light.light_energy = 2.6
	cab_light.omni_range = 6.5
	add_child(cab_light)

	# Upgradeable Armor Plates (Lv.2+)
	var armor_mat := MatLib.get_pbr_tex("rust", 0.6, 0.55, 0.72, Color(0.75, 0.78, 0.82))
	var hazard_mat := MatLib.make_pbr(Color(0.86, 0.56, 0.14), 0.4, 0.5)
	for side in [-1.68, 1.68]:
		var plate := _add_box(Vector3(7.6, 1.15, 0.16), Vector3(0.0, 1.45, side), armor_mat)
		plate.visible = false
		_armor_plates.append(plate)
		var trim := _add_box(Vector3(7.7, 0.14, 0.20), Vector3(0.0, 2.02, side), hazard_mat)
		trim.visible = false
		_armor_plates.append(trim)

	# Soft Billboarded Steam Plume over Smokestack (-X side)
	_steam = GPUParticles3D.new()
	_steam.position = Vector3(-3.3, 4.35, 0.0)
	_steam.amount = 28
	_steam.lifetime = 2.4
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.35, 1.0, 0.0)
	pm.spread = 26.0
	pm.initial_velocity_min = 1.1
	pm.initial_velocity_max = 2.1
	pm.gravity = Vector3(0.5, 0.4, 0)
	pm.scale_min = 0.5
	pm.scale_max = 1.4
	var grad := Gradient.new()
	grad.set_color(0, Color(0.75, 0.78, 0.82, 0.32))
	grad.set_color(1, Color(0.50, 0.54, 0.58, 0.0))
	var gtex := GradientTexture1D.new()
	gtex.gradient = grad
	pm.color_ramp = gtex
	_steam.process_material = pm
	var rgrad := Gradient.new()
	rgrad.set_color(0, Color(1, 1, 1, 0.9))
	rgrad.set_color(1, Color(1, 1, 1, 0.0))
	var rtex := GradientTexture2D.new()
	rtex.fill = GradientTexture2D.FILL_RADIAL
	rtex.fill_from = Vector2(0.5, 0.5)
	rtex.fill_to = Vector2(0.5, 0.0)
	rtex.gradient = rgrad
	var qm := QuadMesh.new()
	qm.size = Vector2(1.0, 1.0)
	var smat := StandardMaterial3D.new()
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	smat.albedo_texture = rtex
	smat.vertex_color_use_as_albedo = true
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.material = smat
	_steam.draw_pass_1 = qm
	add_child(_steam)


func _apply_weathered_iron(node: Node) -> void:
	if node is MeshInstance3D and node.mesh != null and not "Wheel" in node.name:
		var m := MatLib.get_pbr_tex("rust", 0.55, 0.48, 0.78, Color(0.58, 0.62, 0.68))
		node.material_override = m
	for c in node.get_children():
		_apply_weathered_iron(c)


func _add_wheels(x1: float, x2: float, mat: Material) -> void:
	for wx in [x1, x2]:
		for wz in [-1.15, 1.15]:
			var wh := MeshInstance3D.new()
			var wm := CylinderMesh.new()
			wm.top_radius = 0.42
			wm.bottom_radius = 0.42
			wm.height = 0.22
			wh.mesh = wm
			wh.material_override = mat
			wh.position = Vector3(wx, 0.48, wz)
			wh.rotation_degrees = Vector3(90, 0, 0)
			add_child(wh)


func _add_box(sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi
