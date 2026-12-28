class_name Menu extends Control
## Title, missions, train workshop (upgrades and crafting), settings, pause and results.
var _page: Control; var head: Font = preload("res://fonts/BebasNeue-Regular.ttf"); var _from := "title"; var _first: Control; var at_title := false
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
	at_title = false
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
func _back(f: Callable) -> void: var v := _col(90, 0); v.position = Vector2(get_viewport_rect().size.x - 310, 50); button(v, "BACK", f, 28, 220)

func title() -> void:
	_clear(); at_title = true; _shade(0.82, true); var v := _col(90, 84, 9); label(v, "LAST TRAIN OUT", 34, Hud.ORANGE); var t := label(v, "ZOMBIE EXPRESS", 150, Hud.INK, head); t.add_theme_constant_override("line_spacing", -20)
	label(v, "Scavenge the fuel. Hold the train. Get out.", 27, Color(0.8, 0.8, 0.75)); var g := Control.new(); g.custom_minimum_size.y = 34; v.add_child(g)
	var next: Dictionary = Defs.M[Save.d.next]; button(v, ("CONTINUE:  " if not Save.d.completed.is_empty() else "PLAY:  ") + next.title, func(): G.main.begin(Save.d.next), 36, 620).custom_minimum_size.y = 80
	button(v, "ENDLESS LINE" + ("   BEST: STOP %d" % Save.d.best.stop if int(Save.d.best.stop) > 0 else ""), endless_intro, 36, 620).custom_minimum_size.y = 80
	var gr := GridContainer.new(); gr.columns = 2; gr.add_theme_constant_override("h_separation", 12); gr.add_theme_constant_override("v_separation", 10); v.add_child(gr); var pts := Save.points()
	for e in [["THE LINE", missions], ["ARMORY", armory], ["SKILLS" + ("   (%d)" % pts if pts else ""), skills], ["TRAIN WORKSHOP", workshop], ["RECORD", record], ["SETTINGS", func(): settings("title")]]: button(gr, e[0], e[1], 28, 304)
	if not OS.has_feature("mobile"): button(gr, "QUIT", func(): get_tree().quit(), 28, 304)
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
	var tw := v.create_tween(); tw.tween_property(v, "position:y", -1650.0, 36.0); var page := _page; tw.tween_callback(func(): if _page == page: then.call())
	var k := _col(0, 0); k.position = Vector2(S.x - 330, S.y - 110); button(k, "CONTINUE", then, 28, 240)
func _cost(c: Dictionary) -> String:
	var o := PackedStringArray()
	for k in c: o.append("%d %s" % [c[k], "part" if k == "parts" and c[k] == 1 else k])
	return "   ".join(o).to_upper()
func _stores(v: Node) -> void:
	var rr := HBoxContainer.new(); rr.add_theme_constant_override("separation", 12); v.add_child(rr)
	for k in Defs.RES: _tex(rr, Defs.ICON[k], 30, Defs.COLOR[k]); label(rr, "%d %s   " % [Save.d.res[k], k.to_upper()], 21)
func _ups(g: Node, guns: bool, w: float, again: Callable) -> void:
	for u in Defs.UP:
		if u.has("gun") != guns: continue
		var lv: int = Save.d[u.id]; var mx: bool = lv >= u.max; var cost := Save.up_cost(u); var c := _item(g, u.icon, u.name, u.desc, w); label(c, "LEVEL %d / %d" % [lv, u.max], 20, Hud.YELLOW)
		var b := button(c, "MAXED" if mx else "UPGRADE   " + _cost(cost), func(): if Save.spend(cost): Save.d[u.id] += 1; Save.store(); Sfx.ui("repair"); G.train.upgrades(); again.call(), 21, 300); b.custom_minimum_size.y = 46; b.disabled = mx or not Save.can(cost)
func workshop() -> void:
	_clear(); _shade(0.86); var v := _col(90, 56, 12); label(v, "TRAIN WORKSHOP", 76, Hud.INK, head); _stores(v); var gap := Control.new(); gap.custom_minimum_size.y = 14; v.add_child(gap)
	var cols := HBoxContainer.new(); cols.add_theme_constant_override("separation", 50); v.add_child(cols); var g := VBoxContainer.new(); g.add_theme_constant_override("separation", 10); cols.add_child(g); label(g, "THE TRAIN", 44, Hud.ORANGE, head); _ups(g, false, 620, workshop)
	var right := VBoxContainer.new(); right.add_theme_constant_override("separation", 14); cols.add_child(right); label(right, "CRAFT", 44, Hud.ORANGE, head); var cg := GridContainer.new(); cg.columns = 2; cg.add_theme_constant_override("h_separation", 14); cg.add_theme_constant_override("v_separation", 14); right.add_child(cg)
	for r in Defs.CRAFT:
		var c := _item(cg, r.icon, r.name, "", 480)
		var b := button(c, "CRAFT   " + _cost(r.cost), func():
			if Save.spend(r.cost):
				if r.has("give"): for k in r.give: Save.add(k, r.give[k])
				else: Save.d[r.kit] += 1
				Save.store(); Sfx.ui("reload"); workshop()
		, 21, 300); b.custom_minimum_size.y = 46; b.disabled = not Save.can(r.cost)
	label(right, "CARRYING:   MEDKITS %d     REPAIR KITS %d     PIPE BOMBS %d" % [Save.d.medkits, Save.d.repair_kits, Save.d.bombs], 21, Hud.GREEN); _back(title)
func _item(p: Node, ic: String, n: String, desc: String, w: float) -> VBoxContainer:
	var pc := PanelContainer.new(); pc.custom_minimum_size.x = w; p.add_child(pc); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 18); pc.add_child(h); _tex(h, ic, 62, Hud.ORANGE); var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 3); h.add_child(c); label(c, n, 25)
	if desc != "": var d := label(c, desc, 18, Color(0.72, 0.72, 0.68)); d.custom_minimum_size.x = w - 140; d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return c
## Three to a slot: buy, then carry one of each.
func armory() -> void:
	_clear(); _shade(0.88); var v := _col(90, 44, 10); label(v, "ARMORY", 76, Hud.INK, head); _stores(v); var cols := HBoxContainer.new(); cols.add_theme_constant_override("separation", 22); v.add_child(cols)
	for sl in 3:
		var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 10); cols.add_child(c); label(c, Defs.SLOTS[sl], 40, Hud.ORANGE, head)
		for d in Defs.W: if d.slot == sl: _gun(c, d)
	var u := VBoxContainer.new(); u.add_theme_constant_override("separation", 10); cols.add_child(u); label(u, "ALL GUNS", 40, Hud.ORANGE, head); _ups(u, true, 420, armory); _back(title)
func _gun(p: Node, d: Dictionary) -> void:
	var own: bool = Save.d.guns.has(d.id); var on: bool = Save.d.loadout[d.slot] == d.id; var pc := PanelContainer.new(); pc.custom_minimum_size.x = 404; p.add_child(pc); if on: pc.add_theme_stylebox_override("panel", _sb(Color(0.13, 0.095, 0.05, 0.92), Hud.ORANGE, 5))
	var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 2); pc.add_child(c); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 14); c.add_child(h); var t := TextureRect.new(); t.texture = G.hud.icon(d.icon); t.custom_minimum_size = Vector2(130, 64); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.modulate = Color(1, 1, 1, 1.0 if own else 0.45); h.add_child(t)
	var n := VBoxContainer.new(); n.add_theme_constant_override("separation", 0); h.add_child(n); label(n, d.name, 25); var tx := label(n, d.text, 17, Color(0.72, 0.72, 0.68)); tx.custom_minimum_size.x = 200; tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for e in [["DAMAGE", d.dmg * d.pellets / 105.0], ["FIRE RATE", d.rate / 14.0], ["RANGE", d.range / 55.0]]:
		var r := HBoxContainer.new(); c.add_child(r); var l := label(r, e[0], 14, Color(0.65, 0.65, 0.6)); l.custom_minimum_size.x = 84; var bg := ColorRect.new(); bg.color = Color(1, 1, 1, 0.1); bg.custom_minimum_size = Vector2(250, 6); bg.size_flags_vertical = SIZE_SHRINK_CENTER; r.add_child(bg); var f := ColorRect.new(); f.color = Hud.YELLOW if own else Color(0.5, 0.5, 0.45); f.size = Vector2(250 * clampf(e[1], 0.05, 1), 6); bg.add_child(f)
	var b: Button
	if on: b = button(c, "CARRIED", func(): pass, 21, 340); b.disabled = true
	elif own: b = button(c, "CARRY THIS", func(): Save.d.loadout[d.slot] = d.id; Save.store(); Sfx.ui("reload"); armory(), 21, 340)
	elif Save.d.level < d.level: b = button(c, "LEVEL %d NEEDED" % d.level, func(): pass, 21, 340); b.disabled = true
	else: b = button(c, "BUY   " + _cost(d.cost), func(): if Save.spend(d.cost): Save.d.guns.append(d.id); Save.d.loadout[d.slot] = d.id; Feats.top("guns", Save.d.guns.size()); Save.store(); Sfx.ui("levelup"); armory(), 21, 340); b.disabled = not Save.can(d.cost)
	b.custom_minimum_size.y = 42
## Everything done so far, and the medals.
func record() -> void:
	_clear(); _shade(0.9); var v := _col(90, 44, 12); label(v, "RECORD", 76, Hud.INK, head); var n := 0
	for f in Feats.LIST: n += int(Feats.has(f.id))
	var b: Dictionary = Save.d.best; label(v, "INFECTED %d      HEADSHOTS %d      STOPS CLEARED %d      BEST RUN: STOP %d, SCORE %d      MEDALS %d / %d" % [Feats.val("kills"), Feats.val("heads"), Feats.val("stops"), b.stop, b.score, n, Feats.LIST.size()], 23, Hud.YELLOW)
	var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 10); v.add_child(g)
	for f in Feats.LIST:
		var got := Feats.has(f.id); var pc := PanelContainer.new(); pc.custom_minimum_size = Vector2(566, 0); g.add_child(pc); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 16); pc.add_child(h); _tex(h, f.icon, 52, Hud.YELLOW if got else Color(0.4, 0.4, 0.38)); var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 0); h.add_child(c)
		label(c, f.name, 24, Hud.INK if got else Color(0.66, 0.66, 0.62)); label(c, f.desc + ("" if got else "      %d / %d" % [mini(Feats.val(f.key), f.n), f.n]), 18, Hud.GREEN if got else Color(0.6, 0.6, 0.56))
	_back(title)
func _row(v: Node, t: String, id: String, lo := 0.0, hi := 1.0) -> void:
	var h := HBoxContainer.new(); v.add_child(h); var l := label(h, t, 24); l.custom_minimum_size.x = 210; var sl := HSlider.new(); sl.custom_minimum_size = Vector2(330, 48); sl.min_value = lo; sl.max_value = hi; sl.step = 0.05; sl.value = Save.d.set[id]; h.add_child(sl); sl.value_changed.connect(func(x: float): Save.d.set[id] = x; Sfx.volumes(); G.hud.fit())
## Steps through named choices and rewrites its own label, so the focus stays where it is.
func _pick(v: Node, t: String, id: String, vals: Array, names: Array, then := Callable()) -> void:
	var b: Button = button(v, "", func(): pass, 25, 560); b.custom_minimum_size.y = 56; var show := func(): b.text = t + ":  " + names[maxi(vals.find(Save.d.set[id]), 0)]
	show.call(); b.pressed.connect(func(): Save.d.set[id] = vals[(vals.find(Save.d.set[id]) + 1) % vals.size()]; show.call(); if then.is_valid(): then.call())
func settings(back: String) -> void:
	_clear(); _shade(0.7); var v := _centre(12); label(v, "SETTINGS", 64, Hud.INK, head); var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 46); v.add_child(h); var a := VBoxContainer.new(); a.add_theme_constant_override("separation", 10); h.add_child(a); var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 10); h.add_child(c); var phone := OS.has_feature("mobile"); var yn := [true, false]; var on := ["ON", "OFF"]
	_row(a, "MUSIC", "music"); _row(a, "SOUND", "sfx"); _row(a, "CAMERA SHAKE", "shake"); _row(a, "DISPLAY SIZE", "hud", 0.85, 1.3); if phone or Inp.touch: _row(a, "BUTTON SIZE", "sticks", 0.8, 1.3)
	_pick(a, "DIFFICULTY", "level", [0, 1, 2], ["STORY", "NORMAL", "HARD"]); _pick(a, "HINTS", "tips", yn, on); if not phone: button(a, "KEYS", func(): binds(back), 25, 560).custom_minimum_size.y = 56
	_pick(c, "GRAPHICS", "quality", [0, 1, 2], ["LOW", "MEDIUM", "HIGH"], G.main.quality); _pick(c, "FRAME LIMIT", "fps", [0, 30, 60, 120], ["NONE", "30", "60", "120"], G.main.window); _pick(c, "KEEP IT SMOOTH", "adapt", yn, ["AUTO SHARPNESS", "OFF"], G.main.quality)
	if not phone: _pick(c, "FULL SCREEN", "fullscreen", yn, on, G.main.window)
	_pick(c, "AIM HELP", "assist", yn, on); _pick(c, "VIBRATION", "vibrate", yn, on); _pick(c, "DAMAGE NUMBERS", "numbers", yn, on); _pick(c, "BRIGHT FLASHES", "flash", yn, on)
	var f := HBoxContainer.new(); f.add_theme_constant_override("separation", 12); v.add_child(f); button(f, "BACK", func(): Save.store(); pause() if back == "pause" else title(), 26, 380)
	if back == "title": button(f, "CREDITS", func(): credits(func(): settings("title")), 26, 370); button(f, "ERASE PROGRESS", _confirm, 26, 392)
var _wait := ""; var _bback := ""
func binds(back: String) -> void:
	_clear(); _shade(0.75); _wait = ""; _bback = back; var v := _centre(12); label(v, "KEYS", 64, Hud.INK, head); label(v, "Choose an action, then press its new key. Mouse: left button fires, right button steadies the aim.", 21, Color(0.75, 0.75, 0.7)); var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 8); v.add_child(g); var was := Inp.mouse_aim; var wt := Inp.touch; Inp.mouse_aim = true; Inp.touch = false
	for e in Inp.NAMES: var b := button(g, e[1] + ":   " + Inp.label(e[0]), func(): pass, 23, 430); b.custom_minimum_size.y = 52; b.pressed.connect(func(): _wait = e[0]; b.text = e[1] + ":   PRESS A KEY")
	Inp.mouse_aim = was; Inp.touch = wt; var f := HBoxContainer.new(); f.add_theme_constant_override("separation", 14); v.add_child(f); button(f, "BACK", func(): Save.store(); settings(back), 26, 430); button(f, "DEFAULT KEYS", func(): Save.d.keys = {}; Inp.keys(); binds(back), 26, 430)
func _input(e: InputEvent) -> void:
	if _wait == "" or not e is InputEventKey or not e.pressed or e.echo: return
	get_viewport().set_input_as_handled(); var k: int = e.physical_keycode if e.physical_keycode else e.keycode; var w := _wait; _wait = ""
	if k != KEY_ESCAPE or w == "pause": Inp.bind(w, k); Save.store()
	binds(_bback)
func _confirm() -> void: _clear(); _shade(0.6); var v := _centre(); label(v, "ERASE ALL PROGRESS?", 60, Hud.RED, head); label(v, "Levels, upgrades and supplies will be lost. This cannot be undone."); button(v, "KEEP MY PROGRESS", func(): settings("title"), 28, 560); button(v, "ERASE EVERYTHING", func(): Save.reset(); Inp.keys(); G.train.upgrades(); title(), 28, 560)
func pause() -> void:
	_clear(); _shade(0.55); var v := _centre(); label(v, "PAUSED", 84, Hud.INK, head); label(v, G.mission.objective, 23, Hud.ORANGE); button(v, "RESUME", G.main.resume, 32, 460); button(v, "SETTINGS", func(): settings("pause"), 30, 460); if not Run.on: button(v, "RESTART MISSION", func(): G.main.begin(G.mission.index), 30, 460)
	if Run.on: button(v, "SAVE AND QUIT", func(): Run.on = false; G.main.to_menu(), 30, 460)
	button(v, "END THE RUN" if Run.on else "ABANDON MISSION", func(): Save.store(); G.main.to_menu(), 30, 460)
func result(won: bool, why: String, bonus: int) -> void:
	if Run.on: (between() if won else run_over(why)); return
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

# ---------------------------------------------------------------- the endless line
func endless_intro() -> void:
	_clear(); _shade(0.82); var v := _centre(12); label(v, "THE ENDLESS LINE", 84, Hud.ORANGE, head)
	for t in ["Every stop is built fresh: the place, the hour, the job, the cover, the packs and special rules.", "It gets harder at every stop, and every fifth stop ends with a boss.", "Damage to the train carries over. After each stop, pick one of three upgrades.", "Scrap and levels you earn count for the campaign too."]: var l := label(v, t, 23, Color(0.82, 0.82, 0.76)); l.custom_minimum_size.x = 860; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var b: Dictionary = Save.d.best
	if int(b.score) > 0: label(v, "BEST RUN:  STOP %d     %d INFECTED     SCORE %d" % [b.stop, b.kills, b.score], 24, Hud.YELLOW)
	if Run.saved(): button(v, ("CONTINUE THE DAILY RUN" if str(Save.d.run.get("daily", "")) != "" else "CONTINUE THE RUN") + ":  STOP %d" % (int(Save.d.run.stop) + 1), G.main.carry_on, 32, 620)
	button(v, "START A NEW RUN" if Run.saved() else "START A RUN", func(): G.main.endless(true), 32, 620)
	var day: Dictionary = Save.d.daily; var td: bool = day.get("date", "") == Run.today(); button(v, "DAILY RUN" + ("     TODAY'S BEST  %d" % day.score if td else "     NOT PLAYED TODAY"), func(): G.main.endless(true, Run.today()), 32, 620)
	label(v, "The daily run is the same line for everyone, and new each day." + ("  Starting any new run ends the saved one." if Run.saved() else ""), 19, Color(0.7, 0.7, 0.66)); button(v, "BACK", title, 28, 620)
func _stats(v: Node) -> void:
	label(v, "STOPS %d     INFECTED %d     HEADSHOTS %d     SCORE %d" % [Run.stop, Run.kills, Run.heads, Run.score], 26)
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); v.add_child(h)
	for p in Run.perks: _tex(h, Run.PERKS[p].icon, 30, Hud.YELLOW); label(h, "%s x%d   " % [Run.PERKS[p].name, Run.perks[p]], 18, Color(0.8, 0.8, 0.74))
func between() -> void:
	_clear(); _shade(0.72); var v := _centre(14); label(v, "STOP %d CLEARED" % Run.stop, 84, Hud.GREEN, head); _stats(v)
	label(v, "CHOOSE ONE UPGRADE FOR THE REST OF THE RUN", 26, Hud.ORANGE); var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 18); v.add_child(row)
	for p in Run.offer():
		var d: Dictionary = Run.PERKS[p]; var c := VBoxContainer.new(); c.add_theme_constant_override("separation", 6); row.add_child(c); _tex(c, d.icon, 70, Hud.YELLOW)
		var b := button(c, d.name, func(): Run.take(p); Sfx.ui("levelup", 0.7); G.main.endless(), 26, 300); b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		var l := label(c, d.desc + ("   (now x%d)" % Run.n(p) if Run.n(p) > 0 else ""), 19, Color(0.78, 0.78, 0.72)); l.custom_minimum_size.x = 300; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var nx := "Next: stop %d%s" % [Run.stop + 1, "   BOSS STOP" if Run.stop % 5 == 4 else ""]; label(v, nx, 22, Hud.RED if Run.stop % 5 == 4 else Color(0.72, 0.72, 0.68))
	button(v, "END THE RUN HERE", func(): Run.quit(); await G.main.to_menu(), 22, 300)
func run_over(why: String) -> void:
	_clear(); _shade(0.72); var v := _centre(12); label(v, "END OF THE LINE" if Run.daily == "" else "DAILY RUN OVER", 96, Hud.RED, head); label(v, why, 28, Hud.YELLOW); _stats(v)
	var b: Dictionary = Save.d.best; label(v, ("NEW BEST RUN!" if Run.score >= int(b.score) and Run.score > 0 else "BEST:  STOP %d,  SCORE %d" % [b.stop, b.score]), 30, Hud.GREEN if Run.score >= int(b.score) else Color(0.72, 0.72, 0.68))
	button(v, "NEW RUN", func(): G.main.endless(true), 30, 620); button(v, "MAIN MENU", G.main.to_menu, 30, 620)
