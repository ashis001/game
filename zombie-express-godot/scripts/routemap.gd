class_name RouteMap extends Control
## The valley drawn as an old survey sheet, with the line and its stops. Stops are real buttons, so keys, pad and touch all work.
signal picked(i: int)
var sel := 0; var dots: Array[Button] = []; var _t := 0.0; var _hills: Array = []; var head: Font = preload("res://fonts/BebasNeue-Regular.ttf"); var body: Font = preload("res://fonts/Oswald.ttf")
const LINE := [Vector2(0.02, 0.74), Vector2(0.13, 0.62), Vector2(0.21, 0.42), Vector2(0.29, 0.30), Vector2(0.33, 0.48), Vector2(0.25, 0.80), Vector2(0.36, 0.74), Vector2(0.47, 0.60), Vector2(0.55, 0.42), Vector2(0.63, 0.34), Vector2(0.71, 0.44), Vector2(0.80, 0.58)]
func _ready() -> void:
	clip_contents = true
	var g := RandomNumberGenerator.new(); g.seed = 7
	for i in 13: _hills.append([Vector2(g.randf_range(0.03, 0.74), g.randf_range(0.06, 0.95)), g.randf_range(0.05, 0.13), g.randf() * TAU])
	for i in Defs.M.size():
		var b := Button.new(); b.flat = true; b.custom_minimum_size = Vector2(64, 64); b.size = Vector2(64, 64); for s in ["normal", "hover", "pressed", "disabled", "focus"]: b.add_theme_stylebox_override(s, StyleBoxEmpty.new())
		b.disabled = not Save.open(i); b.focus_entered.connect(func(): pick(i)); b.mouse_entered.connect(func(): if not b.disabled: b.grab_focus()); b.pressed.connect(func(): pick(i)); add_child(b); dots.append(b)
func pick(i: int) -> void: if sel != i: sel = i; Sfx.ui("click", 0.4); picked.emit(i)
func at(p: Vector2) -> Vector2: return p * size
func _process(dt: float) -> void:
	_t += dt; queue_redraw()
	for i in dots.size(): dots[i].position = at(Defs.M[i].map) - Vector2(32, 32)
func _smooth(a: Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in a.size() - 1:
		var p0: Vector2 = a[maxi(i - 1, 0)]; var p1: Vector2 = a[i]; var p2: Vector2 = a[i + 1]; var p3: Vector2 = a[mini(i + 2, a.size() - 1)]
		for k in 10: o.append(at(p1.cubic_interpolate(p2, p0, p3, k / 10.0)))
	o.append(at(a[-1])); return o
func _draw() -> void:
	var paper := Color(0.145, 0.16, 0.145); draw_rect(Rect2(Vector2.ZERO, size), paper); var ink := Color(0.62, 0.62, 0.52, 0.16)
	for h in _hills:
		for r in 5:
			var pts := PackedVector2Array()
			for k in 41: var a := k / 40.0 * TAU; var rr: float = h[1] * size.x * (0.35 + r * 0.22) * (1 + 0.16 * sin(a * 3 + h[2]) + 0.09 * sin(a * 5 + h[2] * 2)); pts.append(at(h[0]) + Vector2(cos(a), sin(a) * 0.62) * rr)
			draw_polyline(pts, ink, 1.5, true)
	for i in 9: draw_line(Vector2(size.x * i / 8.0, 0), Vector2(size.x * i / 8.0, size.y), Color(1, 1, 1, 0.025), 1); draw_line(Vector2(0, size.y * i / 8.0), Vector2(size.x, size.y * i / 8.0), Color(1, 1, 1, 0.025), 1)
	var sea := PackedVector2Array([Vector2(size.x, 0)]); var shore := PackedVector2Array()
	for k in 31: var y := k / 30.0; shore.append(at(Vector2(0.845 + 0.018 * sin(y * 9) + 0.012 * sin(y * 23 + 1), y)))
	sea.append_array(shore); sea.append(size); draw_colored_polygon(sea, Color(0.10, 0.17, 0.19)); draw_polyline(shore, Color(0.65, 0.7, 0.6, 0.5), 2.5, true)
	for r in range(1, 4):
		var s2 := PackedVector2Array()
		for p in shore: s2.append(p + Vector2(r * 13, 0))
		draw_polyline(s2, Color(0.6, 0.75, 0.75, 0.16 / r), 1.5, true)
	draw_polyline(_smooth([Vector2(0.40, 0.0), Vector2(0.44, 0.22), Vector2(0.50, 0.42), Vector2(0.48, 0.64), Vector2(0.58, 0.82), Vector2(0.72, 0.86), Vector2(0.86, 0.93)]), Color(0.16, 0.27, 0.30), 9, true)
	var ln := _smooth(LINE); draw_polyline(ln, Color(0.04, 0.045, 0.04), 8, true); draw_polyline(ln, Color(0.72, 0.68, 0.56, 0.75), 3, true)
	for i in range(0, ln.size() - 1, 1): var d := (ln[i + 1] - ln[i]).normalized().orthogonal() * 6; draw_line(ln[i] - d, ln[i] + d, Color(0.72, 0.68, 0.56, 0.6), 2)
	for i in Defs.M.size():
		var m: Dictionary = Defs.M[i]; var p := at(m.map); var done: bool = Save.d.completed.has(m.id); var op := Save.open(i); var c := Hud.GREEN if done else Hud.ORANGE if op else Color(0.42, 0.43, 0.4)
		if i == sel: draw_arc(p, 31 + sin(_t * 4) * 2.5, 0, TAU, 40, Hud.YELLOW, 3, true)
		draw_circle(p, 22, Color(0.05, 0.055, 0.05)); draw_circle(p, 18, c.darkened(0.45 if i != sel else 0.2)); draw_arc(p, 20, 0, TAU, 36, c, 3, true); draw_string(head, p + Vector2(-20, 11), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 40, 30, Hud.INK if op else Color(0.6, 0.6, 0.56))
		var w := 240.0; draw_string_outline(body, p + Vector2(-w / 2, 50), m.place, HORIZONTAL_ALIGNMENT_CENTER, w, 21, 6, paper); draw_string(body, p + Vector2(-w / 2, 50), m.place, HORIZONTAL_ALIGNMENT_CENTER, w, 21, Hud.INK if op else Color(0.5, 0.5, 0.47))
		if done: stars(self, p + Vector2(0, 68), int(Save.d.stars.get(m.id, 1)), 9)
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.7, 0.68, 0.55, 0.35), false, 3)
static func stars(ci: CanvasItem, c: Vector2, n: int, r: float) -> void:
	for k in 3:
		var pts := PackedVector2Array(); var o := c + Vector2((k - 1) * r * 2.5, 0)
		for j in 10: var a := -PI / 2 + j * PI / 5; pts.append(o + Vector2(cos(a), sin(a)) * (r if j % 2 == 0 else r * 0.45))
		ci.draw_colored_polygon(pts, Hud.YELLOW if k < n else Color(0.28, 0.29, 0.27))
class Stars extends Control:
	var n := 0; var r := 14.0; var _t := 0.0
	func _ready() -> void: custom_minimum_size = Vector2(r * 8, r * 2.4)
	func _process(dt: float) -> void: _t += dt; queue_redraw()
	func _draw() -> void: RouteMap.stars(self, size / 2, mini(n, int(_t / 0.3)), r)
