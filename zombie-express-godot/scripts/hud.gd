class_name Hud extends Control
## The whole in-game display, drawn in one pass: status, objective, map, weapon, prompts, markers, damage numbers.
const RED := Color(0.95, 0.27, 0.2); const ORANGE := Color(1, 0.62, 0.22); const GREEN := Color(0.45, 0.85, 0.4); const YELLOW := Color(1, 0.83, 0.35); const INK := Color(0.93, 0.93, 0.88); const PANEL := Color(0.06, 0.075, 0.08, 0.78)
var slow := 0.0; var _lose := 0.0; var hurt := 0.0; var fade := 0.0; var grade: ShaderMaterial; var touch: Touch
var _lines: Array = []; var _line = null; var _lt := 0.0; var card := ""; var card_a := 0.0; var _toasts: Array = []; var _nums: Array = []; var _ban := ""; var _bc := INK; var _bt := 0.0; var _bd := 1.0; var _hp := 100.0; var _ic := {}; var _box := {}
var body: Font = preload("res://fonts/Oswald.ttf"); var head: Font = preload("res://fonts/BebasNeue-Regular.ttf")
var full := Rect2(); var _medals: Array = []; var _md := 0.0
## Fits the display inside the screen's safe area (notches, round corners) at the size the player chose.
func fit() -> void:
	var v := get_viewport_rect().size; var k: float = Save.d.set.hud; var l := 0.0; var r := 0.0
	if OS.has_feature("mobile"):
		var w := Vector2(DisplayServer.window_get_size()); var a := DisplayServer.get_display_safe_area(); var u := v.x / maxf(w.x, 1.0)
		if a.size.x > 0 and w.x > w.y: l = clampf(a.position.x * u - 14.0, 0, v.x * 0.08); r = clampf((w.x - a.end.x) * u - 14.0, 0, v.x * 0.08)
	scale = Vector2(k, k); position = Vector2(l, 0); size = Vector2(v.x - l - r, v.y) / k; full = Rect2(-position / k, v / k)
func touch_pos(p: Vector2) -> Vector2: return get_viewport().get_screen_transform() * (position + p * scale)
func medal(f: Dictionary) -> void: _medals.append(f)
func _ready() -> void: get_viewport().size_changed.connect(fit); fit.call_deferred(); mouse_filter = MOUSE_FILTER_IGNORE; touch = Touch.new(); add_child(touch)
func icon(n: String) -> Texture2D:
	if not _ic.has(n): _ic[n] = load("res://ui/icons/%s.png" % n)
	return _ic[n]
func toast(t: String, c := INK, ic := "") -> void:
	_toasts.push_front({"t": t, "c": c, "i": ic, "a": 2.8})
	if _toasts.size() > 5: _toasts.pop_back()
func banner(t: String, c: Color, time: float) -> void: _ban = t; _bc = c; _bt = time; _bd = time
func number(p: Vector3, a: float, crit: bool) -> void:
	_nums.append({"p": p + Vector3(randf_range(-0.3, 0.3), 0, 0), "t": str(roundi(a)), "c": crit, "a": 0.7})
	if _nums.size() > 40: _nums.pop_front()
## Radio and spoken lines, shown one after another.
func say(who: String, t: String, hold := 0.0) -> void: _lines.append([who, t, hold if hold > 0 else 1.6 + t.length() * 0.048])
func lost_() -> void:
	if _lose <= 0: _lose = 6.0; toast("THEY LOST SIGHT OF YOU", GREEN, "person")
func hush() -> void: _lines.clear(); _line = null
func _speech(dt: float) -> void:
	_lt += dt
	if _line != null and _lt > _line[2]: _line = null
	if _line == null and not _lines.is_empty(): _line = _lines.pop_front(); _lt = 0; Sfx.ui("radio", 0.45)
func _draw_speech(S: Vector2, y: float) -> void:
	if _line == null: return
	var a := clampf(minf(_lt * 5, (_line[2] - _lt) * 4), 0, 1); var w: float = maxf(body.get_string_size(_line[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 27).x + 60, 320); var r := Rect2(S.x / 2 - w / 2, y - 76, w, 80)
	draw_rect(r, Color(0, 0, 0, 0.62 * a)); draw_rect(Rect2(r.position, Vector2(4, r.size.y)), Color(ORANGE, a)); text(Vector2(r.position.x, y - 50), _line[0], 18, Color(ORANGE, a), HORIZONTAL_ALIGNMENT_CENTER, w); text(Vector2(r.position.x, y - 14), _line[1].substr(0, int(_lt * 55) + 1), 27, Color(INK, a), HORIZONTAL_ALIGNMENT_CENTER, w)
func reset() -> void:
	hush(); card = ""; _toasts.clear(); _nums.clear(); _ban = ""; _bt = 0; fade = 0; hurt = 0; Coach.reset()
func _process(dt: float) -> void:
	for a in [_toasts, _nums]:
		for e in a: e.a -= dt
		while not a.is_empty() and a[-1].a <= 0: a.pop_back()
		while not a.is_empty() and a[0].a <= 0: a.pop_front()
	if not get_tree().paused: _speech(dt)
	Coach.tick(dt)
	if not _medals.is_empty() and visible and not (G.mission and G.mission.scene_on):
		if _md == 0: Sfx.ui("levelup", 0.7)
		_md += dt; if _md > 4.0: _md = 0; _medals.pop_front()
	_lose -= dt; slow = move_toward(slow, 0, dt * 0.22); _bt -= dt; hurt = move_toward(hurt, 0, dt * 1.6); visible = G.main.state in [G.main.PLAYING, G.main.PAUSED] and not G.main.clean
	if grade:
		var low: float = 0.0
		if G.player and is_instance_valid(G.player) and G.playing() and not G.player.hidden_: low = clampf(1 - G.player.hp / G.player.max_hp / 0.35, 0, 1)
		grade.set_shader_parameter("hurt", hurt); grade.set_shader_parameter("low_hp", low); grade.set_shader_parameter("fade", fade)
	if visible: queue_redraw()

func plate(r: Rect2, c := PANEL, rad := 8, edge := Color(1, 1, 1, 0.1), ew := 2) -> void:
	var k := [c, rad, edge, ew]
	if not _box.has(k): var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(rad); s.border_color = edge; s.set_border_width_all(ew); s.shadow_color = Color(0, 0, 0, 0.3); s.shadow_size = 5; _box[k] = s
	draw_style_box(_box[k], r)
func text(p: Vector2, t: String, sz: int, c := INK, al := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0, f: Font = null) -> void:
	if f == null: f = body
	draw_string_outline(f, p, t, al, w, sz, 5, Color(0, 0, 0, 0.75 * c.a)); draw_string(f, p, t, al, w, sz, c)
func bar(r: Rect2, k: float, c: Color, ghost := 0.0) -> void:
	draw_rect(r, Color(0, 0, 0, 0.65)); var q := r.grow(-2)
	if ghost > k: draw_rect(Rect2(q.position, Vector2(q.size.x * clampf(ghost, 0, 1), q.size.y)), Color(1, 1, 1, 0.5))
	var f := Rect2(q.position, Vector2(q.size.x * clampf(k, 0, 1), q.size.y)); draw_rect(f, c.darkened(0.2)); draw_rect(Rect2(f.position, Vector2(f.size.x, f.size.y * 0.45)), c.lightened(0.15))
func ic(n: String, c: Vector2, s: float, col := INK) -> void: draw_texture_rect(icon(n), Rect2(c + Vector2(2, 2) - Vector2(s, s) / 2, Vector2(s, s)), false, Color(0, 0, 0, 0.5 * col.a)); draw_texture_rect(icon(n), Rect2(c - Vector2(s, s) / 2, Vector2(s, s)), false, col)

func _draw() -> void:
	var m := G.mission; var p := G.player
	if m == null or p == null or not is_instance_valid(p): return
	var S := size
	if m.scene_on:
		_letterbox(); _banner(S); _draw_speech(S, S.y - 90)
		if card != "": draw_multiline_string(body, Vector2(S.x * 0.2, S.y * 0.46), card, HORIZONTAL_ALIGNMENT_CENTER, S.x * 0.6, 38, -1, Color(INK, card_a))
		text(Vector2(0, S.y - 22), "HOLD TO SKIP" if Inp.touch else "HOLD %s TO SKIP" % Inp.label("dodge"), 22, Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_RIGHT, S.x - 40); draw_rect(Rect2(S.x - 40 - 170 * G.mission.skip_k, S.y - 14, 170 * G.mission.skip_k, 4), ORANGE); return
	if slow > 0: var sa := minf(slow * 2, 1) * 0.16; draw_rect(full, Color(0.55, 0.05, 0.03, sa))
	_world(S, m, p); _status(p); _extras(S, m, p); _objective(S, m); _map(S, m, p); _weapon(S, p); _banner(S); _toast(S); _draw_speech(S, S.y - (150 if Inp.touch else 60)); _coach(S); _medal(S)
	if Inp.mouse_aim: _cross(p)

func _letterbox() -> void: draw_rect(Rect2(full.position, Vector2(full.size.x, 64)), Color.BLACK); draw_rect(Rect2(full.position.x, full.end.y - 64, full.size.x, 64), Color.BLACK)
## Slanted bar, cut into blocks of 25 so health reads at a glance.
func slant(r: Rect2, k: float, c: Color, ghost := 0.0, blocks := 1) -> void:
	var sk := r.size.y * 0.45; var quad := func(a: float, b: float) -> PackedVector2Array: return PackedVector2Array([Vector2(r.position.x + r.size.x * a + sk, r.position.y), Vector2(r.position.x + r.size.x * b + sk, r.position.y), Vector2(r.position.x + r.size.x * b, r.end.y), Vector2(r.position.x + r.size.x * a, r.end.y)])
	draw_colored_polygon(quad.call(-0.008, 1.008), Color(0, 0, 0, 0.55)); k = clampf(k, 0, 1)
	if ghost > k + 0.003: draw_colored_polygon(quad.call(k, minf(ghost, 1)), Color(1, 1, 1, 0.55))
	if k > 0.003: draw_polygon(quad.call(0.0, k), PackedColorArray([c.lightened(0.18), c.lightened(0.18), c.darkened(0.22), c.darkened(0.22)]))
	for i in range(1, blocks): var x := r.position.x + r.size.x * i / blocks; draw_line(Vector2(x + sk, r.position.y), Vector2(x, r.end.y), Color(0, 0, 0, 0.5), 2.0)
## Soft dark patch behind text, instead of a box.
func smudge(r: Rect2, a := 0.5) -> void:
	if not _box.has("smudge"): var g := GradientTexture2D.new(); g.gradient = Gradient.new(); g.gradient.colors = PackedColorArray([Color(0, 0, 0, 1), Color(0, 0, 0, 0)]); g.fill = GradientTexture2D.FILL_RADIAL; g.fill_from = Vector2(0.5, 0.5); g.fill_to = Vector2(1.0, 0.5); _box["smudge"] = g
	draw_texture_rect(_box["smudge"], r, false, Color(1, 1, 1, a))
## The key to press, drawn as a key.
func key(p: Vector2, t: String, sz := 20, c := INK) -> float:
	if t == "": return 0.0
	var w := maxf(body.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x + sz * 0.8, sz * 1.5); var r := Rect2(p.x, p.y - sz * 0.75, w, sz * 1.5); plate(r, Color(0.08, 0.09, 0.09, 0.9), 5, Color(c, 0.75), 2); text(Vector2(p.x, p.y + sz * 0.36), t, sz, c, HORIZONTAL_ALIGNMENT_CENTER, w); return w
func _status(p: Player) -> void:
	_hp = lerpf(_hp, p.hp, 0.06); var low := p.hp <= p.max_hp * 0.35; var c := RED if low else GREEN; var o := Vector2(76, 78); smudge(Rect2(-90, -70, 640, 290), 0.55)
	draw_circle(o, 40, Color(0.05, 0.06, 0.06, 0.85)); draw_arc(o, 40, 0, TAU, 56, Color(1, 1, 1, 0.14), 5, true); draw_arc(o, 40, -PI / 2, -PI / 2 + TAU * clampf(float(Save.d.xp) / Save.need(), 0.001, 1), 56, YELLOW, 5, true)
	text(o + Vector2(-40, 17), str(Save.d.level), 48, INK, HORIZONTAL_ALIGNMENT_CENTER, 80, head); text(o + Vector2(-40, 58), "LEVEL", 15, Color(YELLOW, 0.9), HORIZONTAL_ALIGNMENT_CENTER, 80)
	var pulse := 1.0 + (0.12 * sin(Time.get_ticks_msec() * 0.012) if low else 0.0); ic("heart-plus", Vector2(146, 60), 32 * pulse, c); slant(Rect2(170, 46, 300, 26), p.hp / p.max_hp, c, _hp / p.max_hp, maxi(1, roundi(p.max_hp / 25.0))); text(Vector2(486, 73), str(ceili(p.hp)), 38, INK, HORIZONTAL_ALIGNMENT_LEFT, -1, head)
	slant(Rect2(166, 80, 262, 9), p.stamina / 100, YELLOW if p.stamina > 22 else ORANGE)
	var r: Dictionary = Save.d.res; var x := 152.0; var row := [["wrench", r.scrap, INK], ["wood-pile", r.wood, Color(0.9, 0.7, 0.45)], ["gear-hammer", r.parts, Color(0.75, 0.82, 0.92)]]
	if G.mission.carried > 0: row.push_front(["jerrycan", G.mission.carried, RED])
	for e in row: ic(e[0], Vector2(x, 118), 26, e[2]); text(Vector2(x + 19, 127), str(e[1]), 24, e[2]); x += 88
## Running power-ups, stealth state and the way out of a grab.
func _extras(S: Vector2, m: Mission, p: Player) -> void:
	var x := 34.0
	for k in m.powers: var d: Dictionary = Defs.POWER[k]; plate(Rect2(x, 156, 190, 44), Color(0, 0, 0, 0.6), 8, d.c, 2); ic(d.icon, Vector2(x + 24, 178), 32, d.c); bar(Rect2(x + 48, 172, 130, 12), m.powers[k] / d.time, d.c); x += 198
	if p.sneak:
		var seen := false; var close := false
		for z in Zombie.all: seen = seen or (z.alerted and not z.horde); close = close or z.aware > 0.25
		var c := RED if seen else YELLOW if close else GREEN; var sy := S.y - (190 if Inp.touch else 60); plate(Rect2(S.x / 2 - 90, sy, 180, 38), Color(0, 0, 0, 0.6), 8, c, 2); text(Vector2(S.x / 2 - 90, sy + 27), "SPOTTED" if seen else "CAREFUL" if close else "HIDDEN", 24, c, HORIZONTAL_ALIGNMENT_CENTER, 180)
	if p.held:
		var q = _proj(p.global_position + Vector3.UP * 2.5)
		if q: var b := 1.0 + 0.08 * sin(Time.get_ticks_msec() * 0.02); plate(Rect2(q.x - 150 * b, q.y - 34 * b, 300 * b, 52 * b), Color(0.4, 0.04, 0.02, 0.85), 8, RED, 3); text(Vector2(q.x - 150, q.y + 3), "GRABBED!  " + ("TAP THE KNIFE" if Inp.touch else "PRESS " + Inp.label("melee")), 28, INK, HORIZONTAL_ALIGNMENT_CENTER, 300, head)
func _objective(S: Vector2, m: Mission) -> void:
	var c := S.x / 2; smudge(Rect2(c - 520, -110, 1040, 330), 0.62); text(Vector2(c - 400, 34), m.def.title, 22, Color(YELLOW, 0.9), HORIZONTAL_ALIGNMENT_CENTER, 800); text(Vector2(c - 420, 74), m.objective, 38, INK, HORIZONTAL_ALIGNMENT_CENTER, 840, head); var y := 90.0
	if m.wave_text != "": text(Vector2(c - 330, 102), m.wave_text, 23, RED if G.director.active else GREEN, HORIZONTAL_ALIGNMENT_CENTER, 660); y = 114.0
	if m.phase in [Mission.P.ARRIVAL, Mission.P.DEPART]: return
	var tr := G.train; _train(Vector2(c, y), tr); y += 50
	if tr.fuel > 0: slant(Rect2(c - 190, y, 380, 12), tr.pressure, ORANGE); text(Vector2(c - 200, y + 32), m.def.get("meter", "ENGINE PRESSURE") + "   %d%%" % roundi(tr.pressure * 100), 17, Color(INK, 0.85), HORIZONTAL_ALIGNMENT_CENTER, 400); y += 40
	if is_instance_valid(m.boss) and m.boss.alive(): text(Vector2(0, y + 26), "THE STOKER", 32, ORANGE, HORIZONTAL_ALIGNMENT_CENTER, S.x, head); slant(Rect2(c - 330, y + 34, 660, 16), m.boss.hp / m.boss.max_hp, RED, 0, 4)
## Each car is a small silhouette that fills with its condition: green, amber, red, burnt out.
func _train(o: Vector2, tr: Train) -> void:
	var w := 82.0; var n := tr.cars.size(); var x := o.x - w * n / 2.0
	for i in n:
		var car := tr.cars[i]; var k := car.hp / car.max_hp; var c := GREEN if k > 0.5 else ORANGE if k > 0.25 else RED
		if car.dead: c = Color(0.35, 0.33, 0.32)
		elif car.hurt > 0: c = Color.WHITE
		elif car.under > 0: c = c.lerp(RED, 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.014))
		var b := Vector2(x + 3, o.y + 6); var sh: Array = []
		match i:
			0: sh = [Rect2(14, 10, 42, 15), Rect2(52, 2, 21, 23), Rect2(20, 2, 7, 9), Rect2(36, 5, 8, 6), Rect2(6, 20, 10, 6)]
			1: sh = [Rect2(6, 5, 64, 17), Rect2(3, 8, 70, 11), Rect2(33, 1, 11, 5), Rect2(2, 22, 72, 3)]
			2: sh = [Rect2(4, 4, 68, 21), Rect2(1, 1, 74, 4)]
			3: sh = [Rect2(4, 6, 68, 19), Rect2(1, 3, 74, 4), Rect2(16, 0, 12, 4)]
			_: sh = [Rect2(2, 19, 72, 6), Rect2(26, 7, 24, 12), Rect2(8, 10, 20, 4)]
		for q in sh: draw_rect(Rect2(b + q.position, q.size).grow(2), Color(0, 0, 0, 0.55))
		for q in sh: draw_rect(Rect2(b + q.position, q.size), c)
		for wx in [14, 28, 48, 62]: draw_circle(b + Vector2(wx, 29), 4.5, Color(0, 0, 0, 0.7)); draw_circle(b + Vector2(wx, 29), 3, c.darkened(0.25))
		draw_rect(Rect2(b.x + 2, b.y + 36, 72, 4), Color(0, 0, 0, 0.6)); draw_rect(Rect2(b.x + 2, b.y + 36, 72 * clampf(k, 0, 1), 4), c); x += w
func map_c() -> Vector2: return Vector2(size.x - 148, 146)
func _map(S: Vector2, m: Mission, p: Player) -> void:
	var c := map_c(); var R := 122.0; draw_circle(c, R + 3, Color(0.04, 0.055, 0.06, 0.78))
	var f := G.cam.flat_forward(); var r := f.cross(Vector3.UP); var k := R / 42.0
	var at := func(w: Vector3) -> Vector2: var d := w - p.global_position; return Vector2(d.dot(r), -d.dot(f)) * k
	for i in range(-2, 3): var h := sqrt(maxf(0, R * R - i * 48.0 * i * 48.0)); draw_line(c + Vector2(i * 48, -h), c + Vector2(i * 48, h), Color(0.5, 0.7, 0.7, 0.1)); draw_line(c + Vector2(-h, i * 48), c + Vector2(h, i * 48), Color(0.5, 0.7, 0.7, 0.1))
	for car in G.train.cars:
		var fr: Vector3 = car.global_basis.z * (car.length / 2 - 0.4); var a: Vector2 = at.call(car.global_position - fr); var b: Vector2 = at.call(car.global_position + fr); var col := GREEN if car.hp > car.max_hp * 0.5 else ORANGE if not car.dead else RED; var pr := PackedVector2Array()
		for i in 9: var q := a.lerp(b, i / 8.0); if q.length() < R - 4: pr.append(c + q)
		if pr.size() > 1: draw_polyline(pr, Color(0, 0, 0, 0.6), 13); draw_polyline(pr, RED if car.hurt > 0 else col.darkened(0.15), 9)
	for q in Point.all:
		if q.icon == "wooden-crate" and q.ok(): var o: Vector2 = at.call(q.global_position); if o.length() < R - 8: draw_rect(Rect2(c + o - Vector2(3, 3), Vector2(6, 6)), Color(1, 0.8, 0.4, 0.8))
	for z in Zombie.all: var o: Vector2 = at.call(z.global_position); if o.length() < R - 5: draw_circle(c + o, 5 if z.big or z.kind == "screamer" else 3.4, RED)
	if m.waypoint != null: var o: Vector2 = at.call(m.waypoint); ic(m.way_icon, c + o.limit_length(R - 10), 26, ORANGE)
	var a2 := Vector2(p.aim.dot(r), -p.aim.dot(f)); draw_colored_polygon(PackedVector2Array([c, c + a2.rotated(0.35) * 42, c + a2.rotated(-0.35) * 42]), Color(1, 0.85, 0.35, 0.25)); draw_colored_polygon(PackedVector2Array([c + a2 * 12, c + a2.rotated(2.5) * 9, c + a2.rotated(-2.5) * 9]), YELLOW); draw_arc(c, R + 3, 0, TAU, 72, Color(1, 1, 1, 0.28), 2.5, true)
func _weapon(S: Vector2, p: Player) -> void:
	var d := p.def(); var few: bool = p.mags[p.w] <= p.mag(p.w) * 0.25; var spare: String = "INF" if d.get("free", false) else str(Save.d.res.ammo)
	if Inp.touch:
		var r := touch.weapon_rect(); plate(r, Color(0.05, 0.06, 0.06, 0.6), 10); draw_texture_rect(icon(d.icon), Rect2(r.position + Vector2(8, 16), Vector2(124, 62)), false, INK); text(r.position + Vector2(140, 62), str(p.mags[p.w]), 58, RED if few else INK, HORIZONTAL_ALIGNMENT_LEFT, -1, head); text(r.position + Vector2(200, 60), "/ " + spare, 26, Color(0.8, 0.8, 0.75)); text(r.position + Vector2(14, r.size.y - 9), d.name, 18, YELLOW)
		if p.reloading > 0: slant(Rect2(r.position + Vector2(140, 74), Vector2(136, 9)), 1 - p.reloading / p.reload_time(), ORANGE)
		return
	var b := Vector2(S.x - 40, S.y - 40); smudge(Rect2(b.x - 560, b.y - 250, 760, 420), 0.6)
	var aw := head.get_string_size(spare, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x; text(b + Vector2(-aw, -44), spare, 40, Color(0.78, 0.78, 0.72), HORIZONTAL_ALIGNMENT_LEFT, -1, head); var mt := str(p.mags[p.w]); var mw := head.get_string_size(mt, HORIZONTAL_ALIGNMENT_LEFT, -1, 92).x; text(b + Vector2(-aw - mw - 16, -44), mt, 92, RED if few else INK, HORIZONTAL_ALIGNMENT_LEFT, -1, head)
	draw_texture_rect(icon(d.icon), Rect2(b + Vector2(-aw - mw - 200, -122), Vector2(168, 84)), false, INK); text(b + Vector2(-500, -140), d.name, 20, YELLOW, HORIZONTAL_ALIGNMENT_RIGHT, 500)
	if p.reloading > 0: slant(Rect2(b.x - 220, b.y - 32, 212, 9), 1 - p.reloading / p.reload_time(), ORANGE)
	var x := b.x
	for i in [2, 1, 0]:
		var on: bool = i == p.w; draw_texture_rect(icon(Defs.gun(Save.d.loadout[i]).icon), Rect2(x - 58, b.y - 14, 56, 28), false, Color(INK, 1.0 if on else 0.4)); if on: draw_rect(Rect2(x - 56, b.y + 18, 52, 3), ORANGE)
		x -= 68
	x -= 24
	for e in [["w_PipeBomb", Save.d.bombs, "bomb", ORANGE], ["first-aid-kit", Save.d.medkits, "medkit", GREEN]]: var c: Color = e[3] if e[1] > 0 else Color(0.5, 0.5, 0.48); text(Vector2(x - 24, b.y + 9), str(e[1]), 28, c, HORIZONTAL_ALIGNMENT_LEFT, -1, head); ic(e[0], Vector2(x - 46, b.y), 34, c); x -= 74; x -= key(Vector2(x - 26, b.y), Inp.label(e[2]), 15, Color(0.8, 0.8, 0.76)) + 18
func _coach(S: Vector2) -> void:
	if Coach.cur == "" or Coach.a <= 0.01: return
	var e := Coach.row(); var t: String = e[3] if Inp.touch else e[1]; var a := Coach.a; var ks: Array = [] if Inp.touch else ["up"] if e[0] == "move" and not Inp.mouse_aim else e[2]; var w := body.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 72 + ks.size() * 52; var y := S.y * 0.70; var x := S.x / 2 - w / 2
	plate(Rect2(x, y - 34, w, 68), Color(0.05, 0.06, 0.06, 0.82 * a), 10, Color(GREEN if Coach.done() else ORANGE, a), 3); x += 26
	for k in ks: x += key(Vector2(x, y), Inp.label(k), 22, YELLOW) + 8
	text(Vector2(x + 6, y + 11), t, 30, Color(GREEN if Coach.done() else INK, a))
func _medal(S: Vector2) -> void:
	if _medals.is_empty() or _md <= 0: return
	var f: Dictionary = _medals[0]; var a := clampf(minf(_md * 4, (4.0 - _md) * 3), 0, 1); var r := Rect2(S.x / 2 - 260, S.y - 250 + 40 * (1 - a), 520, 92); plate(r, Color(0.09, 0.075, 0.04, 0.94 * a), 12, Color(YELLOW, a), 3); ic(f.icon, r.position + Vector2(52, 46), 54, Color(YELLOW, a)); text(r.position + Vector2(100, 32), "MEDAL EARNED      +%d SCRAP" % f.pay, 18, Color(YELLOW, a)); text(r.position + Vector2(100, 62), f.name, 32, Color(INK, a), HORIZONTAL_ALIGNMENT_LEFT, -1, head); text(r.position + Vector2(100, 83), f.desc, 17, Color(0.8, 0.8, 0.75, a))
func _proj(w: Vector3): var c := G.cam.camera; return null if c.is_position_behind(w) else (c.unproject_position(w) - position) / scale.x
func _world(S: Vector2, m: Mission, p: Player) -> void:
	for b in Barricade.all:
		if b.up() and (b.hp < b.max_hp * 0.98 or b.hurt > 0) and b.global_position.distance_to(p.global_position) < 30: var bq = _proj(b.global_position + Vector3.UP * 1.9); if bq: bar(Rect2(bq.x - 36, bq.y, 72, 7), b.hp / b.max_hp, YELLOW)
	for z in Zombie.all:      # what each one knows: filling mark while it wonders, red when it has you
		if z.horde or z.hunt or (z.aware < 0.12 and z.shout <= 0) or z.global_position.distance_to(p.global_position) > 26: continue
		if z.alerted and z.shout <= 0: continue
		var zq = _proj(z.global_position + Vector3.UP * (z.body_h + 0.75))
		if zq: text(zq - Vector2(30, 0), "!" if z.alerted else "?", 46 if z.alerted else 36, Color(RED, 1) if z.alerted else Color(YELLOW.lerp(ORANGE, z.aware), 0.45 + 0.55 * z.aware), HORIZONTAL_ALIGNMENT_CENTER, 60, head)
	for z in Zombie.all:
		if z.hp >= z.max_hp and not z.def.has("label"): continue
		if z.global_position.distance_to(p.global_position) > 30: continue
		var q = _proj(z.global_position + Vector3.UP * (z.body_h + 0.35))
		if q == null: continue
		var w := 90.0 if z.big else 46.0; bar(Rect2(q.x - w / 2, q.y, w, 7), z.hp / z.max_hp, RED)
		if z.def.has("label"): text(Vector2(q.x - 70, q.y - 5), z.def.label, 16, ORANGE, HORIZONTAL_ALIGNMENT_CENTER, 140)
	for n in _nums:
		var q = _proj(n.p + Vector3.UP * (0.7 - n.a) * 1.6)
		if q: text(q - Vector2(60, 0), n.t + ("!" if n.c else ""), 36 if n.c else 23, Color(YELLOW if n.c else INK, clampf(n.a * 3, 0, 1)), HORIZONTAL_ALIGNMENT_CENTER, 120, head)
	if p.point:
		var q = _proj(p.point.global_position + Vector3.UP * 2.1)
		if q:
			q = q.clamp(Vector2(220, 260), S - Vector2(220, 220)); draw_circle(q, 34, Color(0, 0, 0, 0.7)); draw_arc(q, 31, 0, TAU, 48, Color(1, 1, 1, 0.25), 5, true); draw_arc(q, 31, -PI / 2, -PI / 2 + TAU * p.use_k(), 48, ORANGE, 6, true); ic(p.point.icon, q, 36)
			text(q + Vector2(-200, 62), ("" if Inp.touch else "HOLD %s   " % Inp.label("use")) + p.point.prompt, 22, INK, HORIZONTAL_ALIGNMENT_CENTER, 400)
	elif m.waypoint != null:
		var d := G.flat_dist(m.waypoint, p.global_position); var q = _proj(m.waypoint + Vector3.UP * 2.4); var mid := S / 2; var bx := Rect2(90, 230, S.x - 180, S.y - 470)
		if q == null: q = mid * 2 - (G.cam.camera.unproject_position(m.waypoint) - position) / scale.x
		if not bx.has_point(q): var v: Vector2 = (q - mid).normalized(); var k := minf(bx.size.x / 2 / maxf(absf(v.x), 0.001), bx.size.y / 2 / maxf(absf(v.y), 0.001)); q = mid + v * k; draw_colored_polygon(PackedVector2Array([q + v * 46, q + v.rotated(0.5) * 33, q + v.rotated(-0.5) * 33]), ORANGE)
		draw_circle(q, 26, Color(0, 0, 0, 0.6)); draw_arc(q, 26, 0, TAU, 40, ORANGE, 3, true); ic(m.way_icon, q, 30, ORANGE); text(q + Vector2(-50, 48), "%d m" % roundi(d), 20, INK, HORIZONTAL_ALIGNMENT_CENTER, 100)
func _banner(_s: Vector2) -> void:
	if _bt <= 0: return
	var S := full.end; var a := clampf(minf(_bt * 3, (_bd - _bt) * 6), 0, 1); var y := S.y * 0.3; var g := Color(0, 0, 0, 0.6 * a)
	draw_polygon(PackedVector2Array([Vector2(0, y - 52), Vector2(S.x / 2, y - 52), Vector2(S.x / 2, y + 22), Vector2(0, y + 22)]), PackedColorArray([Color(0, 0, 0, 0), g, g, Color(0, 0, 0, 0)])); draw_polygon(PackedVector2Array([Vector2(S.x / 2, y - 52), Vector2(S.x, y - 52), Vector2(S.x, y + 22), Vector2(S.x / 2, y + 22)]), PackedColorArray([g, Color(0, 0, 0, 0), Color(0, 0, 0, 0), g]))
	text(Vector2(0, y + 8), _ban, 62, Color(_bc, a), HORIZONTAL_ALIGNMENT_CENTER, S.x, head)
func _toast(S: Vector2) -> void:
	var y := 300.0
	for t in _toasts: var a := clampf(t.a * 2, 0, 1); var w := body.get_string_size(t.t, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 62; draw_rect(Rect2(S.x - 32 - w, y, w, 36), Color(0, 0, 0, 0.5 * a)); draw_rect(Rect2(S.x - 35, y, 3, 36), Color(t.c, a)); if t.i != "": ic(t.i, Vector2(S.x - 12 - w, y + 18), 24, Color(t.c, a)); text(Vector2(S.x - w + 4, y + 26), t.t, 21, Color(t.c, a)); y += 41
func _cross(p: Player) -> void:
	var q := get_local_mouse_position(); var g: float = 9 + p.bloom * 14 + p.def().spread * 0.8
	if p.ads: g *= 0.6
	for v in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: draw_line(q + v * g, q + v * (g + 12), Color(0, 0, 0, 0.7), 5); draw_line(q + v * g, q + v * (g + 12), INK, 2.5)
	draw_circle(q, 2.5, ORANGE)
	if p.reloading > 0: draw_arc(q, 30, -PI / 2, -PI / 2 + TAU * (1 - p.reloading / p.reload_time()), 40, ORANGE, 4, true)
