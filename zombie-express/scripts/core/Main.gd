extends Node3D

const CamScript = preload("res://scripts/core/TopDownCamera.gd")
const StationScript = preload("res://scripts/environments/StationLevel.gd")
const LocoScript = preload("res://scripts/train/Locomotive.gd")
const PlayerScript = preload("res://scripts/player/PlayerController.gd")
const ZombieScript = preload("res://scripts/ai/ZombieAI.gd")
const HUDScript = preload("res://scripts/ui/GameHUD.gd")
const LootScript = preload("res://scripts/interactables/LootDrop.gd")

var cam: CamScript
var station: StationScript
var locomotive: LocoScript
var player: PlayerScript
var hud: HUDScript
var zombies: Array = []
var _wave := 1
var _combo := 0
var _combo_timer := 0.0
var _hitstop_timer := 0.0


func _ready() -> void:
	_setup_lighting()
	_setup_world()
	_setup_hud()
	MissionManager.station_ready_to_depart.connect(func():
		AudioManager.play_wave_stinger()
		if is_instance_valid(hud):
			hud.show_banner("AREA SECURED — BOARD TRAIN [E]", Color(0.32, 0.95, 0.48))
	)


func _process(delta: float) -> void:
	var real_dt := delta / maxf(Engine.time_scale, 0.0001)
	if _hitstop_timer > 0.0:
		_hitstop_timer -= real_dt
		if _hitstop_timer <= 0.0:
			Engine.time_scale = 1.0
	if _combo_timer > 0.0:
		_combo_timer -= real_dt
		if _combo_timer <= 0.0:
			_combo = 0
			if is_instance_valid(hud):
				hud.show_combo(0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_T:
		if is_instance_valid(hud) and not hud._main_menu.visible:
			hud.open_train_menu()


func start_new_game() -> void:
	InventoryManager.reset_defaults()
	GameManager.destination_index = 0
	MissionManager.reset_station_mission(0)
	respawn_player()
	station.spawn_crates_for_station(0)
	_spawn_zombies_for_station(0)
	hud.hide_main_menu()
	save_game_state()


func continue_saved_game() -> void:
	var d := SaveManager.load_game()
	if not d.is_empty():
		var hp := GameManager.apply_save_dict(d)
		player.hp = clampf(hp, 20.0, player.max_hp)
		player.hp_changed.emit(player.hp, player.max_hp)
	MissionManager.reset_station_mission(GameManager.destination_index)
	station.spawn_crates_for_station(GameManager.destination_index)
	_spawn_zombies_for_station(GameManager.destination_index)
	hud.hide_main_menu()


func respawn_player() -> void:
	player.is_dead = false
	player.hp = player.max_hp
	player.global_position = Vector3(-3.0, 0.0, -3.5)
	player.hp_changed.emit(player.hp, player.max_hp)


func depart_to_next_station() -> void:
	if InventoryManager.train_fuel < 15.0:
		return
	GameManager.destination_index += 1
	await locomotive.depart_and_arrive()
	MissionManager.reset_station_mission(GameManager.destination_index)
	station.spawn_crates_for_station(GameManager.destination_index)
	_spawn_zombies_for_station(GameManager.destination_index)
	_apply_station_atmosphere(GameManager.destination_index)
	save_game_state()
	hud.refresh_hud()


func _apply_station_atmosphere(dest_idx: int) -> void:
	var we := get_node_or_null("WorldEnv") as WorldEnvironment
	if we == null or we.environment == null:
		return
	var palette := [
		Color(0.15, 0.20, 0.26), # Station 1: Abandoned Railway
		Color(0.24, 0.20, 0.16), # Station 2: Industrial Smog District
		Color(0.14, 0.22, 0.18), # Station 3: Overgrown Forest Ruins
	]
	we.environment.fog_light_color = palette[dest_idx % palette.size()]


func save_game_state(path: String = SaveManager.SAVE_PATH) -> bool:
	return SaveManager.save_game(GameManager.get_save_dict(player.hp), path)


func _setup_lighting() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, -38.0, 0.0)
	sun.light_energy = 1.85
	sun.light_color = Color(0.74, 0.84, 0.98)
	sun.shadow_enabled = true
	sun.shadow_blur = 2.0
	sun.directional_shadow_max_distance = 85.0
	add_child(sun)

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.06, 0.09, 0.14)
	sm.sky_horizon_color = Color(0.18, 0.24, 0.30)
	env.sky.sky_material = sm
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.22, 0.28, 0.36)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.10
	env.adjustment_saturation = 0.92
	env.adjustment_brightness = 1.03
	env.glow_enabled = true
	env.glow_intensity = 0.78
	env.glow_bloom = 0.22
	env.fog_enabled = true
	env.fog_light_color = Color(0.15, 0.20, 0.26)
	env.fog_density = 0.011
	env.fog_height = 0.5
	env.fog_height_density = 0.12
	env.fog_sky_affect = 0.45
	var we := WorldEnvironment.new()
	we.name = "WorldEnv"
	we.environment = env
	add_child(we)

	# Drifting atmospheric ash/dust motes for living cinematic depth
	var dust := GPUParticles3D.new()
	dust.name = "AtmosphericDust"
	dust.position = Vector3(0.0, 2.8, -3.0)
	dust.amount = 64
	dust.lifetime = 5.5
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(22.0, 2.6, 14.0)
	pm.direction = Vector3(1.0, -0.15, 0.35)
	pm.spread = 22.0
	pm.initial_velocity_min = 0.45
	pm.initial_velocity_max = 1.1
	pm.gravity = Vector3(0.0, -0.05, 0.0)
	pm.scale_min = 0.6
	pm.scale_max = 1.4
	dust.process_material = pm
	var qm := QuadMesh.new()
	qm.size = Vector2(0.08, 0.08)
	var dm := StandardMaterial3D.new()
	dm.albedo_color = Color(0.78, 0.84, 0.92, 0.48)
	dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.material = dm
	dust.draw_pass_1 = qm
	add_child(dust)


func _setup_world() -> void:
	station = StationScript.new()
	add_child(station)

	locomotive = LocoScript.new()
	locomotive.position = Vector3(-6.0, 0.15, -10.5)
	add_child(locomotive)

	player = PlayerScript.new()
	player.position = Vector3(-3.0, 0.0, -3.5)
	player.gunshot_fired.connect(_on_gunshot)
	player.player_died.connect(func(): hud.show_dead_screen())
	add_child(player)

	cam = CamScript.new()
	cam.target = player
	add_child(cam)
	player.trauma_requested.connect(cam.add_trauma)


func _setup_hud() -> void:
	hud = HUDScript.new()
	add_child(hud)
	hud.setup(self)
	player.hp_changed.connect(hud.on_player_hp)
	player.stamina_changed.connect(hud.on_player_stamina)
	player.weapon_changed.connect(hud.on_weapon_changed)
	player.interact_prompt.connect(hud.on_interact_prompt)
	var has_save := not SaveManager.load_game().is_empty()
	hud.show_main_menu(has_save)


func _spawn_zombies_for_station(dest_idx: int) -> void:
	for z in zombies:
		if is_instance_valid(z):
			z.queue_free()
	zombies.clear()
	_wave = 1
	MissionManager.set_wave(1)
	_spawn_wave(1, dest_idx)


func _spawn_wave(wave_num: int, dest_idx: int) -> void:
	var spawns := []
	if wave_num == 1:
		spawns = [
			[ZombieScript.Kind.WALKER, Vector3(4.5, 0.0, -1.5)],
			[ZombieScript.Kind.WALKER, Vector3(-5.0, 0.0, 2.5)],
			[ZombieScript.Kind.SPITTER, Vector3(9.0, 0.0, 0.5)],
			[ZombieScript.Kind.RUNNER, Vector3(11.5, 0.0, 4.5)],
			[ZombieScript.Kind.EXPLODER, Vector3(-9.0, 0.0, 5.5)],
			[ZombieScript.Kind.BRUTE, Vector3(3.0, 0.0, 2.0)],
		]
	elif wave_num == 2:
		spawns = [
			[ZombieScript.Kind.RUNNER, Vector3(14.5, 0.0, -2.0)],
			[ZombieScript.Kind.RUNNER, Vector3(-13.5, 0.0, 1.5)],
			[ZombieScript.Kind.SPITTER, Vector3(12.0, 0.0, 4.5)],
			[ZombieScript.Kind.EXPLODER, Vector3(0.0, 0.0, 7.0)],
			[ZombieScript.Kind.WALKER, Vector3(-10.0, 0.0, 5.5)],
			[ZombieScript.Kind.BRUTE, Vector3(8.5, 0.0, 2.5)],
		]
	else:
		spawns = [
			[ZombieScript.Kind.BOSS_CONDUCTOR, Vector3(12.5, 0.0, 0.5)],
			[ZombieScript.Kind.RUNNER, Vector3(15.0, 0.0, 3.5)],
			[ZombieScript.Kind.RUNNER, Vector3(-14.0, 0.0, 2.5)],
			[ZombieScript.Kind.SPITTER, Vector3(9.5, 0.0, -3.0)],
			[ZombieScript.Kind.EXPLODER, Vector3(-6.0, 0.0, 6.5)],
		]

	for sp in spawns:
		var z := ZombieScript.new()
		z.setup(sp[0], sp[1], player)
		z.hp *= (1.0 + float(dest_idx) * 0.25)
		if wave_num > 1:
			z.state = z.State.CHASE
		z.died.connect(_on_zombie_died)
		z.damaged.connect(hud.spawn_damage_number)
		z.train_attacked.connect(_on_train_attacked)
		add_child(z)
		zombies.append(z)


func _on_train_attacked(dmg: float) -> void:
	InventoryManager.train_health = maxf(InventoryManager.train_health - dmg, 0.0)
	InventoryManager.train_stats_changed.emit()
	if is_instance_valid(cam):
		cam.add_trauma(0.18)
	if is_instance_valid(hud):
		hud.show_banner("TRAIN UNDER ATTACK!", Color(1.0, 0.35, 0.18))


func _on_zombie_died(zb: ZombieAI) -> void:
	zombies.erase(zb)
	_combo += 1
	_combo_timer = 4.0
	if is_instance_valid(hud):
		hud.show_combo(_combo)
	if zb.kind == ZombieScript.Kind.BOSS_CONDUCTOR or zb.kind == ZombieScript.Kind.BRUTE:
		Engine.time_scale = 0.25
		_hitstop_timer = 0.08 if zb.kind == ZombieScript.Kind.BRUTE else 0.14
		if is_instance_valid(cam):
			cam.add_trauma(0.45)
	# Drop magnetic loot pickup on the ground!
	var rtype := "scrap"
	var ramt := 8
	var roll := randf()
	if roll < 0.42:
		rtype = "ammo"
		ramt = 14
	elif roll < 0.58:
		rtype = "medicine"
		ramt = 1
	elif roll < 0.70:
		rtype = "fuel"
		ramt = 1
	var drop := LootScript.new()
	drop.setup(zb.global_position, rtype, ramt, player)
	drop.picked_up.connect(hud.spawn_pickup_text)
	add_child(drop)

	# Trigger next horde wave when current wave is cleared!
	if zombies.is_empty() and _wave < 3:
		_wave += 1
		MissionManager.set_wave(_wave)
		if _wave == 3:
			AudioManager.play_boss_horn()
			if is_instance_valid(hud):
				hud.show_banner("WAVE 3 — BOSS: THE CONDUCTOR", Color(1.0, 0.28, 0.22))
		else:
			AudioManager.play_wave_stinger()
			if is_instance_valid(hud):
				hud.show_banner("WAVE %d INCOMING — HOLD THE LINE" % _wave, Color(1.0, 0.68, 0.20))
		_spawn_wave(_wave, GameManager.destination_index)


func _on_gunshot(origin: Vector3) -> void:
	for z in zombies:
		if is_instance_valid(z):
			z.alert_to_sound(origin)
