extends CanvasLayer
## All 2D interface: HUD bars, enemy/boss bars, quest panel, toasts, title cards
## and the menu screens (main, settings, pause, character/inventory, victory, defeat).

const PRIVACY_URL := "https://ashis001.github.io/game/privacy_policy.html"
const GOLD := Color(0.95, 0.78, 0.38)
const INK := Color(0.04, 0.05, 0.08, 0.82)
const HP_COL := Color(0.86, 0.18, 0.16)
const ST_COL := Color(0.35, 0.8, 0.35)
const FO_COL := Color(0.35, 0.75, 1.0)

var game: Node
var root: Control
var hud: Control
var draw_layer: Control
var minimap: Control
var touch: Control
var quest_title: Label
var quest_text: Label
var coin_label: Label
var level_label: Label
var toast_box: VBoxContainer
var title_label: Label
var sub_label: Label
var screen: Control
var boss: Node
var serif: SystemFont
var _flash := 0.0
var _hp_ghost := 1.0
var _boss_ghost := 1.0
var _arena_label: Label

func _ready() -> void:
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	serif = SystemFont.new()
	serif.font_names = PackedStringArray(["Cinzel", "Trajan Pro", "Georgia", "Noto Serif", "serif"])
	serif.font_weight = 700
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _make_theme()
	add_child(root)

	hud = Control.new()
	hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hud)

	draw_layer = Control.new()
	draw_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	draw_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	draw_layer.draw.connect(_draw_hud)
	hud.add_child(draw_layer)

	touch = load("res://scripts/touch_ui.gd").new()
	hud.add_child(touch)
	touch.pause_pressed.connect(func(): game.toggle_pause())
	minimap = load("res://scripts/minimap.gd").new()
	minimap.game = game
	minimap.anchor_left = 1.0
	minimap.anchor_right = 1.0
	minimap.offset_left = -196
	minimap.offset_right = -24
	minimap.offset_top = 112
	minimap.offset_bottom = 284
	minimap.tapped.connect(func(): show_map())
	hud.add_child(minimap)

	level_label = _label("1", 22, Color.WHITE, true)
	level_label.position = Vector2(24, 22)
	level_label.size = Vector2(56, 56)
	level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	level_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hud.add_child(level_label)

	var qbox := VBoxContainer.new()
	qbox.position = Vector2(26, 118)
	qbox.add_theme_constant_override("separation", 2)
	hud.add_child(qbox)
	quest_title = _label("", 17, GOLD, true)
	quest_text = _label("", 15, Color(0.92, 0.92, 0.9))
	quest_text.custom_minimum_size.x = 330
	quest_text.autowrap_mode = TextServer.AUTOWRAP_WORD
	qbox.add_child(quest_title)
	qbox.add_child(quest_text)

	coin_label = _label("", 19, Color.WHITE, true)
	coin_label.anchor_left = 1.0
	coin_label.anchor_right = 1.0
	coin_label.offset_left = -430
	coin_label.offset_right = -175
	coin_label.offset_top = 36
	coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hud.add_child(coin_label)

	_arena_label = _label("", 26, GOLD, true)
	_arena_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_arena_label.offset_left = -200
	_arena_label.offset_right = 200
	_arena_label.offset_top = 26
	_arena_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(_arena_label)

	toast_box = VBoxContainer.new()
	toast_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	toast_box.offset_left = -300
	toast_box.offset_right = 300
	toast_box.offset_top = 130
	toast_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(toast_box)

	title_label = _label("", 64, GOLD, true)
	title_label.set_anchors_preset(Control.PRESET_CENTER)
	title_label.offset_left = -600
	title_label.offset_right = 600
	title_label.offset_top = -110
	title_label.offset_bottom = -20
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.modulate.a = 0.0
	root.add_child(title_label)
	sub_label = _label("", 24, Color(0.9, 0.88, 0.85), true)
	sub_label.set_anchors_preset(Control.PRESET_CENTER)
	sub_label.offset_left = -600
	sub_label.offset_right = 600
	sub_label.offset_top = -150
	sub_label.offset_bottom = -112
	sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_label.modulate.a = 0.0
	root.add_child(sub_label)

func _btn_box(bg: Color, border: Color, bottom: int, top: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_left = 2
	sb.border_width_right = 2
	sb.border_width_top = top
	sb.border_width_bottom = bottom
	sb.set_corner_radius_all(6)
	sb.skew = Vector2(0.18, 0)
	sb.content_margin_left = 30
	sb.content_margin_right = 30
	sb.content_margin_top = 10 + (top - 2)
	sb.content_margin_bottom = 10 + (bottom - 2)
	sb.shadow_color = Color(0, 0, 0, 0.45)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 4)
	sb.anti_aliasing = true
	return sb

func _make_theme() -> Theme:
	var th := Theme.new()
	var sb := _btn_box(Color(0.11, 0.09, 0.07, 0.94), Color(0.62, 0.46, 0.2), 6, 2)
	var hov := _btn_box(Color(0.24, 0.17, 0.08, 0.97), GOLD, 6, 2)
	hov.shadow_color = Color(1.0, 0.7, 0.25, 0.35)
	hov.shadow_size = 14
	hov.shadow_offset = Vector2.ZERO
	var pr := _btn_box(Color(0.42, 0.29, 0.1, 0.98), Color(1.0, 0.86, 0.5), 2, 6)
	pr.shadow_size = 3
	var dis := _btn_box(Color(0.07, 0.07, 0.07, 0.7), Color(0.32, 0.32, 0.32, 0.6), 4, 2)
	dis.shadow_size = 0
	var foc := hov.duplicate()
	th.set_stylebox("normal", "Button", sb)
	th.set_stylebox("hover", "Button", hov)
	th.set_stylebox("pressed", "Button", pr)
	th.set_stylebox("hover_pressed", "Button", pr)
	th.set_stylebox("disabled", "Button", dis)
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	var _f := foc
	th.set_color("font_color", "Button", Color(0.98, 0.94, 0.86))
	th.set_color("font_hover_color", "Button", Color(1.0, 0.9, 0.6))
	th.set_color("font_pressed_color", "Button", Color(1, 1, 1))
	th.set_color("font_disabled_color", "Button", Color(0.48, 0.48, 0.48))
	th.set_color("font_outline_color", "Button", Color(0, 0, 0, 0.8))
	th.set_constant("outline_size", "Button", 5)
	th.set_font_size("font_size", "Button", 24)
	th.set_font("font", "Button", serif)
	var panel := StyleBoxFlat.new()
	panel.bg_color = Color(0.045, 0.045, 0.055, 0.95)
	panel.border_color = Color(GOLD, 0.6)
	panel.set_border_width_all(2)
	panel.border_width_top = 4
	panel.set_corner_radius_all(4)
	panel.corner_detail = 2
	panel.content_margin_left = 38
	panel.content_margin_right = 38
	panel.content_margin_top = 28
	panel.content_margin_bottom = 30
	panel.shadow_color = Color(0, 0, 0, 0.6)
	panel.shadow_size = 26
	panel.expand_margin_left = 0
	th.set_stylebox("panel", "PanelContainer", panel)
	var grab := StyleBoxFlat.new()
	grab.bg_color = GOLD
	grab.set_corner_radius_all(4)
	var track := StyleBoxFlat.new()
	track.bg_color = Color(0.15, 0.13, 0.1)
	track.set_corner_radius_all(4)
	track.content_margin_top = 4
	track.content_margin_bottom = 4
	th.set_stylebox("slider", "HSlider", track)
	var knob := Image.create(36, 36, false, Image.FORMAT_RGBA8)
	for y in 36:
		for x in 36:
			var d := Vector2(x - 17.5, y - 17.5).length()
			knob.set_pixel(x, y, Color(1.0, 0.84, 0.45, clamp(17.0 - d, 0.0, 1.0)) if d > 7 else Color(0.25, 0.17, 0.06, clamp(17.0 - d, 0.0, 1.0)))
	var kt := ImageTexture.create_from_image(knob)
	th.set_icon("grabber", "HSlider", kt)
	th.set_icon("grabber_highlight", "HSlider", kt)
	th.set_stylebox("grabber_area", "HSlider", grab)
	th.set_stylebox("grabber_area_highlight", "HSlider", grab)
	return th

func _label(text: String, size: int, color: Color, use_serif := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6 if size < 40 else 12)
	if use_serif:
		l.add_theme_font_override("font", serif)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

# ---------------- per-frame HUD ----------------

func _process(delta: float) -> void:
	if not game or not game.player:
		return
	_flash = max(0.0, _flash - delta * 2.5)
	var p: Node = game.player
	level_label.text = str(p.level)
	coin_label.text = "◆ %d    ♦ %d" % [Shop.coins, Shop.gems]
	var pid := Shop.equipped_power()
	touch.power_id = pid
	touch.power_frac = 0.0 if pid == "" else p.power_cd / max(0.1, Shop.power_cd(pid))
	touch.power_left = p.power_cd
	touch.special_fill = p.focus / 100.0
	touch.potions = p.potions
	touch.weapon_name = p.w["name"]
	touch.lock_active = p.lock_target != null
	touch.interact_label = p.interact_target.prompt if p.interact_target else ""
	_hp_ghost = move_toward(_hp_ghost, p.hp / p.max_hp, delta * (0.35 if _hp_ghost > p.hp / p.max_hp else 5.0))
	if boss and is_instance_valid(boss):
		_boss_ghost = move_toward(_boss_ghost, boss.hp / boss.max_hp, delta * 0.3)
	_arena_label.text = ("WAVE %d" % game.arena_wave) if game.mode == "arena" and game.arena_wave > 0 else ""
	minimap.visible = game.mode == "adventure"
	draw_layer.queue_redraw()

func _bar(pos: Vector2, size: Vector2, frac: float, col: Color, ghost := -1.0) -> void:
	var r := size.y * 0.5
	draw_layer.draw_rect(Rect2(pos - Vector2(2, 2), size + Vector2(4, 4)), Color(0, 0, 0, 0.55))
	draw_layer.draw_rect(Rect2(pos, size), Color(0.12, 0.1, 0.1, 0.85))
	if ghost > frac:
		draw_layer.draw_rect(Rect2(pos, Vector2(size.x * clamp(ghost, 0, 1), size.y)), Color(1, 0.9, 0.7, 0.75))
	draw_layer.draw_rect(Rect2(pos, Vector2(size.x * clamp(frac, 0, 1), size.y)), col)
	draw_layer.draw_rect(Rect2(pos, Vector2(size.x * clamp(frac, 0, 1), size.y * 0.35)), Color(1, 1, 1, 0.18))
	var _unused := r

func _draw_hud() -> void:
	var p: Node = game.player
	if not p or not hud.visible:
		return
	var vs := draw_layer.size
	# level medallion
	var c := Vector2(52, 50)
	draw_layer.draw_circle(c, 31, Color(0, 0, 0, 0.6))
	draw_layer.draw_circle(c, 28, Color(0.14, 0.11, 0.08))
	draw_layer.draw_arc(c, 29, 0, TAU, 40, GOLD, 2.5, true)
	var xp_frac: float = float(game.xp) / float(game.xp_needed())
	draw_layer.draw_arc(c, 33, -PI * 0.5, -PI * 0.5 + TAU * xp_frac, 40, Color(0.75, 0.55, 1.0), 4.0, true)
	# bars
	var bx := 92.0
	_bar(Vector2(bx, 26), Vector2(250 + p.max_hp * 0.4, 18), p.hp / p.max_hp, HP_COL, _hp_ghost)
	_bar(Vector2(bx, 50), Vector2(200 + p.max_stamina * 0.4, 10), p.stamina / p.max_stamina, ST_COL)
	_bar(Vector2(bx, 66), Vector2(220, 8), p.focus / 100.0, FO_COL if p.focus < 100.0 else Color(1.0, 0.9, 0.4))
	var f := ThemeDB.fallback_font
	draw_layer.draw_string(f, Vector2(bx + 6, 41), "%d / %d" % [int(ceil(p.hp)), int(p.max_hp)], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 1, 1, 0.9))
	# weapon tag
	draw_layer.draw_string(serif, Vector2(bx, 96), Shop.weapon_title(p.weapon_id, p.w["name"]) + "  ·  Lv " + str(p.weapon_level(p.weapon_id)), HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(GOLD, 0.95))
	# enemy health bars
	var cam: Camera3D = get_viewport().get_camera_3d()
	for e in game.enemies:
		if not e.alive or e.is_boss:
			continue
		if e.bar_time <= 0.0 and not e.aggro:
			continue
		var wp: Vector3 = e.global_position + Vector3(0, 2.25 * e.scale_factor, 0)
		if cam.is_position_behind(wp):
			continue
		if wp.distance_to(cam.global_position) > 30.0:
			continue
		var sp := cam.unproject_position(wp)
		var w := 70.0 if not e.elite else 96.0
		var col := Color(0.9, 0.25, 0.2) if not e.elite else Color(1.0, 0.55, 0.15)
		_bar(sp - Vector2(w * 0.5, 0), Vector2(w, 7), e.hp / e.max_hp, col)
		if e.elite:
			draw_layer.draw_string(serif, sp + Vector2(-w * 0.5, -6), e.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 0.8, 0.5))
	# objective marker
	var op = game.objective_pos()
	if op != null:
		_draw_objective(cam, op, vs)
	# lock-on reticle
	if p.lock_target and is_instance_valid(p.lock_target):
		var lp: Vector3 = p.lock_target.global_position + Vector3(0, 1.2 * p.lock_target.scale_factor, 0)
		if not cam.is_position_behind(lp):
			var s := cam.unproject_position(lp)
			var t := Time.get_ticks_msec() * 0.003
			for i in 4:
				var a := t + i * PI * 0.5
				draw_layer.draw_arc(s, 20, a, a + 0.9, 8, Color(1, 0.85, 0.4, 0.9), 3.0, true)
	# boss bar
	if boss and is_instance_valid(boss) and boss.alive and boss.state != 9:
		var bw: float = min(540.0, vs.x * 0.42)
		var bp := Vector2(vs.x * 0.4 - bw * 0.5, vs.y - 34)
		draw_layer.draw_string(serif, bp + Vector2(0, -10), boss.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(1, 0.9, 0.75))
		var ph: String = "Phase %d" % boss.phase
		draw_layer.draw_string(serif, bp + Vector2(bw - 80, -10), ph, HORIZONTAL_ALIGNMENT_RIGHT, 80, 16, Color(1, 0.6, 0.4))
		_bar(bp, Vector2(bw, 16), boss.hp / boss.max_hp, Color(0.75, 0.1, 0.12), _boss_ghost)
		for m in [0.66, 0.33]:
			draw_layer.draw_line(bp + Vector2(bw * m, -2), bp + Vector2(bw * m, 18), Color(0, 0, 0, 0.8), 2.0)
	# blood: a red vignette that flashes on hits, throbs with a heartbeat when health is low,
	# and floods the screen when the hero falls
	_update_blood(p)

func _draw_objective(cam: Camera3D, wp: Vector3, vs: Vector2) -> void:
	var d: float = wp.distance_to(game.player.global_position)
	if d < 4.0:
		return
	var behind := cam.is_position_behind(wp)
	var sp := cam.unproject_position(wp)
	var margin := 60.0
	var on_screen := not behind and Rect2(Vector2(margin, margin), vs - Vector2(margin, margin) * 2).has_point(sp)
	var col := Color(1.0, 0.82, 0.4, 0.95)
	var t := Time.get_ticks_msec() * 0.004
	if on_screen:
		var bob := sin(t) * 4.0
		var c := sp + Vector2(0, bob)
		var pts := PackedVector2Array([c + Vector2(0, -13), c + Vector2(10, 0), c + Vector2(0, 13), c + Vector2(-10, 0)])
		draw_layer.draw_colored_polygon(pts, Color(0, 0, 0, 0.5))
		var inner := PackedVector2Array([c + Vector2(0, -9), c + Vector2(7, 0), c + Vector2(0, 9), c + Vector2(-7, 0)])
		draw_layer.draw_colored_polygon(inner, col)
		draw_layer.draw_string(serif, c + Vector2(-40, 32), "%d m" % int(d), HORIZONTAL_ALIGNMENT_CENTER, 80, 15, Color(1, 1, 1, 0.9))
	else:
		var center := vs * 0.5
		var dir := (sp - center)
		if behind:
			dir = -dir
		if dir.length() < 1.0:
			dir = Vector2(0, 1)
		dir = dir.normalized()
		var r := Vector2(vs.x * 0.5 - margin, vs.y * 0.5 - margin)
		var k: float = min(r.x / max(abs(dir.x), 0.001), r.y / max(abs(dir.y), 0.001))
		var p := center + dir * k
		var a := dir.angle()
		var tip := p + dir * 14.0
		var l := p + Vector2.from_angle(a + 2.4) * 12.0
		var rr := p + Vector2.from_angle(a - 2.4) * 12.0
		draw_layer.draw_colored_polygon(PackedVector2Array([tip, l, rr]), col)
		draw_layer.draw_string(serif, p - dir * 22.0 + Vector2(-40, 5), "%d m" % int(d), HORIZONTAL_ALIGNMENT_CENTER, 80, 14, Color(1, 1, 1, 0.85))

func flash() -> void:
	_flash = 1.0

func set_quest(title: String, text: String) -> void:
	quest_title.text = title
	quest_text.text = text
	quest_title.modulate = Color(1, 1, 1, 0)
	var tw := quest_title.create_tween()
	tw.tween_property(quest_title, "modulate:a", 1.0, 0.4)

func toast(text: String, color := Color.WHITE) -> void:
	var l := _label(text, 22, color, true)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_box.add_child(l)
	while toast_box.get_child_count() > 4:
		toast_box.get_child(0).free()
	var tw := l.create_tween()
	l.modulate.a = 0.0
	tw.tween_property(l, "modulate:a", 1.0, 0.2)
	tw.tween_interval(2.2)
	tw.tween_property(l, "modulate:a", 0.0, 0.5)
	tw.tween_callback(l.queue_free)

## Big storybook title: a small spaced kicker ("L A N D  1") above a chunky gold name with
## a thick toasted outline that slams in and settles, then both fade.
func title_card(title: String, sub: String, hold := 2.4) -> void:
	title_label.text = title
	title_label.add_theme_color_override("font_outline_color", Color(0.24, 0.12, 0.04))
	title_label.add_theme_constant_override("outline_size", 18)
	title_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	title_label.add_theme_constant_override("shadow_offset_y", 6)
	title_label.add_theme_font_size_override("font_size", 70)
	var spaced := ""
	for ch in sub.to_upper():
		spaced += ch + " "
	sub_label.text = ("✦   " + spaced.strip_edges() + "   ✦") if sub != "" else ""
	sub_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.78))
	sub_label.add_theme_color_override("font_outline_color", Color(0.24, 0.12, 0.04))
	sub_label.add_theme_constant_override("outline_size", 8)
	title_label.pivot_offset = title_label.size * 0.5
	title_label.scale = Vector2.ONE * 1.35
	clear_title(true)
	var tt: Tween = title_label.create_tween()
	_title_tw = [tt]
	tt.tween_property(title_label, "modulate:a", 1.0, 0.18)
	tt.parallel().tween_property(title_label, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tt.tween_interval(hold)
	tt.tween_property(title_label, "modulate:a", 0.0, 0.7)
	var ts: Tween = sub_label.create_tween()
	_title_tw.append(ts)
	ts.tween_interval(0.15)
	ts.tween_property(sub_label, "modulate:a", 1.0, 0.4)
	ts.tween_interval(hold - 0.15)
	ts.tween_property(sub_label, "modulate:a", 0.0, 0.7)

var _title_tw: Array = []
## Take the land/weapon title off screen (a finisher or cutscene is starting).
func clear_title(instant := false) -> void:
	for t in _title_tw:
		if t and (t as Tween).is_valid():
			(t as Tween).kill()
	_title_tw.clear()
	if instant:
		return
	for l in [title_label, sub_label]:
		if l.modulate.a > 0.0:
			l.create_tween().tween_property(l, "modulate:a", 0.0, 0.15)

var _bars: Array = []
var _subtitle: Label
## Cinematic letterbox: black bars slide in from the top and bottom (or back out).
func letterbox(on: bool) -> void:
	if _bars.is_empty():
		for top in [true, false]:
			var r := ColorRect.new()
			r.color = Color(0, 0, 0, 1)
			r.mouse_filter = Control.MOUSE_FILTER_IGNORE
			r.anchor_left = 0.0
			r.anchor_right = 1.0
			r.anchor_top = 0.0 if top else 1.0
			r.anchor_bottom = 0.0 if top else 1.0
			r.offset_top = -90.0 if top else 0.0
			r.offset_bottom = 0.0 if top else 90.0
			root.add_child(r)
			_bars.append(r)
	for i in 2:
		var r: ColorRect = _bars[i]
		var tw := r.create_tween()
		var h := 78.0 if on else 0.0
		if i == 0:
			tw.tween_property(r, "offset_bottom", h, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tw.parallel().tween_property(r, "offset_top", h - 90.0, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		else:
			tw.tween_property(r, "offset_top", -h, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tw.parallel().tween_property(r, "offset_bottom", 90.0 - h, 0.45).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

## Spoken line at the bottom of the screen: "SPEAKER" in gold, the words in white.
func subtitle(speaker: String, text: String, hold := 3.0) -> void:
	if _subtitle == null:
		_subtitle = Label.new()
		_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_subtitle.anchor_left = 0.12
		_subtitle.anchor_right = 0.88
		_subtitle.anchor_top = 1.0
		_subtitle.anchor_bottom = 1.0
		_subtitle.offset_top = -190.0
		_subtitle.offset_bottom = -96.0
		_subtitle.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		_subtitle.add_theme_font_size_override("font_size", 30)
		_subtitle.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		_subtitle.add_theme_constant_override("outline_size", 10)
		_subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(_subtitle)
	_subtitle.text = speaker.to_upper() + "\n" + text
	_subtitle.modulate = Color(1, 1, 1, 0)
	var tw := _subtitle.create_tween()
	tw.tween_property(_subtitle, "modulate:a", 1.0, 0.25)
	tw.tween_interval(hold)
	tw.tween_property(_subtitle, "modulate:a", 0.0, 0.4)

var _titan_bar: ProgressBar
## Time left on a transformation power (hidden at 0).
func titan_bar(frac: float) -> void:
	if _titan_bar == null:
		_titan_bar = ProgressBar.new()
		_titan_bar.show_percentage = false
		_titan_bar.anchor_left = 0.5
		_titan_bar.anchor_right = 0.5
		_titan_bar.anchor_top = 1.0
		_titan_bar.anchor_bottom = 1.0
		_titan_bar.offset_left = -170.0
		_titan_bar.offset_right = 170.0
		_titan_bar.offset_top = -150.0
		_titan_bar.offset_bottom = -136.0
		_titan_bar.max_value = 1.0
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color(0.08, 0.06, 0.12, 0.7)
		bg.set_corner_radius_all(7)
		bg.border_color = Color(1.0, 0.85, 0.4)
		bg.set_border_width_all(2)
		var fg := StyleBoxFlat.new()
		fg.bg_color = Color(1.0, 0.82, 0.35)
		fg.set_corner_radius_all(7)
		_titan_bar.add_theme_stylebox_override("background", bg)
		_titan_bar.add_theme_stylebox_override("fill", fg)
		_titan_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hud.add_child(_titan_bar)
	_titan_bar.visible = frac > 0.0
	_titan_bar.value = frac

# ---------------- screens ----------------

func close_screen() -> void:
	if screen:
		screen.queue_free()
		screen = null

func _screen(dim := 0.55) -> Control:
	close_screen()
	hud.visible = false
	Controls.clear()
	var s := Control.new()
	s.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.01, 0.01, 0.02, dim)
	s.add_child(bg)
	root.add_child(s)
	screen = s
	s.modulate.a = 0.0
	var tw := s.create_tween()
	tw.tween_property(s, "modulate:a", 1.0, 0.16)
	_focus_first.call_deferred(s)
	return s

func _focus_first(s: Control) -> void:
	if not is_instance_valid(s):
		return
	for n in s.find_children("*", "Button", true, false):
		if not n.disabled:
			n.grab_focus()
			return

func _center_panel(s: Control, min_w := 460.0) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.add_child(center)
	var pc := PanelContainer.new()
	pc.custom_minimum_size.x = min_w
	center.add_child(pc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	pc.add_child(v)
	return v

func _btn(parent: Control, text: String, cb: Callable, disabled := false) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 60)
	b.disabled = disabled
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(func():
		Sfx.play("ui")
		_squash(b)
		if Input.has_method("vibrate_handheld") and OS.has_feature("mobile"):
			Input.vibrate_handheld(18)
		cb.call())
	_juice(b)
	parent.add_child(b)
	# staggered slide-in
	var idx := parent.get_child_count()
	b.modulate.a = 0.0
	var tw := b.create_tween()
	tw.tween_interval(0.04 * idx)
	tw.tween_property(b, "modulate:a", 1.0, 0.18)
	return b

## Hover/focus grow and pivot handling for any button.
func _juice(b: Button) -> void:
	b.resized.connect(func(): b.pivot_offset = b.size * 0.5)
	var grow := func(on: bool):
		if b.disabled:
			return
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2.ONE * (1.04 if on else 1.0), 0.09).set_trans(Tween.TRANS_QUAD)
	b.mouse_entered.connect(grow.bind(true))
	b.mouse_exited.connect(grow.bind(false))
	b.focus_entered.connect(grow.bind(true))
	b.focus_exited.connect(grow.bind(false))
	b.button_down.connect(func():
		var tw := b.create_tween()
		tw.tween_property(b, "scale", Vector2.ONE * 0.95, 0.05))

func _squash(b: Button) -> void:
	var tw := b.create_tween()
	tw.tween_property(b, "scale", Vector2.ONE * 1.06, 0.07).set_trans(Tween.TRANS_BACK)
	tw.tween_property(b, "scale", Vector2.ONE, 0.1)

func show_main_menu() -> void:
	hud.visible = false
	var s := _screen(0.0)
	var grad := TextureRect.new()
	grad.set_anchors_preset(Control.PRESET_FULL_RECT)
	var gt := GradientTexture2D.new()
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0.85))
	g.set_color(1, Color(0, 0, 0, 0.0))
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(0.75, 0)
	grad.texture = gt
	grad.stretch_mode = TextureRect.STRETCH_SCALE
	grad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	s.add_child(grad)
	var v := VBoxContainer.new()
	v.position = Vector2(80, 70)
	v.add_theme_constant_override("separation", 14)
	s.add_child(v)
	var t := _label("REALM OF SHADOWS", 62, GOLD, true)
	v.add_child(t)
	var lvl := int(Save.get_value("campaign_level", 1))
	var biome: Dictionary = Terrain.BIOMES[(lvl - 1) % Terrain.BIOMES.size()]
	v.add_child(_label("Level %d  ·  %s" % [lvl, biome["name"]], 26, Color(0.85, 0.85, 0.8), true))
	var sp := Control.new()
	sp.custom_minimum_size.y = 26
	v.add_child(sp)
	var has_save: bool = lvl > 1 or int(Save.get_value("level", 1)) > 1 or (Save.get_value("chests", []) as Array).size() > 0
	var bw := VBoxContainer.new()
	bw.custom_minimum_size.x = 360
	bw.add_theme_constant_override("separation", 12)
	v.add_child(bw)
	var play := _btn(bw, ("▶  Continue  —  Level %d" % lvl) if has_save else "▶  Begin Adventure", func(): game.start_mode("adventure"))
	play.custom_minimum_size.y = 72
	play.add_theme_font_size_override("font_size", 28)
	var best := int(Save.get_value("arena_best", 0))
	_btn(bw, "Arena Trials" + ("   (best: wave %d)" % best if best > 0 else ""), func(): game.start_mode("arena"))
	var shop_b := _btn(bw, "Shop", func(): show_shop("Weapons", "menu"))
	shop_b.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
	var rc := Missions.ready_count()
	var mis_b := _btn(bw, "Daily Missions" + ("   ● %d ready" % rc if rc > 0 else "   (%d/3 done)" % _missions_done()), func(): show_missions("menu"))
	mis_b.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6) if rc > 0 else Color(0.95, 0.9, 0.8))
	_btn(bw, "Settings", func(): show_settings(true))
	var stars := 0
	for i in range(1, lvl + 1):
		stars += int(Save.get_value("stars_L%d" % i, 0))
	var wallet := _label("◆ %d     ♦ %d" % [Shop.coins, Shop.gems], 22, Color(1.0, 0.88, 0.5), true)
	v.add_child(wallet)
	var story := _btn(s, "Story", func():
		load("res://scripts/story.gd").replay = true
		Fx.reset_time()
		get_tree().change_scene_to_file("res://scenes/Story.tscn"))
	story.anchor_left = 1.0
	story.anchor_right = 1.0
	story.offset_left = -190.0
	story.offset_right = -40.0
	story.offset_top = 28.0
	story.offset_bottom = 88.0
	# a brand new player meets the game first; the daily gift waits until they have played
	if has_save and Shop.daily_available() and OS.get_environment("RS_SMOKE") == "":
		show_daily.call_deferred()
	var foot := _label("Warden Lv %d   ·   ★ %d   ·   %s" % [int(Save.get_value("level", 1)), stars, "Varkhul defeated ✓" if Save.get_value("boss_defeated", false) else "Varkhul waits every third land"], 17, Color(0.8, 0.78, 0.72), true)
	v.add_child(foot)

var _settings_tab := "Graphics"

func show_settings(from_menu := false) -> void:
	var s := _screen(0.82)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 46 if side in ["left", "right"] else 24)
	s.add_child(margin)
	var pc := PanelContainer.new()
	margin.add_child(pc)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 14)
	pc.add_child(outer)
	# header
	var top := HBoxContainer.new()
	outer.add_child(top)
	var head := _label("SETTINGS", 34, GOLD, true)
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(head)
	var back := Button.new()
	back.text = "✕  Close"
	back.custom_minimum_size = Vector2(170, 52)
	back.add_theme_font_size_override("font_size", 20)
	_juice(back)
	back.pressed.connect(func():
		Sfx.play("ui")
		if from_menu:
			show_main_menu()
		else:
			show_pause())
	top.add_child(back)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 26)
	outer.add_child(body)
	# tabs
	var tabs := VBoxContainer.new()
	tabs.custom_minimum_size.x = 210
	tabs.add_theme_constant_override("separation", 10)
	body.add_child(tabs)
	for t in ["Graphics", "Controls", "Sound", "Game"]:
		var tb := Button.new()
		tb.text = t
		tb.toggle_mode = true
		tb.button_pressed = t == _settings_tab
		tb.custom_minimum_size.y = 58
		tb.add_theme_font_size_override("font_size", 22)
		_juice(tb)
		tb.pressed.connect(func():
			Sfx.play("ui")
			_settings_tab = t
			show_settings(from_menu))
		tabs.add_child(tb)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", 16)
	pad.add_theme_constant_override("margin_left", 6)
	scroll.add_child(pad)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 16)
	pad.add_child(v)
	match _settings_tab:
		"Graphics":
			_row_options(v, "Graphics", Settings.PRESETS, Settings.preset_index(), func(i):
				Settings.set_preset(i)
				show_settings(from_menu))
			v.add_child(_note("Lite = for older/budget phones · Smooth = best frame rate · HD = best looks. Scenery detail updates on the next level."))
			var fi := Settings.FPS_OPTIONS.find(int(Settings.get_opt("fps")))
			_row_options(v, "Frame rate", ["30", "45", "60", "90"], max(fi, 0), func(i): Settings.set_opt("fps", Settings.FPS_OPTIONS[i]))
			_row_slider(v, "Resolution", 0.5, 1.0, 0.05, float(Settings.get_opt("render_scale")), "%d%%", 100.0, func(x): Settings.set_opt("render_scale", x))
			_row_options(v, "Shadows", ["Off", "On"], int(bool(Settings.get_opt("shadows"))), func(i): Settings.set_opt("shadows", i == 1))
			_row_options(v, "Screen effects", ["Off", "On"], int(bool(Settings.get_opt("effects"))), func(i): Settings.set_opt("effects", i == 1))
			_row_options(v, "Auto resolution", ["Off", "On"], int(bool(Settings.get_opt("auto_res"))), func(i): Settings.set_opt("auto_res", i == 1))
			v.add_child(_note("Auto resolution lowers sharpness for a moment when the frame rate drops, so fights never stutter. Still laggy? Pick Lite."))
		"Controls":
			_row_slider(v, "Camera sensitivity", 0.2, 2.0, 0.05, float(Settings.get_opt("sensitivity")), "%d%%", 100.0, func(x): Settings.set_opt("sensitivity", x))
			_row_slider(v, "Movement speed", 0.6, 1.0, 0.05, float(Settings.get_opt("move_speed")), "%d%%", 100.0, func(x): Settings.set_opt("move_speed", x))
			_row_options(v, "Camera auto-follow", ["Off", "On"], int(bool(Settings.get_opt("auto_camera"))), func(i): Settings.set_opt("auto_camera", i == 1))
			_row_options(v, "Joystick", ["Floating", "Fixed"], 1 if Settings.get_opt("joystick") == "fixed" else 0, func(i): Settings.set_opt("joystick", "fixed" if i == 1 else "floating"))
			_row_slider(v, "Button size", 0.8, 1.3, 0.05, float(Settings.get_opt("button_scale")), "%d%%", 100.0, func(x): Settings.set_opt("button_scale", x))
			_row_slider(v, "Button opacity", 0.4, 1.0, 0.05, float(Settings.get_opt("button_opacity")), "%d%%", 100.0, func(x): Settings.set_opt("button_opacity", x))
			var rd := _btn(v, "Reset controls to default", func():
				for k in ["sensitivity", "move_speed", "auto_camera", "joystick", "button_scale", "button_opacity"]:
					Save.set_value("opt_" + k, Settings.defaults()[k])
				Settings.apply()
				show_settings(from_menu))
			rd.add_theme_font_size_override("font_size", 19)
		"Sound":
			_row_options(v, "Sound", ["Off", "On"], int(not Sfx.muted), func(i):
				Sfx.muted = i == 0
				Save.set_value("muted", Sfx.muted))
			_row_slider(v, "Music", 0.0, 1.0, 0.05, Music.volume, "%d%%", 100.0, func(x): Music.set_volumes(x, Music.sfx_volume))
			_row_slider(v, "Effects", 0.0, 1.0, 0.05, Music.sfx_volume, "%d%%", 100.0, func(x): Music.set_volumes(Music.volume, x))
		"Game":
			v.add_child(_label("Privacy", 22, GOLD, true))
			v.add_child(_note("This game does not collect or share your data."))
			_btn(v, "Privacy Policy", func(): OS.shell_open(PRIVACY_URL))
			v.add_child(_label("Progress", 22, GOLD, true))
			v.add_child(_note("Campaign level %d · Warden level %d" % [int(Save.get_value("campaign_level", 1)), int(Save.get_value("level", 1))]))
			var rb := _btn(v, "Reset Progress", func(): pass)
			rb.pressed.connect(func():
				if rb.text == "Reset Progress":
					rb.text = "Tap again to erase all progress"
				else:
					Save.reset()
					game.return_to_menu())

func _note(text: String) -> Label:
	var l := _label(text, 15, Color(0.75, 0.74, 0.7))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	l.custom_minimum_size.x = 300
	return l

## A labelled row of segmented choices; the selected one is lit.
func _row_options(parent: Control, title: String, options: Array, current: int, cb: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	var l := _label(title, 20, Color(0.95, 0.93, 0.88), true)
	l.custom_minimum_size.x = 230
	row.add_child(l)
	var group := ButtonGroup.new()
	for i in options.size():
		var b := Button.new()
		b.text = str(options[i])
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = i == current
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(96, 54)
		b.add_theme_font_size_override("font_size", 19)
		_juice(b)
		b.pressed.connect(func():
			Sfx.play("ui")
			if OS.has_feature("mobile"):
				Input.vibrate_handheld(12)
			cb.call(i))
		row.add_child(b)

## A labelled slider with a live value readout.
func _row_slider(parent: Control, title: String, lo: float, hi: float, step: float, value: float, fmt: String, mult: float, cb: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	parent.add_child(row)
	var l := _label(title, 20, Color(0.95, 0.93, 0.88), true)
	l.custom_minimum_size.x = 230
	row.add_child(l)
	var minus := Button.new()
	minus.text = "−"
	minus.custom_minimum_size = Vector2(54, 50)
	row.add_child(minus)
	var sl := HSlider.new()
	sl.min_value = lo
	sl.max_value = hi
	sl.step = step
	sl.value = value
	sl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sl.custom_minimum_size = Vector2(180, 44)
	row.add_child(sl)
	var plus := Button.new()
	plus.text = "+"
	plus.custom_minimum_size = Vector2(54, 50)
	row.add_child(plus)
	var val := _label(fmt % int(round(value * mult)), 20, GOLD, true)
	val.custom_minimum_size.x = 70
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(val)
	sl.value_changed.connect(func(x: float):
		val.text = fmt % int(round(x * mult))
		cb.call(x))
	minus.pressed.connect(func():
		Sfx.play("ui")
		sl.value -= step)
	plus.pressed.connect(func():
		Sfx.play("ui")
		sl.value += step)

func show_pause() -> void:
	var s := _screen(0.6)
	var v := _center_panel(s, 440)
	var head := _label("Paused", 38, GOLD, true)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	_btn(v, "Resume", func(): game.toggle_pause())
	if game.mode == "adventure":
		_btn(v, "Map", func(): show_map("pause"))
	_btn(v, "Missions" + ("  (%d ready!)" % Missions.ready_count() if Missions.ready_count() > 0 else ""), func(): show_missions("pause"))
	_btn(v, "Shop", func(): show_shop("Upgrades", "pause"))
	_btn(v, "Character & Inventory", func(): show_inventory())
	_btn(v, "Settings", func(): show_settings(false))
	_btn(v, "Return to Menu", func(): game.return_to_menu())

func show_inventory(at_waystone := false) -> void:
	var s := _screen(0.75)
	var p: Node = game.player
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40 if side in ["left", "right"] else 26)
	s.add_child(margin)
	var pc := PanelContainer.new()
	margin.add_child(pc)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	pc.add_child(outer)
	var top := HBoxContainer.new()
	outer.add_child(top)
	var head := _label("Waystone — Forge & Rest" if at_waystone else "Warden  ·  Level %d" % Terrain.level, 30, GOLD, true)
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(head)
	top.add_child(_label("◆ %d coins    ♦ %d gems    ♥ %d potions" % [Shop.coins, Shop.gems, p.potions], 19, Color.WHITE, true))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(scroll)
	var cols := HBoxContainer.new()
	cols.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 26)
	scroll.add_child(cols)

	# --- weapons
	var wcol := VBoxContainer.new()
	wcol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wcol.add_theme_constant_override("separation", 8)
	cols.add_child(wcol)
	wcol.add_child(_label("Weapons", 22, GOLD, true))
	for id in ["sword", "greatsword", "staff", "dual"]:
		var wd: Dictionary = p.WEAPONS[id]
		var owned: bool = game.owned_weapons().has(id)
		var lvl: int = p.weapon_level(id)
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 2)
		wcol.add_child(row)
		var name_text: String = ("%s  ·  Lv %d" % [wd["name"], lvl]) if owned else "??? — undiscovered"
		row.add_child(_label(name_text, 18, Color.WHITE if owned else Color(0.55, 0.55, 0.55), true))
		if owned:
			row.add_child(_label("%s · Art: %s — %s" % [wd["kind"], wd["art"], wd["art_desc"]], 13, Color(0.8, 0.8, 0.78)))
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 8)
			row.add_child(h)
			var eq := Button.new()
			eq.text = "Equipped" if p.weapon_id == id else "Equip"
			eq.disabled = p.weapon_id == id
			eq.add_theme_font_size_override("font_size", 17)
			eq.pressed.connect(func():
				p.equip(id)
				Sfx.play("ui")
				show_inventory(at_waystone))
			h.add_child(eq)
			var up := Button.new()
			up.add_theme_font_size_override("font_size", 17)
			up.text = "Upgrade in Shop"
			up.pressed.connect(func(): show_shop("Weapons", "pause"))
			h.add_child(up)

	# --- character
	var ccol := VBoxContainer.new()
	ccol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ccol.add_theme_constant_override("separation", 6)
	cols.add_child(ccol)
	ccol.add_child(_label("Character", 22, GOLD, true))
	ccol.add_child(_label("Level %d   (%d / %d XP)" % [p.level, game.xp, game.xp_needed()], 17, Color.WHITE, true))
	ccol.add_child(_label("Health %d   ·   Stamina %d" % [p.max_hp, p.max_stamina], 15, Color(0.9, 0.9, 0.88)))
	ccol.add_child(_label("Damage ×%.2f" % p.damage_mult(), 15, Color(0.9, 0.9, 0.88)))
	ccol.add_child(_label("Abilities", 20, GOLD, true))
	var abilities := [
		["Perfect Parry", "Block just as a blow lands to stagger the attacker.", 1],
		["Iron Skin", "Take 12% less damage.", 3],
		["Second Wind", "Once per life, survive a lethal blow.", 4],
		["Battle Fury", "Build Focus 50% faster.", 5],
	]
	for a in abilities:
		var unlocked: bool = p.level >= a[2]
		ccol.add_child(_label(("✓ " if unlocked else "🔒 Lv%d  " % a[2]) + a[0], 16, Color(0.6, 1.0, 0.6) if unlocked else Color(0.6, 0.6, 0.6), true))
		ccol.add_child(_label("    " + a[1], 13, Color(0.78, 0.78, 0.76)))
	ccol.add_child(_label("Appearance", 20, GOLD, true))
	var skins := HBoxContainer.new()
	skins.add_theme_constant_override("separation", 6)
	ccol.add_child(skins)
	var cur_skin := str(Save.get_value("skin", "steel"))
	var unlocked_skins: Array = game.unlocked_skins()
	for sk in [["steel", "Steel"], ["shadow", "Shadow"], ["gold", "Royal Gold"]]:
		var b := Button.new()
		var ok: bool = unlocked_skins.has(sk[0])
		b.text = sk[1] if ok else "🔒 " + sk[1]
		b.disabled = not ok or cur_skin == sk[0]
		b.add_theme_font_size_override("font_size", 16)
		b.pressed.connect(func():
			Save.set_value("skin", sk[0])
			p.apply_cosmetic(sk[0], bool(Save.get_value("helmet", true)))
			show_inventory(at_waystone))
		skins.add_child(b)
	var helm := Button.new()
	helm.text = "Helmet: " + ("On" if Save.get_value("helmet", true) else "Off")
	helm.add_theme_font_size_override("font_size", 16)
	helm.pressed.connect(func():
		var on: bool = not Save.get_value("helmet", true)
		Save.set_value("helmet", on)
		p.apply_cosmetic(str(Save.get_value("skin", "steel")), on)
		show_inventory(at_waystone))
	skins.add_child(helm)
	ccol.add_child(_label("Armor looks are in the Shop (Gems tab) · Royal Gold: also by defeating Varkhul", 12, Color(0.7, 0.7, 0.68)))

	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_END
	bottom.add_theme_constant_override("separation", 12)
	outer.add_child(bottom)
	if at_waystone:
		var buy := Button.new()
		buy.text = "Buy Potion (%d◆)" % Shop.potion_price()
		buy.disabled = not Shop.can_afford(Shop.potion_price()) or p.potions >= p.potion_cap()
		buy.pressed.connect(func():
			game.buy_potion()
			show_inventory(true))
		bottom.add_child(buy)
	var back := Button.new()
	back.text = "Close" if at_waystone else "Back"
	back.custom_minimum_size.x = 160
	back.pressed.connect(func():
		Sfx.play("ui")
		if at_waystone:
			game.close_waystone()
		else:
			show_pause())
	bottom.add_child(back)

func show_victory(lines: Array) -> void:
	hud.visible = false
	var s := _screen(0.55)
	var v := _center_panel(s, 560)
	var head := _label("VICTORY", 58, GOLD, true)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	var sub := _label("The Hollow King has fallen. Light returns to the forest.", 18, Color(0.9, 0.88, 0.84), true)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	for l in lines:
		var ll := _label("• " + l, 18, Color(1.0, 0.92, 0.7), true)
		v.add_child(ll)
	_btn(v, "Continue Exploring", func(): game.resume_after_victory())
	_btn(v, "Main Menu", func(): game.return_to_menu())

## Chunky rounded toon box (warm wood-brown with a gold rim and a thick bottom lip).
func _toon_box(bg: Color, rim: Color, radius := 26, lip := 8) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = rim
	sb.set_border_width_all(4)
	sb.border_width_bottom = lip
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	sb.shadow_color = Color(0, 0, 0, 0.35)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 6)
	sb.anti_aliasing = true
	return sb

func _toon_button(parent: Control, text: String, cb: Callable, main := false) -> Button:
	var b := _btn(parent, text, cb)
	var face := Color(1.0, 0.74, 0.2) if main else Color(0.36, 0.22, 0.12)
	var rim := Color(0.42, 0.2, 0.05) if main else Color(0.82, 0.62, 0.3)
	var n := _toon_box(face, rim, 30, 10)
	var h := _toon_box(face.lightened(0.15), rim, 30, 10)
	var pr := _toon_box(face.darkened(0.1), rim, 30, 4)
	for k in [["normal", n], ["hover", h], ["focus", h], ["pressed", pr]]:
		b.add_theme_stylebox_override(k[0], k[1])
	var fc := Color(0.3, 0.13, 0.03) if main else Color(1.0, 0.92, 0.75)
	for k in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		b.add_theme_color_override(k, fc)
	b.add_theme_color_override("font_outline_color", Color(1, 0.95, 0.8, 0.0) if main else Color(0, 0, 0, 0.6))
	b.add_theme_font_size_override("font_size", 32 if main else 20)
	b.custom_minimum_size = Vector2(360 if main else 240, 78 if main else 52)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	return b

## Land cleared: the world stays in view; the land's name in storybook gold, three of the
## game's own chunky stars pop in with bursts, a row of chips, and a big candy button.
func show_level_complete(st: Dictionary, stars: int, bonus: int) -> void:
	hud.visible = false
	var s := _screen(0.28)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.add_child(center)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(v)
	var kick := _label("✦   L A N D   %d   C L E A R E D   ✦" % Terrain.level, 22, Color(1.0, 0.93, 0.78), true)
	kick.add_theme_color_override("font_outline_color", Color(0.24, 0.12, 0.04))
	kick.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(kick)
	var head := _label(Terrain.biome["name"].to_upper(), 76, GOLD, true)
	head.add_theme_color_override("font_outline_color", Color(0.24, 0.12, 0.04))
	head.add_theme_constant_override("outline_size", 20)
	head.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	head.add_theme_constant_override("shadow_offset_y", 7)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	# stars: the middle one bigger and raised, like a crown
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	row.custom_minimum_size.y = 170
	v.add_child(row)
	var tex := Fx.kstar_texture()
	for i in 3:
		var big := i == 1
		var sz := 168.0 if big else 128.0
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(sz, 170)
		row.add_child(holder)
		var st_r := TextureRect.new()
		st_r.texture = tex
		st_r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		st_r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		st_r.size = Vector2(sz, sz)
		st_r.position = Vector2(0, 0 if big else 30)
		st_r.pivot_offset = Vector2(sz, sz) * 0.5
		var earned := i < stars
		st_r.modulate = Color(1.25, 0.95, 0.3) if earned else Color(0.22, 0.2, 0.26, 0.9)
		st_r.scale = Vector2.ZERO
		st_r.rotation = -1.2
		holder.add_child(st_r)
		var tw := st_r.create_tween()
		tw.tween_interval(0.4 + i * 0.32)
		tw.tween_property(st_r, "scale", Vector2.ONE * 1.3, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(st_r, "rotation", 0.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(st_r, "scale", Vector2.ONE, 0.12)
		if earned:
			tw.tween_callback(func():
				Sfx.play("coin")
				_star_burst(holder, st_r.position + Vector2(sz, sz) * 0.5, tex)
				var bob := st_r.create_tween().set_loops()
				bob.tween_property(st_r, "scale", Vector2.ONE * 1.06, 0.7).set_trans(Tween.TRANS_SINE)
				bob.tween_property(st_r, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE))
	# chips: time, chests, foes, reward
	var t := int(st["time"])
	var chips := HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("separation", 14)
	v.add_child(chips)
	for c in [["map", "%d:%02d" % [t / 60, t % 60]], ["chest", "%d/%d" % [st["chests"], st["chests_total"]]], ["might", str(st["kills"])], ["coins", "+%d" % bonus]]:
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", _toon_box(Color(0.3, 0.18, 0.09, 0.92), Color(0.85, 0.64, 0.3), 24, 6))
		chips.add_child(pc)
		var hb := HBoxContainer.new()
		hb.add_theme_constant_override("separation", 8)
		pc.add_child(hb)
		hb.add_child(Icons.make(c[0], 36))
		var lv := _label(c[1], 24, Color(1.0, 0.94, 0.8), true)
		lv.add_theme_color_override("font_outline_color", Color(0.2, 0.1, 0.03))
		hb.add_child(lv)
		pc.modulate.a = 0.0
		var tc := pc.create_tween()
		tc.tween_interval(1.5 + chips.get_child_count() * 0.08)
		tc.tween_property(pc, "modulate:a", 1.0, 0.25)
	var gap := Control.new()
	gap.custom_minimum_size.y = 8
	v.add_child(gap)
	if Monetize.can_show("double_reward"):
		var ad := _toon_button(v, "▶  Double reward  +%d" % bonus, func(): pass)
		ad.pressed.connect(func():
			Monetize.show_rewarded("double_reward", func(ok: bool):
				if ok:
					Shop.coins += bonus
					ad.text = "✓  +%d added" % bonus
					ad.disabled = true))
	_toon_button(v, "NEXT LAND  ▶", func(): game.next_level(), true)
	_toon_button(v, "Main Menu", func():
		Save.set_value("campaign_level", Terrain.level + 1)
		Save.set_value("chests", [])
		game.return_to_menu())

## Little stars fly out of a big one as it lands.
func _star_burst(parent: Control, at: Vector2, tex: Texture2D) -> void:
	for k in 9:
		var sp := TextureRect.new()
		sp.texture = tex
		sp.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		var z := randf_range(18.0, 34.0)
		sp.size = Vector2(z, z)
		sp.pivot_offset = sp.size * 0.5
		sp.position = at - sp.size * 0.5
		sp.modulate = [Color(1.3, 1.0, 0.3), Color(1.2, 0.6, 0.9), Color(0.5, 1.0, 1.3)][k % 3]
		sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(sp)
		var ang := TAU * k / 9.0 + randf() * 0.4
		var tw := sp.create_tween()
		tw.tween_property(sp, "position", sp.position + Vector2(cos(ang), sin(ang)) * randf_range(90, 150), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(sp, "rotation", randf_range(-4, 4), 0.55)
		tw.parallel().tween_property(sp, "scale", Vector2.ZERO, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(sp.queue_free)

## Fallen: the world stays visible under the blood-red flood; a cracked storybook title,
## and candy buttons in the same style as the land-cleared screen.
func show_defeat(arena_wave := 0) -> void:
	hud.visible = false
	var s := _screen(0.2)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	s.add_child(center)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(v)
	var kick := _label(("✦   L A N D   %d   ✦" % Terrain.level) if arena_wave == 0 else "✦   W A V E   %d   ✦" % arena_wave, 22, Color(1.0, 0.85, 0.78), true)
	kick.add_theme_color_override("font_outline_color", Color(0.2, 0.02, 0.02))
	kick.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(kick)
	var head := _label("FALLEN", 96, Color(0.95, 0.22, 0.16), true)
	head.add_theme_color_override("font_outline_color", Color(0.18, 0.02, 0.02))
	head.add_theme_constant_override("outline_size", 22)
	head.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.55))
	head.add_theme_constant_override("shadow_offset_y", 8)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	head.pivot_offset = Vector2(260, 60)
	head.scale = Vector2.ONE * 1.6
	head.modulate.a = 0.0
	var th := head.create_tween()
	th.tween_interval(0.3)
	th.tween_property(head, "modulate:a", 1.0, 0.15)
	th.parallel().tween_property(head, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	th.tween_callback(func(): Fx.shake(0.4, 0.25))
	var gap := Control.new()
	gap.custom_minimum_size.y = 18
	v.add_child(gap)
	if arena_wave == 0:
		if not game.revived:
			if Monetize.can_show("revive"):
				_toon_button(v, "▶  Rise again", func():
					Monetize.show_rewarded("revive", func(ok: bool):
						if ok:
							game.revive()), true)
			var gb := _toon_button(v, "Rise again   ♦ %d" % Shop.GEM_ITEMS["revive"], func():
				if Shop.spend(Shop.GEM_ITEMS["revive"], true):
					game.revive(), not Monetize.can_show("revive"))
			gb.disabled = Shop.gems < Shop.GEM_ITEMS["revive"]
		_toon_button(v, "Restart land", func(): game.respawn())
	else:
		_toon_button(v, "Try again", func(): game.start_mode("arena"), true)
	_toon_button(v, "Main Menu", func(): game.return_to_menu())

## Out of potions and coins mid-fight: the game pauses and offers a free potion for an ad,
## or a jump into the shop. Closing either returns straight to the fight.
func show_potion_offer() -> void:
	get_tree().paused = true
	var s := _screen(0.55)
	var v := _center_panel(s, 520)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 14)
	v.add_child(row)
	row.add_child(Icons.make("potion", 72))
	var head := _label("Out of potions", 34, Color(1, 0.55, 0.55), true)
	row.add_child(head)
	var sub := _label("A potion costs ◆%s — you have ◆%s." % [_num(Shop.potion_price()), _num(Shop.coins)], 18, Color(0.9, 0.88, 0.84))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	if Monetize.can_show("free_potion"):
		var ad := _btn(v, "▶  Free potion  (watch ad)", func():
			Monetize.show_rewarded("free_potion", func(ok: bool):
				_resume_fight()
				if ok:
					game.give_potion()
					game.player.drink_potion()))
		ad.custom_minimum_size.y = 66
		ad.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
	_btn(v, "Open Shop", func(): show_shop("Items", "fight"))
	_btn(v, "Back to the fight", func(): _resume_fight())

func _resume_fight() -> void:
	get_tree().paused = false
	show_hud()

# ---------------- map & missions ----------------

## Full map of the current level: camps, chests, guardian, the camp hub and you.
func show_map(from := "hud") -> void:
	get_tree().paused = true
	var s := _screen(0.82)
	var m: Control = load("res://scripts/minimap.gd").new()
	m.game = game
	m.full = true
	m.set_anchors_preset(Control.PRESET_CENTER)
	var side: float = min(get_viewport().get_visible_rect().size.y - 120.0, 620.0)
	m.offset_left = -side * 0.5
	m.offset_right = side * 0.5
	m.offset_top = -side * 0.5 + 24.0
	m.offset_bottom = side * 0.5 + 24.0
	m.process_mode = Node.PROCESS_MODE_ALWAYS
	s.add_child(m)
	var head := _label("LEVEL %d  ·  %s  ·  %s" % [Terrain.level, Terrain.biome["name"], Terrain.layout_name], 24, GOLD, true)
	head.set_anchors_preset(Control.PRESET_CENTER_TOP)
	head.offset_left = -500
	head.offset_right = 500
	head.offset_top = 14
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.add_child(head)
	var close := Button.new()
	close.text = "✕  Close"
	close.custom_minimum_size = Vector2(170, 56)
	close.add_theme_font_size_override("font_size", 20)
	close.anchor_left = 1.0
	close.anchor_right = 1.0
	close.offset_left = -200
	close.offset_right = -30
	close.offset_top = 20
	_juice(close)
	close.pressed.connect(func():
		Sfx.play("ui")
		if from == "pause":
			show_pause()
		else:
			_resume_fight())
	s.add_child(close)

func _missions_done() -> int:
	var n := 0
	for m in Missions.today():
		if m["progress"] >= m["goal"]:
			n += 1
	return n

## Daily missions board: three goals, progress bars, claim buttons, a 2× ad, all-done bonus.
func show_missions(from := "menu") -> void:
	var s := _screen(0.8)
	var v := _center_panel(s, 760)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 12)
	v.add_child(top)
	top.add_child(Icons.make("mission", 56))
	var head := _label("DAILY MISSIONS", 34, GOLD, true)
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(head)
	top.add_child(_label("New missions in %dh" % Missions.hours_left(), 16, Color(0.8, 0.78, 0.72)))
	var refresh := func(): show_missions(from)
	var list := Missions.today()
	for i in list.size():
		var m: Dictionary = list[i]
		var done: bool = m["progress"] >= m["goal"]
		var pc := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.1, 0.09, 0.08, 0.92)
		sb.border_color = Color(0.5, 1.0, 0.5, 0.7) if done and not m["claimed"] else Color(GOLD, 0.25)
		sb.set_border_width_all(2 if done and not m["claimed"] else 1)
		sb.set_corner_radius_all(6)
		sb.set_content_margin_all(10)
		pc.add_theme_stylebox_override("panel", sb)
		v.add_child(pc)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		pc.add_child(row)
		var mic := {"kills": "might", "elites": "might", "camps": "map", "boss": "skin", "parries": "focus", "powers": "pw_lightning",
			"coins": "coins", "chests": "chest", "stars": "focus", "nopotion": "potion", "levels": "map", "upgrade": "endurance"}
		row.add_child(Icons.make(mic.get(m["id"], "mission"), 54))
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(col)
		col.add_child(_label(m["text"], 19, Color(1, 0.96, 0.88), true))
		var bar := ProgressBar.new()
		bar.max_value = m["goal"]
		bar.value = m["progress"]
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(300, 12)
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color(0.2, 0.18, 0.15)
		bg.set_corner_radius_all(4)
		var fg := StyleBoxFlat.new()
		fg.bg_color = Color(0.5, 0.95, 0.5) if done else GOLD
		fg.set_corner_radius_all(4)
		bar.add_theme_stylebox_override("background", bg)
		bar.add_theme_stylebox_override("fill", fg)
		col.add_child(bar)
		col.add_child(_label("%d / %d   ·   Reward ◆ %s" % [m["progress"], m["goal"], _num(m["reward"])], 14, Color(0.8, 0.78, 0.72)))
		if m["claimed"]:
			row.add_child(_label("✓ Claimed", 18, Color(0.6, 1.0, 0.6), true))
		else:
			var b := Button.new()
			b.text = "Claim" if done else "In progress"
			b.disabled = not done
			b.custom_minimum_size = Vector2(150, 52)
			_juice(b)
			b.pressed.connect(func():
				toast("+◆ %s" % _num(Missions.claim(i)), GOLD)
				refresh.call())
			row.add_child(b)
			if done and Monetize.can_show("double_reward"):
				var ad := Button.new()
				ad.text = "▶ 2×"
				ad.custom_minimum_size = Vector2(90, 52)
				_juice(ad)
				ad.pressed.connect(func():
					Monetize.show_rewarded("double_reward", func(ok: bool):
						if ok:
							toast("+◆ %s" % _num(Missions.claim(i, 2)), GOLD)
						refresh.call()))
				row.add_child(ad)
	var bonus_txt := "Finish all three: bonus ♦ %d gems" % Missions.ALL_DONE_GEMS
	if Missions.all_claimed():
		if Save.get_value("mis_bonus", false):
			bonus_txt = "All done today! Come back tomorrow for new missions."
			v.add_child(_note(bonus_txt))
		else:
			_btn(v, "Claim bonus  ♦ %d" % Missions.ALL_DONE_GEMS, func():
				if Missions.claim_bonus():
					toast("+♦ %d gems" % Missions.ALL_DONE_GEMS, Color(0.55, 0.9, 1.0))
				refresh.call())
	else:
		v.add_child(_note(bonus_txt))
	_btn(v, "Close", func():
		Sfx.play("ui")
		if from == "menu":
			show_main_menu()
		elif from == "pause":
			show_pause()
		else:
			_resume_fight())

# ---------------- shop ----------------

var _shop_tab := "Weapons"

func _wallet_row(parent: Control, from: String) -> void:
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 18)
	parent.add_child(top)
	var head := _label("SHOP" if from != "waystone" else "WAYSTONE — SHOP & REST", 32, GOLD, true)
	head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(head)
	top.add_child(_label("◆ %d" % Shop.coins, 24, Color(1.0, 0.85, 0.4), true))
	top.add_child(_label("♦ %d" % Shop.gems, 24, Color(0.55, 0.9, 1.0), true))
	if Monetize.ENABLED:
		_free_coins_button(top, from)
	var close := Button.new()
	close.text = "✕"
	close.custom_minimum_size = Vector2(60, 50)
	_juice(close)
	close.pressed.connect(_close_shop.bind(from))
	top.add_child(close)

func _free_coins_button(top: Control, from: String) -> void:
	var amt := Monetize.free_coin_amount()
	var free := Button.new()
	free.custom_minimum_size = Vector2(0, 50)
	free.add_theme_font_size_override("font_size", 17)
	_juice(free)
	if Monetize.can_show("free_coins"):
		free.text = "▶ FREE +%d ◆" % amt
		free.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
	else:
		var cd := Monetize.cooldown_left("free_coins")
		free.text = ("Free coins in %d:%02d" % [cd / 60, cd % 60]) if cd > 0 else "Free coins: come back tomorrow"
		free.disabled = true
	free.pressed.connect(func():
		Monetize.show_rewarded("free_coins", func(ok: bool):
			if ok:
				Shop.coins += amt
				toast("+%d coins!" % amt, Color(1, 0.85, 0.4))
			show_shop(_shop_tab, from)))
	top.add_child(free)

func _close_shop(from: String) -> void:
	Sfx.play("ui")
	if from == "menu":
		show_main_menu()
	elif from == "pause":
		show_pause()
	elif from == "waystone":
		game.close_waystone()
	elif from == "fight" or from == "hub":
		_resume_fight()
	else:
		show_hud()

func show_shop(tab := "", from := "menu") -> void:
	if tab != "":
		_shop_tab = tab
	var s := _screen(0.82)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40 if side in ["left", "right"] else 20)
	s.add_child(margin)
	var pc := PanelContainer.new()
	margin.add_child(pc)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 12)
	pc.add_child(outer)
	_wallet_row(outer, from)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 22)
	outer.add_child(body)
	var tabs := VBoxContainer.new()
	tabs.custom_minimum_size.x = 190
	tabs.add_theme_constant_override("separation", 10)
	body.add_child(tabs)
	for t in ["Weapons", "Upgrades", "Powers", "Items", "Gems"]:
		var tb := Button.new()
		tb.text = t
		tb.toggle_mode = true
		tb.button_pressed = t == _shop_tab
		tb.custom_minimum_size.y = 58
		tb.add_theme_font_size_override("font_size", 22)
		_juice(tb)
		tb.pressed.connect(func():
			Sfx.play("ui")
			show_shop(t, from))
		tabs.add_child(tb)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	var pad := MarginContainer.new()
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.add_theme_constant_override("margin_right", 16)
	scroll.add_child(pad)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	pad.add_child(v)
	var refresh := func():
		if game:
			game.on_purchase()
		show_shop(_shop_tab, from)
	var p: Node = game.player if game else null
	match _shop_tab:
		"Weapons":
			v.add_child(_note("A stronger tier of every weapon opens every %d levels. A new tier's base damage beats the old one fully upgraded." % Balance.TIER_EVERY))
			var WPN: Dictionary = load("res://scripts/player.gd").WEAPONS
			for id in Shop.FAMILY_ORDER:
				var wd: Dictionary = WPN[id]
				var t := Shop.weapon_tier(id)
				var lvl := Shop.weapon_level(id)
				var start: int = Shop.FAMILY_START[id]
				var spec := "%s · Speed %.1f · Reach %.1fm · Art: %s" % [wd["kind"], wd["speed"], wd["reach"], wd["art"]]
				if t == 0:
					var locked := Shop.campaign_level() < start
					var price := Shop.tier_price(id, 1)
					_card(v, Shop.weapon_title(id, wd["name"], 1), "Damage %d per hit · %s" % [_hit_dmg(id, 1, 1), spec],
						("🔒 Level %d" % start) if locked else "Buy  ◆ %s" % _num(price),
						locked or not Shop.can_afford(price),
						func():
							if Shop.buy_weapon(id):
								toast("%s unlocked!" % wd["name"], GOLD)
								if p:
									p.equip(id)
							refresh.call(), "", true, Callable(), Icons.weapon(id, 1, 104), Color(0.7, 0.7, 0.7))
					continue
				var eq: bool = p != null and p.weapon_id == id
				var rar: Array = Balance.rarity(t)
				var now_d := _hit_dmg(id, t, lvl)
				var maxed := lvl >= Shop.WEAPON_MAX
				var dmg_line := ("Damage %d per hit (MAX)" % now_d) if maxed else "Damage %d → %d per hit" % [now_d, _hit_dmg(id, t, lvl + 1)]
				_card(v, "%s   Lv %d/%d" % [Shop.weapon_title(id, wd["name"]), lvl, Shop.WEAPON_MAX], "%s  ·  %s\n%s" % [rar[0], dmg_line, spec],
					"MAX" if maxed else "Upgrade  ◆ %s" % _num(Shop.weapon_upgrade_cost(id)),
					maxed or not Shop.can_afford(Shop.weapon_upgrade_cost(id)),
					func():
						if Shop.upgrade_weapon(id):
							toast("%s → Lv %d" % [wd["name"], Shop.weapon_level(id)], GOLD)
						refresh.call(),
					"Equipped" if eq else "Equip", eq or p == null,
					func():
						p.equip(id)
						Sfx.play("ui")
						refresh.call(), Icons.weapon(id, t, 104), rar[1])
				# forge the next tier
				var nt := t + 1
				var unlock := Shop.next_tier_unlock_level(id)
				var nrar: Array = Balance.rarity(nt)
				var gain := int(round((float(_hit_dmg(id, nt, 1)) / max(1, now_d) - 1.0) * 100.0))
				if nt <= Shop.tier_available(id):
					var tp := Shop.tier_price(id, nt)
					_card(v, "Forge: %s" % Shop.weapon_title(id, wd["name"], nt), "%s · base damage %d per hit (+%d%% over your current)" % [nrar[0], _hit_dmg(id, nt, 1), gain],
						"Forge  ◆ %s" % _num(tp), not Shop.can_afford(tp),
						func():
							if Shop.buy_next_tier(id):
								toast("Forged %s!" % Shop.weapon_title(id, wd["name"]), nrar[1])
								Sfx.play("level")
								if p:
									p.equip(id)
							refresh.call(), "", true, Callable(), Icons.weapon(id, nt, 84), nrar[1])
				else:
					v.add_child(_note("      Next: %s %s opens at Level %d" % [Balance.tier_name(nt), wd["name"], unlock]))
		"Upgrades":
			v.add_child(_note("Permanent training for every weapon. Health, Might and Stamina keep rising as you reach new levels."))
			for id in Shop.UPGRADE_ORDER:
				var u: Dictionary = Shop.UPGRADES[id]
				var r := Shop.rank(id)
				var mx := Shop.upgrade_max(id)
				var maxed: bool = r >= mx
				_card(v, "%s   Rank %d/%d" % [u["name"], r, mx], u["desc"] + "  per rank",
					"MAX" if maxed else "◆ %s" % _num(Shop.upgrade_cost(id)), maxed or not Shop.can_afford(Shop.upgrade_cost(id)),
					func():
						if Shop.buy_upgrade(id):
							toast("%s rank %d" % [u["name"], Shop.rank(id)], GOLD)
						refresh.call(), "", true, Callable(), Icons.make(id, 64))
		"Powers":
			v.add_child(_note("Powers go on the glowing POWER button. Equip one; upgrades add damage and cut the cooldown."))
			for id in Shop.POWER_ORDER:
				var pw: Dictionary = Shop.POWERS[id]
				var r := Shop.power_rank(id)
				var unlocked := Shop.power_unlocked(id)
				var title: String = pw["name"] + ("   Rank %d/%d" % [r, Shop.power_max()] if r > 0 else "")
				var desc: String = "%s  ·  cooldown %ds" % [pw["desc"], int(Shop.power_cd(id))]
				var ic := Icons.make("pw_" + id, 64)
				if not unlocked:
					_card(v, title, desc, "🔒 Level %d" % pw["unlock"], true, func(): pass, "", true, Callable(), ic, Color(0.7, 0.7, 0.7))
				elif r == 0:
					var price: int = Balance.round_price(pw["price"] * Balance.coin_scale(pw["unlock"]) * 0.6) if pw["price"] > 0 else 0
					_card(v, title, desc, "Get FREE" if price == 0 else "Buy  ◆ %s" % _num(price), price > 0 and not Shop.can_afford(price),
						func():
							if price == 0 or Shop.spend(price):
								Save.set_value("pw_" + id, 1)
								Shop.equip_power(id)
								toast("%s learned!" % pw["name"], GOLD)
							refresh.call(), "", true, Callable(), ic)
				else:
					var eq: bool = Shop.equipped_power() == id
					var maxed: bool = r >= Shop.power_max()
					_card(v, title, desc + "  ·  power +%d%%" % int((Shop.power_mult(id) - 1.0) * 100.0), "MAX" if maxed else "Upgrade  ◆ %s" % _num(Shop.power_upgrade_cost(id)), maxed or not Shop.can_afford(Shop.power_upgrade_cost(id)),
						func():
							if Shop.upgrade_power(id):
								toast("%s rank %d" % [pw["name"], Shop.power_rank(id)], GOLD)
							refresh.call(),
						"Equipped" if eq else "Equip", eq,
						func():
							Shop.equip_power(id)
							Sfx.play("ui")
							refresh.call(), ic)
		"Items":
			var pot_cap: int = p.potion_cap() if p else 4 + Shop.rank("satchel")
			var pots: int = p.potions if p else int(Save.get_value("potions", 3))
			var pp := Shop.potion_price()
			_card(v, "Healing Draught   %d/%d" % [pots, pot_cap], "Restores %d%% health. Out of potions in a fight? Tap the potion button to buy one instantly." % (45 + 5 * Shop.rank("satchel")),
				"Buy  ◆ %s" % _num(pp), pots >= pot_cap or not Shop.can_afford(pp),
				func():
					if p and game.buy_potion():
						toast("+1 Healing Draught", Color(1, 0.5, 0.5))
					elif p == null and pots < pot_cap and Shop.spend(pp):
						Save.set_value("potions", pots + 1)
					refresh.call(), "", true, Callable(), Icons.make("potion", 64))
			if Monetize.can_show("free_potion") and pots < pot_cap:
				_card(v, "Free Healing Draught", "Watch a short ad for a free potion (%d left today)." % (Monetize.CAPS["free_potion"] - Monetize.views_today("free_potion")),
					"▶ Watch ad", false,
					func():
						Monetize.show_rewarded("free_potion", func(ok: bool):
							if ok:
								if p:
									game.give_potion()
								else:
									Save.set_value("potions", pots + 1)
							refresh.call()), "", true, Callable(), Icons.make("potion", 64, Color(0.5, 1.0, 0.6)))
		"Gems":
			if Monetize.ENABLED:
				v.add_child(_label("Gem offers", 22, Color(0.55, 0.9, 1.0), true))
			for id in ["starter", "gems_80", "gems_450", "gems_1000", "double_coins"] if Monetize.ENABLED else []:
				var pr: Dictionary = Shop.PRODUCTS[id]
				if Shop.product_owned(id):
					continue
				var what := ""
				if pr.has("gems"):
					what += "♦ %d gems  " % pr["gems"]
				if pr.has("coins"):
					what += "+ ◆ %d coins  " % pr["coins"]
				if pr.has("weapon"):
					what += "+ Emberwood Staff  "
				if pr.has("perk"):
					what = "Every level reward pays double coins, forever."
				var nm: String = pr["name"] + (("   [" + pr["tag"] + "]") if pr.has("tag") else "")
				_card(v, nm, what, pr["price"], false, func():
					Monetize.buy(id, func(ok: bool):
						if ok:
							toast("Purchase complete!", Color(0.6, 1.0, 0.6))
						refresh.call()), "", true, Callable(), Icons.make("chest" if id == "starter" else ("coins" if id == "double_coins" else "gem"), 64))
			v.add_child(_label("Spend gems", 22, Color(0.55, 0.9, 1.0), true))
			_card(v, "Bag of Coins", "◆ %s coins" % _num(Shop.gem_coin_amount("coins_small")), "♦ %d" % Shop.GEM_ITEMS["coins_small"], not Shop.can_afford(Shop.GEM_ITEMS["coins_small"], true),
				func():
					Shop.buy_coins_with_gems("coins_small")
					refresh.call(), "", true, Callable(), Icons.make("coin", 64))
			_card(v, "Chest of Coins", "◆ %s coins" % _num(Shop.gem_coin_amount("coins_big")), "♦ %d" % Shop.GEM_ITEMS["coins_big"], not Shop.can_afford(Shop.GEM_ITEMS["coins_big"], true),
				func():
					Shop.buy_coins_with_gems("coins_big")
					refresh.call(), "", true, Callable(), Icons.make("coins", 64))
			for sk in [["shadow", "Shadow Armor"], ["gold", "Royal Gold Armor"]]:
				var owned: bool = Save.get_value("skin_" + sk[0], false) or (sk[0] == "gold" and Save.get_value("boss_defeated", false))
				if owned:
					continue
				var price: int = Shop.GEM_ITEMS["skin_" + sk[0]]
				_card(v, sk[1], "Cosmetic armor look for the Warden.", "♦ %d" % price, not Shop.can_afford(price, true),
					func():
						if Shop.buy_skin(sk[0]):
							toast("%s unlocked!" % sk[1], Color(0.8, 0.7, 1.0))
						refresh.call(), "", true, Callable(), Icons.make("skin", 64))
			if Monetize.ENABLED:
				v.add_child(_note("Test mode: purchases are simulated and free. Real prices come from Google Play when billing is connected."))

## Damage of one basic hit with weapon `id` at tier/level, for the shop's stat lines.
func _hit_dmg(id: String, tier: int, lvl: int) -> int:
	var wd: Dictionary = load("res://scripts/player.gd").WEAPONS[id]
	var plvl := int(Save.get_value("level", 1))
	return int(round(wd["dmg"] * (1.0 + (plvl - 1) * 0.07) * Balance.weapon_power(tier, lvl) * (1.0 + 0.07 * Shop.rank("might"))))

## 1234 -> "1,234"; 1250000 -> "1.25M" (endless numbers stay readable).
func _num(n: int) -> String:
	if n >= 1000000:
		return "%.2fM" % (n / 1000000.0)
	var t := str(n)
	var out := ""
	while t.length() > 3:
		out = "," + t.substr(t.length() - 3) + out
		t = t.substr(0, t.length() - 3)
	return t + out

func _pips(r: int, mx: int) -> String:
	return "■".repeat(r) + "□".repeat(max(0, mx - r))

## One shop row: title + description on the left, one or two action buttons on the right.
func _card(parent: Control, title: String, desc: String, btn_text: String, btn_disabled: bool, cb: Callable, btn2_text := "", btn2_disabled := true, cb2 := Callable(), icon: Control = null, accent := Color(0, 0, 0, 0)) -> void:
	var pc := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.09, 0.08, 0.9)
	sb.border_color = Color(accent, 0.7) if accent.a > 0.0 else Color(GOLD, 0.25)
	sb.set_border_width_all(2 if accent.a > 0.0 else 1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10 if icon else 16
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	pc.add_theme_stylebox_override("panel", sb)
	parent.add_child(pc)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	pc.add_child(row)
	if icon:
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(icon)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 2)
	row.add_child(left)
	left.add_child(_label(title, 19, accent if accent.a > 0.0 and accent != Color(0.7, 0.7, 0.7) else Color(1, 0.96, 0.88), true))
	var d := _label(desc, 14, Color(0.78, 0.77, 0.73))
	d.autowrap_mode = TextServer.AUTOWRAP_WORD
	d.custom_minimum_size.x = 260
	left.add_child(d)
	if btn2_text != "":
		var b2 := Button.new()
		b2.text = btn2_text
		b2.disabled = btn2_disabled
		b2.custom_minimum_size = Vector2(130, 52)
		b2.add_theme_font_size_override("font_size", 17)
		_juice(b2)
		if cb2.is_valid():
			b2.pressed.connect(cb2)
		row.add_child(b2)
	var b := Button.new()
	b.text = btn_text
	b.disabled = btn_disabled
	b.custom_minimum_size = Vector2(200, 52)
	b.add_theme_font_size_override("font_size", 18)
	_juice(b)
	b.pressed.connect(func():
		if OS.has_feature("mobile"):
			Input.vibrate_handheld(15)
		cb.call())
	row.add_child(b)

# ---------------- daily reward ----------------

func show_daily() -> void:
	var s := _screen(0.7)
	var v := _center_panel(s, 640)
	var head := _label("DAILY REWARD", 40, GOLD, true)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(head)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	v.add_child(row)
	var today := Shop.daily_day()
	for i in Shop.DAILY.size():
		var r: Array = Shop.DAILY[i]
		var cell := VBoxContainer.new()
		cell.custom_minimum_size.x = 72
		var dl := _label("Day %d" % (i + 1), 14, GOLD if i == today else Color(0.6, 0.6, 0.6), true)
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(dl)
		var t := "◆%d" % r[0] + ("\n♦%d" % r[1] if r[1] > 0 else "")
		var rl := _label(("✓\n" if i < today else "") + t, 15, Color.WHITE if i >= today else Color(0.5, 0.5, 0.5), true)
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cell.add_child(rl)
		row.add_child(cell)
	var r: Array = Shop.DAILY[today]
	if Monetize.can_show("double_daily"):
		var ad := _btn(v, "▶  Watch ad: claim DOUBLE", func(): pass)
		ad.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
		ad.custom_minimum_size.y = 66
		ad.pressed.connect(func():
			Monetize.show_rewarded("double_daily", func(ok: bool):
				var got := Shop.claim_daily(2 if ok else 1)
				toast("+%d coins%s" % [got[0], (" +%d gems" % got[1]) if got[1] > 0 else ""], Color(1, 0.85, 0.4))
				show_main_menu()))
	_btn(v, "Claim  ◆ %d%s" % [r[0], ("  ♦ %d" % r[1]) if r[1] > 0 else ""], func():
		var got := Shop.claim_daily(1)
		toast("+%d coins%s" % [got[0], (" +%d gems" % got[1]) if got[1] > 0 else ""], Color(1, 0.85, 0.4))
		show_main_menu())

func show_hud() -> void:
	close_screen()
	hud.visible = true
	touch.reset()


# ---------------- blood screen ----------------

var _blood: TextureRect
var _blood_a := 0.0
var _blood_fill: ColorRect
var _beat_t := 0.0

static func _blood_tex() -> ImageTexture:
	var S := 256
	var n := FastNoiseLite.new()
	n.frequency = 0.035
	n.fractal_octaves = 4
	var img := Image.create(S, S, false, Image.FORMAT_RGBA8)
	for y in S:
		for x in S:
			var u := (x - S * 0.5) / (S * 0.5)
			var v := (y - S * 0.5) / (S * 0.5)
			var ang := atan2(v, u)
			var d := sqrt(u * u * 0.85 + v * v)
			# ragged, streaky edge: noise around the rim, sharper drips at the corners
			var rag := n.get_noise_2d(cos(ang) * 60.0, sin(ang) * 60.0) * 0.22 + n.get_noise_2d(x, y) * 0.08
			var a := clampf((d - 0.62 - rag) / 0.45, 0.0, 1.0)
			a = a * a * (3.0 - 2.0 * a)
			var shade := 0.55 + n.get_noise_2d(x * 2.0, y * 2.0) * 0.25
			img.set_pixel(x, y, Color(0.55 * shade + 0.1, 0.0, 0.02, a))
	return ImageTexture.create_from_image(img)

func _update_blood(p: Node) -> void:
	if _blood == null:
		_blood = TextureRect.new()
		_blood.texture = _blood_tex()
		_blood.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_blood.stretch_mode = TextureRect.STRETCH_SCALE
		_blood.set_anchors_preset(Control.PRESET_FULL_RECT)
		_blood.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(_blood)
		_blood.move_to_front()
	var dt := get_process_delta_time()
	var frac: float = p.hp / p.max_hp
	# red only when the hero is close to death (under 15% health), or dead
	const LOW := 0.15
	var want: float = _flash * 1.4 if frac < LOW else 0.0
	if not p.alive:
		want = 1.0
	elif frac < LOW:
		# heartbeat: two quick throbs, a rest; faster the closer to death
		var rate := lerpf(1.4, 0.7, clampf(1.0 - frac / LOW, 0.0, 1.0))
		_beat_t += dt
		if _beat_t >= rate:
			_beat_t = 0.0
		var ph := _beat_t / rate
		var beat := exp(-pow((ph - 0.05) * 14.0, 2.0)) + 0.7 * exp(-pow((ph - 0.22) * 14.0, 2.0))
		want = max(want, (0.5 + 0.35 * (1.0 - frac / LOW)) * (0.75 + 0.35 * beat))
	_blood_a = lerpf(_blood_a, want, clampf(dt * (14.0 if want > _blood_a else 4.0), 0.0, 1.0))
	_blood.modulate.a = _blood_a
	_blood.visible = _blood_a > 0.01
	# on death the whole frame floods dark red behind the vignette
	if _blood_fill == null:
		_blood_fill = ColorRect.new()
		_blood_fill.color = Color(0.35, 0.0, 0.02, 0.0)
		_blood_fill.set_anchors_preset(Control.PRESET_FULL_RECT)
		_blood_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(_blood_fill)
		_blood_fill.move_to_front()
		_blood.move_to_front()
	_blood_fill.color.a = move_toward(_blood_fill.color.a, 0.0 if p.alive else 0.5, dt * 0.8)
