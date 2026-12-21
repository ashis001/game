class_name StorySet
extends RefCounted
## Builds the set of the opening film: a cathedral-sized castle on a hill, its walls and
## gatehouse, a village and the valley around it. tools/story_bake.gd runs this once and
## saves the meshes to assets/story/, so a phone only loads them.
##
## Space: the family stands at the origin on a round plaza; the keep is at -z, the gate at
## z = 24. One unit is one metre.

const STONE := Color(0.60, 0.555, 0.49, 1.0)
const PALE := Color(0.70, 0.655, 0.58, 1.0)
const TRIM := Color(0.74, 0.70, 0.62, 0.0)
const DARK := Color(0.16, 0.14, 0.13, 0.0)
const SLATE := Color(0.085, 0.145, 0.27, 0.5)
const WOOD := Color(0.085, 0.045, 0.025, 0.0)
const GOLD := Color(0.95, 0.62, 0.16, 0.0)
const WALL_X := 26.0
const GATE_Z := 24.0
const BRAZIERS := [-10.6, 10.4, 18.5]
const FALL_AT := Vector3(-26, 0, 4)     # the wall tower that comes down in the attack

# one set of arrays per material: 0 masonry, 1 glass, 2 cloth
var v := [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
var n := [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
var u := [PackedVector2Array(), PackedVector2Array(), PackedVector2Array()]
var c := [PackedColorArray(), PackedColorArray(), PackedColorArray()]

func commit() -> ArrayMesh:
	var m := ArrayMesh.new()
	for i in 3:
		if v[i].is_empty():
			continue
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v[i]
		a[Mesh.ARRAY_NORMAL] = n[i]
		a[Mesh.ARRAY_TEX_UV] = u[i]
		a[Mesh.ARRAY_COLOR] = c[i]
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		m.surface_set_name(m.get_surface_count() - 1, ["stone", "glass", "cloth"][i])
	return m

# ---------------- primitives ----------------

func _tri(s: int, col: Color, p: Array, nr: Array, uv: Array) -> void:
	# front faces are clockwise: order each triangle by the normal it should show
	var o := [0, 1, 2]
	if (p[1] - p[0]).cross(p[2] - p[0]).dot(nr[0] + nr[1] + nr[2]) > 0.0:
		o = [0, 2, 1]
	for k in o:
		v[s].append(p[k])
		n[s].append(nr[k])
		u[s].append(uv[k])
		c[s].append(col)

func _quad(s: int, col: Color, p: Array, nr: Array, uv: Array) -> void:
	_tri(s, col, [p[0], p[1], p[2]], [nr[0], nr[1], nr[2]], [uv[0], uv[1], uv[2]])
	_tri(s, col, [p[0], p[2], p[3]], [nr[0], nr[2], nr[3]], [uv[0], uv[2], uv[3]])

## Flat quad; UVs follow the face in metres.
func face(col: Color, a: Vector3, b: Vector3, d: Vector3, e: Vector3, nr: Vector3) -> void:
	var t := Vector3.UP.cross(nr)
	t = Vector3.RIGHT if t.length() < 0.2 else t.normalized()
	var bt := nr.cross(t)
	var uv := []
	for p in [a, b, d, e]:
		uv.append(Vector2(p.dot(t), p.dot(bt)))
	_quad(0, col, [a, b, d, e], [nr, nr, nr, nr], uv)

func box(col: Color, lo: Vector3, hi: Vector3, xf := Transform3D()) -> void:
	for ax in 3:
		for s in 2:
			var nr := Vector3.ZERO
			nr[ax] = 1.0 if s else -1.0
			var i := (ax + 1) % 3
			var j := (ax + 2) % 3
			var q := []
			for k in [[0, 0], [1, 0], [1, 1], [0, 1]]:
				var p := Vector3.ZERO
				p[ax] = hi[ax] if s else lo[ax]
				p[i] = hi[i] if k[0] else lo[i]
				p[j] = hi[j] if k[1] else lo[j]
				q.append(xf * p)
			face(col, q[0], q[1], q[2], q[3], (xf.basis * nr).normalized())

## Surface of revolution, (radius, height) bottom to top.
func lathe(col: Color, at: Vector3, prof: Array, sides := 20) -> void:
	var run := 0.0
	for i in prof.size() - 1:
		var a: Vector2 = prof[i]
		var b: Vector2 = prof[i + 1]
		var len := a.distance_to(b)
		var sl := Vector2(b.y - a.y, a.x - b.x).normalized()
		var rr := maxf(a.x, b.x)
		for s in sides:
			var t0 := TAU * s / sides
			var t1 := TAU * (s + 1) / sides
			var d0 := Vector3(sin(t0), 0, cos(t0))
			var d1 := Vector3(sin(t1), 0, cos(t1))
			var n0 := d0 * sl.x + Vector3.UP * sl.y
			var n1 := d1 * sl.x + Vector3.UP * sl.y
			_quad(0, col, [at + d0 * a.x + Vector3.UP * a.y, at + d1 * a.x + Vector3.UP * a.y, at + d1 * b.x + Vector3.UP * b.y, at + d0 * b.x + Vector3.UP * b.y],
				[n0, n1, n1, n0], [Vector2(t0 * rr, run), Vector2(t1 * rr, run), Vector2(t1 * rr, run + len), Vector2(t0 * rr, run + len)])
		run += len

## Outline of a pointed arch, bottom left round to bottom right, in the plane of the wall.
func _arch_pts(w: float, h: float) -> Array:
	var pts := [Vector2(-w * 0.5, 0)]
	var spring := h - w * 0.87
	for i in 6:
		var a := PI - i / 5.0 * PI / 3.0
		pts.append(Vector2(w * 0.5 + cos(a) * w, spring + sin(a) * w))
	for i in range(4, -1, -1):
		var a := i / 5.0 * PI / 3.0
		pts.append(Vector2(-w * 0.5 + cos(a) * w, spring + sin(a) * w))
	pts.append(Vector2(w * 0.5, 0))
	return pts

func _round_pts(r: float) -> Array:
	var pts := []
	for i in 21:
		var a := TAU * i / 20.0
		pts.append(Vector2(sin(a) * r, cos(a) * r))
	return pts

## A framed opening on a wall: glass (or wood) panel with a raised stone surround.
func opening(at: Vector3, out: Vector3, inner: Array, outer: Array, depth := 0.22, fill := -1.0) -> void:
	var t := Vector3.UP.cross(out).normalized()
	var seedc := Color(fposmod(at.x * 0.137 + at.y * 0.311 + at.z * 0.073, 1.0), 0, 0)
	var mid := Vector2.ZERO
	for p in inner:
		mid += p
	mid /= inner.size()
	var f := func(p: Vector2, d: float) -> Vector3: return at + t * p.x + Vector3.UP * p.y + out * d
	for i in inner.size():
		var a: Vector2 = inner[i]
		var b: Vector2 = inner[(i + 1) % inner.size()]
		var tri := [f.call(mid, 0.04), f.call(a, 0.04), f.call(b, 0.04)]
		if fill < 0.0:
			_tri(1, seedc, tri, [out, out, out], [mid, a, b])
		else:
			_tri(0, WOOD, tri, [out, out, out], [mid, a, b])
		if i == inner.size() - 1:
			break     # the sill closes the panel but has no frame
		var oa: Vector2 = outer[i]
		var ob: Vector2 = outer[i + 1]
		face(TRIM, f.call(a, depth), f.call(b, depth), f.call(ob, depth), f.call(oa, depth), out)
		var e := ob - oa
		var on := (t * -e.y + Vector3.UP * e.x).normalized()
		face(TRIM, f.call(oa, depth), f.call(ob, depth), f.call(ob, -0.1), f.call(oa, -0.1), on)
		face(TRIM * Color(0.5, 0.5, 0.5, 1), f.call(a, depth), f.call(b, depth), f.call(b, 0.03), f.call(a, 0.03), -on)

func window(at: Vector3, out: Vector3, w: float, h: float) -> void:
	var o := _arch_pts(w + 0.36, h + 0.3)
	opening(at, out, _arch_pts(w, h), o)
	var t := Vector3.UP.cross(out).normalized()
	box(TRIM, Vector3(-w * 0.5 - 0.3, -0.25, -0.1), Vector3(w * 0.5 + 0.3, 0.0, 0.34), Transform3D(Basis(t, Vector3.UP, out), at))

func merlons(a: Vector3, b: Vector3, thick := 0.6, col := STONE) -> void:
	var len := a.distance_to(b)
	var d := (b - a) / len
	var out := Vector3(-d.z, 0, d.x)
	var cnt := maxi(1, int(len / 1.9))
	var xf := Basis(d, Vector3.UP, out)
	for i in cnt:
		var p := a + d * (i + 0.5) * len / cnt
		box(col, Vector3(-0.55, 0.0, -thick * 0.5), Vector3(0.55, 1.15, thick * 0.5), Transform3D(xf, p))
		box(TRIM, Vector3(-0.62, 1.15, -thick * 0.5 - 0.07), Vector3(0.62, 1.28, thick * 0.5 + 0.07), Transform3D(xf, p))
	box(col, Vector3(0, -0.05, -thick * 0.5), Vector3(len, 0.45, thick * 0.5), Transform3D(xf, a))

func flag(at: Vector3, w: float, h: float) -> void:
	var cols := 6
	for i in cols:
		var x0 := float(i) / cols
		var x1 := float(i + 1) / cols
		var p := []
		var uv := []
		for q in [[x0, 0.0], [x1, 0.0], [x1, 1.0], [x0, 1.0]]:
			p.append(at + Vector3(q[0] * w, -q[1] * h * (1.0 - q[0] * 0.35), 0))
			uv.append(Vector2(q[1], q[0] * 0.999))
		_quad(2, Color(x1, 0, 0), p, [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK], uv)

## Long heraldic banner hanging flat against a wall, swallow-tailed.
func banner(at: Vector3, out: Vector3, w: float, h: float) -> void:
	var t := Vector3.UP.cross(out).normalized()
	var rows := 10
	for i in rows:
		for j in 2:
			var p := []
			var uv := []
			for q in [[j, i], [j + 1, i], [j + 1, i + 1], [j, i + 1]]:
				var x: float = q[0] * 0.5
				var y: float = float(q[1]) / rows
				var drop := y * h + (0.0 if q[0] == 1 else (w * 0.45 if q[1] == rows else 0.0)) - (0.0 if q[1] < rows else w * 0.2)
				p.append(at + t * (x - 0.5) * w - Vector3.UP * drop + out * 0.28)
				uv.append(Vector2(x, y))
			_quad(2, Color(float(i + 1) / rows * 0.8, 0, 0), p, [out, out, out, out], uv)
	box(GOLD, Vector3(-w * 0.58, -0.06, 0.1), Vector3(w * 0.58, 0.06, 0.34), Transform3D(Basis(t, Vector3.UP, out), at))

## Round tower: battered foot, string courses, corbelled crown with merlons, bell-cast roof.
func tower(at: Vector3, r: float, h: float, roof: float, look := PI * 0.5, wins := 3, top_only := false) -> void:
	var sides := 22 if r > 2.0 else 12
	if top_only:   # bracketed out from a wall rather than standing on the ground
		lathe(STONE, at, [Vector2(0.1, -r * 2.4), Vector2(r * 0.55, -r * 1.3), Vector2(r, -0.3), Vector2(r, 0.0)], sides)
		lathe(STONE, at, [Vector2(r, 0.0), Vector2(r, h - 0.9)], sides)
	else:
		lathe(STONE, at, [Vector2(r * 1.34, -8.0), Vector2(r * 1.30, 0.0), Vector2(r * 1.08, 2.2), Vector2(r, 3.4), Vector2(r, h - 2.4)], sides)
	var y0 := h - (0.9 if top_only else 2.4)
	lathe(PALE, at, [Vector2(r, y0), Vector2(r * 1.10, y0 + 0.5), Vector2(r * 1.24, h - 0.5), Vector2(r * 1.24, h + 0.2)], sides)
	lathe(TRIM, at, [Vector2(r * 1.24, h + 0.12), Vector2(r * 1.30, h + 0.16), Vector2(r * 1.30, h + 0.34), Vector2(0.0, h + 0.34)], sides)
	if not top_only:
		var corb := int(r * 5.0)
		for i in corb:
			var a := TAU * i / corb
			var d := Vector3(sin(a), 0, cos(a))
			box(TRIM, Vector3(-0.16, -1.0, -0.1), Vector3(0.16, 0.0, r * 0.24), Transform3D(Basis(Vector3.UP.cross(d), Vector3.UP, d), at + d * r + Vector3(0, h - 0.6, 0)))
		for f in [0.36, 0.68]:
			lathe(TRIM, at, [Vector2(r, h * f - 0.2), Vector2(r * 1.06, h * f - 0.12), Vector2(r * 1.06, h * f + 0.1), Vector2(r, h * f + 0.2)], sides)
	var m := int(TAU * r * 1.2 / 1.7)
	for i in m:
		var a := TAU * (i + 0.5) / m
		var d := Vector3(sin(a), 0, cos(a))
		var mw := minf(0.5, r * 0.22)
		box(PALE, Vector3(-mw, 0, -0.25), Vector3(mw, 1.0, 0.2), Transform3D(Basis(Vector3.UP.cross(d), Vector3.UP, d), at + d * r * 1.16 + Vector3(0, h + 0.3, 0)))
	var eave := h + (1.0 if top_only else 2.3)
	lathe(STONE, at, [Vector2(r * 0.88, h + 0.2), Vector2(r * 0.88, eave + 0.3)], sides)
	lathe(SLATE, at, [Vector2(r * 1.16, eave - 0.1), Vector2(r * 0.96, eave + roof * 0.08), Vector2(r * 0.72, eave + roof * 0.26), Vector2(r * 0.40, eave + roof * 0.58), Vector2(0.07, eave + roof)], sides)
	lathe(DARK, at, [Vector2(r * 0.86, eave - 0.1), Vector2(r * 1.16, eave - 0.1)], sides)
	var tip := eave + roof
	lathe(GOLD, at, [Vector2(0.10, tip - 0.5), Vector2(0.24, tip - 0.1), Vector2(0.24, tip + 0.15), Vector2(0.05, tip + 0.45), Vector2(0.05, tip + 2.6), Vector2(0.0, tip + 2.9)], 8)
	flag(at + Vector3(0.05, tip + 2.5, 0), maxf(1.6, r * 0.75), maxf(0.9, r * 0.36))
	# windows climb the shaft on the visible side
	for k in wins:
		var yy := lerpf(h * 0.24 + 1.0, h * 0.80 - 1.0, float(k) / maxf(1.0, wins - 1)) if not top_only else h * 0.35
		for q in [-1.1, 0.0, 1.1]:
			var a: float = look + q + (0.5 if k % 2 else 0.0)
			var d := Vector3(cos(a), 0, sin(a))
			window(at + d * (r - 0.02) + Vector3(0, yy, 0), d, minf(0.85, r * 0.32), minf(2.3, r * 0.85))

func gable(x0: float, x1: float, z0: float, z1: float, eave: float, ridge: float) -> void:
	var mid := (x0 + x1) * 0.5
	for s in [-1.0, 1.0]:
		var ex: float = mid + (x1 - x0) * 0.5 * s + 0.7 * s
		var nr := Vector3(s * (ridge - eave), absf(ex - mid), 0).normalized()
		var lo := eave - 0.5
		_quad(0, SLATE, [Vector3(ex, lo, z0), Vector3(ex, lo, z1), Vector3(mid, ridge, z1), Vector3(mid, ridge, z0)], [nr, nr, nr, nr],
			[Vector2(z0, 0), Vector2(z1, 0), Vector2(z1, Vector2(ex - mid, ridge - lo).length()), Vector2(z0, Vector2(ex - mid, ridge - lo).length())])
	for z in [z0 + 0.4, z1 - 0.4]:
		var out := Vector3(0, 0, -1.0 if z < (z0 + z1) * 0.5 else 1.0)
		_tri(0, STONE, [Vector3(x0, eave - 0.2, z), Vector3(x1, eave - 0.2, z), Vector3(mid, ridge - 0.5, z)], [out, out, out], [Vector2(x0, eave), Vector2(x1, eave), Vector2(mid, ridge)])
		# stone coping up both slopes
		for s in [-1.0, 1.0]:
			var a := Vector3(mid + (x1 - x0) * 0.5 * s + 0.8 * s, eave - 0.6, z)
			var b := Vector3(mid, ridge + 0.2, z)
			var d := (b - a).normalized()
			box(TRIM, Vector3(0, -0.15, -0.5), Vector3(a.distance_to(b), 0.35, 0.5), Transform3D(Basis(d, Vector3.BACK.cross(d) , Vector3.BACK), a))

func curtain(a: Vector3, b: Vector3, h := 9.0) -> void:
	var d := (b - a).normalized()
	var out := Vector3(-d.z, 0, d.x)
	var len := a.distance_to(b)
	var xf := Transform3D(Basis(d, Vector3.UP, out), a)
	box(STONE, Vector3(0, -8, -1.2), Vector3(len, h, 1.2), xf)
	for s in [-1.0, 1.0]:
		box(TRIM, Vector3(0, h - 0.8, 1.2 * s - 0.15), Vector3(len, h - 0.45, 1.2 * s + 0.15), xf)
		merlons(a + out * 1.05 * s + Vector3(0, h, 0), b + out * 1.05 * s + Vector3(0, h, 0), 0.5)
	var k := 4.0
	while k < len - 2.0:    # buttresses
		for s in [-1.0, 1.0]:
			box(PALE, Vector3(k - 0.6, -8, minf(1.2 * s, 2.0 * s)), Vector3(k + 0.6, h * 0.72, maxf(1.2 * s, 2.0 * s)), xf)
		k += 6.0

# ---------------- the buildings ----------------

static func castle() -> ArrayMesh:
	var b := StorySet.new()
	var F := Vector3.BACK     # +z, towards the plaza
	# terrace and the grand stair
	b.box(PALE, Vector3(-23, -8, -52), Vector3(23, 3, -19.5))
	b.box(TRIM, Vector3(-23.3, 2.7, -52), Vector3(23.3, 3.02, -19.2))
	for i in 10:
		b.box(TRIM if i % 2 == 0 else Color(0.66, 0.62, 0.55, 0.0), Vector3(-5.5, -1, -19.5 + (9 - i) * 0.62), Vector3(5.5, 0.3 * (i + 1), -18.8 + (9 - i) * 0.62 + 0.1))
	for s in [-1.0, 1.0]:
		b.box(PALE, Vector3(minf(5.5 * s, 6.7 * s), -1, -19.5), Vector3(maxf(5.5 * s, 6.7 * s), 3.6, -12.6))
		b.lathe(TRIM, Vector3(6.1 * s, 3.6, -13.4), [Vector2(0.75, 0), Vector2(0.45, 0.3), Vector2(0.4, 1.2), Vector2(0.95, 1.7), Vector2(0.95, 1.95), Vector2(0, 1.8)], 12)
		b.merlons(Vector3(7.2 * s, 3, -19.8), Vector3(22.6 * s, 3, -19.8))
	# the great hall
	b.box(STONE, Vector3(-8, 3, -44), Vector3(8, 22, -21))
	b.gable(-8, 8, -44, -20.6, 22, 34)
	b.opening(Vector3(0, 3.0, -21), F, b._arch_pts(4.4, 7.4), b._arch_pts(5.6, 8.4), 0.5, 1.0)
	b.opening(Vector3(0, 3.0, -21), F, b._arch_pts(5.7, 8.5), b._arch_pts(7.0, 9.6), 0.25, 1.0)
	for i in [-1, 0, 1]:
		b.window(Vector3(i * 3.0, 13.4 + (1.0 if i == 0 else 0.0), -21), F, 1.7, 6.4)
	b.opening(Vector3(0, 25.6, -21.0), F, b._round_pts(2.1), b._round_pts(2.6), 0.35)
	b.box(TRIM, Vector3(-8.2, 12.2, -44.2), Vector3(8.2, 12.6, -20.7))
	b.box(TRIM, Vector3(-8.3, 21.5, -44.3), Vector3(8.3, 22.1, -20.6))
	for s in [-1.0, 1.0]:
		for k in 5:
			var z := -42.0 + k * 4.6
			b.box(PALE, Vector3(minf(8 * s, 9.5 * s), 3, z - 0.6), Vector3(maxf(8 * s, 9.5 * s), 17, z + 0.6))
			b.window(Vector3(8 * s, 13, z + 2.3), Vector3(s, 0, 0), 1.4, 6.0)
		b.banner(Vector3(5.6 * s, 18.5, -21), F, 2.0, 9.0)
		# flanking towers, wings, outer towers: stepping down from the spire
		b.tower(Vector3(10.2 * s, 3, -21.5), 2.9, 25, 14, PI * 0.5, 4)
		b.box(STONE, Vector3(minf(8 * s, 19 * s), 3, -40), Vector3(maxf(8 * s, 19 * s), 14.5, -27))
		b.merlons(Vector3(8 * s, 14.5, -27.3), Vector3(19 * s, 14.5, -27.3))
		b.box(TRIM, Vector3(minf(8 * s, 19.2 * s), 13.6, -40), Vector3(maxf(8 * s, 19.2 * s), 14.1, -26.8))
		for k in 2:
			b.window(Vector3((14.2 + k * 2.8) * s, 7.5, -27), F, 1.2, 4.0)
		b.tower(Vector3(19.0 * s, 3, -28), 2.7, 18, 11, PI * 0.5, 3)
		b.tower(Vector3(18.5 * s, 3, -44), 3.6, 31, 17, PI * 0.5, 4)
		b.tower(Vector3(8.2 * s, 24, -43.6), 1.3, 5.0, 7.5, PI * 0.5, 1, true)
		# walls
		b.curtain(Vector3(WALL_X * s, 0, -46), Vector3(WALL_X * s, 0, GATE_Z))
		b.curtain(Vector3(WALL_X * s, 0, GATE_Z), Vector3(7.5 * s, 0, GATE_Z))
		b.tower(Vector3(WALL_X * s, 0, GATE_Z), 3.4, 14, 9, -PI * 0.5, 2)
		b.tower(Vector3(WALL_X * s, 0, -24), 3.0, 13, 8, PI * 0.5, 2)
		if s > 0.0:
			b.tower(Vector3(WALL_X, 0, FALL_AT.z), 3.0, 14, 9, PI, 2)
		b.banner(Vector3(16 * s, 8.0, GATE_Z - 1.25), Vector3.FORWARD, 1.8, 5.4)
	# the great spire, with four turrets clinging to its crown
	b.tower(Vector3(0, 3, -39), 5.2, 46, 26, PI * 0.5, 5)
	for k in 4:
		var a := PI * 0.25 + k * PI * 0.5
		b.tower(Vector3(sin(a) * 5.6, 40, -39 + cos(a) * 5.6), 1.25, 8.0, 8.0, PI * 0.5, 1, true)
	# gatehouse
	for s in [-1.0, 1.0]:
		b.tower(Vector3(6.6 * s, 0, GATE_Z), 3.3, 17, 10, -PI * 0.5, 3)
	var pts := b._arch_pts(6.0, 8.0)
	for side in [-1.0, 1.0]:
		var z: float = GATE_Z + 1.9 * side
		for i in pts.size() - 1:
			var p: Vector2 = pts[i]
			var q: Vector2 = pts[i + 1]
			b.face(STONE, Vector3(p.x, p.y, z), Vector3(q.x, q.y, z), Vector3(q.x, 14, z), Vector3(p.x, 14, z), Vector3(0, 0, side))
			if side > 0.0:
				var e := q - p
				b.face(PALE, Vector3(p.x, p.y, z), Vector3(q.x, q.y, z), Vector3(q.x, q.y, z - 3.8), Vector3(p.x, p.y, z - 3.8), Vector3(e.y, -e.x, 0).normalized())
		for s in [-1.0, 1.0]:
			b.box(STONE, Vector3(minf(3 * s, 5 * s), 0, GATE_Z - 1.9), Vector3(maxf(3 * s, 5 * s), 14, GATE_Z + 1.9))
		b.merlons(Vector3(-4, 14, z - 0.2 * side), Vector3(4, 14, z - 0.2 * side))
		b.banner(Vector3(0, 13.2, z), Vector3(0, 0, side), 2.0, 4.4)
	b.box(STONE, Vector3(-5, 13.6, GATE_Z - 1.9), Vector3(5, 14, GATE_Z + 1.9))
	for i in 7:     # raised portcullis
		b.box(DARK, Vector3(-2.7 + i * 0.9 - 0.07, 5.4, GATE_Z - 0.07), Vector3(-2.7 + i * 0.9 + 0.07, 8.0, GATE_Z + 0.07))
	# braziers along the road, banner poles round the plaza
	for s in [-1.0, 1.0]:
		for z in BRAZIERS:
			b.lathe(PALE, Vector3(4.7 * s, 0, z), [Vector2(0.55, 0), Vector2(0.55, 0.25), Vector2(0.26, 0.5), Vector2(0.22, 1.5), Vector2(0.36, 1.7)], 10)
			b.lathe(DARK, Vector3(4.7 * s, 0, z), [Vector2(0.30, 1.65), Vector2(0.62, 2.0), Vector2(0.55, 2.02), Vector2(0.0, 1.85)], 10)
		for z in [-6.5, 0.0, 6.5]:
			var x: float = (9.4 if z == 0.0 else 7.6) * s
			b.lathe(WOOD, Vector3(x, 0, z), [Vector2(0.16, 0), Vector2(0.09, 7.0)], 8)
			b.lathe(GOLD, Vector3(x, 6.9, z), [Vector2(0.09, 0), Vector2(0.2, 0.15), Vector2(0.12, 0.4), Vector2(0, 0.9)], 8)
			b.banner(Vector3(x - 0.85 * s, 6.6, z - 0.2), Vector3.BACK, 1.5, 4.2)
	return b.commit()

static func fallen_tower() -> ArrayMesh:
	var b := StorySet.new()
	b.tower(Vector3.ZERO, 3.4, 17, 10, 0.0, 3)
	return b.commit()

static func house() -> ArrayMesh:
	var b := StorySet.new()
	b.box(Color(0.62, 0.55, 0.44, 0.0), Vector3(-2.6, -2, -3.4), Vector3(2.6, 3.4, 3.4))
	b.box(STONE, Vector3(-2.75, -2, -3.55), Vector3(2.75, 1.0, 3.55))
	for x in [-2.65, 0.0, 2.65]:
		for z in [-3.45, 3.45]:
			b.box(WOOD, Vector3(x - 0.14, 1.0, z - 0.1), Vector3(x + 0.14, 3.5, z + 0.1))
	b.gable(-2.6, 2.6, -3.9, 3.9, 3.4, 7.0)
	b.box(STONE, Vector3(1.2, 4.0, -1.6), Vector3(2.0, 8.0, -0.8))
	b.window(Vector3(-1.3, 1.5, 3.4), Vector3.BACK, 0.7, 1.3)
	b.window(Vector3(1.3, 1.5, 3.4), Vector3.BACK, 0.7, 1.3)
	b.window(Vector3(2.6, 1.5, 1.0), Vector3.RIGHT, 0.7, 1.3)
	b.window(Vector3(-2.6, 1.5, 1.0), Vector3.LEFT, 0.7, 1.3)
	return b.commit()

# ---------------- the land ----------------

static var _fn: FastNoiseLite
static var _ridge: FastNoiseLite

static func height(x: float, z: float) -> float:
	if _fn == null:
		_fn = FastNoiseLite.new()
		_fn.seed = 5
		_fn.frequency = 0.012
		_ridge = FastNoiseLite.new()
		_ridge.seed = 21
		_ridge.frequency = 0.0075
		_ridge.fractal_type = FastNoiseLite.FRACTAL_RIDGED
		_ridge.fractal_octaves = 4
	var d := Vector2(maxf(absf(x) - 29.0, 0.0), maxf(maxf(z - 29.0, -54.0 - z), 0.0)).length()
	if d <= 0.0:
		return -0.02
	var h := -17.0 * smoothstep(0.0, 64.0, d) + _fn.get_noise_2d(x, z) * 9.0 * smoothstep(8.0, 55.0, d)
	var r := Vector2(x, z + 10.0).length()
	var m := smoothstep(140.0, 330.0, r)
	h += m * (26.0 + (_ridge.get_noise_2d(x, z) * 0.5 + 0.5) * 105.0)
	return h

static func land() -> ArrayMesh:
	const N := 150
	const STEP := 5.4
	var vs := PackedVector3Array()
	var ns := PackedVector3Array()
	var ix := PackedInt32Array()
	for j in N + 1:
		for i in N + 1:
			var x := (i - N * 0.5) * STEP
			var z := (j - N * 0.5) * STEP - 30.0
			vs.append(Vector3(x, height(x, z), z))
			ns.append(Vector3(height(x - 2, z) - height(x + 2, z), 4.0, height(x, z - 2) - height(x, z + 2)).normalized())
	for j in N:
		for i in N:
			var a := j * (N + 1) + i
			ix.append_array([a, a + 1, a + N + 1, a + 1, a + N + 2, a + N + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	arr[Mesh.ARRAY_NORMAL] = ns
	arr[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m
