class_name Touch extends Control
## Two-thumb controls: floating move stick on the left, aim-and-fire stick on the right, round action buttons.
var _mid := -1; var _aid := -1; var _mo := Vector2.ZERO; var _ao := Vector2.ZERO; var _mp := Vector2.ZERO; var _ap := Vector2.ZERO; var _held := {}
const B := [["reload", "anticlockwise-rotation", Vector2(-460, -110), 56], ["melee", "bowie-knife", Vector2(-480, -260), 56], ["dodge", "dodge", Vector2(-110, -420), 58], ["medkit", "first-aid-kit", Vector2(-300, -440), 48], ["pause", "pause-button", Vector2(-360, -0.0), 38], ["sneak", "person", Vector2(-620, -110), 48]]
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE
func fire_c() -> Vector2: return size + Vector2(-230, -220)
func use_c() -> Vector2: return Vector2(size.x * 0.5 + 180, size.y - 150)
func weapon_rect() -> Rect2: return Rect2(size.x * 0.5 - 300, size.y - 130, 290, 104)
func at(b: Array) -> Vector2: return Vector2(size.x - 350, 70) if b[0] == "pause" else size + b[2]
func _process(_d: float) -> void:
	visible = Inp.touch
	if visible: queue_redraw()
	elif _mid != -1 or _aid != -1 or not _held.is_empty(): _mid = -1; _aid = -1; _held.clear(); Inp.clear()
func _input(e: InputEvent) -> void:
	if not (e is InputEventScreenTouch or e is InputEventScreenDrag) or not G.playing(): return
	var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * e.position
	if e is InputEventScreenTouch:
		if e.pressed:
			for b in B: if p.distance_to(at(b)) < b[3] + 12: Inp.q[b[0]] = true; return
			if G.player.point and p.distance_to(use_c()) < 75: _held[e.index] = "use"; Inp.t_use = true
			elif weapon_rect().has_point(p): Inp.q["switch"] = true
			elif p.x < size.x * 0.42 and _mid < 0: _mid = e.index; _mo = p; _mp = p
			elif p.distance_to(fire_c()) < 170 and _aid < 0: _aid = e.index; _ao = fire_c(); _ap = p; _aim()
		elif e.index == _mid: _mid = -1; Inp.t_move = Vector2.ZERO; Inp.t_sprint = false
		elif e.index == _aid: _aid = -1; Inp.t_fire = false; Inp.t_aim = Vector2.ZERO
		elif _held.has(e.index): _held.erase(e.index); Inp.t_use = false
	elif e.index == _mid: _mp = p; var v := (p - _mo) / 100; Inp.t_move = v.limit_length(1) if v.length() > 0.15 else Vector2.ZERO; Inp.t_sprint = v.length() > 1.45
	elif e.index == _aid: _ap = p; _aim()
func _aim() -> void: var v := (_ap - _ao) / 95; Inp.t_aim = v.limit_length(1); Inp.t_fire = true
func _draw() -> void:
	if G.player == null or not is_instance_valid(G.player) or G.player.hidden_: return
	var h: Hud = get_parent(); var o := _mo if _mid >= 0 else Vector2(250, size.y - 240); draw_circle(o, 118, Color(0, 0, 0, 0.25)); draw_arc(o, 118, 0, TAU, 64, ORANGE_ if Inp.t_sprint else Color(1, 1, 1, 0.35), 5, true); draw_circle(o + (_mp - o).limit_length(95) if _mid >= 0 else o, 52, Color(0.85, 0.88, 0.88, 0.55))
	var f := fire_c(); draw_circle(f, 112, Color(0.1, 0.12, 0.13, 0.65)); draw_arc(f, 112, 0, TAU, 64, ORANGE_, 6, true); draw_circle(f + ((_ap - f).limit_length(80) if _aid >= 0 else Vector2.ZERO), 58, Color(1, 0.6, 0.2, 0.35)); _ic(h, "bullets", f, 84)
	for b in B: draw_circle(at(b), b[3], Color(0.5, 0.28, 0.06, 0.85) if (b[0] == "sneak" and G.player.sneak) or (b[0] == "melee" and G.player.held) else Color(0.1, 0.12, 0.13, 0.7)); draw_arc(at(b), b[3], 0, TAU, 40, Color(1, 1, 1, 0.3), 3, true); _ic(h, b[1], at(b), b[3] * 1.15)
	if G.player.point: var u := use_c(); draw_circle(u, 62, Color(0.5, 0.28, 0.06, 0.85)); draw_arc(u, 62, 0, TAU, 40, ORANGE_, 5, true); _ic(h, "hand", u, 70)
const ORANGE_ := Color(1, 0.7, 0.3, 0.85)
func _ic(h: Hud, n: String, c: Vector2, s: float) -> void: draw_texture_rect(h.icon(n), Rect2(c - Vector2(s, s) / 2, Vector2(s, s)), false, Color(1, 0.96, 0.88, 0.95))
