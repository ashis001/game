extends CharacterBody3D
## The Warden — third-person warrior: movement, combos, heavy attacks, dodge,
## block/parry, weapon arts, potions and four weapons.

signal died

const WEAPONS := {
	"sword": {
		"name": "Knightblade", "kind": "Sword & Shield",
		"meshes": ["1H_Sword", "Round_Shield"], "idle": "Idle",
		"combo": [["1H_Melee_Attack_Slice_Diagonal", 0.42, 1.0, -0.7], ["1H_Melee_Attack_Slice_Horizontal", 0.40, 1.0, 0.1], ["1H_Melee_Attack_Chop", 0.45, 1.35, 1.35]],
		"heavy": ["1H_Melee_Attack_Stab", 0.45, 0.4],
		"dmg": 15.0, "heavy_dmg": 34.0, "reach": 2.4, "arc": 115.0, "speed": 1.35,
		"stam": 8.0, "heavy_stam": 20.0, "block": 0.85, "color": Color(1.0, 0.85, 0.55),
		"art": "Valor Rush", "art_desc": "Dash through foes with a radiant cut.",
	},
	"greatsword": {
		"name": "Oathbreaker", "kind": "Greatsword",
		"meshes": ["2H_Sword"], "idle": "2H_Melee_Idle",
		"combo": [["2H_Melee_Attack_Slice", 0.45, 1.0, -0.35], ["2H_Melee_Attack_Chop", 0.5, 1.35, 1.45]],
		"heavy": ["2H_Melee_Attack_Spin", 0.5, 0.0],
		"dmg": 27.0, "heavy_dmg": 58.0, "reach": 2.9, "arc": 155.0, "speed": 1.15,
		"stam": 13.0, "heavy_stam": 28.0, "block": 0.6, "color": Color(1.0, 0.55, 0.3),
		"art": "Cyclone", "art_desc": "A whirling storm of steel around you.", "armor": true,
	},
	"staff": {
		"name": "Emberwood Staff", "kind": "Magic Staff",
		"meshes": [], "attach": "res://assets/weapons/staff.gltf", "idle": "Idle",
		"combo": [["Spellcast_Shoot", 0.38, 1.0, 0.0]],
		"heavy": ["Spellcast_Long", 0.62, 0.0],
		"dmg": 19.0, "heavy_dmg": 16.0, "reach": 18.0, "arc": 0.0, "speed": 1.45,
		"stam": 7.0, "heavy_stam": 22.0, "block": 0.4, "color": Color(0.45, 0.8, 1.0),
		"art": "Arcane Nova", "art_desc": "Unleash a blast that hurls enemies away.", "ranged": true,
	},
	"dual": {
		"name": "Twin Fangs", "kind": "Double Blades",
		"meshes": ["1H_Sword", "1H_Sword_Offhand"], "idle": "Idle",
		"combo": [["Dualwield_Melee_Attack_Slice", 0.36, 1.0, -0.5], ["Dualwield_Melee_Attack_Chop", 0.4, 1.0, 1.2], ["Dualwield_Melee_Attack_Stab", 0.38, 1.5, 0.0]],
		"heavy": ["Dualwield_Melee_Attack_Chop", 0.42, 0.3],
		"dmg": 11.0, "heavy_dmg": 28.0, "reach": 2.2, "arc": 125.0, "speed": 1.7,
		"stam": 6.0, "heavy_stam": 18.0, "block": 0.5, "color": Color(0.75, 1.0, 0.6),
		"art": "Blade Storm", "art_desc": "A flurry of five lightning-fast strikes.",
	},
}

const ALL_MESH_WEAPONS := ["1H_Sword", "2H_Sword", "1H_Sword_Offhand", "Badge_Shield", "Rectangle_Shield", "Round_Shield", "Spike_Shield"]

enum S { MOVE, ATTACK, DODGE, HURT, DEAD, ART, ITEM }

var game: Node
var cam: Node3D
var visual: Node3D
var model: Node3D
var ap: AnimationPlayer
var skeleton: Skeleton3D
var staff_node: Node3D
var state := S.MOVE
var alive := true
var weapon_id := "sword"
var w: Dictionary

var level := 1
var max_hp := 100.0
var hp := 100.0
var max_stamina := 100.0
var stamina := 100.0
var focus := 0.0
var potions := 3
var stamina_delay := 0.0

var facing := 0.0
var action_time := 0.0
var action_len := 0.0
var hit_frac := 0.0
var hit_done := false
var combo_index := 0
var combo_queued := false
var combo_reset := 0.0
var is_heavy := false
var iframes := 0.0
var block_time := 0.0
var blocking := false
var dodge_dir := Vector3.ZERO
var art_tick := 0.0
var art_hits := 0
var lunge := 0.0
var interact_target: Node
var lock_target: Node3D
var _jumping := false
var _was_floor := true
var power_cd := 0.0
var _regen := 0.0
var _poise_t := 0.0
var _regen_time := 0.0

func _ready() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.38
	cap.height = 1.75
	col.shape = cap
	col.position.y = 0.88
	add_child(col)
	visual = Node3D.new()
	add_child(visual)
	model = load("res://assets/characters/Knight.glb").instantiate()
	visual.add_child(model)
	model.scale = Vector3.ONE * 0.78
	ap = model.find_child("AnimationPlayer", true, false)
	skeleton = model.find_child("Skeleton3D", true, false)
	for n in ["Idle", "2H_Melee_Idle", "Running_A", "Running_B", "Walking_A", "Walking_Backwards", "Running_Strafe_Left", "Running_Strafe_Right", "Blocking", "Jump_Idle", "2H_Melee_Attack_Spinning", "Spellcasting"]:
		var a := ap.get_animation(n)
		if a:
			a.loop_mode = Animation.LOOP_LINEAR
	floor_snap_length = 0.4
	floor_max_angle = deg_to_rad(50)

func setup_from_save() -> void:
	level = int(Save.get_value("level", 1))
	potions = int(Save.get_value("potions", 3))
	_recalc_stats()
	hp = max_hp
	stamina = max_stamina
	equip(str(Save.get_value("weapon", "sword")))
	apply_cosmetic(str(Save.get_value("skin", "steel")), bool(Save.get_value("helmet", true)))

func _recalc_stats() -> void:
	max_hp = (100.0 + (level - 1) * 15.0) * (1.0 + 0.1 * Shop.rank("vitality"))
	max_stamina = (100.0 + (level - 1) * 8.0) * (1.0 + 0.1 * Shop.rank("endurance"))

## Re-reads shop upgrades (call after buying something mid-level).
func refresh_upgrades() -> void:
	var hp_frac := hp / max_hp
	_recalc_stats()
	hp = max_hp * hp_frac

func potion_cap() -> int:
	return 4 + Shop.rank("satchel")

func has_ability(id: String) -> bool:
	match id:
		"iron_skin":
			return level >= 3
		"battle_fury":
			return level >= 5
		"second_wind":
			return level >= 4
	return false

func weapon_level(id: String) -> int:
	return Shop.weapon_level(id)

func damage_mult() -> float:
	return (1.0 + (level - 1) * 0.07) * Shop.weapon_power(weapon_id) * (1.0 + 0.07 * Shop.rank("might"))

func equip(id: String) -> void:
	if not WEAPONS.has(id):
		id = "sword"
	weapon_id = id
	w = WEAPONS[id]
	for n in ALL_MESH_WEAPONS:
		var m := model.find_child(n, true, false)
		if m:
			m.visible = w["meshes"].has(n)
	if staff_node:
		staff_node.queue_free()
		staff_node = null
	if w.has("attach"):
		var slot := model.find_child("handslot_r", true, false)
		staff_node = load(w["attach"]).instantiate()
		slot.add_child(staff_node)
	_apply_weapon_tier()
	Save.set_value("weapon", id)
	combo_index = 0

## The weapon in hand takes its tier's rarity colour (and a glow from Epic up), matching the shop picture.
func _apply_weapon_tier() -> void:
	var t := Shop.weapon_tier(weapon_id)
	for n in ALL_MESH_WEAPONS:
		var m := model.find_child(n, true, false)
		if m:
			for mi in m.find_children("*", "MeshInstance3D", true, false) + ([m] if m is MeshInstance3D else []):
				var g := mi as MeshInstance3D
				if g.mesh:
					for i in g.mesh.get_surface_count():
						g.set_surface_override_material(i, null)
	if t <= 1:
		return
	for n in w["meshes"]:
		var m := model.find_child(n, true, false)
		if m:
			Icons.apply_tier_look(m, t)
	if staff_node:
		Icons.apply_tier_look(staff_node, t)

func apply_cosmetic(skin: String, helmet: bool) -> void:
	var tint := Color.WHITE
	match skin:
		"shadow":
			tint = Color(0.38, 0.36, 0.48)
		"gold":
			tint = Color(1.25, 1.0, 0.55)
	for m in model.find_children("Knight_*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var base := mi.mesh.surface_get_material(i)
			if base is StandardMaterial3D:
				var d: StandardMaterial3D = base.duplicate()
				d.albedo_color = tint
				mi.set_surface_override_material(i, d)
	var helm := model.find_child("Knight_Helmet", true, false)
	if helm:
		helm.visible = helmet

# ---------------- animation helpers ----------------

func _anim(n: String, blend := 0.15, speed := 1.0, restart := false) -> void:
	if ap.current_animation == n and not restart:
		ap.speed_scale = speed
		return
	ap.play(n, blend)
	ap.speed_scale = speed
	if restart:
		ap.seek(0.0, true)

func _anim_len(n: String) -> float:
	var a := ap.get_animation(n)
	return a.length if a else 1.0

func forward() -> Vector3:
	return Vector3(sin(facing), 0, cos(facing))

func _face(dir: Vector3, delta: float, rate := 12.0) -> void:
	if dir.length_squared() < 0.0001:
		return
	facing = lerp_angle(facing, atan2(dir.x, dir.z), min(1.0, delta * rate))
	visual.rotation.y = facing

func _face_instant(dir: Vector3) -> void:
	if dir.length_squared() < 0.0001:
		return
	facing = atan2(dir.x, dir.z)
	visual.rotation.y = facing

# ---------------- main loop ----------------

func _physics_process(delta: float) -> void:
	if not alive:
		velocity.x = 0
		velocity.z = 0
		velocity.y -= 20.0 * delta
		move_and_slide()
		return
	iframes = max(0.0, iframes - delta)
	_poise_t -= delta
	_tick_powers(delta)
	combo_reset -= delta
	if combo_reset <= 0.0 and state == S.MOVE:
		combo_index = 0
	stamina_delay -= delta
	if stamina_delay <= 0.0 and state != S.ATTACK and not blocking:
		stamina = min(max_stamina, stamina + 38.0 * (1.0 + 0.06 * Shop.rank("endurance")) * delta)
	if is_instance_valid(lock_target) == false or (lock_target and not lock_target.alive):
		lock_target = null
		cam.lock_target = null

	var mv: Vector2 = Controls.move
	var dir: Vector3 = cam.right_flat() * mv.x + cam.forward_flat() * (-mv.y)
	if dir.length() > 1.0:
		dir = dir.normalized()

	if game.input_enabled:
		_handle_buttons(dir)

	match state:
		S.MOVE:
			_state_move(delta, dir)
		S.ATTACK:
			_state_attack(delta, dir)
		S.DODGE:
			_state_dodge(delta)
		S.HURT, S.ITEM:
			action_time -= delta
			velocity.x = dir.x * 2.0 * Controls.move_scale
			velocity.z = dir.z * 2.0 * Controls.move_scale
			if action_time <= 0.0:
				state = S.MOVE
		S.ART:
			_state_art(delta, dir)

	if not is_on_floor():
		velocity.y -= 20.0 * delta
	elif velocity.y < 0:
		velocity.y = -0.5
	move_and_slide()
	if is_on_floor() and not _was_floor and _jumping:
		_jumping = false
		if state == S.MOVE:
			_anim("Jump_Land", 0.05, 1.5)
	_was_floor = is_on_floor()
	if global_position.y < -20:
		global_position = game.respawn_point

func _handle_buttons(dir: Vector3) -> void:
	if Controls.consume("lock"):
		_toggle_lock()
	if Controls.consume("switch") and state == S.MOVE:
		_cycle_weapon()
	if Controls.consume("potion"):
		_use_potion()
	if Controls.consume("interact") and interact_target and state == S.MOVE:
		interact_target.interact(self)
		_anim("Interact", 0.1, 1.4, true)
		state = S.ITEM
		action_time = 0.5
	if Controls.consume("jump") and is_on_floor() and state == S.MOVE:
		velocity.y = 7.0
		_jumping = true
		_anim("Jump_Start", 0.05, 1.6, true)
	# buffered actions: a tap stays queued (briefly) until the Warden is free to act,
	# so roll->attack, attack->roll and combo taps chain without dropped inputs
	var free := state == S.MOVE
	var cancel_ok := state == S.ATTACK and hit_done
	if Controls.peek("dodge") and (free or state == S.ATTACK or state == S.ITEM or state == S.HURT):
		Controls.consume("dodge")
		_try_dodge(dir)
	if Controls.peek("power") and (free or cancel_ok):
		Controls.consume("power")
		if _try_power() and cancel_ok:
			pass
	if Controls.peek("special") and (free or cancel_ok):
		Controls.consume("special")
		if cancel_ok and focus >= 100.0:
			state = S.MOVE
		_try_art()
	if Controls.peek("heavy") and (free or cancel_ok):
		Controls.consume("heavy")
		if cancel_ok:
			state = S.MOVE
		_try_attack(true)
	if Controls.peek("attack"):
		if state == S.ATTACK and not is_heavy:
			Controls.consume("attack")
			combo_queued = true
		elif state == S.MOVE:
			Controls.consume("attack")
			_try_attack(false)
		elif state == S.ATTACK and is_heavy and hit_done and action_time / action_len > 0.7:
			Controls.consume("attack")
			state = S.MOVE
			_try_attack(false)

func _state_move(delta: float, dir: Vector3) -> void:
	blocking = Controls.block_held and is_on_floor()
	if blocking:
		block_time += delta
		_anim("Blocking", 0.1)
		velocity.x = dir.x * 1.6
		velocity.z = dir.z * 1.6
		var face_dir := (lock_target.global_position - global_position) if lock_target else (dir if dir.length() > 0.1 else forward())
		face_dir.y = 0
		_face(face_dir, delta, 10.0)
		return
	block_time = 0.0
	var mag := dir.length()
	var sprint := Controls.sprint_held and mag > 0.3 and stamina > 1.0
	var speed := 0.0
	if mag > 0.05:
		speed = 2.4 if mag < 0.5 else 5.2
		if sprint:
			speed = 7.8
			stamina -= 16.0 * delta
			stamina_delay = 0.6
		speed *= Controls.move_scale
	velocity.x = move_toward(velocity.x, dir.x * speed, delta * 40.0)
	velocity.z = move_toward(velocity.z, dir.z * speed, delta * 40.0)
	if lock_target and not sprint:
		var to := lock_target.global_position - global_position
		to.y = 0
		_face(to, delta, 10.0)
	else:
		_face(dir, delta, 12.0)
	if _jumping or not is_on_floor():
		if ap.current_animation != "Jump_Start" or not ap.is_playing():
			_anim("Jump_Idle", 0.15)
		return
	if ap.current_animation == "Jump_Land" and ap.is_playing():
		return
	if mag < 0.05:
		_anim(w["idle"], 0.2)
	elif lock_target and not sprint:
		var local := dir.rotated(Vector3.UP, -facing)
		if abs(local.x) > abs(local.z):
			_anim("Running_Strafe_Right" if local.x < 0 else "Running_Strafe_Left", 0.15)
		elif local.z < 0:
			_anim("Walking_Backwards", 0.15, 1.3)
		else:
			_anim("Running_A", 0.15)
	elif speed < 3.0:
		_anim("Walking_A", 0.2, 1.1)
	elif sprint:
		_anim("Running_B", 0.15, 1.15)
	else:
		_anim("Running_A", 0.15)

# ---------------- attacks ----------------

func _best_target(max_dist: float) -> Node3D:
	if lock_target:
		return lock_target
	var best: Node3D = null
	var best_score := 1e9
	var fwd := forward()
	var mv: Vector3 = cam.right_flat() * Controls.move.x + cam.forward_flat() * (-Controls.move.y)
	if mv.length() > 0.3:
		fwd = mv.normalized()
	for e in game.enemies:
		if not e.alive:
			continue
		var to: Vector3 = e.global_position - global_position
		to.y = 0
		var d := to.length()
		if d > max_dist:
			continue
		var score := d - fwd.dot(to.normalized()) * 3.0
		if score < best_score:
			best_score = score
			best = e
	return best

func _try_attack(heavy: bool) -> void:
	if state != S.MOVE and not (state == S.ATTACK and heavy == false):
		return
	var cost: float = w["heavy_stam"] if heavy else w["stam"]
	if stamina < 4.0:
		Fx.number(global_position + Vector3(0, 2, 0), "No stamina", Color(1, 0.8, 0.3))
		return
	stamina -= cost
	stamina_delay = 0.9
	blocking = false
	is_heavy = heavy
	var data: Array
	if heavy:
		data = w["heavy"]
		combo_index = 0
	else:
		data = w["combo"][combo_index % w["combo"].size()]
	var anim_name: String = data[0]
	hit_frac = data[1]
	var spd: float = w["speed"] * (0.8 if heavy else 1.0)
	action_len = _anim_len(anim_name) / spd
	if not heavy:
		action_len *= 0.82
	action_time = 0.0
	hit_done = false
	combo_queued = false
	state = S.ATTACK
	var tgt := _best_target(w["reach"] + 4.0 if not w.get("ranged", false) else 22.0)
	if tgt:
		var to := tgt.global_position - global_position
		to.y = 0
		_face_instant(to)
	lunge = 3.5 if heavy and data[2] > 0.0 else (2.2 if not w.get("ranged", false) else 0.0)
	_anim(anim_name, 0.08, spd, true)
	Sfx.play("swing_heavy" if heavy else "swing")

func _state_attack(delta: float, dir: Vector3) -> void:
	action_time += delta
	var t := action_time / action_len
	var push: float = lunge * max(0.0, 1.0 - t * 2.5)
	# the stick still steers mid-swing: turn toward it before the hit lands, and drift with it
	var mag := dir.length()
	if mag > 0.2 and not hit_done and lock_target == null:
		_face(dir, delta, 9.0)
	var drift: float = (3.2 if w.get("ranged", false) else 2.0) * Controls.move_scale
	velocity.x = forward().x * push + dir.x * drift
	velocity.z = forward().z * push + dir.z * drift
	if not hit_done and t >= hit_frac:
		hit_done = true
		_resolve_hit()
	# after the blow connects, pushing the stick cancels the follow-through so you can move at once
	if hit_done and not combo_queued and mag > 0.55 and t >= hit_frac + 0.12:
		combo_index += 1
		combo_reset = 0.55
		state = S.MOVE
		return
	if combo_queued and t >= 0.5 and hit_done and not is_heavy:
		combo_index += 1
		state = S.MOVE
		_try_attack(false)
		return
	if t >= 1.0:
		combo_index += 1
		combo_reset = 0.55
		state = S.MOVE

func _resolve_hit() -> void:
	var col: Color = w["color"]
	var base: float = w["heavy_dmg"] if is_heavy else w["dmg"]
	if not is_heavy:
		base *= w["combo"][combo_index % w["combo"].size()][2]
	base *= damage_mult()
	if w.get("ranged", false):
		var tgt := _best_target(24.0)
		if is_heavy:
			for i in 3:
				var spread := (i - 1) * 0.25
				_fire_bolt(base, tgt, spread, true)
		else:
			_fire_bolt(base, tgt, 0.0, false)
		Sfx.play("magic")
		return
	var tilt: float = 0.0 if is_heavy else w["combo"][combo_index % w["combo"].size()][3]
	var arc: float = w["arc"]
	if is_heavy and w["heavy"][0].contains("Spin"):
		arc = 360.0
	Fx.slash(global_position + Vector3(0, 1.05, 0), facing, w["reach"] * 0.95, tilt, col, combo_index % 2 == 1)
	if arc >= 360.0:
		Fx.slash(global_position + Vector3(0, 1.0, 0), facing + PI, w["reach"] * 0.95, 0.0, col)
	melee_sweep(w["reach"], arc, base, is_heavy)

func melee_sweep(reach: float, arc: float, dmg: float, heavy: bool) -> int:
	var hits := 0
	var fwd := forward()
	for e in game.enemies:
		if not e.alive:
			continue
		var to: Vector3 = e.global_position - global_position
		to.y = 0
		var d := to.length()
		if d > reach + e.body_radius:
			continue
		if arc < 360.0 and d > 0.3 and rad_to_deg(fwd.angle_to(to.normalized())) > arc * 0.5:
			continue
		var crit := randf() < 0.1
		var amount := dmg * (1.6 if crit else 1.0)
		var result: String = e.take_damage(amount, global_position, heavy, amount * (1.6 if heavy else 1.0), crit)
		if result != "blocked":
			on_hit_landed(e, amount)
		hits += 1
	if hits > 0:
		if heavy:
			Fx.hit_stop(0.06, 0.1)
		else:
			Fx.hit_stop(0.03, 0.35)
		Fx.shake(0.6 if heavy else 0.28, 0.2)
		if cam and cam.has_method("punch"):
			cam.punch(-5.0 if heavy else -2.0)
		if OS.has_feature("mobile"):
			Input.vibrate_handheld(40 if heavy else 18)
	return hits

func on_hit_landed(_e: Node, _amount: float) -> void:
	var gain := (14.0 if has_ability("battle_fury") else 9.0) * (1.0 + 0.12 * Shop.rank("focus"))
	focus = min(100.0, focus + gain)

func _fire_bolt(dmg: float, tgt: Node3D, spread: float, big: bool) -> void:
	var p: Node3D = load("res://scripts/projectile.gd").new()
	game.add_child(p)
	p.game = game
	p.setup(w["color"], 0.22 if big else 0.16)
	p.damage = dmg
	p.big = big
	var fwd := forward().rotated(Vector3.UP, spread)
	p.global_position = global_position + Vector3(0, 1.3, 0) + fwd * 0.8
	p.velocity = fwd * 20.0
	if tgt:
		p.velocity = ((tgt.global_position + Vector3(0, 1.0, 0)) - p.global_position).normalized().rotated(Vector3.UP, spread) * 20.0
		p.homing = tgt
	p.from_player = true

# ---------------- dodge ----------------

func _try_dodge(dir: Vector3) -> void:
	if state != S.MOVE and state != S.ATTACK and state != S.HURT and state != S.ITEM:
		return
	if stamina < 8.0 or not is_on_floor():
		return
	stamina -= 20.0
	stamina_delay = 0.8
	blocking = false
	dodge_dir = dir.normalized() if dir.length() > 0.2 else -forward()
	if dir.length() > 0.2:
		_face_instant(dodge_dir)
		_anim("Dodge_Forward", 0.05, 1.6, true)
	else:
		_anim("Dodge_Backward", 0.05, 1.6, true)
	state = S.DODGE
	action_time = 0.5
	iframes = 0.38
	Sfx.play("dodge")
	if cam and cam.has_method("punch"):
		cam.punch(3.0)

func _state_dodge(delta: float) -> void:
	action_time -= delta
	var spd: float = 10.0 * clamp(action_time / 0.5 + 0.2, 0.0, 1.0)
	velocity.x = dodge_dir.x * spd
	velocity.z = dodge_dir.z * spd
	if action_time <= 0.0:
		state = S.MOVE

# ---------------- weapon arts ----------------

func _try_art() -> void:
	if state != S.MOVE or focus < 100.0:
		if focus < 100.0:
			Fx.number(global_position + Vector3(0, 2.1, 0), "Focus %d%%" % int(focus), Color(0.55, 0.85, 1.0))
		return
	focus = 0.0
	state = S.ART
	art_tick = 0.0
	art_hits = 0
	iframes = 0.4
	var tgt := _best_target(10.0)
	if tgt:
		var to := tgt.global_position - global_position
		to.y = 0
		_face_instant(to)
	match weapon_id:
		"sword":
			action_time = 0.75
			_anim("1H_Melee_Attack_Slice_Horizontal", 0.05, 1.3, true)
			Fx.sparks(global_position + Vector3(0, 1, 0), w["color"], 24, 3.0, 0.3)
		"greatsword":
			action_time = 1.8
			_anim("2H_Melee_Attack_Spinning", 0.1, 1.2, true)
		"staff":
			action_time = 1.0
			_anim("Spellcast_Raise", 0.08, 1.2, true)
			Fx.ring(global_position, 7.0, 0.55, Color(0.4, 0.8, 1.0, 0.9))
		"dual":
			action_time = 1.1
			_anim("Dualwield_Melee_Attack_Slice", 0.05, 2.2, true)
	Sfx.play("nova")
	game.show_toast(w["art"].to_upper())

func _state_art(delta: float, dir: Vector3) -> void:
	action_time -= delta
	art_tick += delta
	var dm := damage_mult()
	match weapon_id:
		"sword":
			if art_tick < 0.28:
				velocity.x = forward().x * 22.0
				velocity.z = forward().z * 22.0
				iframes = 0.2
			else:
				velocity.x = 0
				velocity.z = 0
				if art_hits == 0:
					art_hits = 1
					Fx.slash(global_position + Vector3(0, 1.05, 0), facing, 3.6, 0.0, Color(1, 0.95, 0.6))
					Fx.slash(global_position + Vector3(0, 1.05, 0), facing + PI, 3.6, 0.0, Color(1, 0.95, 0.6))
					melee_sweep(3.6, 360.0, 62.0 * dm, true)
		"greatsword":
			velocity.x = dir.x * 2.5
			velocity.z = dir.z * 2.5
			if art_tick >= 0.25 * (art_hits + 1):
				art_hits += 1
				Fx.slash(global_position + Vector3(0, 1.0, 0), facing + art_hits * 2.1, 3.2, 0.0, w["color"])
				melee_sweep(3.2, 360.0, 19.0 * dm, art_hits % 3 == 0)
		"staff":
			velocity.x = 0
			velocity.z = 0
			if art_tick >= 0.55 and art_hits == 0:
				art_hits = 1
				Fx.shockwave(global_position, 7.0, Color(0.4, 0.8, 1.0))
				Fx.sparks(global_position + Vector3(0, 1, 0), Color(0.5, 0.85, 1.0), 40, 9.0, 0.3)
				Fx.shake(1.0, 0.35)
				for e in game.enemies:
					if e.alive and e.global_position.distance_to(global_position) < 7.0 + e.body_radius:
						e.take_damage(72.0 * dm, global_position, true, 200.0)
						e.knockback((e.global_position - global_position).normalized() * 9.0)
		"dual":
			velocity.x = 0
			velocity.z = 0
			if art_tick >= 0.18 * (art_hits + 1) and art_hits < 5:
				art_hits += 1
				var tgt := _best_target(5.0)
				if tgt:
					var to := tgt.global_position - global_position
					to.y = 0
					_face_instant(to)
					global_position = global_position.lerp(tgt.global_position - to.normalized() * 1.4, 0.5)
				var names := ["Dualwield_Melee_Attack_Chop", "Dualwield_Melee_Attack_Stab", "Dualwield_Melee_Attack_Slice"]
				_anim(names[art_hits % 3], 0.03, 2.4, true)
				Fx.slash(global_position + Vector3(0, 1.05, 0), facing, 2.6, randf_range(-1.4, 1.4), w["color"], art_hits % 2 == 0)
				melee_sweep(2.6, 140.0, 17.0 * dm, art_hits == 5)
	if action_time <= 0.0:
		state = S.MOVE

# ---------------- powers (bought in the shop) ----------------

func _try_power() -> bool:
	var id := Shop.equipped_power()
	if id == "":
		game.show_toast("Get a Power in the Shop")
		return false
	if power_cd > 0.0:
		Fx.number(global_position + Vector3(0, 2.1, 0), "%ds" % int(ceil(power_cd)), Color(0.7, 0.85, 1.0))
		return false
	if state == S.ATTACK:
		state = S.MOVE
	power_cd = Shop.power_cd(id)
	Missions.track("powers")
	var pm := Shop.power_mult(id) * damage_mult()
	var col: Color = Shop.POWERS[id]["color"]
	state = S.ITEM
	action_time = 0.45
	iframes = 0.3
	_anim("Spellcast_Raise" if ap.has_animation("Spellcast_Raise") else "Use_Item", 0.06, 1.6, true)
	if cam and cam.has_method("punch"):
		cam.punch(-3.0)
	match id:
		"lightning":
			var targets: Array = game.enemies.filter(func(e): return e.alive and e.global_position.distance_to(global_position) < 14.0)
			targets.sort_custom(func(a, b): return a.global_position.distance_to(global_position) < b.global_position.distance_to(global_position))
			var n := 0
			for e in targets.slice(0, 3):
				n += 1
				var tgt: Node3D = e
				get_tree().create_timer(0.12 * n).timeout.connect(func():
					if is_instance_valid(tgt) and tgt.alive:
						Fx.lightning(tgt.global_position)
						tgt.take_damage(48.0 * pm, tgt.global_position + Vector3(0, 0, 0.1), true, 80.0, true)
						tgt.stagger(0.8))
			if n == 0:
				Fx.lightning(global_position + forward() * 4.0)
			Sfx.play("lightning")
			Fx.shake(0.8, 0.3)
		"frost":
			Fx.shockwave(global_position, 6.5, col)
			Fx.ring(global_position, 6.5, 0.3, Color(col, 0.8))
			Fx.sparks(global_position + Vector3(0, 0.8, 0), col, 50, 8.0, 0.25)
			for e in game.enemies:
				if e.alive and e.global_position.distance_to(global_position) < 6.5 + e.body_radius:
					e.take_damage(24.0 * pm, global_position, true, 40.0)
					e.slow(4.0)
			Sfx.play("frost")
		"heal":
			_regen = max_hp * 0.35 * Shop.power_mult(id) / 3.0
			_regen_time = 3.0
			Fx.sparks(global_position + Vector3(0, 1.0, 0), col, 40, 3.0, 0.3)
			Fx.ring(global_position, 2.5, 0.4, Color(col, 0.7))
			Sfx.play("heal")
		"meteor":
			var tgt := _best_target(16.0)
			var spot: Vector3 = tgt.global_position if tgt else global_position + forward() * 6.0
			Fx.meteor(spot, 0.9, func():
				Fx.shockwave(spot, 5.5, col)
				Fx.shake(1.6, 0.5)
				Sfx.play("slam")
				for e in game.enemies:
					if e.alive and e.global_position.distance_to(spot) < 5.5 + e.body_radius:
						e.take_damage(110.0 * pm, spot, true, 250.0, true)
						e.knockback((e.global_position - spot).normalized() * 10.0))
			Sfx.play("power")
	game.show_toast(Shop.POWERS[id]["name"].to_upper())
	return true

func _tick_powers(delta: float) -> void:
	power_cd = max(0.0, power_cd - delta)
	if _regen_time > 0.0 and alive:
		_regen_time -= delta
		hp = min(max_hp, hp + _regen * delta)

# ---------------- items, weapons, lock ----------------

func _use_potion() -> void:
	if potions <= 0:
		if hp < max_hp and state == S.MOVE:
			game.quick_potion()
		else:
			game.show_toast("No potions — tap again when hurt to buy one (◆%d)" % Shop.potion_price())
		return
	drink_potion()

func drink_potion() -> void:
	if potions <= 0 or state != S.MOVE or hp >= max_hp:
		return
	potions -= 1
	if game.boss_fight:
		game.potion_used_in_boss = true
	Save.set_value("potions", potions)
	state = S.ITEM
	action_time = 0.9
	_anim("Use_Item", 0.1, 1.3, true)
	get_tree().create_timer(0.4).timeout.connect(func():
		if alive:
			var heal := max_hp * (0.45 + 0.05 * Shop.rank("satchel"))
			hp = min(max_hp, hp + heal)
			Fx.number(global_position + Vector3(0, 2.1, 0), "+%d" % int(heal), Color(0.4, 1.0, 0.5), true)
			Fx.sparks(global_position + Vector3(0, 1.0, 0), Color(0.4, 1.0, 0.5), 20, 2.5, 0.25)
			Sfx.play("pickup"))

func _cycle_weapon() -> void:
	var owned: Array = game.owned_weapons()
	if owned.size() < 2:
		game.show_toast("Find more weapons in the forest")
		return
	var i := owned.find(weapon_id)
	equip(owned[(i + 1) % owned.size()])
	Fx.sparks(global_position + Vector3(0, 1.2, 0), w["color"], 14, 2.5, 0.2)
	game.show_toast(w["name"] + " — " + w["kind"])
	Sfx.play("ui")

func _toggle_lock() -> void:
	if lock_target:
		lock_target = null
		cam.lock_target = null
		return
	var best: Node3D = null
	var best_d := 18.0
	for e in game.enemies:
		if not e.alive:
			continue
		var d: float = e.global_position.distance_to(global_position)
		var to: Vector3 = (e.global_position - global_position).normalized()
		if d < best_d and cam.forward_flat().dot(to) > -0.2:
			best_d = d
			best = e
	lock_target = best
	cam.lock_target = best

# ---------------- damage ----------------

func take_damage(amount: float, from: Vector3, attacker: Node, unblockable := false) -> String:
	if not alive:
		return "none"
	if iframes > 0.0:
		Fx.number(global_position + Vector3(0, 2.0, 0), "DODGE", Color(0.7, 0.9, 1.0))
		return "dodged"
	var to := from - global_position
	to.y = 0
	var front := forward().dot(to.normalized()) > 0.2
	if blocking and front and not unblockable:
		if block_time < 0.22 and attacker and attacker.has_method("stagger"):
			attacker.stagger(1.5)
			focus = min(100.0, focus + 30.0)
			Fx.number(global_position + Vector3(0, 2.1, 0), "PARRY!", Color(1.0, 0.9, 0.4), true)
			Fx.sparks(global_position + forward() * 0.6 + Vector3(0, 1.3, 0), Color(1, 0.9, 0.5), 30, 6.0, 0.22)
			Fx.hit_stop(0.12, 0.03)
			Sfx.play("parry")
			Missions.track("parries")
			return "parried"
		var reduce: float = w["block"]
		stamina -= amount * 1.1
		stamina_delay = 1.0
		Sfx.play("block")
		Fx.sparks(global_position + forward() * 0.6 + Vector3(0, 1.2, 0), Color(1, 0.8, 0.5), 12, 4.0, 0.15)
		if stamina <= 0.0:
			stamina = 0.0
			blocking = false
			Fx.number(global_position + Vector3(0, 2.1, 0), "GUARD BROKEN", Color(1, 0.4, 0.3))
			_stagger_self(0.9)
			amount *= 0.6
		else:
			amount *= (1.0 - reduce)
			_anim("Block_Hit", 0.05, 1.5, true)
	if has_ability("iron_skin"):
		amount *= 0.88
	hp -= amount
	if game and "level_stats" in game:
		game.level_stats["damage"] += amount
	Fx.number(global_position + Vector3(0, 2.0, 0), str(int(round(amount))), Color(1, 0.35, 0.3))
	Fx.shake(0.6, 0.22)
	game.flash_damage()
	if hp <= 0.0:
		if has_ability("second_wind") and not game.second_wind_used:
			game.second_wind_used = true
			hp = max_hp * 0.3
			iframes = 1.2
			game.show_toast("SECOND WIND")
			return "hit"
		_die()
		return "killed"
	Sfx.play("hurt")
	var armored: bool = state == S.ATTACK and is_heavy and w.get("armor", false)
	if not blocking and not armored and state != S.ART and state != S.DODGE and _poise_t <= 0.0:
		_stagger_self(0.22)
		_poise_t = 1.1  # one flinch, then a short window where hits can't interrupt you
	return "hit"

func _stagger_self(t: float) -> void:
	state = S.HURT
	action_time = t
	_anim("Hit_A" if randf() < 0.5 else "Hit_B", 0.05, 1.4, true)

func _die() -> void:
	alive = false
	hp = 0.0
	state = S.DEAD
	_anim("Death_A", 0.1, 1.0, true)
	Sfx.play("defeat")
	died.emit()

func heal_full() -> void:
	alive = true
	hp = max_hp
	stamina = max_stamina
	state = S.MOVE
	_anim(w["idle"], 0.1, 1.0, true)

func add_level() -> void:
	level += 1
	_recalc_stats()
	hp = max_hp
	stamina = max_stamina
