class_name Enemy
extends Node3D
## EnemyAI + EnemyHealth: follows its road path (EnemyPathfinding output), reacts to slows/roots/knockback,
## shoots heroes in range, attacks the Spire on arrival. Bosses add phases.

signal died(e: Enemy)

var id := ""
var D: Dictionary
var model: CharModel
var hp := 100.0
var max_hp := 100.0
var armor := 0.0
var speed := 2.0
var air := false
var boss := false
var faction := "null"
var path := PackedVector3Array()
var seg := 0
var lane := 0.0
var alive := true
var at_spire := false
var dist_left := 0.0           # remaining path distance (for "closest to Spire" targeting)
var hover := 0.0

var slow_mult := 1.0
var slow_t := 0.0
var root_t := 0.0
var webbed := 0.0
var knock := Vector3.ZERO
var _atk_t := 0.0
var _busy_t := 0.0             # playing an attack/hit clip
var _hero_t := 0.0
var _phase := 1
var _boss_t := 0.0
var _boss_t2 := 0.0
var _shield_t := 0.0
var _flash_t := 0.0
var web_node: MeshInstance3D
var scale_f := 1.0
var height := 2.2
var battle

func setup(enemy_id: String, p: PackedVector3Array, wave: int, b) -> void:
	battle = b
	id = enemy_id
	D = EnemyData.ENEMIES[id]
	faction = D["faction"]
	boss = D.get("boss", false)
	air = D["kind"] == "air"
	hover = D.get("hover", 0.0)
	max_hp = D["hp"] * WaveData.hp_scale(wave) * (1.0 if not boss else 1.0 + max(0, wave - 18) * 0.05)
	hp = max_hp
	armor = D.get("armor", 0.0)
	speed = D["speed"] * randf_range(0.93, 1.07)
	path = p
	lane = randf_range(-1.8, 1.8) if not boss else 0.0
	scale_f = D["scale"] * 1.3
	height = 1.9 * scale_f if not air else 1.0 * scale_f
	if id == "devourer":
		height = 2.6 * scale_f
	if id == "crimson_warlord":
		height = 2.4 * scale_f
	model = CharModel.new()
	add_child(model)
	var rim: Color = EnemyData.FACTIONS[faction]["color"]
	model.setup(id, rim, Color.WHITE, boss or battle.quality >= 2)
	model.scale = Vector3.ONE * scale_f
	global_position = path[0]
	_face(path[min(1, path.size() - 1)])
	model.play("move", _anim_speed())
	_recompute_dist()

func _anim_speed() -> float:
	return clamp(speed * slow_mult / max(0.5, D["speed"]), 0.3, 1.6)

func _face(target: Vector3, rate := 1.0) -> void:
	var d := target - global_position
	d.y = 0
	if d.length() < 0.01:
		return
	var want := atan2(d.x, d.z)
	rotation.y = lerp_angle(rotation.y, want, rate)

func _recompute_dist() -> void:
	var dsum := 0.0
	var p := global_position
	for i in range(seg + 1, path.size()):
		dsum += Vector2(p.x, p.z).distance_to(Vector2(path[i].x, path[i].z))
		p = path[i]
	dist_left = dsum

func center() -> Vector3:
	return global_position + Vector3(0, height * 0.55, 0)

func _physics_process(delta: float) -> void:
	if not alive:
		return
	# status effects
	if slow_t > 0.0:
		slow_t -= delta
		if slow_t <= 0.0:
			slow_mult = 1.0
	if root_t > 0.0:
		root_t -= delta
	if webbed > 0.0:
		webbed -= delta
		if webbed <= 0.0 and web_node:
			web_node.visible = false
	_busy_t = max(0.0, _busy_t - delta)
	if D.get("regen", 0.0) > 0.0:
		hp = min(max_hp, hp + D["regen"] * delta)
	if knock.length() > 0.05:
		global_position += knock * delta
		knock = knock.move_toward(Vector3.ZERO, delta * 14.0)
	if boss:
		_boss_logic(delta)
	if at_spire:
		_attack_spire(delta)
		return
	# ranged units pause to shoot a hero in range
	_hero_t -= delta
	if D.get("hero_range", 0.0) > 0.0 and _hero_t <= 0.0:
		var h = battle.nearest_hero(global_position, D["hero_range"])
		if h:
			_hero_t = D["rate"] * 1.6
			_shoot_at_hero(h)
	if _busy_t > 0.0 or root_t > 0.0:
		return
	_move(delta)

func _move(delta: float) -> void:
	if seg >= path.size() - 1:
		at_spire = true
		model.play("idle")
		return
	var a := path[seg]
	var b := path[seg + 1]
	var dir := (b - a)
	dir.y = 0
	dir = dir.normalized()
	var side := Vector3(-dir.z, 0, dir.x)
	var target := b + side * lane
	if seg + 1 == path.size() - 1:
		target = b + side * lane * 1.6
	var here := global_position
	var flat := target - here
	if not air:
		flat.y = 0
	var step := speed * slow_mult * delta
	if flat.length() <= step + 0.05:
		seg += 1
	else:
		global_position += flat.normalized() * step
	_face(target, clamp(delta * 8.0, 0.0, 1.0))
	model.play("move", _anim_speed())
	dist_left = max(0.0, dist_left - step)
	if not air:
		position.y = 0.0

func _attack_spire(delta: float) -> void:
	_face(Vector3.ZERO, clamp(delta * 6.0, 0.0, 1.0))
	_atk_t -= delta
	if _atk_t > 0.0:
		if model.is_done() or model.current == "hit":
			model.play("idle")
		return
	_atk_t = D["rate"] * randf_range(0.9, 1.1)
	var kind: String = D["attack"]
	model.play("attack", 1.0, 0.1, true)
	_busy_t = 0.4
	var spire_pt := Vector3(0, 4.0 + randf() * 6.0, 0) + (global_position - Vector3.ZERO).normalized() * 3.5
	spire_pt.y = 4.0 + randf() * 5.0
	match kind:
		"suicide":
			battle.vfx.explosion(global_position, D.get("blast", 3.0), Color(1.0, 0.5, 0.15), true)
			Audio.play_at("explosion", global_position)
			battle.spire_damage(D["dmg"])
			battle.damage_heroes_area(global_position, D.get("blast", 3.0), D["dmg"] * 0.5)
			die(false)
		"melee", "slam":
			get_tree().create_timer(0.35).timeout.connect(func():
				if alive:
					battle.vfx.impact(spire_pt, EnemyData.FACTIONS[faction]["color"], 1.2 if kind == "slam" else 0.7)
					battle.spire_damage(D["dmg"]))
		_:
			battle.enemy_projectile(self, model.socket_pos("hand.R", height * 0.6), spire_pt, null, D["dmg"])

func _shoot_at_hero(h) -> void:
	_busy_t = 0.55
	_face(h.global_position, 1.0)
	model.play("attack", 1.0, 0.08, true)
	var from := model.socket_pos("hand.R", height * 0.6)
	if id == "crimson_warlord":
		from = model.socket_pos("turret", 2.0)
	get_tree().create_timer(0.25).timeout.connect(func():
		if alive and is_instance_valid(h) and h.alive:
			battle.enemy_projectile(self, from, h.center(), h, D.get("hero_dmg", 10)))

# ------------------------------------------------------------------ damage

func take_damage(amount: float, source = null, kind := "normal") -> float:
	if not alive:
		return 0.0
	var dmg := amount * (1.0 - armor)
	if _shield_t > 0.0:
		dmg *= 0.4
	if id == "void_berserker" and hp < max_hp * 0.5:
		speed = D["speed"] * 1.4
	hp -= dmg
	if Engine.get_frames_drawn() - int(get_meta("flash_f", -10)) > 4:
		set_meta("flash_f", Engine.get_frames_drawn())
		model.flash(Color(1, 1, 1, 0.5) if kind != "web" else Color(1, 0.4, 0.5, 0.4))
	if hp <= 0.0:
		die(true)
	elif not boss and dmg > max_hp * 0.25 and _busy_t <= 0.0 and model.has("hit"):
		model.play("hit", 1.4, 0.05, true)
		_busy_t = 0.25
	return dmg

func apply_slow(mult: float, t: float) -> void:
	if boss:
		mult = lerp(1.0, mult, 0.45)
	slow_mult = min(slow_mult, mult)
	slow_t = max(slow_t, t)
	model.play("move", _anim_speed())

func apply_root(t: float) -> void:
	if boss:
		return
	root_t = max(root_t, t)

func apply_web(t: float) -> void:
	webbed = max(webbed, t)
	if web_node == null:
		web_node = MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 0.75; sm.height = 1.2; sm.radial_segments = 10; sm.rings = 6
		web_node.mesh = sm
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.albedo_color = Color(1.0, 0.85, 0.9, 0.35)
		m.albedo_texture = _web_tex()
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		web_node.material_override = m
		web_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(web_node)
	web_node.position = Vector3(0, height * 0.4, 0)
	web_node.scale = Vector3.ONE * scale_f * (0.9 if not boss else 1.6)
	web_node.visible = true

static var _wt: Texture2D
static func _web_tex() -> Texture2D:
	if _wt:
		return _wt
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for i in 8:
		var a := TAU * i / 8.0
		for r in 32:
			img.set_pixel(clampi(32 + int(cos(a) * r), 0, 63), clampi(32 + int(sin(a) * r), 0, 63), Color(1, 1, 1, 1))
	for ring in [8, 16, 24, 31]:
		for k in 160:
			var a2 := TAU * k / 160.0
			img.set_pixel(clampi(32 + int(cos(a2) * ring), 0, 63), clampi(32 + int(sin(a2) * ring), 0, 63), Color(1, 1, 1, 1))
	_wt = ImageTexture.create_from_image(img)
	return _wt

func knockback(from: Vector3, force: float) -> void:
	if boss:
		return
	var d := global_position - from
	d.y = 0
	knock += d.normalized() * force * 4.0

func die(killed: bool) -> void:
	if not alive:
		return
	alive = false
	if web_node:
		web_node.visible = false
	died.emit(self)
	battle.on_enemy_died(self, killed)
	model.play("death", 1.0, 0.08, true)
	var col: Color = EnemyData.FACTIONS[faction]["color"]
	if faction == "null":
		battle.vfx.burst("spark", center(), Color(1, 0.6, 0.3))
		battle.vfx.burst("debris", global_position + Vector3(0, 0.5, 0))
		Audio.play_at("die_robot", global_position, -4.0)
	elif faction == "void":
		battle.vfx.burst("energy", center(), col, 1.4)
		Audio.play_at("die_alien", global_position, -4.0)
	else:
		battle.vfx.burst("smoke", center(), Color(1, 1, 1), 0.6)
		Audio.play_at("die_robot", global_position, -6.0, 0.8)
	if boss:
		for i in 6:
			get_tree().create_timer(i * 0.25).timeout.connect(func():
				battle.vfx.explosion(global_position + Vector3(randf_range(-3, 3), randf_range(0, 4), randf_range(-3, 3)), 3.5, col, true)
				Audio.play_at("explosion_big", global_position))
	var t := model.length("death") + 0.6 if model.has("death") else 0.6
	var tw := create_tween()
	tw.tween_interval(t)
	tw.tween_property(model, "position:y", -2.5 if not air else -6.0, 0.8)
	tw.tween_callback(queue_free)

# ------------------------------------------------------------------ bosses

func _boss_logic(delta: float) -> void:
	var frac := hp / max_hp
	var new_phase := 1 if frac > 0.66 else (2 if frac > 0.33 else 3)
	if new_phase != _phase:
		_phase = new_phase
		battle.boss_phase(self, _phase)
		if _phase == 3:
			speed = D["speed"] * 1.45
		model.flash(Color(1, 0.3, 0.2, 0.7), 0.3)
		if model.has("roar"):
			model.play("roar", 1.0, 0.1, true)
			_busy_t = 1.6
			Audio.play("roar", 0.0, 1.0, 1.0)
	_boss_t -= delta
	_boss_t2 -= delta
	_shield_t = max(0.0, _shield_t - delta)
	match id:
		"overlord_prime":
			if _phase >= 2 and _boss_t <= 0.0:
				_boss_t = 11.0
				for i in 3:
					battle.spawn_enemy("null_drone", 0, global_position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)))
				battle.vfx.shockwave(global_position, Color(1, 0.3, 0.2), 6.0)
			if _phase >= 2 and _boss_t2 <= 0.0:
				_boss_t2 = 9.0 if _phase == 2 else 6.0
				_shield_t = 3.5
				model.flash(Color(1, 0.4, 0.3, 0.45), 3.5)
			if _phase == 3 and fmod(_boss_t, 2.5) < delta:
				var h = battle.nearest_hero(global_position, 22.0)
				if h:
					for k in 4:
						get_tree().create_timer(k * 0.15).timeout.connect(func():
							if alive and is_instance_valid(h):
								battle.enemy_projectile(self, center() + Vector3(0, 2.5, 0), h.center(), h, 45, "missile"))
		"devourer":
			if _boss_t <= 0.0:
				_boss_t = 8.0 if _phase < 3 else 5.0
				battle.vfx.ground_marker(global_position, Color(0.8, 0.3, 1.0), 9.0, 1.0)
				get_tree().create_timer(1.0).timeout.connect(func():
					if not alive:
						return
					model.play("attack", 1.0, 0.1, true)
					_busy_t = 0.8
					battle.vfx.shockwave(global_position, Color(0.85, 0.3, 1.0), 10.0, 0.5)
					battle.vfx.burst("energy", global_position + Vector3(0, 1, 0), Color(0.8, 0.3, 1.0), 2.0)
					battle.damage_heroes_area(global_position, 9.0, 160.0)
					battle.shake(0.5)
					Audio.play_at("explosion_big", global_position, 0.0, 0.7))
			if _phase >= 2 and _boss_t2 <= 0.0:
				_boss_t2 = 10.0
				for i in 4:
					battle.spawn_enemy("void_crawler", 0, global_position + Vector3(randf_range(-4, 4), 0, randf_range(-4, 4)), path, seg)
		"crimson_warlord":
			if _boss_t <= 0.0:
				_boss_t = 5.0 if _phase < 3 else 3.0
				var h2 = battle.nearest_hero(global_position, 26.0)
				var tgt: Vector3 = h2.global_position if h2 else global_position + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
				for k in 5:
					var p := tgt + Vector3(randf_range(-3.5, 3.5), 0, randf_range(-3.5, 3.5))
					battle.vfx.ground_marker(p, Color(1, 0.5, 0.15), 2.6, 0.9)
					get_tree().create_timer(0.9 + k * 0.12).timeout.connect(func():
						if not alive:
							return
						battle.enemy_projectile(self, center(), p, null, 0, "bomb"))
			if _phase >= 2 and _boss_t2 <= 0.0:
				_boss_t2 = 12.0
				for i in 3:
					battle.spawn_enemy("glider_raider", randi() % battle.city.portals.size())
