class_name FinishStaff extends Node
## The last blow as a real move: Dhira and the enemy act together, with their own camera and slow motion.
## slam: low sweep, then a smash down. kick: round the planted staff, both feet. launch: up into the air and down again.
## bat: a beast leaps and is struck out of the air. troll / minotaur: the big ones have a longer end of their own.
## Beaten enemies always turn to light (story rule 8). In FPP the camera stays on the chest, except for the big ones.
const MOVES := {"soldier": ["slam", "kick", "launch"], "lizard": ["launch", "kick", "slam"], "shaman": ["kick", "launch"], "hound": ["bat", "launch"], "gargoyle": ["launch", "bat"]}
const REST := 6.0 # seconds between two finishing moves, unless it is the last enemy
static var turn := {} # which move comes next, for each kind
var raid; var on := false; var ago := 99.0; var f: Foe; var move := ""; var count := 0; var d: Dhira:
	get: return raid.d
var frames := 0; var glow := false
var o: Vector3; var p: Vector3; var v: Vector3; var side: Vector3; var yaw := 0.0 # the enemy's place, Dhira's place, the way between them, across it
var did := {}; var from: Transform3D; var fov0 := 58.0; var near := 1.0; var clock := 0.0; var fpp := false
func _ready() -> void: for a in OS.get_cmdline_user_args(): if a.begins_with("finish=") or a.begins_with("blows="): var t: Node = load("res://tools/%s_show.gd" % ("finish" if a.begins_with("finish=") else "blow")).new(); t.fin = self; add_child(t); break
func _process(dt: float) -> void:
	if not on: ago += dt
func wants(q: Foe) -> bool: # is this last blow worth a move?
	if on or raid.cut or d.down or d.leap > 0.0 or d.vault >= 0.0 or d.climbing or d.combo < 0: return false
	if q.away() > 4.2 + q.girth or absf(q.global_position.y - d.global_position.y) > 1.3: return false
	var last: bool = raid.foes.filter(func(z): return z != q and z.state != "gone").is_empty()
	return q.big or last or ago > REST
func can_end(q: Foe) -> bool: # a giant is beaten and waits for its end: can Dhira begin?
	return not (on or raid.cut or d.down or d.acting or d.leap > 0.0 or d.vault >= 0.0 or d.climbing or d.dodge > 0.0 or d.hurt > 0.0) and d.is_on_floor() and q.t > 0.25 and q.away() < 12.0
func start(q: Foe) -> void:
	on = true; f = q; fpp = d.fpp; did.clear(); clock = 0.0; near = 1.0; count += 1; frames = 0; glow = true
	f.state = "film"; f.collision_layer = 0; f.velocity = Vector3.ZERO; f.ring.visible = false; f.bar.visible = false; raid.free_turn(f); f.fire = 0.0
	d.acting = true; d.blocking = false; d.velocity = Vector3.ZERO; d.combo = -1; d.queued = false; d.model.position = Vector3.ZERO
	for z in raid.foes: if z != f and z.state in ["chase", "blow", "rush", "hit"]: z._calm(0.7)
	p = d.global_position; o = Ridge.at(f.global_position.x, f.global_position.z); v = o - p; v.y = 0.0; v = v.normalized() if v.length() > 0.05 else Vector3(sin(d.model.rotation.y), 0, cos(d.model.rotation.y)); yaw = atan2(v.x, v.z); side = v.cross(Vector3.UP)
	from = d.cam.global_transform; fov0 = d.cam.fov
	if f.big: move = f.kind
	else:
		var l: Array = MOVES[f.kind].filter(func(z): return z != "launch") if fpp else MOVES[f.kind]
		if l.is_empty(): l = ["slam"]
		move = l[turn.get(f.kind, 0) % l.size()]; turn[f.kind] = turn.get(f.kind, 0) + 1
	for a in OS.get_cmdline_user_args(): if a.begins_with("move=") and not f.big: move = a.trim_prefix("move=")
	if f.big:
		raid.film._film(true)
		for z in raid.foes: if z != f: raid.film._hide(z)
	else:
		d.cam_free = fpp; if (d.cam.global_position - p).dot(side) < 0.0: side = -side # the camera goes to the side it is already on
		if not raid.film.sees(p + v * 0.9 + side * 3.3 + Vector3.UP * 1.0, p + v * 0.9 + Vector3.UP): side = -side
	_hud(0.0)
	match move:
		"slam": await _slam()
		"kick": await _kick()
		"launch": await _launch()
		"bat": await _bat()
		"minotaur": await _minotaur()
		_: await _troll()
	_end()
func _hud(a: float) -> void: raid.create_tween().tween_property(raid.hud.pad, "modulate:a", a, 0.15) # nothing covers the picture
func _end() -> void:
	_hud(1.0)
	glow = false; d.staff_home(); d.model.transform = Transform3D(Basis(Vector3.UP, d.model.rotation.y), Vector3.ZERO); d.global_position = _ground(d.global_position) + Vector3.UP * 0.05
	d.anim.play("Idle", 0.2); d.anim.speed_scale = 1.0; d.velocity = Vector3.ZERO; d.combo = -1; d.vault = -1.0; d.landing = 0.0; d.whirl = 0.0; d.acting = false; raid.hud.pressed.clear(); raid.hud.look = Vector2.ZERO
	if f_ok() and f.big or move in ["troll", "minotaur"]: raid.film._back(); raid.film._film(false); d.cam.global_transform = d.cam_home()
	d.cam_free = true; d.cam.fov = 72.0 if d.fpp else 58.0; ago = 0.0; on = false; f = null
# ---- small helpers
func f_ok() -> bool: return is_instance_valid(f)
func _ground(q: Vector3) -> Vector3: q.y = Ridge.height(q.x, q.z); return q
func _once(n: String, now: bool) -> bool:
	if not now or did.has(n): return false
	did[n] = true; return true
func shot(dur: float, step: Callable) -> void: # step(seconds) on every drawn frame, so slow motion stays smooth
	var t := 0.0; step.call(0.0)
	while t < dur:
		await get_tree().process_frame; if get_tree().paused: continue
		var dt := get_process_delta_time(); t += dt; clock += dt; frames += 1; raid.hud.look = Vector2.ZERO; if not d.cam_free: d.shake = maxf(d.shake - dt, 0.0)
		step.call(minf(t, dur))
func _free_way(a: Vector3, dir: Vector3, far: float) -> Vector3: # where a flying body can land: before a trunk, a boulder or a cliff
	var h := a + Vector3.UP * 0.8; var hit := d.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(h, h + dir * (far + 0.6), 1)); if hit: far = maxf(h.distance_to(hit.position) - 0.7, 0.3)
	while far > 0.4 and absf(_ground(a + dir * far).y - a.y) > 0.9: far -= 0.3
	return _ground(a + dir * far)
func cam(eye: Vector3, at: Vector3, fov: float, blend := 0.28) -> void:
	if d.cam_free: # FPP: only the view turns, softly
		var q := at - d.cam.global_position; var k := 1.0 - exp(-get_process_delta_time() * 9.0); d.yaw = lerp_angle(d.yaw, atan2(-q.x, -q.z), k); d.pitch = lerpf(d.pitch, clampf(atan2(q.y, Vector2(q.x, q.z).length()), -0.55, 0.75), k); d.calm_look = 0.0; return
	eye.y = maxf(eye.y, Ridge.height(eye.x, eye.z) + 0.3); var want := 1.0
	for i in 8: want = 1.0 - i * 0.11; if raid.film.sees(at.lerp(eye, want), at): break
	near = lerpf(near, want, 0.2) if clock > 0.05 and want > near else want; eye = at.lerp(eye, near); eye.y = maxf(eye.y, Ridge.height(eye.x, eye.z) + 0.3)
	var g := Transform3D(Basis.IDENTITY, eye).looking_at(at); var w := smoothstep(0.0, blend, clock) if blend > 0.0 else 1.0
	g = from.interpolate_with(g, w); g.origin += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * d.shake * 0.12; d.cam.global_transform = g; d.cam.fov = lerpf(fov0, fov, w)
func home(t: float, dur: float) -> void: # back to the play camera without a cut
	if d.cam_free: return
	if _once("home", true): from = d.cam.global_transform; fov0 = d.cam.fov
	d.cam.global_transform = from.interpolate_with(d.cam_home(), smoothstep(0.0, 1.0, t / dur)); d.cam.fov = lerpf(fov0, 72.0 if d.fpp else 58.0, t / dur)
# ---- Dhira: whole-body poses, mixed over time. Model space: +Z is ahead, +X is Dhira's left
static func P(hip: float, spine: Vector3, mid: Vector3, dir: Vector3, grip: float, l1: Vector3, l2: Vector3, r1: Vector3, r2: Vector3) -> Array: return [hip, spine, mid, dir.normalized(), grip, l1, l2, r1, r2]
static var READY := P(-0.06, Vector3(0, 1, 0.12), Vector3(0, 0.85, 0.34), Vector3(0.55, 0.35, 0.75), 0.0, Vector3(0.15, -1, 0.45), Vector3(0, -1, -0.25), Vector3(-0.2, -1, -0.3), Vector3(0, -1, -0.35))
static var COIL := P(-0.30, Vector3(0, 1, 0.45), Vector3(0, 0.55, 0.40), Vector3(0.1, -0.1, 1), -0.35, Vector3(0.35, -0.65, 0.75), Vector3(0, -1, -0.45), Vector3(-0.35, -0.55, 0.4), Vector3(0, -0.6, -0.9))
static var SWEEP := P(-0.36, Vector3(0.05, 1, 0.55), Vector3(0, 0.36, 0.72), Vector3(0, -0.16, 1), -0.42, Vector3(0.75, -0.65, 0.35), Vector3(0.45, -1, 0.1), Vector3(-0.3, -0.45, 0.7), Vector3(0, -0.8, -0.8))
static var RAISE := P(0.04, Vector3(0, 1, -0.22), Vector3(0, 1.62, -0.15), Vector3(0, 0.62, -0.8), -0.42, Vector3(0.12, -0.5, 0.9), Vector3(0, -0.7, -0.75), Vector3(-0.12, -0.8, 0.5), Vector3(0, -0.5, -0.9))
static var OVER := P(-0.02, Vector3(0, 1, 0.1), Vector3(0, 1.62, 0.45), Vector3(0, 1, 0.45), -0.42, Vector3(0.14, -0.8, 0.6), Vector3(0, -1, -0.5), Vector3(-0.14, -1, 0.1), Vector3(0, -0.7, -0.7))
static var SMASH := P(-0.32, Vector3(0, 1, 0.75), Vector3(0, 0.42, 0.98), Vector3(0, -0.22, 1), -0.42, Vector3(0.3, -0.55, 0.85), Vector3(0, -1, -0.35), Vector3(-0.3, -0.75, -0.25), Vector3(0, -0.45, -0.95))
static var LOW := P(-0.34, Vector3(0, 1, 0.25), Vector3(-0.12, 0.42, 0.15), Vector3(0.05, -0.45, 0.9), -0.25, Vector3(0.3, -0.6, 0.8), Vector3(0, -1, -0.45), Vector3(-0.35, -0.7, -0.2), Vector3(0, -0.5, -0.9))
static var RISE := P(0.03, Vector3(0, 1, -0.20), Vector3(0, 1.42, 0.55), Vector3(0, 1, 0.55), -0.30, Vector3(0.14, -1, 0.25), Vector3(0, -1, -0.1), Vector3(-0.14, -1, -0.25), Vector3(0, -1, -0.3))
static var WIND := P(-0.16, Vector3(-0.12, 1, 0.05), Vector3(-0.42, 1.18, -0.12), Vector3(0.1, 0.55, -0.85), -0.40, Vector3(0.25, -0.9, 0.55), Vector3(0, -1, -0.3), Vector3(-0.25, -0.9, -0.25), Vector3(0, -0.9, -0.5))
static var FRONT := P(-0.14, Vector3(0, 1, 0.22), Vector3(0, 0.98, 0.82), Vector3(-0.1, 0.05, 1), -0.40, Vector3(0.3, -0.85, 0.6), Vector3(0, -1, -0.35), Vector3(-0.25, -0.9, -0.35), Vector3(0, -0.85, -0.6))
static var AFTER := P(-0.10, Vector3(0.12, 1, 0.1), Vector3(0.50, 1.10, 0.25), Vector3(0.85, 0.3, -0.35), -0.34, Vector3(0.25, -0.95, 0.35), Vector3(0, -1, -0.2), Vector3(-0.2, -0.9, -0.4), Vector3(0, -0.85, -0.65))
static var STAND := P(0.0, Vector3(0, 1, 0.0), Vector3(-0.36, 0.76, 0.16), Vector3(0, 1, 0), 0.25, Vector3(0.12, -1, 0.05), Vector3(0, -1, -0.03), Vector3(-0.12, -1, -0.02), Vector3(0, -1, -0.06))
static func mix(a: Array, b: Array, k: float) -> Array:
	var r := []; for i in a.size(): r.append((a[i] as Vector3).slerp(b[i], k) if i == 3 and absf(a[i].dot(b[i])) < 0.995 else lerp(a[i], b[i], k))
	return r
func act(at: Vector3, face: float, pitch: float, t: float, keys: Array, two := true) -> void: # keys: [[time, pose], ...]
	var q: Array = keys[-1][1]
	if t <= keys[0][0]: q = keys[0][1]
	else: for i in range(1, keys.size()): if t < keys[i][0]: q = mix(keys[i - 1][1], keys[i][1], smoothstep(0.0, 1.0, (t - keys[i - 1][0]) / (keys[i][0] - keys[i - 1][0]))); break
	stand(at, face, pitch, q[0]); Pose.base(d.anim, "Idle", 0.0); d._legs(q[5], q[6], q[7], q[8]); d._aim("Spine", "Neck", q[1]); if two: d._aim("Neck", "Head", Vector3(0, 1, 0.18))
	var m := d.model.global_transform; var y := (m.basis * (q[3] as Vector3)).normalized(); var x := y.cross(m.basis.x).normalized(); x = x if x.length() > 0.5 else m.basis.z; d.loose = true; d.staff.top_level = true; var c: Vector3 = m * (q[2] as Vector3); d.staff.global_transform = Transform3D(Basis(x, y, x.cross(y)), c)
	Pose.reach(d.skel, "Right", c + y * (q[4] - (0.15 if two else 0.0)), m.basis * Vector3(-0.8, -0.6, -0.2)); if two: Pose.reach(d.skel, "Left", c + y * (q[4] + 0.15), m.basis * Vector3(0.8, -0.6, -0.2))
	else: d._aim("LeftUpperArm", "LeftLowerArm", Vector3(0.35, -1, 0.05)); d._aim("LeftLowerArm", "LeftHand", Vector3(0.1, -1, 0.25))
func stand(at: Vector3, face: float, pitch: float, hip := 0.0) -> void: # the body turns round its middle
	if d.cam_free: pitch = 0.0; face = d.yaw + PI + clampf(angle_difference(d.yaw + PI, face), -0.6, 0.6) if absf(angle_difference(d.yaw + PI, face)) < 1.2 else d.yaw + PI
	d.global_position = at; var r := Basis(Vector3.UP, face) * Basis(Vector3.RIGHT, pitch); d.model.transform = Transform3D(r, Vector3.UP * (0.72 + hip) - r * (Vector3.UP * 0.72))
func whirl(at: Vector3, face: float, u: float, turns := 2.0) -> void: # one hand turns the staff: the move is over
	if d.loose: d.staff_home(); raid.sound("twirl")
	stand(at, face, 0.0); Pose.base(d.anim, "Idle", 0.0); d.whirl = 0.08 if u < 1.0 else 0.0; d.staff.transform = Transform3D(Basis(Vector3.RIGHT, smoothstep(0.0, 1.0, u) * TAU * turns), Vector3.ZERO); var k := sin(clampf(u, 0.0, 1.0) * PI)
	Pose.aim(d.skel, "RightUpperArm", "RightLowerArm", Vector3(-0.8, 0.1, 0.45), k); Pose.aim(d.skel, "RightLowerArm", "RightHand", Vector3(-0.45, 0.6, 0.6), k); Pose.aim(d.skel, "LeftUpperArm", "LeftLowerArm", Vector3(0.7, -0.6, 0.0), k)
# ---- the enemy's body: thrown, turning, lying
func body(at: Vector3, flip: float, lie: float, face := yaw + PI) -> void: # at: the ground point plus the height; lie 0 in the air .. 1 flat on the ground
	if not f_ok(): return
	Foe.limp(f, at, flip, lie, face)
func fly(a: Vector3, b: Vector3, high: float, u: float, turns: float, h0 := 0.0) -> void: # from a to b in an arc; h0: height at the start
	var q := a.lerp(b, u); q.y += h0 * (1.0 - u) + high * 4.0 * u * (1.0 - u); body(q, -TAU * turns * u, smoothstep(0.72, 1.0, u) * 0.55)
func settle(b: Vector3, dir: Vector3, s: float, n: String) -> void: # one small bounce, then it slides to a stop. s: seconds since the landing
	if not f_ok(): return
	if _once(n, true): raid.sound("land"); raid.sound("thud"); raid.dust(b); raid.chunks(b, "earth", 6, 3.4, 0.05); d.shake = maxf(d.shake, 0.22)
	d.shake = maxf(d.shake, 0.22)
	var k := 1.0 - exp(-s * 5.0); var q := _ground(b + dir * 0.7 * k); q.y += sin(clampf(s / 0.30, 0.0, 1.0) * PI) * 0.20; body(q, 0.0, lerpf(0.55, 1.0, smoothstep(0.05, 0.45, s))); f.global_position = q
func blow(at: Vector3, big := false) -> void: # the last hit itself: a short freeze, light, sound, reward
	if not f_ok(): return
	raid.impact(at, true, 0); raid.sound("heavy"); var up := at.y - _ground(at).y; if up < 1.7 or big: raid.wave_ring(_ground(at), 1.9 if not big else 5.5, Color(1.0, 0.82, 0.4, 0.6))
	d.shake = 0.35 if not big else 0.8; f.voice("die"); f._flash(); f.global_position = at - Vector3.UP * f.k.tall * 0.5; raid.killed(f, v, true); f.global_position = _ground(at);
	if f.kind == "gargoyle": f.petrify()
	raid._stop(0.10 if not big else 0.16, 0.2) # a slow number above 0.2 wins over other freezes
	f.life.look = 0.0; f.life.sleep(0.6); if f.gaze: f.gaze.w = 0.0; f.embers(false)
func slow(s: float, k := 0.3) -> void: raid._stop(s, k)
func burn(extra := 0.0) -> void: # hand the enemy over to its own way of vanishing
	if not f_ok(): return
	f.done = true; f.state = "gone"; f.t = -extra; f.velocity = Vector3.ZERO
# ---- the moves. p: Dhira's place, o: the enemy's place
func _step_in(gap: float) -> void:
	if d.cam_free: gap = maxf(gap + 0.3, f.room() + 0.35)
	o = _ground(p + v * gap) if f_ok() and not f.big else o
func _slam() -> void:
	var a := o; _step_in(1.45); var up := o + v * 0.15; var bang := _free_way(o, v, 0.5)
	await shot(1.62, func(t: float):
		var s := t - 0.40
		if t < 0.40: # low sweep, one full turn, the legs go
			act(p, yaw + lerpf(2.4, -TAU - 0.5, smoothstep(0.02, 0.40, t)) if not d.cam_free else yaw, 0.0, t, [[0.0, READY], [0.12, COIL], [0.20, SWEEP], [0.36, SWEEP], [0.40, COIL]])
		else: # up, over the head, down
			var j: float = Pose.key(s, [[0.0, 0.0], [0.24, 0.75], [0.36, 0.80], [0.50, 0.0]]) if not d.cam_free else 0.0; act(p + Vector3.UP * j, yaw, 0.0, s, [[0.0, COIL], [0.18, RAISE], [0.34, RAISE], [0.42, OVER], [0.49, SMASH], [0.80, SMASH], [1.0, READY]])
		if _once("w", t > 0.10): raid.sound("swing"); raid.burst(p + Vector3.UP * 0.15, 16, 0.6, 0.5, 2.6, Color(0.5, 0.44, 0.34, 0.5))
		if _once("c", t > 0.24): raid.sound("hit"); raid.sparks(o + Vector3.UP * 0.25, Color(1, 0.8, 0.4)); d.shake = 0.12
		if t < 0.24: f_stagger(a.lerp(o, smoothstep(0.0, 0.2, t)), t)
		elif t < 0.88: var u := (t - 0.24) / 0.64; var q := o.lerp(up, u); q.y += Pose.key(u, [[0.0, 0.0], [0.45, 1.15], [0.86, 1.05], [1.0, 0.0]]) * (0.28 if d.cam_free else 1.0); body(q, (-1.35 if not d.cam_free else -0.95) * smoothstep(0.0, 0.5, u) * (1.0 - smoothstep(0.86, 1.0, u)), smoothstep(0.86, 1.0, u) * 0.5)
		else: settle(up, v * 0.3, t - 0.88, "land")
		if _once("s", t > 0.68): slow(0.30, 0.28); raid.sound("swing")
		if _once("b", t > 0.87): blow(up + Vector3.UP * 0.5); raid.sound("slam"); Blaze.cracks(raid, up, 2.6, 0.25); raid.chunks(up, "stone", 8, 5.0, 0.08)
		if _once("z", t > 1.55): burn()
		var look := p.lerp(o, 0.6) + Vector3.UP * (0.75 if t < 0.4 or t > 0.9 else 1.15); cam(p.lerp(o, 0.5) + side * 3.1 - v * 0.7 + Vector3.UP * 0.65, look if not d.cam_free else (o + Vector3.UP * lerpf(1.45, 0.45, smoothstep(0.75, 0.95, t))), 50.0))
	await _over(p)
func f_stagger(at: Vector3, t: float) -> void: if f_ok(): f.model.global_transform = Transform3D(Basis(Vector3.UP, yaw + PI), at); Pose.base(f.anim, "Hit", minf(0.1 + t, 0.45))
func _over(at: Vector3) -> void: # staff turns once, the camera goes home
	did.erase("home"); await shot(0.46, func(t: float): whirl(at, yaw, t / 0.42); home(t, 0.46))
func _kick() -> void:
	var a := o; _step_in(1.75); var pole := _ground(p + v * 0.80); var hit := o - v * 0.45; var b := _free_way(o, v, 3.5 if not d.cam_free else 2.3)
	await shot(1.75, func(t: float):
		var pitch: float = Pose.key(t, [[0.0, 0.25], [0.16, 0.45], [0.46, -1.35], [0.56, -1.40], [0.98, -TAU]]); var way: float = Pose.key(t, [[0.0, 0.0], [0.16, 0.10], [0.47, 0.72], [0.56, 0.70], [1.0, 0.0]]); var j: float = Pose.key(t, [[0.12, 0.0], [0.42, 0.42], [0.56, 0.45], [0.76, 0.85], [1.02, 0.0]])
		if d.cam_free: way *= 0.35; j *= 0.35
		var tuck: float = Pose.key(t, [[0.10, 0.0], [0.34, 1.0], [0.40, 1.0], [0.48, 0.0], [0.58, 0.05], [0.72, 1.0], [0.96, 0.25], [1.06, 0.6], [1.25, 0.0]])
		stand(p + v * way + Vector3.UP * j, yaw, pitch, -0.14 * sin(clampf((t - 0.98) / 0.3, 0.0, 1.0) * PI)); Pose.base(d.anim, "Idle", 0.0)
		if d.cam_free: var e: float = Pose.key(t, [[0.12, 0.0], [0.40, 0.35], [0.48, 1.0], [0.62, 1.0], [0.9, 0.0]]); d._legs(Vector3(0.12, lerpf(-1, 0.05, e), e + 0.05), Vector3(0, lerpf(-1.0, 0.05, smoothstep(0.35, 1.0, e)), e), Vector3(-0.12, lerpf(-1, 0.05, e), e + 0.05), Vector3(0, lerpf(-1.0, 0.05, smoothstep(0.35, 1.0, e)), e))
		else: d._legs(Vector3(0.10, -1.0 + tuck * 1.2, tuck + 0.02), Vector3(0, -1, -tuck), Vector3(-0.10, -1.0 + tuck * 1.05, tuck + 0.02), Vector3(0, -1, -tuck * 0.9))
		if t < 0.60: d.vault_yaw = yaw; var h: Vector3 = d.model.global_transform * Vector3(-0.05, 1.05, 0.34); d._hold(pole, h); d._grip(minf(h.distance_to(pole) + 0.05, 1.45))
		else: whirl_air(t - 0.60, 0.5)
		if _once("w", t > 0.10): raid.sound("plant"); raid.chunks(pole, "earth", 3, 2.0, 0.04)
		if _once("v", t > 0.20): raid.sound("vault"); if not d.cam_free: Wind.around(raid, d, 1.0, 0.7, 0.4)
		if t < 0.50: f_stagger(a.lerp(o, smoothstep(0.0, 0.25, t)), t * 0.5)
		elif t < 1.16: fly(o, b, 0.75, (t - 0.50) / 0.66, 1.0, 0.25)
		else: settle(b, v, t - 1.16, "land")
		if _once("s", t > 0.36): slow(0.28, 0.3)
		if _once("b", t > 0.49): blow(hit + Vector3.UP * 1.05); raid.burst(hit + Vector3.UP, 14, 0.4, 0.5, 5.0, Color(1, 0.95, 0.85, 0.5))
		if _once("l", t > 1.0): raid.sound("land"); raid.wave_ring(p, 1.4, Color(0.85, 0.95, 0.9, 0.4)); raid.dust(p)
		if _once("z", t > 1.68): burn()
		var go := smoothstep(0.52, 1.1, t); cam(p.lerp(o, 0.45) + side * lerpf(2.9, 4.3, go) - v * lerpf(0.2, 0.9, go) + Vector3.UP * 0.8, (p.lerp(o, 0.55) + Vector3.UP * 0.95).lerp(p.lerp(b, 0.42) + Vector3.UP * 0.7, go) if not d.cam_free else (o.lerp(b, go) + Vector3.UP * lerpf(1.05, 0.5, go)), 50.0))
	await _over(p)
func whirl_air(s: float, dur: float) -> void:
	if d.loose: d.staff_home(); raid.sound("twirl")
	d.whirl = 0.08 if s < dur else 0.0; d.staff.transform = Transform3D(Basis(Vector3.RIGHT, smoothstep(0.0, 1.0, s / dur) * TAU * 2.0), Vector3.ZERO); var k := 1.0 - smoothstep(dur, dur + 0.2, s)
	Pose.aim(d.skel, "RightUpperArm", "RightLowerArm", Vector3(-0.8, 0.25, 0.45), k); Pose.aim(d.skel, "RightLowerArm", "RightHand", Vector3(-0.45, 0.6, 0.6), k); Pose.aim(d.skel, "LeftUpperArm", "LeftLowerArm", Vector3(0.95, 0.15, 0.1), k); Pose.aim(d.skel, "LeftLowerArm", "LeftHand", Vector3(0.8, 0.45, 0.3), k)
func _launch() -> void:
	var a := o; _step_in(1.35); var high := 2.3; var b := _free_way(o, v, 1.7); var land := _ground(p + v * 0.45)
	await shot(1.98, func(t: float):
		var j: float = Pose.key(t, [[0.44, 0.0], [0.78, 1.95], [0.98, 2.05], [1.30, 0.0]]); var way := smoothstep(0.44, 1.2, t) * 0.45; var pitch: float = Pose.key(t, [[0.46, 0.0], [0.86, -TAU]]) if t < 0.86 else 0.0
		if t < 0.44: act(p, yaw, 0.0, t, [[0.0, READY], [0.14, LOW], [0.18, LOW], [0.27, RISE], [0.34, RISE], [0.44, COIL]])
		elif t < 0.82: act(p + v * way + Vector3.UP * j, yaw, pitch, t, [[0.44, COIL], [0.56, RAISE], [0.82, RAISE]])
		else: act(p + v * way + Vector3.UP * j, yaw, 0.0, t, [[0.82, RAISE], [0.96, RAISE], [1.03, OVER], [1.09, SMASH], [1.62, SMASH], [1.9, READY]])
		if _once("w", t > 0.16): raid.sound("swing")
		if _once("c", t > 0.24): raid.sound("heavy"); raid.impact(o + Vector3.UP * 0.9, false, 0); f.voice("hurt"); d.shake = 0.15; slow(0.05, 0.2); raid.burst(o + Vector3.UP * 0.1, 18, 0.6, 0.5, 3.0, Color(0.5, 0.44, 0.34, 0.5))
		if _once("v", t > 0.46): raid.sound("vault"); raid.wave_ring(p, 1.5, Color(0.85, 0.95, 0.9, 0.4)); Wind.around(raid, d, 1.1, 0.8, 0.5)
		if t < 0.24: f_stagger(a.lerp(o, smoothstep(0.0, 0.2, t)), t)
		elif t < 1.08: var q := o + v * 0.35 * smoothstep(0.24, 1.0, t); q.y += Pose.key(t, [[0.24, 0.0], [0.44, 1.45], [0.74, high], [1.08, high - 0.25]]); body(q, lerpf(0.0, -TAU - 1.2, smoothstep(0.24, 1.08, t)), 0.0)
		elif t < 1.22: var u := (t - 1.08) / 0.14; var q := (o + v * 0.35).lerp(b, u); q.y += (high - 0.25) * (1.0 - u * u); body(q, lerpf(-TAU - 1.2, -TAU, u), u * 0.5)
		else: settle(b, v, t - 1.22, "land")
		if _once("s", t > 0.86): slow(0.42, 0.27); raid.sound("swing")
		if _once("b", t > 1.07): blow(o + v * 0.35 + Vector3.UP * (high + 0.4))
		if _once("g", t > 1.22): raid.sound("slam"); Blaze.cracks(raid, b, 3.0, 0.2); raid.wave_ring(b, 2.6, Color(1.0, 0.75, 0.35, 0.6)); raid.chunks(b, "stone", 10, 5.5, 0.08); d.shake = 0.5
		if _once("l", t > 1.30): raid.sound("land"); raid.dust(land)
		if _once("z", t > 1.86): burn()
		var up: float = Pose.key(t, [[0.25, 0.9], [0.75, 2.2], [1.02, 2.2], [1.24, 0.6]]); cam(p.lerp(o, 0.7) + side * 3.8 - v * 0.9 + Vector3.UP * lerpf(0.55, 0.9, smoothstep(0.3, 0.8, t)), p.lerp(o, 0.75) + Vector3.UP * up, 54.0))
	p = land; await _over(land)
func _bat() -> void: # a beast springs once more and is struck out of the air
	var a := o; var back := _free_way(o, v, 1.5); var meet := _ground(p + v * 1.15); var out := v.rotated(Vector3.UP, 0.5 * signf(side.dot(v.cross(Vector3.UP)))); var b := _free_way(meet, out, 3.4 if not d.cam_free else 2.4); var fl := f.lift
	await shot(1.86, func(t: float):
		act(p - v * 0.12 * smoothstep(0.1, 0.4, t), yaw + (Pose.key(t, [[0.0, 0.0], [0.34, -0.55], [0.60, -0.70], [0.72, 0.15], [0.86, 0.75], [1.15, 0.75], [1.45, 0.0]]) if not d.cam_free else 0.0), 0.0, t, [[0.0, READY], [0.34, WIND], [0.60, WIND], [0.70, FRONT], [0.82, AFTER], [1.15, AFTER], [1.45, READY]])
		if t < 0.70:
			var q := a.lerp(back, smoothstep(0.0, 0.30, t)); var clip := 0.10 + t; var tip := 0.0
			if t < 0.30: q.y += fl * (1.0 - t / 0.3) + 0.25 * sin(t / 0.30 * PI)
			else: var u := (t - 0.36) / 0.34; clip = lerpf(0.42, 0.68, clampf(u, 0.0, 1.0)); u = clampf(u, 0.0, 1.0); q = back.lerp(meet, u); q.y += 0.62 * smoothstep(0.0, 0.8, u); tip = lerpf(0.0, -0.35, u)
			if f_ok(): f.model.global_transform = Transform3D(Basis(Vector3.UP, yaw + PI) * Basis(Vector3.RIGHT, tip), q); Pose.base(f.anim, "Pounce", clip * f.anim.get_animation("Pounce").length / 1.33); if f.gaze: f.gaze.goal = p + Vector3.UP * 0.9; f.gaze.snarl = 2.0
		elif t < 1.36: var u := (t - 0.70) / 0.66; fly(meet, b, 0.55, u, 1.0, 0.62)
		else: settle(b, out, t - 1.36, "land")
		if _once("h", t > 0.32): f.voice("attack")
		if _once("s", t > 0.52): slow(0.36, 0.27); raid.sound("swing")
		if _once("b", t > 0.70): blow(meet + Vector3.UP * 1.05)
		if _once("z", t > 1.72): burn()
		var go := smoothstep(0.74, 1.3, t); cam(p.lerp(meet, 0.6) + side * lerpf(3.7, 4.1, go) - v * lerpf(0.4, 1.0, go) + Vector3.UP * lerpf(0.6, 0.95, go), (p.lerp(back, 0.42) + Vector3.UP * 0.9).lerp(p.lerp(b, 0.42) + Vector3.UP * 0.55, go) if not d.cam_free else (meet.lerp(b, go) + Vector3.UP * lerpf(1.35, 0.45, go)), 52.0))
	await _over(p)
# ---- the big ones
func _troll() -> void: # it sinks to its knee; Dhira runs, flies over its head and brings the staff down
	var tall: float = f.k.tall; var open := _free_way(o, -v, 4.8); p = open; var top := tall * 0.72
	var s1 := _clear_side(o - v * 2.0, 4.6); raid.sound("rumble"); f.voice("hurt"); raid.film.dusk(0.45, 0.3)
	await shot(1.0, func(t: float): # 1. the club sinks, the ground shakes; Dhira turns the staff
		Pose.base(f.anim, "Yield", f.anim.get_animation("Yield").length * smoothstep(0.0, 0.95, t)); f.model.global_transform = Transform3D(Basis(Vector3.UP, yaw + PI), o); whirl(p, yaw, t / 0.75, 3.0)
		if _once("k", t > 0.55): raid.sound("land"); raid.sound("boom"); d.shake = 0.35; raid.dust(o - v * 0.4); raid.chunks(o - v * 0.6, "stone", 6, 3.0, 0.1)
		cam(p - v * 1.9 + s1 * 0.95 + Vector3.UP * 0.75, p.lerp(o, 0.55) + Vector3.UP * lerpf(1.7, 1.35, t), 48.0, 0.3))
	var jump := _ground(o - v * 2.7); var mid := o + Vector3.UP * (top + 0.75); raid.sound("breath")
	await shot(0.42, func(t: float): # 2. three quick steps
		d.staff_home(); stand(p.lerp(jump, t / 0.42), yaw, 0.12); Pose.base(d.anim, "Run", fmod(t * 1.7, 0.66)); if _once("st%d" % int(t / 0.14), true): raid.sound("step"); raid.burst(d.global_position + Vector3.UP * 0.1, 6, 0.4, 0.4, 1.6, Color(0.5, 0.44, 0.34, 0.5))
		cam(p.lerp(jump, t / 0.42) + s1 * 2.3 - v * 0.6 + Vector3.UP * 0.5, p.lerp(jump, t / 0.42) + v * 0.9 + Vector3.UP * 1.0, 56.0, 0.0))
	raid.sound("plant"); raid.sound("vault"); raid.wave_ring(jump, 2.0, Color(0.85, 0.95, 0.9, 0.5)); raid.chunks(jump, "earth", 6, 3.0, 0.05); Wind.around(raid, d, 1.3, 0.9, 0.6)
	await shot(1.02, func(t: float): # 3. up against the sky, one turn, both hands on the staff
		var u := minf(t / 0.86, 1.0); var q := jump.lerp(o - v * 1.15, smoothstep(0.0, 1.0, u)); q.y = lerpf(jump.y, o.y + top - 0.35, smoothstep(0.0, 1.0, u)) + sin(u * PI) * 1.7; act(q, yaw, Pose.key(t, [[0.04, 0.0], [0.50, TAU]]) if t < 0.5 else 0.0, t, [[0.0, COIL], [0.16, RAISE], [0.70, RAISE], [0.79, OVER], [0.86, SMASH]])
		if _once("s", t > 0.44): slow(0.60, 0.27); raid.sound("swing")
		if _once("b", t > 0.86): blow(mid - v * 0.45 - Vector3.UP * 0.5, true); raid.sound("slam"); raid.sound("thunder"); raid.pillar(o, Color(1.0, 0.8, 0.4), 1.0, 9.0, 0.9)
		cam(o - v * 3.2 + s1 * 4.0 + Vector3.UP * 0.5, q.lerp(o + Vector3.UP * top * 0.7, 0.46), 62.0, 0.0))
	var hero := _ground(o - v * 3.1); var ay := o.y + top - 0.35; var fell := _free_way(o, v, 1.2); var lens := _clear_side(hero - v * 1.5, 2.0)
	await shot(1.5, func(t: float): # 4. Dhira lands in front and does not look back; behind, the giant goes down
		var u := smoothstep(0.0, 0.42, t); var q := (o - v * 1.15).lerp(hero, u); q.y = lerpf(ay, hero.y, u * u) + sin(u * PI) * 0.5; act(q, yaw + lerpf(0.0, PI, smoothstep(0.05, 0.42, t)), 0.0, t, [[0.0, SMASH], [0.2, RAISE], [0.42, LOW], [0.95, LOW], [1.45, READY]])
		if _once("l", t > 0.42): raid.sound("land"); raid.dust(hero); raid.wave_ring(hero, 2.0, Color(1, 0.85, 0.5, 0.6))
		var w: float = Pose.key(t, [[0.0, 0.0], [0.30, 0.10], [0.85, 0.52], [1.3, 1.0]])
		if f_ok(): # from its knees it leans back, then crashes down
			if t < 0.30: Pose.base(f.anim, "Yield", f.anim.get_animation("Yield").length * (1.0 - t)); f.model.global_transform = Transform3D(Basis(Vector3.UP, yaw + PI) * Basis(Vector3.RIGHT, -0.5 * t / 0.30), o)
			else: Pose.base(f.anim, "KnockBack", f.anim.get_animation("KnockBack").length * lerpf(0.26, 0.98, smoothstep(0.1, 1.0, w))); f.model.global_transform = Transform3D(Basis(Vector3.UP, yaw + PI), o.lerp(fell, w))
		if _once("g", t > 0.80): raid.sound("slam"); raid.sound("boom"); d.shake = 0.75; for i in 3: raid.dust(fell + v * (i - 1.0))
		if _once("g2", t > 0.81): raid.chunks(fell, "stone", 16, 6.5, 0.14); Wind.leaves(raid, fell, 40, 2.4); Blaze.cracks(raid, fell, 5.0, 0.6)
		cam(hero - v * 2.5 + lens * 1.0 + Vector3.UP * lerpf(0.5, 0.75, t / 1.5), hero + v * 1.0 + Vector3.UP * lerpf(1.5, 1.05, smoothstep(0.2, 0.9, t)), 50.0, 0.0))
	await _hero(hero, lens, fell)
func _minotaur() -> void: # one more charge: Dhira goes over it and strikes its back; it ploughs into the ground
	var far := _free_way(p, v, 7.0); o = far; var past := _free_way(p, -v, 3.0); var s1 := _clear_side(p + v * 1.0, 4.4); var fl := f.anim.get_animation("Run").length; f.voice("attack"); raid.film.dusk(0.45, 0.3)
	await shot(0.62, func(t: float): # 1. it scrapes the ground, head down
		f.model.global_transform = Transform3D(Basis(Vector3.UP, yaw + PI) * Basis(Vector3.RIGHT, 0.20), o); Pose.base(f.anim, "Run", fmod(t * 0.5, fl)); act(p, yaw, 0.0, t, [[0.0, READY], [0.4, COIL]])
		if _once("k%d" % int(t / 0.2), true): raid.sound("step"); raid.burst(o + v * 0.4 + Vector3.UP * 0.1, 10, 0.6, 0.5, 2.4, Color(0.42, 0.36, 0.26, 0.5))
		cam(o - v * 2.6 + s1 * 0.9 + Vector3.UP * 0.6, o + Vector3.UP * 1.4, 46.0, 0.25))
	raid.sound("rumble"); var hit := p + v * 0.2
	await shot(1.10, func(t: float): # 2. it storms on; over its horns, slow motion, the staff on its back
		var q := o.lerp(hit, minf(t / 0.98, 1.06)); q.y = Ridge.height(q.x, q.z); f.model.global_transform = Transform3D(Basis(Vector3.UP, yaw + PI) * Basis(Vector3.RIGHT, 0.32), q); Pose.base(f.anim, "Run", fmod(t * 1.9, fl))
		var j: float = Pose.key(t, [[0.42, 0.0], [0.80, 2.45], [0.98, 1.95]]); act(p + v * 0.5 * smoothstep(0.42, 0.98, t) + Vector3.UP * j, yaw + PI * smoothstep(0.60, 0.88, t), Pose.key(t, [[0.42, 0.0], [0.80, TAU]]) if t < 0.80 else 0.0, t, [[0.0, COIL], [0.42, COIL], [0.56, RAISE], [0.84, RAISE], [0.91, OVER], [0.98, SMASH]])
		if _once("b%d" % int(t / 0.16), true): raid.sound("step"); d.shake = maxf(d.shake, 0.16); raid.burst(q + Vector3.UP * 0.1, 10, 0.6, 0.6, 2.4, Color(0.42, 0.36, 0.26, 0.5))
		if _once("v", t > 0.42): raid.sound("vault"); raid.wave_ring(p, 1.8, Color(0.85, 0.95, 0.9, 0.5)); Wind.around(raid, d, 1.2, 0.8, 0.5)
		if _once("s", t > 0.62): slow(0.62, 0.27); raid.sound("swing")
		if _once("bb", t > 0.98): blow(hit + Vector3.UP * 1.9, true); raid.sound("slam"); raid.pillar(hit, Color(1.0, 0.8, 0.4), 0.9, 8.0, 0.8)
		cam(p + s1 * 4.5 + v * 1.0 + Vector3.UP * 0.7, p + v * lerpf(2.4, 0.3, smoothstep(0.1, 0.75, t)) + Vector3.UP * lerpf(1.1, 1.75, smoothstep(0.4, 0.8, t)), 56.0, 0.0))
	var land := _ground(p + v * 1.5); var top := d.global_position; var lens := _clear_side(land + v * 1.5, 2.0)
	await shot(1.5, func(t: float): # 3. face down, ploughing the earth; Dhira lands with the back to it
		var u := smoothstep(0.0, 0.40, t); var q := top.lerp(land, u); q.y = lerpf(top.y, land.y, u * u); act(q, yaw + PI - PI * smoothstep(0.05, 0.40, t), 0.0, t, [[0.0, SMASH], [0.2, RAISE], [0.40, LOW], [0.95, LOW], [1.45, READY]])
		if _once("l", t > 0.40): raid.sound("land"); raid.dust(land); raid.wave_ring(land, 2.0, Color(1, 0.85, 0.5, 0.6))
		var w := 1.0 - pow(1.0 - clampf(t / 1.05, 0.0, 1.0), 2.4); var g := hit.lerp(past, w); g.y = Ridge.height(g.x, g.z); var tip: float = Pose.key(t, [[0.0, 0.32], [0.34, 1.32], [0.46, 1.22], [0.6, 1.38]]); var h := lerpf(1.0, 0.52, smoothstep(0.0, 0.36, t))
		if f_ok(): var r := Basis(Vector3.UP, yaw + PI) * Basis(Vector3.RIGHT, tip); Pose.base(f.anim, "Yield", f.anim.get_animation("Yield").length * 0.35 * smoothstep(0.0, 0.4, t)); f.model.global_transform = Transform3D(r, g + Vector3.UP * h - r * (Vector3.UP * 1.0)); f.global_position = g
		if _once("g", t > 0.34): raid.sound("slam"); raid.sound("boom"); d.shake = 0.7; raid.chunks(g, "stone", 12, 6.0, 0.12); Blaze.cracks(raid, g, 4.5, 0.6)
		if t > 0.3 and t < 0.95 and _once("d%d" % int(t / 0.09), true): raid.dust(g - v * 0.8); raid.chunks(g - v * 0.8, "earth", 2, 3.0, 0.07)
		cam(land + v * 2.5 + lens * 1.0 + Vector3.UP * lerpf(0.5, 0.75, t / 1.5), land - v * 1.0 + Vector3.UP * 1.0, 50.0, 0.0))
	yaw += PI; v = -v; await _hero(land, lens, past)
func _clear_side(c: Vector3, far: float) -> Vector3: var s := v.cross(Vector3.UP); return s if raid.film.sees(_ground(c + s * far) + Vector3.UP, c + Vector3.UP) else -s
func _hero(at: Vector3, lens: Vector3, fell: Vector3) -> void: # Dhira stands up, the staff on the ground; behind, everything turns to light
	if f_ok(): f.global_position = fell; burn(-0.2)
	raid.pillar(fell, Color(1.0, 0.78, 0.35), 1.5, 9.0, 1.6); raid.film.dusk(0.0, 1.4); did.erase("home")
	await shot(1.35, func(t: float):
		act(at, yaw + PI, 0.0, t, [[0.0, READY], [0.45, STAND]], t < 0.12); if _once("t", t > 0.42): raid.sound("plant"); raid.wave_ring(at, 2.4, Color(1, 0.85, 0.5, 0.7))
		cam(at - v * lerpf(2.5, 2.1, t / 1.35) + lens * lerpf(1.0, 0.75, t / 1.35) + Vector3.UP * lerpf(0.75, 0.95, t / 1.35), at + v * 1.0 + Vector3.UP * 1.1, 48.0, 0.0))
	d.yaw = atan2(v.x, v.z) + PI if d.fpp else d.yaw; d.model.rotation.y = yaw + PI
