class_name Menu extends Control
## Title, missions, train workshop (upgrades and crafting), settings, pause and results.
var _page: Control; var head: Font = preload("res://fonts/BebasNeue-Regular.ttf"); var _from := "title"; var _first: Control
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; process_mode = PROCESS_MODE_ALWAYS; theme = _theme()
func _sb(c: Color, edge := Color(0, 0, 0, 0), left := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(6); s.border_color = edge; s.border_width_left = left; s.content_margin_left = 22; s.content_margin_right = 22; s.content_margin_top = 10; s.content_margin_bottom = 10
	return s
func _theme() -> Theme:
	var t := Theme.new(); t.default_font = preload("res://fonts/Oswald.ttf"); t.default_font_size = 24
	for s in [["normal", Color(0.09, 0.11, 0.115, 0.86), Color(1, 0.62, 0.22, 0.55)], ["hover", Color(0.3, 0.2, 0.1, 0.94), Hud.ORANGE], ["pressed", Color(0.45, 0.27, 0.1, 0.96), Hud.YELLOW], ["disabled", Color(0.07, 0.08, 0.08, 0.6), Color(0.4, 0.4, 0.4, 0.4)]]: t.set_stylebox(s[0], "Button", _sb(s[1], s[2], 5))
	var foc := _sb(Color(0, 0, 0, 0), Hud.YELLOW); foc.draw_center = false; foc.set_border_width_all(2); t.set_stylebox("focus", "Button", foc); t.set_color("font_color", "Button", Hud.INK); t.set_color("font_hover_color", "Button", Hud.YELLOW); t.set_color("font_disabled_color", "Button", Color(0.55, 0.55, 0.52)); t.set_stylebox("panel", "PanelContainer", _sb(Color(0.05, 0.062, 0.066, 0.88), Color(1, 1, 1, 0.1), 0))
	return t
func _clear() -> VBoxContainer:
	if _page: _page.queue_free()
	_page = Control.new(); _page.set_anchors_and_offsets_preset(PRESET_FULL_RECT); _page.mouse_filter = MOUSE_FILTER_IGNORE; add_child(_page); _first = null; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	return null
func close() -> void:
	if _page: _page.queue_free(); _page = null
func _shade(a: float, side := false) -> void:
	var r := TextureRect.new(); var g := GradientTexture2D.new(); g.gradient = Gradient.new(); g.gradient.colors = PackedColorArray([Color(0.02, 0.025, 0.025, a), Color(0.02, 0.025, 0.025, 0.0 if side else a)]); g.fill_to = Vector2(0.62, 0); r.texture = g; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.set_anchors_and_offsets_preset(PRESET_FULL_RECT); r.mouse_filter = MOUSE_FILTER_IGNORE; _page.add_child(r)
func label(p: Node, t: String, sz := 24, c := Hud.INK, f: Font = null) -> Label:
	var l := Label.new(); l.text = t; l.add_theme_font_size_override("font_size", sz); l.add_theme_color_override("font_color", c); l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7)); l.add_theme_constant_override("shadow_offset_y", 2)
	if f: l.add_theme_font_override("font", f)
	p.add_child(l); return l
func button(p: Node, t: String, f: Callable, sz := 30, w := 420.0) -> Button:
	var b := Button.new(); b.text = t; b.alignment = HORIZONTAL_ALIGNMENT_LEFT; b.custom_minimum_size = Vector2(w, 64); b.add_theme_font_size_override("font_size", sz); p.add_child(b)
	b.pressed.connect(func(): Sfx.ui("click", 0.7); f.call()); b.mouse_entered.connect(func(): if not b.disabled: b.grab_focus())
	if _first == null and not b.disabled: _first = b; b.grab_focus.call_deferred()
	return b
func _tex(p: Node, n: String, s: float, c := Hud.INK) -> void: var t := TextureRect.new(); t.texture = G.hud.icon(n); t.custom_minimum_size = Vector2(s, s); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.modulate = c; p.add_child(t)
func _col(x: float, y: float, sep := 12) -> VBoxContainer: var v := VBoxContainer.new(); v.position = Vector2(x, y); v.add_theme_constant_override("separation", sep); _page.add_child(v); return v
func _centre(sep := 14) -> VBoxContainer:
	var c := CenterContainer.new(); c.set_anchors_and_offsets_preset(PRESET_FULL_RECT); _page.add_child(c); var pc := PanelContainer.new(); c.add_child(pc); var m := MarginContainer.new()
	for s in ["left", "right", "top", "bottom"]: m.add_theme_constant_override("margin_" + s, 34)
	pc.add_child(m); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); m.add_child(v); return v
func _back(f: Callable) -> void: var v := _col(90, 0); v.set_anchors_and_offsets_preset(PRESET_BOTTOM_LEFT); v.position = Vector2(90, get_viewport_rect().size.y - 110); button(v, "BACK", f, 28, 220)

func title() -> void:
	_clear(); _shade(0.82, true); var v := _col(90, 84, 9); label(v, "LAST TRAIN OUT", 34, Hud.ORANGE); var t := label(v, "ZOMBIE EXPRESS", 150, Hud.INK, head); t.add_theme_constant_override("line_spacing", -20)
	label(v, "Scavenge the fuel. Hold the train. Get out.", 27, Color(0.8, 0.8, 0.75)); var g := Control.new(); g.custom_minimum_size.y = 34; v.add_child(g)
	var next: Dictionary = Defs.M[Save.d.next]; button(v, ("CONTINUE:  " if not Save.d.completed.is_empty() else "PLAY:  ") + next.title, func(): G.main.begin(Save.d.next), 34, 560); button(v, "THE LINE", missions); button(v, "SKILLS" + ("   (%d)" % Save.points() if Save.points() else ""), skills); button(v, "TRAIN WORKSHOP", workshop); button(v, "SETTINGS", func(): settings("title"))
	if Save.d.ended: button(v, "CREDITS", func(): credits(title))
	if not OS.has_feature("mobile"): button(v, "QUIT", func(): get_tree().quit())
	var s := _col(90, 0); s.position = Vector2(90, get_viewport_rect().size.y - 70); label(s, "LEVEL %d     %d INFECTED KILLED     %d SCRAP     %d PARTS" % [Save.d.level, Save.d.kills, Save.d.res.scrap, Save.d.res.parts], 21, Color(0.72, 0.72, 0.68))
## The route: the map on the left, the chosen stop on the right.
func missions() -> void:
	_clear(); _shade(0.9); var S := get_viewport_rect().size; var v := _col(90, 44, 14); label(v, "THE LINE", 76, Hud.INK, head); var map := RouteMap.new(); map.position = Vector2(90, 148); map.size = Vector2(S.x * 0.585, S.y - 290); _page.add_child(map)
	var pc := PanelContainer.new(); pc.position = Vector2(110 + map.size.x, 148); pc.custom_minimum_size = Vector2(S.x - 200 - map.size.x, map.size.y); _page.add_child(pc); var show := func(i: int) -> void:
		for c in pc.get_children(): c.queue_free()
		var m: Dictionary = Defs.M[i]; var done: bool = Save.d.completed.has(m.id); var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 10); pc.add_child(c)
		label(c, "STOP %d%s" % [i + 1, "   COMPLETE" if done else ""], 22, Hud.GREEN if done else Hud.ORANGE); var tt := label(c, m.title, 60, Hud.INK, head); tt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; label(c, m.sub, 23, Color(0.7, 0.7, 0.66))
		var st := RouteMap.Stars.new(); st.n = int(Save.d.stars.get(m.id, 1 if done else 0)); st.size_flags_horizontal = SIZE_SHRINK_BEGIN; c.add_child(st); var d := label(c, m.text, 25); d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; d.size_flags_vertical = SIZE_EXPAND_FILL
		label(c, "One star for getting out\nOne for keeping the train above 70%%\nOne for leaving within %d minutes" % (m.par / 60), 20, Color(0.7, 0.7, 0.66)); label(c, ["LOW THREAT", "STANDARD THREAT", "HIGH THREAT", "HIGH THREAT", "SEVERE THREAT", "EXTREME THREAT"][i], 22, [Hud.GREEN, Hud.GREEN, Hud.ORANGE, Hud.ORANGE, Hud.RED, Hud.RED][i]); button(c, "DEPART", func(): G.main.begin(i), 32, 320)
	map.picked.connect(show); map.sel = Save.d.next; show.call(Save.d.next); map.dots[Save.d.next].grab_focus.call_deferred(); _back(title)
func skills() -> void:
	_clear(); _shade(0.9); var v := _col(90, 48, 16); label(v, "SKILLS", 76, Hud.INK, head); var pts := Save.points(); label(v, "LEVEL %d     %d OF %d XP TO THE NEXT     " % [Save.d.level, Save.d.xp, Save.need()] + ("%d POINT%s TO SPEND" % [pts, "" if pts == 1 else "S"] if pts else "EVERY LEVEL GIVES ONE POINT"), 24, Hud.YELLOW if pts else Color(0.72, 0.72, 0.68))
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 34); v.add_child(h); var cols := {}
	for k in Defs.SKILL:
		if not cols.has(k.branch): var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 16); h.add_child(c); label(c, k.branch, 40, Hud.ORANGE, head); cols[k.branch] = c
		var lv := Save.sk(k.id); var it := _item(cols[k.branch], k.icon, k.name, k.desc, 550); label(it, "RANK %d / 3" % lv, 20, Hud.YELLOW if lv else Color(0.6, 0.6, 0.56))
		var b := button(it, "MASTERED" if lv >= 3 else "LEARN", func(): if Save.points() > 0: Save.d.skill[k.id] += 1; Save.store(); Sfx.ui("levelup"); skills(), 21, 220); b.custom_minimum_size.y = 46; b.disabled = lv >= 3 or pts <= 0
	if Save.d.level > 1 and Save.points() < Save.d.level - 1: var bb := _col(340, 0); bb.position = Vector2(340, get_viewport_rect().size.y - 110); button(bb, "TAKE BACK ALL POINTS", _unlearn, 26, 380)
	_back(title)
func _unlearn() -> void:
	for k in Save.d.skill: Save.d.skill[k] = 0
	Save.store(); skills()
## Names roll over the last view of the sea.
func credits(then: Callable) -> void:
	_clear(); _shade(0.82); var box := Control.new(); box.set_anchors_and_offsets_preset(PRESET_FULL_RECT); box.clip_contents = true; box.mouse_filter = MOUSE_FILTER_IGNORE; _page.add_child(box); var S := get_viewport_rect().size; var v := VBoxContainer.new(); v.custom_minimum_size.x = S.x; v.add_theme_constant_override("separation", 8); box.add_child(v); v.position.y = S.y
	for c in Defs.CREDITS:
		var big: bool = c == Defs.CREDITS[0]; var a := label(v, c[0], 120 if big else 30, Hud.INK if big else Hud.ORANGE, head); a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; var b := label(v, c[1], 34 if big else 27); b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; var g := Control.new(); g.custom_minimum_size.y = 56; v.add_child(g)
	var tw := v.create_tween(); tw.tween_property(v, "position:y", -1250.0, 30.0); var page := _page; tw.tween_callback(func(): if _page == page: then.call())
	var k := _col(0, 0); k.position = Vector2(S.x - 330, S.y - 110); button(k, "CONTINUE", then, 28, 240)
func _cost(c: Dictionary) -> String:
	var o := PackedStringArray()
	for k in c: o.append("%d %s" % [c[k], k])
	return "   ".join(o).to_upper()
func workshop() -> void:
	_clear(); _shade(0.86); var v := _col(90, 56, 12); label(v, "TRAIN WORKSHOP", 76, Hud.INK, head); var rr := HBoxContainer.new(); rr.add_theme_constant_override("separation", 12); v.add_child(rr)
	for k in Defs.RES: _tex(rr, Defs.ICON[k], 30, Defs.COLOR[k]); label(rr, "%d %s   " % [Save.d.res[k], k.to_upper()], 21)
	var cols := HBoxContainer.new(); cols.add_theme_constant_override("separation", 40); v.add_child(cols); var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 16); g.add_theme_constant_override("v_separation", 14); cols.add_child(g)
	for u in Defs.UP:
		var lv: int = Save.d[u.id]; var mx: bool = lv >= u.max; var cost := Save.up_cost(u); var c := _item(g, u.icon, u.name, u.desc, 560); label(c, "#".repeat(0) + "LEVEL %d / %d" % [lv, u.max], 20, Hud.YELLOW)
		var b := button(c, "MAXED" if mx else "UPGRADE   " + _cost(cost), func(): if Save.spend(cost): Save.d[u.id] += 1; Save.store(); Sfx.ui("repair"); G.train.upgrades(); workshop(), 21, 300); b.custom_minimum_size.y = 46; b.disabled = mx or not Save.can(cost)
	var cv := VBoxContainer.new(); cv.add_theme_constant_override("separation", 14); cols.add_child(cv); label(cv, "CRAFT", 44, Hud.ORANGE, head)
	for r in Defs.CRAFT:
		var c := _item(cv, r.icon, r.name, "", 470)
		var b := button(c, "CRAFT   " + _cost(r.cost), func():
			if Save.spend(r.cost):
				if r.has("give"): for k in r.give: Save.add(k, r.give[k])
				else: Save.d[r.kit] += 1
				Save.store(); Sfx.ui("reload"); workshop()
		, 21, 300); b.custom_minimum_size.y = 46; b.disabled = not Save.can(r.cost)
	label(cv, "CARRYING:  %d medkits   %d repair kits" % [Save.d.medkits, Save.d.repair_kits], 21, Hud.GREEN); _back(title if _from != "result" else title)
func _item(p: Node, ic: String, n: String, desc: String, w: float) -> VBoxContainer:
	var pc := PanelContainer.new(); pc.custom_minimum_size.x = w; p.add_child(pc); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); pc.add_child(h); _tex(h, ic, 62, Hud.ORANGE); var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 3); h.add_child(c); label(c, n, 25)
	if desc != "": var d := label(c, desc, 18, Color(0.72, 0.72, 0.68)); d.custom_minimum_size.x = w - 140; d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return c
func settings(back: String) -> void:
	_clear(); _shade(0.6); var v := _centre(); label(v, "SETTINGS", 68, Hud.INK, head); var s: Dictionary = Save.d.set
	for e in [["MUSIC", "music"], ["SOUND", "sfx"], ["CAMERA SHAKE", "shake"]]:
		var h := HBoxContainer.new(); v.add_child(h); var l := label(h, e[0], 26); l.custom_minimum_size.x = 260; var sl := HSlider.new(); sl.custom_minimum_size = Vector2(380, 44); sl.max_value = 1; sl.step = 0.05; sl.value = s[e[1]]; h.add_child(sl); sl.value_changed.connect(func(x: float): s[e[1]] = x; Sfx.volumes())
	button(v, "GRAPHICS:  " + ["LOW", "MEDIUM", "HIGH"][s.quality], func(): s.quality = (s.quality + 1) % 3; G.main.quality(); settings(back), 26, 640)
	if not OS.has_feature("mobile"): button(v, "FULL SCREEN:  " + ("ON" if s.fullscreen else "OFF"), func(): s.fullscreen = not s.fullscreen; G.main.window(); settings(back), 26, 640)
	if back == "title": button(v, "ERASE PROGRESS", func(): _confirm(), 26, 640)
	button(v, "BACK", func(): Save.store(); pause() if back == "pause" else title(), 26, 640)
func _confirm() -> void: _clear(); _shade(0.6); var v := _centre(); label(v, "ERASE ALL PROGRESS?", 60, Hud.RED, head); label(v, "Levels, upgrades and supplies will be lost. This cannot be undone."); button(v, "KEEP MY PROGRESS", func(): settings("title"), 28, 560); button(v, "ERASE EVERYTHING", func(): Save.reset(); G.train.upgrades(); title(), 28, 560)
func pause() -> void:
	_clear(); _shade(0.55); var v := _centre(); label(v, "PAUSED", 84, Hud.INK, head); label(v, G.mission.objective, 23, Hud.ORANGE); button(v, "RESUME", G.main.resume, 32, 460); button(v, "SETTINGS", func(): settings("pause"), 30, 460); button(v, "RESTART MISSION", func(): G.main.begin(G.mission.index), 30, 460); button(v, "ABANDON MISSION", func(): Save.store(); G.main.to_menu(), 30, 460)
func result(won: bool, why: String, bonus: int) -> void:
	_clear(); _shade(0.68); var m := G.mission; var last: bool = m.def.goal == "beacon"; var v := _centre(12); label(v, ("ALL THIRTY-ONE SAVED" if last else "YOU MADE IT OUT") if won else "MISSION FAILED", 96, Hud.GREEN if won else Hud.RED, head); label(v, m.def.title if won else why, 28, Hud.YELLOW); var t := int(Time.get_ticks_msec() / 1000.0 - m.started)
	if won: var st := RouteMap.Stars.new(); st.n = m.stars; st.r = 24; st.size_flags_horizontal = SIZE_SHRINK_BEGIN; v.add_child(st)
	label(v, "INFECTED KILLED   %d        TIME   %d:%02d        WAVES CLEARED   %d / 3        TRAIN   %d%%" % [m.kills, t / 60, t % 60, m.waves_cleared, roundi(100 * G.train.hp() / G.train.max_hp())], 24); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 10); v.add_child(h)
	for k in m.gained: _tex(h, Defs.ICON[k], 34, Defs.COLOR[k]); label(h, "+%d    " % m.gained[k], 27)
	if won and bonus > 0: label(v, "Train condition and star bonus: +%d scrap" % bonus, 21, Color(0.72, 0.72, 0.68))
	if m.rescued: label(v, "The mechanic is aboard. Repairs take about half the time.", 21, Hud.GREEN)
	if won and not last: button(v, "NEXT STOP:  " + Defs.M[m.index + 1].title, func(): G.main.begin(m.index + 1), 30, 620)
	elif won: label(v, "The line is yours. Ride it again for the stars you missed.", 22, Hud.YELLOW)
	else: button(v, "TRY AGAIN", func(): G.main.begin(m.index), 30, 620)
	if Save.points() > 0: button(v, "SPEND SKILL POINTS  (%d)" % Save.points(), func(): await G.main.to_menu(); skills(), 30, 620)
	button(v, "TRAIN WORKSHOP", func(): await G.main.to_menu(); workshop(), 30, 620); button(v, "MAIN MENU", G.main.to_menu, 30, 620)
