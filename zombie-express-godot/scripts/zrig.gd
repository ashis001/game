class_name ZombieRig extends BodyRig
## Posture and intent for the infected: hunched but not folded, eyes on the prey, arms that reach and then grab.
var look := Vector3.INF         ## world point of interest
var reach := 0.0                ## 0 hanging arms .. 1 both arms out
var grab := 0.0                 ## 0..1 lunge of an attack
var prone := false
var hunch := 0.5                ## radians of forward bend this one carries
var phase := randf() * 10.0; var _re := 0.0; var _gr := 0.0; var _t := 0.0; var _hd := 0.0
func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton()
	if sk == null: return
	_frame(sk)
	if limp: _limp(sk, dt); return
	_t += dt
	if prone: _crawl(sk); return
	body(sk, dt); _re = lerpf(_re, reach, 1 - exp(-4.0 * dt)); _gr = lerpf(_gr, grab, 1 - exp(-16.0 * dt))
	# straighten a clip that folds too far, keep its side-to-side roll
	var fwd := (inv.basis * root.global_basis.z).normalized(); var right := fwd.cross(up).normalized(); var ax := up.cross(fwd).normalized()
	var sp := (_at(sk, "Neck") - _at(sk, "Hips")).normalized(); var bend := atan2(sp.dot(fwd), sp.dot(up)); var fix := clampf(hunch + 0.18 * _gr - bend, -1.2, 0.5) / 3.0
	var sway := sin(_t * 1.7 + phase) * 0.035
	for n in ["Spine", "Spine1", "Spine2"]: _turn(sk, _b[n], Basis(ax, fix) * Basis(fwd, sway))
	# head: toward the prey, always a little crooked
	var head := sk.get_bone_global_pose(_b.Head); var hf := (head.basis * sk.get_bone_global_rest(_b.Head).basis.inverse() * Vector3(0, 0, 1)).normalized(); var want := fwd
	if look != Vector3.INF: want = (inv * look - head.origin).normalized()
	if want.dot(fwd) < 0.25: want = (want + fwd * (0.6 - want.dot(fwd))).normalized()
	var q := _arc(hf, want).get_rotation_quaternion(); q = Quaternion.IDENTITY.slerp(q, 0.42); _turn(sk, _b.Neck, Basis(q)); _turn(sk, _b.Head, Basis(q) * Basis(fwd, sin(_t * 0.9 + phase) * 0.22))
	# arms
	for s in ["Left", "Right"]:
		var sg := -1.0 if s == "Left" else 1.0; var sh := _at(sk, s + "Arm"); var arm := sh.distance_to(_at(sk, s + "ForeArm")) + _at(sk, s + "ForeArm").distance_to(_at(sk, s + "Hand"))
		var bob := sin(_t * 2.3 + phase + sg) * 0.07; var one := clampf(_re * (1.0 if (int(phase * 10) % 3 != 0) or s == "Right" else 0.35), 0, 1)
		var tg := sh + (fwd * (0.80 + 0.18 * _gr) + up * (-0.10 + bob + 0.16 * _gr * (1 - _gr) * 4) - right * sg * (0.10 + 0.16 * _gr)) * arm
		_limb(sk, _b[s + "Arm"], _b[s + "ForeArm"], _b[s + "Hand"], tg, (-up * 0.8 + right * sg * 0.6), clampf(maxf(one * 0.85, _gr), 0, 1))
		for f in ["Index", "Middle", "Ring", "Pinky"]:
			for k in 2: if _b[s + f + str(k)] >= 0: _turn(sk, _b[s + f + str(k)], Basis((inv.basis * root.global_basis.x).normalized(), 0.16 + 0.25 * _gr))

## Flat on its belly: chest just off the ground, legs dragging, one arm after the other hauling it along.
func _crawl(sk: Skeleton3D) -> void:
	var fwd := (inv.basis * root.global_basis.z).normalized(); var right := fwd.cross(up).normalized(); var o := inv * root.global_position; var pull := _t * 4.2 + phase; var alive := 1.0 if reach > 0.0 else 0.0
	var h := sk.get_bone_global_pose(_b.Hips); h.origin = o + (up * 0.17 - fwd * 0.35) * unit; sk.set_bone_global_pose(_b.Hips, h)
	var sp := (_at(sk, "Neck") - _at(sk, "Hips")).normalized(); _turn(sk, _b.Hips, _arc(sp, (fwd + up * (0.04 + 0.16 * alive) + right * sin(pull) * 0.10 * alive).normalized()))
	for s in ["Left", "Right"]:
		var sg := -1.0 if s == "Left" else 1.0; var k := sin(pull) * sg * alive
		var hp := _at(sk, s + "UpLeg"); var ln := hp.distance_to(_at(sk, s + "Leg")) + _at(sk, s + "Leg").distance_to(_at(sk, s + "Foot")); var lt := hp - fwd * ln * (0.96 - 0.10 * maxf(k, 0)) + right * sg * 0.12 * ln; lt -= up * (up.dot(lt - o) - 0.09 * unit)
		_limb(sk, _b[s + "UpLeg"], _b[s + "Leg"], _b[s + "Foot"], lt, right * sg + up * 0.2)
		var sh := _at(sk, s + "Arm"); var arm := sh.distance_to(_at(sk, s + "ForeArm")) + _at(sk, s + "ForeArm").distance_to(_at(sk, s + "Hand")); var at := sh + fwd * arm * (0.50 + 0.36 * k) + right * sg * 0.22 * arm; at -= up * (up.dot(at - o) - (0.07 + 0.16 * maxf(cos(pull) * sg, 0) * alive) * unit)
		_limb(sk, _b[s + "Arm"], _b[s + "ForeArm"], _b[s + "Hand"], at, up * 0.8 + right * sg * 0.7)
	var head := sk.get_bone_global_pose(_b.Head); var hf := (head.basis * sk.get_bone_global_rest(_b.Head).basis.inverse() * Vector3(0, 0, 1)).normalized(); var q := Quaternion.IDENTITY.slerp(_arc(hf, (fwd + up * 0.1).normalized()).get_rotation_quaternion(), 0.45 * (0.3 + 0.7 * alive)); _turn(sk, _b.Neck, Basis(q)); _turn(sk, _b.Head, Basis(q))
