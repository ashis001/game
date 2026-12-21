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
var finisher_busy := false
var finisher_target: Node = null
var _next_finisher := 0.0
static var arrive_from_story := false   # the opening story just ended: drop the prince into the menu
var _just_arrived := false
var cutscene := false   # HUD and touch controls stay hidden while true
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
	# RS_LEVEL (test drivers only) shows a given level's map and biome without touching the save
	var lvl_override := OS.get_environment("RS_LEVEL") if OS.get_environment("RS_SMOKE") != "" else ""
	Terrain.generate(int(lvl_override) if lvl_override != "" else int(Save.get_value("campaign_level", 1)))
	get_tree().node_added.connect(_on_node_added)
	_res_scale = Settings.max_render_scale()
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
		if pending_mode == "" and (sm == "adventure" or sm == "arena" or sm == "tour" or sm == "vfx"):
			pending_mode = "adventure" if sm == "tour" or sm == "vfx" else sm
		var driver := "res://tools/smoke.gd"
		if sm == "tour" or sm == "menu":
			driver = "res://tools/tour.gd"
		elif sm == "vfx":
			driver = "res://tools/vfx_demo.gd"
		add_child(load(driver).new())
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
		if arrive_from_story:
			arrive_from_story = false
			_story_arrival()
		else:
			hud.show_main_menu()

static func quality() -> int:
	return int(Settings.get_opt("quality"))

## Live-applied options (no reload needed): shadows, screen effects, HUD buttons.
## Every light and particle effect passes through here as it is created, so the
## per-device budget applies everywhere (torches, chests, relics, spells, boss auras).
## On the phone renderer each light re-draws every object it touches, so lights are
## the single biggest cost: Lite turns them off, other presets fade them out with distance.
func _on_node_added(n: Node) -> void:
	if n is MeshInstance3D:
		# effects and props often set their mesh right after adding the node: trim on the next idle
		_trim_mesh.call_deferred(n)
	elif n is OmniLight3D:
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

const WorldScript := preload("res://scripts/world.gd")
func _trim_mesh(n) -> void:
	# untyped on purpose: the node may already be freed by the time this deferred call runs
	if is_instance_valid(n) and n is MeshInstance3D and (n as MeshInstance3D).mesh is PrimitiveMesh:
		WorldScript.trim_primitive((n as MeshInstance3D).mesh)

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
	var top: float = Settings.max_render_scale()
	var floor_scale := minf(0.5, top * 0.7)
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
	_res_scale = Settings.max_render_scale()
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
	# phones/tablets: overlay version that does not copy the whole rendered screen every frame
	m.shader = load("res://shaders/post_lite.gdshader" if Settings.mobile else "res://shaders/post.gdshader")
	var q := quality()
	m.set_shader_parameter("sharpen", 0.15 if q >= 2 else 0.0)
	m.set_shader_parameter("aberration", 0.0008 if q >= 1 else 0.0)
	m.set_shader_parameter("grain", 0.012 if q >= 1 else 0.0)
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
		Fx.reset_time()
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
		if _just_arrived:
			# he fell into this land moments ago; don't drop him a second time
			_just_arrived = false
			hud.title_card(Terrain.biome["name"].to_upper(), "LAND %d" % Terrain.level, 2.6)
		elif OS.get_environment("RS_SMOKE") != "tour":
			_sky_landing()   # shows the land's title once the hero has touched down
		else:
			hud.title_card(Terrain.biome["name"].to_upper(), "LAND %d" % Terrain.level, 2.6)
		# the first power is a gift: players feel it, then want to upgrade it
		if Shop.power_rank("titan") == 0:
			Shop.buy_power("titan")
			Shop.equip_power("titan")
		if Terrain.level >= 2 and Shop.power_rank("lightning") == 0:
			Shop.buy_power("lightning")
			Shop.equip_power("lightning")
	else:
		_spawn_arena()

func return_to_menu() -> void:
	pending_mode = ""
	get_tree().paused = false
	Fx.reset_time()
	get_tree().reload_current_scene()

func respawn() -> void:
	pending_mode = "adventure"
	get_tree().paused = false
	Fx.reset_time()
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
	var pool := ["minion", "rogue", "pyro"]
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
	var variant: String = Terrain.biome.get("boss", ENEMY_SCRIPT.BOSS_ORDER[(L - 1) % ENEMY_SCRIPT.BOSS_ORDER.size()])
	guardian = spawn_enemy("boss", Vector3(arena.x, 0, arena.y - 5), false, false, "boss", variant)
	guardian.facing = 0.0
	guardian.visual.rotation.y = 0.0
	# the boss is not here yet: it rises from a rift when the fight begins
	guardian.visual.visible = false
	if guardian.aura:
		guardian.aura.visible = false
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

var _perf_log := OS.get_environment("RS_PERFLOG") != "" or OS.has_feature("mobile")
var _perf_file: FileAccess
var _perf_t := 0.0
var _perf_frames := 0
var _perf_worst := 0.0

## RS_PERFLOG=1 (set when launching on a test device): one line of real performance every 3 s.
func _log_perf(delta: float) -> void:
	_perf_t += delta
	_perf_frames += 1
	_perf_worst = maxf(_perf_worst, delta)
	if _perf_t < 3.0:
		return
	var line := "PERF L%d fps=%.1f worst_ms=%.1f scale=%.2f draws=%d tris=%d tier=%s q=%d" % [Terrain.level, _perf_frames / _perf_t, _perf_worst * 1000.0,
		get_tree().root.scaling_3d_scale, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)), Settings.device_tier(), quality()]
	print(line)
	# on phones and tablets the console is not reachable, so keep the last session's numbers in a small file
	if OS.has_feature("mobile"):
		if _perf_file == null:
			_perf_file = FileAccess.open("user://perf.log", FileAccess.WRITE)
		if _perf_file and _perf_file.get_length() < 200000:
			_perf_file.store_line(line)
			_perf_file.flush()
	_perf_t = 0.0
	_perf_frames = 0
	_perf_worst = 0.0

func _process(delta: float) -> void:
	if _perf_log:
		_log_perf(delta)
	_update_resolution(delta)
	world.set_player_position(player.global_position)
	world.follow_camera(cam.global_position)
	if post and post.material and player:
		# red edges only when health is under 15% (same rule as the HUD's blood overlay)
		var frac: float = player.hp / player.max_hp
		var low: float = clamp(0.15 - frac, 0.0, 0.15) / 0.15
		post.material.set_shader_parameter("hurt", (low * 0.8 + hud._flash * 0.6) if frac < 0.15 else 0.0)
	if mode == "menu":
		if cutscene:
			return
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
	_lava_burn(delta)
	if mode == "adventure" and player.alive and not _level_done:
		level_stats["time"] += delta
	if mode == "adventure" and objectives:
		objectives.update(delta)
	_gate_toast -= delta
	if cutscene and hud.hud.visible:
		hud.hud.visible = false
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

var _burn_t := 0.0
## Cinder Caldera: wading into the lava lakes burns (the path itself is always safe ground).
func _lava_burn(delta: float) -> void:
	if Terrain.biome.get("theme", "") != "lava" or not player.alive or player.scripted:
		return
	_burn_t -= delta
	var pp: Vector3 = player.global_position
	if pp.y > Terrain.WATER_LEVEL + 0.15 or Terrain.height(pp.x, pp.z) > Terrain.WATER_LEVEL - 0.05:
		return
	if _burn_t <= 0.0:
		_burn_t = 0.5
		player.take_damage(player.max_hp * 0.06, pp + Vector3(0, -1, 0), null, true)
		Fx.sparks(pp + Vector3(0, 0.3, 0), Color(1.0, 0.5, 0.15), 14, 3.0, 0.12)

func _update_interact() -> void:
	var best: Node = null
	var best_d := 1e9
	for it in interactables:
		if not it.available():
			continue
		var d: float = it.global_position.distance_to(player.global_position)
		if it.kind == "chest":
			# chests open by themselves when the hero walks up: no button
			if d < it.radius and player.alive and it.locked_reason() == "":
				it.interact(player)
			continue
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
	elif not is_instance_valid(guardian) or not guardian.alive:
		title = "Victory"
		text = "The light gathers around you."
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
		pass  # no text: the effect says it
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

func _drop(kind: String, amount: int, pos: Vector3, fountain := false) -> void:
	if amount <= 0:
		return
	var p: Node3D = PICKUP_SCRIPT.new()
	p.game = self
	p.kind = kind
	p.amount = amount
	if fountain:
		var a := randf() * TAU
		var out := randf_range(1.6, 3.2)
		p.vel = Vector3(cos(a) * out, randf_range(7.0, 9.5), sin(a) * out)
		p.hold = randf_range(1.5, 2.1)
		p.big = true
	add_child(p)
	p.global_position = pos

func collect(kind: String, amount: int, _pos: Vector3) -> void:
	match kind:
		"coin":
			Shop.add_coins(amount)
			Sfx.play_coin()
			return
		"shard":
			shards += amount
			pass  # no text: the effect says it
		"potion":
			if player.potions < player.potion_cap():
				player.potions += 1
				Save.set_value("potions", player.potions)
			pass  # no text: the effect says it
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
	# a fountain of loot that hangs in the air long enough to be seen before it flies in
	if r.has("coins"):
		var n := 14
		for i in n:
			_drop("coin", r["coins"] / n + (r["coins"] % n if i == 0 else 0), base, true)
	if r.has("shards"):
		_drop("shard", r["shards"], base, true)
	if r.has("potions"):
		for i in r["potions"]:
			_drop("potion", 1, base, true)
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
	Fx.heal_plus(player.global_position + Vector3(0, 1.0, 0), 12)

func show_toast(t: String) -> void:
	hud.toast(t)

func flash_damage() -> void:
	hud.flash()

func apply_quality(q: int) -> void:
	Settings.set_preset(q)

# ---------------- boss ----------------

## What each boss says when it rises (spoken from res://assets/voice/boss_<id>.mp3,
## made by tools/gen_voice.py; the text is kept here for reference only).
const BOSS_LINES := {
	"colossus": "Little knight... you walk on the bones of a thousand warriors. Yours will join them.",
	"lich": "The Ember Wood burns for me. Come closer... and burn with it.",
	"varkhul": "I am Varkhul, the Hollow King. Kneel... or be broken.",
	"stalker": "I have watched you since the first tree. Now the hunt ends.",
	"tyrant": "The cold takes everything. Your strength. Your breath. Your name.",
}

## Boss entrance, about seven seconds: letterbox, the ground trembles while the camera
## pushes toward the arena, the boss erupts with a roar and a quake, a low close-up as
## it speaks its line, the name card, then the fight.
func _start_boss_fight() -> void:
	boss_fight = true
	potion_used_in_boss = false
	input_enabled = false
	Controls.clear()
	player.velocity = Vector3.ZERO
	player.state = 0
	var arena: Vector2 = Terrain.CLEARINGS["arena"][0]
	arena_gate = _barrier(Vector3(arena.x, 0, arena.y + 15.8), 0.0 + PI * 0.5, 8.0, Color(1.0, 0.3, 0.15))
	cutscene = true
	hud.hud.visible = false
	hud.letterbox(true)
	boss.cine_hold = true
	var bp: Vector3 = boss.global_position
	var to_boss := (bp - player.global_position)
	to_boss.y = 0
	to_boss = to_boss.normalized()
	# the hero waits at a distance while the boss has the stage; they walk in afterwards
	var stand := bp - to_boss * 10.0
	player.global_position = Terrain.ground(Vector2(stand.x, stand.z)) + Vector3(0, 0.1, 0)
	player._face_instant(to_boss)
	var pp: Vector3 = player.global_position
	var side := to_boss.cross(Vector3.UP).normalized()
	var hgt: float = 3.6
	# 1) over the hero's shoulder, the ground starts to shake
	cam.cinematic = true
	cam.cine_from = pp - to_boss * 4.0 + side * 1.6 + Vector3(0, 2.2, 0)
	cam.cine_look = bp + Vector3(0, 1.5, 0)
	Sfx.play("boss_rumble")
	Music.hold = true
	Music.play("")
	Fx.shake(0.5, 2.2)
	for i in 4:
		get_tree().create_timer(0.35 + i * 0.4).timeout.connect(func():
			var a := randf() * TAU
			Fx.dust(Terrain.ground(Vector2(bp.x, bp.z) + Vector2(cos(a), sin(a)) * randf_range(2.0, 7.0)), 6, 1.0, 1.6))
	# the ground tears open: a great rift where the boss will come up
	boss.visual.visible = true
	var bvp: Vector3 = boss.body_center()
	boss.visual.visible = false
	# on the arena floor the boss stands on (the tiles sit above the raw terrain)
	var gp := Vector3(bvp.x, max(boss.global_position.y, Terrain.ground(Vector2(bvp.x, bvp.z)).y), bvp.z)
	get_tree().create_timer(0.6).timeout.connect(func():
		Fx.ground_portal(gp, 3.4, Color(1.0, 0.28, 0.1), 3.6, Color(1.0, 0.85, 0.5))
		Fx.quake(gp, 4.5, Color(1.0, 0.45, 0.2), 0.8)
		Sfx.play("quake"))
	await get_tree().create_timer(1.4).timeout
	# 2) push in, low, as the boss rises out of the rift
	cam.cine_from = bp - to_boss * 9.0 + side * 2.5 + Vector3(0, 1.6, 0)
	cam.cine_look = bp + Vector3(0, 2.2, 0)
	boss.rise_from_portal(1.8)
	boss.wake()
	Fx.light_flash(gp + Vector3(0, 1.0, 0), Color(1.0, 0.4, 0.15), 7.0, 1.6, 14.0)
	for i in 6:
		get_tree().create_timer(0.15 + i * 0.25).timeout.connect(func():
			Fx.sparks(gp + Vector3(randf_range(-2, 2), 0.3, randf_range(-2, 2)), Color(1.0, 0.5, 0.2), 14, 5.0, 0.3)
			Fx.dust(gp + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)), 4, 1.2, 1.4))
	await get_tree().create_timer(1.9).timeout
	# 3) the roar: quake under it, shockwave, hard shake
	Sfx.play("boss_roar")
	Fx.quake(bp, 6.0, Color(1.0, 0.4, 0.2), 1.4)
	Fx.shockwave(bp, 9.0, Color(1.0, 0.35, 0.2))
	Fx.light_flash(bp + Vector3(0, 2.0, 0), Color(1.0, 0.4, 0.25), 8.0, 0.5, 18.0)
	Music.play("boss")
	Music.hold = false
	await get_tree().create_timer(1.1).timeout
	# 4) low hero-angle close-up while it speaks
	cam.cine_from = bp - to_boss * 5.2 - side * 1.4 + Vector3(0, 0.9, 0)
	cam.cine_look = bp + Vector3(0, hgt * 0.75, 0)
	var who: String = boss.display_name.get_slice(",", 0)
	var hold := 2.4
	var vpath := "res://assets/voice/boss_%s.mp3" % boss.boss_id
	if ResourceLoader.exists(vpath):
		var vp := AudioStreamPlayer.new()
		vp.stream = load(vpath)
		vp.bus = "SFX"
		add_child(vp)
		vp.play()
		vp.finished.connect(vp.queue_free)
		hold = min(vp.stream.get_length(), 10.0) + 0.2
		# duck the music under the voice
		var mb := AudioServer.get_bus_index("Music")
		var base_db := AudioServer.get_bus_volume_db(mb)
		var tw_d := create_tween()
		tw_d.tween_method(func(v: float): AudioServer.set_bus_volume_db(mb, v), base_db, base_db - 9.0, 0.4)
		tw_d.tween_interval(hold - 0.6)
		tw_d.tween_method(func(v: float): AudioServer.set_bus_volume_db(mb, v), base_db - 9.0, base_db, 0.8)
	# slow push-in on the boss while it speaks
	var push := create_tween()
	push.tween_method(func(t: float): cam.cine_from = bp - to_boss * (5.2 - t * 1.4) - side * (1.4 - t * 0.6) + Vector3(0, 0.9 + t * 0.3, 0), 0.0, 1.0, hold)
	await get_tree().create_timer(hold).timeout
	# 5) name card over a wide shot, then hand control back
	cam.cine_from = (pp + bp) * 0.5 + side * 11.0 + Vector3(0, 3.0, 0)
	cam.cine_look = (pp + bp) * 0.5 + Vector3(0, 1.6, 0)
	hud.title_card(who.to_upper(), boss.display_name.get_slice(",", 1).strip_edges() + "  ·  " + boss.boss_title, 1.6)
	Sfx.play("roar")
	await get_tree().create_timer(1.6).timeout
	hud.letterbox(false)
	cam.cinematic = false
	boss.cine_hold = false
	cutscene = false
	input_enabled = true
	if not hud.screen:
		hud.hud.visible = true
	hud.boss = boss
	_update_quest()

func on_boss_phase(n: int) -> void:
	Fx.shake(1.0, 0.6)
	var nm: String = boss.display_name.get_slice(",", 0) if is_instance_valid(boss) else "The boss"
	if n == 2:
		pass  # no text: the effect says it
	else:
		pass  # no text: the effect says it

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
	Fx.slow_mo(1.4, 0.25)
	Fx.shake(1.5, 1.0)
	Sfx.play("victory")
	hud.boss = null
	await get_tree().create_timer(1.4, true, false, true).timeout
	if guardian:
		_drop("shard", 3 + Terrain.level / 2, guardian.global_position + Vector3(0, 1.5, 0))
	var arena: Vector2 = Terrain.CLEARINGS["arena"][0]
	pass  # no text: the effect says it
	_update_quest()
	_ascend()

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
	_finish_level()

## Power-up moment: the world stops dead (enemies, projectiles, particles hang in the
## air) while the camera circles in on the hero; only the hero, camera and HUD keep going.
func power_freeze(duration := 1.5) -> void:
	var keep := [player, cam, hud]
	var modes := keep.map(func(n): return n.process_mode)
	for n in keep:
		n.process_mode = Node.PROCESS_MODE_ALWAYS
	input_enabled = false
	Controls.clear()
	get_tree().paused = true
	cutscene = true
	hud.hud.visible = false
	hud.letterbox(true)
	var pp: Vector3 = player.global_position
	var fwd: Vector3 = player.forward()
	var side := fwd.cross(Vector3.UP).normalized()
	cam.cinematic = true
	var orbit := func(t: float):
		var d := fwd.rotated(Vector3.UP, -0.5 + t * 1.0)
		cam.cine_from = pp + d * (5.6 - t * 1.0) + Vector3(0, 1.8 + t * 0.5, 0)
		cam.cine_look = pp + Vector3(0, 1.6 + t * 0.6, 0)
	cam.cine_cut = true
	orbit.call(0.0)
	var tw := create_tween()
	tw.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_method(orbit, 0.0, 1.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await get_tree().create_timer(duration, true).timeout
	get_tree().paused = false
	for i in keep.size():
		keep[i].process_mode = modes[i]
	cam.cinematic = false
	cam.cine_cut = false
	hud.letterbox(false)
	cutscene = false
	if not hud.screen:
		hud.hud.visible = true
	if player.alive:
		input_enabled = true

## Level end, no portal: a short cinematic. Letterbox, the camera swings slowly around
## the hero while a column of golden light comes down on them, they rise inside it with
## stars spiralling up, the screen whites out and the results come in under the glow.
func _ascend() -> void:
	await get_tree().create_timer(2.6).timeout   # let the shards fly in first
	if _level_done or not player.alive:
		return
	_level_done = true
	input_enabled = false
	Controls.clear()
	player.velocity = Vector3.ZERO
	cutscene = true
	hud.hud.visible = false
	hud.letterbox(true)
	var pp: Vector3 = player.global_position
	var fwd: Vector3 = player.forward()
	cam.cinematic = true
	cam.cine_look = pp + Vector3(0, 1.4, 0)
	var orbit := func(t: float):
		var d := fwd.rotated(Vector3.UP, t * 1.5)
		cam.cine_from = pp + d * (5.0 - t * 1.2) + Vector3(0, 1.0 + t * 2.4, 0)
		cam.cine_look = pp + Vector3(0, 1.4 + t * 1.4, 0)
	orbit.call(0.0)
	var tw := create_tween()
	tw.tween_method(orbit, 0.0, 1.0, 3.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# the column of light
	var lb := _light_beam(pp)
	var beam: MeshInstance3D = lb[0]
	var bm: ShaderMaterial = lb[1]
	var light: OmniLight3D = lb[2]
	await get_tree().create_timer(0.6).timeout
	Sfx.play("power")
	var tb := create_tween()
	tb.set_parallel(true)
	tb.tween_property(beam, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tb.tween_method(func(v: float): bm.set_shader_parameter("k", v), 0.0, 1.0, 0.35)
	tb.tween_property(light, "light_energy", 6.0, 0.4)
	Fx.shockwave(pp, 5.0, Color(1.0, 0.85, 0.5))
	Fx.stars(pp + Vector3(0, 0.6, 0), 14, 5.0, 0.4)
	player._anim("Spellcast_Raise" if player.ap.has_animation("Spellcast_Raise") else "Use_Item", 0.15, 0.6, true)
	# the hero rises in the light, stars spiralling up around them
	var rise := create_tween()
	rise.tween_property(player.visual, "position:y", player.visual.position.y + 1.6, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	for i in 6:
		get_tree().create_timer(0.3 + i * 0.35).timeout.connect(func():
			var a := i * 1.1
			Fx.stars(pp + Vector3(cos(a) * 1.1, 0.6 + i * 0.4, sin(a) * 1.1), 4, 3.0, 0.3))
	await get_tree().create_timer(2.4).timeout
	# white-out, then the results come up beneath the glow
	var white := ColorRect.new()
	white.color = Color(1.0, 0.98, 0.92, 0.0)
	white.set_anchors_preset(Control.PRESET_FULL_RECT)
	white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.root.add_child(white)
	var tw2 := white.create_tween()
	tw2.tween_property(white, "color:a", 1.0, 0.45).set_ease(Tween.EASE_IN)
	await tw2.finished
	player.visual.visible = false
	beam.queue_free()
	light.queue_free()
	hud.letterbox(false)
	cutscene = false
	_finish_level()
	white.move_to_front()
	var tw3 := white.create_tween()
	tw3.tween_property(white, "color:a", 0.0, 0.8)
	tw3.tween_callback(white.queue_free)

## A new land opens the way the last one closed: the pillar of light strikes down, the hero
## floats down inside it, touches the ground with a burst of stars, and the light lifts away.
func _sky_landing() -> void:
	input_enabled = false
	cutscene = true
	hud.hud.visible = false
	hud.letterbox(true)
	var land: Vector3 = player.global_position
	var fwd: Vector3 = _clear_view_dir(land, player.forward(), 7.5)
	var side := fwd.cross(Vector3.UP).normalized()
	player.set_physics_process(false)
	var top := 16.0
	player.global_position = land + Vector3(0, top, 0)
	player.visual.visible = false
	cam.cinematic = true
	cam.cine_cut = true
	cam.cine_from = land - fwd * 7.5 + side * 2.2 + Vector3(0, 1.2, 0)
	cam.cine_look = land + Vector3(0, 4.0, 0)
	var lb := _light_beam(land)
	var beam: MeshInstance3D = lb[0]
	var bm: ShaderMaterial = lb[1]
	var light: OmniLight3D = lb[2]
	await get_tree().create_timer(0.35).timeout
	# 1) the beam strikes down from the sky
	Sfx.play("power")
	var tb := create_tween().set_parallel(true)
	tb.tween_property(beam, "scale", Vector3.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tb.tween_method(func(v: float): bm.set_shader_parameter("k", v), 0.0, 1.0, 0.35)
	tb.tween_property(light, "light_energy", 6.0, 0.4)
	Fx.shockwave(land, 5.0, Color(1.0, 0.85, 0.5))
	Fx.dust(land, 10, 1.2, 2.2)
	await get_tree().create_timer(0.5).timeout
	# 2) the hero floats down inside it, stars trailing; the camera tilts down with them
	player.visual.visible = true
	create_tween().tween_method(func(v: float): bm.set_shader_parameter("k", v), 1.0, 0.45, 0.4)
	if player.ap.has_animation("Jump_Idle"):
		player._anim("Jump_Idle", 0.05, 0.6, false)
	var fall := 2.0
	var tw := create_tween()
	tw.tween_method(func(k: float):
		var e := 1.0 - pow(1.0 - k, 2.4)
		player.global_position = land + Vector3(0, top * (1.0 - e) + 0.05, 0)
		cam.cine_look = player.global_position + Vector3(0, 0.9, 0)
		cam.cine_from = land - fwd * (7.5 - k * 2.0) + side * (2.2 - k * 0.6) + Vector3(0, 1.2 + k * 0.8, 0), 0.0, 1.0, fall)
	for i in 6:
		get_tree().create_timer(0.2 + i * 0.3).timeout.connect(func():
			Fx.stars(player.global_position + Vector3(0, 0.8, 0), 3, 2.5, 0.28))
	await tw.finished
	# 3) touchdown
	player.set_physics_process(true)
	if player.ap.has_animation("Jump_Land"):
		player._anim("Jump_Land", 0.02, 1.0, true)
	Fx.quake(land, 3.6, Color(1.0, 0.85, 0.5), 0.9)
	Fx.shockwave(land, 6.0, Color(1.0, 0.9, 0.6))
	Fx.stars(land + Vector3(0, 0.5, 0), 16, 6.0, 0.45)
	Fx.shake(0.5, 0.35)
	Sfx.play("slam")
	# 4) the light lifts away and the land's name comes up
	var tf := create_tween().set_parallel(true)
	tf.tween_property(beam, "scale", Vector3(0.02, 1.0, 0.02), 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tf.tween_method(func(v: float): bm.set_shader_parameter("k", v), 0.45, 0.0, 0.7)
	tf.tween_property(light, "light_energy", 0.0, 0.7)
	tf.chain().tween_callback(func():
		beam.queue_free()
		light.queue_free())
	cam.cine_from = land - fwd * 5.0 + side * 1.4 + Vector3(0, 1.9, 0)
	cam.cine_look = land + Vector3(0, 1.1, 0)
	hud.title_card(Terrain.biome["name"].to_upper(), "LAND %d" % Terrain.level, 2.2)
	await get_tree().create_timer(1.3).timeout
	hud.letterbox(false)
	cam.cinematic = false
	cutscene = false
	hud.hud.visible = true
	input_enabled = true

## The end of the opening story: a rift tears open above the first land, the prince drops
## out of it and stands up, and the menu fades in around him.
func _story_arrival() -> void:
	cutscene = true
	_just_arrived = true
	hud.hud.visible = false
	hud.letterbox(true)
	var land: Vector3 = player.global_position
	var eye := Vector3(sin(0.8) * 5.5, 2.2, cos(0.8) * 5.5)   # where the menu camera starts
	player.set_physics_process(false)
	player.visual.visible = false
	cam.cine_cut = true
	cam.cine_from = land + eye * 1.5 + Vector3(0, -2.2, 0)
	cam.cine_look = land + Vector3(0, 5.0, 0)
	var rift := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(6.5, 6.5)
	rift.mesh = q
	var rm := ShaderMaterial.new()
	rm.shader = load("res://shaders/portal.gdshader")
	rift.material_override = rm
	rift.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rift)
	rift.global_position = land + Vector3(0, 7.5, 0)
	rift.look_at(cam.cine_from + Vector3(0, -6.0, 0))
	await get_tree().create_timer(1.0).timeout
	Sfx.play("portal")
	var open := func(v: float): rm.set_shader_parameter("open", v)
	create_tween().tween_method(open, 0.0, 0.8, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(0.7).timeout
	player.visual.visible = true
	if player.ap.has_animation("Jump_Idle"):
		player._anim("Jump_Idle", 0.0, 1.0, false)
	var tw := create_tween()
	tw.tween_method(func(k: float):
		player.global_position = land + Vector3(0, 6.8 * (1.0 - k * k), 0)
		cam.cine_look = land + Vector3(0, lerpf(5.0, 1.0, k), 0), 0.0, 1.0, 0.85)
	await tw.finished
	player.global_position = land
	if player.ap.has_animation("Jump_Land"):
		player._anim("Jump_Land", 0.02, 0.8, true)
	Fx.quake(land, 3.0, Color(0.75, 0.45, 1.0), 0.8)
	Fx.dust(land, 10, 1.1, 2.0)
	Sfx.play("slam")
	player.set_physics_process(true)
	create_tween().tween_method(open, 0.8, 0.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	hud.title_card("REALM OF SHADOWS", "Bring her home", 2.0)
	# ease into the exact spot the menu camera circles from
	var side: Vector3 = (-eye).cross(Vector3.UP).normalized()
	var tc := create_tween().set_parallel(true).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tc.tween_property(cam, "cine_from", land + eye, 2.4)
	tc.tween_property(cam, "cine_look", land + Vector3(0, 1.2, 0) - side * 1.9, 2.4).set_delay(0.6)
	await get_tree().create_timer(3.1).timeout
	rift.queue_free()
	hud.letterbox(false)
	cam.cine_cut = false
	cutscene = false
	_menu_t = 0.0
	hud.show_main_menu()

## The pillar of light that carries the hero between lands (leaving and arriving).
## Returns [beam mesh, its material (param k = 0..1 strength), light]; starts thin and dark.
func _light_beam(pp: Vector3) -> Array:
	var beam := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.25
	cyl.bottom_radius = 1.25
	cyl.height = 60.0
	cyl.cap_top = false
	cyl.cap_bottom = false
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform float k = 0.0;
void fragment() {
	float edge = pow(1.0 - abs(dot(NORMAL, VIEW)), 0.8);
	float core = 1.0 - edge;
	float rays = 0.65 + 0.35 * sin(UV.x * 40.0 + TIME * 3.0) * sin(UV.y * 9.0 - TIME * 6.0);
	float foot = smoothstep(1.0, 0.92, UV.y);
	ALBEDO = vec3(1.0, 0.86, 0.5) * 2.4;
	ALPHA = clamp((core * 0.55 + 0.25) * rays * foot * k, 0.0, 1.0);
}"""
	var bm := ShaderMaterial.new()
	bm.shader = sh
	cyl.material = bm
	beam.mesh = cyl
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(beam)
	beam.global_position = pp + Vector3(0, 30.0, 0)
	beam.scale = Vector3(0.05, 1.0, 0.05)
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.85, 0.55)
	light.light_energy = 0.0
	light.omni_range = 10.0
	add_child(light)
	light.global_position = pp + Vector3(0, 2.5, 0)
	return [beam, bm, light]

func _finish_level() -> void:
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
	Fx.reset_time()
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
		pool.append("pyro")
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
		pass  # no text: the effect says it

func _check_wave_clear() -> void:
	await get_tree().process_frame
	for e in enemies:
		if e.alive:
			return
	if arena_wave > int(Save.get_value("arena_best", 0)):
		Save.set_value("arena_best", arena_wave)
	hud.toast("Wave %d cleared!" % arena_wave, Color(1, 0.85, 0.45))
	_arena_timer = 3.0


# ---------------- cinematic finishers ----------------

func _rt(t: float) -> Signal:
	return get_tree().create_timer(t, true, false, true).timeout   # real seconds, ignores slow motion

## Should the blow that would kill `e` become a finisher? Always for the boss; for others on
## elites, the last of a group, and now and then at random, never back to back.
func wants_finisher(e: Node) -> bool:
	if finisher_busy or cutscene or not player.alive or mode != "adventure":
		return false
	if e.global_position.distance_to(player.global_position) > 9.0:
		return false
	var ok := false
	if e.is_boss:
		ok = e == guardian
	elif Time.get_ticks_msec() / 1000.0 >= _next_finisher:
		var g: String = e.get_meta("group", "")
		ok = e.elite or (g != "" and _group_alive(g) <= 1) or randf() < 0.2
	if ok:
		finisher_busy = true   # claimed now, so a sweep that kills two can't start two films
		finisher_target = e
	return ok

## The kill becomes a short film: time slows, bars come in, the hero dashes in and lands
## the last blows on their own, each from a new angle, the final one with thunder.
var finisher_striking := false   # the finisher's own blows are the only damage while it plays

func start_finisher(e: Node) -> void:
	if not is_instance_valid(e) or not e.alive:
		finisher_busy = false
		finisher_target = null
		return
	var big: bool = e.is_boss
	# everyone else holds still and waits their turn while the film plays
	var held: Array = []
	for o in enemies:
		if is_instance_valid(o) and o != e and o.alive and not o.finishing:
			o.finishing = true
			o._anim(o.t["idle"], 0.2)
			held.append(o)
	cutscene = true
	input_enabled = false
	Controls.clear()
	hud.hud.visible = false
	hud.clear_title()
	hud.letterbox(true)
	player.scripted = true
	player.iframes = 99.0
	player.state = 0
	var ep: Vector3 = e.global_position
	var to: Vector3 = ep - player.global_position
	to.y = 0
	if to.length() < 0.1:
		to = player.forward()
	to = to.normalized()
	var side := to.cross(Vector3.UP).normalized()
	var reach: float = 1.4 + (0.9 * e.scale_factor if big else 0.2)
	var stand := ep - to * reach
	stand.y = player.global_position.y
	player._face_instant(to)
	e.facing = atan2(-to.x, -to.z)
	e.visual.rotation.y = e.facing
	var strikes := 3 if big else 2
	Fx.slow_mo(4.6 if big else 2.4, 0.38)
	Sfx.play("swing_heavy")
	# 1) wide side shot: the hero dashes in
	cam.cinematic = true
	cam.cine_cut = true
	var mid := (ep + stand) * 0.5
	cam.cine_from = mid + side * (5.5 if big else 4.0) + Vector3(0, 1.6, 0)
	cam.cine_look = mid + Vector3(0, 1.1 + (0.6 if big else 0.0), 0)
	var dash := create_tween().set_ignore_time_scale(true)
	dash.tween_property(player, "global_position", stand, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	Fx.streaks(player.global_position + Vector3(0, 1.0, 0), Color(1, 1, 1), 8, 6.0, 0.3)
	await _rt(0.24)
	var w: Dictionary = player.w
	var combo: Array = w["combo"]
	var col: Color = w["color"]
	var hgt: float = 1.2 * (e.scale_factor if big else 1.0)
	# camera angles for each blow: low over the shoulder, reverse on the enemy, wide low hero shot
	var angles := [
		[stand - to * 2.4 - side * 1.3 + Vector3(0, 1.1, 0), ep + Vector3(0, hgt, 0)],
		[ep + to * 2.2 + side * 2.0 + Vector3(0, 1.4, 0), stand + Vector3(0, 1.2, 0)],
		[mid - side * (6.0 if big else 4.5) + Vector3(0, 0.6, 0), mid + Vector3(0, 1.4, 0)],
	]
	# mirror any angle whose camera would sit inside another enemy
	for a in angles:
		var mirrored: Vector3 = a[0] - side * 2.0 * side.dot(a[0] - mid)
		if _crowd_at(a[0], held) < _crowd_at(mirrored, held):
			a[0] = mirrored
	for i in strikes:
		if not is_instance_valid(e):
			break
		var final := i == strikes - 1
		var ang: Array = angles[i if not final else 2]
		cam.cine_cut = true
		cam.cine_from = ang[0]
		cam.cine_look = ang[1]
		var data: Array = w["heavy"] if final else combo[i % combo.size()]
		player._anim(data[0], 0.05, 3.4, true)
		Sfx.play("swing_heavy" if final else "swing")
		await _rt(0.3)
		if not is_instance_valid(e):
			break
		var tilt: float = 0.0 if final else float(combo[i % combo.size()][3])
		Fx.slash(player.global_position + Vector3(0, 1.05, 0), player.facing, reach * 1.1, tilt, col, i % 2 == 1)
		var hit_at: Vector3 = ep + Vector3(0, hgt, 0)
		if final:
			finisher_striking = true
			e.take_damage(e.hp + 1.0, player.global_position, true, 0, true)
			finisher_striking = false
			Fx.thunder_strike(ep, 1.2 if big else 0.8)
			Fx.quake(ep, 4.5 if big else 3.0, Color(1.0, 0.6, 0.3), 1.2 if big else 0.8)
			Fx.star_pop(hit_at, Color(2.0, 1.7, 0.6), 2.4 if big else 1.4)
			Fx.hit_stop(0.4 if big else 0.25, 0.02)
			Fx.shake(1.2 if big else 0.8, 0.5)
			# slow pull-back on the final frame
			var pull := create_tween().set_ignore_time_scale(true)
			var f0: Vector3 = cam.cine_from
			pull.tween_method(func(t: float): cam.cine_from = f0 - side * t * 1.5 + Vector3(0, t * 1.2, 0), 0.0, 1.0, 1.4)
		else:
			finisher_striking = true
			e.take_damage(min(max(e.hp - 1.0, 0.0), e.max_hp * 0.02), player.global_position, true, 0, true)
			finisher_striking = false
			Fx.sparks(hit_at, Color(1.0, 0.85, 0.5), 20, 6.0, 0.25)
			Fx.stars(hit_at, 5, 5.0, 0.35)
			Fx.hit_stop(0.12, 0.03)
			Fx.shake(0.5, 0.2)
		await _rt(1.3 if final else 0.34)
	for o in held:
		if is_instance_valid(o):
			o.finishing = false
	finisher_target = null
	player.scripted = false
	player.iframes = 0.6
	player.state = 0
	_next_finisher = Time.get_ticks_msec() / 1000.0 + 6.0
	finisher_busy = false
	if big:
		return   # the boss's fall leads straight into the ascension cinematic
	cam.cinematic = false
	hud.letterbox(false)
	cutscene = false
	hud.hud.visible = true
	input_enabled = true

## How crowded a spot is: closeness of the nearest other body (smaller = more in the way).
func _crowd_at(p: Vector3, others: Array) -> float:
	var best := 99.0
	for o in others:
		if is_instance_valid(o):
			best = min(best, Vector2(o.global_position.x - p.x, o.global_position.z - p.z).length())
	return best

## A direction to put the camera behind `at` (camera at at - dir * dist, a little to the
## side) with no prop in the way: props here are often visual only (no collision), so this
## checks the meshes' bounds near the spot. Tries the preferred side first, then turns.
func _clear_view_dir(at: Vector3, prefer: Vector3, dist: float) -> Vector3:
	var boxes: Array[AABB] = []
	for n in get_tree().root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree() or player.is_ancestor_of(mi):
			continue
		var b: AABB = mi.global_transform * mi.get_aabb()
		if b.size.x > 25.0 or b.size.z > 25.0 or b.size.length() < 0.4:
			continue   # terrain, sky, water, or tiny bits
		if Vector2(b.get_center().x - at.x, b.get_center().z - at.z).length() > dist + 6.0:
			continue
		boxes.append(b.grow(0.35))
	var best := prefer
	var best_hits := 9999
	for deg in [0, 35, -35, 70, -70, 110, -110, 145, -145, 180]:
		var d: Vector3 = prefer.rotated(Vector3.UP, deg_to_rad(deg))
		var sd := d.cross(Vector3.UP).normalized()
		var hits := 0
		for cam_end in [at - d * dist + sd * 2.2 + Vector3(0, 1.2, 0), at - d * (dist - 2.5) + sd * 1.4 + Vector3(0, 2.2, 0)]:
			for i in 13:
				var q: Vector3 = (at + Vector3(0, 1.2, 0)).lerp(cam_end, float(i) / 12.0)
				for b in boxes:
					if b.has_point(q):
						hits += 1
						break
		if hits == 0:
			return d
		if hits < best_hits:
			best_hits = hits
			best = d
	return best
