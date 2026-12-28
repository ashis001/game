class_name Pose
## Bone helpers used on top of a clip: turn a bone, reach a point with a hand, read a value from a list of keys.
static func aim(sk: Skeleton3D, bone: String, child: String, dir: Vector3, w := 1.0) -> void:
	var b := sk.find_bone(bone); var k := sk.find_bone(child); if b < 0 or k < 0: return
	var g := sk.get_bone_global_pose(b); var q := Quaternion((sk.get_bone_global_pose(k).origin - g.origin).normalized(), dir.normalized()); g.basis = Basis(Quaternion.IDENTITY.slerp(q, w)) * g.basis; sk.set_bone_global_pose(b, g)
static func reach(sk: Skeleton3D, side: String, world: Vector3, bend: Vector3) -> void: # two-bone arm; bend = where the elbow points
	var to := sk.global_transform.affine_inverse() * world; var a := sk.get_bone_global_pose(sk.find_bone(side + "UpperArm")).origin; var e := sk.get_bone_global_pose(sk.find_bone(side + "LowerArm")).origin; var h := sk.get_bone_global_pose(sk.find_bone(side + "Hand")).origin; var l1 := a.distance_to(e); var l2 := e.distance_to(h); var v := to - a; var d := clampf(v.length(), absf(l1 - l2) + 0.02, l1 + l2 - 0.004); v = v.normalized()
	var c := clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0); var p := (bend - v * bend.dot(v)).normalized(); aim(sk, side + "UpperArm", side + "LowerArm", v * c + p * sqrt(1.0 - c * c)); e = sk.get_bone_global_pose(sk.find_bone(side + "LowerArm")).origin; aim(sk, side + "LowerArm", side + "Hand", a + v * d - e)
static func key(t: float, k: Array): # [[time, value], ...]
	if t <= k[0][0]: return k[0][1]
	for i in range(1, k.size()): if t < k[i][0]: return lerp(k[i - 1][1], k[i][1], smoothstep(0.0, 1.0, (t - k[i - 1][0]) / (k[i][0] - k[i - 1][0])))
	return k[-1][1]
static func base(an: AnimationPlayer, clip: String, at: float) -> void: an.play(clip, 0.0); an.seek(at, true); an.pause() # a clip held still, ready for the helpers above
static func roar(sk: Skeleton3D, w: float, t: float, head := true) -> void: # chest out, arms wide, head back
	var s := sin(t * 38.0) * 0.05; aim(sk, "Spine", "Neck", Vector3(s, 1.0, -0.12), w); if head: aim(sk, "Neck", "Head", Vector3(-s, 0.9, 0.22), w)
	for m in [["Left", 1.0], ["Right", -1.0]]: aim(sk, m[0] + "UpperArm", m[0] + "LowerArm", Vector3(0.95 * m[1], -0.12 + s, -0.15), w); aim(sk, m[0] + "LowerArm", m[0] + "Hand", Vector3(0.55 * m[1], 0.8, 0.35 + s), w)
