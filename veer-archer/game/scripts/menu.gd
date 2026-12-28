class_name Menu extends Control
## Full-screen cards while the game is paused: choose a power after a level up, or buy and choose weapons.
signal done
var raid; var shop := false; var box: VBoxContainer; var spin: Array[Node3D] = []; var picks: Array[Button] = []; var closer: Button
static func open_(r, is_shop: bool) -> Menu:
	var m := Menu.new(); m.raid = r; m.shop = is_shop; m.process_mode = Node.PROCESS_MODE_ALWAYS; m.set_anchors_preset(Control.PRESET_FULL_RECT); r.menu = m; r.hud.release(); r.get_tree().paused = true; r.hud.add_child(m); return m
func _ready() -> void:
	var g := ColorRect.new(); g.color = Color(0.02, 0.04, 0.03, 0.72); g.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(g); box = VBoxContainer.new(); box.set_anchors_and_offsets_preset(Control.PRESET_CENTER); box.grow_horizontal = Control.GROW_DIRECTION_BOTH; box.grow_vertical = Control.GROW_DIRECTION_BOTH; box.add_theme_constant_override("separation", 10 if shop else 16); add_child(box)
	modulate.a = 0.0; create_tween().tween_property(self, "modulate:a", 1.0, 0.2)
	if shop: _shop()
	else: _boons()
func _process(dt: float) -> void: for s in spin: if is_instance_valid(s): s.rotation.y += dt * 1.3
func close() -> void: tab = ""; get_tree().paused = false; raid.menu = null; done.emit(); queue_free()
func _text(s: String, size: int, c := Color.WHITE) -> Label: var l: Label = raid.hud._label(size, c); l.text = s; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; return l
func _style(c: Color, w: int, fill := Color(0.09, 0.11, 0.09, 0.96)) -> StyleBoxFlat: var s := StyleBoxFlat.new(); s.bg_color = fill; s.border_color = c; s.set_border_width_all(w); s.set_corner_radius_all(18); s.set_content_margin_all(16); return s
func _dress(b: Button, c: Color) -> void:
	b.add_theme_stylebox_override("normal", _style(c, 3)); b.add_theme_stylebox_override("hover", _style(c, 4, c.darkened(0.7))); b.add_theme_stylebox_override("pressed", _style(Color.WHITE, 4, c.darkened(0.55))); b.add_theme_stylebox_override("disabled", _style(Color(0.4, 0.4, 0.4), 2)); b.focus_mode = Control.FOCUS_NONE
func _boons() -> void:
	box.add_child(_text("LEVEL %d" % Bag.level, 24, Color(1.0, 0.82, 0.4))); box.add_child(_text("Choose a power", 46)); var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 22); box.add_child(row)
	var all := Bag.BOON.keys(); all.shuffle(); all = all.filter(func(n): return Bag.boon(n) < Bag.MAX)
	if all.is_empty(): Bag.points = 0; close.call_deferred(); return
	for n in all.slice(0, 3):
		var b := Button.new(); b.custom_minimum_size = Vector2(270, 330); var c: Color = Bag.BOON[n][2]; _dress(b, c); row.add_child(b); var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 16); v.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 14); b.add_child(v)
		var i := Control.new(); i.custom_minimum_size = Vector2(130, 130); i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; i.mouse_filter = Control.MOUSE_FILTER_IGNORE; i.draw.connect(func(): Icon.badge(i, n, Vector2(65, 65), 60, c)); v.add_child(i); v.add_child(_text(Bag.BOON[n][0], 28, c.lightened(0.4)))
		var t := _text(Bag.BOON[n][1], 20); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; v.add_child(t); v.add_child(_text("Rank %d" % (Bag.boon(n) + 1), 17, Color(1, 1, 1, 0.6))); picks.append(b)
		b.pressed.connect(func(): Bag.boons[n] = Bag.boon(n) + 1; Bag.points -= 1; Bag.save(); raid.d.refresh(n == "heart"); raid.sound("choose"); close())
static var tab := ""
func _shop() -> void:
	if tab == "": tab = Bag.kind(Bag.weapon)
	for c in box.get_children(): c.queue_free()
	spin.clear(); picks.clear(); box.add_child(_text("Weapons", 44)); box.add_child(_text("Your mangoes: %d" % Bag.coins, 26, Color(1.0, 0.82, 0.3))); var tabs := HBoxContainer.new(); tabs.alignment = BoxContainer.ALIGNMENT_CENTER; tabs.add_theme_constant_override("separation", 14); box.add_child(tabs)
	for k in ["bow", "staff"]: var q := Button.new(); q.text = "Bows" if k == "bow" else "Staffs"; q.add_theme_font_size_override("font_size", 22); q.custom_minimum_size = Vector2(170, 50); _dress(q, Color(1.0, 0.78, 0.3) if tab == k else Color(0.5, 0.5, 0.45)); tabs.add_child(q); q.pressed.connect(func(): tab = k; raid.sound("choose"); _shop())
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 16); box.add_child(row)
	for n in Bag.WEAPON:
		if Bag.kind(n) != tab: continue
		var w: Dictionary = Bag.WEAPON[n]; var have: int = Bag.owned.get(n, 0); var on: bool = Bag.weapon == n; var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", _style(w.glow if on else Color(w.glow, 0.35), 4 if on else 2)); p.custom_minimum_size = Vector2(262, 0); row.add_child(p); var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 7); p.add_child(v)
		v.add_child(_picture(n, w.glow)); v.add_child(_text(w.name, 25, w.glow.lightened(0.45))); var t := _text(w.text, 16); t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size.y = 44; v.add_child(t); v.add_child(_text("Strength %d   Level %d" % [roundi(100.0 * w.power * (1.0 + 0.12 * maxi(have - 1, 0))), maxi(have, 1)], 16, Color(1, 0.95, 0.8)))
		var cost := Bag.price(n); var b := Button.new(); b.add_theme_font_size_override("font_size", 20); b.custom_minimum_size.y = 52; _dress(b, Color(1.0, 0.78, 0.3)); b.disabled = have >= Bag.MAX or Bag.coins < cost; b.text = "Best level" if have >= Bag.MAX else ("%s: %d mangoes" % ["Buy" if have == 0 else "Make stronger", cost]); v.add_child(b); picks.append(b)
		b.pressed.connect(func(): if Bag.buy(n): raid.sound("levelup"); raid.d.equip(); _shop())
		var u := Button.new(); u.add_theme_font_size_override("font_size", 20); u.custom_minimum_size.y = 52; _dress(u, w.glow); u.disabled = have == 0 or on; u.text = "In your hand" if on else ("Use" if have > 0 else "Not yours yet"); v.add_child(u); u.pressed.connect(func(): Bag.use(n); Bag.save(); raid.d.equip(); raid.sound("choose"); _shop())
	closer = Button.new(); closer.text = "Back to the fight"; closer.add_theme_font_size_override("font_size", 24); closer.custom_minimum_size = Vector2(300, 60); closer.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; _dress(closer, Color(0.6, 0.9, 0.5)); closer.pressed.connect(close); box.add_child(closer)
	if raid is Hunt: var a := Button.new(); a.text = "Play level 1 again"; a.add_theme_font_size_override("font_size", 18); a.custom_minimum_size = Vector2(220, 44); a.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; _dress(a, Color(0.7, 0.75, 0.7)); a.pressed.connect(func(): Raid.stay = true; raid._go("res://level1.tscn")); add_child(a); a.position = Vector2(24, 22)
	elif Bag.stage >= 2: var a := Button.new(); a.text = "Go to the jungle"; a.add_theme_font_size_override("font_size", 18); a.custom_minimum_size = Vector2(220, 44); a.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; _dress(a, Color(0.7, 0.75, 0.7)); a.pressed.connect(func(): raid._go("res://level2.tscn")); add_child(a); a.position = Vector2(24, 22)
func _picture(n: String, glow: Color) -> Control: # the real weapon, turning
	var c := SubViewportContainer.new(); c.stretch = true; c.custom_minimum_size = Vector2(220, 128); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; var s := SubViewport.new(); s.own_world_3d = true; s.transparent_bg = true; s.msaa_3d = Viewport.MSAA_4X; c.add_child(s)
	var k := Camera3D.new(); k.projection = Camera3D.PROJECTION_ORTHOGONAL; k.size = 1.75; k.position = Vector3(0, 0.1, 3); s.add_child(k); var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-35, 30, 0); l.light_energy = 1.8; s.add_child(l); var o := OmniLight3D.new(); o.light_color = glow; o.light_energy = 3.0; o.position = Vector3(-1, -0.5, 1); s.add_child(o)
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0, 0, 0, 0); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(0.8, 0.85, 0.9); e.environment.ambient_light_energy = 0.7; s.add_child(e)
	var tilt := Node3D.new(); tilt.rotation.z = -0.7; s.add_child(tilt); var m: Node3D
	if Bag.WEAPON[n].has("file"): m = load("res://assets/loot/" + Bag.WEAPON[n].file + ".glb").instantiate()
	else: m = MeshInstance3D.new(); m.mesh = raid.d.bamboo.mesh
	tilt.add_child(m); spin.append(m); return c
