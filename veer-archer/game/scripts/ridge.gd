class_name Ridge extends RefCounted
## The shape of the ridge. Dhira walks from z = 70 (home glade) to z = -78 (watch tower). Behind the tower the land slopes down into the endless jungle (wild.gd). Both are one land: height() is right everywhere.
static var wild := false # true once Dhira walks in the jungle (level 2)
static func walk_x(z: float) -> float: return path_x(z) + 4.4 * exp(-pow((z + 78.0) / 6.0, 2.0)) # the way, going round the foot of the tower
static var before := false # true only while the plants of level 1 are placed: they grow as they did when the land ended at the tower
static var noise := _make(0.035, 3)
static var fine := _make(0.16, 5)
static func _make(f: float, s: int) -> FastNoiseLite:
	var n := FastNoiseLite.new(); n.frequency = f; n.seed = s; n.fractal_octaves = 4; return n
static func path_x(z: float) -> float:
	return 9.0 * sin(z * 0.045) + 4.0 * sin(z * 0.017 + 1.2)
static func climb(z: float) -> float:
	return smoothstep(75.0, -70.0, z) * 15.0 + 0.8 * sin(z * 0.09) + 0.42 * exp(-pow((z - STREAM) / 3.0, 2.0)) # the bridge is a little arch
static func height(x: float, z: float) -> float: return rise(x, z) if before or z > -88.0 else Wild.height(x, z)
# ---- water: a lotus lake beside the first path, and a stream that comes from a waterfall on the right, runs under the bridge and falls into the valley on the left
static var deep := false # true while the ground is built: the stream bed goes on under the bridge. For everybody who walks the bridge is the ground
const LAKE := Vector2(-12.5, 53.0); const LAKE_R := Vector2(7.6, 10.0); const STREAM := -28.0; const POOL := Vector2(14.5, -29.5)
static func lake(x: float, z: float) -> float: # 1 = the shore
	if absf(z - LAKE.y) > 20.0: return 9.0
	var p := Vector2(x - path_x(LAKE.y) - LAKE.x, z - LAKE.y); var a := p.angle(); return (p / LAKE_R).length() / (1.0 + 0.07 * sin(a * 3.0 + 0.6) + 0.045 * sin(a * 5.0 + 2.0))
static func lake_y() -> float: return climb(LAKE.y) - 0.42
static func stream(x: float, z: float) -> float: # metres from the middle of the stream, the pool below the waterfall counts too
	if absf(z - STREAM) > 16.0: return 99.0
	var d := x - path_x(STREAM); var mid := STREAM + 1.3 * sin(d * 0.24) * smoothstep(1.0, 7.0, absf(d)); var a := absf(z - mid) if d < POOL.x else 99.0; var q := Vector2(d - POOL.x, (z - POOL.y) * 0.95); var b := q.length() - 4.0 - 0.45 * sin(q.angle() * 3.0); return minf(a, maxf(b, 0.0) + 0.0)
static func stream_y(x: float, z: float) -> float: # flat, and at the end down over the edge
	var l := climb(STREAM) - 1.42; var d := x - path_x(STREAM); return l if d > -9.0 else minf(l, land(x, z) - 0.30)
static func depth(x: float, z: float) -> float: # how deep the water is here; below zero: dry
	if absf(z - LAKE.y) < 20.0 and lake(x, z) < 1.3: return lake_y() - rise(x, z)
	if stream(x, z) < 4.4: return stream_y(x, z) - rise(x, z)
	return -9.0
static func rise(x: float, z: float) -> float:
	var h := land(x, z)
	if absf(z - LAKE.y) < 20.0:
		var e := lake(x, z)
		if e < 1.9: var y := lake_y(); h = lerpf(h, y + 0.40 + 0.10 * fine.get_noise_2d(x, z), smoothstep(1.9, 1.35, e)); h = lerpf(h, y - 0.62, smoothstep(1.22, 0.62, e))
	elif absf(z - STREAM) < 16.0:
		var s := stream(x, z)
		if s < 7.0:
			var d := x - path_x(STREAM); var way := absf(x - path_x(z)); var y := stream_y(x, z); var flat_ := y + 0.80; h = lerpf(h, flat_, smoothstep(7.0, 3.6, s) * smoothstep(1.7, 3.6, way) * smoothstep(-13.0, -8.0, d)); var bed := lerpf(h, y - 0.50, smoothstep(3.7, 1.0, s))
			h = bed if deep else lerpf(h, bed, smoothstep(1.75, 1.95, way))
	return h
static func land(x: float, z: float) -> float: # the ridge alone, without water
	var d := x - path_x(z)
	var a := absf(d)
	var h := climb(clampf(z, -82.0, 80.0))
	var rough := smoothstep(1.6, 9.0, a)
	h += rough * (noise.get_noise_2d(x, z) * 3.2 + fine.get_noise_2d(x, z) * 0.45)
	var edge := 15.0 + noise.get_noise_2d(z * 1.7, 40.0) * 7.0
	if d < 0.0: h -= pow(maxf(a - edge, 0.0), 1.45) * 0.75 # left: falls into the misty valley
	else: h += pow(maxf(a - edge + 3.0, 0.0), 1.2) * 0.62 * smoothstep(-66.0, -30.0, z) - pow(maxf(a - edge, 0.0), 1.45) * 0.75 * smoothstep(-40.0, -66.0, z) # right: hill, open sky at the tower
	h += smoothstep(14.0, 30.0, a) * (fine.get_noise_2d(x * 0.6, z * 0.6) * 5.0 + absf(noise.get_noise_2d(x * 2.2, z * 1.3)) * 6.0) # broken, craggy slopes
	if d > 1.6 and z < -9.0 and z > -30.0: h = lerpf(h, climb(z) + 0.12 * fine.get_noise_2d(x, z) - 0.25 * smoothstep(3.0, 9.0, d), smoothstep(1.6, 4.0, d) * smoothstep(19.0, 13.5, d) * smoothstep(-9.0, -15.0, z)) # open view to the waterfall
	if before: h -= pow(maxf(-z - 90.0, 0.0), 1.5) * 0.9
	h -= pow(maxf(z - 92.0, 0.0), 1.4) * 0.3
	return maxf(h, -60.0)
static func normal(x: float, z: float) -> Vector3:
	var e := 0.4
	return Vector3(height(x - e, z) - height(x + e, z), 2.0 * e, height(x, z - e) - height(x, z + e)).normalized()
static func on_way(p: Vector3) -> Vector3: return at(path_x(p.z), p.z) if not wild else at(p.x, p.z) # level 1: the middle of the path
static func at(x: float, z: float) -> Vector3: return Vector3(x, height(x, z), z)
## One piece of ground as a mesh, 32 m square. Colour: r path, g noise, b sand, a how deep under water.
static func tile(ox: float, oz: float, size: float, n: int) -> ArrayMesh:
	var v := PackedVector3Array(); var nn := PackedVector3Array(); var c := PackedColorArray(); var ix := PackedInt32Array(); var s := size / n; var w := n + 3; var g := PackedFloat32Array(); g.resize(w * w)
	for j in w: for i in w: g[j * w + i] = height(ox + (i - 1) * s, oz + (j - 1) * s)
	for j in n + 1:
		for i in n + 1:
			var x := ox + i * s; var z := oz + j * s; var q := (j + 1) * w + i + 1; var h := g[q]
			v.append(Vector3(x, h, z)); nn.append(Vector3(g[q - 1] - g[q + 1], 2.0 * s, g[q - w] - g[q + w]).normalized())
			var a := absf(x - path_x(z)) + fine.get_noise_2d(x * 3.0, z * 3.0) * 0.9; var dry := 1.0; var sand := 0.0; var wet := 0.0
			if (absf(z - LAKE.y) < 20.0 and lake(x, z) < 1.42) or stream(x, z) < 4.3: var y := lake_y() if z > 10.0 else stream_y(x, z); var up := h - y; wet = clampf(-up / 0.6, 0.0, 1.0); sand = smoothstep(0.30, 0.10, up + fine.get_noise_2d(x * 2.0, z * 2.0) * 0.16); dry = smoothstep(0.1, 0.4, up)
			c.append(Color((1.0 - smoothstep(0.9, 2.3, a)) * dry, clampf(noise.get_noise_2d(x * 2.0, z * 2.0) + 0.5, 0, 1), sand, wet))
	for j in n:
		for i in n:
			var k := j * (n + 1) + i
			ix.append_array([k, k + 1, k + n + 1, k + 1, k + n + 2, k + n + 1])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = nn; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
