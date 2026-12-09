extends Node3D
## Game director: generates each campaign level (seeded map, biome, camps, secret grove,
## guardian), spawns the Warden and enemies, runs objectives, XP, loot, saving, the level
## results / next-level flow, the arena mode and all win/lose flow.

static var pending_mode := ""

const ENEMY_SCRIPT := preload("res://scripts/enemy.gd")
const INTERACT_SCRIPT := preload("res://scripts/interactables.gd")
const PICKUP_SCRIPT := preload("res://scripts/pickup.gd")

var world: Node3D
var cam: Node3D
var player: CharacterBody3D
var hud: CanvasLayer
var enemies: Array = []
var interactables: Array = []
var mode := "menu"
var input_enabled := false
var respawn_point := Vector3.ZERO
## Wallet lives in the Shop autoload; these forward to it so older code keeps working.
var coins: int:
	get:
		return Shop.coins
	set(v):
		if v > Shop.coins and mode == "adventure":
			Missions.track("coins", v - Shop.coins)
		Shop.coins = v
var shards: int:
	get:
		return Shop.gems
	set(v):
		Shop.gems = v
var objectives: Node
var potion_used_in_boss := false
var revived := false
var _sleep_t := 0.0
var _gate_toast := 0.0
var xp := 0
var second_wind_used := false
var boss: Node
var boss_fight := false
var arena_wave := 0
var _arena_timer := 0.0
var _arena_spawning := false
var secret_barrier: Node3D
var arena_gate: Node3D
var _menu_t := 0.0
var _quest_timer := 0.0
var _victory_shown := false
var guardian: Node
var portal: Node3D
var level_stats := {"time": 0.0, "kills": 0, "damage": 0.0, "chests": 0, "chests_total": 0}
var post: ColorRect
var _level_done := false

func _ready() -> void:
	if OS.get_environment("RS_FRESH") != "" and pending_mode == "":
		Save.reset()
	Sfx.muted = bool(Save.get_value("muted", false))
	Settings.apply()
	Shop.reload()
	xp = int(Save.get_value("xp", 0))
	Terrain.generate(int(Save.get_value("campaign_level", 1)))
	get_tree().node_added.connect(_on_node_added)
	_res_scale = float(Settings.get_opt("render_scale"))
	world = load("res://scripts/world.gd").new()
	add_child(world)
	world.build(quality())
	Fx.scene_root = self
	_add_post_process()

	cam = load("res://scripts/camera_rig.gd").new()
	add_child(cam)
	cam.camera.far = 95.0 if Settings.is_lite() else [120.0, 170.0, 260.0][quality()]
	Fx.camera_rig = cam

	player = load("res://scripts/player.gd").new()
	player.game = self
	player.cam = cam
	add_child(player)
	player.setup_from_save()
	player.died.connect(_on_player_died)
	cam.target = player
	cam.arm.add_excluded_object(player.get_rid())
	player.collision_mask = 1 | 4  # terrain/props + invisible map-edge walls

	hud = load("res://scripts/hud.gd").new()
	hud.game = self
	add_child(hud)
	Missions.on_complete = func(text: String):
		hud.toast("✔ Mission complete: %s" % text, Color(0.6, 1.0, 0.6))
		Sfx.play("level")

	var start: Vector2 = Terrain.CLEARINGS["start"][0]
	respawn_point = Terrain.ground(start + Vector2(0, -3)) + Vector3(0, 0.3, 0)
	player.global_position = respawn_point
	var look_dir: Vector2 = (Terrain.PATH[1] - start).normalized()
	player._face_instant(Vector3(look_dir.x, 0, look_dir.y))
	cam.yaw = atan2(-look_dir.x, -look_dir.y)
	cam.snap()

	if OS.get_environment("RS_SMOKE") != "":
		var sm := OS.get_environment("RS_SMOKE")
		if pending_mode == "" and (sm == "adventure" or sm == "arena" or sm == "tour"):
			pending_mode = "adventure" if sm == "tour" else sm
		add_child(load("res://tools/tour.gd" if sm == "tour" or sm == "menu" else "res://tools/smoke.gd").new())
	if pending_mode != "":
		var m := pending_mode
		pending_mode = ""
		_begin(m)
	else:
		mode = "menu"
		cam.cinematic = true
		cam.cine_from = player.global_position + Vector3(4, 2.4, -5)
		cam.cine_cam.global_position = cam.cine_from
		cam.cine_cam.make_current()
		hud.show_main_menu()

static func quality() -> int:
	return int(Settings.get_opt("quality"))

## Live-applied options (no reload needed): shadows, screen effects, HUD buttons.
## Every light and particle effect passes through here as it is created, so the
## per-device budget applies everywhere (torches, chests, relics, spells, boss auras).
## On the phone renderer each light re-draws every object it touches, so lights are
## the single biggest cost: Lite turns them off, other presets fade them out with distance.
func _on_node_added(n: Node) -> void:
	if n is OmniLight3D:
		var l := n as OmniLight3D
		if Settings.is_lite():
			l.visible = false
		else:
			l.distance_fade_enabled = true
			l.distance_fade_begin = [22.0, 32.0, 45.0][quality()]
			l.distance_fade_length = 6.0
		l.shadow_enabled = false
	elif n is CPUParticles3D and Settings.is_lite():
		var p := n as CPUParticles3D
		p.amount = maxi(1, p.amount / 2)

## Auto resolution: when the frame rate sags, render fewer pixels for a while instead of
## stuttering; climb back to the player's chosen resolution once it is steady again.
var _res_scale := 1.0
var _res_t := 0.0
var _res_good := 0.0
var _slow_secs := 0.0

func _update_resolution(delta: float) -> void:
	_res_t += delta
	if _res_t < 1.0:
		return
	_res_t = 0.0
	if not bool(Settings.get_opt("auto_res")) or get_tree().paused:
		return
	var target: float = min(float(Settings.get_opt("fps")), 60.0)
	var fps := Engine.get_frames_per_second()
	var top: float = float(Settings.get_opt("render_scale"))
	var floor_scale := 0.5
	if fps < target * 0.85:
		_res_good = 0.0
		_res_scale = max(floor_scale, _res_scale - (0.1 if fps < target * 0.6 else 0.05))
	elif fps >= target - 2.0:
		_res_good += 1.0
		if _res_good >= 4.0 and _res_scale < top:
			_res_good = 0.0
			_res_scale = min(top, _res_scale + 0.05)
	_res_scale = min(_res_scale, top)
	get_tree().root.scaling_3d_scale = _res_scale
	# still too slow at the lowest resolution for a while: suggest Lite once
	if _res_scale <= floor_scale + 0.01 and fps < target * 0.75 and not Settings.is_lite():
		_slow_secs += 1.0
		if _slow_secs >= 12.0 and not bool(Save.get_value("lite_offered", false)):
			Save.set_value("lite_offered", true)
			Settings.set_preset(0)
			hud.toast("Switched to Lite graphics for smoother play (change in Settings)", Color(0.6, 0.9, 1.0))
	else:
		_slow_secs = 0.0

func apply_live_settings() -> void:
	_res_scale = float(Settings.get_opt("render_scale"))
	for l in find_children("*", "OmniLight3D", true, false):
		_on_node_added(l)
		if not Settings.is_lite():
			l.visible = true
	if world and world.sun:
		world.sun.shadow_enabled = bool(Settings.get_opt("shadows"))
	if post:
		post.visible = bool(Settings.get_opt("effects"))
	if hud and hud.touch:
		hud.touch.button_scale = float(Settings.get_opt("button_scale"))
		hud.touch.modulate.a = float(Settings.get_opt("button_opacity"))

func _add_post_process() -> void:
	var cl := CanvasLayer.new()
	cl.layer = 1
	add_child(cl)
	post = ColorRect.new()
	post.set_anchors_preset(Control.PRESET_FULL_RECT)
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/post.gdshader")
	var q := quality()
	m.set_shader_parameter("sharpen", 0.3 if q >= 2 else 0.0)
	m.set_shader_parameter("aberration", 0.0015 if q >= 1 else 0.0)
	m.set_shader_parameter("grain", 0.03 if q >= 1 else 0.0)
	m.set_shader_parameter("fade", 1.0)
	post.material = m
	cl.add_child(post)
	post.visible = bool(Settings.get_opt("effects"))
	# fade in from black on every level load
	var tw := create_tween()
	tw.tween_method(func(v: float): m.set_shader_parameter("fade", v), 1.0, 0.0, 1.2)

func set_fade(v: float) -> void:
	if post and post.material:
		post.material.set_shader_parameter("fade", v)

# ---------------- mode flow ----------------

func start_mode(m: String) -> void:
	if mode != "menu":
		pending_mode = m
		get_tree().paused = false
		Engine.time_scale = 1.0
		get_tree().reload_current_scene()
		return
	_begin(m)

## Draw every combat effect once, hidden under the ground in front of the camera, so the
## phone compiles their shaders now instead of freezing on your first hit or spell.
func _warm_shaders() -> void:
	var c: Camera3D = cam.camera
	var fwd := -c.global_basis.z
	fwd.y = 0
	var at := player.global_position + fwd.normalized() * 6.0
	var p := Terrain.ground(Vector2(at.x, at.z)) - Vector3(0, 2.5, 0)
	Fx.slash(p, 0.0, 2.0, 0.0, Color(1, 0.9, 0.6))
	Fx.sparks(p, Color(1, 0.8, 0.4), 8, 1.0, 0.1)
	Fx.ring(p, 2.0, 0.3)
	Fx.shockwave(p, 2.0, Color(0.4, 0.8, 1.0))
	Fx.lightning(p - Vector3(0, 16, 0))
	var mi := MeshInstance3D.new()
	mi.mesh = SphereMesh.new()
	mi.material_override = Fx.glow_material(Color(0.5, 0.85, 1.0), 4.0)
	add_child(mi)
	mi.global_position = p
	var bolt: Node3D = load("res://scripts/projectile.gd").new()
	add_child(bolt)
	bolt.game = self
	bolt.setup(Color(0.45, 0.8, 1.0), 0.16)
	bolt.global_position = p
	bolt.set_physics_process(false)
	get_tree().create_timer(0.4).timeout.connect(func():
		mi.queue_free()
		if is_instance_valid(bolt):
			bolt.queue_free())

func _begin(m: String) -> void:
	mode = m
	_warm_shaders.call_deferred()
	cam.cinematic = false
	hud.show_hud()
	input_enabled = true
	if m == "adventure":
		_spawn_adventure()
		_update_quest()
		var news: String = load("res://scripts/objectives.gd").NEWS.get(Terrain.level, Terrain.biome["sub"])
		hud.title_card("LEVEL %d · %s" % [Terrain.level, Terrain.biome["name"].to_upper()], "%s  ·  %s" % [Terrain.layout_name, news], 2.8)
		# the first power is a gift: players feel it, then want to upgrade it
		if Terrain.level >= 2 and Shop.power_rank("lightning") == 0:
			Shop.buy_power("lightning")
			Shop.equip_power("lightning")
	else:
		_spawn_arena()

func return_to_menu() -> void:
	pending_mode = ""
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()

func respawn() -> void:
	pending_mode = "adventure"
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()

func toggle_pause() -> void:
	if mode == "menu" or not player.alive or _victory_shown or _level_done:
		return
	var p := not get_tree().paused
	get_tree().paused = p
	if p:
		hud.show_pause()
	else:
		hud.show_hud()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE or event.keycode == KEY_P:
			if hud.screen and get_tree().paused and mode != "menu":
				toggle_pause()
			elif not hud.screen:
				toggle_pause()
		elif event.keycode == KEY_I and not hud.screen and mode != "menu":
			get_tree().paused = true
			hud.show_inventory()

# ---------------- spawning ----------------

func spawn_enemy(kind: String, pos: Vector3, elite := false, aggro := false, group := "", variant := "") -> Node:
	var e: CharacterBody3D = ENEMY_SCRIPT.new()
	e.setup(kind, elite, variant)
	e.game = self
	add_child(e)
	var g := Terrain.ground(Vector2(pos.x, pos.z))
	e.global_position = g + Vector3(0, 0.2, 0)
	e.home = e.global_position
	e.set_meta("group", group)
	e.died.connect(_on_enemy_died)
	enemies.append(e)
	if aggro:
		e.aggro = true
		e.state = ENEMY_SCRIPT.S.CHASE
		Fx.sparks(g + Vector3(0, 0.4, 0), Color(0.6, 0.3, 1.0), 24, 3.0, 0.3)
	return e

func _group(center: Vector2, kinds: Array, group: String, spread := 3.0) -> Array:
	var out := []
	for i in kinds.size():
		var k: String = kinds[i]
		var elite := k.begins_with("elite_")
		if elite:
			k = k.substr(6)
		var a := TAU * i / kinds.size() + randf() * 0.5
		var p := center + Vector2(cos(a), sin(a)) * spread * (0.5 + randf() * 0.5)
		out.append(spawn_enemy(k, Vector3(p.x, 0, p.y), elite, false, group))
	return out

func _enemy_pool(lvl: int) -> Array:
	var pool := ["minion", "rogue"]
	if lvl >= 2:
		pool.append("mage")
	if lvl >= 3:
		pool.append("warrior")
	return pool

func _scale_enemy(e: Node) -> void:
	var L := Terrain.level
	e.max_hp *= Balance.enemy_hp(L)
	e.hp = e.max_hp
	e.dmg *= Balance.enemy_dmg(L)

func _spawn_adventure() -> void:
	var L := Terrain.level
	var rng := RandomNumberGenerator.new()
	rng.seed = Terrain.seed_value + 99
	var pool := _enemy_pool(L)
	# patrols between the waypoints
	for i in [1, 3, 5]:
		var a: Vector2 = Terrain.PATH[i]
		var b: Vector2 = Terrain.PATH[i + 1]
		var mid := a.lerp(b, 0.5)
		if Terrain.clearing_blend(mid) > 0.2:
			continue
		var kinds := []
		for k in 2 + int(L >= 3):
			kinds.append(pool[rng.randi() % pool.size()])
		for e in _group(mid, kinds, "patrol%d" % i, 2.2):
			_scale_enemy(e)
	# camps: every camp has a guarded golden chest
	var opened: Array = Save.get_value("chests", [])
	for ci in Terrain.CAMPS.size():
		var nm: String = Terrain.CAMPS[ci]
		var c: Vector2 = Terrain.CLEARINGS[nm][0]
		var kinds := []
		for k in mini(3 + L / 2 + ci, 7):
			kinds.append(pool[rng.randi() % pool.size()])
		if L >= 2 and ci == Terrain.CAMPS.size() - 1:
			kinds[0] = "elite_" + ("warrior" if L >= 3 else "rogue")
		var guards := _group(c, kinds, nm, 4.5)
		for e in guards:
			_scale_enemy(e)
		var reward := {"coins": int((30 + L * 10) * Balance.coin_scale(L)), "potions": 1 if ci == 0 else 0, "shards": 1 if ci == Terrain.CAMPS.size() - 1 else 0}
		var off := Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)).normalized() * 4.0
		_chest(nm + "_chest", c + off, true, reward, guards, opened, rng.randf() * TAU)
	# hidden grove off the first camp
	if Terrain.has_secret:
		var sc: Vector2 = Terrain.CLEARINGS["secret"][0]
		var sg := _group(sc, ["rogue", "rogue", "elite_minion"], "secret", 3.5)
		for e in sg:
			_scale_enemy(e)
		_chest("secret_chest", sc + Vector2(0, -2.5), true, {"coins": int((60 + L * 12) * Balance.coin_scale(L)), "potions": 1, "shards": 3}, sg, opened, 0.0)
	# a plain chest somewhere along the path
	var pc: Vector2 = Terrain.PATH[4].lerp(Terrain.PATH[5], 0.3)
	_chest("path_chest", pc + Vector2(3.6, 0), false, {"coins": int((20 + L * 5) * Balance.coin_scale(L)), "potions": 1}, [], opened, rng.randf() * TAU)
	level_stats["chests_total"] = Terrain.CAMPS.size() + 2

	# a full boss guards the ruins on every level, cycling through the roster
	var arena: Vector2 = Terrain.CLEARINGS["arena"][0]
	var variant: String = ENEMY_SCRIPT.BOSS_ORDER[(L - 1) % ENEMY_SCRIPT.BOSS_ORDER.size()]
	guardian = spawn_enemy("boss", Vector3(arena.x, 0, arena.y - 5), false, false, "boss", variant)
	guardian.facing = 0.0
	guardian.visual.rotation.y = 0.0
	guardian.max_hp *= Balance.boss_hp(L)
	guardian.hp = guardian.max_hp
	guardian.dmg *= Balance.boss_dmg(L)
	if L % 5 == 0:
		guardian.display_name = "Champion " + guardian.display_name
	objectives = load("res://scripts/objectives.gd").new()
	objectives.game = self
	add_child(objectives)
	objectives.setup()
	boss = guardian
	hud.boss = null

	var start: Vector2 = Terrain.CLEARINGS["start"][0]
	var fwd: Vector2 = (Terrain.PATH[1] - start).normalized()
	var side := fwd.orthogonal()
	var ws: Node3D = INTERACT_SCRIPT.new()
	ws.game = self
	ws.kind = "waystone"
	add_child(ws)
	ws.global_position = Terrain.ground(start - fwd * 2.0)
	ws.build()
	interactables.append(ws)
	_build_hub(start, fwd, side)

## Spawn camp: four market stalls ring the start clearing (Blacksmith, Alchemist,
## Power Shrine, Mission Board), each facing the waystone at the centre.
func _build_hub(start: Vector2, fwd: Vector2, side: Vector2) -> void:
	var spots := {
		"blacksmith": start + side * 6.5 - fwd * 0.5,
		"alchemist": start - side * 6.5 - fwd * 0.5,
		"shrine": start + side * 4.2 - fwd * 6.2,
		"board": start - side * 4.2 - fwd * 6.2,
	}
	var centre := start - fwd * 2.0
	for k in spots:
		var p: Vector2 = spots[k]
		var st: Node3D = INTERACT_SCRIPT.new()
		st.game = self
		st.kind = "stall"
		st.stall = k
		add_child(st)
		st.global_position = Terrain.ground(p)
		var to_c := centre - p
		st.rotation.y = atan2(to_c.x, to_c.y)
		st.build()
		interactables.append(st)

func on_stall(which: String) -> void:
	Sfx.play("ui")
	get_tree().paused = true
	if which == "board":
		hud.show_missions("hub")
	else:
		hud.show_shop(INTERACT_SCRIPT.STALLS[which]["tab"], "hub")

func _chest(id: String, p: Vector2, golden: bool, reward: Dictionary, guards: Array, opened: Array, yaw: float) -> void:
	id = "L%d_%s" % [Terrain.level, id]
	var c: Node3D = INTERACT_SCRIPT.new()
	c.game = self
	c.kind = "chest"
	c.id = id
	c.golden = golden
	c.reward = reward
	c.guarded_by = guards
	c.used = opened.has(id)
	add_child(c)
	c.global_position = Terrain.ground(p)
	c.rotation.y = yaw
	c.build()
	interactables.append(c)

func _barrier(pos: Vector3, yaw: float, width: float, color: Color) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	n.global_position = Terrain.ground(Vector2(pos.x, pos.z)) - Vector3(0, 0.5, 0)
	n.rotation.y = yaw
	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(width, 4.5)
	mi.mesh = qm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var gt := GradientTexture2D.new()
	var g := Gradient.new()
	g.set_color(0, Color(color, 0.0))
	g.add_point(0.5, Color(color, 0.25))
	g.set_color(1, Color(color, 0.9))
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0, 1)
	m.albedo_texture = gt
	mi.material_override = m
	mi.position.y = 2.25
	mi.rotation.y = PI * 0.5
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	var sp := Fx.trail_particles(color)
	sp.amount = 30
	sp.lifetime = 1.5
	sp.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	sp.emission_box_extents = Vector3(0.1, 0.2, width * 0.5)
	sp.gravity = Vector3(0, 1.2, 0)
	sp.position.y = 0.6
	n.add_child(sp)
	sp.emitting = true
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.6, 6.0, width)
	cs.shape = box
	cs.position.y = 3.0
	b.add_child(cs)
	n.add_child(b)
	return n

func _remove_barrier(b: Node3D) -> void:
	if not is_instance_valid(b):
		return
	var tw := b.create_tween()
	tw.tween_property(b, "position:y", b.position.y - 5.0, 1.2)
	tw.tween_callback(b.queue_free)

# ---------------- per frame ----------------

func _process(delta: float) -> void:
	_update_resolution(delta)
	world.set_player_position(player.global_position)
	world.follow_camera(cam.global_position)
	if post and post.material and player:
		var low: float = clamp(0.35 - player.hp / player.max_hp, 0.0, 0.35) / 0.35
		post.material.set_shader_parameter("hurt", low * 0.8 + hud._flash * 0.6)
	if mode == "menu":
		_menu_t += delta * 0.12
		var c := player.global_position
		cam.cine_from = c + Vector3(sin(_menu_t + 0.8) * 5.5, 2.2, cos(_menu_t + 0.8) * 5.5)
		var side: Vector3 = (c - cam.cine_from).cross(Vector3.UP).normalized()
		cam.cine_look = c + Vector3(0, 1.2, 0) - side * 1.9
		return
	_sleep_t -= delta
	if _sleep_t <= 0.0:
		_sleep_t = 0.25
		_update_sleep()
	_quest_timer -= delta
	if _quest_timer <= 0.0 and mode == "adventure":
		_quest_timer = 0.5
		_update_quest()
	_update_interact()
	if mode == "adventure" and player.alive and not _level_done:
		level_stats["time"] += delta
	if mode == "adventure" and objectives:
		objectives.update(delta)
	_gate_toast -= delta
	if mode == "adventure" and not boss_fight and is_instance_valid(boss) and boss.alive and player.alive:
		var arena: Vector2 = Terrain.CLEARINGS["arena"][0]
		if Vector2(player.global_position.x, player.global_position.z).distance_to(arena) < 13.5:
			if objectives.all_done():
				_start_boss_fight()
			elif _gate_toast <= 0.0:
				_gate_toast = 4.0
				hud.toast("Finish your tasks to challenge %s" % boss.display_name.get_slice(",", 0), Color(1, 0.7, 0.4))
	if is_instance_valid(portal) and not _level_done and player.alive:
		if player.global_position.distance_to(portal.global_position + Vector3(0, 0.5, 0)) < 1.9:
			_enter_portal()
	if mode == "arena":
		_arena_update(delta)

## Enemies far from the Warden are switched off entirely (no AI, no animation, not drawn),
## so the phone only pays for the fights that are actually near you.
const WAKE_DIST := 40.0
const SLEEP_DIST := 46.0

func _update_sleep() -> void:
	var pp := player.global_position
	for e in enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		var d: float = e.global_position.distance_to(pp)
		var asleep: bool = e.process_mode == Node.PROCESS_MODE_DISABLED
		var keep_awake: bool = (e == boss and boss_fight) or (e.aggro and d < 60.0)
		if asleep and (d < WAKE_DIST or keep_awake):
			e.process_mode = Node.PROCESS_MODE_INHERIT
			e.visible = true
		elif not asleep and d > SLEEP_DIST and not keep_awake:
			e.process_mode = Node.PROCESS_MODE_DISABLED
			e.visible = false

func _update_interact() -> void:
	var best: Node = null
	var best_d := 1e9
	for it in interactables:
		if not it.available():
			continue
		var d: float = it.global_position.distance_to(player.global_position)
		if d < it.radius and d < best_d:
			best_d = d
			best = it
	player.interact_target = best

# ---------------- quests ----------------

func _group_alive(g: String) -> int:
	var n := 0
	for e in enemies:
		if e.alive and e.get_meta("group", "") == g:
			n += 1
	return n

func _opened(id: String) -> bool:
	return (Save.get_value("chests", []) as Array).has("L%d_%s" % [Terrain.level, id])

func camps_left() -> int:
	var n := 0
	for c in Terrain.CAMPS:
		if _group_alive(c) > 0:
			n += 1
	return n

## World position the objective marker points at (or null when there is none).
func objective_pos():
	if mode != "adventure":
		return null
	if is_instance_valid(portal):
		return portal.global_position + Vector3(0, 1.7, 0)
	if boss_fight and is_instance_valid(guardian):
		return null
	var t = objectives.target(player.global_position) if objectives else null
	if t != null:
		return t
	if is_instance_valid(guardian) and guardian.alive:
		return Terrain.ground(Terrain.CLEARINGS["arena"][0]) + Vector3(0, 2.5, 0)
	return null

func _update_quest() -> void:
	if mode != "adventure" or objectives == null:
		return
	var title := ""
	var text := ""
	if is_instance_valid(portal):
		title = "Enter the Portal"
		text = "The way to Level %d is open." % (Terrain.level + 1)
	elif boss_fight and is_instance_valid(guardian):
		title = "Defeat %s" % guardian.display_name.get_slice(",", 0)
		text = "Dodge the glowing attacks, hit his back, punish when he is VULNERABLE."
	elif objectives.all_done():
		title = "Face the Boss"
		text = "%s waits in the ruins at the end of the path." % guardian.display_name.get_slice(",", 0)
	else:
		title = "Level %d Tasks" % Terrain.level
		var lines := []
		for k in objectives.tasks:
			lines.append(objectives.line(k))
		text = "\n".join(lines)
	if hud.quest_title.text != title:
		hud.set_quest(title, text)
		if hud.quest_title.text != "":
			Sfx.play("ui")
	else:
		hud.quest_text.text = text

# ---------------- rewards ----------------

func xp_needed() -> int:
	return 60 + player.level * 45

func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_needed():
		xp -= xp_needed()
		player.add_level()
		Save.set_value("level", player.level)
		Sfx.play("level")
		hud.title_card("LEVEL %d" % player.level, _level_reward_text(player.level), 1.4)
		Fx.shockwave(player.global_position, 4.0, Color(1.0, 0.85, 0.4))
		Fx.sparks(player.global_position + Vector3(0, 1, 0), Color(1, 0.85, 0.4), 40, 5.0, 0.25)
	Save.set_value("xp", xp)

func _level_reward_text(l: int) -> String:
	match l:
		3:
			return "Ability unlocked: Iron Skin"
		4:
			return "Ability unlocked: Second Wind"
		5:
			return "Ability unlocked: Battle Fury"
	return "Health, stamina and damage increased"

func _on_enemy_died(e: Node) -> void:
	enemies.erase.call_deferred(e)
	level_stats["kills"] += 1
	if mode == "adventure":
		Missions.track("kills")
		if e.elite:
			Missions.track("elites")
	# a group wiped out: brief slow-motion beat
	var g: String = e.get_meta("group", "")
	if g != "" and g != "arena" and _group_alive(g) == 0 and e != guardian:
		Fx.slow_mo(0.35, 0.45)
		if g.begins_with("camp"):
			Missions.track("camps")
	if e == player.lock_target:
		player.lock_target = null
		cam.lock_target = null
	var t: Dictionary = e.t
	var gain: int = t["xp"] * (3 if e.elite else 1)
	add_xp(gain)
	Fx.number(e.global_position + Vector3(0, 2.6 * e.scale_factor, 0), "+%d XP" % gain, Color(0.8, 0.6, 1.0))
	var cr: Vector2i = t["coins"]
	var n := int(randi_range(cr.x, cr.y) * (2 if e.elite else 1) * (Balance.coin_scale(Terrain.level) if mode == "adventure" else 1.0))
	var drops := clampi(n / 3, 1, 8) if not e.is_boss else 20
	for i in drops:
		_drop("coin", n / drops if i > 0 else n - (n / drops) * (drops - 1), e.global_position + Vector3(0, 1, 0))
	if e.elite:
		_drop("shard", 2, e.global_position + Vector3(0, 1, 0))
	elif (e.type == "warrior" or e.type == "mage") and randf() < 0.3:
		_drop("shard", 1, e.global_position + Vector3(0, 1, 0))
	if randf() < 0.07:
		_drop("potion", 1, e.global_position + Vector3(0, 1, 0))
	if e == guardian and mode == "adventure":
		_on_boss_defeated()
	if mode == "arena":
		_check_wave_clear()

func _drop(kind: String, amount: int, pos: Vector3) -> void:
	if amount <= 0:
		return
	var p: Node3D = PICKUP_SCRIPT.new()
	p.game = self
	p.kind = kind
	p.amount = amount
	add_child(p)
	p.global_position = pos

func collect(kind: String, amount: int, _pos: Vector3) -> void:
	match kind:
		"coin":
			Shop.add_coins(amount)
			Sfx.play("coin")
			return
		"shard":
			shards += amount
			hud.toast("+%d Gem%s" % [amount, "s" if amount > 1 else ""], Color(0.6, 0.9, 1.0))
		"potion":
			if player.potions < player.potion_cap():
				player.potions += 1
				Save.set_value("potions", player.potions)
			hud.toast("+1 Healing Draught", Color(1.0, 0.5, 0.5))
	Sfx.play("pickup")

func owned_weapons() -> Array:
	return Shop.owned_weapons()

func unlocked_skins() -> Array:
	var s := ["steel"]
	if Save.get_value("skin_shadow", false):
		s.append("shadow")
	if Save.get_value("boss_defeated", false) or Save.get_value("skin_gold", false):
		s.append("gold")
	return s

func upgrade_weapon(id: String) -> void:
	if Shop.upgrade_weapon(id):
		hud.toast("%s upgraded to Lv %d" % [player.WEAPONS[id]["name"], Shop.weapon_level(id)], Color(1, 0.85, 0.45))

## Out of potions mid-fight: one tap buys a potion with coins and drinks it at once.
## Not enough coins: offer a free potion for a rewarded ad (the most natural ad moment).
func quick_potion() -> void:
	if buy_potion():
		hud.toast("Bought a potion  −◆%d" % Shop.potion_price(), Color(0.6, 1.0, 0.6))
		player.drink_potion()
	elif player.potions >= player.potion_cap():
		pass
	else:
		hud.show_potion_offer()

func buy_potion() -> bool:
	if player.potions >= player.potion_cap() or not Shop.spend(Shop.potion_price()):
		return false
	player.potions += 1
	Save.set_value("potions", player.potions)
	return true

func give_potion() -> void:
	player.potions = mini(player.potions + 1, player.potion_cap())
	Save.set_value("potions", player.potions)
	Sfx.play("pickup")

## Called by the shop after any purchase so stats apply immediately.
func on_purchase() -> void:
	if player:
		player.refresh_upgrades()

func on_chest_opened(c: Node) -> void:
	Missions.track("chests")
	var opened: Array = Save.get_value("chests", [])
	if not opened.has(c.id):
		opened.append(c.id)
		Save.set_value("chests", opened)
	var r: Dictionary = c.reward
	var base: Vector3 = c.global_position + Vector3(0, 1.0, 0)
	if r.has("coins"):
		for i in 6:
			_drop("coin", r["coins"] / 6 + (r["coins"] % 6 if i == 0 else 0), base)
	if r.has("shards"):
		_drop("shard", r["shards"], base)
	if r.has("potions"):
		for i in r["potions"]:
			_drop("potion", 1, base)
	if r.has("weapon"):
		var w: Array = owned_weapons().duplicate()
		if not w.has(r["weapon"]):
			w.append(r["weapon"])
			Save.set_value("weapons", w)
		var wd: Dictionary = player.WEAPONS[r["weapon"]]
		player.equip(r["weapon"])
		hud.title_card(wd["name"].to_upper(), "New weapon: %s  ·  Weapon Art: %s" % [wd["kind"], wd["art"]], 2.0)
		Sfx.play("level")
	level_stats["chests"] += 1
	if r.has("skin") and not Save.get_value("skin_shadow", false):
		Save.set_value("skin_shadow", true)
		hud.toast("Appearance unlocked: Shadow armor", Color(0.8, 0.7, 1.0))
	_update_quest()

func on_rune_activated(_r: Node) -> void:
	Save.set_value("rune", true)
	hud.title_card("THE HIDDEN TRAIL", "An ancient seal fades to the west", 1.8)
	_remove_barrier(secret_barrier)
	add_xp(25)
	_update_quest()

func on_waystone(_w: Node, p: Node) -> void:
	p.hp = p.max_hp
	p.stamina = p.max_stamina
	if p.potions < 3:
		p.potions = 3
		Save.set_value("potions", 3)
	respawn_point = p.global_position
	Fx.sparks(p.global_position + Vector3(0, 1, 0), Color(0.5, 0.9, 1.0), 30, 3.0, 0.25)
	Sfx.play("level")
	get_tree().paused = true
	hud.show_shop("Upgrades", "waystone")

func close_waystone() -> void:
	get_tree().paused = false
	hud.show_hud()
	hud.toast("Rested. Health and draughts restored.", Color(0.6, 0.9, 1.0))

func show_toast(t: String) -> void:
	hud.toast(t)

func flash_damage() -> void:
	hud.flash()

func apply_quality(q: int) -> void:
	Settings.set_preset(q)

# ---------------- boss ----------------

func _start_boss_fight() -> void:
	boss_fight = true
	potion_used_in_boss = false
	input_enabled = false
	Controls.clear()
	player.velocity = Vector3.ZERO
	player.state = 0
	var arena: Vector2 = Terrain.CLEARINGS["arena"][0]
	arena_gate = _barrier(Vector3(arena.x, 0, arena.y + 15.8), 0.0 + PI * 0.5, 8.0, Color(1.0, 0.3, 0.15))
	cam.cinematic = true
	var bp: Vector3 = boss.global_position
	var hgt := 3.6
	cam.cine_from = bp + Vector3(2.5, hgt * 0.9, 9.0)
	cam.cine_look = bp + Vector3(0, hgt, 0)
	boss.wake()
	hud.title_card(boss.display_name.get_slice(",", 0).to_upper(), boss.display_name.get_slice(",", 1).strip_edges() + "  ·  " + boss.boss_title, 2.2)
	hud.hud.visible = false
	Sfx.play("roar")
	await get_tree().create_timer(3.4).timeout
	cam.cinematic = false
	input_enabled = true
	if not hud.screen:
		hud.hud.visible = true
	hud.boss = boss
	_update_quest()

func on_boss_phase(n: int) -> void:
	Fx.shake(1.0, 0.6)
	var nm: String = boss.display_name.get_slice(",", 0) if is_instance_valid(boss) else "The boss"
	if n == 2:
		hud.toast("%s grows stronger!" % nm, Color(1, 0.55, 0.4))
	else:
		hud.toast("%s is ENRAGED!" % nm, Color(1, 0.35, 0.25))

func _on_boss_defeated() -> void:
	boss_fight = false
	Missions.track("boss")
	if not potion_used_in_boss:
		Missions.track("nopotion")
	if guardian and guardian.boss_id == "varkhul":
		Save.set_value("boss_defeated", true)
	_remove_barrier(arena_gate)
	for e in enemies:
		if e.alive and e != guardian and e.get_meta("group", "") == "":
			e.take_damage(9999, e.global_position, true, 0)
	Engine.time_scale = 0.25
	Fx.shake(1.5, 1.0)
	Sfx.play("victory")
	hud.boss = null
	await get_tree().create_timer(1.4, true, false, true).timeout
	Engine.time_scale = 1.0
	if guardian:
		_drop("shard", 3 + Terrain.level / 2, guardian.global_position + Vector3(0, 1.5, 0))
	var arena: Vector2 = Terrain.CLEARINGS["arena"][0]
	portal = world.build_portal(Terrain.ground(arena + Vector2(0, -2)))
	hud.title_card("BOSS DEFEATED", "A portal opens to Level %d" % (Terrain.level + 1), 1.8)
	_update_quest()

func _enter_portal() -> void:
	_level_done = true
	input_enabled = false
	Controls.clear()
	player.velocity = Vector3.ZERO
	Sfx.play("portal")
	Fx.shockwave(portal.global_position, 5.0, Color(0.5, 0.85, 1.0))
	var tw := create_tween()
	tw.tween_property(player.visual, "scale", Vector3.ONE * 0.05, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	await tw.finished
	var stars := level_stars()
	Missions.track("levels")
	if stars >= 3:
		Missions.track("stars")
	var key := "stars_L%d" % Terrain.level
	if stars > int(Save.get_value(key, 0)):
		Save.set_value(key, stars)
	var bonus := int((120 + stars * 40) * Balance.coin_scale(Terrain.level))
	if Shop.has_perk("double_coins"):
		bonus *= 2
	coins += bonus
	add_xp(40 + Terrain.level * 20)
	hud.show_level_complete(level_stats, stars, bonus)

func level_stars() -> int:
	var s := 1
	var par := 240.0 + Terrain.level * 30.0
	if level_stats["time"] <= par:
		s += 1
	if level_stats["chests"] >= level_stats["chests_total"]:
		s += 1
	return s

func next_level() -> void:
	Save.set_value("campaign_level", Terrain.level + 1)
	Save.set_value("best_level", max(int(Save.get_value("best_level", 1)), Terrain.level + 1))
	Save.set_value("chests", [])
	var tw := create_tween()
	tw.tween_method(set_fade, 0.0, 1.0, 0.5)
	await tw.finished
	pending_mode = "adventure"
	get_tree().paused = false
	Engine.time_scale = 1.0
	get_tree().reload_current_scene()

func resume_after_victory() -> void:
	_victory_shown = false
	input_enabled = true
	hud.show_hud()
	hud.boss = null
	_update_quest()

## Get back up where you fell (rewarded ad or gems).
func revive() -> void:
	revived = true
	player.heal_full()
	player.iframes = 2.5
	player.potions = max(player.potions, 1)
	for e in enemies:
		if e.alive and e.global_position.distance_to(player.global_position) < 6.0:
			e.knockback((e.global_position - player.global_position).normalized() * 12.0)
	Fx.shockwave(player.global_position, 6.0, Color(1.0, 0.9, 0.5))
	Sfx.play("heal")
	input_enabled = true
	hud.show_hud()

func _on_player_died() -> void:
	input_enabled = false
	cam.lock_target = null
	await get_tree().create_timer(2.2).timeout
	if mode == "arena":
		var best := int(Save.get_value("arena_best", 0))
		if arena_wave > best:
			Save.set_value("arena_best", arena_wave)
		hud.show_defeat(arena_wave)
	else:
		hud.show_defeat(0)

# ---------------- arena ----------------

func _spawn_arena() -> void:
	var arena: Vector2 = Terrain.CLEARINGS["arena"][0]
	player.global_position = Terrain.ground(arena + Vector2(0, 6)) + Vector3(0, 0.3, 0)
	respawn_point = player.global_position
	player._face_instant(Vector3(0, 0, -1))
	cam.yaw = 0.0
	cam.snap()
	player.potions = max(player.potions, 3)
	arena_gate = _barrier(Vector3(arena.x, 0, arena.y + 15.8), PI * 0.5, 8.0, Color(1.0, 0.3, 0.15))
	hud.set_quest("Arena Trials", "Survive the endless waves. Best: wave %d" % int(Save.get_value("arena_best", 0)))
	hud.title_card("ARENA TRIALS", "How long can the Warden stand?", 1.6)
	arena_wave = 0
	_arena_timer = 2.5

func _arena_update(delta: float) -> void:
	if not player.alive:
		return
	if _arena_timer > 0.0:
		_arena_timer -= delta
		if _arena_timer <= 0.0:
			_next_wave()

func _next_wave() -> void:
	arena_wave += 1
	var arena: Vector2 = Terrain.CLEARINGS["arena"][0]
	var count := mini(2 + arena_wave, 9)
	var pool := ["minion"]
	if arena_wave >= 2:
		pool.append("rogue")
	if arena_wave >= 3:
		pool.append("mage")
	if arena_wave >= 4:
		pool.append("warrior")
	hud.title_card("WAVE %d" % arena_wave, "Elite incoming!" if arena_wave % 5 == 0 else "", 0.9)
	Sfx.play("roar")
	for i in count:
		var a := TAU * i / count + randf() * 0.3
		var p := arena + Vector2(cos(a), sin(a)) * randf_range(8.0, 11.0)
		var kind: String = pool.pick_random()
		var elite := arena_wave % 5 == 0 and i == 0
		if elite:
			kind = "warrior"
		var e := spawn_enemy(kind, Vector3(p.x, 0, p.y), elite, true, "arena")
		e.max_hp *= 1.0 + arena_wave * 0.06
		e.hp = e.max_hp
	if arena_wave % 3 == 0 and player.potions < 5:
		player.potions += 1
		hud.toast("+1 Healing Draught", Color(1.0, 0.5, 0.5))

func _check_wave_clear() -> void:
	await get_tree().process_frame
	for e in enemies:
		if e.alive:
			return
	if arena_wave > int(Save.get_value("arena_best", 0)):
		Save.set_value("arena_best", arena_wave)
	hud.toast("Wave %d cleared!" % arena_wave, Color(1, 0.85, 0.45))
	_arena_timer = 3.0
