class_name Hero
extends Node3D
## HeroCombatController + AbilityManager for one deployed hero. Data comes from HeroData; abilities are built
## from shared combat primitives (projectiles, beams, chains, areas) owned by the battle.

var id := ""
var D: Dictionary
var model: CharModel
var battle
var alive := true
var hp := 1000.0
var max_hp := 1000.0
var field_level := 1
var target_mode := "first"
var target = null
var ult_charge := 0.0
var state := "deploy"           # deploy, idle, attack, skill, ult, move, defeated
var _state_t := 0.0
var _atk_t := 0.5
var _skill_t := 3.0
var _hurt_t := 0.0
var move_to := Vector3.ZERO
var hover := 0.0
var kills := 0
var damage_done := 0.0
var _channel: Callable
var _channel_t := 0.0
var _beam_node: MeshInstance3D
var selected := false
var _sel_ring: MeshInstance3D
var _range_ring: MeshInstance3D

# derived stats
var dmg := 10.0
var rng := 10.0
var interval := 1.0
var ult_mult := 1.0
var charge_mult := 1.0
var special := 1.0

func setup(hero_id: String, pos: Vector3, b) -> void:
	id = hero_id
	D = HeroData.HEROES[id]
	battle = b
	hover = D.get("hover", 0.0)
	model = CharModel.new()
	add_child(model)
	model.setup(id, D["color"].lightened(0.3), D["glow"], true)
	model.scale = Vector3.ONE * D["scale"]
	model.position.y = hover
	global_position = Vector3(pos.x, 0.18, pos.z)
	max_hp = D["hp"] * (1.0 + (Save.hero_level(id) - 1) * 0.05)
	hp = max_hp
	recompute()
	_make_rings()
	rotation.y = atan2(-pos.x, -pos.z)  # face the Spire's surroundings outward-ish
	rotation.y += PI
	model.play("deploy", 1.0, 0.0, true)
	_state_t = model.length("deploy")
	battle.vfx.shockwave(global_position, D["glow"], 5.0, 0.5)
	battle.vfx.burst("smoke", global_position + Vector3(0, 0.3, 0), Color(1, 1, 1), 0.7)
	get_tree().create_timer(0.25).timeout.connect(func():
		battle.vfx.impact(global_position + Vector3(0, 0.4, 0), D["glow"], 1.6)
		battle.shake(0.2))
	Audio.play("deploy", -2.0)

func recompute() -> void:
	var lv := field_level - 1
	dmg = D["damage"] * Save.stat_mult(id, "damage") * HeroData.FIELD_DMG[lv]
	rng = D["range"] * Save.stat_mult(id, "range") * HeroData.FIELD_RANGE[lv]
	interval = D["interval"] / Save.stat_mult(id, "speed")
	ult_mult = Save.stat_mult(id, "ult") * (1.0 + lv * 0.15)
	charge_mult = Save.stat_mult(id, "cooldown")
	special = Save.stat_mult(id, "special")
	if _range_ring:
		_range_ring.scale = Vector3.ONE * rng

func _make_rings() -> void:
	_sel_ring = MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(2, 2); q.orientation = PlaneMesh.FACE_Y
	_sel_ring.mesh = q
	_sel_ring.material_override = Mats.shader("res://shaders/ring.gdshader", {"color": D["glow"], "width": 0.25, "fade": 0.9})
	_sel_ring.scale = Vector3.ONE * 1.6
	_sel_ring.position.y = 0.1
	_sel_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_sel_ring)
	_range_ring = MeshInstance3D.new()
	_range_ring.mesh = q
	_range_ring.material_override = Mats.shader("res://shaders/ring.gdshader", {"color": D["glow"], "width": 0.03, "fade": 0.7})
	_range_ring.position.y = 0.12
	_range_ring.scale = Vector3.ONE * rng
	_range_ring.visible = false
	_range_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_range_ring)

func set_selected(v: bool) -> void:
	selected = v
	_range_ring.visible = v

func center() -> Vector3:
	return global_position + Vector3(0, 1.4 * D["scale"] * 0.7 + hover, 0)

func ult_ready() -> bool:
	return alive and ult_charge >= 1.0 and state in ["idle", "attack", "skill"]

# ------------------------------------------------------------------ loop

func _process(delta: float) -> void:
	if not alive:
		return
	_hurt_t -= delta
	if _hurt_t < -4.0 and hp < max_hp:
		hp = min(max_hp, hp + max_hp * 0.02 * delta)
	ult_charge = min(1.0, ult_charge + delta / 45.0 * charge_mult)
	_sel_ring.rotation.y += delta * 0.8
	if _channel.is_valid():
		_channel_t -= delta
		_channel.call(delta)
		if _channel_t <= 0.0:
			_channel = Callable()
			if _beam_node:
				_beam_node.visible = false
				_beam_node = null
	_state_t -= delta
	match state:
		"deploy", "attack", "skill", "ult", "hit":
			if target != null and (not is_instance_valid(target) or not target.alive):
				target = null
			if target != null and state != "ult":
				_turn_to(target.global_position, delta * 10.0)
			if _state_t <= 0.0:
				state = "idle"
				model.play("idle")
		"move":
			_do_move(delta)
		"idle":
			_think(delta)

func _think(delta: float) -> void:
	_atk_t -= delta
	_skill_t -= delta
	if target == null or not is_instance_valid(target) or not target.alive or _flat_dist(target.global_position) > rng + 0.5:
		target = battle.find_target(global_position, rng, target_mode, true)
	if target == null:
		return
	_turn_to(target.global_position, delta * 8.0)
	if D.has("skill") and _skill_t <= 0.0:
		_skill_t = D["skill"]["cooldown"]
		_start("skill", D["skill"]["anim"], D["skill"]["release"], _do_skill)
		return
	if _atk_t <= 0.0:
		_atk_t = interval
		var spd: float = clamp(D["interval"] / interval, 1.0, 1.6)
		_start("attack", D["attack_anim"], D["release"] / spd, _do_attack, spd)

func _flat_dist(p: Vector3) -> float:
	return Vector2(p.x - global_position.x, p.z - global_position.z).length()

func _turn_to(p: Vector3, rate: float) -> void:
	var d := p - global_position
	if Vector2(d.x, d.z).length() < 0.05:
		return
	rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), clamp(rate, 0.0, 1.0))

func _start(st: String, anim: String, release: float, fn: Callable, spd := 1.0) -> void:
	state = st
	model.play(anim, spd, 0.08, true)
	_state_t = model.length(anim) / spd
	var tgt = target
	get_tree().create_timer(release).timeout.connect(func():
		if alive and state == st:
			fn.call(tgt))

# ------------------------------------------------------------------ primary attacks

func _do_attack(tgt) -> void:
	if tgt == null or not is_instance_valid(tgt) or not tgt.alive:
		tgt = battle.find_target(global_position, rng + 1.0, target_mode, true)
		if tgt == null:
			return
	var col: Color = D["glow"]
	match D["projectile"]:
		"bolt":
			var from := model.socket_pos("hand.R", 1.4)
			battle.projectiles.fire({"kind": "bolt", "from": from, "target": tgt, "speed": D["proj_speed"], "damage": dmg, "color": col,
				"size": 0.42, "team": "hero", "source": self, "splash": 1.2})
			battle.vfx.impact(from, col, 0.5)
			Audio.play_at("bolt", from, -4.0)
		"bolt_small":
			var from2 := model.socket_pos("forearm.R", 1.4)
			for k in 3:
				get_tree().create_timer(k * 0.07).timeout.connect(func():
					if alive:
						var mult: float = D.get("air_bonus", 1.0) if (is_instance_valid(tgt) and tgt.air) else 1.0
						battle.projectiles.fire({"kind": "bolt_small", "from": model.socket_pos("forearm.R", 1.4), "target": tgt if is_instance_valid(tgt) else null,
							"to": tgt.center() if is_instance_valid(tgt) else from2, "speed": D["proj_speed"], "damage": dmg * mult, "color": col, "size": 0.22,
							"team": "hero", "source": self})
						Audio.play_at("bolt_small", from2, -8.0))
		"disc":
			var from3 := model.socket_pos("forearm.L", 1.4)
			battle.projectiles.fire({"kind": "disc", "from": from3, "target": tgt, "speed": D["proj_speed"], "damage": dmg, "color": col,
				"team": "hero", "source": self, "bounces": int(D["bounces"] + (1 if special > 1.3 else 0))})
			Audio.play_at("disc", from3, -4.0)
		"web":
			var from4 := model.socket_pos("forearm.R", 1.3)
			battle.projectiles.fire({"kind": "web", "from": from4, "target": tgt, "speed": D["proj_speed"], "damage": dmg, "color": Color(1.0, 0.85, 0.9),
				"size": 0.3, "team": "hero", "source": self, "slow": clamp(D["slow"] * special, 0.0, 0.8), "slow_time": D["slow_time"]})
			Audio.play_at("web", from4, -5.0)
		"lightning":
			_chain_lightning(tgt)
		"beam":
			_focus_beam(tgt)

func _chain_lightning(first) -> void:
	var from := model.socket_pos("hand.R", 1.0)
	if model.skeleton:
		from = model.socket_pos("hand.R", 1.0) + Vector3(0, -1.2 * D["scale"] * 0.0, 0)
	var hit := []
	var cur = first
	var prev := from
	var n: int = int(D["chain"]) + (1 if special > 1.25 else 0)
	var dd := dmg
	Audio.play_at("lightning", from, -4.0)
	for i in n + 1:
		if cur == null:
			break
		hit.append(cur)
		var tgt = cur
		var a := prev
		var delay := i * 0.08
		var amount := dd
		get_tree().create_timer(delay).timeout.connect(func():
			if is_instance_valid(tgt) and tgt.alive:
				battle.vfx.lightning(a, tgt.center(), Color(0.55, 0.95, 1.0), 0.45, 0.22, 1)
				battle.vfx.impact(tgt.center(), Color(0.5, 0.95, 1.0), 0.8)
				battle.damage(tgt, amount, self, "lightning"))
		prev = cur.center()
		dd *= 0.75
		cur = battle.enemy_nearest_excluding(cur.global_position, D["chain_range"], hit)

func _focus_beam(tgt) -> void:
	var col: Color = D["glow"]
	var t: float = D["beam_time"]
	var tick := 0.0
	_beam_node = battle.vfx.beam(_beam_origin(), tgt.center(), col, 0.35, t + 0.05, 3.5)
	Audio.play_at("beam", global_position, -6.0, 1.3)
	_channel_t = t
	_channel = func(delta: float):
		if not is_instance_valid(tgt) or not tgt.alive:
			_channel_t = 0.0
			return
		battle.vfx.aim_beam(_beam_node, _beam_origin(), tgt.center(), 0.35)
		tick -= delta
		if tick <= 0.0:
			tick = 0.1
			battle.damage(tgt, dmg * 0.1 / t, self, "beam")
			battle.vfx.burst("energy", tgt.center(), col, 0.5)

func _beam_origin() -> Vector3:
	return model.socket_pos("head", 1.7) + Vector3(0, 0.15 * D["scale"], 0) + global_transform.basis.z * 0.25

# ------------------------------------------------------------------ skill (Aether's missiles)

func _do_skill(_tgt) -> void:
	var S: Dictionary = D["skill"]
	var targets: Array = battle.enemies_in_radius(global_position, rng + 2.0, true)
	if targets.is_empty():
		return
	Audio.play_at("missile", global_position, -3.0)
	var n: int = int(S["count"] + (1 if special > 1.25 else 0))
	for k in n:
		var t = targets[k % targets.size()]
		var side := -1.0 if k % 2 == 0 else 1.0
		var from = global_position + global_transform.basis.x * side * 0.4 * D["scale"] + Vector3(0, 1.5 * D["scale"], 0) - global_transform.basis.z * 0.3
		get_tree().create_timer(k * 0.09).timeout.connect(func():
			if alive and is_instance_valid(t):
				battle.projectiles.fire({"kind": "missile", "from": from, "target": t, "to": t.center(), "speed": 20.0, "damage": S["damage"] * Save.stat_mult(id, "damage") * special,
					"radius": S["radius"], "color": Color(1.0, 0.7, 0.4), "size": 0.25, "team": "hero", "source": self}))

# ------------------------------------------------------------------ ultimates

func trigger_ult() -> bool:
	if not ult_ready():
		return false
	var U: Dictionary = D["ult"]
	var focus = battle.best_cluster(global_position, rng * 1.6)
	if focus == null:
		return false
	ult_charge = 0.0
	target = focus
	_turn_to(focus.global_position, 1.0)
	state = "ult"
	model.play(U["anim"], 1.0, 0.08, true)
	_state_t = model.length(U["anim"])
	battle.on_ult(self, U["name"])
	Audio.play("ult", 0.0)
	Audio.play_at("charge", global_position, -2.0)
	# anticipation: energy gathers on the hero
	for i in 5:
		get_tree().create_timer(i * U["release"] / 5.0).timeout.connect(func():
			if alive:
				battle.vfx.burst("energy", center(), D["glow"], 1.0 + i * 0.2))
	var focus_pos: Vector3 = focus.global_position
	get_tree().create_timer(U["release"]).timeout.connect(func():
		if alive:
			_release_ult(focus, focus_pos))
	return true

func _release_ult(focus, focus_pos: Vector3) -> void:
	var U: Dictionary = D["ult"]
	var col: Color = D["glow"]
	var fp: Vector3 = focus.global_position if (focus != null and is_instance_valid(focus) and focus.alive) else focus_pos
	match id:
		"aether":
			# CORE OVERDRIVE: continuous beam from the chest reactor, sweeping across the cluster
			var t: float = U["duration"]
			var tick := 0.0
			var dir := (fp - global_position)
			dir.y = 0
			dir = dir.normalized()
			var origin := model.socket_pos("chest", 1.4) - dir * -0.4
			var end = origin + dir * U["length"]
			_beam_node = battle.vfx.beam(origin, end, Color(0.45, 0.85, 1.0), U["width"], t + 0.1, 5.0)
			Audio.play_at("beam", origin, 2.0, 0.8)
			battle.light_beam_flash(origin, col)
			_channel_t = t
			var sweep := 0.0
			_channel = func(delta: float):
				sweep += delta
				var ang := sin(sweep * 2.2) * 0.22
				var d2 := dir.rotated(Vector3.UP, ang)
				var o := model.socket_pos("chest", 1.4) + d2 * 0.5
				var e = o + d2 * U["length"]
				e.y = 0.6
				battle.vfx.aim_beam(_beam_node, o, e, U["width"] * (1.0 + 0.15 * sin(sweep * 40.0)))
				battle.shake(0.08)
				tick -= delta
				if tick <= 0.0:
					tick = 0.1
					battle.line_damage(o, e, U["width"] + 0.8, U["dps"] * 0.1 * ult_mult, self, "beam")
					battle.vfx.burst("spark", e, col, 1.2)
					battle.vfx.fireball(e, Color(1.2, 2.0, 3.0, 0.8), 1.6, 0.15)
		"aegis":
			# DISC STORM: the disc carves a spinning orbit through the cluster, then returns
			var hits: int = U["hits"]
			var r: float = U["radius"]
			var disc = battle.projectiles._node("disc", col)
			disc.global_position = model.socket_pos("forearm.L", 1.4)
			(disc.get_node("core") as Node3D).scale = Vector3.ONE * 1.6
			var t2 := 0.0
			var hit_t := 0.0
			var done_hits := 0
			Audio.play_at("disc", fp, 0.0, 0.8)
			_channel_t = 3.2
			_channel = func(delta: float):
				t2 += delta
				var c := fp + Vector3(0, 1.2, 0)
				var pos: Vector3
				if t2 < 0.35:
					pos = disc.global_position.lerp(c, t2 / 0.35)
				elif t2 < 2.8:
					var a := (t2 - 0.35) * 9.0
					pos = c + Vector3(cos(a) * r * 0.75, 0.3 * sin(a * 2.0), sin(a) * r * 0.75)
				else:
					pos = disc.global_position.lerp(model.socket_pos("forearm.L", 1.4), clamp((t2 - 2.8) / 0.4, 0.0, 1.0))
				disc.global_position = pos
				(disc.get_node("core") as Node3D).rotate_y(delta * 30.0)
				var tr: MeshInstance3D = disc.get_node("trail")
				tr.visible = false
				hit_t -= delta
				if t2 > 0.35 and t2 < 2.8 and hit_t <= 0.0 and done_hits < hits:
					hit_t = 2.45 / hits
					done_hits += 1
					battle.area_damage(pos, 2.6, U["damage"] * ult_mult, self, "disc")
					for e in battle.enemies_in_radius(pos, 2.6, false):
						e.knockback(pos, U["knockback"])
					battle.vfx.impact(pos, col, 1.0)
					battle.vfx.shockwave(Vector3(pos.x, 0, pos.z), col, 3.0, 0.3)
					Audio.play_at("disc_hit", pos, -4.0)
				if _channel_t <= 0.05:
					disc.visible = false
					tr.visible = true
		"tempest":
			# SKYFALL STORM: the sky darkens, bolts rain down across the area
			battle.storm_overlay(3.6)
			var strikes: int = U["strikes"]
			for k in strikes:
				var p := fp + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * randf_range(0.0, U["area"] * 0.5)
				var tgts: Array = battle.enemies_in_radius(fp, U["area"], false)
				if not tgts.is_empty() and randf() < 0.65:
					p = tgts[randi() % tgts.size()].global_position
				battle.vfx.ground_marker(p, col, U["radius"], 0.25 + k * 0.2)
				get_tree().create_timer(0.25 + k * 0.2).timeout.connect(func():
					battle.vfx.sky_strike(p, Color(0.6, 0.95, 1.0))
					battle.area_damage(p, U["radius"], U["damage"] * ult_mult, self, "lightning")
					battle.shake(0.25)
					Audio.play_at("lightning", p, 0.0, randf_range(0.8, 1.1), 0.02)
					if k % 3 == 0:
						Audio.play("thunder", -6.0, randf_range(0.9, 1.2), 0.3))
		"nexus":
			# PRISMATIC PULSE: one piercing beam through the line, detonating at the far end
			var dir2 := (fp - global_position)
			dir2.y = 0
			dir2 = dir2.normalized()
			var o2 := _beam_origin()
			var e2 = o2 + dir2 * U["length"]
			e2.y = 0.8
			_beam_node = battle.vfx.beam(o2, e2, Color(0.4, 1.0, 0.6), U["width"], 0.7, 6.0)
			battle.vfx.beam(o2, e2, Color(1.0, 0.5, 1.0), U["width"] * 0.45, 0.6, 4.0)
			battle.line_damage(o2, e2, U["width"] + 0.8, U["damage"] * ult_mult, self, "beam")
			var last: Vector3 = fp
			var hitlist: Array = battle.enemies_on_line(o2, e2, U["width"] + 0.8)
			if not hitlist.is_empty():
				last = hitlist[hitlist.size() - 1].global_position
			get_tree().create_timer(0.25).timeout.connect(func():
				battle.vfx.explosion(last, U["blast"], Color(0.4, 1.0, 0.6), true)
				battle.area_damage(last, U["blast"], U["damage"] * 0.6 * ult_mult, self, "blast")
				Audio.play_at("explosion_big", last, 0.0))
			battle.shake(0.4)
			Audio.play_at("beam", o2, 3.0, 0.6)
		"silkstrike":
			# WEB DOMINION: a volley of webs builds a sticky zone
			for k in 6:
				var a3 := TAU * k / 6.0
				var p2 = fp + Vector3(cos(a3), 0, sin(a3)) * U["radius"] * 0.6
				battle.projectiles.fire({"kind": "web", "from": model.socket_pos("forearm.L" if k % 2 else "forearm.R", 1.4), "to": p2 + Vector3(0, 0.3, 0),
					"speed": 24.0, "damage": U["damage"], "color": Color(1.0, 0.85, 0.9), "size": 0.32, "team": "hero", "source": self,
					"slow": U["slow"], "slow_time": 1.0})
			Audio.play_at("web", fp, 0.0, 0.8)
			get_tree().create_timer(0.35).timeout.connect(func():
				battle.web_zone(fp, U["radius"] * special, U["duration"], U["slow"], U["root_chance"], self))
		"skyblade":
			# SKYFALL BARRAGE: lock on, dive, shells rain down on the group
			var group: Array = battle.enemies_in_radius(fp, 8.0, true)
			for k in U["bombs"]:
				var t3 = group[k % group.size()] if not group.is_empty() else null
				var p3: Vector3 = t3.global_position if t3 else fp + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3))
				battle.vfx.ground_marker(p3, col, U["radius"], 0.4 + k * 0.08)
				get_tree().create_timer(k * 0.08).timeout.connect(func():
					if alive:
						battle.projectiles.fire({"kind": "missile", "from": model.socket_pos("chest", 2.0) + Vector3(0, 1.0, 0), "target": t3 if (t3 and is_instance_valid(t3)) else null,
							"to": p3, "speed": 26.0, "damage": U["damage"] * ult_mult, "radius": U["radius"], "color": col, "size": 0.25, "team": "hero", "source": self}))
			Audio.play_at("missile", fp, 0.0, 1.2)

# ------------------------------------------------------------------ movement / damage

func command_move(p: Vector3) -> void:
	if not alive or state == "ult":
		return
	move_to = Vector3(p.x, 0.18, p.z)
	state = "move"
	target = null
	if _channel.is_valid():
		_channel_t = 0.0

func _do_move(delta: float) -> void:
	var d := move_to - global_position
	d.y = 0
	var sp := 7.5 if hover > 0.0 else 6.0
	if d.length() < 0.2:
		state = "idle"
		model.play("idle")
		return
	_turn_to(move_to, delta * 10.0)
	global_position += d.normalized() * min(d.length(), sp * delta)
	model.play("move", 1.2)

func take_damage(amount: float) -> void:
	if not alive:
		return
	hp -= amount
	_hurt_t = 0.0
	model.flash(Color(1, 0.3, 0.25, 0.5))
	if hp <= 0.0:
		_defeat()
		return
	if state == "idle" and amount > max_hp * 0.06:
		state = "hit"
		model.play("hit", 1.3, 0.05, true)
		_state_t = 0.35

func _defeat() -> void:
	alive = false
	state = "defeated"
	_channel = Callable()
	if _beam_node:
		_beam_node.visible = false
	model.play("defeat", 1.0, 0.1, true)
	_sel_ring.visible = false
	_range_ring.visible = false
	battle.on_hero_defeated(self)
	var tw := create_tween()
	tw.tween_interval(2.2)
	tw.tween_callback(func(): battle.vfx.burst("energy", center(), D["glow"], 1.5))
	tw.tween_property(model, "scale", Vector3.ONE * 0.01, 0.35)
	tw.tween_callback(queue_free)

func celebrate() -> void:
	if alive:
		state = "victory"
		model.play("victory", 1.0, 0.15, true)
