extends CanvasLayer
## UIManager for the battle HUD.

var battle
var root: Control
var _ui_rects: Array[Control] = []
var spire_bar: ProgressBar
var spire_lbl: Label
var wave_lbl: Label
var enemy_lbl: Label
var energy_lbl: Label
var coin_lbl: Label
var next_panel: PanelContainer
var next_lbl: Label
var next_btn: Button
var cards := {}            # id -> Control
var card_row: HBoxContainer
var side: PanelContainer
var side_name: Label
var side_title: Label
var side_stats: Label
var side_hp: ProgressBar
var btn_up: Button
var btn_target: Button
var btn_move: Button
var btn_ult: Button
var boss_panel: PanelContainer
var boss_name: Label
var boss_hpbar: ProgressBar
var boss_ref = null
var toast_box: VBoxContainer
var letter_top: ColorRect
var letter_bot: ColorRect
var intro_box: VBoxContainer
var storm_rect: ColorRect
var hurt_rect: ColorRect
var ult_box: Control
var pause_layer: Control
var result_layer: Control
var _spire_shake := 0.0

func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_build_fx_layers()
	_build_top()
	_build_cards()
	_build_side()
	_build_boss()
	_build_toasts()
	_build_letterbox()

func is_over_ui(pos: Vector2) -> bool:
	if pause_layer and pause_layer.visible:
		return true
	if result_layer and result_layer.visible:
		return true
	for c in _ui_rects:
		if is_instance_valid(c) and c.is_visible_in_tree() and c.get_global_rect().grow(4).has_point(pos):
			return true
	return false

# ------------------------------------------------------------------ top bar

func _build_top() -> void:
	# Spire health (top-left)
	var sp := UIKit.panel(UIKit.CYAN_DIM, -0.12)
	sp.position = Vector2(14, 10)
	sp.custom_minimum_size = Vector2(300, 0)
	root.add_child(sp)
	_ui_rects.append(sp)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	sp.add_child(h)
	var icon := Control.new()
	icon.custom_minimum_size = Vector2(30, 40)
	icon.draw.connect(func(): UIKit.draw_icon(icon, "spire", Vector2(15, 20), 17, UIKit.CYAN))
	h.add_child(icon)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	h.add_child(v)
	var hh := HBoxContainer.new()
	v.add_child(hh)
	hh.add_child(UIKit.label("AETHER SPIRE", 15, UIKit.MUTED, true))
	var sp_space := Control.new(); sp_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hh.add_child(sp_space)
	spire_lbl = UIKit.label("3000", 15, UIKit.TEXT, true)
	hh.add_child(spire_lbl)
	spire_bar = UIKit.bar(UIKit.CYAN, 240, 14)
	v.add_child(spire_bar)
	# wave + enemies (top-centre)
	var wp := UIKit.panel(UIKit.CYAN_DIM, -0.12)
	wp.set_anchors_preset(Control.PRESET_CENTER_TOP)
	wp.position = Vector2(-150, 10)
	wp.custom_minimum_size = Vector2(300, 0)
	wp.grow_horizontal = Control.GROW_DIRECTION_BOTH
	root.add_child(wp)
	_ui_rects.append(wp)
	var wh := HBoxContainer.new()
	wh.alignment = BoxContainer.ALIGNMENT_CENTER
	wh.add_theme_constant_override("separation", 18)
	wp.add_child(wh)
	wave_lbl = UIKit.label("WAVE 1 / 6", 22, UIKit.TEXT, true)
	wh.add_child(wave_lbl)
	var sk := Control.new()
	sk.custom_minimum_size = Vector2(20, 26)
	sk.draw.connect(func(): UIKit.draw_icon(sk, "skull", Vector2(10, 13), 9, UIKit.RED))
	wh.add_child(sk)
	enemy_lbl = UIKit.label("0", 22, UIKit.RED, true)
	wh.add_child(enemy_lbl)
	# next wave panel
	next_panel = UIKit.panel(UIKit.GOLD.darkened(0.3), -0.12)
	next_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	next_panel.position = Vector2(-210, 66)
	next_panel.custom_minimum_size = Vector2(420, 0)
	next_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	root.add_child(next_panel)
	_ui_rects.append(next_panel)
	var nh := HBoxContainer.new()
	nh.add_theme_constant_override("separation", 12)
	next_panel.add_child(nh)
	next_lbl = UIKit.label("", 17, UIKit.TEXT, true)
	next_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
	nh.add_child(next_lbl)
	next_btn = UIKit.button("START ▶", 17, UIKit.GOLD, 120, 40)
	next_btn.pressed.connect(func(): battle.waves.call_early())
	nh.add_child(next_btn)
	# resources + pause (top-right)
	var rp := UIKit.panel(UIKit.CYAN_DIM, -0.12)
	rp.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	rp.position = Vector2(-330, 10)
	rp.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	rp.custom_minimum_size = Vector2(250, 0)
	root.add_child(rp)
	_ui_rects.append(rp)
	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 8)
	rp.add_child(rh)
	var ei := Control.new(); ei.custom_minimum_size = Vector2(22, 30)
	ei.draw.connect(func(): UIKit.draw_icon(ei, "energy", Vector2(11, 15), 12, UIKit.CYAN))
	rh.add_child(ei)
	energy_lbl = UIKit.label("300", 24, UIKit.CYAN, true)
	energy_lbl.custom_minimum_size = Vector2(80, 0)
	rh.add_child(energy_lbl)
	var ci := Control.new(); ci.custom_minimum_size = Vector2(22, 30)
	ci.draw.connect(func(): UIKit.draw_icon(ci, "coin", Vector2(11, 15), 10, UIKit.GOLD))
	rh.add_child(ci)
	coin_lbl = UIKit.label("0", 22, UIKit.GOLD, true)
	rh.add_child(coin_lbl)
	var pb := UIKit.button("", 18, UIKit.CYAN, 58, 52)
	pb.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pb.position = Vector2(-72, 10)
	var pic := Control.new()
	pic.set_anchors_preset(Control.PRESET_FULL_RECT)
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.draw.connect(func(): UIKit.draw_icon(pic, "pause", pic.size * 0.5, 13, UIKit.TEXT))
	pb.add_child(pic)
	pb.pressed.connect(toggle_pause)
	root.add_child(pb)
	_ui_rects.append(pb)

func refresh_top() -> void:
	if battle == null or battle.resources == null:
		return
	energy_lbl.text = str(int(battle.resources.energy))
	coin_lbl.text = str(battle.resources.coins_earned)
	wave_lbl.text = battle.waves.waves_label()
	enemy_lbl.text = str(battle.living_enemies() + battle.spawner.pending())

func on_spire(hp: float, mx: float) -> void:
	spire_bar.value = hp / mx
	spire_lbl.text = "%d / %d" % [int(hp), int(mx)]
	var col := UIKit.CYAN if hp / mx > 0.5 else (UIKit.GOLD if hp / mx > 0.25 else UIKit.RED)
	spire_bar.add_theme_stylebox_override("fill", UIKit.bar_style(col))

func spire_hit() -> void:
	_spire_shake = 0.3
	hurt_rect.color.a = 0.22

# ------------------------------------------------------------------ hero cards

func _build_cards() -> void:
	card_row = HBoxContainer.new()
	card_row.anchor_left = 0.0
	card_row.anchor_right = 1.0
	card_row.anchor_top = 1.0
	card_row.anchor_bottom = 1.0
	card_row.offset_top = -148
	card_row.offset_bottom = -10
	card_row.alignment = BoxContainer.ALIGNMENT_CENTER
	card_row.add_theme_constant_override("separation", 10)
	card_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(card_row)

func refresh_cards() -> void:
	if card_row.get_child_count() == 0:
		for id in HeroData.ORDER:
			var c := _make_card(id)
			card_row.add_child(c)
			cards[id] = c
			_ui_rects.append(c)
	for id in cards:
		(cards[id] as Control).queue_redraw()

func _make_card(id: String) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(112, 138)
	c.mouse_filter = Control.MOUSE_FILTER_STOP
	var tex := UIKit.portrait(id)
	var D: Dictionary = HeroData.HEROES[id]
	c.draw.connect(_draw_card.bind(c, id, tex, D))
	c.gui_input.connect(func(ev):
		# touch arrives as an emulated mouse click too, so only the mouse event is used (one press per tap)
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			_card_pressed(id)
			c.accept_event())
	return c

func _draw_card(c: Control, id: String, tex: Texture2D, D: Dictionary) -> void:
	var unlocked: bool = id in battle.hero_mgr.roster
	var st: String = battle.hero_mgr.card_state(id) if unlocked else "locked"
	var r := Rect2(Vector2.ZERO, c.size)
	var accent: Color = D["glow"]
	var sel: bool = battle.hero_mgr.placing == id or (battle.hero_mgr.selected != null and is_instance_valid(battle.hero_mgr.selected) and battle.hero_mgr.selected.id == id)
	c.draw_style_box(UIKit.panel_style(accent if sel else accent.darkened(0.55), Color(0.04, 0.055, 0.08, 0.94), 0.0, 4, 2 if not sel else 3), r)
	var pr := Rect2(6, 6, c.size.x - 12, 88)
	c.draw_rect(pr, Color(accent.r * 0.15, accent.g * 0.15, accent.b * 0.2, 1.0))
	c.draw_texture_rect(tex, pr, false, Color(1, 1, 1) if st != "locked" else Color(0.2, 0.2, 0.22))
	var f := UIKit.font(true)
	c.draw_string_outline(f, Vector2(8, 112), D["name"], HORIZONTAL_ALIGNMENT_LEFT, c.size.x - 16, 15, 3, Color(0, 0, 0, 0.8))
	c.draw_string(f, Vector2(8, 112), D["name"], HORIZONTAL_ALIGNMENT_LEFT, c.size.x - 16, 15, UIKit.TEXT)
	match st:
		"locked":
			c.draw_string(f, Vector2(8, 130), "LOCKED", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, UIKit.MUTED)
		"deployed":
			var h = battle.hero_mgr.deployed[id]
			var frac: float = h.hp / h.max_hp
			c.draw_rect(Rect2(8, 120, c.size.x - 16, 5), Color(0, 0, 0, 0.8))
			c.draw_rect(Rect2(8, 120, (c.size.x - 16) * frac, 5), UIKit.GREEN)
			var ready: bool = h.ult_charge >= 1.0
			var cc := Vector2(c.size.x - 22, 22)
			c.draw_circle(cc, 15, Color(0, 0, 0, 0.7))
			c.draw_arc(cc, 13, -PI / 2, -PI / 2 + TAU * h.ult_charge, 28, accent, 4.0, true)
			if ready:
				var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.012)
				c.draw_style_box(UIKit.panel_style(Color(accent.r, accent.g, accent.b, 0.6 + 0.4 * pulse), Color(0, 0, 0, 0), 0.0, 4, 3), r.grow(2))
				c.draw_string_outline(f, Vector2(8, 86), "ULTIMATE", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, 4, Color(0, 0, 0, 0.9))
				c.draw_string(f, Vector2(8, 86), "ULTIMATE", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, accent.lightened(0.3))
			c.draw_string(f, Vector2(8, 136), "LV %d" % h.field_level, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UIKit.GOLD)
		"cooldown":
			c.draw_rect(pr, Color(0, 0, 0, 0.65))
			c.draw_string(f, pr.get_center() + Vector2(-14, 10), "%d" % ceil(battle.hero_mgr.cooldown[id]), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, UIKit.TEXT)
			_draw_cost(c, f, id, UIKit.MUTED)
		"poor":
			c.draw_rect(pr, Color(0, 0, 0, 0.45))
			_draw_cost(c, f, id, UIKit.RED)
		_:
			_draw_cost(c, f, id, UIKit.CYAN)

func _draw_cost(c: Control, f: Font, id: String, col: Color) -> void:
	UIKit.draw_icon(c, "energy", Vector2(15, 128), 7, col)
	c.draw_string(f, Vector2(26, 134), str(HeroData.HEROES[id]["cost"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, col)

func _card_pressed(id: String) -> void:
	var hm = battle.hero_mgr
	if not (id in hm.roster):
		toast("UNLOCK %s IN THE CAMPAIGN" % HeroData.HEROES[id]["name"], UIKit.MUTED)
		return
	if hm.placing == id:
		hm.cancel_place()
		refresh_cards()
		return
	if hm.deployed.has(id):
		var h = hm.deployed[id]
		if h.ult_ready():
			if not h.trigger_ult():
				toast("NO TARGETS IN RANGE", UIKit.MUTED)
		else:
			hm.select(h)
			battle.rig.focus_on(h.global_position)
		return
	hm.begin_place(id)
	if hm.placing == id:
		toast("DRAG ONTO THE CITY TO DEPLOY  ·  TAP CARD TO CANCEL", UIKit.CYAN)
	refresh_cards()

# ------------------------------------------------------------------ selected hero panel

func _build_side() -> void:
	side = UIKit.panel(UIKit.CYAN_DIM)
	side.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	side.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	side.position = Vector2(-264, -150)
	side.custom_minimum_size = Vector2(250, 0)
	side.visible = false
	root.add_child(side)
	_ui_rects.append(side)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	side.add_child(v)
	side_name = UIKit.label("", 24, UIKit.TEXT, true)
	v.add_child(side_name)
	side_title = UIKit.label("", 14, UIKit.MUTED)
	v.add_child(side_title)
	side_hp = UIKit.bar(UIKit.GREEN, 220, 10)
	v.add_child(side_hp)
	side_stats = UIKit.label("", 15, UIKit.TEXT)
	v.add_child(side_stats)
	btn_up = UIKit.button("UPGRADE", 16, UIKit.GOLD, 220, 42)
	btn_up.pressed.connect(func():
		if battle.hero_mgr.selected:
			battle.hero_mgr.upgrade(battle.hero_mgr.selected))
	v.add_child(btn_up)
	btn_target = UIKit.button("TARGET", 15, UIKit.CYAN, 220, 40)
	btn_target.pressed.connect(func():
		var h = battle.hero_mgr.selected
		if h:
			var i := HeroData.TARGET_MODES.find(h.target_mode)
			h.target_mode = HeroData.TARGET_MODES[(i + 1) % HeroData.TARGET_MODES.size()]
			h.target = null
			on_select(h))
	v.add_child(btn_target)
	btn_move = UIKit.button("MOVE", 15, UIKit.CYAN, 220, 40)
	btn_move.pressed.connect(func():
		battle.set_move_mode(true)
		set_move_mode(true))
	v.add_child(btn_move)
	btn_ult = UIKit.button("ULTIMATE", 17, UIKit.GOLD, 220, 46)
	btn_ult.pressed.connect(func():
		var h = battle.hero_mgr.selected
		if h and h.ult_ready():
			if not h.trigger_ult():
				toast("NO TARGETS IN RANGE", UIKit.MUTED))
	v.add_child(btn_ult)

func on_select(h) -> void:
	refresh_cards()
	if h == null or not is_instance_valid(h):
		side.visible = false
		set_move_mode(false)
		return
	side.visible = true
	side_name.text = "%s  ★%d" % [h.D["name"], h.field_level]
	side_name.add_theme_color_override("font_color", h.D["glow"].lightened(0.2))
	side_title.text = "%s · %s" % [h.D["title"], h.D["role"]]
	_update_side(h)

func _update_side(h) -> void:
	side_hp.value = h.hp / h.max_hp
	side_stats.text = "DMG %d   RANGE %d   SPD %.1f/s\nKILLS %d   ULT %d%%" % [int(h.dmg), int(h.rng), 1.0 / h.interval, h.kills, int(h.ult_charge * 100)]
	var c: int = battle.hero_mgr.upgrade_cost(h)
	btn_up.text = "MAX LEVEL" if c < 0 else "UPGRADE  ⚡%d" % c
	btn_up.disabled = c < 0 or not battle.resources.can_afford(c)
	btn_target.text = "TARGET: " + HeroData.TARGET_LABEL[h.target_mode]
	btn_ult.text = h.D["ult"]["name"] if h.ult_ready() else "CHARGING  %d%%" % int(h.ult_charge * 100)
	btn_ult.disabled = not h.ult_ready()

func set_move_mode(v: bool) -> void:
	btn_move.text = "TAP A SPOT TO MOVE" if v else "MOVE"
	if v:
		toast("TAP THE GROUND TO RELOCATE", UIKit.CYAN)

# ------------------------------------------------------------------ boss bar & intro

func _build_boss() -> void:
	boss_panel = UIKit.panel(UIKit.RED.darkened(0.2), -0.1)
	boss_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	boss_panel.position = Vector2(-280, 122)
	boss_panel.custom_minimum_size = Vector2(560, 0)
	boss_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	boss_panel.visible = false
	root.add_child(boss_panel)
	var v := VBoxContainer.new()
	boss_panel.add_child(v)
	boss_name = UIKit.label("", 20, UIKit.GOLD, true, HORIZONTAL_ALIGNMENT_CENTER)
	v.add_child(boss_name)
	boss_hpbar = UIKit.bar(UIKit.RED, 520, 16)
	v.add_child(boss_hpbar)
	var marks := Control.new()
	marks.set_anchors_preset(Control.PRESET_FULL_RECT)
	marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marks.draw.connect(func():
		for k in [0.66, 0.33]:
			marks.draw_line(Vector2(boss_hpbar.size.x * k, 0), Vector2(boss_hpbar.size.x * k, boss_hpbar.size.y), Color(1, 1, 1, 0.6), 2.0))
	boss_hpbar.add_child(marks)

func boss_bar(e) -> void:
	boss_ref = e
	boss_panel.visible = e != null
	if e:
		boss_name.text = e.D["name"]

func _build_letterbox() -> void:
	letter_top = ColorRect.new()
	letter_top.color = Color(0, 0, 0, 1)
	letter_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	letter_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(letter_top)
	letter_bot = ColorRect.new()
	letter_bot.color = Color(0, 0, 0, 1)
	letter_bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	letter_bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(letter_bot)
	intro_box = VBoxContainer.new()
	intro_box.set_anchors_preset(Control.PRESET_CENTER)
	intro_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	intro_box.grow_vertical = Control.GROW_DIRECTION_BOTH
	intro_box.alignment = BoxContainer.ALIGNMENT_CENTER
	intro_box.visible = false
	intro_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(intro_box)

func boss_intro(e) -> void:
	for c in intro_box.get_children():
		c.queue_free()
	var fc: Color = EnemyData.FACTIONS[e.faction]["color"]
	var warn := UIKit.label("⚠  WARNING  ⚠", 22, UIKit.RED, true, HORIZONTAL_ALIGNMENT_CENTER)
	intro_box.add_child(warn)
	var nm := UIKit.label(e.D["name"], 64, fc.lightened(0.25), true, HORIZONTAL_ALIGNMENT_CENTER)
	nm.add_theme_constant_override("outline_size", 10)
	intro_box.add_child(nm)
	intro_box.add_child(UIKit.label(e.D.get("title", "").to_upper(), 22, UIKit.TEXT, false, HORIZONTAL_ALIGNMENT_CENTER))
	intro_box.add_child(UIKit.label(EnemyData.FACTIONS[e.faction]["name"], 16, UIKit.MUTED, true, HORIZONTAL_ALIGNMENT_CENTER))
	intro_box.visible = true
	intro_box.modulate.a = 0.0
	intro_box.position = root.size * 0.5 - Vector2(300, 90)
	intro_box.custom_minimum_size = Vector2(600, 180)
	var vp := root.size
	var tw := create_tween().set_parallel(true)
	tw.tween_property(letter_top, "size:y", vp.y * 0.12, 0.4)
	tw.tween_property(letter_bot, "size:y", vp.y * 0.12, 0.4)
	tw.tween_property(letter_bot, "position:y", vp.y - vp.y * 0.12, 0.4)
	tw.tween_property(intro_box, "modulate:a", 1.0, 0.5).set_delay(0.6)
	for c in [card_row, side, next_panel]:
		c.visible = false

func boss_intro_end() -> void:
	var vp := root.size
	var tw := create_tween().set_parallel(true)
	tw.tween_property(letter_top, "size:y", 0.0, 0.35)
	tw.tween_property(letter_bot, "position:y", vp.y, 0.35)
	tw.tween_property(intro_box, "modulate:a", 0.0, 0.3)
	card_row.visible = true

# ------------------------------------------------------------------ banners, toasts, fx layers

func _build_fx_layers() -> void:
	hurt_rect = ColorRect.new()
	hurt_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	hurt_rect.color = Color(1, 0.1, 0.05, 0.0)
	hurt_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hurt_rect)
	storm_rect = ColorRect.new()
	storm_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	storm_rect.color = Color(0.05, 0.12, 0.25, 0.0)
	storm_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(storm_rect)
	ult_box = Control.new()
	ult_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	ult_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(ult_box)

func _build_toasts() -> void:
	toast_box = VBoxContainer.new()
	toast_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	toast_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	toast_box.position = Vector2(-300, 180)
	toast_box.custom_minimum_size = Vector2(600, 0)
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	root.add_child(toast_box)

func toast(text: String, col: Color) -> void:
	if toast_box.get_child_count() > 3:
		toast_box.get_child(0).queue_free()
	var l := UIKit.label(text, 20, col, true, HORIZONTAL_ALIGNMENT_CENTER)
	toast_box.add_child(l)
	var tw := l.create_tween()
	tw.tween_interval(1.8)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)

func banner(text: String, col: Color) -> void:
	var l := UIKit.label(text, 46, col, true, HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_constant_override("outline_size", 9)
	l.set_anchors_preset(Control.PRESET_CENTER)
	l.grow_horizontal = Control.GROW_DIRECTION_BOTH
	l.position = Vector2(-400, -120)
	l.custom_minimum_size = Vector2(800, 0)
	l.scale = Vector2(1.0, 1.0)
	root.add_child(l)
	l.modulate.a = 0.0
	var tw := l.create_tween()
	tw.tween_property(l, "modulate:a", 1.0, 0.25)
	tw.tween_interval(1.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)

func ult_banner(id: String, name: String) -> void:
	var D: Dictionary = HeroData.HEROES[id]
	var col: Color = D["glow"]
	var box := Control.new()
	box.position = Vector2(-520, root.size.y * 0.36)
	box.size = Vector2(520, 110)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tex := UIKit.portrait(id)
	box.draw.connect(func():
		var pts := PackedVector2Array([Vector2(0, 10), Vector2(500, 10), Vector2(470, 100), Vector2(0, 100)])
		box.draw_colored_polygon(pts, Color(0.02, 0.03, 0.05, 0.9))
		box.draw_rect(Rect2(0, 96, 470, 4), col)
		box.draw_rect(Rect2(0, 10, 500, 2), Color(col.r, col.g, col.b, 0.6))
		box.draw_texture_rect(tex, Rect2(10, -18, 120, 120), false)
		var f := UIKit.font(true)
		box.draw_string(f, Vector2(140, 46), D["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, 20, UIKit.MUTED)
		box.draw_string_outline(f, Vector2(140, 84), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, 6, Color(0, 0, 0, 0.9))
		box.draw_string(f, Vector2(140, 84), name, HORIZONTAL_ALIGNMENT_LEFT, -1, 36, col.lightened(0.35)))
	ult_box.add_child(box)
	var tw := box.create_tween()
	tw.tween_property(box, "position:x", 0.0, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.2)
	tw.tween_property(box, "modulate:a", 0.0, 0.35)
	tw.tween_callback(box.queue_free)

func storm(t: float) -> void:
	var tw := create_tween()
	tw.tween_property(storm_rect, "color:a", 0.35, 0.4)
	tw.tween_interval(t - 0.8)
	tw.tween_property(storm_rect, "color:a", 0.0, 0.5)

# ------------------------------------------------------------------ wave events

func on_wave_started(n: int, plan: Dictionary) -> void:
	next_panel.visible = false
	var f: String = plan["faction"]
	var fname: String = "MIXED ASSAULT" if f == "mixed" else EnemyData.FACTIONS[f]["name"]
	banner("WAVE %d · %s" % [n, fname], Color(1.0, 0.85, 0.5) if plan["boss"] == "" else UIKit.RED)
	refresh_top()

# ------------------------------------------------------------------ per frame

func _process(delta: float) -> void:
	if battle == null or battle.waves == null:
		return
	hurt_rect.color.a = max(0.0, hurt_rect.color.a - delta * 0.8)
	if battle.waves.state == "countdown" and not battle.intro_active and not battle.over:
		next_panel.visible = true
		var w: int = battle.waves.current_wave()
		var f := WaveData.faction_for_wave(w)
		var fname: String = "MIXED ASSAULT" if f == "mixed" else EnemyData.FACTIONS[f]["name"]
		var boss := "  ·  BOSS" if WaveData.is_boss_wave(w) else ""
		next_lbl.text = "NEXT  WAVE %d  ·  %s%s  ·  %ds" % [w, fname, boss, int(ceil(battle.waves.countdown))]
		next_lbl.add_theme_color_override("font_color", (EnemyData.FACTIONS[f]["color"] if f != "mixed" else UIKit.RED).lightened(0.3))
		next_btn.text = "START ▶  +%d" % int(max(0.0, battle.waves.countdown) * 3.0)
	else:
		next_panel.visible = false
	if Engine.get_process_frames() % 6 == 0:
		refresh_top()
		for id in cards:
			(cards[id] as Control).queue_redraw()
		var h = battle.hero_mgr.selected
		if side.visible and h and is_instance_valid(h):
			_update_side(h)
		elif side.visible:
			side.visible = false
	if boss_ref != null and is_instance_valid(boss_ref):
		boss_hpbar.value = boss_ref.hp / boss_ref.max_hp

# ------------------------------------------------------------------ pause / results

func toggle_pause() -> void:
	if battle.over or battle.intro_active:
		return
	if pause_layer and pause_layer.visible:
		pause_layer.visible = false
		get_tree().paused = false
		return
	if pause_layer == null:
		pause_layer = _modal("PAUSED")
		var v: VBoxContainer = pause_layer.get_meta("box")
		var b1 := UIKit.button("RESUME", 22, UIKit.CYAN, 300, 56)
		b1.pressed.connect(toggle_pause)
		v.add_child(b1)
		v.add_child(SettingsPanel.build())
		var b2 := UIKit.button("RESTART SECTOR", 20, UIKit.GOLD, 300, 52)
		b2.pressed.connect(func():
			get_tree().paused = false
			battle.get_parent().restart_battle())
		v.add_child(b2)
		var b3 := UIKit.button("QUIT TO MENU", 20, UIKit.RED, 300, 52)
		b3.pressed.connect(func():
			get_tree().paused = false
			battle.get_parent().return_to_menu())
		v.add_child(b3)
	pause_layer.visible = true
	get_tree().paused = true

func _modal(title: String) -> Control:
	var m := ColorRect.new()
	m.color = Color(0, 0.01, 0.03, 0.72)
	m.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(m)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	m.add_child(cc)
	var p := UIKit.panel(UIKit.CYAN)
	cc.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(v)
	v.add_child(UIKit.label(title, 38, UIKit.TEXT, true, HORIZONTAL_ALIGNMENT_CENTER))
	m.set_meta("box", v)
	return m

func show_result(victory: bool, s: Dictionary) -> void:
	card_row.visible = false
	side.visible = false
	boss_panel.visible = false
	result_layer = _modal("SECTOR SECURED" if victory else "THE SPIRE HAS FALLEN")
	var v: VBoxContainer = result_layer.get_meta("box")
	(v.get_child(0) as Label).add_theme_color_override("font_color", UIKit.GREEN if victory else UIKit.RED)
	v.add_child(UIKit.label(battle.sector.get("name", "ENDLESS SIEGE"), 18, UIKit.MUTED, true, HORIZONTAL_ALIGNMENT_CENTER))
	var stats := "Reached wave %d   ·   Enemies destroyed %d   ·   Spire integrity %d%%" % [s["wave"], s["kills"], int(s["spire"] * 100)]
	v.add_child(UIKit.label(stats, 17, UIKit.TEXT, false, HORIZONTAL_ALIGNMENT_CENTER))
	var ch := HBoxContainer.new()
	ch.alignment = BoxContainer.ALIGNMENT_CENTER
	var ci := Control.new(); ci.custom_minimum_size = Vector2(30, 34)
	ci.draw.connect(func(): UIKit.draw_icon(ci, "coin", Vector2(15, 17), 13, UIKit.GOLD))
	ch.add_child(ci)
	ch.add_child(UIKit.label("+%d COINS" % s["coins"], 30, UIKit.GOLD, true))
	v.add_child(ch)
	var hx := HBoxContainer.new()
	hx.alignment = BoxContainer.ALIGNMENT_CENTER
	hx.add_theme_constant_override("separation", 10)
	for id in s["xp"]:
		var col := VBoxContainer.new()
		var tr := TextureRect.new()
		tr.texture = UIKit.portrait(id)
		tr.custom_minimum_size = Vector2(76, 76)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		col.add_child(tr)
		col.add_child(UIKit.label("+%d XP" % s["xp"][id], 14, UIKit.CYAN, true, HORIZONTAL_ALIGNMENT_CENTER))
		if int(s["levels"][id]) > 0:
			col.add_child(UIKit.label("LEVEL UP!", 13, UIKit.GOLD, true, HORIZONTAL_ALIGNMENT_CENTER))
		hx.add_child(col)
	v.add_child(hx)
	if s.has("unlocked"):
		var u: String = s["unlocked"]
		v.add_child(UIKit.label("NEW HERO UNLOCKED: %s — %s" % [HeroData.HEROES[u]["name"], HeroData.HEROES[u]["title"]], 22, HeroData.HEROES[u]["glow"], true, HORIZONTAL_ALIGNMENT_CENTER))
	var bh := HBoxContainer.new()
	bh.alignment = BoxContainer.ALIGNMENT_CENTER
	bh.add_theme_constant_override("separation", 16)
	var b1 := UIKit.button("CONTINUE", 22, UIKit.CYAN, 220, 56)
	b1.pressed.connect(func(): battle.get_parent().return_to_menu())
	bh.add_child(b1)
	var b2 := UIKit.button("RETRY" if not victory else "PLAY AGAIN", 20, UIKit.GOLD, 200, 56)
	b2.pressed.connect(func(): battle.get_parent().restart_battle())
	bh.add_child(b2)
	v.add_child(bh)
	result_layer.modulate.a = 0.0
	create_tween().tween_property(result_layer, "modulate:a", 1.0, 0.5)
