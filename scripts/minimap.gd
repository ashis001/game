extends Control
## Minimap (HUD corner, north-up, follows the player) and full map (pause screen).
## The terrain picture is baked once per level into a small texture; markers are drawn on
## top. The corner map redraws ~8 times a second, not every frame, to keep draw cost low.

signal tapped

var game: Node
var full := false            # true = whole-map view for the map screen
var view_m := 70.0           # metres shown across the corner map
var _tex: ImageTexture
var _t := 0.0
const RES := 120             # baked map pixels across the 180 m world

static var _cache_level := -1
static var _cache_tex: ImageTexture

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP if not full else Control.MOUSE_FILTER_IGNORE
	_tex = _bake()

func _gui_input(ev: InputEvent) -> void:
	if not full and ((ev is InputEventMouseButton and ev.pressed) or (ev is InputEventScreenTouch and ev.pressed)):
		accept_event()
		tapped.emit()

func _process(delta: float) -> void:
	_t += delta
	if full or _t > 0.12:
		_t = 0.0
		queue_redraw()

## Bakes height shading, water, the road and clearings into one texture (cached per level).
static func _bake() -> ImageTexture:
	if _cache_level == Terrain.level and _cache_tex:
		return _cache_tex
	var img := Image.create(RES, RES, false, Image.FORMAT_RGBA8)
	var B: Dictionary = Terrain.biome
	var lo: Color = B["ground_b"].lightened(0.15)
	var hi: Color = B["dirt_b"].lightened(0.35)
	var step := float(Terrain.HALF * 2) / RES
	for zi in RES:
		for xi in RES:
			var x := -Terrain.HALF + (xi + 0.5) * step
			var z := -Terrain.HALF + (zi + 0.5) * step
			var h := Terrain.height(x, z)
			var c: Color = lo.lerp(hi, clamp((h + 3.0) / 14.0, 0.0, 1.0))
			if max(abs(x), abs(z)) > Terrain.PLAY_HALF:
				c = c.darkened(0.55)
			if Terrain.land_style == "marsh" and h < Terrain.WATER_LEVEL:
				c = Color(0.22, 0.38, 0.55)
			var cb := Terrain.clearing_blend(Vector2(x, z))
			if cb > 0.5:
				c = c.lerp(Color(0.55, 0.5, 0.36), 0.35)
			if Terrain.path_mask(x, z) > 0.45:
				c = Color(0.82, 0.68, 0.45)
			img.set_pixel(xi, zi, c)
	_cache_tex = ImageTexture.create_from_image(img)
	_cache_level = Terrain.level
	return _cache_tex

## world (x, z) -> local pixel
func _to_px(w: Vector2, centre: Vector2, scale: float) -> Vector2:
	return size * 0.5 + (w - centre) * scale

func _draw() -> void:
	if not game or not game.player:
		return
	var pp: Vector3 = game.player.global_position
	var me := Vector2(pp.x, pp.z)
	var centre := Vector2.ZERO if full else me
	var span := float(Terrain.HALF * 2) * 0.86 if full else view_m
	var scale: float = min(size.x, size.y) / span
	var r := Rect2(Vector2.ZERO, size)
	# frame + terrain picture
	draw_rect(r.grow(3), Color(0, 0, 0, 0.6))
	var world_px := float(RES) / float(Terrain.HALF * 2)
	var src_size := Vector2(size.x, size.y) / scale * world_px
	var src_pos := (centre + Vector2(Terrain.HALF, Terrain.HALF)) * world_px - src_size * 0.5
	draw_texture_rect_region(_tex, r, Rect2(src_pos, src_size), Color(1, 1, 1, 0.92))
	var f := ThemeDB.fallback_font
	# hub
	var start: Vector2 = Terrain.CLEARINGS["start"][0]
	_marker(_to_px(start, centre, scale), "hub", r)
	# camps: red while enemies remain, grey once cleared
	for nm in Terrain.CAMPS:
		var c: Vector2 = Terrain.CLEARINGS[nm][0]
		var alive: int = game._group_alive(nm)
		_marker(_to_px(c, centre, scale), "camp" if alive > 0 else "camp_done", r)
	# chests not yet opened
	for it in game.interactables:
		if it.kind == "chest" and not it.used:
			_marker(_to_px(Vector2(it.global_position.x, it.global_position.z), centre, scale), "chest", r)
	# guardian arena
	var arena: Vector2 = Terrain.CLEARINGS["arena"][0]
	var boss_alive: bool = game.guardian != null and is_instance_valid(game.guardian) and game.guardian.alive
	_marker(_to_px(arena, centre, scale), "boss" if boss_alive else "portal", r)
	# current objective
	var op = game.objective_pos()
	if op != null:
		var o: Vector3 = op
		var opx := _to_px(Vector2(o.x, o.z), centre, scale)
		var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.006)
		if r.grow(-6).has_point(opx):
			draw_arc(opx, 7.0 + pulse * 4.0, 0, TAU, 20, Color(1, 0.9, 0.3, 0.9), 2.0, true)
		elif not full:
			# arrow on the map rim pointing toward an off-map objective
			var d := (opx - size * 0.5).normalized()
			var tip: Vector2 = size * 0.5 + d * (min(size.x, size.y) * 0.5 - 6.0)
			draw_colored_polygon(PackedVector2Array([tip, tip - d * 12 + d.orthogonal() * 6, tip - d * 12 - d.orthogonal() * 6]), Color(1, 0.9, 0.3, 0.6 + pulse * 0.4))
	# player arrow (facing)
	var ppx := _to_px(me, centre, scale)
	var fwd: Vector3 = game.player.forward()
	var d2 := Vector2(fwd.x, fwd.z).normalized()
	var ar := 9.0 if not full else 12.0
	draw_colored_polygon(PackedVector2Array([ppx + d2 * ar, ppx - d2 * ar * 0.6 + d2.orthogonal() * ar * 0.65, ppx - d2 * ar * 0.25, ppx - d2 * ar * 0.6 - d2.orthogonal() * ar * 0.65]), Color(0.4, 0.9, 1.0))
	# border + north tick
	draw_rect(r, Color(0.86, 0.7, 0.4, 0.9), false, 2.0)
	draw_string(f, Vector2(size.x * 0.5 - 4, 14), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 0.95, 0.8))
	if full:
		_legend(f)

func _marker(p: Vector2, kind: String, r: Rect2) -> void:
	if not r.grow(-4).has_point(p):
		return
	var s := 1.0 if not full else 1.5
	match kind:
		"hub":
			draw_circle(p, 6 * s, Color(0.2, 0.15, 0.05))
			draw_circle(p, 4.5 * s, Color(0.5, 0.9, 1.0))
		"camp":
			draw_circle(p, 6 * s, Color(0.1, 0, 0))
			draw_circle(p, 4.5 * s, Color(0.95, 0.25, 0.2))
			draw_line(p + Vector2(-2.5, -2.5) * s, p + Vector2(2.5, 2.5) * s, Color(0.1, 0, 0), 1.5 * s)
			draw_line(p + Vector2(2.5, -2.5) * s, p + Vector2(-2.5, 2.5) * s, Color(0.1, 0, 0), 1.5 * s)
		"camp_done":
			draw_circle(p, 4.5 * s, Color(0.5, 0.5, 0.5, 0.8))
		"chest":
			draw_rect(Rect2(p - Vector2(4, 3) * s, Vector2(8, 6) * s), Color(1, 0.8, 0.3))
			draw_rect(Rect2(p - Vector2(4, 3) * s, Vector2(8, 6) * s), Color(0.3, 0.2, 0.05), false, 1.0)
		"boss":
			draw_circle(p, 9 * s, Color(0.1, 0, 0))
			draw_circle(p, 7 * s, Color(0.75, 0.1, 0.1))
			draw_circle(p + Vector2(-2.3, -1) * s, 1.6 * s, Color(1, 0.85, 0.3))
			draw_circle(p + Vector2(2.3, -1) * s, 1.6 * s, Color(1, 0.85, 0.3))
		"portal":
			draw_arc(p, 7 * s, 0, TAU, 20, Color(0.5, 0.85, 1.0), 2.5 * s, true)

func _legend(f: Font) -> void:
	var items := [["hub", "Camp & shops"], ["camp", "Enemy camp"], ["camp_done", "Cleared"], ["chest", "Chest"], ["boss", "Guardian"]]
	var y := size.y - 24.0 * items.size() - 8.0
	draw_rect(Rect2(8, y - 10, 170, 24.0 * items.size() + 12), Color(0, 0, 0, 0.55))
	for it in items:
		_marker(Vector2(24, y + 4), it[0], Rect2(Vector2.ZERO, size))
		draw_string(f, Vector2(42, y + 9), it[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(1, 0.95, 0.85))
		y += 24.0
