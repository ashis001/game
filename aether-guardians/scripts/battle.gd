class_name Battle
extends Node3D
## One match. Owns the world and every gameplay system and answers the spatial queries combat code needs.

signal finished(victory: bool, summary: Dictionary)

static var inst: Battle

var sector := {}
var endless := false
var quality := 1
var city: City
var rig: CameraRig
var vfx: VFX
var projectiles: Projectiles
var resources: ResourceManager
var spawner: EnemySpawner
var waves: WaveManager
var hero_mgr: HeroManager
var dmg_sys: DamageSystem
var overlay
var hud
var enemies: Array = []
var heroes: Array = []
var intro_active := false
var over := false
var bosses_alive: Array = []
var _press_pos := Vector2.ZERO
var _press_t := 0
var _dragging := false
var _move_mode := false
var _zones: Array = []
var _auto := false        # smoke-test autopilot

func start(sec: Dictionary, is_endless: bool) -> void:
	inst = self
	sector = sec
	endless = is_endless
	quality = int(Save.setting("quality"))
	city = City.new()
	add_child(city)
	city.build(int(sec["map"]), sec["time"], quality)
	city.spire.destroyed.connect(_on_spire_destroyed)
	city.spire.damaged.connect(func(a, h, m): hud.on_spire(h, m))
	vfx = VFX.new()
	vfx.quality = quality
	add_child(vfx)
	projectiles = Projectiles.new()
	projectiles.battle = self
	add_child(projectiles)
	rig = CameraRig.new()
	add_child(rig)
	rig.process_mode = Node.PROCESS_MODE_ALWAYS
	vfx.shake_cb = rig.shake
	resources = ResourceManager.new()
	add_child(resources)
	dmg_sys = DamageSystem.new(self)
	spawner = EnemySpawner.new()
	spawner.battle = self
	add_child(spawner)
	waves = WaveManager.new()
	waves.battle = self
	waves.first_wave = int(sec["first_wave"])
	waves.count = int(sec["waves"])
	waves.endless = endless
	add_child(waves)
	hero_mgr = HeroManager.new()
	add_child(hero_mgr)
	hero_mgr.setup(self, Save.unlocked_heroes())
	overlay = preload("res://scripts/ui/overlay.gd").new()
	overlay.battle = self
	add_child(overlay)
	hud = preload("res://scripts/ui/hud.gd").new()
	hud.battle = self
	add_child(hud)
	rig.input_blocker = hud.is_over_ui
	waves.wave_started.connect(hud.on_wave_started)
	waves.wave_cleared.connect(_on_wave_cleared)
	waves.all_cleared.connect(_on_victory)
	resources.changed.connect(hud.refresh_top)
	hero_mgr.roster_changed.connect(hud.refresh_cards)
	waves.countdown = 25.0 if waves.first_wave == 1 else 18.0
	hud.refresh_top()
	hud.refresh_cards()
	hud.on_spire(city.spire.hp, city.spire.max_hp)
	Audio.music("music_battle")
	_auto = OS.get_environment("AG_AUTO") == "1"
	if _auto and OS.get_environment("AG_SPEED") != "":
		Engine.time_scale = float(OS.get_environment("AG_SPEED"))

# ------------------------------------------------------------------ input

func _unhandled_input(ev: InputEvent) -> void:
	if over or intro_active:
		return
	# On phones every touch is also delivered as an emulated mouse event; handle the touch only.
	if ev is InputEventMouse and ev.device == InputEvent.DEVICE_ID_EMULATION:
		return
	var placing := hero_mgr.placing != ""
	if placing:
		if ev is InputEventMouseMotion or ev is InputEventScreenDrag:
			hero_mgr.update_ghost(rig.ground_at(ev.position))
			return
		if (ev is InputEventScreenTouch and not ev.pressed) or (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed):
			if hud.is_over_ui(ev.position):
				return
			hero_mgr.update_ghost(rig.ground_at(ev.position))
			hero_mgr.confirm_place()
			return
		if (ev is InputEventScreenTouch and ev.pressed) or (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed):
			if not hud.is_over_ui(ev.position):
				hero_mgr.update_ghost(rig.ground_at(ev.position))
			return
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed:
			hero_mgr.cancel_place()
			hud.refresh_cards()
			return
		return
	if rig.handle_input(ev):
		_dragging = true
		return
	var press = (ev is InputEventScreenTouch and ev.pressed) or (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed)
	var release = (ev is InputEventScreenTouch and not ev.pressed) or (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and not ev.pressed)
	if press:
		_press_pos = ev.position
		_press_t = Time.get_ticks_msec()
		_dragging = false
	elif ev is InputEventMouseMotion and (ev.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		if ev.position.distance_to(_press_pos) > 12.0:
			rig._pan_pixels(ev.relative)
			_dragging = true
	elif release:
		if _dragging or ev.position.distance_to(_press_pos) > 14.0 or hud.is_over_ui(ev.position):
			_dragging = false
			return
		_tap(ev.position)

func _tap(screen: Vector2) -> void:
	# hero under the finger?
	var best: Hero = null
	var bd := 60.0
	for h in heroes:
		if not is_instance_valid(h) or not h.alive:
			continue
		if rig.cam.is_position_behind(h.center()):
			continue
		var sp := rig.cam.unproject_position(h.center())
		var d := sp.distance_to(screen)
		if d < bd:
			bd = d
			best = h
	if best:
		_move_mode = false
		hero_mgr.select(best)
		Audio.play("click")
		return
	if hero_mgr.selected and is_instance_valid(hero_mgr.selected) and _move_mode:
		var p := rig.ground_at(screen)
		var why := city.can_place(p)
		if why == "":
			hero_mgr.selected.command_move(p)
			vfx.shockwave(p, Color(0.4, 0.9, 1.0), 1.6, 0.35)
			_move_mode = false
			hud.set_move_mode(false)
			Audio.play("confirm")
		else:
			hud.toast(why.to_upper(), Color(1, 0.4, 0.35))
		return
	hero_mgr.select(null)

func set_move_mode(v: bool) -> void:
	_move_mode = v

# ------------------------------------------------------------------ spawning

func spawn_enemy(type: String, portal: int, at = null, path_override = null, seg := 0):
	if over:
		return null
	var D: Dictionary = EnemyData.ENEMIES[type]
	var path: PackedVector3Array
	if path_override != null:
		path = path_override
	elif D["kind"] == "air":
		path = city.air_path(portal, D.get("hover", 5.0))
	else:
		path = city.ground_path(portal)
	var e := Enemy.new()
	add_child(e)
	e.setup(type, path, waves.current_wave(), self)
	if at != null:
		e.global_position = at if D["kind"] != "air" else at + Vector3(0, D.get("hover", 5.0), 0)
		e.seg = seg
	enemies.append(e)
	if e.boss:
		bosses_alive.append(e)
	else:
		var P: Dictionary = city.portals[portal % city.portals.size()]
		vfx.burst("energy", P["pos"] + Vector3(0, 3, 0), EnemyData.FACTIONS[D["faction"]]["portal"], 0.8)
	return e

func living_enemies() -> int:
	return enemies.size()

func on_enemy_died(e: Enemy, killed: bool) -> void:
	enemies.erase(e)
	bosses_alive.erase(e)
	if killed:
		resources.gain(e.D["reward"], int(ceil(e.D["reward"] * 0.35)))
		resources.kills += 1
		overlay.add_reward(e.center(), int(e.D["reward"]))
	if e.boss:
		hud.boss_bar(null)
		if killed:
			Save.data["stats"]["bosses"] = int(Save.data["stats"]["bosses"]) + 1
			hud.banner("%s DEFEATED" % e.D["name"], Color(1, 0.85, 0.4))
			shake(1.0)
			for h in heroes:
				if is_instance_valid(h):
					h.ult_charge = min(1.0, h.ult_charge + 0.5)

# ------------------------------------------------------------------ queries

func _ok_target(e, air_ok: bool) -> bool:
	return e.alive and (air_ok or not e.air)

func find_target(pos: Vector3, rng: float, mode: String, air_ok: bool):
	var best = null
	var bscore := INF
	for e in enemies:
		if not _ok_target(e, air_ok):
			continue
		var d := Vector2(e.global_position.x - pos.x, e.global_position.z - pos.z).length()
		if d > rng + (1.5 if e.boss else 0.0):
			continue
		var score := 0.0
		match mode:
			"nearest": score = d
			"first": score = e.dist_left
			"strongest": score = -e.hp
			"boss": score = (-1e6 if e.boss else 0.0) + e.dist_left
		if score < bscore:
			bscore = score
			best = e
	return best

func enemy_near(pos: Vector3, r: float, air_ok := true):
	for e in enemies:
		if e.alive and (air_ok or not e.air) and e.center().distance_to(pos) < r + (1.2 if e.boss else 0.0):
			return e
	return null

func enemy_nearest_excluding(pos: Vector3, r: float, exclude: Array):
	var best = null
	var bd := r
	for e in enemies:
		if not e.alive or e in exclude:
			continue
		var d = e.global_position.distance_to(pos)
		if d < bd:
			bd = d
			best = e
	return best

func enemies_in_radius(pos: Vector3, r: float, air_ok: bool) -> Array:
	var out := []
	for e in enemies:
		if e.alive and (air_ok or not e.air) and Vector2(e.global_position.x - pos.x, e.global_position.z - pos.z).length() < r:
			out.append(e)
	return out

func enemies_on_line(a: Vector3, b: Vector3, width: float) -> Array:
	return dmg_sys.on_line(a, b, width)

## The enemy with the most neighbours (within range of pos) — where ultimates aim.
func best_cluster(pos: Vector3, rng: float):
	var cands := enemies_in_radius(pos, rng, true)
	if cands.is_empty():
		return null
	var best = cands[0]
	var bn := -1
	for e in cands:
		var n := 0
		for o in cands:
			if e.global_position.distance_to(o.global_position) < 5.0:
				n += 1
		if e.boss:
			n += 3
		if n > bn:
			bn = n
			best = e
	return best

func nearest_hero(pos: Vector3, r: float):
	var best = null
	var bd := r
	for h in heroes:
		if not is_instance_valid(h) or not h.alive:
			continue
		var d := Vector2(h.global_position.x - pos.x, h.global_position.z - pos.z).length()
		if d < bd:
			bd = d
			best = h
	return best

# ------------------------------------------------------------------ damage plumbing

func damage(target, amount: float, source = null, kind := "normal") -> float:
	return dmg_sys.deal(target, amount, source, kind)

func area_damage(pos: Vector3, r: float, amount: float, source = null, kind := "normal", exclude = null) -> int:
	return dmg_sys.area(pos, r, amount, source, kind, exclude)

func line_damage(a: Vector3, b: Vector3, width: float, amount: float, source = null, kind := "beam") -> int:
	return dmg_sys.line(a, b, width, amount, source, kind)

func damage_heroes_area(pos: Vector3, r: float, amount: float) -> void:
	for h in heroes.duplicate():
		if is_instance_valid(h) and h.alive and Vector2(h.global_position.x - pos.x, h.global_position.z - pos.z).length() < r:
			h.take_damage(amount)
			overlay.add_number(h.center() + Vector3(0, 0.8, 0), amount, Color(1, 0.35, 0.3), false)

func spire_damage(amount: float) -> void:
	city.spire.take_damage(amount)
	(city.shield.material_override as ShaderMaterial).set_shader_parameter("hit", 0.35)
	var tw := create_tween()
	tw.tween_method(func(v): (city.shield.material_override as ShaderMaterial).set_shader_parameter("hit", v), 0.35, 0.0, 0.5)
	Audio.play("spire_hit", -4.0, 1.0, 0.25)
	hud.spire_hit()

func enemy_projectile(e: Enemy, from: Vector3, to: Vector3, hero, dmg: float, kind := "") -> void:
	var col: Color = EnemyData.FACTIONS[e.faction]["color"]
	var k := kind
	if k == "":
		k = "grenade" if e.D.get("splash", 0.0) > 0.0 and e.id != "crimson_warlord" else "enemy_bolt"
	var spec := {"kind": k, "from": from, "to": to, "target": hero, "speed": 22.0 if k != "grenade" else 14.0, "damage": dmg, "color": col,
		"size": 0.28, "team": "enemy", "source": e, "splash": e.D.get("splash", 0.0)}
	if k == "missile":
		spec["speed"] = 16.0
		spec["radius"] = 2.5
	if k == "bomb":
		spec["from"] = to + Vector3(0, 14.0, 0)
		spec["splash"] = 3.0
		spec["damage"] = 70.0
	projectiles.fire(spec)
	Audio.play_at("enemy_shot" if k == "enemy_bolt" else "grenade", from, -10.0, 1.0, 0.08)

func enemy_projectile_hit(p: Dictionary, target, pos: Vector3) -> void:
	var col: Color = p.get("color", Color(1, 0.3, 0.2))
	var splash: float = p.get("splash", 0.0)
	if p["kind"] in ["grenade", "bomb", "missile"]:
		vfx.explosion(pos, max(splash, 2.0), Color(1.0, 0.5, 0.2))
		Audio.play_at("explosion", pos, -6.0)
		damage_heroes_area(pos, max(splash, 2.0), p["damage"])
		if pos.length() < Spire_r() + 2.0:
			spire_damage(p["damage"] * 0.5)
		return
	vfx.impact(pos, col, 0.6)
	if target != null and is_instance_valid(target) and target is Hero:
		target.take_damage(p["damage"])
		overlay.add_number(target.center() + Vector3(0, 0.8, 0), p["damage"], Color(1, 0.35, 0.3), false)
	elif target == null:
		spire_damage(p["damage"])

func Spire_r() -> float:
	return 6.5

# ------------------------------------------------------------------ hero events / specials

func on_hero_defeated(h: Hero) -> void:
	heroes.erase(h)
	hero_mgr.on_defeated(h)
	hud.toast("%s IS DOWN" % h.D["name"], Color(1, 0.4, 0.35))
	Audio.play("deny", -4.0)

func on_ult(h: Hero, name: String) -> void:
	hud.ult_banner(h.id, name)
	shake(0.25)

func light_beam_flash(pos: Vector3, col: Color) -> void:
	vfx.light_flash(pos, col, 6.0, 18.0, 1.4)

func storm_overlay(t: float) -> void:
	hud.storm(t)
	var env := city.env
	var amb := env.ambient_light_energy
	var sun_e := city.sun.light_energy
	var tw := create_tween()
	tw.tween_property(env, "ambient_light_energy", amb * 0.35, 0.4)
	tw.parallel().tween_property(city.sun, "light_energy", sun_e * 0.3, 0.4)
	tw.tween_interval(t - 0.8)
	tw.tween_property(env, "ambient_light_energy", amb, 0.6)
	tw.parallel().tween_property(city.sun, "light_energy", sun_e, 0.6)

func web_zone(pos: Vector3, r: float, duration: float, slow: float, root_chance: float, src) -> void:
	var z := MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(2 * r, 2 * r); q.orientation = PlaneMesh.FACE_Y
	z.mesh = q
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = Enemy._web_tex()
	m.albedo_color = Color(1.0, 0.75, 0.82, 0.85)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	z.material_override = m
	z.position = Vector3(pos.x, 0.2, pos.z)
	z.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(z)
	vfx.shockwave(pos, Color(1.0, 0.4, 0.5), r, 0.5)
	_zones.append({"node": z, "pos": pos, "r": r, "t": duration, "slow": slow, "root": root_chance, "rooted": [], "tick": 0.0, "src": src})

func boss_phase(e: Enemy, phase: int) -> void:
	hud.toast("%s — PHASE %d" % [e.D["name"], phase], Color(1, 0.5, 0.3))
	shake(0.6)

func shake(a: float) -> void:
	rig.shake(a)

# ------------------------------------------------------------------ boss intro cinematic

func boss_intro(e: Enemy) -> void:
	intro_active = true
	get_tree().paused = true
	e.process_mode = Node.PROCESS_MODE_ALWAYS
	e.set_physics_process(false)
	var prev_focus := rig.target_focus
	var prev_dist := rig.target_dist
	rig.focus_on(e.global_position, 24.0)
	hud.boss_intro(e)
	if e.model.has("roar"):
		e.model.play("roar", 1.0, 0.1, true)
	else:
		e.model.play("attack", 0.8, 0.1, true)
	Audio.play("warning", -2.0)
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_interval(1.0)
	tw.tween_callback(func():
		Audio.play("roar", 0.0)
		rig.shake(0.8)
		vfx.process_mode = Node.PROCESS_MODE_ALWAYS
		vfx.shockwave(e.global_position, EnemyData.FACTIONS[e.faction]["color"], 12.0, 0.8)
		vfx.burst("energy", e.center(), EnemyData.FACTIONS[e.faction]["color"], 2.0))
	tw.tween_interval(2.4)
	tw.tween_callback(func():
		rig.focus_on(prev_focus, prev_dist)
		e.process_mode = Node.PROCESS_MODE_INHERIT
		e.set_physics_process(true)
		e.model.play("move")
		vfx.process_mode = Node.PROCESS_MODE_INHERIT
		get_tree().paused = false
		intro_active = false
		hud.boss_intro_end()
		hud.boss_bar(e))

# ------------------------------------------------------------------ per frame

var _spire_zap := 1.0

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	_spire_defence(delta)
	var i := 0
	while i < _zones.size():
		var z: Dictionary = _zones[i]
		z["t"] -= delta
		z["tick"] -= delta
		if z["tick"] <= 0.0:
			z["tick"] = 0.25
			for e in enemies_in_radius(z["pos"], z["r"], false):
				e.apply_slow(1.0 - z["slow"], 0.5)
				if not (e in z["rooted"]):
					z["rooted"].append(e)
					if randf() < z["root"]:
						e.apply_root(2.0)
						e.apply_web(2.0)
				dmg_sys.deal(e, 4.0, z["src"] if is_instance_valid(z["src"]) else null, "web")
		var n: MeshInstance3D = z["node"]
		(n.material_override as StandardMaterial3D).albedo_color.a = clamp(z["t"], 0.0, 1.0) * 0.85
		if z["t"] <= 0.0:
			n.queue_free()
			_zones.remove_at(i)
		else:
			i += 1
	if _auto:
		_autopilot(delta)

## The Spire's own point-defence: arcs at up to two units attacking it, so a stray unit can never stall a wave.
func _spire_defence(delta: float) -> void:
	if over:
		return
	_spire_zap -= delta
	if _spire_zap > 0.0:
		return
	_spire_zap = 1.1
	var n := 0
	var top: Vector3 = city.spire.core_light.global_position
	for e in enemies:
		if not e.alive or Vector2(e.global_position.x, e.global_position.z).length() > PLAZA_DEF_R:
			continue
		vfx.lightning(top, e.center(), Color(0.45, 0.9, 1.0), 0.3, 0.2, 0)
		dmg_sys.deal(e, 18.0 + waves.current_wave() * 3.0, null, "lightning")
		n += 1
		if n >= 2:
			break
	if n > 0:
		Audio.play_at("lightning", top, -14.0, 1.4, 0.3)

const PLAZA_DEF_R := 13.0

# ------------------------------------------------------------------ results

func _on_wave_cleared(n: int) -> void:
	var bonus := 40 + n * 6
	resources.gain(bonus, 10 + n * 2)
	Save.data["stats"]["waves"] = int(Save.data["stats"]["waves"]) + 1
	hud.toast("WAVE %d CLEARED   +%d ENERGY" % [n, bonus], Color(0.45, 1.0, 0.7))
	Audio.play("coin")
	if endless and n > int(Save.data["best_endless"]):
		Save.data["best_endless"] = n

func _on_victory() -> void:
	if over:
		return
	over = true
	for h in heroes:
		if is_instance_valid(h):
			h.celebrate()
	rig.focus_on(Vector3.ZERO, 40.0)
	Audio.play("victory")
	var reward := int(sector.get("reward", 300))
	var summary := _bank(true, reward)
	var sid: String = sector.get("id", "")
	if sid != "" and not Save.is_cleared(sid):
		Save.data["cleared"].append(sid)
		var unlock: String = sector.get("unlock", "")
		if unlock != "" and not Save.is_unlocked(unlock):
			Save.hero(unlock)["unlocked"] = true
			summary["unlocked"] = unlock
	Save.save_game()
	await get_tree().create_timer(2.5).timeout
	hud.show_result(true, summary)
	finished.emit(true, summary)

func _on_spire_destroyed() -> void:
	if over:
		return
	over = true
	Audio.play("defeat")
	rig.focus_on(Vector3.ZERO, 34.0)
	for k in 8:
		get_tree().create_timer(k * 0.2).timeout.connect(func():
			vfx.explosion(Vector3(randf_range(-4, 4), randf_range(2, 22), randf_range(-4, 4)), 4.0, Color(1.0, 0.5, 0.3), true)
			Audio.play("explosion_big", -4.0))
	var summary := _bank(false, 0)
	Save.save_game()
	await get_tree().create_timer(2.8).timeout
	hud.show_result(false, summary)
	finished.emit(false, summary)

func _bank(victory: bool, bonus: int) -> Dictionary:
	var coins := resources.coins_earned + bonus
	if not victory:
		coins = int(coins * 0.5)
	Save.add_coins(coins)
	Save.data["stats"]["kills"] = int(Save.data["stats"]["kills"]) + resources.kills
	var xp := {}
	var levels := {}
	for id in hero_mgr.roster:
		var h = hero_mgr.deployed.get(id)
		var gained := 30
		for hh in get_children():
			if hh is Hero and hh.id == id:
				gained += hh.kills * 6 + int(hh.damage_done / 120.0)
		if not victory:
			gained /= 2
		xp[id] = gained
		levels[id] = Save.add_xp(id, gained)
	return {"victory": victory, "coins": coins, "kills": resources.kills, "xp": xp, "levels": levels,
		"wave": waves.current_wave(), "spire": city.spire.hp / city.spire.max_hp}

# ------------------------------------------------------------------ smoke-test autopilot (AG_AUTO=1)

var _auto_t := 1.0
var _auto_i := 0
var _log_t := 0
const AUTO_SPOTS := [Vector3(8, 0, 8), Vector3(-8, 0, 8), Vector3(8, 0, -8), Vector3(-8, 0, -8), Vector3(10, 0, -5), Vector3(-5, 0, 10)]

func _autopilot(delta: float) -> void:
	_auto_t -= delta
	if _auto_t > 0.0:
		return
	_auto_t = 1.0
	_log_t += 1
	if _log_t % 5 == 0:
		print("[auto] t=%d wave=%d state=%s enemies=%d pending=%d energy=%d heroes=%d spire=%d kills=%d fps=%d" % [_log_t, waves.current_wave(), waves.state, enemies.size(), spawner.pending(), resources.energy, heroes.size(), city.spire.hp, resources.kills, Engine.get_frames_per_second()])
	if waves.state == "countdown" and waves.countdown > 3.0 and _auto_i >= 2:
		waves.call_early()
	for id in hero_mgr.roster:
		if hero_mgr.card_state(id) == "ready" and _auto_i < AUTO_SPOTS.size():
			hero_mgr.begin_place(id)
			hero_mgr.update_ghost(AUTO_SPOTS[_auto_i])
			if hero_mgr.confirm_place():
				_auto_i += 1
			break
	for h in heroes:
		if is_instance_valid(h) and h.ult_ready():
			h.trigger_ult()
			break
	for h in heroes:
		if is_instance_valid(h) and h.field_level < 3 and resources.energy > 500:
			hero_mgr.upgrade(h)
			break
