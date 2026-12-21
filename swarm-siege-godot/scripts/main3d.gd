extends Node3D
## Swarm Siege — 3D horde-lane-pusher (chase-cam, Mob-Control-style).
## Offline single-player. Game-balance logic is shared with the 2D build
## via LevelGen; only the rendering layer below is 3D-specific.

const WORLD_SCALE_Z := 0.04  # converts LevelGen's level-units into meters
const LANE_HALF_WIDTH := 3.0  # meters either side of the lane center
const PLAYER_MARGIN := 0.55
const SCREEN_WORLD_WIDTH := 9.0  # meters mapped across the full screen width for touch drag
const KEY_LATERAL_SPEED := 6.5  # m/s for keyboard left/right

const COL_PLAYER := Color("38bdf8")
const COL_ADD := Color(0.30, 0.82, 0.46)
const COL_MUL := Color(0.68, 0.48, 0.95)
const COL_SUB := Color(0.90, 0.32, 0.32)
const COL_ENEMY := Color(0.82, 0.26, 0.26)
const COL_BOSS := Color(0.62, 0.28, 0.88)
const COL_TEXT := Color("f1f5f9")

const UPGRADE_DEFS := [
	{"key": "recruits", "name": "Recruits", "desc": "+3 starting troops per level", "max_level": 10},
	{"key": "ferocity", "name": "Ferocity", "desc": "-5% troop losses in every clash", "max_level": 8},
	{"key": "luck", "name": "Lucky Gates", "desc": "Better odds on gate rewards", "max_level": 5},
]

enum State { HOME, PLAYING, PAUSED, RESULT, UPGRADES }

var state: int = State.HOME

var run := {
	"level": 1,
	"entities": [],
	"length": 1.0,
	"traveled": 0.0,
	"speed": 300.0,
	"troop_count": 0,
	"player_x": 0.0,
	"target_x": 0.0,
	"floaters": [],
	"outcome": "",
	"coins_earned": 0,
}

var _dragging := false
var _rng := RandomNumberGenerator.new()
var player_punch := 0.0
var shake_time := 0.0
var shake_strength := 0.0

# ---------- 3D scene refs ----------
var world3d: Node3D
var entities_root: Node3D
var camera: Camera3D
var camera_base_y := 6.5
var camera_back := 9.0
var player_mm: MultiMeshInstance3D
var player_label: Label3D

# ---------- UI refs (unchanged approach from the 2D build) ----------
var ui_root: Control
var hud: Control
var hud_level_label: Label
var hud_count_label: Label
var hud_progress: ColorRect
var home_screen: Control
var home_level_label: Label
var home_coins_label: Label
var upgrades_screen: Control
var upgrades_coins_label: Label
var upgrades_list: VBoxContainer
var result_screen: Control
var result_title: Label
var result_troops_label: Label
var result_coins_label: Label
var continue_btn: Button
var pause_screen: Control

func _ready() -> void:
	_build_world()
	_build_ui()
	_go_home()

func upgrade_level(key: String) -> int:
	return int(Save.get_upgrades().get(key, 0))

func starting_troops() -> int:
	return 10 + upgrade_level("recruits") * 3

func loss_factor() -> float:
	return max(0.55, 1.0 - upgrade_level("ferocity") * 0.05)

func luck_bias() -> float:
	return upgrade_level("luck") * 0.06

# ---------- 3D world construction (built once) ----------

func _build_world() -> void:
	world3d = Node3D.new()
	add_child(world3d)

	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("1b2550")
	sky_mat.sky_horizon_color = Color("4a5a8f")
	sky_mat.ground_bottom_color = Color("0a0f20")
	sky_mat.ground_horizon_color = Color("1b2550")
	var sky := Sky.new()
	sky.sky_material = sky_mat
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 1.1
	e.fog_enabled = true
	e.fog_light_color = Color("3b4a7a")
	e.fog_density = 0.015
	env.environment = e
	world3d.add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55.0, -35.0, 0.0)
	sun.light_energy = 1.15
	sun.shadow_enabled = false
	world3d.add_child(sun)

	camera = Camera3D.new()
	camera.position = Vector3(0.0, camera_base_y, camera_back)
	camera.rotation_degrees = Vector3(-34.0, 0.0, 0.0)
	camera.fov = 62.0
	world3d.add_child(camera)

	_build_ground()

	entities_root = Node3D.new()
	world3d.add_child(entities_root)

	_build_player_cluster()

func _build_ground() -> void:
	var lane := MeshInstance3D.new()
	var lane_mesh := BoxMesh.new()
	lane_mesh.size = Vector3(LANE_HALF_WIDTH * 2.0, 0.2, 400.0)
	lane.mesh = lane_mesh
	var lane_mat := StandardMaterial3D.new()
	lane_mat.albedo_color = Color("1c2747")
	lane_mat.roughness = 0.85
	lane.material_override = lane_mat
	lane.position = Vector3(0.0, -0.1, -180.0)
	world3d.add_child(lane)

	for side in [-1.0, 1.0]:
		var border := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.12, 0.3, 400.0)
		border.mesh = bm
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = Color(0.25, 0.75, 0.98)
		bmat.emission_enabled = true
		bmat.emission = Color(0.25, 0.75, 0.98)
		bmat.emission_energy_multiplier = 0.9
		border.material_override = bmat
		border.position = Vector3(side * LANE_HALF_WIDTH, 0.05, -180.0)
		world3d.add_child(border)

	for side in [-1.0, 1.0]:
		var margin := MeshInstance3D.new()
		var mm := BoxMesh.new()
		mm.size = Vector3(6.0, 0.15, 400.0)
		margin.mesh = mm
		var mmat := StandardMaterial3D.new()
		mmat.albedo_color = Color("274a2e")
		mmat.roughness = 1.0
		margin.material_override = mmat
		margin.position = Vector3(side * (LANE_HALF_WIDTH + 3.1), -0.12, -180.0)
		world3d.add_child(margin)

func _build_player_cluster() -> void:
	player_mm = MultiMeshInstance3D.new()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var cap := CapsuleMesh.new()
	cap.radius = 0.26
	cap.height = 0.95
	var mat := StandardMaterial3D.new()
	mat.albedo_color = COL_PLAYER
	mat.roughness = 0.5
	mat.metallic = 0.1
	cap.surface_set_material(0, mat)
	mm.mesh = cap
	mm.instance_count = 1
	player_mm.multimesh = mm
	world3d.add_child(player_mm)

	player_label = Label3D.new()
	player_label.text = "0"
	player_label.font_size = 64
	player_label.pixel_size = 0.012
	player_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	player_label.no_depth_test = true
	player_label.modulate = Color.WHITE
	player_label.outline_modulate = Color(0, 0, 0, 0.8)
	world3d.add_child(player_label)

# ---------- Run lifecycle ----------

func _reset_run(level_num: int) -> void:
	for c in entities_root.get_children():
		c.queue_free()
	for f in run["floaters"]:
		if is_instance_valid(f["node"]):
			f["node"].queue_free()

	var built := LevelGen.build_level(level_num, luck_bias())
	run["level"] = level_num
	run["entities"] = built["entities"]
	run["length"] = built["length"]
	run["traveled"] = 0.0
	run["troop_count"] = starting_troops()
	run["player_x"] = 0.0
	run["target_x"] = 0.0
	run["floaters"] = []
	run["outcome"] = ""

	for ent in run["entities"]:
		ent["node"] = _build_entity_visual(ent)

	camera.position = Vector3(0.0, camera_base_y, camera_back)

func _z_of(level_units: float) -> float:
	return -level_units * WORLD_SCALE_Z

func _build_entity_visual(ent: Dictionary) -> Node3D:
	var root := Node3D.new()
	root.position = Vector3(0.0, 0.0, _z_of(ent["world_y"]))
	entities_root.add_child(root)

	if ent["type"] == "gate":
		_build_gate_sign(root, ent["left"], -1.0)
		_build_gate_sign(root, ent["right"], 1.0)
	else:
		_build_outpost(root, ent)
	return root

func _gate_color(kind: String) -> Color:
	match kind:
		"add":
			return COL_ADD
		"mul":
			return COL_MUL
		_:
			return COL_SUB

func _build_gate_sign(parent: Node3D, gate: Dictionary, side: float) -> void:
	var x: float = side * (LANE_HALF_WIDTH * 0.52)
	var sign := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(LANE_HALF_WIDTH * 0.92, 1.9, 0.22)
	sign.mesh = box
	var mat := StandardMaterial3D.new()
	var col: Color = _gate_color(gate["kind"])
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 0.55
	mat.roughness = 0.4
	sign.material_override = mat
	sign.position = Vector3(x, 1.1, 0.0)
	parent.add_child(sign)

	var frame := MeshInstance3D.new()
	var fb := BoxMesh.new()
	fb.size = Vector3(LANE_HALF_WIDTH * 0.98, 0.12, 0.12)
	frame.mesh = fb
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.08, 0.1, 0.18)
	frame.material_override = fmat
	frame.position = Vector3(x, 0.15, 0.0)
	parent.add_child(frame)

	var label := Label3D.new()
	label.text = LevelGen.gate_label(gate)
	label.font_size = 72
	label.pixel_size = 0.014
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.modulate = COL_TEXT
	label.outline_modulate = Color(0, 0, 0, 0.85)
	label.position = Vector3(x, 1.1, 0.14)
	parent.add_child(label)

func _build_outpost(parent: Node3D, ent: Dictionary) -> void:
	var is_boss: bool = ent["type"] == "boss"
	var h: float = 2.6 if is_boss else 1.7
	var w: float = 1.9 if is_boss else 1.3
	var building := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = w * 0.45
	mesh.bottom_radius = w * 0.55
	mesh.height = h
	building.mesh = mesh
	var mat := StandardMaterial3D.new()
	var col: Color = COL_BOSS if is_boss else COL_ENEMY
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 0.35
	mat.roughness = 0.55
	building.material_override = mat
	building.position = Vector3(0.0, h / 2.0, 0.0)
	parent.add_child(building)

	var label := Label3D.new()
	label.text = ("STRONGHOLD\n" if is_boss else "OUTPOST\n") + str(ent["enemy_count"])
	label.font_size = 56
	label.pixel_size = 0.013
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.modulate = Color.WHITE
	label.outline_modulate = Color(0, 0, 0, 0.85)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.position = Vector3(0.0, h + 0.8, 0.0)
	parent.add_child(label)

func _add_floater(text: String, color: Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 80
	label.pixel_size = 0.016
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.modulate = color
	label.outline_modulate = Color(0, 0, 0, 0.85)
	label.position = Vector3(run["player_x"], 2.1, _z_of(run["traveled"]))
	world3d.add_child(label)
	run["floaters"].append({"node": label, "life": 0.9, "vel": Vector3(0.0, 1.1, 0.0)})

func _spawn_burst(pos: Vector3, color: Color, count: int = 14, speed: float = 3.2) -> void:
	var p := CPUParticles3D.new()
	p.position = pos
	p.emitting = true
	p.one_shot = true
	p.amount = count
	p.lifetime = 0.5
	p.explosiveness = 1.0
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -7.0, 0)
	p.scale_amount_min = 1.4
	p.scale_amount_max = 2.4
	p.color = color
	world3d.add_child(p)
	get_tree().create_timer(0.7).timeout.connect(func(): if is_instance_valid(p): p.queue_free())

func _shake(duration: float, strength: float) -> void:
	shake_time = duration
	shake_strength = strength

func _cluster_radius_m(n: int) -> float:
	return clamp(0.5 + sqrt(max(0.0, float(n))) * 0.17, 0.5, 2.6)

func _process(delta: float) -> void:
	if state == State.PLAYING:
		_update_run(delta)

	player_punch = lerp(player_punch, 0.0, min(1.0, delta * 8.0))

	var player_z: float = _z_of(run["traveled"])
	var cam_shake := Vector3.ZERO
	if shake_time > 0.0:
		shake_time = max(0.0, shake_time - delta)
		var k: float = shake_time * shake_strength
		cam_shake = Vector3(_rng.randf_range(-k, k), _rng.randf_range(-k, k) * 0.5, 0.0)

	camera.position = Vector3(run["player_x"] * 0.5, camera_base_y, player_z + camera_back) + cam_shake
	camera.look_at(Vector3(run["player_x"], 1.0, player_z - 8.0), Vector3.UP)

	_update_player_visual(player_z)
	_update_floaters(delta)

func _update_player_visual(player_z: float) -> void:
	var n: int = run["troop_count"]
	var r: float = _cluster_radius_m(n)
	var visible_n: int = clampi(n, 1, 56)
	var t: float = Time.get_ticks_msec() / 1000.0
	var inst_scale: float = clamp(1.0 - sqrt(float(visible_n)) * 0.045, 0.42, 1.0) * (1.0 + player_punch * 0.3)

	player_mm.multimesh.instance_count = visible_n
	for i in visible_n:
		var a: float = (float(i) / visible_n) * TAU + run["traveled"] * 0.01
		var rr: float = r * (0.3 + 0.6 * (float(i % 4) / 4.0))
		var bob: float = sin(t * 6.0 + i) * 0.05
		var local_pos := Vector3(cos(a) * rr, 0.48 + bob, sin(a) * rr * 0.6)
		var xform := Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * inst_scale), local_pos)
		player_mm.multimesh.set_instance_transform(i, xform)

	player_mm.position = Vector3(run["player_x"], 0.0, player_z)
	player_label.text = str(n)
	player_label.position = Vector3(run["player_x"], r + 1.3, player_z)

func _update_floaters(delta: float) -> void:
	var kept: Array = []
	for f in run["floaters"]:
		if not is_instance_valid(f["node"]):
			continue
		f["node"].position += f["vel"] * delta
		f["life"] -= delta
		var c: Color = f["node"].modulate
		c.a = clamp(f["life"] / 0.6, 0.0, 1.0)
		f["node"].modulate = c
		if f["life"] > 0.0:
			kept.append(f)
		else:
			f["node"].queue_free()
	run["floaters"] = kept

func _update_run(delta: float) -> void:
	var dt: float = min(0.05, delta)

	if Input.is_action_pressed("ui_left"):
		run["target_x"] = clamp(run["target_x"] - KEY_LATERAL_SPEED * dt, -(LANE_HALF_WIDTH - PLAYER_MARGIN), LANE_HALF_WIDTH - PLAYER_MARGIN)
	if Input.is_action_pressed("ui_right"):
		run["target_x"] = clamp(run["target_x"] + KEY_LATERAL_SPEED * dt, -(LANE_HALF_WIDTH - PLAYER_MARGIN), LANE_HALF_WIDTH - PLAYER_MARGIN)

	run["player_x"] += (run["target_x"] - run["player_x"]) * min(1.0, dt * 10.0)
	run["traveled"] += run["speed"] * dt

	for ent in run["entities"]:
		if ent["resolved"]:
			continue
		if run["traveled"] < ent["world_y"]:
			continue
		ent["resolved"] = true
		if is_instance_valid(ent.get("node")):
			ent["node"].queue_free()

		var burst_pos := Vector3(run["player_x"], 1.3, _z_of(run["traveled"]))

		if ent["type"] == "gate":
			var on_left: bool = run["player_x"] < 0.0
			var gate: Dictionary = ent["left"] if on_left else ent["right"]
			var before: int = run["troop_count"]
			run["troop_count"] = LevelGen.apply_gate(before, gate)
			var delta_n: int = run["troop_count"] - before
			var label: String = ("+%d" % delta_n) if delta_n >= 0 else str(delta_n)
			_add_floater(label, Color("4ade80") if delta_n >= 0 else Color("f87171"))
			Sfx.play("gate_add" if delta_n >= 0 else "gate_sub")
			player_punch = 1.0
			_spawn_burst(burst_pos, Color("4ade80") if delta_n >= 0 else Color("f87171"), 10, 3.4)
		else:
			var enemy_count: int = ent["enemy_count"]
			var losses: int = int(round(enemy_count * loss_factor()))
			Sfx.play("clash")
			_shake(0.28, 0.35 if ent["type"] == "boss" else 0.2)
			_spawn_burst(burst_pos, Color("f87171"), 26 if ent["type"] == "boss" else 16, 5.0)
			if run["troop_count"] > enemy_count:
				run["troop_count"] = max(0, run["troop_count"] - losses)
				_add_floater("-%d" % losses, Color("f87171"))
				if ent["type"] == "boss":
					_finish_run("win")
					return
			else:
				run["troop_count"] = 0

		if run["troop_count"] <= 0:
			_finish_run("lose")
			return

	_update_hud()

func _finish_run(outcome: String) -> void:
	run["outcome"] = outcome
	if outcome == "win":
		var coins: int = 20 + run["level"] * 5 + int(floor(run["troop_count"] * 0.5))
		run["coins_earned"] = coins
		Save.set_coins(Save.get_coins() + coins)
		if Save.get_level() == run["level"]:
			Save.set_level(run["level"] + 1)
		Sfx.play("win")
	else:
		run["coins_earned"] = 0
		Sfx.play("lose")
	_show_result()

# ---------- Input ----------

func _unhandled_input(event: InputEvent) -> void:
	if state != State.PLAYING:
		return
	if event is InputEventScreenTouch:
		_dragging = event.pressed
		if event.pressed:
			run["target_x"] = _to_world_x(event.position.x)
	elif event is InputEventScreenDrag:
		run["target_x"] = _to_world_x(event.position.x)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if event.pressed:
			run["target_x"] = _to_world_x(event.position.x)
	elif event is InputEventMouseMotion and _dragging:
		run["target_x"] = _to_world_x(event.position.x)

func _to_world_x(screen_x: float) -> float:
	var rect := get_viewport().get_visible_rect()
	if rect.size.x <= 0.0:
		return run["target_x"]
	var frac: float = screen_x / rect.size.x
	var x: float = (frac - 0.5) * SCREEN_WORLD_WIDTH
	return clamp(x, -(LANE_HALF_WIDTH - PLAYER_MARGIN), LANE_HALF_WIDTH - PLAYER_MARGIN)

# ---------- UI construction (screen-space HUD; same approach regardless of 2D/3D) ----------

func _panel_button(text: String, primary: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(380, 92 if primary else 78)
	b.add_theme_font_size_override("font_size", 30 if primary else 24)
	return b

func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	ui_root = Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(ui_root)

	_build_hud()
	_build_home()
	_build_upgrades()
	_build_result()
	_build_pause()

func _center_label(text: String, size: int, color: Color = COL_TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

func _build_hud() -> void:
	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_TOP_WIDE)
	hud.offset_bottom = 140
	hud.custom_minimum_size = Vector2(0, 140)
	hud.clip_contents = true
	hud.visible = false
	ui_root.add_child(hud)

	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.add_theme_constant_override("separation", 16)
	row.offset_left = 24
	row.offset_top = 24
	row.offset_right = -24
	row.offset_bottom = -24
	hud.add_child(row)

	hud_level_label = _center_label("Lv. 1", 26)
	row.add_child(hud_level_label)

	var track := ColorRect.new()
	track.color = Color(0, 0, 0, 0.35)
	track.custom_minimum_size = Vector2(0, 20)
	track.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	track.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(track)
	hud_progress = ColorRect.new()
	hud_progress.color = Color("38bdf8")
	hud_progress.anchor_top = 0
	hud_progress.anchor_bottom = 1
	hud_progress.anchor_left = 0
	hud_progress.anchor_right = 0
	track.add_child(hud_progress)

	hud_count_label = _center_label("👥 0", 26)
	row.add_child(hud_count_label)

	var pause_btn := Button.new()
	pause_btn.text = "⏸"
	pause_btn.custom_minimum_size = Vector2(60, 60)
	pause_btn.pressed.connect(_on_pause_pressed)
	row.add_child(pause_btn)

func _update_hud() -> void:
	hud_level_label.text = "Lv. %d" % run["level"]
	hud_count_label.text = "👥 %d" % run["troop_count"]
	var pct: float = clamp(run["traveled"] / run["length"], 0.0, 1.0)
	hud_progress.anchor_right = pct

func _build_home() -> void:
	home_screen = Control.new()
	home_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(home_screen)
	var bg := ColorRect.new()
	bg.color = Color(0.043, 0.063, 0.125, 0.0)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	home_screen.add_child(bg)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 20)
	home_screen.add_child(box)

	box.add_child(_center_label("SWARM SIEGE", 56))
	box.add_child(_center_label("Grow your horde. Smash every gate.", 22, Color("94a3b8")))

	var stats := HBoxContainer.new()
	stats.alignment = BoxContainer.ALIGNMENT_CENTER
	stats.add_theme_constant_override("separation", 20)
	box.add_child(stats)
	home_level_label = _center_label("Level 1", 24)
	home_coins_label = _center_label("Coins 0", 24, Color("facc15"))
	stats.add_child(home_level_label)
	stats.add_child(home_coins_label)

	var play_btn := _panel_button("PLAY", true)
	play_btn.pressed.connect(_on_play_pressed)
	box.add_child(play_btn)

	var upgrades_btn := _panel_button("Upgrades")
	upgrades_btn.pressed.connect(_on_upgrades_pressed)
	box.add_child(upgrades_btn)

func _build_upgrades() -> void:
	upgrades_screen = Control.new()
	upgrades_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	upgrades_screen.visible = false
	ui_root.add_child(upgrades_screen)
	var bg := ColorRect.new()
	bg.color = Color("0b1020")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	upgrades_screen.add_child(bg)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	upgrades_screen.add_child(box)

	box.add_child(_center_label("Upgrades", 40))
	upgrades_coins_label = _center_label("🪙 0", 26, Color("facc15"))
	box.add_child(upgrades_coins_label)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(500, 560)
	scroll.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(scroll)
	upgrades_list = VBoxContainer.new()
	upgrades_list.add_theme_constant_override("separation", 12)
	upgrades_list.custom_minimum_size = Vector2(480, 0)
	scroll.add_child(upgrades_list)

	var back_btn := _panel_button("Back")
	back_btn.pressed.connect(_on_upgrades_back_pressed)
	box.add_child(back_btn)

func _render_upgrades() -> void:
	upgrades_coins_label.text = "🪙 %d" % Save.get_coins()
	for c in upgrades_list.get_children():
		c.queue_free()
	var upgrades: Dictionary = Save.get_upgrades()
	for def in UPGRADE_DEFS:
		var key: String = def["key"]
		var lvl: int = int(upgrades.get(key, 0))
		var max_level: int = def["max_level"]
		var maxed: bool = lvl >= max_level
		var cost: int = _upgrade_cost(key, lvl)

		var card := PanelContainer.new()
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(_center_label("%s (Lv %d/%d)" % [def["name"], lvl, max_level], 20))
		var desc := Label.new()
		desc.text = def["desc"]
		desc.add_theme_font_size_override("font_size", 16)
		desc.add_theme_color_override("font_color", Color("94a3b8"))
		info.add_child(desc)
		row.add_child(info)

		var buy_btn := Button.new()
		buy_btn.text = "MAX" if maxed else ("🪙 %d" % cost)
		buy_btn.custom_minimum_size = Vector2(120, 64)
		buy_btn.disabled = maxed or Save.get_coins() < cost
		if not maxed:
			buy_btn.pressed.connect(_on_buy_upgrade.bind(key, cost))
		row.add_child(buy_btn)

		upgrades_list.add_child(card)

func _upgrade_cost(key: String, level: int) -> int:
	match key:
		"recruits":
			return int(round(40.0 * pow(1.35, level)))
		"ferocity":
			return int(round(60.0 * pow(1.4, level)))
		_:
			return int(round(80.0 * pow(1.5, level)))

func _on_buy_upgrade(key: String, cost: int) -> void:
	if Save.get_coins() < cost:
		return
	Sfx.play("click")
	Save.set_coins(Save.get_coins() - cost)
	var upgrades: Dictionary = Save.get_upgrades()
	upgrades[key] = int(upgrades.get(key, 0)) + 1
	Save.set_upgrades(upgrades)
	_render_upgrades()

func _build_result() -> void:
	result_screen = Control.new()
	result_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_screen.visible = false
	ui_root.add_child(result_screen)
	var bg := ColorRect.new()
	bg.color = Color(0.043, 0.063, 0.125, 0.96)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_screen.add_child(bg)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	result_screen.add_child(box)

	result_title = _center_label("Victory!", 42)
	box.add_child(result_title)
	result_troops_label = _center_label("Troops remaining: 0", 22)
	box.add_child(result_troops_label)
	result_coins_label = _center_label("Coins earned: 0", 22, Color("facc15"))
	box.add_child(result_coins_label)

	continue_btn = _panel_button("CONTINUE", true)
	continue_btn.pressed.connect(_on_continue_pressed)
	box.add_child(continue_btn)

	var retry_btn := _panel_button("Retry")
	retry_btn.pressed.connect(_on_retry_pressed)
	box.add_child(retry_btn)

	var menu_btn := _panel_button("Main Menu")
	menu_btn.pressed.connect(_on_menu_pressed)
	box.add_child(menu_btn)

func _build_pause() -> void:
	pause_screen = Control.new()
	pause_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_screen.visible = false
	ui_root.add_child(pause_screen)
	var bg := ColorRect.new()
	bg.color = Color(0.043, 0.063, 0.125, 0.96)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	pause_screen.add_child(bg)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	pause_screen.add_child(box)

	box.add_child(_center_label("Paused", 36))
	var resume_btn := _panel_button("Resume", true)
	resume_btn.pressed.connect(_on_resume_pressed)
	box.add_child(resume_btn)
	var menu_btn := _panel_button("Main Menu")
	menu_btn.pressed.connect(_on_menu_pressed)
	box.add_child(menu_btn)

# ---------- Screen transitions ----------

func _hide_all_screens() -> void:
	home_screen.visible = false
	upgrades_screen.visible = false
	result_screen.visible = false
	pause_screen.visible = false
	hud.visible = false

func _go_home() -> void:
	state = State.HOME
	_hide_all_screens()
	home_screen.visible = true
	home_level_label.text = "Level %d" % Save.get_level()
	home_coins_label.text = "Coins %d" % Save.get_coins()

func _start_level(level_num: int) -> void:
	_reset_run(level_num)
	state = State.PLAYING
	_hide_all_screens()
	hud.visible = true
	_update_hud()

func _show_result() -> void:
	state = State.RESULT
	result_title.text = "Victory!" if run["outcome"] == "win" else "Overrun!"
	result_title.add_theme_color_override("font_color", Color("4ade80") if run["outcome"] == "win" else Color("f87171"))
	result_troops_label.text = "Troops remaining: %d" % run["troop_count"]
	result_coins_label.text = "Coins earned: %d" % run["coins_earned"]
	continue_btn.visible = run["outcome"] == "win"
	_hide_all_screens()
	result_screen.visible = true

func _on_play_pressed() -> void:
	Sfx.play("click")
	_start_level(Save.get_level())

func _on_upgrades_pressed() -> void:
	Sfx.play("click")
	_render_upgrades()
	_hide_all_screens()
	upgrades_screen.visible = true

func _on_upgrades_back_pressed() -> void:
	Sfx.play("click")
	_go_home()

func _on_continue_pressed() -> void:
	Sfx.play("click")
	_start_level(Save.get_level())

func _on_retry_pressed() -> void:
	Sfx.play("click")
	_start_level(run["level"])

func _on_menu_pressed() -> void:
	Sfx.play("click")
	_go_home()

func _on_pause_pressed() -> void:
	if state != State.PLAYING:
		return
	Sfx.play("click")
	state = State.PAUSED
	_hide_all_screens()
	pause_screen.visible = true

func _on_resume_pressed() -> void:
	Sfx.play("click")
	state = State.PLAYING
	_hide_all_screens()
	hud.visible = true
