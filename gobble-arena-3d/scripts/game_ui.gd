extends CanvasLayer

const VisualFX = preload("res://scripts/visual_fx.gd")

@onready var arena: Node3D = get_parent()

var _hud_root: Control
var _score_lbl: Label
var _tier_lbl: Label
var _tier_bar: ProgressBar
var _timer_lbl: Label
var _combo_lbl: Label
var _combo_bar: ProgressBar
var _boost_lbl: Label
var _lb_lbl: Label
var _event_lbl: Label
var _threat_lbl: Label
var _sfx_btn: Button
var _music_btn: Button
var _dash_btn: Button

var _joy_ring: Panel
var _joy_knob: Panel

var _start_panel: Control
var _end_panel: PanelContainer
var _end_title: Label
var _end_badge: Label
var _end_stats: Label
var _skin_row: GridContainer

var _event_tween: Tween
var _combo_tween: Tween
var _last_combo := 0
var _last_timer_sec := 60
var _display_score := 0.0
var _target_score := 0


func _ready() -> void:
	_build_ui()
	arena.hud_updated.connect(_on_hud_updated)
	arena.round_finished.connect(_on_round_finished)
	arena.floating_event.connect(_on_floating_event)
	_refresh_skin_buttons()
	_show_start_panel()


func _process(delta: float) -> void:
	if not is_equal_approx(_display_score, float(_target_score)):
		_display_score = lerpf(_display_score, float(_target_score), 1.0 - exp(-14.0 * delta))
		if absf(_display_score - float(_target_score)) < 1.0:
			_display_score = float(_target_score)
		_score_lbl.text = "SCORE: %d" % int(round(_display_score))


func _unhandled_input(event: InputEvent) -> void:
	if _start_panel.visible:
		if event.is_action_pressed("move_up") or event.is_action_pressed("move_down") or event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
			_on_play_pressed()
		elif event is InputEventScreenTouch and event.pressed:
			_on_play_pressed()
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_on_play_pressed()


func _build_ui() -> void:
	_hud_root = Control.new()
	_hud_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud_root)

	# Top-left stats + growth progress bar
	var top_left := _make_card(Vector2(16, 16), Vector2(260, 118))
	_hud_root.add_child(top_left)
	var tl_vbox := VBoxContainer.new()
	tl_vbox.add_theme_constant_override("separation", 4)
	top_left.add_child(tl_vbox)

	_score_lbl = _make_label("SCORE: 0", 24, Color(1, 0.92, 0.35))
	_tier_lbl = _make_label("SIZE LV. 1", 16, Color(0.45, 0.95, 1.0))
	_tier_bar = ProgressBar.new()
	_tier_bar.max_value = 1.0
	_tier_bar.show_percentage = false
	_tier_bar.custom_minimum_size = Vector2(0, 12)
	VisualFX.style_progress_bar(_tier_bar, Color(0.22, 0.88, 1.0), 6)
	_boost_lbl = _make_label("", 14, Color(1.0, 0.85, 0.2))
	tl_vbox.add_child(_score_lbl)
	tl_vbox.add_child(_tier_lbl)
	tl_vbox.add_child(_tier_bar)
	tl_vbox.add_child(_boost_lbl)

	# Top-center timer + combo + decay bar
	var top_center := VBoxContainer.new()
	top_center.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_center.offset_top = 14
	top_center.alignment = BoxContainer.ALIGNMENT_CENTER
	top_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(top_center)

	_timer_lbl = _make_label("60s", 38, Color.WHITE)
	_timer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_combo_lbl = _make_label("", 24, Color(0.35, 0.98, 1.0))
	_combo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_combo_bar = ProgressBar.new()
	_combo_bar.max_value = 1.0
	_combo_bar.show_percentage = false
	_combo_bar.custom_minimum_size = Vector2(140, 8)
	_combo_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_combo_bar.visible = false
	VisualFX.style_progress_bar(_combo_bar, Color(1.0, 0.82, 0.2), 4)
	top_center.add_child(_timer_lbl)
	top_center.add_child(_combo_lbl)
	top_center.add_child(_combo_bar)

	# Top-right leaderboard + separate Music / SFX toggles
	var top_right := _make_card(Vector2.ZERO, Vector2(228, 178))
	top_right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	top_right.offset_left = -244
	top_right.offset_right = -16
	top_right.offset_top = 16
	top_right.offset_bottom = 194
	_hud_root.add_child(top_right)

	var tr_vbox := VBoxContainer.new()
	tr_vbox.add_theme_constant_override("separation", 6)
	top_right.add_child(tr_vbox)
	var lb_title := _make_label("LEADERBOARD", 13, Color(0.65, 0.85, 1.0))
	_lb_lbl = _make_label("", 14, Color(0.94, 0.96, 1.0))
	tr_vbox.add_child(lb_title)
	tr_vbox.add_child(_lb_lbl)

	var audio_row := HBoxContainer.new()
	audio_row.add_theme_constant_override("separation", 6)
	_music_btn = Button.new()
	_music_btn.text = "MUSIC"
	_music_btn.custom_minimum_size = Vector2(92, 44)
	VisualFX.style_arcade_button(_music_btn, Color(0.24, 0.36, 0.56), 10)
	_music_btn.pressed.connect(_on_music_pressed)
	_sfx_btn = Button.new()
	_sfx_btn.text = "SFX"
	_sfx_btn.custom_minimum_size = Vector2(92, 44)
	VisualFX.style_arcade_button(_sfx_btn, Color(0.24, 0.36, 0.56), 10)
	_sfx_btn.pressed.connect(_on_sfx_pressed)
	audio_row.add_child(_music_btn)
	audio_row.add_child(_sfx_btn)
	tr_vbox.add_child(audio_row)

	# Bottom-right Dash button (touch + mouse + Spacebar)
	_dash_btn = _make_action_button("DASH [SPACE]", Color(0.95, 0.52, 0.16))
	_dash_btn.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_dash_btn.offset_left = -195
	_dash_btn.offset_right = -20
	_dash_btn.offset_top = -76
	_dash_btn.offset_bottom = -20
	_dash_btn.add_theme_font_size_override("font_size", 17)
	_dash_btn.pressed.connect(_on_dash_pressed)
	_hud_root.add_child(_dash_btn)

	# Floating event & predator threat warning
	_event_lbl = _make_label("", 30, Color(1.0, 0.9, 0.25))
	_event_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_event_lbl.offset_left = -300
	_event_lbl.offset_right = 300
	_event_lbl.offset_top = 124
	_event_lbl.offset_bottom = 176
	_event_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_event_lbl.modulate.a = 0.0
	_hud_root.add_child(_event_lbl)

	_threat_lbl = _make_label("DANGER! BIGGER RIVAL NEAR!", 18, Color(1.0, 0.32, 0.32))
	_threat_lbl.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_threat_lbl.offset_left = -200
	_threat_lbl.offset_right = 200
	_threat_lbl.offset_top = -65
	_threat_lbl.offset_bottom = -30
	_threat_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_threat_lbl.visible = false
	_hud_root.add_child(_threat_lbl)

	# Subtle Virtual Drag Stick indicator
	_joy_ring = Panel.new()
	_joy_ring.size = Vector2(120, 120)
	_joy_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_joy_ring.visible = false
	var j_sb := StyleBoxFlat.new()
	j_sb.bg_color = Color(1, 1, 1, 0.08)
	j_sb.border_color = Color(1, 1, 1, 0.35)
	j_sb.set_border_width_all(2)
	j_sb.set_corner_radius_all(60)
	_joy_ring.add_theme_stylebox_override("panel", j_sb)
	_hud_root.add_child(_joy_ring)

	_joy_knob = Panel.new()
	_joy_knob.size = Vector2(44, 44)
	_joy_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var k_sb := StyleBoxFlat.new()
	k_sb.bg_color = Color(0.35, 0.92, 1.0, 0.55)
	k_sb.set_corner_radius_all(22)
	_joy_knob.add_theme_stylebox_override("panel", k_sb)
	_joy_ring.add_child(_joy_knob)

	# Non-blocking Start Overlay (live attract-mode Toy-Town battle stays 100% visible!)
	_start_panel = Control.new()
	_start_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	_start_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(_start_panel)

	var start_top := _make_card(Vector2.ZERO, Vector2(380, 74))
	start_top.set_anchors_preset(Control.PRESET_CENTER_TOP)
	start_top.offset_left = -190
	start_top.offset_right = 190
	start_top.offset_top = 86
	start_top.offset_bottom = 160
	_start_panel.add_child(start_top)
	var title := _make_label("GOBBLE ARENA 3D", 32, Color(0.35, 0.95, 1.0))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	start_top.add_child(title)

	var start_bot := VBoxContainer.new()
	start_bot.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	start_bot.offset_left = -220
	start_bot.offset_right = 220
	start_bot.offset_top = -145
	start_bot.offset_bottom = -28
	start_bot.alignment = BoxContainer.ALIGNMENT_CENTER
	start_bot.add_theme_constant_override("separation", 8)
	_start_panel.add_child(start_bot)

	var desc := _make_label("DRAG ANYWHERE OR PRESS WASD TO GOBBLE!", 17, Color(1.0, 0.94, 0.45))
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var play_btn := _make_action_button("PLAY NOW", Color(0.18, 0.78, 0.45))
	play_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play_btn.pressed.connect(_on_play_pressed)
	start_bot.add_child(desc)
	start_bot.add_child(play_btn)

	# End Overlay with NEW BEST badge + responsive 2x2 Skin Shop
	_end_panel = _make_center_dialog(440, 420)
	var ev := VBoxContainer.new()
	ev.add_theme_constant_override("separation", 10)
	_end_panel.add_child(ev)

	_end_title = _make_label("TIME'S UP!", 30, Color(1.0, 0.88, 0.25))
	_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_badge = _make_label("", 17, Color(0.45, 1.0, 0.55))
	_end_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_stats = _make_label("", 17, Color.WHITE)
	_end_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	var skin_hdr := _make_label("HOLE SKINS", 14, Color(0.7, 0.88, 1.0))
	skin_hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skin_row = GridContainer.new()
	_skin_row.columns = 2
	_skin_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_skin_row.add_theme_constant_override("h_separation", 8)
	_skin_row.add_theme_constant_override("v_separation", 8)

	var replay_btn := _make_action_button("PLAY AGAIN", Color(0.2, 0.65, 1.0))
	replay_btn.pressed.connect(_on_play_pressed)
	ev.add_child(_end_title)
	ev.add_child(_end_badge)
	ev.add_child(_end_stats)
	ev.add_child(skin_hdr)
	ev.add_child(_skin_row)
	ev.add_child(replay_btn)


func _on_hud_updated(data: Dictionary) -> void:
	_target_score = int(data["score"])
	_tier_lbl.text = "SIZE LV. %d" % int(data["tier"])
	_tier_bar.value = float(data["tier_progress"])
	var boost_left: float = float(data["boost_left"])
	_boost_lbl.text = "SUPER MAGNET: %.1fs (2x)" % boost_left if boost_left > 0.0 else ""

	var secs := ceili(float(data["time_left"]))
	_timer_lbl.text = "%ds" % secs
	if secs <= 5:
		_timer_lbl.modulate = Color(1.0, 0.35, 0.35)
		if secs != _last_timer_sec:
			_pop_control(_timer_lbl)
	elif secs <= 15:
		_timer_lbl.modulate = Color(1.0, 0.82, 0.25)
	else:
		_timer_lbl.modulate = Color.WHITE
	_last_timer_sec = secs

	var combo: int = int(data["combo"])
	if combo >= 2:
		_combo_lbl.text = "COMBO x%d!" % combo
		_combo_bar.visible = true
		_combo_bar.value = float(data["combo_ratio"])
		if combo != _last_combo:
			_pop_control(_combo_lbl)
	else:
		_combo_lbl.text = ""
		_combo_bar.visible = false
	_last_combo = combo

	var dash_cd: float = float(data["dash_cd"])
	_dash_btn.text = "DASH (%.1fs)" % dash_cd if dash_cd > 0.0 else "DASH [SPACE]"
	_dash_btn.disabled = dash_cd > 0.0

	var has_threat: bool = bool(data["has_threat"])
	_threat_lbl.visible = has_threat
	if has_threat:
		var td: Vector2 = data["threat_dir"]
		var arrow := "▲"
		if absf(td.x) > absf(td.y):
			arrow = "►" if td.x > 0.0 else "◄"
		elif td.y > 0.0:
			arrow = "▼"
		_threat_lbl.text = "%s DANGER! BIGGER RIVAL NEAR! %s" % [arrow, arrow]

	var dragging: bool = bool(data["dragging"])
	_joy_ring.visible = dragging
	if dragging:
		var origin: Vector2 = data["drag_origin"]
		var cur: Vector2 = data["drag_current"]
		_joy_ring.position = origin - Vector2(60, 60)
		var off := (cur - origin).limit_length(42.0)
		_joy_knob.position = Vector2(38, 38) + off

	var lb: Array = data["leaderboard"]
	var lines := PackedStringArray()
	for i in mini(lb.size(), 4):
		var entry: Dictionary = lb[i]
		var marker := "★ " if entry["is_player"] else "   "
		lines.append("%s#%d %s: %d" % [marker, i + 1, entry["name"], entry["score"]])
	_lb_lbl.text = "\n".join(lines)


func _on_floating_event(text: String, color: Color) -> void:
	_event_lbl.text = text
	_event_lbl.modulate = color
	_event_lbl.modulate.a = 1.0
	_event_lbl.pivot_offset = _event_lbl.size / 2.0
	_event_lbl.scale = Vector2(0.5, 0.5)
	if _event_tween and _event_tween.is_valid():
		_event_tween.kill()
	_event_tween = create_tween()
	_event_tween.tween_property(_event_lbl, "scale", Vector2.ONE, 0.22) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_event_tween.tween_interval(0.8)
	_event_tween.tween_property(_event_lbl, "modulate:a", 0.0, 0.3)


func _on_round_finished(summary: Dictionary) -> void:
	_joy_ring.visible = false
	_threat_lbl.visible = false
	var rank: int = int(summary["rank"])
	_end_title.text = "#1 ARENA CHAMPION!" if rank == 1 else "FINISHED #%d!" % rank
	_end_badge.text = "★ NEW PERSONAL BEST! ★" if bool(summary["is_new_best"]) else "+%d COINS EARNED" % int(summary["coins_earned"])
	_end_stats.text = "Score: %d  |  Best: %d\nItems: %d  |  Max Lv.%d  |  Best Combo: x%d\nTotal Coins: %d" % [
		int(summary["score"]),
		int(summary["best_score"]),
		int(summary["props_eaten"]),
		int(summary["max_tier"]),
		int(summary["best_combo"]),
		int(summary["total_coins"]),
	]
	_refresh_skin_buttons()
	_end_panel.visible = true
	_pop_control(_end_panel)


func _refresh_skin_buttons() -> void:
	for c in _skin_row.get_children():
		c.queue_free()
	var meta: Dictionary = arena.get_meta_state()
	var skins: Array = meta["skins"]
	var unlocked: Array = meta["unlocked_skins"]
	var selected: int = int(meta["selected_skin"])
	for i in skins.size():
		var s: Dictionary = skins[i]
		var b := Button.new()
		b.custom_minimum_size = Vector2(105, 42)
		b.add_theme_font_size_override("font_size", 12)
		var btn_col: Color = s["color"] if i == selected else (Color(0.24, 0.34, 0.52) if i in unlocked else Color(0.16, 0.2, 0.3))
		VisualFX.style_arcade_button(b, btn_col, 10)
		if i == selected:
			b.text = "✓ %s" % s["name"]
		elif i in unlocked:
			b.text = s["name"]
		else:
			b.text = "%s (%dc)" % [s["name"], int(s["cost"])]
		var idx := i
		b.pressed.connect(func():
			AudioManager.play_click()
			if arena.select_or_buy_skin(idx):
				_refresh_skin_buttons()
		)
		_skin_row.add_child(b)


func _on_play_pressed() -> void:
	AudioManager.play_click()
	_start_panel.visible = false
	_end_panel.visible = false
	_display_score = 0.0
	_target_score = 0
	arena.start_round()


func _on_dash_pressed() -> void:
	arena.trigger_player_dash()


func _on_music_pressed() -> void:
	var next := not AudioManager.is_music_muted()
	AudioManager.set_music_muted(next)
	_music_btn.text = "MUSIC OFF" if next else "MUSIC"


func _on_sfx_pressed() -> void:
	var next := not AudioManager.is_sfx_muted()
	AudioManager.set_sfx_muted(next)
	_sfx_btn.text = "SFX OFF" if next else "SFX"
	if not next:
		AudioManager.play_click()


func _show_start_panel() -> void:
	_start_panel.visible = true
	_end_panel.visible = false
	_pop_control(_start_panel)


func _pop_control(ctrl: Control) -> void:
	ctrl.pivot_offset = ctrl.size / 2.0
	ctrl.scale = Vector2(0.8, 0.8)
	if ctrl == _combo_lbl:
		if _combo_tween and _combo_tween.is_valid():
			_combo_tween.kill()
		_combo_tween = create_tween()
		_combo_tween.tween_property(ctrl, "scale", Vector2.ONE, 0.18) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		var tw := create_tween()
		tw.tween_property(ctrl, "scale", Vector2.ONE, 0.24) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _make_card(pos: Vector2, card_size: Vector2) -> PanelContainer:
	var p := PanelContainer.new()
	p.position = pos
	p.size = card_size
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.11, 0.18, 0.80)
	sb.set_corner_radius_all(14)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", sb)
	return p


func _make_center_dialog(w: float, h: float) -> PanelContainer:
	var p := _make_card(Vector2.ZERO, Vector2(w, h))
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.offset_left = -w * 0.5
	p.offset_right = w * 0.5
	p.offset_top = -h * 0.5
	p.offset_bottom = h * 0.5
	var sb := p.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
	sb.bg_color = Color(0.08, 0.11, 0.18, 0.92)
	sb.border_color = Color(0.25, 0.82, 1.0, 0.85)
	sb.set_border_width_all(2)
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 20
	sb.content_margin_bottom = 20
	p.add_theme_stylebox_override("panel", sb)
	_hud_root.add_child(p)
	return p


func _make_label(txt: String, font_sz: int, col: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", font_sz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.78))
	l.add_theme_constant_override("outline_size", 4)
	return l


func _make_action_button(txt: String, col: Color) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(210, 52)
	b.add_theme_font_size_override("font_size", 20)
	VisualFX.style_arcade_button(b, col, 14)
	return b
