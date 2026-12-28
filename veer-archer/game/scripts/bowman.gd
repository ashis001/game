class_name Bowman extends SkeletonModifier3D
## The archer's body: runs after every animation and lays the bow over it, as a real archer stands. Everything starts at the cheek: the string is drawn to the corner of the mouth,
## the arrow lies on top of the left fist and points at the goal, the left arm is straight behind the bow, the right elbow stands high and behind, three fingers hook the string.
## want_w: how much of it (0 = the plain animation). draw: 0..1 how far the string is drawn. quiver: 0..1 the right hand reaches over the shoulder for an arrow. after: the hand flies back when the arrow has left.
var d: Dhira; var goal := Vector3.BACK; var w := 0.0; var draw := 0.0; var want_w := 0.0; var want_draw := 0.0; var nocked := false; var drop := 0.0; var quiver := 0.0; var after := 0.0; var stance := 0.0; var want_stance := 0.0
var string: MeshInstance3D; var arrow: Node3D; var bow := Transform3D.IDENTITY; var twang := 0.0; var hips := -1; var big := 0.0; var on := true; var id := {}; var carry := 0.0; var guard := 0.0; var hold_n := Vector3.ZERO; var hold_f := Vector3.BACK
const BONES := ["Spine", "Chest", "UpperChest", "Neck", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot"]
const TIP := Vector3(0, 0.595, -0.153) # the ends of the bow (tools/make_bows.py)
const NOCK := 0.050 # the arrow lies this far above the middle of the grip, on the fist
const REST := 0.024 # and this far to the left of the bow
const HOLD := Vector3(0.011, 0.113, 0.026) # where the string lies in the right hand: in the crook of the fingers, the arrow between first and second finger
const QUIVER := Vector3(-0.165, 1.47, -0.135) # where the feathers stick out of the quiver, in the rest pose
static func on_(p: Dhira) -> Bowman:
	var b := Bowman.new(); b.d = p; p.skel.add_child(b); b.string = MeshInstance3D.new(); b.string.mesh = ImmediateMesh.new(); b.string.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new(); m.albedo_color = Color(0.93, 0.88, 0.74); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER; m.distance_fade_min_distance = 0.22; m.distance_fade_max_distance = 0.5; b.string.material_override = m; p.bow_place.add_child(b.string)
	b.arrow = load("res://assets/loot/arrow.glb").instantiate(); p.bow_place.add_child(b.arrow); b.arrow.visible = false
	for i in p.skel.get_bone_count(): b.id[p.skel.get_bone_name(i)] = i
	b.hips = b.id.Hips; return b
func force(dir: Vector3, k: float, much: float) -> void: goal = dir.normalized(); want_draw = k; draw = k; want_w = much; w = much; nocked = k > 0.02; quiver = 0.0; stance = 0.0; want_stance = 0.0 # finishing moves: exactly this, at once
func rest() -> void: want_w = 0.0; want_draw = 0.0; nocked = false; quiver = 0.0; want_stance = 0.0
func loosed() -> void: want_draw = 0.0; draw = 0.0; nocked = false; twang = 1.0; after = 1.0 # the arrow has just left
func tip() -> Vector3: return bow.origin + bow.basis.y.normalized() * NOCK + bow.basis.z.normalized() * 0.15 # where arrows begin
func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton(); w = move_toward(lerpf(w, want_w, 1.0 - exp(-dt * 14.0)), want_w, dt * 0.3); draw = move_toward(lerpf(draw, want_draw, 1.0 - exp(-dt * 24.0)), want_draw, dt * 0.2); stance = lerpf(stance, want_stance, 1.0 - exp(-dt * 10.0)); twang = maxf(twang - dt * 5.0, 0.0); after = maxf(after - dt * 2.6, 0.0)
	for i in sk.get_bone_count(): sk.set_bone_pose_scale(i, Vector3.ONE); if i != hips: sk.set_bone_pose_position(i, sk.get_bone_rest(i).origin) # posing by hand leaves tiny errors in size; they must never add up
	var moving: bool = on and (d.anim.current_animation in ["Walk", "Run"] or (not d.acting and (d.blocking or d.vault >= 0.0 or d.landing > 0.0))); guard = move_toward(guard, 1.0 if d.blocking else 0.0, dt * 9.0); carry = move_toward(carry, 1.0 if moving else 0.0, dt * 6.0)
	if on: d.bow_fix = _inward(sk)
	if on and carry > 0.01 and w < 0.99: _carry(sk)
	if on and w > 0.01: _pose(sk)
	elif quiver > 0.01: _reach_back(sk)
	_string(sk)
func _g(sk: Skeleton3D, b: String) -> Transform3D: return sk.get_bone_global_pose(id[b])
func _turn(sk: Skeleton3D, b: String, q: Basis) -> void: var g := _g(sk, b); g.basis = q * g.basis; sk.set_bone_global_pose(id[b], g)
func _keep(sk: Skeleton3D, was: Array, k: float) -> void:
	for i in BONES.size(): var b: int = id[BONES[i]]; sk.set_bone_pose_rotation(b, (was[i] as Quaternion).normalized().slerp(sk.get_bone_pose_rotation(b).normalized(), k).normalized()); sk.set_bone_pose_scale(b, Vector3.ONE); sk.set_bone_pose_position(b, sk.get_bone_rest(b).origin)
func _quiver_at(sk: Skeleton3D) -> Vector3: return _g(sk, "UpperChest") * (sk.get_bone_global_rest(id.UpperChest).affine_inverse() * QUIVER)
func _hand(sk: Skeleton3D, side: String, fingers: Vector3, index: Vector3) -> Basis: # a hand whose fingers point one way and whose index side points the other
	var h := sk.get_bone_global_rest(id[side + "Hand"]).affine_inverse(); var sx := signf((h * sk.get_bone_global_rest(id[side + "IndexProximal"]).origin).x - (h * sk.get_bone_global_rest(id[side + "LittleProximal"]).origin).x); var y := fingers.normalized(); var x := (index - y * index.dot(y)).normalized() * sx; return Basis(x, y, x.cross(y))
func _curl(sk: Skeleton3D, side: String, fingers: Array, a: float, b: float, c: float, k: float) -> void: # bends fingers towards the palm (degrees at the three joints)
	for f in fingers:
		var j := 0
		for p in ["Proximal", "Intermediate", "Distal"]: var i: int = id[side + f + p]; var r := sk.get_bone_rest(i).basis.get_rotation_quaternion() * Quaternion(Vector3.RIGHT, deg_to_rad([a, b, c][j])); sk.set_bone_pose_rotation(i, sk.get_bone_pose_rotation(i).normalized().slerp(r, k).normalized()); j += 1
func _thumb(sk: Skeleton3D, side: String, dirs: Array, k: float) -> void: # lays the thumb: where its three bones point, seen from the hand (x to the first finger, y along the fingers, z out of the palm)
	var h := _g(sk, side + "Hand").basis.orthonormalized(); var m := 1.0 if side == "Right" else -1.0; var j := 0
	for p in ["Metacarpal", "Proximal", "Distal"]:
		var i: int = id[side + "Thumb" + p]; var was := sk.get_bone_pose_rotation(i).normalized(); sk.set_bone_pose_rotation(i, sk.get_bone_rest(i).basis.get_rotation_quaternion()); var g := sk.get_bone_global_pose(i); var v: Vector3 = dirs[j]; v.x *= m
		g.basis = Basis(Quaternion(g.basis.y.normalized(), (h * v).normalized())) * g.basis; sk.set_bone_global_pose(i, g); sk.set_bone_pose_rotation(i, was.slerp(sk.get_bone_pose_rotation(i).normalized(), k).normalized()); sk.set_bone_pose_scale(i, Vector3.ONE); sk.set_bone_pose_position(i, sk.get_bone_rest(i).origin); j += 1
func _roll(sk: Skeleton3D, side: String) -> void: # the forearm turns with the hand, as real arms do; else the wrist is wrung to a thin point
	var hand := _g(sk, side + "Hand"); var arm := _g(sk, side + "LowerArm"); var free := hand.basis.orthonormalized() * (sk.get_bone_global_rest(id[side + "LowerArm"]).basis.orthonormalized().inverse() * sk.get_bone_global_rest(id[side + "Hand"]).basis.orthonormalized()).inverse()
	arm.basis = Basis(Quaternion(free.y.normalized(), (hand.origin - arm.origin).normalized())) * free; sk.set_bone_global_pose(id[side + "LowerArm"], arm); sk.set_bone_global_pose(id[side + "Hand"], hand)
func _carry(sk: Skeleton3D) -> void: # walking and running, as in the user's picture: the left arm bent, the fist in front at the height of the waist, the bow upright before him, its upper end leaning ahead, the string towards the body; the right fist is closed
	var was := []; for b in BONES: was.append(sk.get_bone_pose_rotation(id[b]))
	var k := smoothstep(0.0, 1.0, carry); var s := _g(sk, "LeftUpperArm").origin; var beat := clampf((_g(sk, "LeftHand").origin.z - s.z) * 0.22, -0.05, 0.05) # the arm answers the steps a little, the bow stays calm
	var up := Vector3(-0.10, 0.95, 0.30 - beat).lerp(Vector3(-0.62, 0.78, 0.10), guard).normalized(); var ahead := Vector3(0.12, 0, 1).lerp(Vector3(0, 0, 1), guard); var place := Vector3(0.10, -0.23 + absf(beat) * 0.3, 0.31 + beat).lerp(Vector3(-0.08, -0.06, 0.40), guard); ahead = (ahead - up * ahead.dot(up)).normalized(); var fist := _hand(sk, "Left", ahead + Vector3(0.18, 0, 0), up)
	Pose.reach(sk, "Left", sk.global_transform * (s + place), Vector3(0.45, -0.75, -0.8)); var q := _g(sk, "LeftHand"); q.basis = fist; sk.set_bone_global_pose(id.LeftHand, q); _roll(sk, "Left"); _curl(sk, "Left", ["Index", "Middle", "Ring", "Little"], 62, 78, 45, k); _curl(sk, "Right", ["Index", "Middle", "Ring", "Little"], 66, 80, 45, k * (1.0 - w))
	var prop := _g(sk, "LeftHandProp"); var fix := prop.affine_inverse() * Transform3D(Basis(up.cross(ahead).normalized(), up, ahead).orthonormalized(), prop.origin); fix.basis = fix.basis.orthonormalized(); d.bow_fix = d.bow_fix.interpolate_with(fix, k); _keep(sk, was, k)
func _inward(sk: Skeleton3D) -> Transform3D: # whenever he does not aim: the bow turns in the fist until the string is on the side of the body
	var prop := _g(sk, "LeftHandProp"); prop.basis = prop.basis.orthonormalized(); var y := prop.basis.y; var to := _g(sk, "Spine").origin - prop.origin; to.y = 0.0; to = to.normalized() * 0.75 + Vector3(0, 0, -0.65); var z := -(to - y * to.dot(y))
	if z.length() < 0.05: return Transform3D.IDENTITY
	z = z.normalized(); return Transform3D(prop.basis.inverse() * Basis(y.cross(z), y, z), Vector3.ZERO)
func _reach_back(sk: Skeleton3D) -> void: # only the right arm goes over the shoulder: weapons are changed
	var was := []; for b in BONES: was.append(sk.get_bone_pose_rotation(id[b]))
	Pose.reach(sk, "Right", sk.global_transform * (_quiver_at(sk) + Vector3(0.02, 0.05, 0.05)), Vector3(-0.7, 0.9, 0.35)); _keep(sk, was, smoothstep(0.0, 1.0, quiver))
func _pose(sk: Skeleton3D) -> void:
	var was := []; for b in BONES: was.append(sk.get_bone_pose_rotation(id[b]))
	var g := (sk.global_basis.orthonormalized().inverse() * goal).normalized(); var flat := Vector3(g.x, 0, g.z); flat = flat.normalized() if flat.length() > 0.12 else Vector3(0, 0, 1); var a := clampf(atan2(flat.x, flat.z), -1.3, 1.3); flat = Vector3(sin(a), 0, cos(a)); var e := asin(clampf(g.y, -1.0, 1.0)); g = (flat * cos(e) + Vector3.UP * sin(e)).normalized()
	var back := smoothstep(0.0, 1.0, after); var pull := maxf(draw, back); var left := Vector3.UP.cross(flat).normalized(); var up := g.cross(left).normalized()
	# trunk: side on to the target, the more the string is drawn; it leans with the height of the shot; the head looks at the target
	var side := lerpf(0.42, 1.10, pull) * lerpf(1.0, 0.7, quiver); var over := Basis(left, -e * 0.5); var look := Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, -e * 0.8) * Basis(Vector3.BACK, -0.10 * pull) * sk.get_bone_global_rest(id.Head).basis
	_turn(sk, "Spine", over * Basis(Vector3.UP, (a - side) * 0.45)); _turn(sk, "UpperChest", Basis(Vector3.UP, (a - side) * 0.55)); var n := _g(sk, "Head"); n.basis = look; sk.set_bone_global_pose(id.Head, n)
	if stance > 0.02: _legs(sk, flat, left)
	# the line of the arrow: from the corner of the mouth to the target
	var eye := _g(sk, "RightEye").origin; var cheek := eye - up * 0.078 - g * 0.012 - left * 0.050
	if d.fpp: cheek += -up * 0.25 + left * 0.05 + g * 0.36
	var shoulder := _g(sk, "LeftUpperArm").origin; var long := shoulder.distance_to(_g(sk, "LeftLowerArm").origin) + _g(sk, "LeftLowerArm").origin.distance_to(_g(sk, "LeftHand").origin)
	var fist := _hand(sk, "Left", (g * 0.80 + left * 0.60), up); var local := _g(sk, "LeftHand").affine_inverse() * _g(sk, "LeftHandProp"); var from := cheek - up * NOCK - left * -REST; var s := shoulder + fist * local.origin # the grip lies on the arrow's line, where the left arm is almost straight
	var v := from - s; var b_ := v.dot(g); var c_ := v.length_squared() - pow(long * 0.965, 2.0); var grip := from + g * (-b_ + sqrt(maxf(b_ * b_ - c_, 0.0))); var low := shoulder + g * long * 0.88 - up * (0.10 + drop) - left * 0.03
	grip = low.lerp(grip, smoothstep(0.0, 0.55, pull)); var held := Basis(left, up, g).rotated(g, -0.10); var place := Transform3D(held, grip)
	Pose.reach(sk, "Left", sk.global_transform * (grip - fist * local.origin), left * 0.8 - up * 0.7); var q := _g(sk, "LeftHand"); q.basis = fist; sk.set_bone_global_pose(id.LeftHand, q); _roll(sk, "Left"); _curl(sk, "Left", ["Index", "Middle", "Ring", "Little"], 62, 78, 45, w)
	var aimed := _g(sk, "LeftHandProp").affine_inverse() * place; aimed.basis = aimed.basis.orthonormalized(); d.bow_fix = d.bow_fix.interpolate_with(aimed, smoothstep(0.0, 0.5, w)) # the bow stands upright in the fist, whatever the wrist does
	# the right hand: string, cheek, past the ear after the shot, or the quiver
	var rest_ := place * Vector3(0, NOCK, TIP.z); var nock := rest_.lerp(cheek, pull) - g * 0.13 * back - left * 0.10 * back; var over_ := _quiver_at(sk); var k := smoothstep(0.0, 1.0, quiver); var at := nock.lerp(over_, k) + (up * 0.16 - left * 0.10) * sin(k * PI)
	var hook := _hand(sk, "Right", g + left * 0.10, up).get_rotation_quaternion(); var take := _hand(sk, "Right", -g * 0.75 - up * 0.65, left * 0.4 + up * 0.5 - g * 0.5).get_rotation_quaternion(); var hb := Basis(hook.slerp(take, k)); var wrist := at - hb * HOLD
	var elbow := (-left * 0.9 - up * 0.45 + g * 0.05).lerp(-g + up * 0.30 - left * 0.35, smoothstep(0.1, 0.7, pull)).lerp(-left * 0.75 + up * 0.9 + g * 0.45, k)
	Pose.reach(sk, "Right", sk.global_transform * wrist, elbow); q = _g(sk, "RightHand"); q.basis = hb; sk.set_bone_global_pose(id.RightHand, q); _roll(sk, "Right"); var open := 1.0 - 0.75 * back
	_curl(sk, "Right", ["Index", "Middle", "Ring"], 14 * open, 78 * open, 48 * open, w); _curl(sk, "Right", ["Little"], 45 * open, 80 * open, 45 * open, w); _thumb(sk, "Right", [Vector3(0.2, 0.6, 0.75), Vector3(-0.5, 0.75, 0.4), Vector3(-0.6, 0.7, 0.3)], w * open)
	_keep(sk, was, w); hold_n = _g(sk, "RightHand") * HOLD; hold_f = g.slerp((-up * 0.85 + g * 0.2 + left * 0.1).normalized(), k)
func _legs(sk: Skeleton3D, f: Vector3, left: Vector3) -> void: # feet apart, the left one ahead, the right one turned out
	var h := _g(sk, "Hips"); h.origin.y -= 0.035 * stance; sk.set_bone_global_pose(hips, h)
	for m in [["Left", f * 0.30 + left * 0.06, f * 0.06, -0.25], ["Right", -f * 0.30 - left * 0.10, -f * 0.22, -1.0]]:
		var foot := _g(sk, m[0] + "Foot").basis; Pose.aim(sk, m[0] + "UpperLeg", m[0] + "LowerLeg", (m[1] as Vector3) + Vector3.DOWN, stance); Pose.aim(sk, m[0] + "LowerLeg", m[0] + "Foot", (m[2] as Vector3) + Vector3.DOWN, stance); var t := _g(sk, m[0] + "Foot"); t.basis = Basis(Vector3.UP, m[3] * stance) * foot; sk.set_bone_global_pose(id[m[0] + "Foot"], t)
func _string(sk: Skeleton3D) -> void:
	if not on: string.visible = false; arrow.visible = false; return
	var prop := _g(sk, "LeftHandProp")
	var home: Transform3D = d.bow_fix; var b := prop * home; bow = sk.global_transform * b; bow.basis = bow.basis.orthonormalized(); big = maxf(big, b.basis.get_scale().x); var pull := draw * smoothstep(0.5, 0.95, w) if nocked else 0.0
	string.visible = d.bow_node.visible; var flex := Vector3(1.0, 1.0 - 0.07 * pull, 1.0 + 0.55 * pull); d.bow_node.transform = home * Transform3D(Basis.from_scale(flex), Vector3.ZERO); string.transform = home
	var hand := b.affine_inverse() * hold_n; var n := Vector3(0, 0, TIP.z + sin(twang * 26.0) * twang * 0.022); if pull > 0.01: n = Vector3(0, NOCK, TIP.z).lerp(hand, clampf(pull * 6.0, 0.0, 1.0)); n.z = minf(n.z, TIP.z)
	var im: ImmediateMesh = string.mesh; im.clear_surfaces(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var x := 0.0024 if not d.fpp else 0.0013
	for s in [1.0, -1.0]:
		var a := Vector3(0, TIP.y * s, TIP.z) * flex
		for k in [Vector3(x, 0, 0), Vector3(0, 0, x)]: for p in [a - k, a + k, n + k, a - k, n + k, n - k]: im.surface_add_vertex(p)
	im.surface_end(); arrow.visible = nocked and w > 0.35 and d.bow_node.visible
	if arrow.visible: # on the bow it lies on the fist; coming from the quiver it hangs from the fingers and swings up
		var lie := Vector3(REST, NOCK, 0.0) - hand; var way := (b.basis.orthonormalized().inverse() * hold_f).normalized(); way = lie.normalized().slerp(way, smoothstep(0.0, 1.0, quiver)); arrow.transform = home * Transform3D(Basis.looking_at(-way, Vector3.UP if absf(way.y) < 0.95 else Vector3.BACK), hand + way * 0.018)
