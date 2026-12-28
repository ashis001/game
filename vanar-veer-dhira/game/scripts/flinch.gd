class_name Flinch extends SkeletonModifier3D
## A blow that lands on Dhira goes through the whole body: the trunk is thrown away from it, the head whips after, the arms fly, the knees give, then everything swings back.
var bend := Vector3.ZERO; var v := Vector3.ZERO; var knee := 0.0; var kv := 0.0; var ix := {}; var part := 1.0
static func on(sk: Skeleton3D) -> Flinch:
	var f := Flinch.new(); sk.add_child(f)
	for b in ["Hips", "Spine", "Chest", "UpperChest", "Neck", "Head", "LeftUpperArm", "RightUpperArm", "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot"]: f.ix[b] = sk.find_bone(b)
	return f
func blow(dir: Vector3, hard: float, model: Node3D) -> void: # dir: where the blow pushes, in the world
	var d := model.global_basis.orthonormalized().inverse() * dir; v += Vector3(d.z, randf_range(-0.7, 0.7), -d.x) * 7.5 * hard; kv += 6.0 * hard
func turn(sk: Skeleton3D, b: String, a: Vector3) -> void:
	var i: int = ix[b]; var l := a.length(); if i < 0 or l < 0.0005: return
	var g := sk.get_bone_global_pose(i); g.basis = Basis(a / l, l) * g.basis; sk.set_bone_global_pose(i, g)
func _process_modification_with_delta(dt: float) -> void:
	dt = minf(dt, 0.04); v += (-bend * 130.0 - v * 13.0) * dt; bend = (bend + v * dt).limit_length(0.75); kv += (-knee * 110.0 - kv * 13.0) * dt; knee = clampf(knee + kv * dt, 0.0, 0.55)
	if bend.length() < 0.002 and knee < 0.002: return
	var sk := get_skeleton(); var b := bend * part; var k := knee * part
	if k > 0.002: # the knees give, the soles stay on the ground
		var h: int = ix.Hips; var g := sk.get_bone_global_pose(h); var l := g.origin.y - sk.get_bone_global_pose(ix.LeftFoot).origin.y; g.origin.y -= maxf(l, 0.2) * (1.0 - cos(k)); sk.set_bone_global_pose(h, g)
		for s in ["Left", "Right"]: turn(sk, s + "UpperLeg", Vector3(-k, 0, 0)); turn(sk, s + "LowerLeg", Vector3(k * 2.0, 0, 0)); turn(sk, s + "Foot", Vector3(-k, 0, 0))
	turn(sk, "Spine", b * 0.45); turn(sk, "Chest", b * 0.35); turn(sk, "UpperChest", b * 0.2); turn(sk, "Neck", v * 0.022 * part); turn(sk, "Head", v * 0.022 * part)
	turn(sk, "LeftUpperArm", Vector3(-absf(b.x) * 0.7, 0, b.length() * 0.8)); turn(sk, "RightUpperArm", Vector3(-absf(b.x) * 0.4, 0, -b.length() * 0.4))
