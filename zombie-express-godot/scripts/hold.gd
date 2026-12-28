class_name GunHold extends BodyRig
## Makes the survivor really hold the weapon: it sits against the shoulder or hangs low across the body, and both
## arms are solved to reach its grip and fore-end on top of whatever the legs are doing.
var gun: Node3D                 ## muzzle along its local -Z, origin at the grip
var fore := 0.34                ## distance from grip to the left hand
var pistol := false
var aim_dir := Vector3.FORWARD  ## world, flat
var ready_k := 0.0              ## 0 low across the body .. 1 at the shoulder
var run_k := 0.0                ## 1 sprinting: carried diagonally
var kick := 0.0; var reload_t := -1.0  ## 0..1 through a reload
var weight := 1.0; var _mag: MeshInstance3D
var toss := -1.0                 ## 0..1 through an overarm throw with the left hand
var strike := -1.0               ## 0..1 through a shove with the weapon
var carry := ""                 ## "" in both hands, "back" slung, "hand" hanging from the right hand
var _w := 1.0; var _r := 0.0; var _s := 0.0; var _bk := 0.0; var _tm := 0.0; var _kp := 0.0; var _kv := 0.0
func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton()
	if sk == null or gun == null: return
	_frame(sk); _tm += dt
	if limp: _limp(sk, dt); return
	body(sk, dt); _kv += (kick * 260.0 - _kp * 420.0 - _kv * 26.0) * dt; _kp += _kv * dt      # recoil as a spring, not a jump
	_w = move_toward(_w, weight, dt * 7.0); _r = lerpf(_r, ready_k, 1 - exp(-13.0 * dt)); _s = lerpf(_s, run_k, 1 - exp(-9.0 * dt))
	var fwd := (inv.basis * aim_dir).normalized(); _bk = move_toward(_bk, 1.0 if carry == "back" else 0.0, dt * 4.5)
	if _w <= 0.01 and carry != "":
		_carry(sk, fwd); return
	# chest squares up to the target, sharing the turn along the spine
	var chest := sk.get_bone_global_pose(_b.Spine2); var rest := sk.get_bone_global_rest(_b.Spine2); var face := (chest.basis * rest.basis.inverse() * Vector3(0, 0, 1)); face = (face - up * face.dot(up)).normalized()
	var want := fwd.rotated(up, -0.45 * _r * float(not pistol)); var turn := clampf(face.signed_angle_to(want, up), -1.75, 1.75) * _w
	for n in ["Spine", "Spine1", "Spine2"]: _turn(sk, _b[n], Basis(up, turn / 3.0))
	var head := sk.get_bone_global_pose(_b.Head); var hf := head.basis * sk.get_bone_global_rest(_b.Head).basis.inverse() * Vector3(0, 0, 1); hf = (hf - up * hf.dot(up)).normalized(); _turn(sk, _b.Neck, Basis(up, clampf(hf.signed_angle_to(fwd, up), -1.0, 1.0) * _w))
	var c := sk.get_bone_global_pose(_b.Spine2).origin; var right := fwd.cross(up).normalized(); var shoulder := sk.get_bone_global_pose(_b.RightArm).origin
	# three carrying poses, blended
	var at_aim := shoulder + up * sin(_tm * 1.6) * 0.006 * unit + (fwd * (0.46 if pistol else 0.20) + up * (0.07 if pistol else 0.02) - right * (0.16 if pistol else 0.05)) * unit - fwd * _kp * 0.075 * unit; var d_aim := fwd.rotated(right, _kp * 0.07).rotated(up, sin(_tm * 1.1) * 0.006)
	var at_low := c + (right * (0.15 if pistol else 0.16) - up * 0.16 + fwd * 0.24) * unit; var d_low := (fwd - up * 0.62 - right * 0.38).normalized() if not pistol else (fwd - up * 1.1).normalized()
	var bob := sin(_tm * 15.0) * 0.02 * _s; var at_run := c + (right * (0.17 + bob) - up * 0.15 + fwd * 0.22) * unit; var d_run := (fwd * 0.30 + up * 0.42 - right * 0.86).normalized()
	var at := at_low.lerp(at_run, _s).lerp(at_aim, _r); var dir := d_low.slerp(d_run, _s).slerp(d_aim, _r).normalized()
	var tilt := 0.0
	if strike >= 0:      # drive the weapon out from the chest with both hands
		var k := smoothstep(0.0, 0.16, strike) * (1 - smoothstep(0.62, 1.0, strike)); var out := smoothstep(0.14, 0.34, strike) * (1 - smoothstep(0.45, 0.8, strike)); var at_s := c + (right * (0.20 - 0.06 * out) + fwd * (0.15 + 0.36 * out) + up * (-0.03 + 0.10 * out)) * unit; var d_s := (-right * 0.93 + up * (0.42 - 0.3 * out) + fwd * 0.12).normalized() if not pistol else (fwd * (0.3 + out) + up * (0.8 - 0.7 * out)).normalized()
		at = at.lerp(at_s, k); dir = dir.slerp(d_s, k).normalized()
	if reload_t >= 0: var k := sin(reload_t * PI); at += (-up * 0.07 - right * 0.04) * k * unit; dir = dir.rotated(right, 0.32 * k); tilt = 0.5 * k
	var gb := Basis.looking_at(dir, up).rotated(dir, -tilt)
	var gt := sk.global_transform * Transform3D(gb, at); gt.basis = gt.basis.orthonormalized(); gun.global_transform = gt
	var grip := at - gb.y * 0.03 * unit; var lh := at - gb.z * fore * unit + gb.y * 0.015 * unit
	if pistol: lh = grip - gb.x * 0.035 * unit - gb.y * 0.02 * unit
	if reload_t >= 0:      # left hand: to the belt for a magazine, back up, slap it in
		var belt := sk.get_bone_global_pose(_b.Hips).origin + (-right * 0.16 + up * 0.12 + fwd * 0.12) * unit; var mag := at - gb.z * 0.10 * unit - gb.y * 0.14 * unit
		lh = lh.lerp(mag, smoothstep(0.0, 0.15, reload_t)).lerp(belt, smoothstep(0.2, 0.42, reload_t)).lerp(mag, smoothstep(0.5, 0.72, reload_t)).lerp(at - gb.z * fore * unit, smoothstep(0.85, 1.0, reload_t))
	if toss >= 0:      # back over the shoulder, then through
		var ls := sk.get_bone_global_pose(_b.LeftArm).origin; var wind := ls + (up * 0.36 - fwd * 0.24 - right * 0.10) * unit; var out := ls + (up * 0.16 + fwd * 0.50 + right * 0.08) * unit
		lh = lh.lerp(wind, smoothstep(0.0, 0.16, toss)).lerp(out, smoothstep(0.16, 0.36, toss)).lerp(lh, smoothstep(0.55, 1.0, toss))
	if _mag == null:
		_mag = MeshInstance3D.new(); var bx := BoxMesh.new(); bx.size = Vector3(0.028, 0.16, 0.06); var mm := StandardMaterial3D.new(); mm.albedo_color = Color(0.05, 0.05, 0.055); mm.metallic = 0.6; mm.roughness = 0.45; bx.material = mm; _mag.mesh = bx; sk.add_child.call_deferred(_mag)
	_mag.visible = reload_t > 0.22 and reload_t < 0.7
	if _mag.visible: _mag.transform = Transform3D(gb.scaled(Vector3.ONE * unit), lh + gb.y * 0.05 * unit)
	_arm(sk, "Right", grip, (-up * 0.8 + right * 0.75 - fwd * 0.25).normalized(), gb, unit); _arm(sk, "Left", lh, (-up * 0.95 - right * 0.4 - fwd * 0.1).normalized(), gb, unit)
## Both hands free: the weapon rides on the back or in the right hand, never in the air.
func _carry(sk: Skeleton3D, fwd: Vector3) -> void:
	var right := fwd.cross(up).normalized(); var h := sk.get_bone_global_pose(_b.RightHand); var fin := (_at(sk, "RightMiddle0") - h.origin).normalized(); var arm := (h.origin - _at(sk, "RightForeArm")).normalized(); var d := (arm * 0.3 + fin * 0.2 + fwd * 0.9).normalized()
	var t := Transform3D(Basis.looking_at(d, up if absf(d.dot(up)) < 0.95 else fwd), h.origin + fin * 0.07 * unit)
	if carry == "back": var s2 := sk.get_bone_global_pose(_b.Spine2); var bf := (s2.basis * sk.get_bone_global_rest(_b.Spine2).basis.inverse() * Vector3(0, 0, 1)).normalized(); var br := bf.cross(up).normalized(); var dn := (-up * 0.85 - br * 0.5).normalized(); t = t.interpolate_with(Transform3D(Basis.looking_at(dn, -bf), s2.origin - bf * 0.40 * unit + br * 0.10 * unit + up * 0.12 * unit), smoothstep(0, 1, _bk))
	var gt := sk.global_transform * t; gt.basis = gt.basis.orthonormalized(); gun.global_transform = gt
func _arm(sk: Skeleton3D, side: String, hand: Vector3, pole: Vector3, gb: Basis, unit: float) -> void:
	var ia: int = _b[side + "Arm"]; var ifo: int = _b[side + "ForeArm"]; var ih: int = _b[side + "Hand"]; var s := -1.0 if side == "Left" else 1.0
	var palm := (-gb.z * 0.72 + gb.y * 0.1 - gb.x * 0.25 * s).normalized() if side == "Right" else (-gb.z * 0.45 + gb.x * 0.75 + gb.y * 0.35).normalized()      # way the fingers run
	hand -= palm * 0.075 * unit
	var a := sk.get_bone_global_pose(ia); var f := sk.get_bone_global_pose(ifo); var h := sk.get_bone_global_pose(ih); var l1 := a.origin.distance_to(f.origin); var l2 := f.origin.distance_to(h.origin)
	hand = h.origin.lerp(hand, _w); var to := hand - a.origin; var d := clampf(to.length(), absf(l1 - l2) + 0.001, (l1 + l2) * 0.995); var dir := to.normalized(); var side_v := (pole - dir * pole.dot(dir)).normalized()
	var ca := clampf((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d), -1, 1); var elbow := a.origin + dir * l1 * ca + side_v * l1 * sqrt(1 - ca * ca); var old := f.origin - a.origin
	elbow = a.origin + (f.origin - a.origin).normalized().slerp((elbow - a.origin).normalized(), _w) * l1
	a.basis = Basis(Quaternion(old.normalized(), (elbow - a.origin).normalized())) * a.basis; sk.set_bone_global_pose(ia, a)
	f = sk.get_bone_global_pose(ifo); h = sk.get_bone_global_pose(ih); var end := a.origin + dir * d; f.basis = Basis(Quaternion((h.origin - f.origin).normalized(), (end - f.origin).normalized())) * f.basis; sk.set_bone_global_pose(ifo, f)
	# hand: fingers along the grip, palm turned to the weapon
	h = sk.get_bone_global_pose(ih); var tip := sk.get_bone_global_pose(_b[side + "Middle0"]).origin - h.origin; var th := sk.get_bone_global_pose(_b[side + "Thumb0"]).origin - h.origin; var x0 := tip.normalized(); var y0 := (th - x0 * th.dot(x0)).normalized(); var from := Basis(x0, y0, x0.cross(y0))
	var y1 := (gb.y if side == "Right" else -gb.z * 0.9 + gb.y * 0.3); y1 = (y1 - palm * y1.dot(palm)).normalized(); var tob := Basis(palm, y1, palm.cross(y1))
	var q := (tob * from.inverse()).get_rotation_quaternion(); h.basis = Basis(Quaternion.IDENTITY.slerp(q, _w)) * h.basis; sk.set_bone_global_pose(ih, h)
	for fi in ["Index", "Middle", "Ring", "Pinky"]:
		for k in 3:
			var b: int = _b[side + fi + str(k)]
			if b >= 0: _turn(sk, b, Basis(tob.y, (1.0 if k else 0.75) * _w * s))
