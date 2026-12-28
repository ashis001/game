class_name Grow extends RefCounted
## Builds one square of jungle (32 m) as plain numbers. Runs on helper threads, so the game never stops to think.
const S := 32.0; const N := 32
var key: Vector2i; var kinds: Array # kinds: see Level2._seeds()
var hmap := PackedFloat32Array(); var verts := PackedVector3Array(); var norms := PackedVector3Array(); var cols := PackedColorArray(); var plants := {}; var trunks := []; var shadows := []; var stones := []; var crowns := []; var shafts := PackedFloat32Array(); var h := PackedFloat32Array(); var o := PackedFloat32Array(); var task := -1; var done := false
const W := N + 3
func _look(a: PackedFloat32Array, x: float, z: float) -> float: # value between the grid points, x and z inside the square
	var i := clampi(int(x) + 1, 0, W - 2); var j := clampi(int(z) + 1, 0, W - 2); var u := x - floorf(x); var w := z - floorf(z); var k := j * W + i
	return lerpf(lerpf(a[k], a[k + 1], u), lerpf(a[k + W], a[k + W + 1], u), w)
func run() -> void:
	var ox := key.x * S; var oz := key.y * S; var near := Wild.around(Vector2(ox + S / 2.0, oz + S / 2.0), S * 0.75); var tr := PackedFloat32Array(); h.resize(W * W); o.resize(W * W); tr.resize(W * W)
	for j in W: for i in W: var f := Wild.field(ox + i - 1, oz + j - 1, near); h[j * W + i] = f.x; o[j * W + i] = f.y; tr[j * W + i] = f.z
	for j in N + 1: for i in N + 1:
		var k := (j + 1) * W + i + 1; verts.append(Vector3(i, h[k], j)); norms.append(Vector3(h[k - 1] - h[k + 1], 2.0, h[k - W] - h[k + W]).normalized()); hmap.append(h[k]); var g := Wild.green.get_noise_2d(ox + i, oz + j); var e := Wild.rough.get_noise_2d((ox + i) * 2.0, (oz + j) * 2.0) * 1.1
		var way := 1.0 - smoothstep(0.8, 2.0, tr[k] + e); if o[k] < 0.2: way = maxf(way, clampf(0.55 + g * 1.6, 0.0, 0.85))
		cols.append(Color(way, clampf(g * 1.0 + 0.80, 0.0, 1.0), 0.28 * smoothstep(1.5, 7.0, o[k])))
	var r := RandomNumberGenerator.new(); r.seed = hash(key) + Wild.seed_; var big := []
	for q: Dictionary in kinds:
		var lists := {}
		var brow: bool = key.y >= -5 and q.has("trunk") and q.name not in ["root_cluster_01", "dead_tree_trunk", "tree_stump_01", "bamboo"] # the first rows behind the tower stand thickest
		for n in int(q.count * (1.9 if brow else 1.0)):
			var x := r.randf() * S; var z := r.randf() * S; var a := r.randf(); var s := r.randf_range(q.size.x, q.size.y); var part := r.randi() % int(q.parts); if q.has("pick"): part = q.pick[part % q.pick.size()] if q.pick.size() == q.parts else q.pick[r.randi() % q.pick.size()]
			var turn := r.randf() * TAU; var gap := _look(o, x, z)
			if key.y == -3 and (oz + z > -85.0 or a > smoothstep(-84.0, -94.0, oz + z) or (q.has("trunk") and gap < 5.0)): continue # the edge of the hilltop: plants only, the ground is level 1's
			if gap < q.open or (q.has("shy") and gap < q.shy and a < 0.6) or (gap > 9.0 and a < q.get("thin", 0.0)): continue
			if q.has("patch") and Wild.green.get_noise_2d((ox + x) * 0.45 + q.patch * 300.0, (oz + z) * 0.45) < q.get("rare", 0.0): continue
			var y := _look(h, x, z); var nx := _look(h, maxf(x - 0.5, 0.0), z) - _look(h, minf(x + 0.5, S - 0.01), z); var nz := _look(h, x, maxf(z - 0.5, 0.0)) - _look(h, x, minf(z + 0.5, S - 0.01)); var up := Vector3(nx, 1.0, nz).normalized(); if up.y < 0.66: continue
			if q.has("apart"):
				var bad := false
				for p: Vector2 in big: if p.distance_to(Vector2(x, z)) < q.apart * (0.72 if brow else 1.0): bad = true; break
				if bad: continue
				big.append(Vector2(x, z))
			var b := Basis(Quaternion(Vector3.UP, Vector3.UP.lerp(up, q.tilt).normalized())) * Basis(Vector3.UP, turn).scaled(Vector3.ONE * s); var p := Vector3(x, y - float(q.sink) * s, z); var c := part if q.far > 52.0 else part + 100 * (1 + int(x / 16.0) + 2 * int(z / 16.0)); if not lists.has(c): lists[c] = PackedFloat32Array()
			var buf: PackedFloat32Array = lists[c]; buf.append_array([b.x.x, b.y.x, b.z.x, p.x, b.x.y, b.y.y, b.z.y, p.y, b.x.z, b.y.z, b.z.z, p.z]); lists[c] = buf
			if q.name in ["giant", "small"]: crowns.append([q.name, p, part, s, b])
			if q.has("dark"): shadows.append([p, (float(q.dark) if q.name != "giant" else 0.9 + float(q.stem[part]) * 3.2) * s, 0.75])
			if q.has("trunk"): trunks.append([p, float(q.stem[part] if q.has("stem") else q.trunk) * s, 5.0])
			if q.has("stone"): stones.append([part, Transform3D(b, p), s, q.name])
		plants[q.name] = lists
	for q in shadows: # soft darkness on the ground round everything big
		var p: Vector3 = q[0]; var m: float = q[1]
		for j in range(maxi(int(p.z - m), 0), mini(int(p.z + m) + 1, N) + 1): for i in range(maxi(int(p.x - m), 0), mini(int(p.x + m) + 1, N) + 1): var k := j * (N + 1) + i; var c := cols[k]; c.b = 1.0 - (1.0 - c.b) * (1.0 - float(q[2]) * (1.0 - smoothstep(0.2, 1.0, Vector2(i - p.x, j - p.z).length() / m))); cols[k] = c
	for n in 5: # sunbeams where there is some room
		var x := r.randf() * S; var z := r.randf() * S; var w := r.randf_range(0.8, 2.1); if _look(o, x, z) > 5.0 or key.y == -3: continue
		var b := Basis(Quaternion(Vector3.UP, Vector3(0.43, 0.70, 0.57).normalized())); var p := Vector3(x, _look(h, x, z), z) + b.y * 5.6; var l := 6.5; shafts.append_array([b.x.x * w, b.y.x * l, b.z.x, p.x, b.x.y * w, b.y.y * l, b.z.y, p.y, b.x.z * w, b.y.z * l, b.z.z, p.z])
	done = true
