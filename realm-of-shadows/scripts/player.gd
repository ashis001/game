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
var trail_main: MeshInstance3D
var trail_off: MeshInstance3D
var _idle_t := 0.0
var _bank := 0.0
var _pitch := 0.0
var _prev_facing := 0.0
var _prev_hv := 0.0
var _step_pos := 0.0
var head_look: SkeletonModifier3D
const MODEL_SCALE := 0.78

var scripted := false   # a cinematic (finisher) is driving the hero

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
	model.scale = Vector3.ONE * MODEL_SCALE
	ap = model.find_child("AnimationPlayer", true, false)
	skeleton = model.find_child("Skeleton3D", true, false)
	# KayKit Adventurers 2.0 clips (same Rig_Medium skeleton): a long-stride sprint and idle fidgets
	var root_node: Node = ap.get_node(ap.root_node)
	ap.add_animation_library("kk2", Locomotion.kit_library(str(root_node.get_path_to(skeleton)), ["Running_B", "Idle_B", "Idle_A"]))
	for n in ["Idle", "2H_Melee_Idle", "Running_A", "Running_B", "Walking_A", "Walking_Backwards", "Running_Strafe_Left", "Running_Strafe_Right", "Blocking", "Jump_Idle", "2H_Melee_Attack_Spinning", "Spellcasting", "kk2/Running_B"]:
		var a := ap.get_animation(n)
		if a:
			a.loop_mode = Animation.LOOP_LINEAR
	Toon.add_blob(self, 0.55)
	head_look = load("res://scripts/head_look.gd").new()
	skeleton.add_child(head_look)
	var trail_script: Script = load("res://scripts/weapon_trail.gd")
	trail_main = trail_script.new()
	trail_off = trail_script.new()
	add_child(trail_main)
	add_child(trail_off)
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
	max_hp = (125.0 + (level - 1) * 18.0) * (1.0 + 0.1 * Shop.rank("vitality"))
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
	return 1.25 * (1.0 + (level - 1) * 0.07) * Shop.weapon_power(weapon_id) * (1.0 + 0.07 * Shop.rank("might"))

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
	_bind_trails()
	Save.set_value("weapon", id)
	combo_index = 0

## The blade trails follow whatever is in each hand (sword, greatsword, twin blades, staff tip).
func _bind_trails() -> void:
	if not trail_main:
		return
	var col: Color = w["color"]
	var main_node: Node3D = staff_node
	var off_node: Node3D = null
	for n in w["meshes"]:
		var m := model.find_child(n, true, false)
		if m == null or n.ends_with("Shield"):
			continue
		if n == "1H_Sword_Offhand":
			off_node = m
		else:
			main_node = m
	trail_main.bind(main_node, col, 0.75 if staff_node else 0.3)
	trail_off.bind(off_node, col)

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
		# plain weapons share the hero's toon shading and outline
		for n in ALL_MESH_WEAPONS:
			var m := model.find_child(n, true, false)
			if m:
				Toon.apply(m, "hero_weapon")
		if staff_node:
			Toon.apply(staff_node, "hero_weapon")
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
			mi.set_surface_override_material(i, null)
		Toon.apply(mi, "hero", tint)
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
	if scripted:
		velocity.x = 0
		velocity.z = 0
		velocity.y -= 20.0 * delta
		move_and_slide()
		_update_trails()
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

	# cutscenes lock movement too, not just the buttons
	var mv: Vector2 = Controls.move if game.input_enabled else Vector2.ZERO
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
		Fx.dust(global_position, 6, 0.55, 1.4)
		if state == S.MOVE:
			_anim("Jump_Land", 0.05, 1.5)
	_was_floor = is_on_floor()
	_update_trails()
	_update_posture(delta)
	_update_gaze()
	if global_position.y < -20:
		global_position = game.respawn_point

## Trails only draw while a blow is in the air (wind-up to follow-through) and during arts.
func _update_trails() -> void:
	var on := false
	if state == S.ART:
		on = true
	elif state == S.ATTACK and action_len > 0.0:
		var t := action_time / action_len
		on = t > hit_frac - 0.32 and t < hit_frac + 0.22
	trail_main.active = on
	trail_off.active = on and weapon_id == "dual"

## The Warden's eyes and head follow the fight: the lock target, else the nearest foe
## in front, else whatever can be used close by (chest, stall, shrine).
func _update_gaze() -> void:
	if not head_look:
		return
	var best: Node3D = lock_target
	if best == null:
		var best_d := 9.0
		for e in game.enemies:
			if not e.alive or not e.visible:
				continue
			var to: Vector3 = e.global_position - global_position
			var d := to.length()
			if d < best_d and forward().dot(to / max(d, 0.01)) > -0.2:
				best_d = d
				best = e
	if best:
		head_look.target = best.global_position + Vector3(0, 1.1 * float(best.get("scale_factor") if best.get("scale_factor") != null else 1.0), 0)
		head_look.has_target = alive
	elif interact_target and interact_target is Node3D:
		head_look.target = (interact_target as Node3D).global_position + Vector3(0, 0.6, 0)
		head_look.has_target = alive
	else:
		head_look.has_target = false

## Lean into turns and tip forward when accelerating; settle upright otherwise.
func _update_posture(delta: float) -> void:
	var hv := Vector2(velocity.x, velocity.z).length()
	var bank_target := 0.0
	var pitch_target := 0.0
	if state == S.MOVE and is_on_floor() and not blocking and delta > 0.0:
		var yaw_rate := angle_difference(_prev_facing, facing) / delta
		bank_target = clamp(-yaw_rate * 0.05 * clamp(hv / 5.2, 0.0, 1.4), -0.24, 0.24)
		var accel := (hv - _prev_hv) / delta
		pitch_target = clamp(accel * 0.01, -0.06, 0.1) + (0.07 if hv > 6.5 else 0.0)
	_bank = lerp(_bank, bank_target, min(1.0, delta * 9.0))
	_pitch = lerp(_pitch, pitch_target, min(1.0, delta * 7.0))
	visual.rotation.x = _pitch
	visual.rotation.z = _bank
	_prev_facing = facing
	_prev_hv = hv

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
	# clip and playback rate follow the real ground speed, so the feet plant instead of skating
	var hv := Vector2(velocity.x, velocity.z).length()
	if mag < 0.05 and hv < 0.6:
		_idle_anim(delta)
		return
	_idle_t = 0.0
	var clip := "Running_A"
	var rate := 1.0
	if lock_target and not sprint:
		var local := Vector3(velocity.x, 0, velocity.z).rotated(Vector3.UP, -facing)
		if abs(local.x) > abs(local.z):
			clip = "Running_Strafe_Right" if local.x < 0 else "Running_Strafe_Left"
			rate = Locomotion.rate(clip, hv, MODEL_SCALE)
		elif local.z < 0:
			# backpedal: the jog cycle played in reverse keeps the feet honest
			clip = "Running_B"
			rate = -Locomotion.rate(clip, hv, MODEL_SCALE, 0.7, 1.8)
		else:
			rate = Locomotion.rate(clip, hv, MODEL_SCALE)
	elif sprint and ap.has_animation("kk2/Running_B"):
		clip = "kk2/Running_B"
		rate = Locomotion.rate(clip, hv, MODEL_SCALE, 0.8, 1.6)
	elif hv < 1.1:
		clip = "Walking_A"
		rate = Locomotion.rate(clip, hv, MODEL_SCALE, 0.7, 2.0)
	elif hv < 3.6:
		clip = "Running_B"
		rate = Locomotion.rate(clip, hv, MODEL_SCALE, 0.8, 1.8)
	else:
		rate = Locomotion.rate(clip, hv, MODEL_SCALE, 0.9, 1.85)
	_anim(clip, 0.18, rate)
	_footfall_dust(hv)

## Idle stance, with an occasional fidget from the 2.0 kit when standing still a while.
func _idle_anim(delta: float) -> void:
	_idle_t += delta
	if ap.current_animation == "kk2/Idle_B" and ap.is_playing():
		return
	if w["idle"] == "Idle" and _idle_t > 7.0 and ap.has_animation("kk2/Idle_B"):
		_idle_t = -randf_range(3.0, 7.0)
		_anim("kk2/Idle_B", 0.35, 1.0, true)
		return
	_anim(w["idle"], 0.2)

## A puff of dust each time a foot comes down at a run (twice per loop).
func _footfall_dust(hv: float) -> void:
	var wading := Terrain.wet(Vector2(global_position.x, global_position.z))
	if hv < (1.0 if wading else 4.0) or not ap.is_playing():
		_step_pos = 0.0
		return
	var a := ap.get_animation(ap.current_animation)
	if a == null or a.length <= 0.0:
		return
	var ph := fposmod(ap.current_animation_position / a.length * 2.0, 1.0)
	if ph < _step_pos:
		Sfx.play("step")
		if Terrain.wet(Vector2(global_position.x, global_position.z)):
			Fx.splash(global_position - forward() * 0.1, 0.8 if hv < 6.0 else 1.1)
		else:
			Fx.dust(global_position - forward() * 0.2, 2, 0.34, 0.5, Color(0.62, 0.58, 0.52, 0.22))
	_step_pos = ph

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
	if w.get("ranged", false) and titan_time <= 0.0:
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
	if titan_time > 0.0:
		_titan_hit(base, tilt)
		return
	# heavy overhead blows crack the ground in front of the hero
	if is_heavy and not w["heavy"][0].contains("Spin") and not String(w.get("kind", "")).contains("Staff"):
		Fx.quake(global_position + forward() * min(1.6, w["reach"] * 0.7), 2.3, Color(1.0, 0.75, 0.4), 0.55)
	var arc: float = w["arc"]
	if is_heavy and w["heavy"][0].contains("Spin"):
		arc = 360.0
	Fx.slash(global_position + Vector3(0, 1.05, 0), facing, w["reach"] * 0.95, tilt, col, combo_index % 2 == 1)
	if arc >= 360.0:
		Fx.slash(global_position + Vector3(0, 1.0, 0), facing + PI, w["reach"] * 0.95, 0.0, col)
	if melee_sweep(w["reach"], arc, base, is_heavy) > 0:
		_maybe_thunder(is_heavy, combo_index % w["combo"].size() == w["combo"].size() - 1)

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
		var at: Vector3 = e.global_position + Vector3(0, 1.0 * e.scale_factor, 0) - to.normalized() * e.body_radius * 0.8
		Fx.impact(at, Color(1.0, 0.85, 0.6) if result != "blocked" else Color(0.8, 0.85, 1.0), heavy or crit)
		hits += 1
	# the same blow hits the scenery: chop trees, crack rocks, cut bushes, smash crates
	if game.world and game.world.destruct:
		var props: int = game.world.destruct.strike(global_position, fwd, reach, arc, 6 if titan_time > 0.0 else (2 if heavy else 1))
		if props > 0 and hits == 0:
			Fx.hit_stop(0.025, 0.4)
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
	Fx.dust(global_position, 7, 0.6, 1.6)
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
	# every art opens with a beat: power drawn in, a flash of light, a short slow-down
	var col: Color = w["color"]
	Fx.charge(global_position + Vector3(0, 0.2, 0), col, 30, 1.6, 0.4)
	Fx.flash(global_position + Vector3(0, 1.2, 0), col, 2.2, 0.16)
	Fx.ring(global_position, 2.4, 0.2, Color(col, 0.9))
	Fx.light_flash(global_position + Vector3(0, 1.5, 0), col, 5.0, 0.45, 8.0)
	Fx.slow_mo(0.2, 0.45)
	if cam and cam.has_method("punch"):
		cam.punch(-7.0)
	Fx.shake(0.5, 0.2)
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
				if int(art_tick * 60.0) % 4 == 0:
					Fx.dust(global_position, 4, 0.55, 1.0)
					Fx.streaks(global_position + Vector3(0, 1.0, 0), w["color"], 4, 4.0, 0.7)
			else:
				velocity.x = 0
				velocity.z = 0
				if art_hits == 0:
					art_hits = 1
					Fx.slash(global_position + Vector3(0, 1.05, 0), facing, 3.6, 0.0, Color(1, 0.95, 0.6))
					Fx.slash(global_position + Vector3(0, 1.05, 0), facing + PI, 3.6, 0.0, Color(1, 0.95, 0.6))
					Fx.slash(global_position + Vector3(0, 1.2, 0), facing + PI * 0.5, 3.2, 1.0, Color(1, 0.9, 0.5))
					Fx.blast(global_position, Color(1.0, 0.88, 0.5), 4.2)
					Fx.quake(global_position, 4.0, Color(1.0, 0.8, 0.4), 0.9)
					Fx.hit_stop(0.09, 0.05)
					Fx.shake(1.1, 0.3)
					melee_sweep(3.6, 360.0, 62.0 * dm, true)
		"greatsword":
			velocity.x = dir.x * 2.5
			velocity.z = dir.z * 2.5
			if art_tick >= 0.25 * (art_hits + 1):
				art_hits += 1
				Fx.slash(global_position + Vector3(0, 1.0, 0), facing + art_hits * 2.1, 3.2, 0.0, w["color"])
				Fx.dust(global_position, 5, 0.8, 2.4)
				Fx.streaks(global_position + Vector3(0, 0.9, 0), w["color"], 8, 9.0, 0.6)
				if art_hits % 3 == 0:
					Fx.shockwave(global_position, 3.4, w["color"])
					Fx.debris(global_position, 6, 6.0)
					Fx.shake(0.5, 0.15)
				melee_sweep(3.2, 360.0, 19.0 * dm, art_hits % 3 == 0)
		"staff":
			velocity.x = 0
			velocity.z = 0
			if art_tick < 0.5 and int(art_tick * 60.0) % 9 == 0:
				Fx.charge(global_position + Vector3(0, 0.1, 0), Color(0.45, 0.8, 1.0), 14, 2.4, 0.45)
			if art_tick >= 0.55 and art_hits == 0:
				art_hits = 1
				Fx.blast(global_position, Color(0.45, 0.8, 1.0), 7.0)
				Fx.sparks(global_position + Vector3(0, 1, 0), Color(0.5, 0.85, 1.0), 40, 9.0, 0.3)
				Fx.slow_mo(0.18, 0.4)
				Fx.shake(1.2, 0.35)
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
				Fx.streaks(global_position + Vector3(0, 1.0, 0) + forward() * 1.0, w["color"], 6, 8.0, 0.5)
				if art_hits == 5:
					# the storm ends on a crossing double cut
					Fx.slash(global_position + Vector3(0, 1.1, 0), facing, 3.0, 1.1, Color(1, 1, 0.85))
					Fx.slash(global_position + Vector3(0, 1.1, 0), facing, 3.0, -1.1, Color(1, 1, 0.85), true)
					Fx.blast(global_position + forward() * 1.2, w["color"], 3.6)
					Fx.quake(global_position + forward() * 1.2, 3.6, w["color"], 0.9)
					Fx.hit_stop(0.08, 0.05)
				melee_sweep(2.6, 140.0, 17.0 * dm, art_hits == 5)
	if action_time <= 0.0:
		state = S.MOVE

# ---------------- powers (bought in the shop) ----------------

## Thor strike: now and then a hit calls a bolt down from the sky onto the enemy struck,
## with a blinding flash, a thunderclap and cracked ground. More likely on heavy blows
## and combo finishers; never more than once every 2.5 seconds.
var _thunder_cd := 0.0
func _maybe_thunder(heavy: bool, finisher: bool) -> void:
	if _thunder_cd > 0.0:
		return
	var chance := 0.12 + (0.3 if heavy else 0.0) + (0.2 if finisher else 0.0)
	if titan_time > 0.0:
		chance += 0.15
	if randf() > chance:
		return
	var tgt: Node3D = null
	var best := 1e9
	for e in game.enemies:
		if e.alive:
			var d: float = e.global_position.distance_to(global_position + forward() * 1.5)
			if d < 4.5 and d < best:
				best = d
				tgt = e
	if tgt == null:
		return
	_thunder_cd = 2.5
	var spot: Vector3 = tgt.global_position
	Fx.thunder_strike(spot, 1.0)
	Fx.stars(spot + Vector3(0, 1.2, 0), 8, 6.0, 0.4)
	tgt.take_damage(40.0 * damage_mult(), spot + Vector3(0, 5, 0), true, 120.0, true)
	for e in game.enemies:
		if e != tgt and e.alive and e.global_position.distance_to(spot) < 2.6:
			e.take_damage(18.0 * damage_mult(), spot, false, 40.0)

## Titan Blade: a transformation. Time slows, the screen darkens behind a cut-in banner,
## the hero raises their weapon and it grows into a giant sword of light that they hold
## for TITAN_TIME seconds: every swing becomes a huge sweeping cut, heavy blows crack the
## ground, and the power ends with a final spinning slash.
const TITAN_TIME := 9.0
var titan_time := 0.0
var titan_blade: Node3D

func _titan_blade(_pm: float, col: Color) -> void:
	if titan_time > 0.0:
		titan_time = TITAN_TIME
		return
	action_time = 1.1
	iframes = 1.6
	velocity = Vector3.ZERO
	_anim("Spellcast_Raise" if ap.has_animation("Spellcast_Raise") else "Use_Item", 0.05, 0.9, true)
	game.power_freeze(1.6)
	Sfx.play("power")
	# grow the blade in the sword hand
	for n in ALL_MESH_WEAPONS:
		var m := model.find_child(n, true, false)
		if m:
			m.visible = false
	if staff_node:
		staff_node.visible = false
	var slot := model.find_child("handslot_r", true, false)
	titan_blade = _titan_mesh(col)
	slot.add_child(titan_blade)
	var k: float = 0.5 / max(0.001, slot.global_transform.basis.get_scale().x)
	titan_blade.scale = Vector3.ONE * k * 0.05
	var tw := titan_blade.create_tween()
	tw.set_ignore_time_scale(true)
	tw.tween_interval(0.25)
	tw.tween_property(titan_blade, "scale", Vector3.ONE * k, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	# stars burst and then hang in the frozen air around the hero
	Fx.stars(global_position + Vector3(0, 1.8, 0), 16, 5.0, 0.5)
	if trail_main:
		trail_main.bind(titan_blade, col, 0.12)
	titan_time = TITAN_TIME + 1.6
	# the transformation ends with a full spin cut around the hero
	get_tree().create_timer(1.65, true, false, true).timeout.connect(func():
		if alive and titan_time > 0.0:
			_titan_spin())

func _titan_spin() -> void:
	var col: Color = Shop.POWERS["titan"]["color"]
	_anim("2H_Melee_Attack_Spin", 0.05, 1.5, true)
	state = S.ITEM
	action_time = 0.55
	Fx.slash(global_position + Vector3(0, 1.1, 0), facing, 5.8, 0.0, col)
	Fx.slash(global_position + Vector3(0, 1.1, 0), facing + PI, 5.8, 0.0, col)
	Fx.shockwave(global_position, 6.0, col)
	Fx.stars(global_position + Vector3(0, 1.0, 0), 18, 8.0, 0.5)
	Fx.shake(1.0, 0.35)
	Sfx.play("swing")
	melee_sweep(5.8, 360.0, w["heavy_dmg"] * damage_mult() * 1.6, true)

## Titan swings: the normal combo, but with a huge reach and arc, stars on every hit.
func _titan_hit(base: float, tilt: float) -> void:
	var col: Color = Shop.POWERS["titan"]["color"]
	var reach := 5.4
	var arc := 360.0 if is_heavy else 210.0
	var mirror := combo_index % 2 == 1
	Fx.slash(global_position + Vector3(0, 1.1, 0), facing, reach, tilt, col, mirror)
	Fx.slash(global_position + Vector3(0, 1.0, 0), facing, reach * 0.75, tilt, Color(1, 1, 0.92), mirror)
	if is_heavy:
		Fx.slash(global_position + Vector3(0, 1.0, 0), facing + PI, reach, 0.0, col)
		Fx.quake(global_position + forward() * 3.0, 4.8, col, 1.25)
	else:
		Fx.streaks(global_position + Vector3(0, 1.1, 0) + forward() * 2.0, col, 10, 11.0, 0.7)
		Fx.shake(0.55, 0.18)
	var hits := melee_sweep(reach, arc, base * 1.9, true)
	if hits > 0:
		_maybe_thunder(is_heavy, combo_index % 3 == 2)
		Fx.stars(global_position + Vector3(0, 1.2, 0) + forward() * 2.5, 4 + hits * 3, 7.0, 0.45)
		Fx.hit_stop(0.07, 0.04)

func _titan_tick(delta: float) -> void:
	if titan_time <= 0.0:
		return
	titan_time -= delta
	game.hud.titan_bar(min(1.0, titan_time / TITAN_TIME))
	if titan_time <= 0.0 or not alive:
		titan_time = 0.0
		game.hud.titan_bar(0.0)
		if is_instance_valid(titan_blade):
			Fx.stars(titan_blade.global_position + Vector3(0, 1.0, 0), 14, 5.0, 0.4)
			Fx.flash(titan_blade.global_position + Vector3(0, 1.0, 0), Shop.POWERS["titan"]["color"], 1.6, 0.18)
			var b := titan_blade
			var tw := b.create_tween()
			tw.tween_property(b, "scale", b.scale * Vector3(0.02, 1.1, 0.02), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_callback(func():
				b.queue_free()
				equip(weapon_id))
		titan_blade = null

const TITAN_MODEL := "res://assets/weapons/titan_dawnbreaker.glb"
var _titan_aura: Shader
## The Dawnbreaker (modelled in Blender, tools/blender_swords.py): hilt at the origin,
## blade along +Y. A soft additive halo and a warm light make it read as a sword of light.
func _titan_mesh(col: Color) -> Node3D:
	var root: Node3D = load(TITAN_MODEL).instantiate()
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _titan_aura == null:
		_titan_aura = Shader.new()
		_titan_aura.code = """shader_type spatial;
render_mode unshaded, blend_add, cull_back, depth_draw_never;
uniform vec4 glow : source_color;
void fragment() {
	float f = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.2);
	ALBEDO = glow.rgb * 1.6;
	ALPHA = f * 0.45;
}"""
	var aura := CapsuleMesh.new()
	aura.radius = 0.75
	aura.height = 7.6
	var am := ShaderMaterial.new()
	am.shader = _titan_aura
	am.set_shader_parameter("glow", col)
	aura.material = am
	var ai := MeshInstance3D.new()
	ai.mesh = aura
	ai.position = Vector3(0, 4.1, 0)
	ai.scale = Vector3(1.0, 1.0, 0.35)
	ai.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(ai)
	var light := OmniLight3D.new()
	light.light_color = col
	light.light_energy = 3.0
	light.omni_range = 8.0
	light.position = Vector3(0, 3.5, 0)
	root.add_child(light)
	return root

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
		"titan":
			_titan_blade(pm, col)
		"lightning":
			var targets: Array = game.enemies.filter(func(e): return e.alive and e.global_position.distance_to(global_position) < 14.0)
			targets.sort_custom(func(a, b): return a.global_position.distance_to(global_position) < b.global_position.distance_to(global_position))
			var n := 0
			for e in targets.slice(0, 3):
				n += 1
				var tgt: Node3D = e
				get_tree().create_timer(0.12 * n).timeout.connect(func():
					if is_instance_valid(tgt) and tgt.alive:
						Fx.thunder_strike(tgt.global_position, 1.0 if n == 1 else 0.6)
						tgt.take_damage(48.0 * pm, tgt.global_position + Vector3(0, 0, 0.1), true, 80.0, true)
						tgt.stagger(0.8))
			if n == 0:
				Fx.thunder_strike(global_position + forward() * 4.0, 1.0)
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
			Fx.heal_plus(global_position + Vector3(0, 1.0, 0), 14, 1.2)
			Fx.ring(global_position, 2.5, 0.4, Color(col, 0.7))
			Sfx.play("heal")
		"meteor":
			var tgt := _best_target(16.0)
			var spot: Vector3 = tgt.global_position if tgt else global_position + forward() * 6.0
			Fx.meteor(spot, 0.9, func():
				Fx.quake(spot, 5.5, col, 1.3)
				Sfx.play("slam")
				for e in game.enemies:
					if e.alive and e.global_position.distance_to(spot) < 5.5 + e.body_radius:
						e.take_damage(110.0 * pm, spot, true, 250.0, true)
						e.knockback((e.global_position - spot).normalized() * 10.0))
			Sfx.play("power")
	if id != "titan":
		game.show_toast(Shop.POWERS[id]["name"].to_upper())
	return true

func _tick_powers(delta: float) -> void:
	power_cd = max(0.0, power_cd - delta)
	_titan_tick(delta)
	_thunder_cd -= delta
	if _regen_time > 0.0 and alive:
		var before := _regen_time
		_regen_time -= delta
		hp = min(max_hp, hp + _regen * delta)
		if fmod(before, 0.75) < fmod(_regen_time, 0.75):
			Fx.heal_plus(global_position + Vector3(0, 1.0, 0), 4, 0.7)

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
			Fx.heal_plus(global_position + Vector3(0, 1.0, 0), 10)
			Fx.sparks(global_position + Vector3(0, 1.0, 0), Color(0.4, 1.0, 0.5), 14, 2.5, 0.2)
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
			Fx.heal_plus(global_position + Vector3(0, 1.0, 0), 12, 1.0)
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
