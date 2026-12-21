extends CanvasLayer
## World-space UI drawn in one 2D pass (batched, cheap on phones): enemy/hero bars, ult rings, damage numbers,
## reward pop-ups and the placement grid.

var battle
var canvas: Control
var numbers: Array = []    # {pos: Vector3, text, col, t, big}
var _grid := false

func _ready() -> void:
	layer = 1
	canvas = Control.new()
	canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(_draw_all)
	add_child(canvas)

var _grid_pts: Array[Vector3] = []

func show_grid(v: bool) -> void:
	_grid = v
	if v and _grid_pts.is_empty():
		var x := -37.5
		while x <= 37.5:
			var z := -37.5
			while z <= 37.5:
				var p := Vector3(x, 0.2, z)
				if battle.city.can_place(p) == "":
					_grid_pts.append(p)
				z += 2.5
			x += 2.5

func add_number(pos: Vector3, amount: float, col: Color, big: bool) -> void:
	if numbers.size() > 60:
		numbers.pop_front()
	numbers.append({"pos": pos, "text": str(int(round(amount))), "col": col, "t": 0.0, "big": big})

func add_reward(pos: Vector3, amount: int) -> void:
	numbers.append({"pos": pos + Vector3(0, 1.2, 0), "text": "+%d" % amount, "col": Color(0.4, 0.9, 1.0), "t": 0.0, "big": false, "icon": "energy"})

func _process(delta: float) -> void:
	var i := 0
	while i < numbers.size():
		numbers[i]["t"] += delta
		if numbers[i]["t"] > 0.9:
			numbers.remove_at(i)
		else:
			i += 1
	canvas.queue_redraw()

func _draw_all() -> void:
	if battle == null or battle.rig == null:
		return
	var cam: Camera3D = battle.rig.cam
	var vp := canvas.get_viewport_rect().size
	var f := UIKit.font(true)
	if _grid:
		_draw_grid(cam, vp)
	# enemies
	for e in battle.enemies:
		if not e.alive or e.boss:
			continue
		var top: Vector3 = e.global_position + Vector3(0, e.height + 0.35, 0)
		if cam.is_position_behind(top):
			continue
		var sp := cam.unproject_position(top)
		if sp.x < -40 or sp.y < -40 or sp.x > vp.x + 40 or sp.y > vp.y + 40:
			continue
		var frac: float = e.hp / e.max_hp
		if frac >= 0.999 and e.slow_t <= 0.0:
			continue
		var w := 34.0 if e.max_hp < 600 else 48.0
		var r := Rect2(sp - Vector2(w * 0.5, 0), Vector2(w, 5))
		canvas.draw_rect(r.grow(1.5), Color(0, 0, 0, 0.75))
		var col := Color(1.0, 0.3, 0.25).lerp(Color(1.0, 0.75, 0.25), frac * 0.0)
		canvas.draw_rect(Rect2(r.position, Vector2(w * frac, 5)), col)
		if e.slow_t > 0.0:
			canvas.draw_rect(Rect2(r.position + Vector2(0, 6), Vector2(w * clamp(e.slow_t / 2.6, 0.0, 1.0), 2)), Color(1.0, 0.5, 0.65))
	# heroes: hp bar + ultimate ring
	for h in battle.heroes:
		if not is_instance_valid(h) or not h.alive:
			continue
		var top2: Vector3 = h.global_position + Vector3(0, 3.1 * h.D["scale"] / 1.55 + h.hover, 0)
		if cam.is_position_behind(top2):
			continue
		var sp2 := cam.unproject_position(top2)
		var w2 := 46.0
		var rr := Rect2(sp2 - Vector2(w2 * 0.5, 0), Vector2(w2, 5))
		canvas.draw_rect(rr.grow(1.5), Color(0, 0, 0, 0.75))
		canvas.draw_rect(Rect2(rr.position, Vector2(w2 * h.hp / h.max_hp, 5)), Color(0.35, 1.0, 0.55))
		# level pips
		for k in h.field_level:
			UIKit.draw_icon(canvas, "star", sp2 + Vector2(-w2 * 0.5 + 5 + k * 11, -8), 5.0, UIKit.GOLD)
		var c := sp2 + Vector2(w2 * 0.5 + 12, 2)
		canvas.draw_arc(c, 9, 0, TAU, 24, Color(0, 0, 0, 0.7), 4.0, true)
		var gl: Color = h.D["glow"]
		if h.ult_charge >= 1.0:
			var pulse := 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.01)
			canvas.draw_circle(c, 9, Color(gl.r, gl.g, gl.b, 0.35 * pulse))
			canvas.draw_arc(c, 9, 0, TAU, 24, gl, 3.0, true)
		else:
			canvas.draw_arc(c, 9, -PI / 2, -PI / 2 + TAU * h.ult_charge, 24, Color(gl.r, gl.g, gl.b, 0.9), 3.0, true)
	# damage numbers
	for n in numbers:
		var p: Vector3 = n["pos"] + Vector3(0, n["t"] * 1.6, 0)
		if cam.is_position_behind(p):
			continue
		var s := cam.unproject_position(p)
		var a: float = 1.0 - clamp((n["t"] - 0.55) / 0.35, 0.0, 1.0)
		var size := 22 if n["big"] else 16
		var pop: float = 1.0 + 0.4 * max(0.0, 1.0 - n["t"] * 8.0)
		size = int(size * pop)
		var col: Color = n["col"]
		col.a = a
		var tw := f.get_string_size(n["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
		var pos := s - Vector2(tw * 0.5, 0)
		if n.has("icon"):
			UIKit.draw_icon(canvas, "energy", pos - Vector2(9, size * 0.35), 7.0, Color(0.4, 0.9, 1.0, a))
		canvas.draw_string_outline(f, pos, n["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, Color(0, 0, 0, 0.85 * a))
		canvas.draw_string(f, pos, n["text"], HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)

func _draw_grid(cam: Camera3D, vp: Vector2) -> void:
	for p in _grid_pts:
		var s := cam.unproject_position(p)
		if s.x > -10 and s.y > -10 and s.x < vp.x + 10 and s.y < vp.y + 10:
			canvas.draw_rect(Rect2(s - Vector2(2, 2), Vector2(4, 4)), Color(0.35, 1.0, 0.6, 0.55))
