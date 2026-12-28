class_name Flora extends RefCounted
## The plants of the jungle. Trees, palms, bananas, bamboo and vines are built here from few triangles; ferns and broad leaves are the scanned CC0 plants.
var v: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]; var n: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]; var u: Array[PackedVector2Array] = [PackedVector2Array(), PackedVector2Array(), PackedVector2Array()]; var c: Array[PackedColorArray] = [PackedColorArray(), PackedColorArray(), PackedColorArray()]; var ix: Array[PackedInt32Array] = [PackedInt32Array(), PackedInt32Array(), PackedInt32Array()]
var ghost: Flora # a giant only: its simple shape for the shadow
var r := RandomNumberGenerator.new() # 0 = bark, 1 = leaves, 2 = flowers
static func shadow_of(s: int, k: Dictionary) -> ArrayMesh: # the shadow shape of the giant with the same seed
	var f := Flora.new(); f.r.seed = s; f.sort = k; f.giant(); var a := ShaderMaterial.new(); a.shader = load("res://shaders/ghost.gdshader"); var b: ShaderMaterial = a.duplicate(); b.set_shader_parameter("tex", load("res://assets/jungle/soft_crown1.png")); b.set_shader_parameter("leafy", 1.0); return f.ghost._join([[0, a], [1, b]])
# the kinds of trees and bushes. leaf colour, how much of it, 1 = only some of the leaves; bark colour. Greens stay deep; gold, copper, pink and dry ones stand between them like in a real Indian forest
# form: height, thickness of the trunk, number of limbs, their length, size of the clouds, where the limbs begin (0 ground, 1 top), vines, lean
const TREES := [
	{"tint": Color(0.80, 0.86, 0.72), "bark": Color(0.62, 0.52, 0.42), "form": [13.5, 0.27, 5, 2.3, 1.75, 0.50, 1, 0.5]}, # sal: tall and slim, deep green
	{"tint": Color(0.98, 0.90, 0.62), "bark": Color(0.78, 0.74, 0.66), "form": [8.5, 0.20, 4, 1.9, 1.55, 0.45, 0, 1.3]}, # olive, middle size, leaning
	{"tint": Color(0.60, 0.80, 0.78), "bark": Color(0.46, 0.42, 0.38), "form": [14.0, 0.62, 6, 4.6, 2.50, 0.42, 2, 0.8]}, # banyan: the only fat one, rare
	{"dye": Color(0.60, 0.34, 0.20), "dyed": 0.80, "some": 1.0, "bark": Color(0.52, 0.42, 0.34), "form": [6.6, 0.26, 5, 2.4, 1.70, 0.35, 0, 0.6]}, # mango: low, wide, copper young leaves
	{"dye": Color(0.86, 0.66, 0.20), "dyed": 0.88, "some": 0.75, "bark": Color(0.72, 0.66, 0.56), "form": [6.8, 0.13, 4, 1.7, 1.25, 0.45, 0, 1.0]}, # amaltas: gold, thin
	{"dye": Color(0.80, 0.50, 0.62), "dyed": 0.85, "some": 0.85, "bark": Color(0.56, 0.48, 0.44), "form": [5.8, 0.12, 4, 1.8, 1.20, 0.30, 0, 1.2]}, # kachnar: pink, thin, low fork
	{"dye": Color(0.52, 0.42, 0.26), "dyed": 0.85, "some": 0.5, "bark": Color(0.84, 0.78, 0.68), "form": [11.5, 0.22, 4, 1.6, 1.55, 0.60, 0, 0.6]}, # teak in the dry months: tan, straight
	{"tint": Color(0.90, 0.92, 0.66), "bark": Color(1.0, 0.95, 0.84), "form": [9.5, 0.11, 3, 1.0, 1.10, 0.62, 0, 0.9]}, # a pale pole with a small light crown
	{"tint": Color(0.74, 0.86, 0.66), "bark": Color(0.50, 0.44, 0.36), "form": [5.0, 0.075, 3, 0.8, 0.90, 0.55, 0, 0.8]}] # a young tree
static func trunk_of(k: int) -> float: return TREES[k].form[1] * 1.35
const BUSHES := [{"tint": Color(0.74, 0.74, 0.62)}, {"tint": Color(0.92, 0.76, 0.54)}, {"dye": Color(0.52, 0.20, 0.20), "dyed": 0.8, "some": 0.8}, {"dye": Color(0.85, 0.80, 0.74), "dyed": 0.8, "some": 1.0}, {"dye": Color(0.56, 0.45, 0.27), "dyed": 0.8, "some": 0.4}]
const SMALL := [{"tint": Color(0.86, 0.88, 0.70), "bark": Color(0.56, 0.48, 0.40)}, {"dye": Color(0.82, 0.52, 0.64), "dyed": 0.88, "some": 0.8, "bark": Color(0.48, 0.40, 0.38)}, {"dye": Color(0.86, 0.66, 0.20), "dyed": 0.88, "some": 0.7, "bark": Color(0.62, 0.54, 0.44)}, {"dye": Color(0.88, 0.84, 0.76), "dyed": 0.85, "some": 1.0, "bark": Color(0.70, 0.66, 0.58)}, {"dye": Color(0.56, 0.26, 0.20), "dyed": 0.85, "some": 0.7, "bark": Color(0.44, 0.36, 0.32)}, {"slim": 2.3, "tint": Color(0.95, 0.96, 0.66), "bark": Color(0.62, 0.55, 0.44)}, {"slim": 3.4, "tint": Color(0.78, 0.88, 0.68), "bark": Color(0.54, 0.47, 0.38)}]
var sort := {}
static func dress(m: Dictionary, k: Dictionary) -> Dictionary: # colours of a kind into the numbers of the leaf material
	for q in k: if q != "bark" and q != "form" and q != "slim": m[q] = k[q]
	return m
static func make(what: String, s: int, sort_ := {}) -> ArrayMesh: var f := Flora.new(); f.r.seed = s; f.sort = sort_; f.call(what); var m := f.mesh(what); m.set_meta("tops", f.tops); return m
func _p(k: int, p: Vector3, nn: Vector3, uv: Vector2, col := Color.WHITE) -> int: v[k].append(p); n[k].append(nn); u[k].append(uv); c[k].append(col); return v[k].size() - 1
func _q(k: int, a: int, b: int, d: int, e: int) -> void: ix[k].append_array([a, b, d, b, e, d])
static func _x(y: Vector3) -> Vector3: return y.cross(Vector3(0.31, 0.1, 0.94)).normalized()
func tube(pts: Array, rad: Array, sides: int, col: Color, tex := 1.0, root := 0.0) -> void: # root: how far the wings at the foot of a giant tree reach out
	var first := v[0].size(); var len_ := 0.0; var ph := r.randf() * TAU; var fins := r.randi_range(4, 6)
	for i in pts.size():
		var y: Vector3 = ((pts[mini(i + 1, pts.size() - 1)] as Vector3) - (pts[maxi(i - 1, 0)] as Vector3)).normalized(); var x := _x(y); var z := x.cross(y); if i > 0: len_ += (pts[i] as Vector3).distance_to(pts[i - 1])
		for k in sides + 1:
			var a := TAU * k / sides; var d := x * cos(a) + z * sin(a); var w: float = rad[i]; var fin := pow(maxf(cos(a * fins + ph), 0.0), 2.0) * root * exp(-len_ * 0.75) if root > 0.0 else 0.0
			_p(0, (pts[i] as Vector3) + d * (w + fin), (d + y * fin * 0.3).normalized(), Vector2(a / TAU * maxf(1.0, roundf(rad[0] * 5.0)) * tex, len_ * 0.42 * tex), col)
	for i in pts.size() - 1: for k in sides: var a := first + i * (sides + 1) + k; _q(0, a, a + sides + 1, a + 1, a + sides + 2)
func blade(from: Vector3, dir: Vector3, long: float, wide: float, rise: float, droop: float, seg: int, fold: float, petal := false) -> void: # one big leaf: up along dir, then hanging down
	var side := dir.cross(Vector3.UP).normalized(); var p := from; var last := -1; var ang := rise
	for i in seg + 1:
		var t := float(i) / seg; var f := dir * cos(ang) + Vector3.UP * sin(ang); var up := (-dir * sin(ang) + Vector3.UP * cos(ang)); var w := wide * 0.5; var y := 1.0 - t; var col := Color(lerpf(0.15, 1.0, sqrt(t)), 0.0 if petal else 1.0, 1.0); var nn := (up * 0.6 + Vector3.UP * 0.6).normalized()
		var a := _p(1, p - side * w * cos(fold) - up * w * sin(fold), (nn - side * 0.35).normalized(), Vector2(0, y), col); _p(1, p, nn, Vector2(0.5, y), col * Color(0.8, 1, 1)); _p(1, p + side * w * cos(fold) - up * w * sin(fold), (nn + side * 0.35).normalized(), Vector2(1, y), col)
		if last >= 0: _q(1, last, a, last + 1, a + 1); _q(1, last + 1, a + 1, last + 2, a + 2)
		last = a; p += f * long / seg; ang -= droop / seg * (0.5 + t)
func card(p: Vector3, x: Vector3, y: Vector3, soft: Vector3, flip := false, ao := 1.0) -> void: var q := Color(ao, 1, 1); var a := _p(1, p - x - y, soft, Vector2(1 if flip else 0, 1), q); _p(1, p + x - y, soft, Vector2(0 if flip else 1, 1), q); _p(1, p - x + y, soft, Vector2(1 if flip else 0, 0), q); _p(1, p + x + y, soft, Vector2(0 if flip else 1, 0), q); _q(1, a, a + 2, a + 1, a + 3)
func banana() -> void:
	for k in r.randi_range(2, 3):
		var o := Vector3(r.randf_range(-.6, .6), 0, r.randf_range(-.6, .6)) * (1.0 if k > 0 else 0.2); var h := r.randf_range(0.9, 2.0) * (1.0 if k == 0 else 0.6); var top := o + Vector3(r.randf_range(-.12, .12), h, r.randf_range(-.12, .12)); tube([o - Vector3.UP * 0.2, o + (top - o) * 0.5, top], [0.14, 0.12, 0.07], 7, Color(0.62, 0.86, 0.36, 0.25))
		var m := r.randi_range(6, 8); for i in m: var a := i * 2.4 + r.randf() * 0.4; blade(top - Vector3.UP * 0.1, Vector3(cos(a), 0, sin(a)), r.randf_range(1.7, 2.6) * (1.0 if k == 0 else 0.75), r.randf_range(0.50, 0.68), r.randf_range(0.75, 1.35), r.randf_range(1.5, 2.2), 5, 0.30)
func _crown(top: Vector3, m: int, long: float, wide: float) -> void:
	for i in m: var a := i * 2.4 + r.randf() * 0.3; var k := float(i) / m; blade(top, Vector3(cos(a), 0, sin(a)), long * r.randf_range(0.85, 1.1), wide, lerpf(1.25, 0.15, k), lerpf(1.7, 1.5, k), 5, 0.42)
func palm() -> void:
	var h := r.randf_range(5.0, 8.0); var l := Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)) * 0.9; var pts := []; var rad := []
	for i in 7: var t := i / 6.0; pts.append(l * t * t + Vector3.UP * (h * t - 0.25)); rad.append(lerpf(0.21, 0.12, t))
	tube(pts, rad, 8, Color(0.80, 0.74, 0.62, 0.7), 1.4); _crown(pts[6], 15, 3.1, 1.25)
func treefern() -> void:
	var h := r.randf_range(0.5, 1.7); tube([Vector3(0, -0.2, 0), Vector3(0.05, h, 0.03)], [0.13, 0.10], 7, Color(0.45, 0.36, 0.27, 0.9), 1.5); _crown(Vector3(0.05, h, 0.03), 12, 2.0, 0.92)
func bloom() -> void: # a tall red jungle flower between broad leaves
	for i in 7: var a := i * 2.4 + r.randf() * 0.4; blade(Vector3(cos(a), 0, sin(a)) * 0.08, Vector3(cos(a), 0, sin(a)), r.randf_range(0.9, 1.35), r.randf_range(0.24, 0.32), r.randf_range(1.0, 1.4), r.randf_range(1.0, 1.7), 5, 0.3)
	for k in 3:
		var a := k * 2.1 + r.randf(); var top := Vector3(cos(a) * 0.22, r.randf_range(0.8, 1.35), sin(a) * 0.22); tube([Vector3(cos(a), 0, sin(a)) * 0.05, top], [0.018, 0.012], 5, Color(0.45, 0.60, 0.25, 0.0))
		for i in 7: var b := i * 2.6; blade(top - Vector3.UP * 0.035 * i, Vector3(cos(b), 0, sin(b)), 0.24, 0.085, 0.95, 0.5, 2, 0.5, true)
func bamboo() -> void:
	for k in 13:
		var a := r.randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var o := d * r.randf_range(0.05, 0.85); var h := r.randf_range(6.0, 10.5); var b := d * r.randf_range(0.6, 2.6); var pts := []; var rad := []; var g := r.randf_range(0.8, 1.15)
		for i in 5: var t := i / 4.0; pts.append(o + b * t * t * t + Vector3.UP * (h * t * (1.0 - 0.08 * t) - 0.2)); rad.append(lerpf(0.052, 0.018, t))
		tube(pts, rad, 5, Color(0.75 * g, 1.15 * g, 0.34 * g, 0.0), 0.7)
		for i in 7: var t := r.randf_range(0.32, 1.0); var p := o + b * t * t * t + Vector3.UP * h * t * (1.0 - 0.08 * t); var e := r.randf() * TAU; var s := r.randf_range(0.75, 1.15); card(p + Vector3.UP * s * 0.4, Vector3(cos(e), 0.1, sin(e)) * s, Vector3(sin(e) * 0.5, 0.95, -cos(e) * 0.5) * s, Vector3(cos(e) * 0.4, 0.85, sin(e) * 0.4).normalized(), false, clampf(t * 1.1 - 0.05, 0.25, 1.0))
var tops := [] # middle and size of every cloud of leaves: from there leaves fall, see breeze.gd
func giant() -> void:
	var g: Array = sort.form; var h: float = g[0] * r.randf_range(0.95, 1.05); var w: float = g[1]; var a0 := r.randf() * TAU; var lean := Vector3(cos(a0), 0, sin(a0)) * float(g[7]); var bend := minf(0.16 + w * 0.2, 0.25); var pts := []; var rad := []; var col: Color = sort.get("bark", Color(0.7, 0.66, 0.58)); var ts := [0.0, 0.025, 0.06, 0.12, 0.25, 0.45, 0.7, 1.0]
	for t in ts: pts.append(lean * t * t + Vector3(sin(t * 5.0) * bend, h * t - 0.35, cos(t * 4.0) * bend - bend)); rad.append(w * lerpf(1.0, 0.42, pow(t, 0.7)))
	tube(pts, rad, 14 if w > 0.4 else (10 if w > 0.18 else 7), col, 1.0, w * (2.3 if w > 0.4 else 1.0)); flex = clampf(lerpf(0.9, -0.65, (w - 0.07) / 0.45), -0.65, 0.9); ghost = Flora.new(); ghost.flex = flex; ghost.tube([pts[0], pts[3], pts[5], pts[7]], [rad[0] * 1.3, rad[3], rad[5], rad[7]], 6, col); var ends := [pts[7]]; var sizes := [float(g[4]) * 1.2]
	for i in int(g[2]):
		var a: float = i * TAU / g[2] + r.randf() * 0.7; var at_ := lerpf(g[5], 0.94, (i + r.randf()) / g[2]); var k_ := 0; while k_ < 6 and ts[k_ + 1] < at_: k_ += 1
		var s: Vector3 = (pts[k_] as Vector3).lerp(pts[k_ + 1], (at_ - ts[k_]) / (ts[k_ + 1] - ts[k_])); var d := Vector3(cos(a), 0, sin(a)); var l: float = g[3] * r.randf_range(0.55, 0.95); var e := s + d * l + Vector3.UP * l * r.randf_range(0.30, 0.65); tube([s, s + d * l * 0.5 + Vector3.UP * l * 0.12, e], [maxf(w * 0.34, 0.035), maxf(w * 0.22, 0.025), maxf(w * 0.10, 0.014)], 6 if w > 0.18 else 4, col); ends.append(e); sizes.append(float(g[4]) * r.randf_range(0.80, 1.22))
		for k in int(g[6]): # vines hang from the limbs of the old trees
			var q := s.lerp(e, r.randf_range(0.35, 1.0)); var long := r.randf_range(2.5, clampf(q.y - 1.6, 2.6, 9.0)); var sw := Vector3(r.randf_range(-.5, .5), 0, r.randf_range(-.5, .5)); var x := Vector3(cos(a + k), 0, sin(a + k)) * r.randf_range(0.15, 0.22)
			var f := -1
			for j in 5:
				var t := j / 4.0; var p := q - Vector3.UP * long * t + sw * sin(t * PI); var b := _p(1, p - x, Vector3.UP, Vector2(3.0, t * long / 2.4)); _p(1, p + x, Vector3.UP, Vector2(4.0, t * long / 2.4)); var was := f; f = b; if was >= 0: _q(1, was, b, was + 1, b + 1)
	var mid := Vector3.ZERO; for e: Vector3 in ends: mid += e / ends.size()
	for i in ends.size():
		var e: Vector3 = ends[i]; var big: float = sizes[i]; var a := i * 2.4; ghost.card(e + Vector3.UP * 0.3, Vector3(cos(a), 0.15, sin(a)) * big * 1.1, Vector3(-sin(a), 0.2, cos(a)) * big * 1.1, Vector3.UP); puff(e + Vector3.UP * big * 0.2, Vector3(big * r.randf_range(0.95, 1.2), big * r.randf_range(0.60, 0.80), big * r.randf_range(0.95, 1.2)), 15 if big > 1.4 else 11, mid - Vector3.UP * 1.5); tops.append(Vector4(e.x, e.y, e.z, big))
func puff(at: Vector3, rad: Vector3, cards: int, mid: Vector3, leaf_ := 0.62) -> void: # a full round cloud of leaves: a dark solid heart, leaf cards all round it that face outwards, light like on a ball
	var first := v[1].size(); var S := 7; var R := 4
	for j in R + 1: for i in S + 1: var th := PI * j / R; var ph := TAU * i / S; var d := Vector3(sin(th) * cos(ph), cos(th), sin(th) * sin(ph)); _p(1, at + d * rad * 0.66, d, Vector2(0.5, 0.5), Color(clampf(0.55 + d.y * 0.4, 0.3, 1.0), 1, 0))
	for j in R: for i in S: var a := first + j * (S + 1) + i; _q(1, a, a + S + 1, a + 1, a + S + 2)
	var off := r.randf() * TAU
	for i in cards:
		var y := 1.0 - 1.96 * (i + 0.5) / cards; var w := sqrt(maxf(1.0 - y * y, 0.0)); var a := i * 2.39996 + off; var d := Vector3(cos(a) * w, y, sin(a) * w); var p := at + d * rad * r.randf_range(0.70, 0.86); var x := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized(); var u_ := x.cross(d).normalized(); if u_.y < 0.0: u_ = -u_; x = -x
		var tilt := Basis(x, r.randf_range(-0.45, 0.25)) * Basis(d, r.randf_range(-0.5, 0.5)); var s := (rad.x + rad.y) * 0.5 * leaf_ * r.randf_range(0.88, 1.15); var out := (d * 0.75 + (p - mid).normalized() * 0.55 + Vector3.UP * 0.12).normalized(); card(p, tilt * x * s, tilt * u_ * s, out, r.randf() < 0.5, clampf(0.62 + d.y * 0.42, 0.18, 1.0))
func small() -> void: # a small tree at the height of the eyes: thin bent trunk, three or four round clouds
	if sort.has("slim"): # a sapling: a thin stem with one to three little clouds
		flex = 1.6; var hh: float = sort.slim * r.randf_range(0.9, 1.1); var li := Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)) * 0.45; var pp := []; var rr := []; for i in 5: var t := i / 4.0; pp.append(li * t * t + Vector3(sin(t * 4.0) * 0.06, hh * t - 0.15, 0)); rr.append(lerpf(0.045, 0.018, t))
		tube(pp, rr, 5, sort.bark, 1.0, 0.03); for q in [[4, 0.0, 0.62], [3, 0.42, 0.46], [2, 0.36, 0.34]]: var a := r.randf() * TAU; var e: Vector3 = (pp[q[0]] as Vector3) + Vector3(cos(a), 0.25, sin(a)) * float(q[1]); tube([pp[q[0]], e + Vector3.UP * 0.001], [0.016, 0.008], 4, sort.bark)
		for q in [[4, 0.62], [3, 0.46]]: var e: Vector3 = pp[q[0]] + (Vector3.ZERO if q[0] == 4 else Vector3(0.30, 0.05, -0.18)); puff(e, Vector3(q[1], q[1] * 0.95, q[1]), 9, pp[2], 0.75); tops.append(Vector4(e.x, e.y, e.z, q[1]))
		return
	var h := r.randf_range(2.3, 3.4); var l := Vector3(r.randf_range(-1, 1), 0, r.randf_range(-1, 1)) * 0.5; var pts := []; var rad := []
	for i in 5: var t := i / 4.0; pts.append(l * t * t + Vector3(sin(t * 4.0) * 0.10, h * t - 0.25, cos(t * 3.0) * 0.10 - 0.10)); rad.append(lerpf(0.15, 0.07, t))
	var col: Color = sort.get("bark", Color(0.6, 0.5, 0.42)); col.a = 0.6; tube(pts, rad, 8, col, 1.0, 0.10); var n_ := r.randi_range(3, 4); var mid := (pts[4] as Vector3) - Vector3.UP * 0.6
	for i in n_: var a := i * TAU / n_ + r.randf() * 0.6; var e: Vector3 = (pts[4] as Vector3) + Vector3(cos(a), 0, sin(a)) * r.randf_range(0.7, 1.05) + Vector3.UP * r.randf_range(0.1, 0.8); tube([pts[3], ((pts[3] as Vector3) + e) * 0.5 + Vector3.UP * 0.05, e], [0.055, 0.04, 0.02], 5, col); var s := r.randf_range(0.80, 1.10); puff(e, Vector3(s, s * 0.78, s), 12, mid); tops.append(Vector4(e.x, e.y, e.z, s))
	puff((pts[4] as Vector3) + Vector3.UP * 0.75, Vector3(1.0, 0.8, 1.0), 12, mid)
func bush() -> void: # a round bush of two or three clouds
	for k in r.randi_range(2, 3): var a := k * 2.3 + r.randf(); var s := r.randf_range(0.42, 0.62) * (1.25 if k == 0 else 0.85); puff(Vector3(cos(a), 0, sin(a)) * (0.10 if k == 0 else 0.55) + Vector3.UP * s * 0.62, Vector3(s, s * 0.85, s), 11, Vector3(0, -0.2, 0), 0.66)
func fern() -> void:
	for i in 9: var a := i * 2.4 + r.randf() * 0.35; blade(Vector3(cos(a), 0, sin(a)) * 0.03, Vector3(cos(a), 0, sin(a)), r.randf_range(0.62, 0.92), r.randf_range(0.26, 0.34), lerpf(1.25, 0.65, i / 9.0), r.randf_range(1.2, 1.7), 4, 0.25)
func posy() -> void: # small flowers on thin stalks between a few leaves
	for i in 5: var a := i * 2.4 + r.randf(); blade(Vector3(cos(a), 0, sin(a)) * 0.05, Vector3(cos(a), 0, sin(a)), r.randf_range(0.20, 0.30), 0.11, 0.9, 1.3, 2, 0.3)
	for i in 9:
		var a := r.randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var top := d * r.randf_range(0.05, 0.34) + Vector3.UP * r.randf_range(0.20, 0.42); tube([d * 0.04, top], [0.006, 0.004], 3, Color(0.42, 0.62, 0.24, 0.0)); var nn := (Vector3.UP * 1.0 + d * r.randf_range(0.2, 0.9)).normalized(); var x := nn.cross(Vector3(0.3, 0.2, 0.9)).normalized() * r.randf_range(0.045, 0.062); var y := nn.cross(x)
		var b := v[2].size(); for q in [[-1, -1], [1, -1], [-1, 1], [1, 1]]: _p(2, top + nn * 0.01 + x * q[0] + y * q[1], nn, Vector2(q[0] * 0.5 + 0.5, q[1] * 0.5 + 0.5), Color.WHITE)
		_q(2, b, b + 2, b + 1, b + 3)
func turf() -> void: # three crossed pictures of grass
	for k in 3:
		var a := k * PI / 3.0 + r.randf() * 0.3; var x := Vector3(cos(a), 0, sin(a)) * 0.42; var z := Vector3(-sin(a), 0, cos(a)) * r.randf_range(-0.10, 0.10); var hh := r.randf_range(0.34, 0.44); var first := v[1].size()
		for q in [[-1, 0], [1, 0], [-1, 1], [1, 1]]: _p(1, x * q[0] + z + Vector3.UP * hh * q[1], Vector3.UP, Vector2(q[0] * 0.5 + 0.5, 1.0 - q[1]), Color.WHITE)
		_q(1, first, first + 2, first + 1, first + 3)
static var bark_: ShaderMaterial
static func bark() -> ShaderMaterial:
	if bark_ == null: bark_ = ShaderMaterial.new(); bark_.shader = load("res://shaders/jungle_bark.gdshader"); bark_.set_shader_parameter("bark", load("res://assets/ground/japanese_zelkova_bark_diff_1k.jpg")); bark_.set_shader_parameter("bark_n", load("res://assets/ground/japanese_zelkova_bark_nor_gl_1k.jpg")); bark_.set_shader_parameter("soft", load("res://assets/jungle/soft_noise.png"))
	return bark_
static func leaf(t: Texture2D, set_: Dictionary) -> ShaderMaterial:
	var s := ShaderMaterial.new(); s.shader = load("res://shaders/jungle_leaf.gdshader"); s.set_shader_parameter("tex", t)
	for k in set_: s.set_shader_parameter(k, set_[k])
	return s
func mesh(what: String) -> ArrayMesh:
	if what == "giant": return _giant_mesh()
	if what == "turf": var t := ShaderMaterial.new(); t.shader = load("res://shaders/jungle_grass.gdshader"); t.set_shader_parameter("tex", load("res://assets/jungle/soft_turf.png")); t.set_shader_parameter("soft", load("res://assets/jungle/soft_noise.png")); return _join([[1, t]])
	var set_: Dictionary = {"banana": {"tall": 1.6, "far_": 80.0, "sway": 0.035, "wax": 0.3, "bright": 0.82}, "palm": {"tall": 3.0, "far_": 95.0, "sway": 0.02, "wax": 0.4}, "treefern": {"tall": 1.2, "far_": 60.0, "sway": 0.03, "wax": 0.15}, "bamboo": {"tall": 4.0, "far_": 90.0, "sway": 0.03, "shade": 0.6, "wax": 0.15}, "bloom": {"tall": 0.7, "far_": 55.0, "sway": 0.05, "wax": 0.5}, "small": {"tall": 2.6, "far_": 85.0, "sway": 0.018, "wax": 0.12, "shade": 0.8, "airy": 0.45}, "bush": {"tall": 0.9, "far_": 62.0, "sway": 0.03, "wax": 0.15, "shade": 0.42, "airy": 0.35}, "fern": {"tall": 0.5, "far_": 42.0, "sway": 0.05, "wax": 0.1, "shade": 0.42}, "posy": {"tall": 0.3, "far_": 26.0, "sway": 0.08, "wax": 0.1}}[what]; dress(set_, sort); var p: String = {"treefern": "fern", "bloom": "banana", "bush": "crown%d" % (r.randi() % 2), "small": "crown%d" % (r.randi() % 2), "posy": "banana"}.get(what, what); set_["bump"] = load("res://assets/jungle/soft_%s_bump.png" % p); var l := [[1, leaf(load("res://assets/jungle/soft_%s.png" % p), set_)]]
	if not ix[0].is_empty(): l.push_front([0, bark()])
	if what == "posy": l.append([2, leaf(load("res://assets/jungle/soft_flower.png"), {"bump": load("res://assets/jungle/soft_flower_bump.png"), "tall": 0.2, "far_": 26.0, "sway": 0.08, "wax": 0.0, "shade": 0.9, "tint": [Color(1.0, 0.86, 0.45), Color(0.95, 0.93, 0.98), Color(0.72, 0.62, 0.95), Color(0.98, 0.62, 0.66)][r.randi() % 4]})])
	return _join(l)
var flex := 0.0 # how easily the wind bends it: 0 normal, -0.7 an old fat trunk, 1 a thin stem
func _bend(n_: int) -> PackedVector2Array: var a := PackedVector2Array(); a.resize(n_); a.fill(Vector2(flex, 0)); return a
func _join(list: Array) -> ArrayMesh:
	var m := ArrayMesh.new()
	for q in list:
		var k: int = q[0]; var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v[k]; a[Mesh.ARRAY_NORMAL] = n[k]; a[Mesh.ARRAY_TEX_UV] = u[k]; a[Mesh.ARRAY_TEX_UV2] = _bend(v[k].size()); a[Mesh.ARRAY_COLOR] = c[k]; a[Mesh.ARRAY_INDEX] = ix[k]; var s := SurfaceTool.new(); s.create_from_arrays(a); s.generate_tangents()
		s.commit(m); m.surface_set_material(m.get_surface_count() - 1, q[1])
	return m
func _giant_mesh() -> ArrayMesh: # crown and vines have different pictures: vines are the leaf triangles with u of 3 and more
	var crown := PackedInt32Array(); var vine := PackedInt32Array()
	for i in range(0, ix[1].size(), 3):
		var a: PackedInt32Array = ix[1].slice(i, i + 3)
		if u[1][a[0]].x > 2.0: vine.append_array(a)
		else: crown.append_array(a)
	ix[1] = crown; var m := _join([[0, bark()], [1, _crown_leaf(r.randi() % 2, sort)]])
	if vine.is_empty(): return m
	for i in u[1].size(): u[1][i].x -= 3.0 if u[1][i].x > 2.0 else 0.0
	ix[1] = vine; var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v[1]; a[Mesh.ARRAY_NORMAL] = n[1]; a[Mesh.ARRAY_TEX_UV] = u[1]; a[Mesh.ARRAY_TEX_UV2] = _bend(v[1].size()); a[Mesh.ARRAY_INDEX] = vine; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var s := leaf(load("res://assets/jungle/soft_vine.png"), {"bump": load("res://assets/jungle/soft_vine_bump.png"), "wax": 0.1, "tall": 1.0, "far_": 60.0, "sway": 0.02, "tile": 1.0}); m.surface_set_material(m.get_surface_count() - 1, s); return m

static func _crown_leaf(k: int, sort_: Dictionary) -> ShaderMaterial: return leaf(load("res://assets/jungle/soft_crown%d.png" % k), dress({"bump": load("res://assets/jungle/soft_crown%d_bump.png" % k), "tall": float(sort_.form[0]) * 0.7, "far_": 118.0, "sway": 0.012, "shade": 0.8, "cut": 0.38, "wax": 0.12, "airy": 0.55}, sort_))
