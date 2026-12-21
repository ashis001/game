class_name Hud extends Control
## The whole in-game display, drawn in one pass: status, objective, map, weapon, prompts, markers, damage numbers.
const RED := Color(0.95, 0.27, 0.2); const ORANGE := Color(1, 0.62, 0.22); const GREEN := Color(0.45, 0.85, 0.4); const YELLOW := Color(1, 0.83, 0.35); const INK := Color(0.93, 0.93, 0.88); const PANEL := Color(0.06, 0.075, 0.08, 0.78)
var slow := 0.0; var _lose := 0.0; var hurt := 0.0; var fade := 0.0; var grade: ShaderMaterial; var touch: Touch
var _lines: Array = []; var _line = null; var _lt := 0.0; var card := ""; var card_a := 0.0; var _toasts: Array = []; var _nums: Array = []; var _ban := ""; var _bc := INK; var _bt := 0.0; var _bd := 1.0; var _hp := 100.0; var _ic := {}; var _box := {}
var body: Font = preload("res://fonts/Oswald.ttf"); var head: Font = preload("res://fonts/BebasNeue-Regular.ttf"); var face: Texture2D = preload("res://ui/portrait.png")
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; touch = Touch.new(); add_child(touch)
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
	hush(); card = ""; _toasts.clear(); _nums.clear(); _ban = ""; _bt = 0; fade = 0; hurt = 0
func _process(dt: float) -> void:
	for a in [_toasts, _nums]:
		for e in a: e.a -= dt
		while not a.is_empty() and a[-1].a <= 0: a.pop_back()
		while not a.is_empty() and a[0].a <= 0: a.pop_front()
	if not get_tree().paused: _speech(dt)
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
		_letterbox(S); _banner(S); _draw_speech(S, S.y - 90)
		if card != "": draw_multiline_string(body, Vector2(S.x * 0.2, S.y * 0.46), card, HORIZONTAL_ALIGNMENT_CENTER, S.x * 0.6, 38, -1, Color(INK, card_a))
		text(Vector2(0, S.y - 22), "HOLD TO SKIP" if Inp.touch else "HOLD SPACE TO SKIP", 22, Color(1, 1, 1, 0.6), HORIZONTAL_ALIGNMENT_RIGHT, S.x - 40); draw_rect(Rect2(S.x - 40 - 170 * G.mission.skip_k, S.y - 14, 170 * G.mission.skip_k, 4), ORANGE); return
	if slow > 0: var sa := minf(slow * 2, 1) * 0.16; draw_rect(Rect2(Vector2.ZERO, S), Color(0.55, 0.05, 0.03, sa))
	_world(S, m, p); _status(p); _extras(S, m, p); _objective(S, m); _map(S, m, p); _weapon(S, p); _banner(S); _toast(S); _draw_speech(S, S.y - 60)
	if Inp.mouse_aim: _cross(p)

func _letterbox(S: Vector2) -> void: draw_rect(Rect2(0, 0, S.x, 64), Color.BLACK); draw_rect(Rect2(0, S.y - 64, S.x, 64), Color.BLACK)
func _status(p: Player) -> void:
	_hp = lerpf(_hp, p.hp, 0.06); plate(Rect2(32, 26, 132, 132), PANEL, 10, GREEN if p.hp > p.max_hp * 0.35 else RED, 3); draw_texture_rect(face, Rect2(37, 31, 122, 122), false)
	plate(Rect2(174, 26, 340, 92)); ic("heart-plus", Vector2(198, 50), 28, GREEN); bar(Rect2(220, 38, 210, 24), p.hp / p.max_hp, GREEN if p.hp > p.max_hp * 0.35 else RED, _hp / p.max_hp); text(Vector2(436, 59), "%d/%d" % [ceili(p.hp), p.max_hp], 22)
	ic("sprint", Vector2(198, 78), 22, YELLOW); bar(Rect2(220, 72, 210, 12), p.stamina / 100, YELLOW); text(Vector2(188, 110), "LV. %d" % Save.d.level, 22, YELLOW); bar(Rect2(250, 98, 180, 7), float(Save.d.xp) / Save.need(), ORANGE)
	var r: Dictionary = Save.d.res; var x := 174.0
	for e in [["jerrycan", G.mission.carried, RED], ["wrench", r.scrap, INK], ["bullets", r.ammo, YELLOW], ["first-aid-kit", Save.d.medkits, GREEN]]: plate(Rect2(x, 126, 80, 38), Color(0, 0, 0, 0.5), 6, Color(1, 1, 1, 0.06), 1); ic(e[0], Vector2(x + 20, 145), 26, e[2]); text(Vector2(x + 37, 154), str(e[1]), 23); x += 86.6
## Running power-ups, stealth state and the way out of a grab.
func _extras(S: Vector2, m: Mission, p: Player) -> void:
	var x := 34.0
	for k in m.powers: var d: Dictionary = Defs.POWER[k]; plate(Rect2(x, 176, 190, 44), Color(0, 0, 0, 0.6), 8, d.c, 2); ic(d.icon, Vector2(x + 24, 198), 32, d.c); bar(Rect2(x + 48, 192, 130, 12), m.powers[k] / d.time, d.c); x += 198
	if p.sneak:
		var seen := false; var close := false
		for z in Zombie.all: seen = seen or (z.alerted and not z.horde); close = close or z.aware > 0.25
		var c := RED if seen else YELLOW if close else GREEN; var sy := S.y - (190 if Inp.touch else 60); plate(Rect2(S.x / 2 - 90, sy, 180, 38), Color(0, 0, 0, 0.6), 8, c, 2); text(Vector2(S.x / 2 - 90, sy + 27), "SPOTTED" if seen else "CAREFUL" if close else "HIDDEN", 24, c, HORIZONTAL_ALIGNMENT_CENTER, 180)
	if p.held:
		var q = _proj(p.global_position + Vector3.UP * 2.5)
		if q: var b := 1.0 + 0.08 * sin(Time.get_ticks_msec() * 0.02); plate(Rect2(q.x - 150 * b, q.y - 34 * b, 300 * b, 52 * b), Color(0.4, 0.04, 0.02, 0.85), 8, RED, 3); text(Vector2(q.x - 150, q.y + 3), "GRABBED!  " + ("TAP THE KNIFE" if Inp.touch else "PRESS F" if Inp.mouse_aim else "PRESS R3 OR B"), 28, INK, HORIZONTAL_ALIGNMENT_CENTER, 300, head)
func _objective(S: Vector2, m: Mission) -> void:
	var c := S.x / 2; plate(Rect2(c - 300, 22, 600, 84 if m.wave_text == "" else 112)); plate(Rect2(c - 270, 12, 540, 42), Color(0.16, 0.18, 0.18, 0.96), 6); text(Vector2(c - 270, 45), m.def.title, 34, YELLOW, HORIZONTAL_ALIGNMENT_CENTER, 540, head); text(Vector2(c - 330, 87), m.objective, 24, INK, HORIZONTAL_ALIGNMENT_CENTER, 660)
	if m.wave_text != "": text(Vector2(c - 290, 120), m.wave_text, 23, RED if G.director.active else GREEN, HORIZONTAL_ALIGNMENT_CENTER, 580)
	if m.phase in [Mission.P.ARRIVAL, Mission.P.DEPART]: return
	var y := 150.0 if m.wave_text != "" else 122.0; var tr := G.train
	if tr.fuel > 0: ic("steam-locomotive", Vector2(c - 228, y + 9), 30, ORANGE); bar(Rect2(c - 206, y, 420, 18), tr.pressure, ORANGE); text(Vector2(c - 206, y + 16), m.def.get("meter", "ENGINE PRESSURE"), 16, INK, HORIZONTAL_ALIGNMENT_CENTER, 420); y += 28
	if is_instance_valid(m.boss) and m.boss.alive(): text(Vector2(0, 236), "THE STOKER", 30, ORANGE, HORIZONTAL_ALIGNMENT_CENTER, S.x, head); bar(Rect2(c - 330, 246, 660, 16), m.boss.hp / m.boss.max_hp, RED)
	var recent := Time.get_ticks_msec() / 1000.0 - tr.last_hurt < 0.4
	ic("shield", Vector2(c - 228, y + 10), 26, RED if recent else GREEN); var w := 420.0 / tr.cars.size()
	for i in tr.cars.size(): var k := tr.cars[i].hp / tr.cars[i].max_hp; bar(Rect2(c - 206 + w * i, y, w - 4, 22), k, GREEN if k > 0.5 else ORANGE if k > 0.25 else RED); text(Vector2(c - 206 + w * i, y + 18), ["ENGINE", "TANK", "STORE", "SHOP", "TURRET"][i], 16, INK, HORIZONTAL_ALIGNMENT_CENTER, w - 4)
func map_c() -> Vector2: return Vector2(size.x - 160, 160)
func _map(S: Vector2, m: Mission, p: Player) -> void:
	var c := map_c(); var R := 132.0; draw_circle(c, R + 7, Color(0.3, 0.34, 0.35, 0.95)); draw_circle(c, R, Color(0.075, 0.105, 0.11, 0.95))
	var f := G.cam.flat_forward(); var r := f.cross(Vector3.UP); var k := R / 42.0
	var at := func(w: Vector3) -> Vector2: var d := w - p.global_position; return Vector2(d.dot(r), -d.dot(f)) * k
	for i in range(-2, 3): var h := sqrt(maxf(0, R * R - i * 52.0 * i * 52.0)); draw_line(c + Vector2(i * 52, -h), c + Vector2(i * 52, h), Color(0.5, 0.7, 0.7, 0.1)); draw_line(c + Vector2(-h, i * 52), c + Vector2(h, i * 52), Color(0.5, 0.7, 0.7, 0.1))
	for car in G.train.cars:
		var fr: Vector3 = car.global_basis.z * (car.length / 2 - 0.4); var a: Vector2 = at.call(car.global_position - fr); var b: Vector2 = at.call(car.global_position + fr); var col := GREEN if car.hp > car.max_hp * 0.5 else ORANGE if not car.dead else RED; var pr := PackedVector2Array()
		for i in 9: var q := a.lerp(b, i / 8.0); if q.length() < R - 4: pr.append(c + q)
		if pr.size() > 1: draw_polyline(pr, Color(0, 0, 0, 0.6), 13); draw_polyline(pr, RED if car.hurt > 0 else col.darkened(0.15), 9)
	for q in Point.all:
		if q.icon == "wooden-crate" and q.ok(): var o: Vector2 = at.call(q.global_position); if o.length() < R - 8: draw_rect(Rect2(c + o - Vector2(3, 3), Vector2(6, 6)), Color(1, 0.8, 0.4, 0.8))
	for z in Zombie.all: var o: Vector2 = at.call(z.global_position); if o.length() < R - 5: draw_circle(c + o, 5 if z.big or z.kind == "screamer" else 3.4, RED)
	if m.waypoint != null: var o: Vector2 = at.call(m.waypoint); ic(m.way_icon, c + o.limit_length(R - 10), 26, ORANGE)
	var a2 := Vector2(p.aim.dot(r), -p.aim.dot(f)); draw_colored_polygon(PackedVector2Array([c, c + a2.rotated(0.35) * 42, c + a2.rotated(-0.35) * 42]), Color(1, 0.85, 0.35, 0.25)); draw_colored_polygon(PackedVector2Array([c + a2 * 12, c + a2.rotated(2.5) * 9, c + a2.rotated(-2.5) * 9]), YELLOW); draw_arc(c, R + 3, 0, TAU, 64, Color(0.05, 0.06, 0.06, 0.9), 3, true)
func _weapon(S: Vector2, p: Player) -> void:
	var d := p.def(); var r := Rect2(S.x - 330, S.y - 150, 298, 118)
	if Inp.touch: r = touch.weapon_rect()
	plate(r); draw_texture_rect(icon(d.icon), Rect2(r.position + Vector2(6, 22 if not Inp.touch else 14), Vector2(112, 56)), false, INK); text(r.position + Vector2(126, 60), str(p.mags[p.w]), 52, RED if p.mags[p.w] <= p.mag(p.w) * 0.25 else INK, HORIZONTAL_ALIGNMENT_LEFT, -1, head); text(r.position + Vector2(180, 58), "/ " + ("INF" if d.get("free", false) else str(Save.d.res.ammo)), 26, Color(0.75, 0.75, 0.7)); text(r.position + Vector2(14, r.size.y - 12), d.name, 20, YELLOW)
	if p.reloading > 0: bar(Rect2(r.position + Vector2(112, 68), Vector2(160, 10)), 1 - p.reloading / (d.reload * (1 - 0.12 * Save.d.wreload)), ORANGE)
	if not Inp.touch and Inp.mouse_aim:
		var hint := "WASD move   SHIFT sprint   SPACE dodge   E use   R reload   Q weapon   F melee   C sneak   H medkit"; var a := clampf(26 - (Time.get_ticks_msec() / 1000.0 - G.mission.started), 0, 1) * 0.8
		if a > 0: text(Vector2(32, S.y - 34), hint, 20, Color(1, 1, 1, a))
	elif not Inp.touch: var a := clampf(26 - (Time.get_ticks_msec() / 1000.0 - G.mission.started), 0, 1) * 0.8; if a > 0: text(Vector2(32, S.y - 34), "RT fire   LT aim   A use   B dodge   X reload   Y weapon   R3 melee   LB sneak   D-pad up medkit", 20, Color(1, 1, 1, a))
func _proj(w: Vector3): var c := G.cam.camera; return null if c.is_position_behind(w) else c.unproject_position(w)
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
			text(q + Vector2(-200, 62), ("HOLD E   " if Inp.mouse_aim else "HOLD A   " if not Inp.touch else "") + p.point.prompt, 22, INK, HORIZONTAL_ALIGNMENT_CENTER, 400)
	elif m.waypoint != null:
		var d := G.flat_dist(m.waypoint, p.global_position); var q = _proj(m.waypoint + Vector3.UP * 2.4); var mid := S / 2; var bx := Rect2(90, 220, S.x - 180, S.y - 440)
		if q == null: q = mid * 2 - G.cam.camera.unproject_position(m.waypoint)
		if not bx.has_point(q): var v: Vector2 = (q - mid).normalized(); var k := minf(bx.size.x / 2 / maxf(absf(v.x), 0.001), bx.size.y / 2 / maxf(absf(v.y), 0.001)); q = mid + v * k; draw_colored_polygon(PackedVector2Array([q + v * 46, q + v.rotated(0.5) * 33, q + v.rotated(-0.5) * 33]), ORANGE)
		draw_circle(q, 26, Color(0, 0, 0, 0.6)); draw_arc(q, 26, 0, TAU, 40, ORANGE, 3, true); ic(m.way_icon, q, 30, ORANGE); text(q + Vector2(-50, 48), "%d m" % roundi(d), 20, INK, HORIZONTAL_ALIGNMENT_CENTER, 100)
func _banner(S: Vector2) -> void:
	if _bt <= 0: return
	var a := clampf(minf(_bt * 3, (_bd - _bt) * 6), 0, 1); var y := S.y * 0.3; var g := Color(0, 0, 0, 0.6 * a)
	draw_polygon(PackedVector2Array([Vector2(0, y - 52), Vector2(S.x / 2, y - 52), Vector2(S.x / 2, y + 22), Vector2(0, y + 22)]), PackedColorArray([Color(0, 0, 0, 0), g, g, Color(0, 0, 0, 0)])); draw_polygon(PackedVector2Array([Vector2(S.x / 2, y - 52), Vector2(S.x, y - 52), Vector2(S.x, y + 22), Vector2(S.x / 2, y + 22)]), PackedColorArray([g, Color(0, 0, 0, 0), Color(0, 0, 0, 0), g]))
	text(Vector2(0, y + 8), _ban, 62, Color(_bc, a), HORIZONTAL_ALIGNMENT_CENTER, S.x, head)
func _toast(S: Vector2) -> void:
	var y := 340.0
	for t in _toasts: var a := clampf(t.a * 2, 0, 1); var w := body.get_string_size(t.t, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x + 62; draw_rect(Rect2(S.x - 32 - w, y, w, 36), Color(0, 0, 0, 0.5 * a)); draw_rect(Rect2(S.x - 35, y, 3, 36), Color(t.c, a)); if t.i != "": ic(t.i, Vector2(S.x - 12 - w, y + 18), 24, Color(t.c, a)); text(Vector2(S.x - w + 4, y + 26), t.t, 21, Color(t.c, a)); y += 41
func _cross(p: Player) -> void:
	var q := get_local_mouse_position(); var g: float = 9 + p.bloom * 14 + p.def().spread * 0.8
	if p.ads: g *= 0.6
	for v in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: draw_line(q + v * g, q + v * (g + 12), Color(0, 0, 0, 0.7), 5); draw_line(q + v * g, q + v * (g + 12), INK, 2.5)
	draw_circle(q, 2.5, ORANGE)
	if p.reloading > 0: draw_arc(q, 30, -PI / 2, -PI / 2 + TAU * (1 - p.reloading / p.def().reload), 40, ORANGE, 4, true)
