class_name GameHUD
extends CanvasLayer

const BG_DARK := Color(0.08, 0.10, 0.12, 0.88)
const BORDER_MIL := Color(0.30, 0.35, 0.34)
const ACCENT_ORG := Color(0.92, 0.56, 0.16)
const MUTED_GRN := Color(0.30, 0.58, 0.34)

var main: Node

var _hp_bar: ProgressBar
var _hp_lbl: Label
var _stam_bar: ProgressBar
var _res_lbl: Label
var _obj_lbl: Label
var _weapon_lbl: Label
var _interact_btn: Button
var _radar: Control
var _world_overlay: Control
var _enemy_tags: Array = []
var _damage_flash: ColorRect
var _banner_lbl: Label
var _combo_lbl: Label
var _last_hp := 100.0

var _main_menu: PanelContainer
var _train_panel: PanelContainer
var _train_info: Label
var _settings_panel: PanelContainer
var _dead_panel: PanelContainer


class RadarWidget extends Control:
	var main_ref: Node
	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.48
		draw_circle(c, r, Color(0.07, 0.10, 0.12, 0.88))
		draw_arc(c, r, 0.0, TAU, 48, Color(0.36, 0.42, 0.40, 0.9), 2.0)
		draw_arc(c, r * 0.62, 0.0, TAU, 36, Color(0.24, 0.30, 0.28, 0.6), 1.0)
		draw_line(Vector2(c.x - r, c.y), Vector2(c.x + r, c.y), Color(0.24, 0.30, 0.28, 0.45), 1.0)
		draw_line(Vector2(c.x, c.y - r), Vector2(c.x, c.y + r), Color(0.24, 0.30, 0.28, 0.45), 1.0)
		if main_ref == null or not is_instance_valid(main_ref.player):
			return
		var p_pos: Vector3 = main_ref.player.global_position
		var scale_f := r / 24.0
		# Train icon on radar
		if is_instance_valid(main_ref.locomotive):
			var td: Vector3 = main_ref.locomotive.global_position - p_pos
			var tp := c + Vector2(td.x, td.z) * scale_f
			if tp.distance_to(c) < r - 4.0:
				draw_rect(Rect2(tp - Vector2(10, 3), Vector2(28, 6)), Color(0.95, 0.72, 0.22))
		# Zombie red blips
		for z in main_ref.zombies:
			if is_instance_valid(z) and z.state != z.State.DEAD:
				var zd: Vector3 = z.global_position - p_pos
				var zp := c + Vector2(zd.x, zd.z) * scale_f
				if zp.distance_to(c) < r - 3.0:
					draw_circle(zp, 3.2, Color(0.95, 0.22, 0.22))
		# Player center dot
		draw_circle(c, 4.0, Color(0.35, 0.92, 0.45))


class JoystickWidget extends Control:
	var player_ref: Node
	var _dragging := false
	var _knob := Vector2.ZERO
	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			_dragging = event.pressed
			if not _dragging:
				_knob = Vector2.ZERO
				if is_instance_valid(player_ref):
					player_ref.virtual_move = Vector2.ZERO
			else:
				_update_knob(event.position)
			queue_redraw()
		elif event is InputEventMouseMotion and _dragging:
			_update_knob(event.position)
			queue_redraw()
		elif event is InputEventScreenTouch:
			_dragging = event.pressed
			if not _dragging:
				_knob = Vector2.ZERO
				if is_instance_valid(player_ref):
					player_ref.virtual_move = Vector2.ZERO
			else:
				_update_knob(event.position)
			queue_redraw()
		elif event is InputEventScreenDrag:
			_update_knob(event.position)
			queue_redraw()
	func _update_knob(pos: Vector2) -> void:
		var c := size * 0.5
		var max_r := minf(size.x, size.y) * 0.40
		var v := pos - c
		if v.length() > max_r:
			v = v.normalized() * max_r
		_knob = v
		if is_instance_valid(player_ref):
			player_ref.virtual_move = v / max_r
	func _draw() -> void:
		var c := size * 0.5
		var r := minf(size.x, size.y) * 0.44
		draw_circle(c, r, Color(0.10, 0.12, 0.14, 0.55))
		draw_arc(c, r, 0.0, TAU, 40, Color(0.85, 0.88, 0.90, 0.45), 2.0)
		draw_circle(c + _knob, r * 0.38, Color(0.90, 0.92, 0.94, 0.65))


func setup(p_main: Node) -> void:
	main = p_main
	_build_ui()
	InventoryManager.resources_changed.connect(refresh_hud)
	InventoryManager.train_stats_changed.connect(refresh_hud)
	MissionManager.objective_updated.connect(refresh_hud)
	refresh_hud()


func _process(_delta: float) -> void:
	if is_instance_valid(_radar):
		_radar.queue_redraw()
	_update_enemy_tags()


func _update_enemy_tags() -> void:
	if main == null or not is_instance_valid(main.cam):
		return
	var cam: Camera3D = main.cam.camera
	if cam == null:
		return
	for t in _enemy_tags:
		if is_instance_valid(t):
			t.visible = false
	var idx := 0
	for z in main.zombies:
		if not is_instance_valid(z) or z.state == z.State.DEAD:
			continue
		var tag_txt: String = z.get_tag()
		if tag_txt == "" and z.hp >= z.max_hp:
			continue
		var wp: Vector3 = z.global_position + Vector3(0, 2.35, 0)
		if cam.is_position_behind(wp):
			continue
		var sp := cam.unproject_position(wp)
		if idx >= _enemy_tags.size():
			var vb := VBoxContainer.new()
			vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var lb := _make_lbl("", 11, Color(1.0, 0.42, 0.25))
			lb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			var pb := ProgressBar.new()
			pb.custom_minimum_size = Vector2(56, 6)
			pb.show_percentage = false
			vb.add_child(lb)
			vb.add_child(pb)
			_world_overlay.add_child(vb)
			_enemy_tags.append(vb)
		var box: VBoxContainer = _enemy_tags[idx]
		box.visible = true
		box.position = sp - Vector2(28, 22)
		var lbl: Label = box.get_child(0)
		var bar: ProgressBar = box.get_child(1)
		lbl.text = tag_txt
		lbl.visible = tag_txt != ""
		lbl.add_theme_color_override("font_color", Color(0.55, 0.98, 0.35) if tag_txt == "SPITTER" else Color(1.0, 0.38, 0.26))
		bar.max_value = z.max_hp
		bar.value = z.hp
		idx += 1


func spawn_damage_number(world_pos: Vector3, amount: float, is_crit: bool) -> void:
	if main == null or not is_instance_valid(main.cam) or not is_instance_valid(_world_overlay):
		return
	var cam: Camera3D = main.cam.camera
	if cam == null or cam.is_position_behind(world_pos):
		return
	var sp := cam.unproject_position(world_pos)
	var lbl := Label.new()
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.text = ("CRIT -%d" % int(amount)) if is_crit else str(int(amount))
	lbl.add_theme_font_size_override("font_size", 18 if is_crit else 14)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.28, 0.22) if is_crit else Color(1.0, 0.92, 0.65))
	lbl.position = sp - Vector2(24, 14)
	_world_overlay.add_child(lbl)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 34.0, 0.55).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.55)
	tw.chain().tween_callback(lbl.queue_free)


func spawn_pickup_text(txt: String, world_pos: Vector3) -> void:
	if main == null or not is_instance_valid(main.cam) or not is_instance_valid(_world_overlay):
		return
	var cam: Camera3D = main.cam.camera
	if cam == null or cam.is_position_behind(world_pos):
		return
	var sp := cam.unproject_position(world_pos)
	var lbl := Label.new()
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 14)
	lbl.add_theme_color_override("font_color", Color(0.35, 0.95, 0.55))
	lbl.position = sp - Vector2(24, 12)
	_world_overlay.add_child(lbl)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 30.0, 0.65).set_ease(Tween.EASE_OUT)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.65)
	tw.chain().tween_callback(lbl.queue_free)


func show_main_menu(has_save: bool) -> void:
	_main_menu.visible = true
	for c in _main_menu.get_node("VBox").get_children():
		if c.name == "BtnContinue":
			c.disabled = not has_save


func hide_main_menu() -> void:
	_main_menu.visible = false


func show_dead_screen() -> void:
	_dead_panel.visible = true


func open_train_menu() -> void:
	_train_panel.visible = true
	refresh_hud()


func open_settings_menu() -> void:
	if is_instance_valid(_settings_panel):
		_settings_panel.visible = not _settings_panel.visible


func refresh_hud() -> void:
	if main == null or not is_instance_valid(_res_lbl):
		return
	var r := InventoryManager.resources
	_res_lbl.text = "FUEL %d/3   |   SCRAP %d   |   AMMO %d   |   MED %d" % [
		int(r["fuel"]), int(r["scrap"]), int(r["ammo"]), int(r["medicine"])
	]
	_obj_lbl.text = "CHAPTER 1: THE LAST DEPARTURE\n%s  //  TRAIN HP %d%%  FUEL %d" % [
		MissionManager.get_objective_text().to_upper(),
		int(InventoryManager.train_health),
		int(InventoryManager.train_fuel)
	]
	if is_instance_valid(_train_info):
		_train_info.text = "Locomotive Engine Lv.%d  |  Armor Lv.%d  |  Weapon Lv.%d\nTrain HP: %d/%d  |  Fuel: %d/%d" % [
			InventoryManager.train_engine_lv, InventoryManager.train_armor_lv, InventoryManager.weapon_damage_lv,
			int(InventoryManager.train_health), int(InventoryManager.train_max_health),
			int(InventoryManager.train_fuel), int(InventoryManager.train_max_fuel),
		]


func on_player_hp(hp: float, max_hp: float) -> void:
	if is_instance_valid(_hp_bar):
		_hp_bar.max_value = max_hp
		_hp_bar.value = hp
		_hp_lbl.text = "%d/%d" % [int(hp), int(max_hp)]
	if hp < _last_hp and is_instance_valid(_damage_flash):
		_damage_flash.color = Color(0.85, 0.12, 0.10, 0.34)
		var tw := create_tween()
		tw.tween_property(_damage_flash, "color:a", 0.0, 0.32).set_ease(Tween.EASE_OUT)
	_last_hp = hp


func show_banner(txt: String, col: Color) -> void:
	if not is_instance_valid(_banner_lbl):
		return
	_banner_lbl.text = txt
	_banner_lbl.add_theme_color_override("font_color", col)
	_banner_lbl.modulate.a = 1.0
	_banner_lbl.scale = Vector2(1.12, 1.12)
	var tw := create_tween()
	tw.tween_property(_banner_lbl, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(2.0)
	tw.tween_property(_banner_lbl, "modulate:a", 0.0, 0.5)


func show_combo(count: int) -> void:
	if not is_instance_valid(_combo_lbl):
		return
	if count < 2:
		_combo_lbl.visible = false
		return
	_combo_lbl.visible = true
	_combo_lbl.text = "COMBO x%d" % count
	_combo_lbl.scale = Vector2(1.25, 1.25)
	var tw := create_tween()
	tw.tween_property(_combo_lbl, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func on_player_stamina(stam: float, max_stam: float) -> void:
	if is_instance_valid(_stam_bar):
		_stam_bar.max_value = max_stam
		_stam_bar.value = stam


func on_weapon_changed(wname: String, mag: int, mag_max: int, reloading: bool) -> void:
	if is_instance_valid(_weapon_lbl):
		_weapon_lbl.text = "%s\n%s" % [wname.to_upper(), "RELOADING" if reloading else "%d / %d" % [mag, mag_max]]


func on_interact_prompt(txt: String) -> void:
	if txt == "TRAIN_MENU":
		open_train_menu()
		return
	if is_instance_valid(_interact_btn):
		_interact_btn.visible = txt != ""
		_interact_btn.text = txt


func _upgrade_weapon_damage() -> void:
	if InventoryManager.spend_resource("scrap", 12):
		InventoryManager.weapon_damage_lv += 1
		InventoryManager.resources_changed.emit()


func _build_ui() -> void:
	_damage_flash = ColorRect.new()
	_damage_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_damage_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_damage_flash.color = Color(0.85, 0.12, 0.10, 0.0)
	add_child(_damage_flash)

	_world_overlay = Control.new()
	_world_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_world_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_world_overlay)

	_banner_lbl = _make_lbl("", 22, ACCENT_ORG)
	_banner_lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_banner_lbl.offset_left = 340
	_banner_lbl.offset_right = -340
	_banner_lbl.offset_top = 74
	_banner_lbl.offset_bottom = 110
	_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_lbl.modulate.a = 0.0
	_banner_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_banner_lbl)

	_combo_lbl = _make_lbl("", 18, Color(1.0, 0.80, 0.25))
	_combo_lbl.position = Vector2(20, 108)
	_combo_lbl.visible = false
	_combo_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_combo_lbl)

	# TOP-LEFT: Survivor Portrait + HP/Stamina + Compact Resources
	var tl := _make_panel(Vector2(14, 12), Vector2(310, 86))
	add_child(tl)
	var tlv := VBoxContainer.new()
	tlv.add_theme_constant_override("separation", 4)
	tl.add_child(tlv)
	var hrow := HBoxContainer.new()
	hrow.add_theme_constant_override("separation", 8)
	tlv.add_child(hrow)

	var port := ColorRect.new()
	port.custom_minimum_size = Vector2(44, 44)
	port.color = Color(0.22, 0.26, 0.24)
	var plbl := _make_lbl("MECH\nLV.1", 10, ACCENT_ORG)
	plbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	plbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	port.add_child(plbl)
	hrow.add_child(port)

	var bars := VBoxContainer.new()
	bars.add_theme_constant_override("separation", 3)
	hrow.add_child(bars)

	var hp_row := HBoxContainer.new()
	bars.add_child(hp_row)
	_hp_bar = ProgressBar.new()
	_hp_bar.custom_minimum_size = Vector2(170, 14)
	_hp_bar.value = 100
	_hp_bar.show_percentage = false
	var sb_fill := StyleBoxFlat.new()
	sb_fill.bg_color = Color(0.32, 0.78, 0.28)
	_hp_bar.add_theme_stylebox_override("fill", sb_fill)
	hp_row.add_child(_hp_bar)
	_hp_lbl = _make_lbl("100/100", 11, Color.WHITE)
	hp_row.add_child(_hp_lbl)

	_stam_bar = ProgressBar.new()
	_stam_bar.custom_minimum_size = Vector2(170, 7)
	_stam_bar.value = 100
	_stam_bar.show_percentage = false
	var sb_stam := StyleBoxFlat.new()
	sb_stam.bg_color = Color(0.95, 0.78, 0.22)
	_stam_bar.add_theme_stylebox_override("fill", sb_stam)
	bars.add_child(_stam_bar)

	bars.add_child(_make_lbl("LV. 1  MECHANIC", 10, Color(0.75, 0.80, 0.82)))
	_res_lbl = _make_lbl("", 11, Color(0.92, 0.88, 0.76))
	tlv.add_child(_res_lbl)

	# TOP-CENTER: Chapter & Objective Banner
	var tc := _make_panel(Vector2(0, 12), Vector2(390, 54))
	tc.set_anchors_preset(Control.PRESET_TOP_WIDE)
	tc.offset_left = 445
	tc.offset_right = -445
	tc.offset_top = 12
	tc.offset_bottom = 66
	add_child(tc)
	_obj_lbl = _make_lbl("", 12, ACCENT_ORG)
	_obj_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tc.add_child(_obj_lbl)

	# TOP-RIGHT: Radar Minimap + Train/Audio
	var rpanel := Control.new()
	rpanel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	rpanel.offset_left = -132
	rpanel.offset_top = 12
	rpanel.offset_right = -12
	rpanel.offset_bottom = 132
	add_child(rpanel)
	var rw := RadarWidget.new()
	rw.main_ref = main
	rw.set_anchors_preset(Control.PRESET_FULL_RECT)
	rpanel.add_child(rw)
	_radar = rw

	var tr_btns := HBoxContainer.new()
	tr_btns.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tr_btns.offset_left = -290
	tr_btns.offset_top = 14
	tr_btns.offset_right = -142
	tr_btns.offset_bottom = 50
	tr_btns.add_theme_constant_override("separation", 6)
	add_child(tr_btns)
	var b_train := _make_btn("TRAIN [T]", ACCENT_ORG, 82, 34)
	b_train.pressed.connect(open_train_menu)
	tr_btns.add_child(b_train)
	var b_mute := _make_btn("AUDIO", Color(0.24, 0.28, 0.30), 62, 34)
	b_mute.pressed.connect(open_settings_menu)
	tr_btns.add_child(b_mute)

	# BOTTOM-LEFT: Virtual Movement Joystick + Sprint
	var joy := JoystickWidget.new()
	joy.player_ref = main.player
	joy.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joy.offset_left = 24
	joy.offset_top = -156
	joy.offset_right = 156
	joy.offset_bottom = -24
	add_child(joy)

	var b_sprint := _make_btn("SPRINT", Color(0.22, 0.26, 0.28), 72, 36)
	b_sprint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	b_sprint.offset_left = 166
	b_sprint.offset_top = -62
	b_sprint.offset_right = 238
	b_sprint.offset_bottom = -26
	b_sprint.button_down.connect(func(): main.player.sprint_held = true)
	b_sprint.button_up.connect(func(): main.player.sprint_held = false)
	add_child(b_sprint)

	# BOTTOM-CENTER: Glowing Interact / Collect Fuel Prompt (clear of bottom-right buttons!)
	_interact_btn = _make_btn("COLLECT FUEL", ACCENT_ORG, 220, 42)
	_interact_btn.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_interact_btn.offset_left = -110
	_interact_btn.offset_top = -62
	_interact_btn.offset_right = 110
	_interact_btn.offset_bottom = -20
	_interact_btn.visible = false
	_interact_btn.pressed.connect(func(): main.player.trigger_interact())
	add_child(_interact_btn)

	# BOTTOM-RIGHT: Circular Tactical Action Cluster (Fire, Reload, Dodge, Melee, Medkit, Weapon)
	var br := Control.new()
	br.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	br.offset_left = -255
	br.offset_top = -185
	br.offset_right = -12
	br.offset_bottom = -12
	add_child(br)

	var wpanel := _make_panel(Vector2(104, 126), Vector2(136, 44))
	br.add_child(wpanel)
	_weapon_lbl = _make_lbl("ASSAULT RIFLE\n30 / 30", 11, Color.WHITE)
	_weapon_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wpanel.add_child(_weapon_lbl)

	var b_fire := _make_circle_btn("FIRE", ACCENT_ORG, 78)
	b_fire.position = Vector2(142, 40)
	b_fire.button_down.connect(func(): main.player._hud_firing = true)
	b_fire.button_up.connect(func(): main.player._hud_firing = false)
	br.add_child(b_fire)

	var b_rel := _make_circle_btn("REL\n[R]", Color(0.18, 0.22, 0.26, 0.88), 48)
	b_rel.position = Vector2(158, -14)
	b_rel.pressed.connect(func(): main.player.start_reload())
	br.add_child(b_rel)

	var b_dod := _make_circle_btn("ROLL\n[SPC]", Color(0.22, 0.36, 0.26, 0.88), 48)
	b_dod.position = Vector2(86, 44)
	b_dod.pressed.connect(func(): main.player.trigger_dodge())
	br.add_child(b_dod)

	var b_melee := _make_circle_btn("MELEE", Color(0.24, 0.26, 0.30, 0.88), 46)
	b_melee.position = Vector2(30, 74)
	b_melee.pressed.connect(func(): main.player.trigger_melee())
	br.add_child(b_melee)

	var b_wep := _make_circle_btn("GUN\n[Q]", Color(0.20, 0.24, 0.28, 0.88), 44)
	b_wep.position = Vector2(54, 124)
	b_wep.pressed.connect(func(): main.player.switch_weapon())
	br.add_child(b_wep)

	var b_med := _make_circle_btn("MED", Color(0.55, 0.20, 0.20, 0.88), 42)
	b_med.position = Vector2(102, 2)
	b_med.pressed.connect(func(): main.player.heal_from_medkit())
	br.add_child(b_med)

	_build_modals()


func _build_modals() -> void:
	_train_panel = _make_panel(Vector2.ZERO, Vector2(460, 390))
	_train_panel.set_anchors_preset(Control.PRESET_CENTER)
	_train_panel.offset_left = -230
	_train_panel.offset_right = 230
	_train_panel.offset_top = -195
	_train_panel.offset_bottom = 195
	_train_panel.visible = false
	add_child(_train_panel)
	var tv2 := VBoxContainer.new()
	tv2.add_theme_constant_override("separation", 8)
	_train_panel.add_child(tv2)
	tv2.add_child(_make_lbl("LOCOMOTIVE WORKSHOP", 18, ACCENT_ORG))
	_train_info = _make_lbl("", 13, Color.WHITE)
	tv2.add_child(_train_info)

	for pair in [
		["Upgrade Engine (Scrap + Parts)", func(): InventoryManager.upgrade_train_engine()],
		["Upgrade Armor Plates (Scrap + Wood)", func(): InventoryManager.upgrade_train_armor()],
		["Repair Train (+35 HP / 8 Scrap)", func(): InventoryManager.repair_train()],
		["Craft +30 Ammo (6 Scrap)", func(): InventoryManager.craft_ammo()],
		["Upgrade Weapon Damage (+20% / 12 Scrap)", Callable(self, "_upgrade_weapon_damage")],
	]:
		var btn := _make_btn(pair[0], Color(0.20, 0.24, 0.28), 420, 34)
		var fn: Callable = pair[1]
		btn.pressed.connect(func():
			fn.call()
			main.save_game_state()
			refresh_hud()
		)
		tv2.add_child(btn)

	var dep := _make_btn("DEPART TO NEXT STATION (15 FUEL)", MUTED_GRN, 420, 40)
	dep.pressed.connect(func():
		_train_panel.visible = false
		main.depart_to_next_station()
	)
	tv2.add_child(dep)

	var cls := _make_btn("CLOSE", Color(0.45, 0.20, 0.20), 160, 34)
	cls.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cls.pressed.connect(func(): _train_panel.visible = false)
	tv2.add_child(cls)

	_settings_panel = _make_panel(Vector2.ZERO, Vector2(360, 260))
	_settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	_settings_panel.offset_left = -180
	_settings_panel.offset_right = 180
	_settings_panel.offset_top = -130
	_settings_panel.offset_bottom = 130
	_settings_panel.visible = false
	add_child(_settings_panel)
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 10)
	_settings_panel.add_child(sv)
	sv.add_child(_make_lbl("AUDIO & SETTINGS", 18, ACCENT_ORG))
	sv.add_child(_make_lbl("SFX Volume", 12, Color.WHITE))
	var sfx_sl := HSlider.new()
	sfx_sl.min_value = 0.0
	sfx_sl.max_value = 1.0
	sfx_sl.step = 0.05
	sfx_sl.value = 1.0
	sfx_sl.value_changed.connect(func(v): AudioManager.set_bus_volume(&"SFX", v))
	sv.add_child(sfx_sl)
	sv.add_child(_make_lbl("Ambience Volume", 12, Color.WHITE))
	var amb_sl := HSlider.new()
	amb_sl.min_value = 0.0
	amb_sl.max_value = 1.0
	amb_sl.step = 0.05
	amb_sl.value = 0.75
	amb_sl.value_changed.connect(func(v): AudioManager.set_bus_volume(&"Ambience", v))
	sv.add_child(amb_sl)
	var b_m := _make_btn("TOGGLE MUTE", Color(0.28, 0.32, 0.36), 300, 34)
	b_m.pressed.connect(func(): AudioManager.set_muted(not AudioManager.is_muted()))
	sv.add_child(b_m)
	var scls := _make_btn("CLOSE", Color(0.45, 0.20, 0.20), 160, 34)
	scls.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	scls.pressed.connect(func(): _settings_panel.visible = false)
	sv.add_child(scls)

	_main_menu = _make_panel(Vector2.ZERO, Vector2(400, 290))
	_main_menu.set_anchors_preset(Control.PRESET_CENTER)
	_main_menu.offset_left = -200
	_main_menu.offset_right = 200
	_main_menu.offset_top = -145
	_main_menu.offset_bottom = 145
	add_child(_main_menu)
	var mv := VBoxContainer.new()
	mv.name = "VBox"
	mv.add_theme_constant_override("separation", 12)
	_main_menu.add_child(mv)
	mv.add_child(_make_lbl("ZOMBIE EXPRESS", 26, ACCENT_ORG))
	mv.add_child(_make_lbl("LAST TRAIN OUT  //  CHAPTER 1", 12, Color(0.75, 0.80, 0.82)))
	var b_cont := _make_btn("CONTINUE", MUTED_GRN, 350, 44)
	b_cont.name = "BtnContinue"
	b_cont.pressed.connect(func(): main.continue_saved_game())
	var b_new := _make_btn("NEW GAME", ACCENT_ORG, 350, 44)
	b_new.pressed.connect(func(): main.start_new_game())
	mv.add_child(b_cont)
	mv.add_child(b_new)

	_dead_panel = _make_panel(Vector2.ZERO, Vector2(360, 200))
	_dead_panel.set_anchors_preset(Control.PRESET_CENTER)
	_dead_panel.offset_left = -180
	_dead_panel.offset_right = 180
	_dead_panel.offset_top = -100
	_dead_panel.offset_bottom = 100
	_dead_panel.visible = false
	add_child(_dead_panel)
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 14)
	_dead_panel.add_child(dv)
	dv.add_child(_make_lbl("SURVIVOR DOWN", 24, Color(0.95, 0.25, 0.25)))
	var b_resp := _make_btn("RESPAWN AT TRAIN", ACCENT_ORG, 300, 44)
	b_resp.pressed.connect(func():
		_dead_panel.visible = false
		main.respawn_player()
	)
	dv.add_child(b_resp)


func _make_panel(pos: Vector2, sz: Vector2) -> PanelContainer:
	var pc := PanelContainer.new()
	pc.position = pos
	pc.custom_minimum_size = sz
	var sb := StyleBoxFlat.new()
	sb.bg_color = BG_DARK
	sb.border_color = BORDER_MIL
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(8)
	pc.add_theme_stylebox_override("panel", sb)
	return pc


func _make_lbl(txt: String, sz: int, col: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	return l


func _make_circle_btn(txt: String, col: Color, sz: int) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(sz, sz)
	b.size = Vector2(sz, sz)
	b.add_theme_font_size_override("font_size", 11)
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = Color(0.85, 0.88, 0.90, 0.65)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(sz / 2)
	b.add_theme_stylebox_override("normal", sb)
	return b


func _make_btn(txt: String, col: Color, w: int, h: int) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(w, h)
	b.add_theme_font_size_override("font_size", 12)
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(6)
	b.add_theme_stylebox_override("normal", sb)
	return b
