class_name BodyRig extends SkeletonModifier3D
## Shared body mechanics on top of the recorded clips: stride warping (feet cover the ground the body covers), feet planted
## on uneven ground, hips lowered into a stance, lean into movement, spring flinch when hit, and a limp physical fall.
const P := "mixamorig_"
var stride := 1.0               ## how much longer each step is than the recorded one
var move_dir := Vector3.ZERO    ## world, flat: the axis steps are stretched along
var hip_yaw := 0.0              ## legs turned toward the way of travel while the chest keeps the aim
var crouch := 0.0               ## metres the hips sit lower
var lean := Vector2.ZERO        ## radians: forward, sideways (right)
var feet := false               ## follow the ground under each foot
var root: Node3D                ## the character body
var plant := false              ## feet that carry weight stay where they were put down
var still := false              ## standing: both feet stay down and take small steps when the body turns or shifts
var on_step := Callable()       ## called with the place each time a foot comes down while moving
var _ft := {"Left": Foot.new(), "Right": Foot.new()}
class Foot:
	var down := false; var at := Vector3.ZERO; var yaw := 0.0      # where it was planted, and which way the body faced then
	var off := Vector3.ZERO; var tw := 0.0      # correction on top of the clip: metres and radians
	var step := -1.0; var from := Vector3.ZERO; var fy := 0.0; var low := 9.0
var _b := {}; var _st := 1.0; var _cr := 0.0; var _le := Vector2.ZERO; var _hy := 0.0; var _drop := 0.0; var _gy := {"Left": 0.0, "Right": 0.0}
var _fl := Vector3.ZERO; var _fv := Vector3.ZERO; var inv := Transform3D(); var up := Vector3.UP; var unit := 1.0
func _ids(sk: Skeleton3D) -> void:
	for n in ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head"]: _b[n] = sk.find_bone(P + n)
	for s in ["Left", "Right"]:
		for n in ["UpLeg", "Leg", "Foot", "Shoulder", "Arm", "ForeArm", "Hand"]: _b[s + n] = sk.find_bone(P + s + n)
		for f in ["Thumb", "Index", "Middle", "Ring", "Pinky"]:
			for k in 3: _b[s + f + str(k)] = sk.find_bone(P + "%sHand%s%d" % [s, f, k + 1])
func _frame(sk: Skeleton3D) -> void:
	if _b.is_empty(): _ids(sk)
	inv = sk.global_transform.affine_inverse(); up = (inv.basis * Vector3.UP).normalized(); unit = inv.basis.get_scale().x
func _at(sk: Skeleton3D, n: String) -> Vector3: return sk.get_bone_global_pose(_b[n]).origin
func _turn(sk: Skeleton3D, b: int, q: Basis) -> void: var p := sk.get_bone_global_pose(b); p.basis = q * p.basis; sk.set_bone_global_pose(b, p)
static func _arc(a: Vector3, b: Vector3) -> Basis:
	a = a.normalized(); b = b.normalized(); var d := a.dot(b)
	if d > 0.99999: return Basis()
	if d < -0.9999: return Basis(a.cross(Vector3.UP if absf(a.y) < 0.9 else Vector3.RIGHT).normalized(), PI)
	return Basis(Quaternion(a, b))
## Bends a limb so its end lands on the target; the joint swings toward the pole.
func _limb(sk: Skeleton3D, ia: int, ib: int, ic: int, target: Vector3, pole: Vector3, w := 1.0) -> void:
	var a := sk.get_bone_global_pose(ia); var f := sk.get_bone_global_pose(ib); var h := sk.get_bone_global_pose(ic); var l1 := a.origin.distance_to(f.origin); var l2 := f.origin.distance_to(h.origin)
	target = h.origin.lerp(target, w); var to := target - a.origin; var d := clampf(to.length(), absf(l1 - l2) + 0.001, (l1 + l2) * 0.997); var dir := to.normalized(); var side := (pole - dir * pole.dot(dir)).normalized()
	var ca := clampf((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d), -1, 1); var el := dir * ca + side * sqrt(1 - ca * ca); var old := (f.origin - a.origin).normalized()
	el = old.slerp(el, w).normalized() if old.dot(el) > -0.99 else el
	a.basis = _arc(old, el) * a.basis; sk.set_bone_global_pose(ia, a)
	f = sk.get_bone_global_pose(ib); h = sk.get_bone_global_pose(ic); f.basis = _arc(h.origin - f.origin, a.origin + dir * d - f.origin) * f.basis; sk.set_bone_global_pose(ib, f)
func flinch(dir: Vector3, power: float) -> void: _fv += G.flat(dir).normalized() * power
func body(sk: Skeleton3D, dt: float) -> void:
	var e := 1 - exp(-10.0 * dt); _st = lerpf(_st, stride, e); _cr = lerpf(_cr, crouch, e); _le = _le.lerp(lean, 1 - exp(-7.0 * dt)); _hy = lerp_angle(_hy, hip_yaw, 1 - exp(-9.0 * dt))
	var hips := sk.get_bone_global_pose(_b.Hips); var c := hips.origin; var mv := (inv.basis * move_dir).normalized() if move_dir != Vector3.ZERO else Vector3.ZERO; var turn := Basis(up, _hy); var want := {}; var basis_ := {}; var pole := {}; var low := 0.0
	for s in ["Left", "Right"]:
		var f := sk.get_bone_global_pose(_b[s + "Foot"]); var kn := _at(sk, s + "Leg"); var hp := _at(sk, s + "UpLeg")
		var r := turn * (f.origin - c); var k := turn * ((kn - hp).normalized() * 0.5 + (kn - f.origin).normalized() * 0.5)
		if mv != Vector3.ZERO: r += mv * r.dot(mv) * (_st - 1.0)
		var dy := 0.0
		if feet and root:
			var wp := sk.global_transform * (c + r); dy = clampf(G.ground_y(sk.get_world_3d(), Vector3(wp.x, root.global_position.y, wp.z)) - root.global_position.y, -0.35, 0.35)
		_gy[s] = lerpf(_gy[s], dy, 1 - exp(-16.0 * dt)); low = minf(low, _gy[s]); want[s] = c + r + up * _gy[s] * unit; basis_[s] = turn * f.basis; pole[s] = k
		if plant:
			var o := _planted(sk, s, sk.global_transform * want[s], (f.origin.dot(up)) / unit, dt); want[s] += inv.basis * o; var tw: float = _ft[s].tw; basis_[s] = Basis(up, tw) * basis_[s]; pole[s] = Basis(up, tw * 0.6) * pole[s]
	# the hips sink until both feet can reach
	var need := _cr - low
	for s in ["Left", "Right"]:
		var hp := c + turn * (_at(sk, s + "UpLeg") - c); var len_ := (_at(sk, s + "UpLeg").distance_to(_at(sk, s + "Leg")) + _at(sk, s + "Leg").distance_to(_at(sk, s + "Foot"))) * 0.985; var to: Vector3 = want[s] - hp; var h := to.dot(up); var flat := (to - up * h).length()
		need = maxf(need, (-h - sqrt(maxf(len_ * len_ - flat * flat, 0.0))) / unit)
	_drop = lerpf(_drop, clampf(need, 0, 0.4 if not plant else maxf(_cr, 0.0) - low + (0.05 if not still else 0.12)), 1 - exp(-14.0 * dt)); hips.origin = c - up * _drop * unit; hips.basis = turn * hips.basis; sk.set_bone_global_pose(_b.Hips, hips)
	for s in ["Left", "Right"]:
		_limb(sk, _b[s + "UpLeg"], _b[s + "Leg"], _b[s + "Foot"], want[s], pole[s]); var f := sk.get_bone_global_pose(_b[s + "Foot"]); f.basis = basis_[s]; sk.set_bone_global_pose(_b[s + "Foot"], f)
	var fwd := (inv.basis * (root.global_basis.z if root else Vector3.BACK)).normalized(); var right := fwd.cross(up).normalized()
	_fv += (-_fl * 170.0 - _fv * 15.0) * dt; _fl += _fv * dt; var fl := inv.basis * _fl; fl = fl / unit
	var tilt := Basis(up.cross(fwd).normalized(), _le.x * 0.34) * Basis(fwd, _le.y * 0.34)
	if fl.length() > 0.002: tilt = Basis(up.cross(fl.normalized()).normalized(), clampf(fl.length(), 0, 0.5)) * tilt
	for n in ["Spine", "Spine1", "Spine2"]: _turn(sk, _b[n], tilt)

const REACH := 0.13; const STEP_T := 0.17
## Keeps a weight-bearing foot on its spot. Returns the world offset to add to where the clip wants the foot.
func _planted(sk: Skeleton3D, s: String, w: Vector3, h: float, dt: float) -> Vector3:
	var ft: Foot = _ft[s]; var other: Foot = _ft["Right" if s == "Left" else "Left"]; var face := sk.global_basis.z; var yaw := atan2(face.x, face.z) + _hy
	ft.low = minf(ft.low + dt * 0.04, h)
	if ft.off.length() > 1.2 or ft.at.distance_to(w) > 3.0: ft.down = false; ft.step = -1.0; ft.off = Vector3.ZERO; ft.tw = 0.0      # moved by a cut or a jump
	if still:
		if ft.step >= 0:      # a small step to where the foot now belongs
			ft.step += dt / STEP_T; var k := smoothstep(0.0, 1.0, ft.step); ft.off = G.flat(ft.from - w) * (1 - k) + Vector3.UP * sin(clampf(ft.step, 0, 1) * PI) * 0.085; ft.tw = angle_difference(yaw, ft.fy) * (1 - k)
			if ft.step >= 1: ft.step = -1.0; ft.at = w; ft.yaw = yaw; ft.down = true
			return ft.off
		if not ft.down: ft.down = true; ft.at = w + ft.off; ft.yaw = yaw + ft.tw
		if G.flat(ft.at - w).length() > 0.34: ft.at = w + G.flat(ft.at - w).normalized() * 0.34      # coming to a halt: the last stride closes up under the body
		ft.off = G.flat(ft.at - w); ft.tw = angle_difference(yaw, ft.yaw)
		var wrong := maxf(ft.off.length() / 0.13, absf(ft.tw) / 0.5); var o_wrong := maxf(other.off.length() / 0.13, absf(other.tw) / 0.5)
		if wrong > 1.0 and other.step < 0 and (wrong >= o_wrong or other.step >= 0): ft.step = 0.0; ft.from = ft.at; ft.fy = ft.yaw
		return ft.off
	ft.step = -1.0; var touch := h < ft.low + (0.035 if ft.down else 0.022)
	if touch and not ft.down: ft.down = true; ft.off *= 0.4; ft.at = w + ft.off; ft.yaw = yaw + ft.tw; if on_step.is_valid(): on_step.call(w)
	elif not touch: ft.down = false
	if ft.down:
		var o := G.flat(ft.at - w)
		if o.length() > REACH: o = o.normalized() * REACH; ft.at = w + o      # the leg can reach no further
		ft.off = o; ft.tw = clampf(angle_difference(yaw, ft.yaw), -0.3, 0.3)
	else: var d := exp(-13.0 * dt); ft.off *= d; ft.tw *= d
	return ft.off

# ---------------------------------------------------------------- limp fall: joints as points joined by fixed-length links
const JOINTS := ["Hips", "LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot", "Neck", "Head", "LeftArm", "RightArm", "LeftForeArm", "RightForeArm", "LeftHand", "RightHand"]
const LINKS := [[0, 1], [0, 2], [1, 2], [0, 7], [1, 7], [2, 7], [7, 9], [7, 10], [9, 10], [0, 9], [0, 10], [1, 10], [2, 9], [7, 8], [1, 3], [3, 5], [2, 4], [4, 6], [9, 11], [11, 13], [10, 12], [12, 14]]
const THICK := [0.13, 0.12, 0.12, 0.07, 0.07, 0.07, 0.07, 0.10, 0.12, 0.10, 0.10, 0.06, 0.06, 0.05, 0.05]
var limp := false; var _p := PackedVector3Array(); var _q := PackedVector3Array(); var _l := PackedFloat32Array(); var _g := PackedFloat32Array(); var _rest := {}; var _age := 0.0; var _push := Vector3.ZERO; var _pa := Basis(); var _ca := Basis(); var _big := 1.0
func fall(push: Vector3, size := 1.0) -> void: _push = push; _big = size; _age = -1.0; limp = true; active = true
func _tri(a: Vector3, b: Vector3, c: Vector3) -> Basis: var x := (b - a).normalized(); var z := x.cross((c - (a + b) / 2).normalized()).normalized(); return Basis(x, z.cross(x), z)
func _limp(sk: Skeleton3D, dt: float) -> void:
	var gt := sk.global_transform; dt = minf(dt, 1.0 / 30.0)
	if _age < 0:
		_age = 0
		for i in JOINTS.size():
			var w := gt * _at(sk, JOINTS[i]); _p.append(w); var v: Vector3 = _push * float([1.0, 0.8, 0.8, 0.35, 0.35, 0.05, 0.05, 1.5, 1.7, 1.5, 1.5, 1.3, 1.3, 1.2, 1.2][i]) + Vector3(randf_range(-0.5, 0.5), randf_range(-0.2, 0.3), randf_range(-0.5, 0.5)); _q.append(w - v / 60.0); _g.append(0.0)
		for l in LINKS: _l.append(_p[l[0]].distance_to(_p[l[1]]))
		_pa = _tri(_p[1], _p[2], _p[7]); _ca = _tri(_p[9], _p[10], _p[0])
		for n in ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head"]: _rest[n] = gt.basis.orthonormalized() * sk.get_bone_global_pose(_b[n]).basis.orthonormalized()
	_age += dt
	if _age < 3.2:
		var w3 := sk.get_world_3d()
		if Engine.get_process_frames() % 3 == 0 or _age < 0.06:
			for i in _p.size(): _g[i] = G.ground_y(w3, Vector3(_p[i].x, maxf(_p[i].y, _g[i] + 0.1), _p[i].z))
		var damp := 0.985 if _age < 1.2 else 0.93
		for i in _p.size():
			var v := (_p[i] - _q[i]) * damp; _q[i] = _p[i]; _p[i] += v + Vector3.DOWN * 11.0 * dt * dt
		var fwd := _tri(_p[1], _p[2], _p[7]).z
		for it in 6:
			for k in LINKS.size():
				var a: int = LINKS[k][0]; var b: int = LINKS[k][1]; var d := _p[b] - _p[a]; var n := d.length(); var o := d * ((n - _l[k]) / maxf(n, 0.001) * 0.5); _p[a] += o; _p[b] -= o
			for k in [[1, 3, 5, 1.0], [2, 4, 6, 1.0], [9, 11, 13, -1.0], [10, 12, 14, -1.0]]:      # knees and elbows only fold the right way, and never shut completely
				var m := (_p[k[0]] + _p[k[2]]) / 2; var bend: float = (_p[k[1]] - m).dot(fwd * _front * k[3])
				if bend < 0.02: _p[k[1]] += fwd * _front * k[3] * (0.02 - bend) * 0.5
				var d := _p[k[2]] - _p[k[0]]; var mn: float = 0.32 * _big
				if d.length() < mn: var o := d.normalized() * (mn - d.length()) * 0.5; _p[k[0]] -= o; _p[k[2]] += o
			var hd := _p[8] - _p[0]; var need := _l[3] * 1.08      # the head stays above the shoulders
			if hd.length() < need: _p[8] += hd.normalized() * (need - hd.length()) * 0.5
			for i in _p.size():
				var y: float = _g[i] + THICK[i] * _big
				if _p[i].y < y: _p[i].y = y; _q[i] = _q[i].lerp(_p[i], 0.32)
	var i2 := gt.basis.orthonormalized().inverse(); var sc := gt.basis.get_scale().x; var pr := _tri(_p[1], _p[2], _p[7]) * _pa.inverse(); var cr := _tri(_p[9], _p[10], _p[0]) * _ca.inverse(); var pq := pr.get_rotation_quaternion(); var cq := cr.get_rotation_quaternion()
	var h := Transform3D(i2 * pr * _rest.Hips, gt.affine_inverse() * _p[0]); sk.set_bone_global_pose(_b.Hips, h)
	for e in [["Spine", 0.33], ["Spine1", 0.66], ["Spine2", 1.0], ["Neck", 1.0], ["Head", 1.0]]:
		var t := sk.get_bone_global_pose(_b[e[0]]); t.basis = i2 * Basis(pq.slerp(cq, e[1])) * _rest[e[0]]; sk.set_bone_global_pose(_b[e[0]], t)
	var gi := gt.affine_inverse()
	for e in [["Neck", "Head", 7, 8], ["LeftUpLeg", "LeftLeg", 1, 3], ["LeftLeg", "LeftFoot", 3, 5], ["RightUpLeg", "RightLeg", 2, 4], ["RightLeg", "RightFoot", 4, 6], ["LeftArm", "LeftForeArm", 9, 11], ["LeftForeArm", "LeftHand", 11, 13], ["RightArm", "RightForeArm", 10, 12], ["RightForeArm", "RightHand", 12, 14]]:
		_turn(sk, _b[e[0]], _arc(_at(sk, e[1]) - _at(sk, e[0]), gi * _p[e[3]] - gi * _p[e[2]]))
var _front := 1.0      ## sign that makes the hip triangle's normal point forward
