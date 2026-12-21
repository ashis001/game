extends Node3D

const HoleActorScript = preload("res://scripts/hole_actor.gd")
const EdiblePropScript = preload("res://scripts/edible_prop.gd")
const VisualFX = preload("res://scripts/visual_fx.gd")

signal hud_updated(data: Dictionary)
signal round_finished(summary: Dictionary)
signal floating_event(text: String, color: Color)

const ARENA_HALF := 28.0
const ROUND_SECONDS := 60.0
const MAX_PROPS := 76
const MAX_BOOSTS := 3
const SAVE_PATH := "user://save.cfg"

const SKINS := [
	{"name": "Cyber Cyan", "color": Color(0.16, 0.88, 1.0), "cost": 0},
	{"name": "Solar Gold", "color": Color(1.0, 0.82, 0.16), "cost": 80},
	{"name": "Lava Core", "color": Color(1.0, 0.32, 0.22), "cost": 160},
	{"name": "Galaxy Neon", "color": Color(0.76, 0.35, 1.0), "cost": 260},
]

@onready var camera_rig: Camera3D = $CameraRig

var player: HoleActorScript
var rivals: Array = []
var props: Array = []

var _props_root: Node3D
var _holes_root: Node3D
var _popups_root: Node3D
var _clouds: Array = []

var _running := false
var _attract_mode := true
var _time_left := ROUND_SECONDS
var _last_second_int := 60
var _frenzy_triggered := false
var _combo := 0
var _best_combo := 0
var _combo_timer := 0.0

var _best_score := 0
var _coins := 0
var _wins := 0
var _unlocked_skins: Array = [0]
var _selected_skin := 0

var _dragging := false
var _drag_origin := Vector2.ZERO
var _drag_current := Vector2.ZERO
var _drag_vec := Vector2.ZERO
var _ai_targets := {}
var _bonk_popup_cd := 0.0


func _ready() -> void:
	_load_save()
	_build_environment_and_toy_town()
	_props_root = Node3D.new()
	_props_root.name = "Props"
	add_child(_props_root)

	_holes_root = Node3D.new()
	_holes_root.name = "Holes"
	add_child(_holes_root)

	_popups_root = Node3D.new()
	_popups_root.name = "Popups3D"
	add_child(_popups_root)

	_spawn_holes()
	_apply_selected_skin()
	_populate_toy_town_props()
	camera_rig.target = player
	_emit_hud()


func start_round() -> void:
	AudioManager.ensure_music_started()
	AudioManager.set_music_intensity(false)
	_running = true
	_attract_mode = false
	_time_left = ROUND_SECONDS
	_last_second_int = int(ROUND_SECONDS)
	_frenzy_triggered = false
	_combo = 0
	_best_combo = 0
	_combo_timer = 0.0
	_dragging = false
	_drag_vec = Vector2.ZERO
	_ai_targets.clear()

	for p in props:
		if is_instance_valid(p):
			p.queue_free()
	props.clear()
	_populate_toy_town_props()

	player.global_position = Vector3(0, 0, 7)
	player.reset_stats()
	_apply_selected_skin()
	var rival_spawns := [Vector3(-15, 0, -13), Vector3(15, 0, -13), Vector3(0, 0, -19)]
	for i in rivals.size():
		rivals[i].global_position = rival_spawns[i % rival_spawns.size()]
		rivals[i].reset_stats()

	camera_rig.set_zoom_factor(1.0)
	camera_rig.set_boost_fov(false)
	_emit_hud()


func trigger_player_dash() -> void:
	if not _running or not is_instance_valid(player):
		return
	if player.trigger_dash():
		AudioManager.play_dash()
		camera_rig.add_trauma(0.14)


func select_or_buy_skin(idx: int) -> bool:
	if idx < 0 or idx >= SKINS.size():
		return false
	if idx in _unlocked_skins:
		_selected_skin = idx
		_apply_selected_skin()
		_save_data()
		return true
	var cost: int = SKINS[idx]["cost"]
	if _coins >= cost:
		_coins -= cost
		_unlocked_skins.append(idx)
		_selected_skin = idx
		_apply_selected_skin()
		_save_data()
		return true
	return false


func get_meta_state() -> Dictionary:
	return {
		"best_score": _best_score,
		"coins": _coins,
		"wins": _wins,
		"unlocked_skins": _unlocked_skins,
		"selected_skin": _selected_skin,
		"skins": SKINS,
	}


func _unhandled_input(event: InputEvent) -> void:
	if not _running:
		return
	if event.is_action_pressed("dash"):
		trigger_player_dash()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		trigger_player_dash()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		_drag_origin = event.position
		_drag_current = event.position
		if not _dragging:
			_drag_vec = Vector2.ZERO
	elif event is InputEventMouseMotion and _dragging:
		_update_drag(event.position)
	elif event is InputEventScreenTouch:
		_dragging = event.pressed
		_drag_origin = event.position
		_drag_current = event.position
		if not _dragging:
			_drag_vec = Vector2.ZERO
	elif event is InputEventScreenDrag and _dragging:
		_update_drag(event.position)


func _update_drag(pos: Vector2) -> void:
	_drag_current = pos
	var delta_px: Vector2 = pos - _drag_origin
	var dist := delta_px.length()
	if dist > 90.0:
		# Floating/re-centering virtual stick for instant direction reversals
		_drag_origin = pos - delta_px.normalized() * 90.0
		delta_px = pos - _drag_origin
		dist = 90.0
	if dist > 8.0:
		var mag := clampf(dist / 90.0, 0.25, 1.0)
		_drag_vec = delta_px.normalized() * mag
	else:
		_drag_vec = Vector2.ZERO


func _process(delta: float) -> void:
	for cl in _clouds:
		if is_instance_valid(cl):
			cl.position.x += delta * 1.1
			if cl.position.x > 46.0:
				cl.position.x = -46.0


func _physics_process(delta: float) -> void:
	if _bonk_popup_cd > 0.0:
		_bonk_popup_cd -= delta

	if _attract_mode:
		_move_ai_hole(player, delta)
		_move_rivals(delta)
		_process_suction(delta)
		_replenish_props()
		return

	if not _running:
		return

	_time_left = maxf(_time_left - delta, 0.0)
	var sec_int := ceili(_time_left)
	if sec_int < _last_second_int:
		_last_second_int = sec_int
		if sec_int == 15 and not _frenzy_triggered:
			_trigger_frenzy()
		if sec_int <= 5 and sec_int > 0:
			AudioManager.play_tick(sec_int <= 3)

	if _combo_timer > 0.0:
		_combo_timer -= delta
		if _combo_timer <= 0.0:
			_combo = 0

	_move_player(delta)
	_move_rivals(delta)
	_process_suction(delta)
	_process_hole_vs_hole()
	_update_leader_and_relations()
	_replenish_props()

	var is_super := player.boost_timer > 0.0 or player.fever_timer > 0.0
	camera_rig.set_zoom_factor(1.0 + (player.radius - 1.0) * 0.42)
	camera_rig.set_boost_fov(is_super)
	_emit_hud()

	if _time_left <= 0.0:
		_finish_round()


func _trigger_frenzy() -> void:
	_frenzy_triggered = true
	AudioManager.set_music_intensity(true)
	AudioManager.play_boost()
	floating_event.emit("FRENZY TIME! BONUS ORBS!", Color(1.0, 0.85, 0.2))
	for i in 3:
		_spawn_prop_of_kind(EdiblePropScript.Kind.MAGNET_BOOST, _random_arena_pos(4.0))
	for i in 8:
		_spawn_prop_of_kind(EdiblePropScript.Kind.DONUT, _random_arena_pos(4.0))


func _move_player(delta: float) -> void:
	var dir := Vector3.ZERO
	var key_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if key_vec.length() > 0.08:
		dir = Vector3(key_vec.x, 0.0, key_vec.y)
	elif _drag_vec.length() > 0.08:
		dir = Vector3(_drag_vec.x, 0.0, _drag_vec.y)

	var speed := player.get_effective_speed()
	player.velocity = player.velocity.lerp(dir * speed, 1.0 - exp(-13.0 * delta))
	player.global_position += player.velocity * delta
	_clamp_to_arena(player)


func _move_rivals(delta: float) -> void:
	for r in rivals:
		if r.is_respawning:
			continue
		_move_ai_hole(r, delta)


func _move_ai_hole(hole: HoleActorScript, delta: float) -> void:
	var dir := Vector3.ZERO
	var all := _all_holes()

	# 1. Flee from larger predators (wall-aware)
	var threat: HoleActorScript = null
	var threat_dist := 9999.0
	for other in all:
		if other == hole or other.is_respawning:
			continue
		var danger_range: float = 7.0 + other.radius * 1.8
		var d: float = hole.global_position.distance_to(other.global_position)
		if other.radius > hole.radius * 1.15 and d < danger_range and d < threat_dist:
			threat = other
			threat_dist = d

	if threat != null:
		dir = (hole.global_position - threat.global_position)
		dir.y = 0.0
		if threat_dist < 5.5 and hole.dash_cooldown <= 0.0:
			hole.trigger_dash()
		# Steer away from walls so AI doesn't pin itself in corners
		if absf(hole.global_position.x) > ARENA_HALF - 5.0:
			dir.x -= signf(hole.global_position.x) * 1.4
		if absf(hole.global_position.z) > ARENA_HALF - 5.0:
			dir.z -= signf(hole.global_position.z) * 1.4
	else:
		# 2. Hunt smaller holes within 15m using lead prediction
		var prey: HoleActorScript = null
		var prey_dist := 15.0
		for other in all:
			if other == hole or other.is_respawning or other.spawn_shield > 0.0:
				continue
			if hole.radius > other.radius * 1.15:
				var d: float = hole.global_position.distance_to(other.global_position)
				if d < prey_dist:
					prey_dist = d
					prey = other

		if prey != null:
			var lead_pos: Vector3 = prey.global_position + prey.velocity * 0.3
			dir = lead_pos - hole.global_position
			dir.y = 0.0
			if prey_dist < 6.0 and hole.dash_cooldown <= 0.0:
				hole.trigger_dash()
		else:
			# 3. Utility-scored prop / boost orb search
			var raw_target: Variant = _ai_targets.get(hole, null)
			var target: Node3D = raw_target if is_instance_valid(raw_target) else null
			if target == null or (target is EdiblePropScript and (target.is_being_swallowed or target.required_radius > hole.radius)):
				target = _find_best_prop_for(hole)
				_ai_targets[hole] = target
			if is_instance_valid(target):
				dir = target.global_position - hole.global_position
				dir.y = 0.0

	if dir.length() > 0.1:
		dir = dir.normalized()
	var spd := hole.get_effective_speed() * (0.92 if not hole.is_player else 0.95)
	hole.velocity = hole.velocity.lerp(dir * spd, 1.0 - exp(-9.0 * delta))
	hole.global_position += hole.velocity * delta
	_clamp_to_arena(hole)


func _find_best_prop_for(hole: HoleActorScript) -> EdiblePropScript:
	var best: EdiblePropScript = null
	var best_score := -9999.0
	for p in props:
		if not is_instance_valid(p) or p.is_being_swallowed:
			continue
		if p.required_radius <= hole.radius:
			var d := hole.global_position.distance_to(p.global_position)
			var val := float(p.points) * (2.5 if p.is_boost else 1.0)
			var util := val / (d + 2.5)
			if util > best_score:
				best_score = util
				best = p
	return best


func _process_suction(delta: float) -> void:
	var all_holes := _all_holes()
	for p in props:
		if not is_instance_valid(p) or p.is_being_swallowed:
			continue
		for h in all_holes:
			if h.is_respawning:
				continue
			var diff := Vector2(p.global_position.x - h.global_position.x, p.global_position.z - h.global_position.z)
			var dist := diff.length()
			if p.required_radius > h.radius:
				# Gentle bonk feedback when player bumps an oversized prop
				if h == player and _running and dist < h.radius * 0.92:
					var push := diff.normalized() if dist > 0.01 else Vector2(0, 1)
					h.global_position.x -= push.x * 5.0 * delta
					h.global_position.z -= push.y * 5.0 * delta
					if p.play_bonk():
						AudioManager.play_bonk()
						if _bonk_popup_cd <= 0.0:
							_bonk_popup_cd = 0.85
							_spawn_world_popup(p.global_position + Vector3(0, 1.8, 0), "TOO BIG!", Color(1.0, 0.45, 0.4))
				continue

			var mag_r: float = h.get_magnet_radius()
			if dist <= h.radius * 0.74:
				p.begin_suction(h)
				break
			elif dist <= mag_r:
				var pull_speed: float = 7.0 + (1.0 - dist / mag_r) * 11.5
				p.pull_toward(h.global_position, pull_speed, delta)


func _process_hole_vs_hole() -> void:
	var all_holes := _all_holes()
	for i in all_holes.size():
		var a: HoleActorScript = all_holes[i]
		if a.is_respawning or a.spawn_shield > 0.0:
			continue
		for j in all_holes.size():
			if i == j:
				continue
			var b: HoleActorScript = all_holes[j]
			if b.is_respawning or b.spawn_shield > 0.0:
				continue
			if a.radius > b.radius * 1.15:
				var dist := Vector2(a.global_position.x - b.global_position.x, a.global_position.z - b.global_position.z).length()
				if dist < a.radius * 0.74:
					a.swallow_rival(b)
					if a == player:
						_combo += 1
						if _combo > _best_combo:
							_best_combo = _combo
						_combo_timer = 2.0
						AudioManager.play_takedown()
						camera_rig.add_trauma(0.55)
						camera_rig.trigger_hit_stop(0.06, 0.08)
						_spawn_world_popup(b.global_position + Vector3(0, 1.5, 0), "+350!", Color(1.0, 0.88, 0.2))
						floating_event.emit("RIVAL SWALLOWED! +350", Color(1.0, 0.85, 0.2))


func _update_leader_and_relations() -> void:
	var all := _all_holes()
	var leader: HoleActorScript = player
	for h in all:
		if h.score > leader.score:
			leader = h
	for h in all:
		h.set_is_leader(h == leader)
		if h != player:
			if h.radius > player.radius * 1.15:
				h.set_relation_to_player(-1)
			elif player.radius > h.radius * 1.15:
				h.set_relation_to_player(1)
			else:
				h.set_relation_to_player(0)


func _on_prop_swallowed(prop: EdiblePropScript, by_hole: Node3D) -> void:
	props.erase(prop)
	if not (by_hole is HoleActorScript):
		return
	var hole := by_hole as HoleActorScript

	var combo_mult := 1.0
	if hole == player and _running:
		_combo += 1
		if _combo > _best_combo:
			_best_combo = _combo
		_combo_timer = 2.0
		combo_mult = 1.0 + minf(float(_combo - 1), 10.0) * 0.15

	var gained := hole.add_growth(prop.mass_gain, prop.points, prop.is_boost, combo_mult)
	hole.play_swallow_gulp(prop.primary_color, prop.tier >= 3)

	if hole == player and _running:
		var is_big := prop.tier >= 3
		var popup_col := Color(1.0, 0.88, 0.25) if (player.boost_timer > 0.0 or player.fever_timer > 0.0) else prop.primary_color.lightened(0.25)
		_spawn_world_popup(prop.global_position + Vector3(0, 1.0, 0), "+%d" % gained, popup_col)

		if prop.is_boost:
			AudioManager.play_boost()
			camera_rig.add_trauma(0.22)
			floating_event.emit("MEGA MAGNET! 2x SCORE", Color(1.0, 0.88, 0.2))
		else:
			AudioManager.play_swallow(_combo, is_big)
			camera_rig.add_trauma(0.18 if is_big else 0.02)
			if prop.tier >= 5:
				camera_rig.trigger_hit_stop(0.035, 0.15)
			if _combo >= 10 and _combo % 10 == 0:
				player.activate_fever()
				AudioManager.play_boost()
				floating_event.emit("FEVER MODE! SPEED BOOST & 2x SCORE!", Color(1.0, 0.45, 0.95))
			elif _combo >= 4 and _combo % 4 == 0:
				floating_event.emit("COMBO x%d! (%.1fx)" % [_combo, combo_mult], Color(0.35, 0.95, 1.0))


func _on_hole_tier_up(hole: HoleActorScript, new_tier: int) -> void:
	if hole == player and _running:
		AudioManager.play_tier_up()
		camera_rig.add_trauma(0.35)
		var unlock_txt := ""
		if new_tier - 1 < HoleActorScript.TIER_UNLOCK_NAMES.size():
			unlock_txt = HoleActorScript.TIER_UNLOCK_NAMES[new_tier - 1]
		var msg := "LV.%d! EAT %s" % [new_tier, unlock_txt] if unlock_txt != "" else "SIZE UP! LV.%d" % new_tier
		floating_event.emit(msg, Color(0.4, 1.0, 0.6))


func _on_hole_eliminated(victim: HoleActorScript, _killer: HoleActorScript) -> void:
	if victim == player and _running:
		AudioManager.play_eliminated()
		camera_rig.add_trauma(0.55)
		floating_event.emit("SWALLOWED! RESPAWNING...", Color(1.0, 0.4, 0.45))
	await get_tree().create_timer(1.8).timeout
	if is_instance_valid(victim):
		victim.respawn_at(_find_safe_spawn_pos())


func _find_safe_spawn_pos() -> Vector3:
	var best := _random_arena_pos(4.5)
	var best_min_d := 0.0
	for i in 8:
		var cand := _random_arena_pos(4.5)
		var min_d := 999.0
		for h in _all_holes():
			if not h.is_respawning:
				min_d = minf(min_d, cand.distance_to(h.global_position))
		if min_d > best_min_d:
			best_min_d = min_d
			best = cand
	return best


func _finish_round() -> void:
	_running = false
	_dragging = false
	_drag_vec = Vector2.ZERO
	AudioManager.set_music_intensity(false)
	AudioManager.play_finish()

	var is_new_best := player.score > _best_score
	if is_new_best:
		_best_score = player.score

	var lb := _get_leaderboard()
	var rank := 1
	for idx in lb.size():
		if lb[idx]["is_player"]:
			rank = idx + 1
			break
	if rank == 1:
		_wins += 1

	var coins_earned := maxi(10, player.score / 25 + (30 if rank == 1 else 0))
	_coins += coins_earned
	_save_data()

	round_finished.emit({
		"score": player.score,
		"rank": rank,
		"props_eaten": player.props_eaten,
		"max_tier": player.tier,
		"best_combo": _best_combo,
		"best_score": _best_score,
		"is_new_best": is_new_best,
		"coins_earned": coins_earned,
		"total_coins": _coins,
	})


func _spawn_world_popup(pos: Vector3, txt: String, col: Color) -> void:
	if not is_instance_valid(_popups_root):
		return
	var lbl := Label3D.new()
	lbl.text = txt
	lbl.position = pos
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.fixed_size = true
	lbl.pixel_size = 0.0024
	lbl.font_size = 38
	lbl.outline_size = 10
	lbl.modulate = col
	lbl.scale = Vector3.ONE * 0.4
	_popups_root.add_child(lbl)

	var tw := create_tween().set_parallel(true)
	tw.tween_property(lbl, "position:y", pos.y + 1.9, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "scale", Vector3.ONE * 1.1, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(lbl, "modulate:a", 0.0, 0.25)
	tw.chain().tween_callback(lbl.queue_free)


func _spawn_holes() -> void:
	player = HoleActorScript.new()
	player.display_name = "YOU"
	player.is_player = true
	player.ring_color = SKINS[0]["color"]
	player.position = Vector3(0, 0, 7)
	player.tier_up.connect(_on_hole_tier_up)
	player.eliminated.connect(_on_hole_eliminated)
	_holes_root.add_child(player)

	var rival_defs := [
		["BLAZE", Color(1.0, 0.42, 0.28)],
		["NOVA", Color(0.82, 0.42, 1.0)],
		["MINT", Color(0.35, 0.92, 0.55)],
	]
	for rd in rival_defs:
		var r := HoleActorScript.new()
		r.display_name = rd[0]
		r.is_player = false
		r.ring_color = rd[1]
		r.eliminated.connect(_on_hole_eliminated)
		_holes_root.add_child(r)
		rivals.append(r)


func _apply_selected_skin() -> void:
	if is_instance_valid(player) and _selected_skin < SKINS.size():
		player.set_skin_color(SKINS[_selected_skin]["color"])


func _populate_toy_town_props() -> void:
	# Center Mega Golden Tower (Tier 6 endgame prize!)
	_spawn_prop_of_kind(EdiblePropScript.Kind.TOWER, Vector3(0, 0, 0))

	# 4 ASMR lines of cones/crates along the cross-roads for instant early-game chain sweeps
	for i in range(-3, 4):
		if i != 0:
			_spawn_prop_of_kind(EdiblePropScript.Kind.CONE, Vector3(float(i) * 2.1, 0, 3.2))
			_spawn_prop_of_kind(EdiblePropScript.Kind.CRATE, Vector3(3.2, 0, float(i) * 2.1))

	# Driving toy cars along the cross-roads
	_spawn_prop_of_kind(EdiblePropScript.Kind.CAR, Vector3(-18, 0, 1.6), Vector3(1, 0, 0))
	_spawn_prop_of_kind(EdiblePropScript.Kind.CAR, Vector3(18, 0, -1.6), Vector3(-1, 0, 0))
	_spawn_prop_of_kind(EdiblePropScript.Kind.CAR, Vector3(1.6, 0, -18), Vector3(0, 0, 1))

	while props.size() < MAX_PROPS:
		_spawn_random_prop(props.size() < 34)
	for i in MAX_BOOSTS:
		_spawn_prop_of_kind(EdiblePropScript.Kind.MAGNET_BOOST, _random_arena_pos(4.0))


func _replenish_props() -> void:
	var boost_count := 0
	for p in props:
		if is_instance_valid(p) and p.is_boost:
			boost_count += 1
	if props.size() < MAX_PROPS:
		_spawn_random_prop(false)
	if boost_count < MAX_BOOSTS and randf() < 0.03:
		_spawn_prop_of_kind(EdiblePropScript.Kind.MAGNET_BOOST, _random_arena_pos(4.0))


func _spawn_random_prop(small_only: bool) -> void:
	var kind: int = EdiblePropScript.Kind.CONE
	var roll := randf()
	if small_only:
		if roll < 0.48:
			kind = EdiblePropScript.Kind.CONE
		elif roll < 0.85:
			kind = EdiblePropScript.Kind.CRATE
		else:
			kind = EdiblePropScript.Kind.DONUT
	else:
		if roll < 0.24:
			kind = EdiblePropScript.Kind.CONE
		elif roll < 0.44:
			kind = EdiblePropScript.Kind.CRATE
		elif roll < 0.56:
			kind = EdiblePropScript.Kind.DONUT
		elif roll < 0.68:
			kind = EdiblePropScript.Kind.BENCH
		elif roll < 0.82:
			kind = EdiblePropScript.Kind.CAR
		elif roll < 0.93:
			kind = EdiblePropScript.Kind.TREE
		else:
			kind = EdiblePropScript.Kind.HOUSE
	var pos := _random_arena_pos(3.0)
	if kind == EdiblePropScript.Kind.TREE or kind == EdiblePropScript.Kind.BENCH:
		# Place trees and benches inside the 4 green park quadrants
		var qx := -14.5 if randf() < 0.5 else 14.5
		var qz := -14.5 if randf() < 0.5 else 14.5
		pos = Vector3(qx + randf_range(-7.5, 7.5), 0.0, qz + randf_range(-7.5, 7.5))
	elif kind == EdiblePropScript.Kind.HOUSE:
		# Keep houses off the asphalt cross-roads
		pos.x = (1.0 if pos.x >= 0.0 else -1.0) * maxf(absf(pos.x), 5.5)
		pos.z = (1.0 if pos.z >= 0.0 else -1.0) * maxf(absf(pos.z), 5.5)
	_spawn_prop_of_kind(kind, pos)


func _spawn_prop_of_kind(kind: int, pos: Vector3, drive_dir: Vector3 = Vector3.ZERO) -> void:
	var p := EdiblePropScript.new()
	p.setup(kind, pos, drive_dir)
	p.swallowed.connect(_on_prop_swallowed)
	_props_root.add_child(p)
	props.append(p)


func _random_arena_pos(margin: float) -> Vector3:
	var limit := ARENA_HALF - margin
	return Vector3(randf_range(-limit, limit), 0.0, randf_range(-limit, limit))


func _clamp_to_arena(hole: HoleActorScript) -> void:
	var limit := ARENA_HALF - hole.radius * 0.5
	hole.global_position.x = clampf(hole.global_position.x, -limit, limit)
	hole.global_position.z = clampf(hole.global_position.z, -limit, limit)


func _all_holes() -> Array:
	var arr: Array = [player]
	arr.append_array(rivals)
	return arr


func _get_leaderboard() -> Array:
	var list := []
	for h in _all_holes():
		list.append({"name": h.display_name, "score": h.score, "is_player": h.is_player})
	list.sort_custom(func(a, b): return a["score"] > b["score"])
	return list


func _emit_hud() -> void:
	var threat_dir := Vector2.ZERO
	var has_threat := false
	for r in rivals:
		if not r.is_respawning and r.radius > player.radius * 1.15:
			var d: float = r.global_position.distance_to(player.global_position)
			if d < 12.0:
				has_threat = true
				threat_dir = Vector2(r.global_position.x - player.global_position.x, r.global_position.z - player.global_position.z).normalized()
				break

	hud_updated.emit({
		"score": player.score,
		"tier": player.tier,
		"tier_progress": player.get_tier_progress(),
		"combo": _combo,
		"combo_ratio": clampf(_combo_timer / 2.0, 0.0, 1.0),
		"time_left": _time_left,
		"boost_left": maxf(player.boost_timer, player.fever_timer),
		"dash_cd": player.dash_cooldown,
		"leaderboard": _get_leaderboard(),
		"dragging": _dragging,
		"drag_origin": _drag_origin,
		"drag_current": _drag_current,
		"has_threat": has_threat,
		"threat_dir": threat_dir,
	})


func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		_best_score = int(cfg.get_value("progress", "best_score", 0))
		_coins = int(cfg.get_value("progress", "coins", 0))
		_wins = int(cfg.get_value("progress", "wins", 0))
		_selected_skin = int(cfg.get_value("progress", "selected_skin", 0))
		var saved_skins: Variant = cfg.get_value("progress", "unlocked_skins", [0])
		if saved_skins is Array and not saved_skins.is_empty():
			_unlocked_skins = saved_skins


func _save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "best_score", _best_score)
	cfg.set_value("progress", "coins", _coins)
	cfg.set_value("progress", "wins", _wins)
	cfg.set_value("progress", "selected_skin", _selected_skin)
	cfg.set_value("progress", "unlocked_skins", _unlocked_skins)
	cfg.save(SAVE_PATH)


func _build_environment_and_toy_town() -> void:
	# Warm golden-hour key light + crisp shadow tuning
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -38.0, 0.0)
	sun.light_energy = 1.65
	sun.light_color = Color(1.0, 0.91, 0.76)
	sun.shadow_enabled = true
	sun.shadow_blur = 1.2
	sun.directional_shadow_max_distance = 85.0
	add_child(sun)

	# Cool sky fill light from opposite side for rich 3D form & color contrast
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-35.0, 142.0, 0.0)
	fill.light_energy = 0.42
	fill.light_color = Color(0.48, 0.72, 1.0)
	fill.shadow_enabled = false
	add_child(fill)

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.18, 0.48, 0.88)
	sky_mat.sky_horizon_color = Color(0.68, 0.86, 0.98)
	sky_mat.ground_bottom_color = Color(0.24, 0.34, 0.48)
	sky_mat.ground_horizon_color = Color(0.68, 0.86, 0.98)
	env.sky.sky_material = sky_mat
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.32, 0.46, 0.68)
	env.ambient_light_energy = 0.52
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_bloom = 0.18
	env.glow_intensity = 0.45
	env.fog_enabled = true
	env.fog_light_color = Color(0.72, 0.86, 0.98)
	env.fog_density = 0.0035
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	# Warm cream-stone Toy-Town sidewalk (easier on eyes, rich contrast with shadows)
	var sidewalk_mat := StandardMaterial3D.new()
	sidewalk_mat.albedo_texture = VisualFX.make_checker_texture(Color(0.92, 0.89, 0.83), Color(0.86, 0.83, 0.77), 12)
	sidewalk_mat.uv1_scale = Vector3(8, 8, 1)
	sidewalk_mat.roughness = 0.82
	_add_floor_block_mat(Vector3(0, -0.5, 0), Vector3(ARENA_HALF * 2.0 + 4.0, 1.0, ARENA_HALF * 2.0 + 4.0), sidewalk_mat)

	# 4 lush emerald-mint Park Quadrants
	var park_mat := StandardMaterial3D.new()
	park_mat.albedo_texture = VisualFX.make_checker_texture(Color(0.32, 0.74, 0.42), Color(0.27, 0.67, 0.37), 8)
	park_mat.uv1_scale = Vector3(3, 3, 1)
	park_mat.roughness = 0.86
	for qx in [-14.5, 14.5]:
		for qz in [-14.5, 14.5]:
			_add_floor_block_mat(Vector3(qx, 0.005, qz), Vector3(19.0, 0.02, 19.0), park_mat)

	# Textured asphalt cross-roads
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_texture = VisualFX.make_asphalt_texture()
	road_mat.uv1_scale = Vector3(6, 6, 1)
	road_mat.roughness = 0.9
	_add_floor_block_mat(Vector3(0, 0.01, 0), Vector3(ARENA_HALF * 2.0, 0.02, 6.2), road_mat)
	_add_floor_block_mat(Vector3(0, 0.01, 0), Vector3(6.2, 0.02, ARENA_HALF * 2.0), road_mat)

	# Distant 3D City Skyline surrounding the arena so there is no empty void
	_build_distant_skyline()

	# Yellow dashed road lane stripes
	var stripe_col := Color(1.0, 0.84, 0.22)
	for i in range(-24, 25, 4):
		if absf(float(i)) > 4.0:
			_add_floor_block(Vector3(float(i), 0.022, 0), Vector3(1.8, 0.01, 0.22), stripe_col)
			_add_floor_block(Vector3(0, 0.022, float(i)), Vector3(0.22, 0.01, 1.8), stripe_col)

	# Central Golden Plaza Ring + Zebra Crosswalks + 4 Warm Streetlamps + Clouds
	var plaza := MeshInstance3D.new()
	var plaza_mesh := CylinderMesh.new()
	plaza_mesh.top_radius = 4.6
	plaza_mesh.bottom_radius = 4.7
	plaza_mesh.height = 0.05
	plaza.mesh = plaza_mesh
	plaza.position = Vector3(0, 0.025, 0)
	var plaza_mat := StandardMaterial3D.new()
	plaza_mat.albedo_color = Color(0.96, 0.84, 0.52)
	plaza_mat.roughness = 0.45
	plaza.material_override = plaza_mat
	add_child(plaza)

	var zebra_col := Color(0.96, 0.97, 0.99)
	for s in range(-2, 3):
		_add_floor_block(Vector3(float(s) * 1.1, 0.024, 5.4), Vector3(0.55, 0.01, 1.5), zebra_col)
		_add_floor_block(Vector3(float(s) * 1.1, 0.024, -5.4), Vector3(0.55, 0.01, 1.5), zebra_col)
		_add_floor_block(Vector3(5.4, 0.024, float(s) * 1.1), Vector3(1.5, 0.01, 0.55), zebra_col)
		_add_floor_block(Vector3(-5.4, 0.024, float(s) * 1.1), Vector3(1.5, 0.01, 0.55), zebra_col)

	_build_plaza_streetlamps()
	_build_drifting_clouds()

	# Perimeter curb walls
	var wall_col := Color(0.22, 0.34, 0.55)
	var wall_len := ARENA_HALF * 2.0 + 1.5
	_add_floor_block(Vector3(0, 0.6, -ARENA_HALF - 0.5), Vector3(wall_len, 1.2, 1.0), wall_col)
	_add_floor_block(Vector3(0, 0.6, ARENA_HALF + 0.5), Vector3(wall_len, 1.2, 1.0), wall_col)
	_add_floor_block(Vector3(-ARENA_HALF - 0.5, 0.6, 0), Vector3(1.0, 1.2, wall_len), wall_col)
	_add_floor_block(Vector3(ARENA_HALF + 0.5, 0.6, 0), Vector3(1.0, 1.2, wall_len), wall_col)


func _build_plaza_streetlamps() -> void:
	var post_mat := StandardMaterial3D.new()
	post_mat.albedo_color = Color(0.18, 0.22, 0.28)
	post_mat.metallic = 0.6
	post_mat.roughness = 0.35
	var bulb_mat := StandardMaterial3D.new()
	bulb_mat.albedo_color = Color(1.0, 0.92, 0.65)
	bulb_mat.emission_enabled = true
	bulb_mat.emission = Color(1.0, 0.86, 0.45)
	bulb_mat.emission_energy_multiplier = 2.0

	for lx in [-4.2, 4.2]:
		for lz in [-4.2, 4.2]:
			var lamp := Node3D.new()
			lamp.position = Vector3(lx, 0.0, lz)
			add_child(lamp)

			var pole := MeshInstance3D.new()
			var pm := CylinderMesh.new()
			pm.top_radius = 0.10
			pm.bottom_radius = 0.16
			pm.height = 3.6
			pole.mesh = pm
			pole.material_override = post_mat
			pole.position.y = 1.8
			lamp.add_child(pole)

			var globe := MeshInstance3D.new()
			var gm := SphereMesh.new()
			gm.radius = 0.34
			gm.height = 0.68
			globe.mesh = gm
			globe.material_override = bulb_mat
			globe.position.y = 3.7
			lamp.add_child(globe)

			var light := OmniLight3D.new()
			light.position = Vector3(0, 3.7, 0)
			light.light_color = Color(1.0, 0.88, 0.62)
			light.light_energy = 1.6
			light.omni_range = 10.0
			lamp.add_child(light)


func _build_drifting_clouds() -> void:
	var cloud_mat := StandardMaterial3D.new()
	cloud_mat.albedo_color = Color(0.98, 0.99, 1.0, 0.85)
	cloud_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	cloud_mat.roughness = 0.9
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	for i in 7:
		var cl := Node3D.new()
		cl.position = Vector3(rng.randf_range(-40.0, 40.0), rng.randf_range(16.0, 22.0), rng.randf_range(-34.0, 24.0))
		add_child(cl)
		for p in 3:
			var puff := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = rng.randf_range(1.6, 2.5)
			sm.height = sm.radius * 1.3
			puff.mesh = sm
			puff.material_override = cloud_mat
			puff.position = Vector3(float(p - 1) * 1.8, rng.randf_range(-0.3, 0.4), rng.randf_range(-0.5, 0.5))
			cl.add_child(puff)
		_clouds.append(cl)


func _add_floor_block_mat(pos: Vector3, sz: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	mi.material_override = mat
	add_child(mi)


func _build_distant_skyline() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var sky_colors := [Color(0.55, 0.68, 0.84), Color(0.48, 0.60, 0.78), Color(0.62, 0.72, 0.86)]
	for side in 4:
		for i in range(-36, 37, 8):
			var h := rng.randf_range(6.0, 20.0)
			var w := rng.randf_range(4.5, 7.0)
			var offset := ARENA_HALF + 10.0 + rng.randf_range(0.0, 8.0)
			var pos := Vector3.ZERO
			match side:
				0: pos = Vector3(float(i), h * 0.5 - 0.5, -offset)
				1: pos = Vector3(float(i), h * 0.5 - 0.5, offset)
				2: pos = Vector3(-offset, h * 0.5 - 0.5, float(i))
				3: pos = Vector3(offset, h * 0.5 - 0.5, float(i))
			var col: Color = sky_colors[rng.randi() % sky_colors.size()]
			var mat := StandardMaterial3D.new()
			mat.albedo_texture = VisualFX.make_window_grid_texture(col, Color(0.85, 0.94, 1.0))
			mat.roughness = 0.75
			_add_floor_block_mat(pos, Vector3(w, h, w), mat)


func _add_floor_block(pos: Vector3, sz: Vector3, col: Color) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.85
	mi.material_override = mat
	add_child(mi)
