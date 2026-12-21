extends SceneTree
## Dev tool: prints the ground speed each locomotion clip's planted foot implies
## (metres per second at model scale 1), computed straight from the clip's bone tracks.
var sk: Skeleton3D

func _local(a: Animation, bone: int, t: float) -> Transform3D:
	var bn := sk.get_bone_name(bone)
	var rest := sk.get_bone_rest(bone)
	var pos := rest.origin
	var rot := rest.basis.get_rotation_quaternion()
	for i in a.get_track_count():
		var path := str(a.track_get_path(i))
		if not path.ends_with(":" + bn): continue
		match a.track_get_type(i):
			Animation.TYPE_POSITION_3D: pos = a.position_track_interpolate(i, t)
			Animation.TYPE_ROTATION_3D: rot = a.rotation_track_interpolate(i, t)
	return Transform3D(Basis(rot), pos)

func _global(a: Animation, bone: int, t: float) -> Vector3:
	var xf := Transform3D.IDENTITY
	var b := bone
	var chain := []
	while b >= 0:
		chain.push_front(b)
		b = sk.get_bone_parent(b)
	for c in chain:
		xf = xf * _local(a, c, t)
	return xf.origin

func _measure(a: Animation, n: String) -> void:
	var steps := 160
	var dt := a.length / steps
	var samples := []
	for f in ["foot.l", "foot.r"]:
		var b := sk.find_bone(f)
		var prev := _global(a, b, 0.0)
		for i in range(1, steps + 1):
			var p := _global(a, b, i * dt)
			samples.append([p.y, Vector2(p.x - prev.x, p.z - prev.z).length() / dt])
			prev = p
	var zs := []
	var b0 := sk.find_bone("foot.l")
	for i in steps + 1:
		var q := _global(a, b0, i * dt)
		zs.append(q.z if not n.contains("Strafe") else q.x)
	var stride: float = 2.0 * (zs.max() - zs.min()) / a.length
	var miny: float = samples.map(func(s): return s[0]).min()
	var planted := samples.filter(func(s): return s[0] < miny + 0.015).map(func(s): return s[1])
	planted.sort()
	print("%-24s len %.2f  planted-foot %.2f m/s  stride-est %.2f m/s" % [n, a.length, planted[planted.size() / 2], stride])

func _initialize() -> void:
	for path in ["res://assets/characters/Knight.glb", "res://assets/animations/Rig_Medium_MovementBasic.glb", "res://assets/characters/Skeleton_Minion.glb"]:
		var m: Node = load(path).instantiate()
		var ap: AnimationPlayer = m.find_child("AnimationPlayer", true, false)
		sk = m.find_child("Skeleton3D", true, false)
		print("== ", path)
		for n in ["Walking_A", "Walking_B", "Walking_C", "Walking_Backwards", "Running_A", "Running_B", "Running_C", "Running_Strafe_Left", "Walking_D_Skeletons"]:
			if ap.has_animation(n): _measure(ap.get_animation(n), n)
		m.free()
	quit()
