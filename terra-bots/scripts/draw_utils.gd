extends Node


static func draw_capsule(ci: CanvasItem, rect: Rect2, col: Color, outline: Color, outline_w: float = 2.5) -> void:
	var r := minf(rect.size.x, rect.size.y) * 0.35
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.border_color = outline
	sb.set_border_width_all(int(round(outline_w)))
	sb.set_corner_radius_all(int(round(r)))
	ci.draw_style_box(sb, rect)
	# Subtle top rim highlight & bottom shadow band for 2.5D depth
	if rect.size.x > 16.0 and rect.size.y > 12.0:
		var hi_rect := Rect2(rect.position.x + 4.0, rect.position.y + 3.0, rect.size.x - 8.0, minf(4.0, rect.size.y * 0.2))
		ci.draw_rect(hi_rect, Color(1.0, 1.0, 1.0, 0.20))
		var sh_rect := Rect2(rect.position.x + 4.0, rect.position.y + rect.size.y - 6.0, rect.size.x - 8.0, 3.0)
		ci.draw_rect(sh_rect, Color(0.0, 0.0, 0.0, 0.16))


static func draw_toothed_gear(ci: CanvasItem, center: Vector2, radius: float, teeth: int, rot: float, col: Color, outline: Color) -> void:
	var pts := PackedVector2Array()
	var steps := teeth * 2
	for i in steps:
		var a := rot + float(i) * TAU / float(steps)
		var r := radius if (i % 2 == 0) else radius * 0.74
		pts.append(center + Vector2(cos(a), sin(a)) * r)
	ci.draw_colored_polygon(pts, col)
	ci.draw_polyline(pts + PackedVector2Array([pts[0]]), outline, 2.0)
	ci.draw_circle(center, radius * 0.32, col.darkened(0.35))
	ci.draw_arc(center, radius * 0.32, 0, TAU, 12, outline, 2.0)


static func draw_faceted_crystal(ci: CanvasItem, base: Vector2, col: Color, h: float, w: float, outline: Color) -> void:
	ci.draw_circle(base + Vector2(0, -h * 0.5), w * 1.4, Color(col.r, col.g, col.b, 0.22))
	var pts := PackedVector2Array([
		base + Vector2(-w, 0),
		base + Vector2(-w * 0.7, -h * 0.68),
		base + Vector2(0, -h),
		base + Vector2(w * 0.75, -h * 0.62),
		base + Vector2(w, 0),
	])
	ci.draw_colored_polygon(pts, col)
	var facet := PackedVector2Array([
		base + Vector2(-w, 0),
		base + Vector2(-w * 0.7, -h * 0.68),
		base + Vector2(0, -h),
		base + Vector2(0, 0),
	])
	ci.draw_colored_polygon(facet, col.lightened(0.28))
	ci.draw_polyline(pts + PackedVector2Array([pts[0]]), outline, 2.2)


static func draw_coin_token(ci: CanvasItem, pos: Vector2, r: float, outline: Color) -> void:
	ci.draw_circle(pos, r, Color(1.0, 0.82, 0.18))
	ci.draw_arc(pos, r, 0, TAU, 14, outline, 2.0)
	ci.draw_circle(pos + Vector2(-r * 0.2, -r * 0.2), r * 0.45, Color(1.0, 0.94, 0.55, 0.65))


static func draw_gem_token(ci: CanvasItem, pos: Vector2, r: float, outline: Color) -> void:
	var pts := PackedVector2Array([
		pos + Vector2(0, -r),
		pos + Vector2(r * 0.85, -r * 0.2),
		pos + Vector2(r * 0.55, r),
		pos + Vector2(-r * 0.55, r),
		pos + Vector2(-r * 0.85, -r * 0.2),
	])
	ci.draw_colored_polygon(pts, Color(0.32, 0.94, 1.0))
	ci.draw_polyline(pts + PackedVector2Array([pts[0]]), outline, 2.0)
