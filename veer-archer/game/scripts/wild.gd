class_name Wild extends RefCounted
## The endless jungle as pure numbers: where places and trails lie and how high the ground is. The same seed always gives the same jungle, however far Dhira walks.
## Cells of C metres; each has one place. Trails join neighbouring places. Everything is bent by a soft noise, so no trail is straight.
const C := 58.0
const ROOM := {"start": 13.0, "camp": 11.0, "treasure": 7.0, "fruit": 8.5, "pool": 10.0, "stones": 9.0}
static var seed_ := 7; static var off := Vector2.ZERO; static var lift := 0.0 # off, lift: move the jungle so that its first clearing lies below the watch tower
const START := -134.0; const DEEP := 15.0 # where the first clearing is, and how far below the tower
static var bend: FastNoiseLite; static var low: FastNoiseLite; static var rough: FastNoiseLite; static var green: FastNoiseLite
static func _n(f: float, o: int, s: int) -> FastNoiseLite: var n := FastNoiseLite.new(); n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH; n.frequency = f; n.fractal_octaves = o; n.seed = seed_ + s; return n
static func setup(s: int) -> void: seed_ = s; bend = _n(0.013, 1, 1); low = _n(0.0085, 2, 2); rough = _n(0.06, 3, 3); green = _n(0.03, 2, 4); spots.clear(); nears.clear(); lines.clear(); off = Vector2.ZERO; lift = 0.0; var t := Vector2(Ridge.path_x(START), START); off = back(mid(Vector2i.ZERO)) - t; lift = Ridge.rise(Ridge.path_x(-78.0), -78.0) - DEEP - plain(t)
static func join(x: float, z: float) -> float: # 0 = the hilltop of level 1, 1 = the jungle at the foot of the slope
	return smoothstep(-88.0, -128.0, z) if z > -128.0 and absf(x - Ridge.path_x(z)) < 14.0 else lerpf(smoothstep(-88.0, -128.0, z), smoothstep(-88.0, -112.0, z), smoothstep(14.0, 34.0, absf(x - Ridge.path_x(z))))
static func dice(i: int, j: int, k: int) -> float: # 0..1, always the same for the same cell
	var n := (i * 73856093) ^ (j * 19349663) ^ (k * 83492791) ^ (seed_ * 2654435761); n = ((n ^ (n >> 13)) * 1274126177) & 0x7fffffff; n = ((n ^ (n >> 15)) * 48271) & 0x7fffffff; return float((n >> 7) % 100003) / 100003.0
static func shift(p: Vector2) -> Vector2: p += off; return Vector2(bend.get_noise_2d(p.x, p.y), bend.get_noise_2d(p.x + 731.0, p.y - 412.0)) * 15.0 + off
static func back(q: Vector2) -> Vector2: # from the bent map to the real one
	var p := q
	for i in 6: p = q - shift(p)
	return p
static func mid(c: Vector2i) -> Vector2:
	if c.y == 0: return Vector2((c.x + 0.3 + 0.4 * dice(c.x, 0, 11)) * C, (0.5 if c.x == 0 else 0.26 + 0.1 * dice(c.x, 0, 12)) * C) # the first row keeps clear of the ridge
	return Vector2((c.x + 0.3 + 0.4 * dice(c.x, c.y, 11)) * C, (c.y + 0.3 + 0.4 * dice(c.x, c.y, 12)) * C) # in the bent map
static func kind(c: Vector2i) -> String:
	if c == Vector2i.ZERO or c == Vector2i(0, -1): return "camp" # the first camp stands at the foot of the slope, 50 m behind the tower
	if c == Vector2i(0, -2): return "treasure"
	var d := dice(c.x, c.y, 13); return "camp" if d < 0.42 else ("treasure" if d < 0.57 else ("fruit" if d < 0.72 else ("pool" if d < 0.87 else "stones")))
static func _right(c: Vector2i) -> bool: return c.y <= 0 and dice(c.x, c.y, 14) < 0.62 # south of the first row lies the ridge, not the jungle
static func _down(c: Vector2i) -> bool: return c.y <= 0 and (c == Vector2i.ZERO or c == Vector2i(0, -1) or dice(c.x, c.y, 15) < 0.68 or not _right(c)) # every cell has at least one way on
static func linked(a: Vector2i, b: Vector2i) -> bool:
	if a.y == b.y: return _right(a if a.x < b.x else b)
	return _down(a if a.y > b.y else b)
static func ways(c: Vector2i) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for s: Vector2i in [Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1)]: if linked(c, c + s): r.append(c + s)
	return r
static func plain(p: Vector2) -> float: return low.get_noise_2d(p.x + off.x, p.y + off.y) * 9.0 + lift # soft hills
static func around(p: Vector2, r: float) -> Dictionary: # trails and places that matter within r of p
	var segs := []; var rooms := []; var q := p + shift(p); var m := r + 22.0; var a := Vector2i(((q - Vector2(m, m)) / C).floor()) - Vector2i.ONE; var b := Vector2i(((q + Vector2(m, m)) / C).floor()) + Vector2i.ONE
	for i in range(a.x, b.x + 1):
		for j in range(a.y, b.y + 1):
			var c := Vector2i(i, j); var u := mid(c)
			for e: Array in [[_right(c), Vector2i(i + 1, j)], [_down(c), Vector2i(i, j - 1)]]:
				if e[0]: var w := mid(e[1]); if Geometry2D.get_closest_point_to_segment(q, u, w).distance_to(q) < m: segs.append([u, w])
			if j <= 0 and u.distance_to(q) < m + 24.0: var s := back(u); var k := kind(c); rooms.append([s, ROOM[k], plain(s), k, c])
	return {"segs": segs, "rooms": rooms}
static func field(x: float, z: float, n: Dictionary) -> Vector3: # height, metres to the nearest open way, metres to the middle of a trail
	var p := Vector2(x, z); var q := p + shift(p); var t := 60.0
	for s: Array in n.segs: t = minf(t, Geometry2D.get_closest_point_to_segment(q, s[0], s[1]).distance_to(q))
	var h := plain(p); var open := t
	for r: Array in n.rooms: open = minf(open, maxf(p.distance_to(r[0]) - r[1] + 1.4, 0.0))
	h += rough.get_noise_2d(x, z) * 2.6 * smoothstep(1.2, 9.0, open) + rough.get_noise_2d(x * 3.0, z * 3.0) * 0.16
	for r: Array in n.rooms:
		var d := p.distance_to(r[0]); h = lerpf(h, r[2], 1.0 - smoothstep(r[1] - 1.0, r[1] + 9.0, d)); if r[3] == "pool": h -= 1.0 * (1.0 - smoothstep(2.5, 6.0, d))
	if z > START: # the slope, with the path that comes down from the tower
		var w := absf(x - Ridge.path_x(z)); h = lerpf(Ridge.rise(x, z), h, join(x, z)); t = minf(t, w); open = minf(open, w)
	return Vector3(h, open, t)
# ---- for the main thread only (they remember what they worked out)
static var spots := {}; static var nears := {}; static var lines := {}
static func spot(c: Vector2i) -> Vector2:
	if not spots.has(c): spots[c] = back(mid(c))
	return spots[c]
static func at(p: Vector2) -> Vector3:
	var k := Vector2i((p / 24.0).floor())
	if not nears.has(k):
		if nears.size() > 500: nears.clear()
		nears[k] = around(Vector2(k) * 24.0 + Vector2(12, 12), 18.0)
	return field(p.x, p.y, nears[k])
static func height(x: float, z: float) -> float: return at(Vector2(x, z)).x
static func cell(p: Vector2) -> Vector2i: # the nearest place
	var q := p + shift(p); var c := Vector2i((q / C).floor()); c.y = mini(c.y, 0); var b := c; var far := 1e9
	for i in range(-1, 2):
		for j in range(-1, 2):
			if c.y + j > 0: continue
			var d := spot(c + Vector2i(i, j)).distance_to(p); if d < far: far = d; b = c + Vector2i(i, j)
	return b
static func trail(a: Vector2i, b: Vector2i) -> PackedVector2Array: # points along the trail from a to b
	var k := [a, b]
	if not lines.has(k):
		var r := PackedVector2Array(); var u := mid(a); var w := mid(b); var n := 40
		for i in n + 1: r.append(back(u.lerp(w, float(i) / n)))
		lines[k] = r
	return lines[k]
static func route(from: Vector2i, wanted: Callable) -> Array[Vector2i]: # shortest way over the trails to the first place that is wanted
	var came := {from: from}; var list: Array[Vector2i] = [from]; var i := 0; var hit := from; var ok := false
	while i < list.size() and i < 700:
		var c := list[i]; i += 1
		if c != from and wanted.call(c): hit = c; ok = true; break
		for n in ways(c): if not came.has(n): came[n] = c; list.append(n)
	var r: Array[Vector2i] = []; if not ok: return r
	while hit != from: r.push_front(hit); hit = came[hit]
	r.push_front(from); return r
