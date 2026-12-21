extends Node2D
## Swarm Siege — offline single-player horde-lane-pusher.
## Built with Godot 4 (GDScript), fully offline, exports natively to
## Android and iOS. No network calls, no third-party SDKs.

const LOGICAL_W := 720.0
const LOGICAL_H := 1480.0
const LANE_LEFT := 90.0
const LANE_RIGHT := LOGICAL_W - 90.0
const LANE_W := LANE_RIGHT - LANE_LEFT
const PLAYER_Y := LOGICAL_H * 0.76

const COL_BG_TOP := Color("111a33")
const COL_BG_BOTTOM := Color("0a0f20")
const COL_LANE := Color("161f3b")
const COL_LANE_BORDER := Color(0.22, 0.74, 0.97, 0.45)
const COL_PLAYER := Color("38bdf8")
const COL_ENEMY := Color(0.97, 0.44, 0.44, 0.88)
const COL_BOSS := Color(0.66, 0.33, 0.97, 0.92)
const COL_ADD := Color(0.29, 0.87, 0.5, 0.18)
const COL_SUB := Color(0.97, 0.44, 0.44, 0.18)
const COL_TEXT := Color("f1f5f9")

# ---------- Sprite atlas (Kenney "Tiny Battle", CC0) ----------
const ATLAS_PATH := "res://assets/sprites/tiny_battle.png"
const ATLAS_COLS := 18
const TILE_PX := 16
const TILE_GRASS := [0, 1, 2]
const TILE_PLAYER_SOLDIER := [142, 143]
const TILE_ENEMY_SOLDIER := [160, 161]
const TILE_OUTPOST_BUILDING := 66
const TILE_BOSS_BUILDING := 84
const TILE_COIN := 191
const TILE_FLAG := 194
var atlas_tex: Texture2D

func _tile_rect(index: int) -> Rect2:
	var col: int = index % ATLAS_COLS
	var row: int = index / ATLAS_COLS
	return Rect2(col * TILE_PX, row * TILE_PX, TILE_PX, TILE_PX)

func _draw_tile(index: int, dest: Rect2, modulate: Color = Color.WHITE) -> void:
	game_view.draw_texture_rect_region(atlas_tex, dest, _tile_rect(index), modulate)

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
	"player_x": LOGICAL_W / 2.0,
	"target_x": LOGICAL_W / 2.0,
	"floaters": [],
	"outcome": "",
	"coins_earned": 0,
}

var _dragging := false
var game_view: Node2D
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

var shake_time := 0.0
var shake_strength := 0.0
var player_punch := 0.0
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	atlas_tex = load(ATLAS_PATH)
	get_viewport().size_changed.connect(func(): pass)
	_build_ui()
	_build_game_view()
	_go_home()

func _spawn_burst(pos: Vector2, color: Color, count: int = 14, speed: float = 220.0) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.emitting = true
	p.one_shot = true
	p.amount = count
	p.lifetime = 0.5
	p.explosiveness = 1.0
	p.direction = Vector2.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector2(0, 420)
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	p.color = color
	game_view.add_child(p)
	get_tree().create_timer(0.7).timeout.connect(func(): if is_instance_valid(p): p.queue_free())

func _shake(duration: float, strength: float) -> void:
	shake_time = duration
	shake_strength = strength

func upgrade_level(key: String) -> int:
	return int(Save.get_upgrades().get(key, 0))

func starting_troops() -> int:
	return 10 + upgrade_level("recruits") * 3

func loss_factor() -> float:
	return max(0.55, 1.0 - upgrade_level("ferocity") * 0.05)

func luck_bias() -> float:
	return upgrade_level("luck") * 0.06

# ---------- Run lifecycle ----------

func _reset_run(level_num: int) -> void:
	var built := LevelGen.build_level(level_num, luck_bias())
	run["level"] = level_num
	run["entities"] = built["entities"]
	run["length"] = built["length"]
	run["traveled"] = 0.0
	run["troop_count"] = starting_troops()
	run["player_x"] = LOGICAL_W / 2.0
	run["target_x"] = LOGICAL_W / 2.0
	run["floaters"] = []
	run["outcome"] = ""

func _add_floater(text: String, x: float, y: float, color: Color) -> void:
	run["floaters"].append({"text": text, "x": x, "y": y, "life": 0.9, "color": color})

func _cluster_radius(n: int) -> float:
	return min(120.0, 18.0 + sqrt(max(0.0, float(n))) * 6.0)

func _process(delta: float) -> void:
	if state == State.PLAYING:
		_update_run(delta)

	player_punch = lerp(player_punch, 0.0, min(1.0, delta * 8.0))
	if shake_time > 0.0:
		shake_time = max(0.0, shake_time - delta)
		var k: float = shake_time * shake_strength
		game_view.position = Vector2(_rng.randf_range(-k, k), _rng.randf_range(-k, k))
	elif game_view.position != Vector2.ZERO:
		game_view.position = Vector2.ZERO

	game_view.queue_redraw()

func _update_run(delta: float) -> void:
	var dt: float = min(0.05, delta)

	if Input.is_action_pressed("ui_left"):
		run["target_x"] = clamp(run["target_x"] - 420.0 * dt, LANE_LEFT + 24.0, LANE_RIGHT - 24.0)
	if Input.is_action_pressed("ui_right"):
		run["target_x"] = clamp(run["target_x"] + 420.0 * dt, LANE_LEFT + 24.0, LANE_RIGHT - 24.0)

	run["player_x"] += (run["target_x"] - run["player_x"]) * min(1.0, dt * 10.0)
	run["traveled"] += run["speed"] * dt

	for ent in run["entities"]:
		if ent["resolved"]:
			continue
		if run["traveled"] < ent["world_y"]:
			continue
		ent["resolved"] = true

		if ent["type"] == "gate":
			var on_left: bool = run["player_x"] < LOGICAL_W / 2.0
			var gate: Dictionary = ent["left"] if on_left else ent["right"]
			var before: int = run["troop_count"]
			run["troop_count"] = LevelGen.apply_gate(before, gate)
			var delta_n: int = run["troop_count"] - before
			var label: String = ("+%d" % delta_n) if delta_n >= 0 else str(delta_n)
			_add_floater(label, run["player_x"], PLAYER_Y - 60.0, Color("4ade80") if delta_n >= 0 else Color("f87171"))
			Sfx.play("gate_add" if delta_n >= 0 else "gate_sub")
			player_punch = 1.0
			_spawn_burst(Vector2(run["player_x"], PLAYER_Y - 20.0), Color("4ade80") if delta_n >= 0 else Color("f87171"), 10, 160.0)
		else:
			var enemy_count: int = ent["enemy_count"]
			var losses: int = int(round(enemy_count * loss_factor()))
			Sfx.play("clash")
			_shake(0.28, 26.0 if ent["type"] == "boss" else 16.0)
			_spawn_burst(Vector2(run["player_x"], PLAYER_Y - 20.0), Color("f87171"), 26 if ent["type"] == "boss" else 16, 320.0)
			if run["troop_count"] > enemy_count:
				run["troop_count"] = max(0, run["troop_count"] - losses)
				_add_floater("-%d" % losses, run["player_x"], PLAYER_Y - 60.0, Color("f87171"))
				if ent["type"] == "boss":
					_finish_run("win")
					return
			else:
				run["troop_count"] = 0

		if run["troop_count"] <= 0:
			_finish_run("lose")
			return

	var kept: Array = []
	for f in run["floaters"]:
		f["y"] -= 40.0 * dt
		f["life"] -= dt
		if f["life"] > 0.0:
			kept.append(f)
	run["floaters"] = kept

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
			run["target_x"] = clamp(_to_logical_x(event.position.x), LANE_LEFT + 24.0, LANE_RIGHT - 24.0)
	elif event is InputEventScreenDrag:
		run["target_x"] = clamp(_to_logical_x(event.position.x), LANE_LEFT + 24.0, LANE_RIGHT - 24.0)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if event.pressed:
			run["target_x"] = clamp(_to_logical_x(event.position.x), LANE_LEFT + 24.0, LANE_RIGHT - 24.0)
	elif event is InputEventMouseMotion and _dragging:
		run["target_x"] = clamp(_to_logical_x(event.position.x), LANE_LEFT + 24.0, LANE_RIGHT - 24.0)

func _to_logical_x(screen_x: float) -> float:
	var rect := get_viewport().get_visible_rect()
	if rect.size.x <= 0.0:
		return screen_x
	return (screen_x / rect.size.x) * LOGICAL_W

# ---------- Rendering ----------

func _build_game_view() -> void:
	game_view = Node2D.new()
	game_view.z_index = -1
	add_child(game_view)
	game_view.draw.connect(_draw_game)

func _draw_game() -> void:
	if state == State.HOME:
		return
	game_view.draw_rect(Rect2(0, 0, LOGICAL_W, LOGICAL_H), COL_BG_BOTTOM)
	_draw_grass_margins()
	game_view.draw_rect(Rect2(LANE_LEFT, 0, LANE_W, LOGICAL_H), COL_LANE)
	game_view.draw_rect(Rect2(LANE_LEFT, 0, LANE_W, LOGICAL_H), COL_LANE_BORDER, false, 4.0)

	var traveled: float = run["traveled"]
	for ent in run["entities"]:
		var screen_y: float = PLAYER_Y - (ent["world_y"] - traveled)
		if screen_y < -200.0 or screen_y > LOGICAL_H + 120.0:
			continue
		if ent["type"] == "gate":
			_draw_gate(ent, screen_y)
		else:
			_draw_enemy_cluster(ent, screen_y, ent["type"] == "boss")

	_draw_player_cluster()

	for f in run["floaters"]:
		var alpha: float = clamp(f["life"] / 0.6, 0.0, 1.0)
		var c: Color = f["color"]
		c.a = alpha
		_draw_centered_text(f["text"], Vector2(f["x"], f["y"]), 34, c)

func _draw_grass_margins() -> void:
	var tile_size := 44.0
	var scroll: float = fmod(run["traveled"], tile_size)
	var rows: int = int(LOGICAL_H / tile_size) + 2
	var row0: int = int(floor(run["traveled"] / tile_size))
	for row in rows:
		var y: float = row * tile_size - scroll
		var variant_l: int = TILE_GRASS[(row + row0) % TILE_GRASS.size()]
		var variant_r: int = TILE_GRASS[(row + row0 + 1) % TILE_GRASS.size()]
		var cols_l: int = int(LANE_LEFT / tile_size) + 1
		for c in cols_l:
			_draw_tile(variant_l, Rect2(c * tile_size, y, tile_size + 0.5, tile_size + 0.5))
		var cols_r: int = int((LOGICAL_W - LANE_RIGHT) / tile_size) + 1
		for c in cols_r:
			_draw_tile(variant_r, Rect2(LANE_RIGHT + c * tile_size, y, tile_size + 0.5, tile_size + 0.5))

func _draw_gate(ent: Dictionary, y: float) -> void:
	if ent["resolved"]:
		return
	var half: float = LANE_W / 2.0
	var left_col: Color = COL_SUB if ent["left"]["kind"] == "sub" else COL_ADD
	var right_col: Color = COL_SUB if ent["right"]["kind"] == "sub" else COL_ADD
	game_view.draw_rect(Rect2(LANE_LEFT, y - 44.0, half, 88.0), left_col)
	game_view.draw_rect(Rect2(LANE_LEFT + half, y - 44.0, half, 88.0), right_col)
	game_view.draw_rect(Rect2(LANE_LEFT, y - 44.0, half, 88.0), Color(1, 1, 1, 0.14), false, 2.0)
	game_view.draw_rect(Rect2(LANE_LEFT + half, y - 44.0, half, 88.0), Color(1, 1, 1, 0.14), false, 2.0)
	game_view.draw_line(Vector2(LOGICAL_W / 2.0, y - 44.0), Vector2(LOGICAL_W / 2.0, y + 44.0), Color(1, 1, 1, 0.35), 3.0)
	_draw_centered_text(LevelGen.gate_label(ent["left"]), Vector2(LANE_LEFT + half / 2.0, y + 12.0), 36, COL_TEXT)
	_draw_centered_text(LevelGen.gate_label(ent["right"]), Vector2(LANE_LEFT + half * 1.5, y + 12.0), 36, COL_TEXT)

func _draw_enemy_cluster(ent: Dictionary, y: float, is_boss: bool) -> void:
	if ent["resolved"]:
		return
	var enemy_count: int = ent["enemy_count"]
	var building_size: float = 84.0 if is_boss else 64.0
	var bob: float = sin(Time.get_ticks_msec() / 1000.0 * 2.0 + ent["world_y"]) * 3.0
	var tile_idx: int = TILE_BOSS_BUILDING if is_boss else TILE_OUTPOST_BUILDING
	var center := Vector2(LOGICAL_W / 2.0, y + bob)
	_draw_tile(tile_idx, Rect2(center - Vector2(building_size, building_size) / 2.0, Vector2(building_size, building_size)))

	var badge_y: float = center.y + building_size / 2.0 + 4.0
	var badge_w := 74.0
	game_view.draw_rect(Rect2(center.x - badge_w / 2.0, badge_y, badge_w, 34.0), Color(0.04, 0.05, 0.09, 0.78))
	_draw_centered_text(str(enemy_count), Vector2(center.x, badge_y + 25.0), 24, Color.WHITE)
	_draw_centered_text(("STRONGHOLD" if is_boss else "OUTPOST"), Vector2(center.x, center.y - building_size / 2.0 - 14.0), 16, Color(1, 1, 1, 0.75))

func _draw_player_cluster() -> void:
	var n: int = run["troop_count"]
	var r: float = _cluster_radius(n)
	var visible_n: int = clampi(n, 1, 48)
	var icon_size: float = clamp(44.0 - sqrt(float(visible_n)) * 1.6, 20.0, 40.0) * (1.0 + player_punch * 0.3)
	var t: float = Time.get_ticks_msec() / 1000.0
	for i in visible_n:
		var a: float = (float(i) / visible_n) * TAU + run["traveled"] * 0.015
		var rr: float = r * (0.25 + 0.65 * (float(i % 4) / 4.0))
		var pos := Vector2(run["player_x"] + cos(a) * rr, PLAYER_Y + sin(a) * rr * 0.7)
		var frame: int = TILE_PLAYER_SOLDIER[(i + int(t * 3.0)) % 2]
		_draw_tile(frame, Rect2(pos - Vector2(icon_size, icon_size) / 2.0, Vector2(icon_size, icon_size)))
	_draw_centered_text(str(n), Vector2(run["player_x"], PLAYER_Y + r + 40.0), 30, Color.WHITE)

func _draw_centered_text(text: String, pos: Vector2, size: int, color: Color) -> void:
	var font: Font = ThemeDB.fallback_font
	var w: float = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	game_view.draw_string(font, pos + Vector2(-w / 2.0, 1.5), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(0, 0, 0, 0.55))
	game_view.draw_string(font, pos - Vector2(w / 2.0, 0), text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)

# ---------- UI construction ----------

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

func _centered_panel() -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 40)
	margin.add_theme_constant_override("margin_right", 40)
	margin.add_child(box)
	ui_root.add_child(margin)
	return box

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
	var track_w: float = hud_progress.get_parent().size.x
	hud_progress.anchor_right = pct

func _build_home() -> void:
	home_screen = Control.new()
	home_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.add_child(home_screen)
	var bg := ColorRect.new()
	bg.color = Color("0b1020")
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
