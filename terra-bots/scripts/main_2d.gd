extends Node2D

const SurfaceScript = preload("res://scripts/surface_world.gd")
const ElevatorScript = preload("res://scripts/elevator_shaft.gd")
const CavernScript = preload("res://scripts/cavern_layer.gd")
const UITheme = preload("res://scripts/ui_theme.gd")
const DrawUtils = preload("res://scripts/draw_utils.gd")

const SAVE_PATH := "user://terra_bots_save.cfg"
const RELIC_NAMES := [
	"Amber Trilobite", "Dino Fossil Egg", "Glow Shroom", "Cryo Prism",
	"Starlight Core", "Brass Gear Idol", "Magma Crown", "Sky Compass",
]

var coins := 40
var crystals := 5
var airship_level := 1
var unlocked_relics: Array = []

var _surface: Node2D
var _elevator: Node2D
var _caverns: Array = []
var _popups_layer: Node2D
var _cam: Camera2D
var _flying_tokens: Array = []

var _coins_lbl: Label
var _crystals_lbl: Label
var _relics_btn: Button
var _quest_lbl: Label
var _lift_btn: Button
var _ship_btn: Button
var _overdrive_btn: Button
var _music_btn: Button
var _sfx_btn: Button

var _relic_toast: PanelContainer
var _relic_toast_lbl: Label
var _museum_panel: PanelContainer
var _museum_grid: Label

var _combo := 0
var _combo_timer := 0.0
var _overdrive_timer := 0.0
var _quest_idx := 0
var _laser_shots := 0
var _trauma := 0.0


func _ready() -> void:
	_build_camera()
	_build_world()
	_build_hud()
	_load_save()
	_refresh_hud()


func _build_camera() -> void:
	_cam = Camera2D.new()
	_cam.position = Vector2(270, 480)
	_cam.enabled = true
	add_child(_cam)


func _process(delta: float) -> void:
	if _combo_timer > 0.0:
		_combo_timer -= delta
		if _combo_timer <= 0.0:
			_combo = 0

	if _overdrive_timer > 0.0:
		_overdrive_timer = maxf(_overdrive_timer - delta, 0.0)
		var crit_bonus := float(unlocked_relics.size()) * 0.03 + (0.20 if _overdrive_timer > 0.0 else 0.0)
		for c in _caverns:
			c.set_overdrive(2.0 if _overdrive_timer > 0.0 else 1.0, crit_bonus)
		if _overdrive_timer > 0.0 and is_instance_valid(_overdrive_btn):
			_overdrive_btn.text = "TURBO %.0fs!" % _overdrive_timer
		else:
			_refresh_hud()

	if _trauma > 0.0:
		_trauma = maxf(_trauma - delta * 3.2, 0.0)
		var sh := _trauma * _trauma * 10.0
		_cam.offset = Vector2(randf_range(-sh, sh), randf_range(-sh, sh))
	elif _cam.offset != Vector2.ZERO:
		_cam.offset = Vector2.ZERO

	var had_tokens := not _flying_tokens.is_empty()
	for i in range(_flying_tokens.size() - 1, -1, -1):
		var tk: Dictionary = _flying_tokens[i]
		tk["t"] += delta * 2.4
		if tk["t"] >= 1.0:
			AudioManager.play_coin_tick(tk["step"])
			_pop_control(_coins_lbl if tk["is_coin"] else _crystals_lbl)
			_flying_tokens.remove_at(i)
	if had_tokens:
		_popups_layer.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	var clicked := false
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		clicked = true
	elif event is InputEventScreenTouch and event.pressed:
		clicked = true

	if not clicked:
		return

	AudioManager.ensure_music_started()
	var world_pos := get_global_mouse_position()
	for c in _caverns:
		if c.unlocked:
			var rect := Rect2(c.position.x + 100.0, c.position.y, 336.0, 148.0)
			if rect.has_point(world_pos):
				var crit_bonus := float(unlocked_relics.size()) * 0.03 + (0.20 if _overdrive_timer > 0.0 else 0.0)
				c.fire_active_laser(world_pos - c.position, crit_bonus)
				break


func _build_world() -> void:
	_surface = SurfaceScript.new()
	add_child(_surface)

	var cavern_defs := [
		[CavernScript.ThemeKind.TIMBER, "Timber Mine", true, 0],
		[CavernScript.ThemeKind.AMBER, "Amber Cavern", false, 120],
		[CavernScript.ThemeKind.CRYSTAL, "Crystal Grotto", false, 650],
		[CavernScript.ThemeKind.MAGMA, "Magma Vault", false, 3200],
	]
	for i in cavern_defs.size():
		var cd: Array = cavern_defs[i]
		var c := CavernScript.new()
		c.position = Vector2(0, 356.0 + float(i) * 148.0)
		c.setup(i, cd[0], cd[1], cd[2], cd[3])
		c.laser_fired.connect(_on_laser_fired)
		c.upgrade_requested.connect(_on_cavern_upgrade)
		c.unlock_requested.connect(_on_cavern_unlock)
		c.manager_requested.connect(_on_cavern_manager)
		add_child(c)
		_caverns.append(c)

	_elevator = ElevatorScript.new()
	_elevator.set_caverns(_caverns)
	_elevator.ore_delivered.connect(_on_ore_delivered)
	add_child(_elevator)

	_lift_btn = Button.new()
	_lift_btn.position = Vector2(10, 224)
	_lift_btn.custom_minimum_size = Vector2(98, 44)
	_lift_btn.add_theme_font_size_override("font_size", 11)
	UITheme.style_arcade_button(_lift_btn, Color(0.24, 0.64, 0.92), 10)
	_lift_btn.pressed.connect(_on_lift_upgrade)
	add_child(_lift_btn)

	_ship_btn = Button.new()
	_ship_btn.position = Vector2(416, 286)
	_ship_btn.custom_minimum_size = Vector2(114, 44)
	_ship_btn.add_theme_font_size_override("font_size", 11)
	UITheme.style_arcade_button(_ship_btn, Color(0.88, 0.56, 0.18), 10)
	_ship_btn.pressed.connect(_on_ship_upgrade)
	add_child(_ship_btn)

	_popups_layer = Node2D.new()
	_popups_layer.z_index = 20
	_popups_layer.draw.connect(_draw_flying_tokens)
	add_child(_popups_layer)


func _draw_flying_tokens() -> void:
	for tk in _flying_tokens:
		var t: float = tk["t"]
		if t < 0.0:
			continue
		var pos: Vector2 = tk["p0"].lerp(tk["p1"], t) + Vector2(-sin(t * PI) * 28.0, 0.0)
		if tk["is_coin"]:
			DrawUtils.draw_coin_token(_popups_layer, pos, 8.0, Color(0.14, 0.10, 0.08))
		else:
			DrawUtils.draw_gem_token(_popups_layer, pos, 8.0, Color(0.14, 0.10, 0.08))


func _build_hud() -> void:
	var hud := CanvasLayer.new()
	add_child(hud)

	var top_bar := PanelContainer.new()
	top_bar.position = Vector2(12, 12)
	top_bar.custom_minimum_size = Vector2(388, 44)
	UITheme.style_pill_panel(top_bar, Color(0.10, 0.16, 0.26, 0.92), Color(0.32, 0.72, 0.98), 18)
	hud.add_child(top_bar)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	top_bar.add_child(hbox)

	var coin_icon := Control.new()
	coin_icon.custom_minimum_size = Vector2(22, 24)
	coin_icon.draw.connect(func(): DrawUtils.draw_coin_token(coin_icon, Vector2(11, 13), 9.0, Color(0.14, 0.10, 0.08)))
	_coins_lbl = UITheme.make_label("40", 16, Color(1.0, 0.88, 0.25))

	var gem_icon := Control.new()
	gem_icon.custom_minimum_size = Vector2(22, 24)
	gem_icon.draw.connect(func(): DrawUtils.draw_gem_token(gem_icon, Vector2(11, 13), 9.0, Color(0.14, 0.10, 0.08)))
	_crystals_lbl = UITheme.make_label("5", 16, Color(0.35, 0.95, 1.0))

	_relics_btn = Button.new()
	_relics_btn.text = "RELICS 0/8"
	_relics_btn.custom_minimum_size = Vector2(96, 30)
	_relics_btn.add_theme_font_size_override("font_size", 12)
	UITheme.style_arcade_button(_relics_btn, Color(0.75, 0.45, 0.18), 10)
	_relics_btn.pressed.connect(_toggle_museum)
	hbox.add_child(coin_icon)
	hbox.add_child(_coins_lbl)
	hbox.add_child(gem_icon)
	hbox.add_child(_crystals_lbl)
	hbox.add_child(_relics_btn)

	_music_btn = Button.new()
	_music_btn.text = "MUS"
	_music_btn.position = Vector2(414, 12)
	_music_btn.custom_minimum_size = Vector2(54, 42)
	_music_btn.add_theme_font_size_override("font_size", 12)
	UITheme.style_arcade_button(_music_btn, Color(0.22, 0.42, 0.72), 12)
	_music_btn.pressed.connect(_on_music_toggle)
	hud.add_child(_music_btn)

	_sfx_btn = Button.new()
	_sfx_btn.text = "SFX"
	_sfx_btn.position = Vector2(474, 12)
	_sfx_btn.custom_minimum_size = Vector2(54, 42)
	_sfx_btn.add_theme_font_size_override("font_size", 12)
	UITheme.style_arcade_button(_sfx_btn, Color(0.22, 0.42, 0.72), 12)
	_sfx_btn.pressed.connect(_on_sfx_toggle)
	hud.add_child(_sfx_btn)

	# Quest Banner
	var q_panel := PanelContainer.new()
	q_panel.position = Vector2(18, 64)
	q_panel.custom_minimum_size = Vector2(360, 40)
	UITheme.style_pill_panel(q_panel, Color(0.46, 0.30, 0.16, 0.95), Color(0.95, 0.78, 0.35), 14)
	hud.add_child(q_panel)
	_quest_lbl = UITheme.make_label("Tap Timber Mine to Fire Laser (0/5)", 14, Color(1.0, 0.96, 0.85))
	_quest_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	q_panel.add_child(_quest_lbl)

	# Gem-Powered Overdrive Button
	_overdrive_btn = Button.new()
	_overdrive_btn.position = Vector2(388, 62)
	_overdrive_btn.custom_minimum_size = Vector2(140, 44)
	_overdrive_btn.add_theme_font_size_override("font_size", 12)
	_overdrive_btn.text = "TURBO (3 GEMS)"
	UITheme.style_arcade_button(_overdrive_btn, Color(0.82, 0.24, 0.66), 12)
	_overdrive_btn.pressed.connect(_on_overdrive_pressed)
	hud.add_child(_overdrive_btn)

	# Celebratory Relic Discovery Toast
	_relic_toast = PanelContainer.new()
	_relic_toast.position = Vector2(85, 118)
	_relic_toast.custom_minimum_size = Vector2(370, 56)
	_relic_toast.visible = false
	UITheme.style_pill_panel(_relic_toast, Color(0.16, 0.12, 0.24, 0.96), Color(1.0, 0.84, 0.20), 16)
	hud.add_child(_relic_toast)
	_relic_toast_lbl = UITheme.make_label("", 16, Color(1.0, 0.90, 0.30))
	_relic_toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_relic_toast.add_child(_relic_toast_lbl)

	# Relic Museum Drawer
	_museum_panel = PanelContainer.new()
	_museum_panel.position = Vector2(60, 210)
	_museum_panel.custom_minimum_size = Vector2(420, 320)
	_museum_panel.visible = false
	UITheme.style_pill_panel(_museum_panel, Color(0.10, 0.14, 0.22, 0.96), Color(0.95, 0.78, 0.28), 18)
	hud.add_child(_museum_panel)
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 10)
	_museum_panel.add_child(mv)
	var m_title := UITheme.make_label("RELIC MUSEUM (+3% Crit & +10% Sell each!)", 15, Color(1.0, 0.88, 0.3))
	m_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_museum_grid = UITheme.make_label("", 14, Color.WHITE)
	var close_btn := Button.new()
	close_btn.text = "CLOSE"
	close_btn.custom_minimum_size = Vector2(140, 40)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UITheme.style_arcade_button(close_btn, Color(0.24, 0.56, 0.88), 12)
	close_btn.pressed.connect(func(): _museum_panel.visible = false)
	mv.add_child(m_title)
	mv.add_child(_museum_grid)
	mv.add_child(close_btn)


func _on_laser_fired(cavern_idx: int, amount: int, world_pos: Vector2, is_crit: bool) -> void:
	_combo = mini(_combo + 1, 8)
	_combo_timer = 1.6
	_laser_shots += 1
	AudioManager.play_laser(_combo, is_crit)
	_add_trauma(0.36 if is_crit else 0.16)

	var txt := "CRIT! +%d" % amount if is_crit else "+%d" % amount
	var col := Color(1.0, 0.88, 0.2) if is_crit else Color(0.45, 0.96, 1.0)
	_spawn_popup(world_pos, txt, col)

	if randf() < 0.08 + float(cavern_idx) * 0.025:
		_discover_relic(world_pos)

	_check_quests()
	_refresh_hud()


func _discover_relic(world_pos: Vector2) -> void:
	var pool := []
	for i in RELIC_NAMES.size():
		if not (i in unlocked_relics):
			pool.append(i)
	var r_id: int = pool[randi() % pool.size()] if not pool.is_empty() else randi() % RELIC_NAMES.size()
	var is_new := not (r_id in unlocked_relics)
	if is_new:
		unlocked_relics.append(r_id)
	crystals += 2
	AudioManager.play_relic()
	_add_trauma(0.48)
	_spawn_flying_tokens(world_pos, Vector2(180, 32), false, 3)

	_relic_toast_lbl.text = "★ %s RELIC: %s (+2 GEMS) ★" % ["NEW" if is_new else "BONUS", RELIC_NAMES[r_id]]
	_relic_toast.visible = true
	_relic_toast.pivot_offset = _relic_toast.size / 2.0
	_relic_toast.scale = Vector2(0.7, 0.7)
	var tw := create_tween()
	tw.tween_property(_relic_toast, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.6)
	tw.tween_callback(func(): _relic_toast.visible = false)
	_save_data()


func _on_ore_delivered(amount: int) -> void:
	_surface.trigger_delivery(airship_level)
	var relic_mult := 1.0 + float(unlocked_relics.size()) * 0.10
	var ship_mult := 1.0 + float(airship_level - 1) * 0.35
	var earned := int(round(float(amount) * ship_mult * relic_mult))
	coins += earned
	AudioManager.play_ding()
	_spawn_flying_tokens(Vector2(420, 230), Vector2(60, 32), true, 5)
	_spawn_popup(Vector2(420, 250), "+%d$" % earned, Color(1.0, 0.90, 0.25))
	_check_quests()
	_refresh_hud()
	_save_data()


func _spawn_flying_tokens(from_pos: Vector2, to_pos: Vector2, is_coin: bool, count: int) -> void:
	for i in count:
		_flying_tokens.append({
			"p0": from_pos + Vector2(randf_range(-14, 14), randf_range(-10, 10)),
			"p1": to_pos,
			"t": -float(i) * 0.12,
			"is_coin": is_coin,
			"step": i,
		})


func _on_cavern_upgrade(idx: int) -> void:
	var c = _caverns[idx]
	var cost: int = c.get_upgrade_cost()
	if coins >= cost:
		coins -= cost
		c.upgrade_cavern()
		AudioManager.play_upgrade()
		_add_trauma(0.22)
		_spawn_popup(c.position + Vector2(455, 48), "LV.%d!" % c.level, Color(0.45, 1.0, 0.55))
		_check_quests()
		_refresh_hud()
		_save_data()
	else:
		AudioManager.play_denied()


func _on_cavern_unlock(idx: int) -> void:
	var c = _caverns[idx]
	if coins >= c.unlock_cost:
		coins -= c.unlock_cost
		c.unlock_cavern()
		AudioManager.play_relic()
		_add_trauma(0.55)
		_spawn_popup(c.position + Vector2(280, 60), "%s OPEN!" % c.cavern_name.to_upper(), Color(0.45, 1.0, 0.6))
		_check_quests()
		_refresh_hud()
		_save_data()
	else:
		AudioManager.play_denied()


func _on_cavern_manager(idx: int) -> void:
	var c = _caverns[idx]
	var cost: int = c.get_manager_cost()
	if coins >= cost and not c.has_manager:
		coins -= cost
		c.hire_manager()
		AudioManager.play_upgrade()
		_spawn_popup(c.position + Vector2(440, 24), "AUTO-BOT HIRED!", Color(0.75, 0.55, 1.0))
		_refresh_hud()
		_save_data()
	else:
		AudioManager.play_denied()


func _on_lift_upgrade() -> void:
	var cost: int = _elevator.get_upgrade_cost()
	if coins >= cost:
		coins -= cost
		_elevator.upgrade()
		AudioManager.play_upgrade()
		_add_trauma(0.2)
		_spawn_popup(Vector2(56, 210), "LIFT LV.%d!" % _elevator.level, Color(0.45, 0.95, 1.0))
		_check_quests()
		_refresh_hud()
		_save_data()
	else:
		AudioManager.play_denied()


func _on_ship_upgrade() -> void:
	var cost := int(round(45.0 * pow(1.6, float(airship_level - 1))))
	if coins >= cost:
		coins -= cost
		airship_level += 1
		AudioManager.play_upgrade()
		_add_trauma(0.2)
		_spawn_popup(Vector2(450, 250), "SHIP LV.%d!" % airship_level, Color(1.0, 0.85, 0.25))
		_check_quests()
		_refresh_hud()
		_save_data()
	else:
		AudioManager.play_denied()


func _on_overdrive_pressed() -> void:
	if crystals >= 3 and _overdrive_timer <= 0.0:
		crystals -= 3
		_overdrive_timer = 20.0
		AudioManager.play_relic()
		_add_trauma(0.4)
		_spawn_popup(Vector2(270, 200), "TURBO OVERDRIVE! 2x SPEED!", Color(1.0, 0.45, 0.95))
		_refresh_hud()
		_save_data()
	else:
		AudioManager.play_denied()


func _toggle_museum() -> void:
	AudioManager.play_click()
	_museum_panel.visible = not _museum_panel.visible
	if _museum_panel.visible:
		var lines := PackedStringArray()
		lines.append("Active Bonus: +%d%% Crit  |  +%d%% Sell" % [unlocked_relics.size() * 3, unlocked_relics.size() * 10])
		lines.append("")
		for i in RELIC_NAMES.size():
			var found := i in unlocked_relics
			lines.append("%s  %s" % ["★" if found else "○", RELIC_NAMES[i] if found else "??? (Keep Digging!)"])
		_museum_grid.text = "\n".join(lines)


func _check_quests() -> void:
	if _quest_idx == 0 and _laser_shots >= 5:
		_complete_quest(35, 1)
	elif _quest_idx == 1 and _caverns[0].level >= 2:
		_complete_quest(60, 2)
	elif _quest_idx == 2 and _caverns[1].unlocked:
		_complete_quest(150, 3)
	elif _quest_idx == 3 and unlocked_relics.size() >= 1:
		_complete_quest(250, 5)


func _complete_quest(reward_coins: int, reward_gems: int) -> void:
	_quest_idx += 1
	coins += reward_coins
	crystals += reward_gems
	AudioManager.play_quest()
	_spawn_popup(Vector2(270, 118), "QUEST DONE! +%d$ +%d GEMS" % [reward_coins, reward_gems], Color(0.45, 1.0, 0.55))


func _refresh_hud() -> void:
	if is_instance_valid(_coins_lbl):
		_coins_lbl.text = "%d" % coins
	if is_instance_valid(_crystals_lbl):
		_crystals_lbl.text = "%d" % crystals
	if is_instance_valid(_relics_btn):
		_relics_btn.text = "RELICS %d/%d" % [unlocked_relics.size(), RELIC_NAMES.size()]

	var crit_bonus := float(unlocked_relics.size()) * 0.03 + (0.20 if _overdrive_timer > 0.0 else 0.0)
	for c in _caverns:
		c.set_overdrive(2.0 if _overdrive_timer > 0.0 else 1.0, crit_bonus)
		c.refresh_affordability(coins)

	if is_instance_valid(_lift_btn):
		var lift_cost: int = _elevator.get_upgrade_cost()
		_lift_btn.text = "Lift Lv.%d (%d$)\nCap %d→%d" % [_elevator.level, lift_cost, _elevator.capacity, _elevator.get_next_capacity()]
		_lift_btn.disabled = coins < lift_cost
	if is_instance_valid(_ship_btn):
		var ship_cost := int(round(45.0 * pow(1.6, float(airship_level - 1))))
		_ship_btn.text = "Ship Lv.%d (%d$)\nSell +35%%" % [airship_level, ship_cost]
		_ship_btn.disabled = coins < ship_cost
	if is_instance_valid(_overdrive_btn):
		if _overdrive_timer > 0.0:
			_overdrive_btn.text = "TURBO %.0fs!" % _overdrive_timer
			_overdrive_btn.disabled = true
		else:
			_overdrive_btn.text = "TURBO (3 GEMS)"
			_overdrive_btn.disabled = crystals < 3

	if is_instance_valid(_quest_lbl):
		match _quest_idx:
			0: _quest_lbl.text = "Tap Timber Mine to Fire Laser (%d/5)" % mini(_laser_shots, 5)
			1: _quest_lbl.text = "Upgrade Timber Mine to Lv.2 (%d/2)" % mini(_caverns[0].level, 2)
			2: _quest_lbl.text = "Open Amber Cavern (120$)"
			3: _quest_lbl.text = "Discover 1 Rare Relic (%d/1)" % mini(unlocked_relics.size(), 1)
			_: _quest_lbl.text = "Expand to Magma Vault! (%d/%d Relics)" % [unlocked_relics.size(), RELIC_NAMES.size()]


func _add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


func _pop_control(ctrl: Control) -> void:
	if not is_instance_valid(ctrl):
		return
	ctrl.pivot_offset = ctrl.size / 2.0
	var tw := create_tween()
	tw.tween_property(ctrl, "scale", Vector2(1.18, 1.18), 0.08)
	tw.tween_property(ctrl, "scale", Vector2.ONE, 0.14)


func _spawn_popup(pos: Vector2, txt: String, col: Color) -> void:
	if not is_instance_valid(_popups_layer):
		return
	var lbl := UITheme.make_label(txt, 18, col)
	lbl.position = pos - Vector2(40, 12)
	lbl.scale = Vector2(0.5, 0.5)
	_popups_layer.add_child(lbl)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 42.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_property(lbl, "modulate:a", 0.0, 0.25)
	tw.chain().tween_callback(lbl.queue_free)


func _on_music_toggle() -> void:
	var m := not AudioManager.is_music_muted()
	AudioManager.set_music_muted(m)
	_music_btn.text = "OFF" if m else "MUS"


func _on_sfx_toggle() -> void:
	var m := not AudioManager.is_sfx_muted()
	AudioManager.set_sfx_muted(m)
	_sfx_btn.text = "OFF" if m else "SFX"
	if not m:
		AudioManager.play_click()


func _load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		coins = int(cfg.get_value("save", "coins", 40))
		crystals = int(cfg.get_value("save", "crystals", 5))
		airship_level = int(cfg.get_value("save", "ship_lv", 1))
		_surface._ship_level = airship_level
		_quest_idx = int(cfg.get_value("save", "quest_idx", 0))
		_laser_shots = int(cfg.get_value("save", "laser_shots", 0))
		var saved_r: Variant = cfg.get_value("save", "relics_unlocked", [])
		if saved_r is Array:
			unlocked_relics = saved_r
		var lift_lv := int(cfg.get_value("save", "lift_lv", 1))
		for _i in lift_lv - 1:
			_elevator.upgrade()
		for i in _caverns.size():
			var sec := "cavern_%d" % i
			if bool(cfg.get_value(sec, "unlocked", i == 0)):
				_caverns[i].unlock_cavern()
			var lv := int(cfg.get_value(sec, "level", 1))
			for _j in lv - 1:
				_caverns[i].upgrade_cavern()
			_caverns[i].stored_ore = int(cfg.get_value(sec, "stored_ore", 0))
			if bool(cfg.get_value(sec, "has_manager", false)):
				_caverns[i].hire_manager()


func _save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("save", "coins", coins)
	cfg.set_value("save", "crystals", crystals)
	cfg.set_value("save", "ship_lv", airship_level)
	cfg.set_value("save", "lift_lv", _elevator.level)
	cfg.set_value("save", "quest_idx", _quest_idx)
	cfg.set_value("save", "laser_shots", _laser_shots)
	cfg.set_value("save", "relics_unlocked", unlocked_relics)
	for i in _caverns.size():
		var sec := "cavern_%d" % i
		cfg.set_value(sec, "unlocked", _caverns[i].unlocked)
		cfg.set_value(sec, "level", _caverns[i].level)
		cfg.set_value(sec, "stored_ore", _caverns[i].stored_ore)
		cfg.set_value(sec, "has_manager", _caverns[i].has_manager)
	cfg.save(SAVE_PATH)
