class_name Icon
## Small pictures drawn with lines, for the buttons and the power cards.
static func badge(c: CanvasItem, n: String, o: Vector2, r: float, tone: Color) -> void:
	c.draw_circle(o, r, tone.darkened(0.65)); c.draw_arc(o, r, 0, TAU, 48, tone, 3.0, true); draw(c, n, o, r * 0.55, tone.lightened(0.55))
static func draw(c: CanvasItem, n: String, o: Vector2, s: float, k: Color) -> void:
	var w := maxf(s * 0.16, 2.5); var P := func(p: Array) -> PackedVector2Array: return PackedVector2Array(p.map(func(v): return o + v * s))
	var L := func(p: Array) -> void: c.draw_polyline(P.call(p), k, w, true)
	var F := func(p: Array) -> void: c.draw_colored_polygon(P.call(p), k)
	match n:
		"attack", "might": # a drawn bow with its arrow
			c.draw_arc(o + Vector2(-0.35, 0.35) * s, s * 1.05, -PI / 4 - 1.25, -PI / 4 + 1.25, 24, k, w, true); L.call([Vector2(-1.02, -0.45), Vector2(-0.45, 0.45), Vector2(0.45, 1.02)]); L.call([Vector2(-0.45, 0.45), Vector2(0.75, -0.75)]); F.call([Vector2(1.0, -1.0), Vector2(0.42, -0.80), Vector2(0.80, -0.42)])
		"staff": L.call([Vector2(-0.8, 0.8), Vector2(0.75, -0.75)]); c.draw_circle(o + Vector2(0.75, -0.75) * s, s * 0.2, k); c.draw_arc(o, s * 0.95, -0.35, 1.5, 20, k, w * 0.7, true); c.draw_arc(o, s * 0.62, -0.25, 1.4, 16, k, w * 0.5, true)
		"block": F.call([Vector2(0, -0.95), Vector2(0.8, -0.62), Vector2(0.72, 0.2), Vector2(0, 0.98), Vector2(-0.72, 0.2), Vector2(-0.8, -0.62)])
		"dodge", "wind": 
			for y in [-0.5, 0.05, 0.6]: L.call([Vector2(-0.95 + absf(y) * 0.5, y), Vector2(0.2, y)])
			F.call([Vector2(0.15, -0.6), Vector2(0.95, 0.05), Vector2(0.15, 0.7)])
		"jump": L.call([Vector2(-0.7, 0.1), Vector2(0, -0.6), Vector2(0.7, 0.1)]); L.call([Vector2(-0.7, 0.75), Vector2(0, 0.05), Vector2(0.7, 0.75)])
		"leap": F.call([Vector2(-0.35, -0.95), Vector2(0.35, -0.95), Vector2(0.35, -0.1), Vector2(0.75, -0.1), Vector2(0, 0.6), Vector2(-0.75, -0.1), Vector2(-0.35, -0.1)]); L.call([Vector2(-0.95, 0.6), Vector2(-0.4, 0.95), Vector2(0.4, 0.95), Vector2(0.95, 0.6)])
		"heart": c.draw_circle(o + Vector2(-0.38, -0.25) * s, s * 0.45, k); c.draw_circle(o + Vector2(0.38, -0.25) * s, s * 0.45, k); F.call([Vector2(-0.78, 0.0), Vector2(0.78, 0.0), Vector2(0, 0.9)])
		"ember": F.call([Vector2(0, -1), Vector2(0.45, -0.25), Vector2(0.65, 0.3), Vector2(0.4, 0.85), Vector2(-0.4, 0.85), Vector2(-0.65, 0.3), Vector2(-0.35, -0.1)])
		"dew": F.call([Vector2(0, -1), Vector2(0.6, 0.25)  , Vector2(-0.6, 0.25)]); c.draw_circle(o + Vector2(0, 0.35) * s, s * 0.6, k)
		"bag": L.call([Vector2(-0.85, 0.85), Vector2(0.7, -0.7)]); L.call([Vector2(0.85, 0.85), Vector2(-0.7, -0.7)]); c.draw_circle(o + Vector2(0.72, -0.72) * s, s * 0.2, k); c.draw_circle(o + Vector2(-0.72, -0.72) * s, s * 0.2, k)
		"coin": # a ripe mango with its leaf
			var m := PackedVector2Array(); var g := PackedVector2Array()
			for i in 28: var a := i * TAU / 28.0; var q := Vector2(cos(a) * (0.80 + 0.10 * sin(a)), sin(a) * 0.98 + 0.10 * cos(a * 2.0)).rotated(0.5); m.append(o + q * s); g.append(o + (q * 0.86 + Vector2(-0.02, -0.02)) * s)
			c.draw_colored_polygon(m, Color(0.62, 0.30, 0.05)); c.draw_colored_polygon(g, Color(1.0, 0.70, 0.12)); c.draw_circle(o + Vector2(0.28, 0.30) * s, s * 0.40, Color(0.97, 0.48, 0.16, 0.55)); c.draw_circle(o + Vector2(-0.28, -0.30) * s, s * 0.17, Color(1.0, 0.95, 0.65, 0.9))
			c.draw_colored_polygon(PackedVector2Array([o + Vector2(0.38, -0.88) * s, o + Vector2(0.75, -1.35) * s, o + Vector2(1.30, -1.30) * s, o + Vector2(0.95, -0.86) * s]), Color(0.30, 0.62, 0.18))
