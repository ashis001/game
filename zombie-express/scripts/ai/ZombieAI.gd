class_name ZombieAI
extends CharacterBody3D

signal died(zombie: ZombieAI)
signal damaged(world_pos: Vector3, amount: float, is_crit: bool)
signal train_attacked(amount: float)

enum Kind { WALKER, RUNNER, BRUTE, SPITTER, EXPLODER, BOSS_CONDUCTOR }
enum State { IDLE, PATROL, CHASE, ATTACK, HIT, DEAD }

var kind: Kind = Kind.WALKER
var state: State = State.PATROL
var hp := 60.0
var max_hp := 60.0
var move_speed := 2.6
var attack_damage := 12.0
var detect_range := 14.0

var target_player: Node3D
var _patrol_origin := Vector3.ZERO
var _patrol_target := Vector3.ZERO
var _state_timer := 0.0
var _attack_cd := 0.0
var _anim: AnimationPlayer
var _model: Node3D
var _anims: Dictionary = {}


func setup(p_kind: Kind, p_pos: Vector3, p_player: Node3D) -> void:
	add_to_group("zombies")
	kind = p_kind
	position = p_pos
	_patrol_origin = p_pos
	target_player = p_player
	collision_layer = 4
	collision_mask = 1 | 2 | 4

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.45 if kind != Kind.BRUTE else 0.68
	cap.height = 1.80 if kind != Kind.BRUTE else 2.40
	col.shape = cap
	col.position.y = cap.height * 0.5
	add_child(col)

	var glb_path := "res://assets/zombies/zombie_realistic.glb"
	var sc := 0.41
	_anims = {
		"idle": "Armature|Idle",
		"patrol": "Armature|Walk",
		"chase": "Armature|Walk2",
		"attack": "Armature|Attack",
		"hit": "Armature|Hit_reaction",
		"death": "Armature|Die",
	}

	match kind:
		Kind.WALKER:
			hp = 68.0
			move_speed = 2.5
			attack_damage = 10.0
		Kind.RUNNER:
			hp = 48.0
			move_speed = 4.9
			attack_damage = 12.0
			detect_range = 17.0
			sc = 0.39
		Kind.BRUTE:
			hp = 185.0
			move_speed = 2.1
			attack_damage = 24.0
			sc = 0.56
			_anims["attack"] = "Armature|Headbutt"
			_anims["death"] = "Armature|Die2"
		Kind.SPITTER:
			hp = 55.0
			move_speed = 2.3
			attack_damage = 14.0
			detect_range = 16.0
			sc = 0.42
		Kind.EXPLODER:
			hp = 50.0
			move_speed = 4.0
			attack_damage = 28.0
			detect_range = 16.0
			sc = 0.40
		Kind.BOSS_CONDUCTOR:
			hp = 420.0
			move_speed = 2.6
			attack_damage = 32.0
			detect_range = 24.0
			sc = 0.68
			_anims["attack"] = "Armature|Headbutt"
			_anims["death"] = "Armature|Die2"

	max_hp = hp
	_model = Node3D.new()
	add_child(_model)
	var packed: PackedScene = load(glb_path)
	if packed != null:
		var inst := packed.instantiate()
		inst.scale = Vector3.ONE * sc
		_model.add_child(inst)
		if kind == Kind.BRUTE:
			_tint_existing(inst, Color(0.76, 0.55, 0.55), Color.BLACK)
		elif kind == Kind.SPITTER:
			_tint_existing(inst, Color(0.68, 0.76, 0.60), Color(0.10, 0.22, 0.05))
		elif kind == Kind.EXPLODER:
			_tint_existing(inst, Color(0.88, 0.60, 0.42), Color(0.55, 0.22, 0.05))
		elif kind == Kind.BOSS_CONDUCTOR:
			_tint_existing(inst, Color(0.65, 0.28, 0.28), Color(0.45, 0.08, 0.08))
		_anim = _find_anim(inst)
		_play_anim("idle")
	_pick_patrol_point()


func get_tag() -> String:
	match kind:
		Kind.BRUTE: return "BRUTE"
		Kind.SPITTER: return "SPITTER"
		Kind.EXPLODER: return "EXPLODER"
		Kind.BOSS_CONDUCTOR: return "BOSS: THE CONDUCTOR"
		_: return ""


func _tint_existing(node: Node, col: Color, em: Color) -> void:
	if node is MeshInstance3D and node.mesh != null:
		for s in node.mesh.get_surface_count():
			var base_m: Material = node.mesh.surface_get_material(s)
			if base_m is StandardMaterial3D:
				var m := base_m.duplicate() as StandardMaterial3D
				m.albedo_color = m.albedo_color * col
				if em != Color.BLACK:
					m.emission_enabled = true
					m.emission = em
					m.emission_energy_multiplier = 0.55
				node.set_surface_override_material(s, m)
	for c in node.get_children():
		_tint_existing(c, col, em)


func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var f := _find_anim(c)
		if f != null:
			return f
	return null


func alert_to_sound(sound_pos: Vector3) -> void:
	if state == State.DEAD:
		return
	if global_position.distance_to(sound_pos) < detect_range * 1.4:
		if state != State.CHASE and randf() < 0.35:
			AudioManager.play_zombie_growl()
		state = State.CHASE


func _spawn_explosion_vfx() -> void:
	AudioManager.play_explosion()
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.6
	sm.height = 1.2
	mi.mesh = sm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.55, 0.15, 0.85)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.emission_enabled = true
	m.emission = Color(1.0, 0.45, 0.08)
	m.emission_energy_multiplier = 4.5
	mi.material_override = m
	get_parent().add_child(mi)
	mi.global_position = global_position + Vector3(0, 0.9, 0)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * 5.2, 0.32).set_ease(Tween.EASE_OUT)
	tw.tween_property(m, "albedo_color:a", 0.0, 0.32)
	tw.chain().tween_callback(mi.queue_free)


func take_damage(amt: float, is_crit: bool = false) -> void:
	if state == State.DEAD:
		return
	hp -= amt
	AudioManager.play_hit()
	damaged.emit(global_position + Vector3(0, 1.8, 0), amt, is_crit)
	if is_instance_valid(target_player) and kind != Kind.BRUTE:
		var push := (global_position - target_player.global_position)
		push.y = 0.0
		if push.length() > 0.01:
			global_position += push.normalized() * 0.22
	if hp <= 0.0:
		state = State.DEAD
		collision_layer = 0
		collision_mask = 0
		_play_anim("death")
		if kind == Kind.EXPLODER:
			_spawn_explosion_vfx()
			if is_instance_valid(target_player) and global_position.distance_to(target_player.global_position) < 3.6:
				target_player.take_damage(attack_damage)
		InventoryManager.add_resource("scrap", 4 if kind != Kind.BRUTE else 10)
		MissionManager.record_zombie_killed()
		died.emit(self)
		var tw := create_tween()
		tw.tween_interval(1.6)
		tw.tween_callback(queue_free)
	else:
		state = State.HIT
		_state_timer = 0.20
		_play_anim("hit")
		if is_instance_valid(_model):
			var base_s := _model.scale
			var tw_hit := create_tween()
			tw_hit.tween_property(_model, "scale", Vector3(base_s.x * 1.12, base_s.y * 0.90, base_s.z * 1.12), 0.05)
			tw_hit.tween_property(_model, "scale", base_s, 0.11)


func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	if _attack_cd > 0.0:
		_attack_cd -= delta

	var dist_p := 999.0
	if is_instance_valid(target_player) and not target_player.is_dead:
		dist_p = global_position.distance_to(target_player.global_position)

	var atk_range := 7.5 if kind == Kind.SPITTER else 1.85
	var near_train := global_position.z < -7.6 and global_position.x > -11.5 and global_position.x < 15.5
	match state:
		State.IDLE:
			_play_anim("idle")
			_state_timer -= delta
			if dist_p < detect_range:
				state = State.CHASE
			elif _state_timer <= 0.0:
				_pick_patrol_point()
				state = State.PATROL
		State.PATROL:
			_move_toward_point(_patrol_target, move_speed * 0.55, delta)
			_play_anim("patrol")
			if dist_p < detect_range:
				state = State.CHASE
			elif global_position.distance_to(_patrol_target) < 0.8:
				state = State.IDLE
				_state_timer = 1.5
		State.CHASE:
			if not is_instance_valid(target_player) or target_player.is_dead:
				state = State.IDLE
				return
			_move_toward_point(target_player.global_position, move_speed, delta)
			_play_anim("chase")
			if dist_p < atk_range or (near_train and dist_p > 3.2):
				state = State.ATTACK
				_state_timer = 0.45
		State.ATTACK:
			velocity = Vector3.ZERO
			_play_anim("attack")
			_state_timer -= delta
			if _state_timer <= 0.0:
				if is_instance_valid(target_player) and dist_p < (atk_range + 1.2) and _attack_cd <= 0.0:
					target_player.take_damage(attack_damage)
					_attack_cd = 1.1 if kind == Kind.SPITTER else 0.9
				elif near_train and _attack_cd <= 0.0:
					train_attacked.emit(attack_damage * 0.45)
					_attack_cd = 1.4
				state = State.CHASE
		State.HIT:
			velocity = Vector3.ZERO
			_state_timer -= delta
			if _state_timer <= 0.0:
				state = State.CHASE


func _move_toward_point(pt: Vector3, spd: float, delta: float) -> void:
	var dir := pt - global_position
	dir.y = 0.0
	if dir.length() > 0.1:
		dir = dir.normalized()
		_model.rotation.y = atan2(dir.x, dir.z)
	velocity.x = dir.x * spd
	velocity.z = dir.z * spd
	velocity.y = -2.0 if is_on_floor() else velocity.y - 22.0 * delta
	floor_snap_length = 0.35
	move_and_slide()


func _pick_patrol_point() -> void:
	_patrol_target = _patrol_origin + Vector3(randf_range(-4.0, 4.0), 0.0, randf_range(-4.0, 4.0))


func _play_anim(key: String) -> void:
	var anim_name := str(_anims.get(key, ""))
	if anim_name != "" and _anim != null and _anim.has_animation(anim_name) and _anim.current_animation != anim_name:
		_anim.play(anim_name, 0.12)
