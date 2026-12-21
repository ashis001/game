extends Node2D

const OUTLINE := Color(0.16, 0.12, 0.10)
const DrawUtils = preload("res://scripts/draw_utils.gd")

var _time := 0.0
var _gear_angle := 0.0
var _refine_boost := 0.0
var _ship_bounce := 0.0
var _ship_level := 1
var _packets: Array = []

var _clouds := [
	Vector2(90, 82),
	Vector2(310, 62),
	Vector2(455, 108),
]


func trigger_delivery(ship_lv: int) -> void:
	_ship_level = ship_lv
	_refine_boost = 1.2
	# Packet 1: Elevator Top -> Refinery
	_packets.append({"p0": Vector2(58, 315), "p1": Vector2(118, 280), "t": 0.0, "stage": 0})


func _process(delta: float) -> void:
	_time += delta
	var gear_spd := 4.5 if _refine_boost > 0.0 else 1.2
	_gear_angle += delta * gear_spd
	if _refine_boost > 0.0:
		_refine_boost = maxf(_refine_boost - delta, 0.0)
	if _ship_bounce > 0.0:
		_ship_bounce = maxf(_ship_bounce - delta * 4.0, 0.0)

	for i in _clouds.size():
		_clouds[i].x += delta * (8.0 + float(i) * 3.0)
		if _clouds[i].x > 610.0:
			_clouds[i].x = -80.0

	for i in range(_packets.size() - 1, -1, -1):
		var pk: Dictionary = _packets[i]
		pk["t"] += delta * 2.6
		if pk["t"] >= 1.0:
			if pk["stage"] == 0:
				# Refined! Now launch to Airship
				_packets.append({"p0": Vector2(138, 268), "p1": Vector2(420, 222), "t": 0.0, "stage": 1})
			else:
				_ship_bounce = 1.0
				AudioManager.play_airship_horn()
			_packets.remove_at(i)

	queue_redraw()


func _draw() -> void:
	var w := 540.0
	var ground_y := 340.0

	# Smooth vertex-colored Sky Gradient
	var sky_pts := PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, ground_y), Vector2(0, ground_y)])
	var sky_cols := PackedColorArray([
		Color(0.28, 0.64, 0.94),
		Color(0.28, 0.64, 0.94),
		Color(0.74, 0.92, 1.0),
		Color(0.74, 0.92, 1.0),
	])
	draw_polygon(sky_pts, sky_cols)

	# Rotating golden sunbeams & glowing sun
	var sun_pos := Vector2(270, 155)
	for i in 8:
		var ang := _time * 0.08 + float(i) * TAU / 8.0
		var p1 := sun_pos + Vector2(cos(ang - 0.14), sin(ang - 0.14)) * 340.0
		var p2 := sun_pos + Vector2(cos(ang + 0.14), sin(ang + 0.14)) * 340.0
		draw_colored_polygon(PackedVector2Array([sun_pos, p1, p2]), Color(1.0, 0.96, 0.75, 0.16))

	draw_circle(sun_pos, 42.0, Color(1.0, 0.94, 0.55, 0.35))
	draw_circle(sun_pos, 26.0, Color(1.0, 0.92, 0.42))

	for c in _clouds:
		_draw_cloud(c)

	# Two-tone shaded mountains
	_draw_mountain(Vector2(140, ground_y), 170.0, 145.0, Color(0.56, 0.70, 0.84))
	_draw_mountain(Vector2(375, ground_y), 195.0, 160.0, Color(0.50, 0.65, 0.80))
	_draw_mountain(Vector2(265, ground_y), 160.0, 125.0, Color(0.62, 0.76, 0.88))

	# Two-tone Rolling green hills
	var hill_pts := PackedVector2Array([Vector2(0, ground_y), Vector2(0, 275), Vector2(180, 255), Vector2(360, 280), Vector2(w, 262), Vector2(w, ground_y)])
	draw_colored_polygon(hill_pts, Color(0.38, 0.74, 0.36))
	draw_polyline(PackedVector2Array([Vector2(0, 275), Vector2(180, 255), Vector2(360, 280), Vector2(w, 262)]), OUTLINE, 2.2)

	_draw_pine(Vector2(45, 295), 0.95)
	_draw_pine(Vector2(195, 290), 0.78)
	_draw_pine(Vector2(330, 288), 0.72)
	_draw_pine(Vector2(505, 298), 0.90)

	# Lush grass strip + grass tufts + daisies
	draw_rect(Rect2(0, ground_y - 26, w, 30), Color(0.46, 0.84, 0.34))
	draw_line(Vector2(0, ground_y - 26), Vector2(w, ground_y - 26), OUTLINE, 3.0)
	draw_rect(Rect2(0, ground_y + 4, w, 16), Color(0.48, 0.32, 0.20))
	for gx in range(25, 520, 46):
		draw_line(Vector2(gx, ground_y - 26), Vector2(gx - 4, ground_y - 34), Color(0.32, 0.68, 0.24), 2.5)
		draw_line(Vector2(gx + 5, ground_y - 26), Vector2(gx + 8, ground_y - 33), Color(0.32, 0.68, 0.24), 2.5)
	for dx in [188, 255, 345, 492]:
		var dp := Vector2(dx, ground_y - 16)
		draw_circle(dp, 4.0, Color.WHITE)
		draw_circle(dp, 2.0, Color(1.0, 0.85, 0.15))

	# Crystal Refinery on left (x=124)
	_draw_refinery(Vector2(124, ground_y - 22))

	# Dock & Bobbing Brass Airship on right (x=422)
	_draw_airship_dock(Vector2(420, ground_y - 22))
	var bob := sin(_time * 2.2) * 6.0 - _ship_bounce * 8.0
	_draw_airship(Vector2(422, 220 + bob))

	# Animated flying ore/ingot packets!
	for pk in _packets:
		var t: float = pk["t"]
		var pos: Vector2 = pk["p0"].lerp(pk["p1"], t) + Vector2(0, -sin(t * PI) * 38.0)
		if pk["stage"] == 0:
			DrawUtils.draw_gem_token(self, pos, 7.0, OUTLINE)
		else:
			DrawUtils.draw_coin_token(self, pos, 7.0, OUTLINE)


func _draw_cloud(pos: Vector2) -> void:
	var col := Color(0.98, 0.99, 1.0, 0.94)
	for off in [Vector2(-16, 4), Vector2(18, 5), Vector2(0, 0)]:
		var r := 18.0 if off == Vector2.ZERO else 14.5
		draw_circle(pos + off, r, col)
		draw_arc(pos + off, r, 0, TAU, 14, Color(0.68, 0.84, 0.96), 2.0)


func _draw_mountain(base: Vector2, half_w: float, h: float, col: Color) -> void:
	var peak := base + Vector2(0, -h)
	var left := base + Vector2(-half_w, 0)
	var right := base + Vector2(half_w, 0)
	draw_colored_polygon(PackedVector2Array([left, peak, base]), col.lightened(0.08))
	draw_colored_polygon(PackedVector2Array([base, peak, right]), col.darkened(0.10))
	var s_l := peak.lerp(left, 0.32)
	var s_r := peak.lerp(right, 0.32)
	var s_m := peak + Vector2(0, h * 0.38)
	draw_colored_polygon(PackedVector2Array([peak, s_r, s_m, s_l]), Color(0.96, 0.98, 1.0))
	draw_polyline(PackedVector2Array([left, peak, right]), OUTLINE, 2.5)


func _draw_pine(base: Vector2, sc: float) -> void:
	var tr := Rect2(base.x - 5 * sc, base.y - 24 * sc, 10 * sc, 26 * sc)
	draw_rect(tr, Color(0.45, 0.28, 0.16))
	draw_rect(tr, OUTLINE, false, 2.0)
	for tier in 3:
		var ty := base.y - (20.0 + float(tier) * 18.0) * sc
		var tw := (26.0 - float(tier) * 5.0) * sc
		var th := 28.0 * sc
		var pts := PackedVector2Array([Vector2(base.x - tw, ty), Vector2(base.x, ty - th), Vector2(base.x + tw, ty)])
		draw_colored_polygon(pts, Color(0.20, 0.58, 0.30).lightened(float(tier) * 0.08))
		draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[0]]), OUTLINE, 2.0)


func _draw_refinery(base: Vector2) -> void:
	DrawUtils.draw_capsule(self, Rect2(base.x - 40, base.y - 52, 80, 52), Color(0.86, 0.80, 0.68), OUTLINE, 3.0)
	var roof := PackedVector2Array([
		Vector2(base.x - 46, base.y - 50),
		Vector2(base.x, base.y - 82),
		Vector2(base.x + 46, base.y - 50),
	])
	draw_colored_polygon(roof, Color(0.85, 0.42, 0.24))
	draw_polyline(PackedVector2Array([roof[0], roof[1], roof[2], roof[0]]), OUTLINE, 3.0)
	DrawUtils.draw_faceted_crystal(self, Vector2(base.x, base.y - 82), Color(0.32, 0.92, 1.0), 26.0, 10.0, OUTLINE)
	DrawUtils.draw_capsule(self, Rect2(base.x - 11, base.y - 28, 22, 28), Color(0.42, 0.26, 0.16), OUTLINE, 2.5)
	DrawUtils.draw_toothed_gear(self, Vector2(base.x - 24, base.y - 36), 11.0, 7, _gear_angle, Color(0.95, 0.76, 0.25), OUTLINE)


func _draw_airship_dock(base: Vector2) -> void:
	DrawUtils.draw_capsule(self, Rect2(base.x - 42, base.y - 12, 84, 12), Color(0.62, 0.42, 0.24), OUTLINE, 2.5)
	for px in [base.x - 34, base.x + 24]:
		var pr := Rect2(px, base.y, 10, 14)
		draw_rect(pr, Color(0.45, 0.28, 0.16))
		draw_rect(pr, OUTLINE, false, 2.0)


func _draw_airship(center: Vector2) -> void:
	# Rigging ropes
	draw_line(center + Vector2(-28, 6), center + Vector2(-20, 20), OUTLINE, 2.0)
	draw_line(center + Vector2(28, 6), center + Vector2(20, 20), OUTLINE, 2.0)
	# Tail fins
	var sc := 1.0 + minf(float(_ship_level - 1) * 0.05, 0.2)
	draw_colored_polygon(PackedVector2Array([center + Vector2(36 * sc, -8 * sc), center + Vector2(52 * sc, -24 * sc), center + Vector2(48 * sc, -2 * sc)]), Color(0.85, 0.36, 0.24))
	# Gondola
	DrawUtils.draw_capsule(self, Rect2(center.x - 26, center.y + 18, 52, 18), Color(0.58, 0.36, 0.20), OUTLINE, 2.5)
	# Balloon envelope + vertical gore ribs
	var pts := PackedVector2Array()
	for i in 24:
		var a := float(i) * TAU / 24.0
		pts.append(center + Vector2(cos(a) * 52.0 * sc, sin(a) * 26.0 * sc))
	draw_colored_polygon(pts, Color(0.96, 0.90, 0.76))
	draw_arc(center, 22.0 * sc, -PI * 0.8, -PI * 0.2, 12, Color(1.0, 1.0, 1.0, 0.5), 3.0)
	draw_polyline(pts + PackedVector2Array([pts[0]]), OUTLINE, 3.0)
	draw_line(center + Vector2(-50 * sc, 0), center + Vector2(50 * sc, 0), Color(0.88, 0.62, 0.22), 5.0)
	draw_circle(center + Vector2(-46 * sc, 0), 9.0, Color(0.95, 0.75, 0.25))
	draw_arc(center + Vector2(-46 * sc, 0), 9.0, 0, TAU, 12, OUTLINE, 2.2)
	var prop_h := 4.0 + absf(sin(_time * 18.0)) * 12.0
	draw_line(center + Vector2(54 * sc, -prop_h), center + Vector2(54 * sc, prop_h), Color(0.95, 0.8, 0.3), 4.0)
