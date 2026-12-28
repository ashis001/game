class_name Hud extends CanvasLayer
## Touch controls (keyboard works too), task line, story text.
var map: Chart; var move := Vector2.ZERO; var look := Vector2.ZERO; var pressed := {}
var held := {}; var owner_of := {}; var flash := 0.0; var bar := 1.0; var boss := -1.0; var boss_name := ""; var show_bar := false
var stick := -1; var origin := Vector2.ZERO; var knob := Vector2.ZERO; var lookers := {}
var pad: Control; var task: Label; var story: Label; var who: Label; var panel: PanelContainer; var fade: ColorRect; var buttons := {}
func _ready() -> void:
	pad = Control.new(); pad.set_anchors_preset(Control.PRESET_FULL_RECT); pad.mouse_filter = Control.MOUSE_FILTER_IGNORE; pad.draw.connect(_draw_pad); add_child(pad)
	task = _label(24, Color(1, 0.95, 0.82)); task.position = Vector2(98, 22); pad.add_child(task)
	panel = PanelContainer.new(); var st := StyleBoxFlat.new(); st.bg_color = Color(0.05, 0.07, 0.06, 0.72); st.set_corner_radius_all(14); st.set_content_margin_all(9); st.border_color = Color(0.85, 0.65, 0.3, 0.8); st.border_width_bottom = 2; panel.add_theme_stylebox_override("panel", st)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); panel.offset_left = -290; panel.offset_right = 290; panel.offset_top = 86; panel.offset_bottom = 150; var b := VBoxContainer.new(); panel.add_child(b)
	who = _label(18, Color(0.98, 0.78, 0.4)); story = _label(21, Color.WHITE); story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; story.custom_minimum_size.x = 560; b.add_child(who); b.add_child(story); pad.add_child(panel); panel.visible = false
	fade = ColorRect.new(); fade.color = Color.BLACK; fade.set_anchors_preset(Control.PRESET_FULL_RECT); fade.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(fade)
func _label(s: int, c: Color) -> Label:
	var l := Label.new(); l.add_theme_font_size_override("font_size", s); l.add_theme_color_override("font_color", c); l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8)); l.add_theme_constant_override("shadow_offset_y", 2); return l
func spots() -> Dictionary:
	var s := pad.size
	if only != "": return {only: [Vector2(s.x - 170, s.y - 150), 84.0, only_text]}
	return {"attack": [Vector2(s.x - 120, s.y - 115), 66.0, "Shoot" if bow else "Attack"], "swap": [Vector2(s.x - 392, s.y - 74), 46.0, "Staff" if bow else "Bow"], "dodge": [Vector2(s.x - 262, s.y - 72), 46.0, "Dodge"], "block": [Vector2(s.x - 262, s.y - 182), 46.0, "Block"], "jump": [Vector2(s.x - 128, s.y - 252), 42.0, "Jump"], "leap": [Vector2(s.x - 262, s.y - 292), 46.0, "Arrows" if bow else "Leap"], "bag": [Vector2(s.x - (160 if map == null else 242), 62), 36.0, "Weapons"], "view": [Vector2(s.x - (70 if map == null else 330), 62), 36.0, view_text]}.merged({} if map == null else {"map": [Vector2(s.x - 104, 102), 74.0, ""]})
func take(n: String) -> bool:
	var r: bool = pressed.get(n, false); pressed[n] = false; return r
func say(name_: String, text: String) -> void: who.text = name_; story.text = text; panel.visible = text != ""
func release() -> void: stick = -1; move = Vector2.ZERO; knob = Vector2.ZERO; lookers.clear(); held.clear(); owner_of.clear(); pressed.clear(); pad.queue_redraw()
var level := 1; var xp := 0.0; var coins := 0; var charge := 0.0; var combo := 0; var pop := 0.0; var coin_pop := 0.0
func controls(on: bool) -> void: buttons_on = on; stick = -1; move = Vector2.ZERO; lookers.clear(); pad.queue_redraw()
var skip := false; var buttons_on := true; var view_text := "FPP"; var only := ""; var only_text := ""
func one(n: String, text: String) -> void: only = n; only_text = text; pad.queue_redraw()
func _input(e: InputEvent) -> void:
	if (e is InputEventScreenTouch or e is InputEventKey) and e.pressed: skip = true
	if not buttons_on: return
	if e is InputEventScreenTouch:
		if e.pressed:
			var b := spots()
			for n in b:
				if e.position.distance_to(b[n][0]) < b[n][1] * 1.2: pressed[n] = true; held[n] = true; owner_of[e.index] = n; pad.queue_redraw(); return
			if e.position.x < pad.size.x * 0.42 and stick < 0: stick = e.index; origin = e.position; knob = Vector2.ZERO
			else: lookers[e.index] = true
		else:
			if e.index == stick: stick = -1; move = Vector2.ZERO; knob = Vector2.ZERO
			lookers.erase(e.index)
			if owner_of.has(e.index): held[owner_of[e.index]] = false; owner_of.erase(e.index)
		pad.queue_redraw()
	elif e is InputEventScreenDrag:
		if e.index == stick: knob = (e.position - origin).limit_length(80.0); move = knob / 80.0; pad.queue_redraw()
		elif lookers.has(e.index): look += e.relative
	elif e is InputEventKey and e.keycode == KEY_Q: held["block"] = e.pressed
	elif e is InputEventKey and e.pressed and not e.echo:
		if e.keycode == KEY_SPACE: pressed["jump"] = true
		if e.keycode == KEY_F: pressed["attack"] = true
		if e.keycode == KEY_SHIFT: pressed["dodge"] = true
		if e.keycode == KEY_V: pressed["view"] = true
		if e.keycode == KEY_E: pressed["leap"] = true
		if e.keycode == KEY_R: pressed["swap"] = true
		if e.keycode == KEY_B: pressed["bag"] = true
		if e.keycode == KEY_M: pressed["map"] = true
func _process(_dt: float) -> void:
	if flash > 0.0 or pop > 0.0 or coin_pop > 0.0 or charge >= 100.0: flash = maxf(flash - _dt, 0.0); pop = maxf(pop - _dt * 4.0, 0.0); coin_pop = maxf(coin_pop - _dt * 5.0, 0.0); pad.queue_redraw()
	if stick >= 0 or not buttons_on: return
	var k := Vector2(float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W)))
	if not auto: move = k.normalized()
var auto := false; var bow := true
func _draw_pad() -> void:
	if flash > 0.0: pad.draw_rect(Rect2(Vector2.ZERO, pad.size), Color(1.0, 0.55, 0.1, flash * 0.35))
	if show_bar:
		var ft := ThemeDB.fallback_font; pad.draw_rect(Rect2(84, 60, 264, 20), Color(0, 0, 0, 0.55)); pad.draw_rect(Rect2(86, 62, 260 * bar, 16), Color(0.36, 0.80, 0.25) if bar > 0.35 else Color(0.95, 0.6, 0.15)); pad.draw_rect(Rect2(84, 60, 264, 20), Color(0.98, 0.78, 0.4), false, 2.0)
		pad.draw_rect(Rect2(84, 83, 264, 8), Color(0, 0, 0, 0.55)); pad.draw_rect(Rect2(85, 84, 262 * xp, 6), Color(0.72, 0.50, 1.0))
		pad.draw_circle(Vector2(58, 60), 32, Color(0.12, 0.09, 0.20, 0.92)); pad.draw_arc(Vector2(58, 60), 32, 0, TAU, 40, Color(0.98, 0.78, 0.4), 3.0, true); pad.draw_string(ft, Vector2(26, 71), str(level), HORIZONTAL_ALIGNMENT_CENTER, 64, 30, Color(1, 0.95, 0.8))
		Icon.draw(pad, "coin", Vector2(102, 116), 14.0 + 5.0 * coin_pop, Color.WHITE); pad.draw_string_outline(ft, Vector2(126, 125), str(coins), HORIZONTAL_ALIGNMENT_LEFT, 200, 26, 8, Color(0.12, 0.07, 0, 0.85)); pad.draw_string(ft, Vector2(126, 125), str(coins), HORIZONTAL_ALIGNMENT_LEFT, 200, 26, Color(1.0, 0.88, 0.45))
	if combo >= 2:
		var fc := ThemeDB.fallback_font; var z := int(54 + 26 * pop); var hot := Color(1.0, 0.92, 0.7).lerp(Color(1.0, 0.45, 0.12), minf(combo / 15.0, 1.0)); var q := Vector2(pad.size.x - 330, 190 if map == null else 236); pad.draw_string_outline(fc, q, str(combo), HORIZONTAL_ALIGNMENT_RIGHT, 130, z, 12, Color(0.1, 0.05, 0, 0.8)); pad.draw_string(fc, q, str(combo), HORIZONTAL_ALIGNMENT_RIGHT, 130, z, hot); pad.draw_string_outline(fc, q + Vector2(140, 0), "HITS", HORIZONTAL_ALIGNMENT_LEFT, 120, 26, 8, Color(0.1, 0.05, 0, 0.8)); pad.draw_string(fc, q + Vector2(140, 0), "HITS", HORIZONTAL_ALIGNMENT_LEFT, 120, 26, hot)
	if boss >= 0.0:
		var w := 460.0; var x := pad.size.x / 2 - w / 2; pad.draw_string(ThemeDB.fallback_font, Vector2(x, 46), boss_name, HORIZONTAL_ALIGNMENT_CENTER, w, 22, Color(1, 0.92, 0.8)); pad.draw_rect(Rect2(x, 56, w, 16), Color(0, 0, 0, 0.55)); pad.draw_rect(Rect2(x + 2, 58, (w - 4) * boss, 12), Color(0.82, 0.25, 0.16))
	if not buttons_on: return
	var c := origin if stick >= 0 else Vector2(150, pad.size.y - 140)
	if only == "":
		pad.draw_circle(c, 86, Color(0, 0, 0, 0.22))
		pad.draw_arc(c, 86, 0, TAU, 48, Color(1, 0.9, 0.65, 0.5), 2.5, true); pad.draw_circle(c + knob, 36, Color(1, 0.93, 0.75, 0.55))
	var b := spots(); var f := ThemeDB.fallback_font
	for n in b:
		if n == "map": continue
		var p: Vector2 = b[n][0]; var r: float = b[n][1]; var full: bool = n == "leap" and charge >= 100.0; pad.draw_circle(p, r, Color(0.75, 0.42, 0.05, 0.75) if full else (Color(0.45, 0.32, 0.1, 0.75) if held.get(n, false) else Color(0.1, 0.12, 0.08, 0.55))); pad.draw_arc(p, r, 0, TAU, 40, Color(0.98, 0.76, 0.36, 0.85 if n != "leap" else 0.3), 2.5, true)
		if n == "leap": pad.draw_arc(p, r, -PI / 2, -PI / 2 + TAU * charge / 100.0, 40, Color(1.0, 0.8, 0.3), 6.0, true); if full: pad.draw_arc(p, r + 6.0 + 4.0 * sin(Time.get_ticks_msec() * 0.008), 0, TAU, 40, Color(1.0, 0.85, 0.4, 0.7), 3.0, true)
		if n == "view" or n == "blow": pad.draw_string(f, p + Vector2(-80, 7), b[n][2], HORIZONTAL_ALIGNMENT_CENTER, 160, 20, Color(1, 0.96, 0.86))
		else: Icon.draw(pad, {"attack": "attack" if bow else "staff", "swap": "staff" if bow else "attack"}.get(n, n), p - Vector2(0, r * 0.12), r * 0.42, Color(1, 0.95, 0.82)); pad.draw_string(f, p + Vector2(-80, r * 0.72), b[n][2], HORIZONTAL_ALIGNMENT_CENTER, 160, 14, Color(1, 0.96, 0.86, 0.9))
