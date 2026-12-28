class_name Chart extends Control
## The round map in the top right corner. Dhira is the arrow in the middle, the way ahead is up. Only trails near places Dhira has seen are drawn.
const R := 82.0; const PX := 0.92 # pixels for one metre
const TONE := {"start": Color(1.0, 0.95, 0.8), "camp": Color(0.95, 0.25, 0.15), "treasure": Color(1.0, 0.80, 0.25), "fruit": Color(1.0, 0.62, 0.15), "pool": Color(0.35, 0.80, 0.95), "stones": Color(0.75, 0.78, 0.80), "free": Color(0.45, 0.95, 0.35)}
var hunt: Hunt; var disc: Control; var land: ColorRect; var top: Control
func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; set_anchors_preset(PRESET_TOP_RIGHT); position = Vector2(-104, 102) + Vector2(get_parent().size.x, 0)
	disc = Control.new(); disc.mouse_filter = MOUSE_FILTER_IGNORE; disc.clip_children = CanvasItem.CLIP_CHILDREN_ONLY; disc.draw.connect(func(): disc.draw_circle(Vector2.ZERO, R, Color.WHITE)); add_child(disc)
	land = back(Vector2(R, R) * 2.0); land.position = -Vector2(R, R); disc.add_child(land); var ways := Control.new(); ways.mouse_filter = MOUSE_FILTER_IGNORE; disc.add_child(ways); ways.draw.connect(func(): paint(ways, hunt, Vector2.ZERO, hunt._pos(), hunt.d.yaw, PX, R + 20.0, 0.62)); top = Control.new(); top.mouse_filter = MOUSE_FILTER_IGNORE; add_child(top); top.draw.connect(_rim); set_meta("ways", ways)
static func back(s: Vector2) -> ColorRect: var c := ColorRect.new(); c.size = s; c.mouse_filter = MOUSE_FILTER_IGNORE; var m := ShaderMaterial.new(); m.shader = load("res://shaders/map.gdshader"); c.material = m; return c
static func lay(m: ShaderMaterial, mid: Vector2, yaw: float, wide: Vector2) -> void: m.set_shader_parameter("mid", mid); m.set_shader_parameter("yaw", yaw); m.set_shader_parameter("wide", wide)
var beat := 0.0
func _process(dt: float) -> void:
	beat -= dt; if beat > 0.0 or hunt == null: return
	beat = 0.05; lay(land.material, hunt._pos(), hunt.d.yaw, Vector2.ONE * R * 2.0 / PX); get_meta("ways").queue_redraw(); top.queue_redraw()
static func spot_(p: Vector2, mid: Vector2, world: Vector2, yaw: float, px: float) -> Vector2: return mid + (p - world).rotated(yaw) * px
static func paint(c: Control, h: Hunt, mid: Vector2, world: Vector2, yaw: float, px: float, reach: float, icon: float) -> void:
	var a := Vector2i(((world - Vector2.ONE * (reach / px + 40.0)) / Wild.C).floor()); var b := Vector2i(((world + Vector2.ONE * (reach / px + 40.0)) / Wild.C).ceil()); var seen: Dictionary = Bag.wild.seen; var f := ThemeDB.fallback_font; var hints := {}
	for pass_ in 2:
		for i in range(a.x, b.x + 1): for j in range(a.y, b.y + 1): for s: Vector2i in [Vector2i(1, 0), Vector2i(0, -1)]: _way(c, Vector2i(i, j), Vector2i(i, j) + s, seen, hints, mid, world, yaw, px, pass_)
	if h.line.size() > 1 and h.state != "fight": # the way to the next camp, golden
		var g := PackedVector2Array(); for i in range(h._on_line(), h.line.size()): g.append(spot_(h.line[i], mid, world, yaw, px))
		if g.size() > 1: c.draw_polyline(g, Color(1.0, 0.82, 0.25), 3.5 * maxf(icon, 0.8), true)
	for k: Vector2i in seen: if Vector2(k - a).x >= -1 and k.x <= b.x + 1 and k.y >= a.y - 1 and k.y <= b.y + 1: mark(c, Wild.kind(k), Bag.wild.done.has(k), spot_(Wild.spot(k), mid, world, yaw, px), icon)
	for k: Vector2i in hints:
		if seen.has(k): continue
		var p := spot_(Wild.spot(k), mid, world, yaw, px)
		if h.wanted(k) and not h.way.is_empty() and k == h.way[-1]: mark(c, "camp", false, p, icon)
		else: c.draw_circle(p, 9.0 * icon, Color(0.05, 0.10, 0.06, 0.85)); c.draw_string(f, p + Vector2(-12, 6.5) * Vector2(1, icon), "?", HORIZONTAL_ALIGNMENT_CENTER, 24, int(19 * maxf(icon, 0.7)), Color(0.9, 0.95, 0.8, 0.9))
	for e in h.foes: if is_instance_valid(e) and e.state != "gone": c.draw_circle(spot_(Vector2(e.global_position.x, e.global_position.z), mid, world, yaw, px), 4.0, Color(1.0, 0.15, 0.10))
static func _way(c: Control, k: Vector2i, n: Vector2i, seen: Dictionary, hints: Dictionary, mid: Vector2, world: Vector2, yaw: float, px: float, pass_: int) -> void:
	if not Wild.linked(k, n) or not (seen.has(k) or seen.has(n)): return
	hints[k] = 1; hints[n] = 1; var t := Wild.trail(k, n); var g := PackedVector2Array(); for q in range(0, t.size(), 4): g.append(spot_(t[q], mid, world, yaw, px))
	c.draw_polyline(g, Color(0.10, 0.09, 0.04, 0.8) if pass_ == 0 else Color(0.86, 0.76, 0.52), 7.0 if pass_ == 0 else 3.5, true)
static func mark(c: Control, kind: String, done: bool, p: Vector2, s: float) -> void: # one small picture for each kind of place
	var t: Color = TONE["free" if done and kind == "camp" else kind]; var r := 15.0 * s; c.draw_circle(p, r + 2.0, Color(0.06, 0.05, 0.03, 0.95)); c.draw_circle(p, r, t.darkened(0.25 if not done or kind == "camp" else 0.6)); var w := Color(1, 1, 1, 0.95 if not done or kind == "camp" else 0.5); var q := r * 0.55
	match kind:
		"camp": c.draw_line(p + Vector2(-q * 0.6, q * 1.1), p + Vector2(-q * 0.6, -q * 1.1), w, 2.0 * s + 0.6); c.draw_colored_polygon(PackedVector2Array([p + Vector2(-q * 0.6, -q * 1.1), p + Vector2(q * 1.1, -q * 0.5), p + Vector2(-q * 0.6, q * 0.15)]), w)
		"treasure": c.draw_rect(Rect2(p - Vector2(q, q * 0.2), Vector2(q * 2.0, q)), w); c.draw_rect(Rect2(p - Vector2(q, q * 0.9), Vector2(q * 2.0, q * 0.5)), w)
		"fruit": c.draw_circle(p + Vector2(0, q * 0.2), q * 0.8, w); c.draw_line(p - Vector2(0, q * 0.5), p + Vector2(q * 0.6, -q * 1.1), w, 2.0 * s + 0.5)
		"pool": for i in 3: c.draw_arc(p + Vector2(0, (i - 1) * q * 0.75 + q * 0.3), q * 0.9, PI * 1.2, PI * 1.8, 8, w, 1.8 * s + 0.6)
		"stones": for i in 3: c.draw_rect(Rect2(p + Vector2((i - 1) * q * 0.75 - q * 0.22, -q * (0.6 + 0.4 * float(i == 1))), Vector2(q * 0.44, q * 1.4)), w)
		_: c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -q * 1.2), p + Vector2(q, -q * 0.2), p + Vector2(-q, -q * 0.2)]), w); c.draw_rect(Rect2(p + Vector2(-q * 0.6, -q * 0.2), Vector2(q * 1.2, q * 1.1)), w)
static func arrow(c: Control, p: Vector2, a: float, s: float) -> void:
	var g := PackedVector2Array(); for q: Vector2 in [Vector2(0, -11), Vector2(8, 9), Vector2(0, 5), Vector2(-8, 9)]: g.append(p + (q * s).rotated(a))
	var o := PackedVector2Array(); for q: Vector2 in [Vector2(0, -15), Vector2(11, 12), Vector2(0, 7), Vector2(-11, 12)]: o.append(p + (q * s).rotated(a))
	c.draw_colored_polygon(o, Color(0.05, 0.05, 0.02)); c.draw_colored_polygon(g, Color(0.35, 1.0, 0.45))
func _rim() -> void:
	top.draw_arc(Vector2.ZERO, R + 1.0, 0, TAU, 72, Color(0.12, 0.08, 0.03, 0.95), 8.0, true); top.draw_arc(Vector2.ZERO, R + 1.0, 0, TAU, 72, Color(0.98, 0.78, 0.4), 3.0, true); var y := hunt.d.yaw; var n := Vector2(0, -1).rotated(y) * (R + 2.0); var f := ThemeDB.fallback_font
	top.draw_circle(n, 11.0, Color(0.12, 0.08, 0.03)); top.draw_string(f, n + Vector2(-12, 6), "N", HORIZONTAL_ALIGNMENT_CENTER, 24, 16, Color(1.0, 0.9, 0.6)); arrow(top, Vector2.ZERO, hunt.d.model.rotation.y * -1.0 + PI + y, 0.8)
	if hunt.way.size() > 0 and hunt.state != "fight": var g := spot_(Wild.spot(hunt.way[-1]), Vector2.ZERO, hunt._pos(), y, PX); if g.length() > R - 14.0: mark(top, "camp", false, g.normalized() * (R - 8.0), 0.72 + 0.08 * sin(Time.get_ticks_msec() * 0.006))
