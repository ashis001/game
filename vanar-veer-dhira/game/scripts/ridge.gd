class_name Ridge extends RefCounted
## The shape of the ridge. Dhira walks from z = 70 (home glade) to z = -78 (watch tower). Behind the tower the land slopes down into the endless jungle (wild.gd). Both are one land: height() is right everywhere.
static var wild := false # true once Dhira walks in the jungle (level 2)
static var before := false # true only while the plants of level 1 are placed: they grow as they did when the land ended at the tower
static var noise := _make(0.035, 3)
static var fine := _make(0.16, 5)
static func _make(f: float, s: int) -> FastNoiseLite:
	var n := FastNoiseLite.new(); n.frequency = f; n.seed = s; n.fractal_octaves = 4; return n
static func path_x(z: float) -> float:
	return 9.0 * sin(z * 0.045) + 4.0 * sin(z * 0.017 + 1.2)
static func climb(z: float) -> float:
	return smoothstep(75.0, -70.0, z) * 15.0 + 0.8 * sin(z * 0.09)
static func height(x: float, z: float) -> float: return rise(x, z) if before or z > -88.0 else Wild.height(x, z)
static func rise(x: float, z: float) -> float: # the ridge alone
	var d := x - path_x(z)
	var a := absf(d)
	var h := climb(clampf(z, -82.0, 80.0))
	var rough := smoothstep(1.6, 9.0, a)
	h += rough * (noise.get_noise_2d(x, z) * 3.2 + fine.get_noise_2d(x, z) * 0.45)
	var edge := 15.0 + noise.get_noise_2d(z * 1.7, 40.0) * 7.0
	if d < 0.0: h -= pow(maxf(a - edge, 0.0), 1.45) * 0.75 # left: falls into the misty valley
	else: h += pow(maxf(a - edge + 3.0, 0.0), 1.2) * 0.62 * smoothstep(-66.0, -30.0, z) - pow(maxf(a - edge, 0.0), 1.45) * 0.75 * smoothstep(-40.0, -66.0, z) # right: hill, open sky at the tower
	h += smoothstep(14.0, 30.0, a) * (fine.get_noise_2d(x * 0.6, z * 0.6) * 5.0 + absf(noise.get_noise_2d(x * 2.2, z * 1.3)) * 6.0) # broken, craggy slopes
	if before: h -= pow(maxf(-z - 90.0, 0.0), 1.5) * 0.9
	h -= pow(maxf(z - 92.0, 0.0), 1.4) * 0.3
	return maxf(h, -60.0)
static func normal(x: float, z: float) -> Vector3:
	var e := 0.4
	return Vector3(height(x - e, z) - height(x + e, z), 2.0 * e, height(x, z - e) - height(x, z + e)).normalized()
static func on_way(p: Vector3) -> Vector3: return at(path_x(p.z), p.z) if not wild else at(p.x, p.z) # level 1: the middle of the path
static func at(x: float, z: float) -> Vector3: return Vector3(x, height(x, z), z)
## One piece of ground as a mesh, 32 m square.
static func tile(ox: float, oz: float, size: float, n: int) -> ArrayMesh:
	var v := PackedVector3Array(); var nn := PackedVector3Array(); var c := PackedColorArray(); var ix := PackedInt32Array(); var s := size / n
	for j in n + 1:
		for i in n + 1:
			var x := ox + i * s; var z := oz + j * s
			v.append(at(x, z)); nn.append(normal(x, z))
			var a := absf(x - path_x(z)) + fine.get_noise_2d(x * 3.0, z * 3.0) * 0.9
			c.append(Color(1.0 - smoothstep(0.9, 2.3, a), clampf(noise.get_noise_2d(x * 2.0, z * 2.0) + 0.5, 0, 1), 0))
	for j in n:
		for i in n:
			var k := j * (n + 1) + i
			ix.append_array([k, k + 1, k + n + 1, k + 1, k + n + 2, k + n + 1])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = nn; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
