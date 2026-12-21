class_name PlayerController
extends CharacterBody3D

signal hp_changed(hp: float, max_hp: float)
signal stamina_changed(stamina: float, max_stamina: float)
signal weapon_changed(name: String, mag: int, mag_max: int, reloading: bool)
signal player_died()
signal interact_prompt(text: String)
signal gunshot_fired(origin: Vector3)
signal trauma_requested(amount: float)

const WEAPONS := [
	{"name": "Assault Rifle", "dmg": 26.0, "rate": 0.12, "mag": 30, "reload": 1.3, "spread": 0.035, "pellets": 1, "range": 25.0, "idx": 0},
	{"name": "Pistol", "dmg": 34.0, "rate": 0.25, "mag": 12, "reload": 0.9, "spread": 0.02, "pellets": 1, "range": 21.0, "idx": 1},
	{"name": "Shotgun", "dmg": 19.0, "rate": 0.65, "mag": 6, "reload": 1.5, "spread": 0.17, "pellets": 5, "range": 13.0, "idx": 2},
]

var hp := 100.0
var max_hp := 100.0
var stamina := 100.0
var max_stamina := 100.0
var move_speed := 7.0
var current_weapon := 0
var mags := [30, 12, 6]
var is_reloading := false
var is_dead := false

var virtual_move := Vector2.ZERO
var virtual_aim := Vector2.ZERO
var firing_held := false
var sprint_held := false

var _fire_cd := 0.0
var _dodge_cd := 0.0
var _dodge_timer := 0.0
var _melee_cd := 0.0
var _anim_player: AnimationPlayer
var _model_root: Node3D
var _weapon_mount: Node3D
var _weapon_meshes: Array = []
var _muzzle_light: OmniLight3D
var _muzzle_flash: MeshInstance3D
var _aim_laser: MeshInstance3D
var _tracers_root: Node3D
var _hud_firing := false
var _nearby_crate: Node3D = null
var _near_train := false


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1 | 4
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.75
	col.shape = cap
	col.position.y = 0.9
	add_child(col)

	_build_visuals()
	_sync_weapon_mesh()
	_emit_weapon()
	hp_changed.emit(hp, max_hp)
	stamina_changed.emit(stamina, max_stamina)


func _build_visuals() -> void:
	_model_root = Node3D.new()
	add_child(_model_root)
	var surv: PackedScene = load("res://assets/characters/survivor.glb")
	if surv != null:
		var inst := surv.instantiate()
		inst.scale = Vector3.ONE
		_model_root.add_child(inst)
		_anim_player = _find_node(inst, "AnimationPlayer") as AnimationPlayer
		if _anim_player != null and _anim_player.has_animation("CharacterArmature|Idle_Gun_Pointing"):
			_anim_player.play("CharacterArmature|Idle_Gun_Pointing")

		var skel := _find_node(inst, "Skeleton3D") as Skeleton3D
		if skel != null:
			var ba := BoneAttachment3D.new()
			ba.bone_name = "Wrist.R"
			skel.add_child(ba)
			_weapon_mount = Node3D.new()
			ba.add_child(_weapon_mount)
			var w_paths := [
				"res://assets/weapons/assault_rifle.glb",
				"res://assets/weapons/pistol.glb",
				"res://assets/weapons/shotgun.glb",
			]
			for wp in w_paths:
				var wsc: PackedScene = load(wp)
				if wsc != null:
					var wi := wsc.instantiate()
					wi.scale = Vector3.ONE * 0.0020
					# Align gun length (+X) to forward (+Z) and height (-Z) to up (+Y)
					wi.rotation_degrees = Vector3(90.0, -90.0, 0.0)
					wi.position = Vector3(0.0, 0.0, 0.0012)
					_weapon_mount.add_child(wi)
					_weapon_meshes.append(wi)

	_muzzle_light = OmniLight3D.new()
	_muzzle_light.position = Vector3(0, 1.25, 0.95)
	_muzzle_light.light_color = Color(1.0, 0.78, 0.35)
	_muzzle_light.light_energy = 0.0
	_muzzle_light.omni_range = 6.5
	_model_root.add_child(_muzzle_light)

	_muzzle_flash = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.01
	cm.bottom_radius = 0.16
	cm.height = 0.42
	_muzzle_flash.mesh = cm
	_muzzle_flash.rotation_degrees = Vector3(90, 0, 0)
	_muzzle_flash.position = Vector3(0.15, 1.28, 1.05)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(1.0, 0.85, 0.35)
	fm.emission_enabled = true
	fm.emission = Color(1.0, 0.72, 0.22)
	fm.emission_energy_multiplier = 4.5
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_muzzle_flash.material_override = fm
	_muzzle_flash.visible = false
	_model_root.add_child(_muzzle_flash)

	_tracers_root = Node3D.new()
	add_child(_tracers_root)

	_aim_laser = MeshInstance3D.new()
	var lm := BoxMesh.new()
	lm.size = Vector3(0.018, 0.018, 12.0)
	_aim_laser.mesh = lm
	_aim_laser.position = Vector3(0.15, 1.25, 6.8)
	var lmat := StandardMaterial3D.new()
	lmat.albedo_color = Color(1.0, 0.22, 0.18, 0.42)
	lmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lmat.emission_enabled = true
	lmat.emission = Color(1.0, 0.22, 0.18)
	lmat.emission_energy_multiplier = 2.0
	lmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_aim_laser.material_override = lmat
	_model_root.add_child(_aim_laser)


func _find_node(node: Node, type_name: String) -> Node:
	if node.get_class() == type_name:
		return node
	for c in node.get_children():
		var found := _find_node(c, type_name)
		if found != null:
			return found
	return null


func _sync_weapon_mesh() -> void:
	for i in _weapon_meshes.size():
		if is_instance_valid(_weapon_meshes[i]):
			_weapon_meshes[i].visible = (i == current_weapon)


func _unhandled_input(event: InputEvent) -> void:
	if is_dead:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		firing_held = event.pressed
	elif event.is_action_pressed("reload"):
		start_reload()
	elif event.is_action_pressed("weapon_next"):
		switch_weapon()
	elif event.is_action_pressed("dodge"):
		trigger_dodge()
	elif event.is_action_pressed("interact"):
		trigger_interact()


func switch_weapon() -> void:
	if is_reloading:
		return
	current_weapon = (current_weapon + 1) % WEAPONS.size()
	AudioManager.play_ui()
	_sync_weapon_mesh()
	_emit_weapon()


func start_reload() -> void:
	if is_reloading or is_dead:
		return
	var w: Dictionary = WEAPONS[current_weapon]
	var max_m := int(w["mag"])
	if mags[current_weapon] >= max_m or int(InventoryManager.resources["ammo"]) <= 0:
		return
	is_reloading = true
	AudioManager.play_reload()
	_emit_weapon()
	await get_tree().create_timer(float(w["reload"])).timeout
	if is_dead:
		return
	var need := max_m - int(mags[current_weapon])
	var avail := int(InventoryManager.resources["ammo"])
	var load_amt := mini(need, avail)
	InventoryManager.spend_resource("ammo", load_amt)
	mags[current_weapon] += load_amt
	is_reloading = false
	_emit_weapon()


func trigger_dodge() -> void:
	if _dodge_cd > 0.0 or is_dead or stamina < 20.0:
		return
	stamina = maxf(stamina - 20.0, 0.0)
	stamina_changed.emit(stamina, max_stamina)
	_dodge_timer = 0.28
	_dodge_cd = 1.05
	if _anim_player != null and _anim_player.has_animation("CharacterArmature|Roll"):
		_anim_player.play("CharacterArmature|Roll", 0.08)


func trigger_melee() -> void:
	if _melee_cd > 0.0 or is_dead:
		return
	_melee_cd = 0.55
	trauma_requested.emit(0.18)
	if _anim_player != null and _anim_player.has_animation("CharacterArmature|Punch_Right"):
		_anim_player.play("CharacterArmature|Punch_Right", 0.06)
	var forward := Vector3(sin(_model_root.rotation.y), 0.0, cos(_model_root.rotation.y)).normalized()
	for z in get_tree().get_nodes_in_group("zombies"):
		if is_instance_valid(z) and z.state != z.State.DEAD:
			var to_z: Vector3 = z.global_position - global_position
			to_z.y = 0.0
			if to_z.length() < 2.6 and to_z.normalized().dot(forward) > 0.25:
				z.take_damage(35.0, false)


func trigger_interact() -> void:
	if is_instance_valid(_nearby_crate) and not _nearby_crate.searched:
		if _anim_player != null and _anim_player.has_animation("CharacterArmature|Interact"):
			_anim_player.play("CharacterArmature|Interact", 0.08)
		var msg: String = _nearby_crate.search()
		if msg != "":
			interact_prompt.emit("LOOTED: " + msg)
	elif _near_train:
		interact_prompt.emit("TRAIN_MENU")


func take_damage(amt: float) -> void:
	if is_dead or _dodge_timer > 0.0:
		return
	hp = maxf(hp - amt, 0.0)
	hp_changed.emit(hp, max_hp)
	trauma_requested.emit(0.38)
	AudioManager.play_hit()
	if _anim_player != null and _anim_player.has_animation("CharacterArmature|HitRecieve"):
		_anim_player.play("CharacterArmature|HitRecieve", 0.06)
	if hp <= 0.0:
		is_dead = true
		if _anim_player != null and _anim_player.has_animation("CharacterArmature|Death"):
			_anim_player.play("CharacterArmature|Death", 0.1)
		player_died.emit()


func heal_from_medkit() -> bool:
	if hp >= max_hp or not InventoryManager.spend_resource("medicine", 1):
		return false
	hp = minf(hp + 45.0, max_hp)
	hp_changed.emit(hp, max_hp)
	return true


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if _fire_cd > 0.0:
		_fire_cd -= delta
	if _dodge_cd > 0.0:
		_dodge_cd -= delta
	if _dodge_timer > 0.0:
		_dodge_timer -= delta
	if _melee_cd > 0.0:
		_melee_cd -= delta
	if is_instance_valid(_muzzle_light) and _muzzle_light.light_energy > 0.0:
		_muzzle_light.light_energy = maxf(_muzzle_light.light_energy - delta * 28.0, 0.0)

	var inp := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if virtual_move.length() > 0.08:
		inp = virtual_move
	var dir := Vector3(inp.x, 0.0, inp.y)
	if dir.length() > 1.0:
		dir = dir.normalized()

	var sprinting := (sprint_held or Input.is_key_pressed(KEY_SHIFT)) and dir.length() > 0.1 and stamina > 1.0
	if sprinting:
		stamina = maxf(stamina - 22.0 * delta, 0.0)
	else:
		stamina = minf(stamina + 14.0 * delta, max_stamina)
	stamina_changed.emit(stamina, max_stamina)

	var spd := move_speed * (1.85 if _dodge_timer > 0.0 else (1.4 if sprinting else 1.0))
	velocity.x = lerpf(velocity.x, dir.x * spd, 1.0 - exp(-14.0 * delta))
	velocity.z = lerpf(velocity.z, dir.z * spd, 1.0 - exp(-14.0 * delta))
	velocity.y = -2.0 if is_on_floor() else velocity.y - 22.0 * delta
	floor_snap_length = 0.35
	move_and_slide()
	global_position.x = clampf(global_position.x, -26.0, 26.0)
	global_position.z = clampf(global_position.z, -20.0, 18.0)

	_update_aim()
	_update_laser()
	if is_instance_valid(_weapon_mount) and is_instance_valid(_model_root):
		_weapon_mount.global_basis = _model_root.global_basis.scaled(_weapon_mount.global_basis.get_scale())

	if _anim_player != null:
		var cur := _anim_player.current_animation
		var locked := (cur == "CharacterArmature|HitRecieve" or cur == "CharacterArmature|Roll" or cur == "CharacterArmature|Punch_Right") and _anim_player.is_playing()
		if not locked:
			var moving := Vector2(velocity.x, velocity.z).length() > 0.6
			var target_anim := "CharacterArmature|Run_Shoot" if moving else "CharacterArmature|Idle_Gun_Pointing"
			if _anim_player.has_animation(target_anim) and cur != target_anim:
				_anim_player.play(target_anim, 0.14)

	if firing_held or _hud_firing:
		if _fire_cd <= 0.0 and not is_reloading:
			_fire_weapon()

	_scan_interactables()


func _update_laser() -> void:
	if not is_instance_valid(_aim_laser) or not is_instance_valid(_model_root):
		return
	var forward := Vector3(sin(_model_root.rotation.y), 0.0, cos(_model_root.rotation.y)).normalized()
	var origin := global_position + Vector3(0.0, 1.25, 0.0) + forward * 0.65
	var max_len := 14.0
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(origin, origin + forward * max_len)
	q.collision_mask = 1 | 4
	q.exclude = [get_rid()]
	var res := space.intersect_ray(q)
	var dist := max_len if res.is_empty() else maxf(0.4, origin.distance_to(res["position"]))
	_aim_laser.scale.z = dist / 12.0
	_aim_laser.position = Vector3(0.15, 1.25, 0.65 + dist * 0.5)


func _update_aim() -> void:
	if virtual_aim.length() > 0.15:
		_model_root.rotation.y = atan2(virtual_aim.x, virtual_aim.y)
		return
	if _hud_firing:
		var best_z: Node3D = null
		var best_d := 18.0
		for z in get_tree().get_nodes_in_group("zombies"):
			if is_instance_valid(z) and z.state != z.State.DEAD:
				var d := global_position.distance_to(z.global_position)
				if d < best_d:
					best_d = d
					best_z = z
		if best_z != null:
			var lv := Vector3(best_z.global_position.x - global_position.x, 0.0, best_z.global_position.z - global_position.z)
			if lv.length() > 0.2:
				_model_root.rotation.y = atan2(lv.x, lv.z)
			return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var mpos := get_viewport().get_mouse_position()
	var ray_o := cam.project_ray_origin(mpos)
	var ray_d := cam.project_ray_normal(mpos)
	if absf(ray_d.y) > 0.001:
		var t := (global_position.y + 1.0 - ray_o.y) / ray_d.y
		if t > 0.0:
			var hit := ray_o + ray_d * t
			var look_v := Vector3(hit.x - global_position.x, 0.0, hit.z - global_position.z)
			if look_v.length() > 0.2:
				_model_root.rotation.y = atan2(look_v.x, look_v.z)


func _fire_weapon() -> void:
	var w: Dictionary = WEAPONS[current_weapon]
	if int(mags[current_weapon]) <= 0:
		start_reload()
		return
	mags[current_weapon] -= 1
	_fire_cd = float(w["rate"])
	AudioManager.play_weapon(int(w["idx"]))
	trauma_requested.emit(0.28 if int(w["idx"]) == 2 else 0.13)
	if is_instance_valid(_muzzle_light):
		_muzzle_light.light_energy = 4.5
	if is_instance_valid(_muzzle_flash):
		_muzzle_flash.visible = true
		_muzzle_flash.rotation_degrees.z = randf_range(0.0, 360.0)
		get_tree().create_timer(0.05).timeout.connect(func():
			if is_instance_valid(_muzzle_flash):
				_muzzle_flash.visible = false
		)

	var forward := Vector3(sin(_model_root.rotation.y), 0.0, cos(_model_root.rotation.y)).normalized()
	var origin := global_position + Vector3(0, 1.25, 0) + forward * 0.65
	var space := get_world_3d().direct_space_state
	var base_dmg := float(w["dmg"]) * (1.0 + float(InventoryManager.weapon_damage_lv - 1) * 0.2)

	for _p in int(w["pellets"]):
		var ang := randf_range(-float(w["spread"]), float(w["spread"]))
		var dir := forward.rotated(Vector3.UP, ang)
		var end := origin + dir * float(w["range"])
		var q := PhysicsRayQueryParameters3D.create(origin, end)
		q.collision_mask = 1 | 4
		q.exclude = [get_rid()]
		var res := space.intersect_ray(q)
		var hit_pt := end
		if not res.is_empty():
			hit_pt = res["position"]
			var col = res["collider"]
			if col != null and col.has_method("take_damage"):
				var is_crit := randf() < 0.22
				col.take_damage(base_dmg * (1.6 if is_crit else 1.0), is_crit)
			_spawn_impact(hit_pt)
		_spawn_tracer(origin, hit_pt)

	gunshot_fired.emit(global_position)
	_emit_weapon()


func _spawn_tracer(from_pt: Vector3, to_pt: Vector3) -> void:
	var dist := from_pt.distance_to(to_pt)
	if dist < 0.2:
		return
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.055, 0.055, dist)
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.88, 0.42)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.78, 0.28)
	m.emission_energy_multiplier = 3.2
	mi.material_override = m
	_tracers_root.add_child(mi)
	mi.global_position = (from_pt + to_pt) * 0.5
	mi.look_at(to_pt, Vector3.UP)
	var tw := create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, 0.06)
	tw.tween_callback(mi.queue_free)


func _spawn_impact(pos: Vector3) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.14
	sm.height = 0.28
	mi.mesh = sm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.65, 0.20)
	m.emission_enabled = true
	m.emission = Color(1.0, 0.58, 0.14)
	m.emission_energy_multiplier = 3.5
	mi.material_override = m
	_tracers_root.add_child(mi)
	mi.global_position = pos
	var tw := create_tween()
	tw.tween_property(mi, "scale", Vector3.ONE * 0.1, 0.12)
	tw.tween_callback(mi.queue_free)


func _scan_interactables() -> void:
	_nearby_crate = null
	_near_train = global_position.distance_to(Vector3(-4.0, 0.0, -7.2)) < 4.5
	var best_d := 2.6
	for n in get_tree().get_nodes_in_group("supply_crates"):
		if not n.searched:
			var d := global_position.distance_to(n.global_position)
			if d < best_d:
				best_d = d
				_nearby_crate = n
	if is_instance_valid(_nearby_crate):
		interact_prompt.emit("COLLECT FUEL / SUPPLIES")
	elif _near_train:
		interact_prompt.emit("TRAIN WORKSHOP / DEPART")
	else:
		interact_prompt.emit("")


func _emit_weapon() -> void:
	var w: Dictionary = WEAPONS[current_weapon]
	weapon_changed.emit(w["name"], int(mags[current_weapon]), int(w["mag"]), is_reloading)
