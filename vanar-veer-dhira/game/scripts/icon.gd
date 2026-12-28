class_name Icon
## Small pictures drawn with lines, for the buttons and the power cards.
static func badge(c: CanvasItem, n: String, o: Vector2, r: float, tone: Color) -> void:
	c.draw_circle(o, r, tone.darkened(0.65)); c.draw_arc(o, r, 0, TAU, 48, tone, 3.0, true); draw(c, n, o, r * 0.55, tone.lightened(0.55))
static func draw(c: CanvasItem, n: String, o: Vector2, s: float, k: Color) -> void:
	var w := maxf(s * 0.16, 2.5); var P := func(p: Array) -> PackedVector2Array: return PackedVector2Array(p.map(func(v): return o + v * s))
	var L := func(p: Array) -> void: c.draw_polyline(P.call(p), k, w, true)
	var F := func(p: Array) -> void: c.draw_colored_polygon(P.call(p), k)
	match n:
		"attack", "might": L.call([Vector2(-0.8, 0.8), Vector2(0.75, -0.75)]); c.draw_circle(o + Vector2(0.75, -0.75) * s, s * 0.2, k); c.draw_arc(o, s * 0.95, -0.35, 1.5, 20, k, w * 0.7, true); c.draw_arc(o, s * 0.62, -0.25, 1.4, 16, k, w * 0.5, true)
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
		"coin": c.draw_circle(o, s, Color(0.80, 0.48, 0.08)); c.draw_circle(o, s * 0.82, Color(1.0, 0.78, 0.22)); for i in 8: c.draw_circle(o + Vector2.from_angle(i * TAU / 8) * s * 0.42, s * 0.16, Color(0.86, 0.55, 0.1))
