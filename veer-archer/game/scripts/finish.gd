class_name Finish extends Node
## The last blow as a real move: the archer and the enemy act together, with their own camera and slow motion.
## pierce: a full draw, the camera flies beside the arrow. sky: a somersault backwards, the shot comes from above. three: three quick arrows, each throws it further.
## bat: a beast leaps and is shot out of the air. troll / minotaur: the big ones have a longer end of their own.
## Beaten enemies always turn to light (story rule 8). In FPP the camera stays on the chest, except for the big ones.
const MOVES := {"soldier": ["pierce", "sky", "three"], "lizard": ["three", "pierce", "sky"], "shaman": ["pierce", "sky"], "hound": ["bat", "three"], "gargoyle": ["pierce", "bat"]}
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
	if q.away() > 13.0 or q.away() < 1.6 or absf(q.global_position.y - d.global_position.y) > 2.2 or not raid.film.sees(d.global_position + Vector3.UP * 1.4, q.global_position + Vector3.UP): return false
	var last: bool = raid.foes.filter(func(z): return z != q and z.state != "gone").is_empty()
	return q.big or last or ago > REST
func can_end(q: Foe) -> bool: # a giant is beaten and waits for its end: can Dhira begin?
	return not (on or raid.cut or d.down or d.acting or d.leap > 0.0 or d.vault >= 0.0 or d.climbing or d.dodge > 0.0 or d.hurt > 0.0) and d.is_on_floor() and q.t > 0.25 and q.away() < 12.0
func start(q: Foe) -> void:
	on = true; aim = Vector3.ZERO; darts.clear(); f = q; fpp = d.fpp; did.clear(); clock = 0.0; near = 1.0; count += 1; frames = 0; glow = true
	f.state = "film"; f.collision_layer = 0; f.velocity = Vector3.ZERO; f.ring.visible = false; f.bar.visible = false; raid.free_turn(f); f.fire = 0.0
	d.acting = true; d.blocking = false; d.velocity = Vector3.ZERO; d.combo = -1; d.queued = false; d.model.position = Vector3.ZERO
	for z in raid.foes: if z != f and z.state in ["chase", "blow", "rush", "hit"]: z._calm(0.7)
	p = d.global_position; o = Ridge.at(f.global_position.x, f.global_position.z); v = o - p; v.y = 0.0; v = v.normalized() if v.length() > 0.05 else Vector3(sin(d.model.rotation.y), 0, cos(d.model.rotation.y)); yaw = atan2(v.x, v.z); side = v.cross(Vector3.UP)
	from = d.cam.global_transform; fov0 = d.cam.fov
	if f.big: move = f.kind
	else:
		var l: Array = MOVES[f.kind].filter(func(z): return z != "sky") if fpp else MOVES[f.kind]
		if l.is_empty(): l = ["pierce"]
		move = l[turn.get(f.kind, 0) % l.size()]; turn[f.kind] = turn.get(f.kind, 0) + 1
	for a in OS.get_cmdline_user_args(): if a.begins_with("move=") and not f.big: move = a.trim_prefix("move=")
	if f.big:
		raid.film._film(true)
		for z in raid.foes: if z != f: raid.film._hide(z)
	else:
		d.cam_free = fpp; if (d.cam.global_position - p).dot(side) < 0.0: side = -side # the camera goes to the side it is already on
		if _crowd(side) > _crowd(-side): side = -side
	_hud(0.0)
	match move:
		"pierce": await _pierce()
		"three": await _three()
		"sky": await _sky()
		"bat": await _bat()
		"minotaur": await _minotaur()
		_: await _troll()
	_end()
func _crowd(way: Vector3) -> float: # what stands between the camera and the enemy on this side
	var eye := o + way * 3.2 - v * 1.4; var n := 0.0 if raid.film.sees(eye + Vector3.UP * 1.0, o + Vector3.UP) else 3.0
	for z in raid.foes: if z != f and z.state != "gone" and Geometry3D.get_closest_point_to_segment(z.global_position, eye, o).distance_to(z.global_position) < 1.1 + z.girth: n += 1.0
	return n - (0.4 if (d.cam.global_position - p).dot(way) > 0.0 else 0.0)
func _hud(a: float) -> void: raid.create_tween().tween_property(raid.hud.pad, "modulate:a", a, 0.15) # nothing covers the picture
func _end() -> void:
	_hud(1.0)
	glow = false; d.staff_home(); d.linger = 0.0; d.model.transform = Transform3D(Basis(Vector3.UP, d.model.rotation.y), Vector3.ZERO); d.global_position = _ground(d.global_position) + Vector3.UP * 0.05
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
# ---- the archer: whole-body poses, mixed over time. Model space: +Z is ahead, +X is the left side
# hip height, trunk, where the arrow points, how far the string is drawn, how much of the bow arms, upper and lower legs left and right
static func P(hip: float, spine: Vector3, dir: Vector3, draw: float, much: float, l1: Vector3, l2: Vector3, r1: Vector3, r2: Vector3) -> Array: return [hip, spine, dir.normalized(), draw, much, l1, l2, r1, r2]
static var READY := P(-0.05, Vector3(0, 1, 0.08), Vector3(0.1, -0.35, 1), 0.0, 0.85, Vector3(0.14, -1, 0.38), Vector3(0, -1, -0.22), Vector3(-0.18, -1, -0.24), Vector3(0, -1, -0.32))
static var DRAW := P(-0.10, Vector3(0, 1, -0.03), Vector3(0, 0, 1), 1.0, 1.0, Vector3(0.16, -0.9, 0.52), Vector3(0, -1, -0.16), Vector3(-0.22, -0.92, -0.30), Vector3(0, -0.92, -0.48))
static var LOOSE := P(-0.10, Vector3(0, 1, -0.08), Vector3(0, 0.05, 1), 0.0, 1.0, Vector3(0.16, -0.9, 0.52), Vector3(0, -1, -0.16), Vector3(-0.22, -0.92, -0.30), Vector3(0, -0.92, -0.48))
static var COIL := P(-0.26, Vector3(0, 1, 0.4), Vector3(0.3, -0.5, 1), 0.0, 0.5, Vector3(0.25, -0.65, 0.75), Vector3(0, -1, -0.5), Vector3(-0.25, -0.65, 0.5), Vector3(0, -0.75, -0.8))
static var FLOAT := P(0.0, Vector3(0, 1, 0.15), Vector3(0, -0.55, 1), 0.0, 1.0, Vector3(0.14, -0.35, 0.85), Vector3(0, -0.95, -0.55), Vector3(-0.14, -0.85, 0.30), Vector3(0, -0.6, -0.85))
static var AIR := P(0.0, Vector3(0, 1, 0.10), Vector3(0, -0.75, 0.8), 1.0, 1.0, Vector3(0.14, -0.35, 0.85), Vector3(0, -0.95, -0.55), Vector3(-0.14, -0.90, 0.10), Vector3(0, -0.55, -0.9))
static var AIRSHOT := P(0.0, Vector3(0, 1, 0.05), Vector3(0, -0.75, 0.8), 0.0, 1.0, Vector3(0.14, -0.45, 0.80), Vector3(0, -0.95, -0.55), Vector3(-0.14, -0.95, -0.05), Vector3(0, -0.6, -0.85))
static var LOW := P(-0.34, Vector3(0, 1, 0.32), Vector3(0.9, -0.35, 0.5), 0.0, 0.75, Vector3(0.3, -0.5, 0.85), Vector3(0, -1, -0.4), Vector3(-0.3, -0.75, -0.2), Vector3(0, -0.45, -0.95))
static var STAND := P(0.0, Vector3(0, 1, 0.0), Vector3(0.3, -1, 0.5), 0.0, 0.0, Vector3(0.12, -1, 0.05), Vector3(0, -1, -0.03), Vector3(-0.12, -1, -0.02), Vector3(0, -1, -0.06))
static func mix(a: Array, b: Array, k: float) -> Array: return range(a.size()).map(func(i): return lerp(a[i], b[i], k))
func act(at: Vector3, face: float, pitch: float, t: float, keys: Array, _two := true) -> void: # keys: [[time, pose], ...]
	var q: Array = keys[-1][1]
	if t <= keys[0][0]: q = keys[0][1]
	else: for i in range(1, keys.size()): if t < keys[i][0]: q = mix(keys[i - 1][1], keys[i][1], smoothstep(0.0, 1.0, (t - keys[i - 1][0]) / (keys[i][0] - keys[i - 1][0]))); break
	stand(at, face, pitch, q[0]); Pose.base(d.anim, "Idle", 0.0); d._legs(q[5], q[6], q[7], q[8]); d._aim("Spine", "Neck", q[1]); var way: Vector3 = q[2]
	if aim != Vector3.ZERO and q[3] > 0.0: way = d.model.global_basis.orthonormalized().inverse() * (aim - d.global_position - Vector3.UP * 1.2).normalized() # while the string is drawn the arrow points at its mark
	d.archer.force(d.model.global_basis.orthonormalized() * way.normalized(), q[3], q[4]); d.archer.drop = 0.10 if d.cam_free else 0.0
var aim := Vector3.ZERO; var darts := {}
func dart(n: String, t: float, t0: float, t1: float, b: Vector3) -> void: # an arrow that leaves the bow at t0 and arrives at b at t1
	if t < t0: return
	if not darts.has(n): d.archer.loosed(); var a0: Vector3 = d.archer.tip(); var a := Arrow.make(raid, a0, (b - a0).normalized(), 1.8); a.set_physics_process(false); darts[n] = [a, a0]; raid.sound("bowshot"); raid.star(a0, 0.9 if not d.cam_free else 0.25, a.tone)
	var z: Array = darts[n]; if not is_instance_valid(z[0]): return
	var u := (t - t0) / (t1 - t0); if u >= 1.0: z[0].queue_free(); return
	z[0].dir = (b - (z[1] as Vector3)).normalized(); z[0].global_position = (z[1] as Vector3).lerp(b, u); z[0].face(); z[0].tail(minf(u * b.distance_to(z[1]) * 0.8, 2.6))
func stand(at: Vector3, face: float, pitch: float, hip := 0.0) -> void: # the body turns round its middle
	if d.cam_free: pitch = 0.0; face = d.yaw + PI + clampf(angle_difference(d.yaw + PI, face), -0.6, 0.6) if absf(angle_difference(d.yaw + PI, face)) < 1.2 else d.yaw + PI
	d.global_position = at; var r := Basis(Vector3.UP, face) * Basis(Vector3.RIGHT, pitch); d.model.transform = Transform3D(r, Vector3.UP * (0.72 + hip) - r * (Vector3.UP * 0.72))
func whirl(at: Vector3, face: float, u: float, turns := 2.0) -> void: # turns > 2.5: takes a new arrow and draws; else the bow sinks, the move is over
	act(at, face, 0.0, u, [[0.0, READY], [0.35, READY], [1.0, DRAW]] if turns > 2.5 else [[0.0, LOOSE], [0.3, READY], [1.0, STAND]])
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
func _pierce() -> void: # a full, slow draw; the camera flies beside the arrow
	var b := _free_way(o, v, 3.0 if not d.cam_free else 2.2); var chest := o + Vector3.UP * minf(f.k.tall * 0.55, 1.35); aim = chest; var fly_ := clampf(p.distance_to(o) / 26.0, 0.10, 0.34); var t0 := 0.62; var t1 := t0 + fly_
	await shot(t1 + 1.25, func(t: float):
		act(p, yaw, 0.0, t, [[0.0, READY], [0.12, READY], [0.42, DRAW], [t0 - 0.01, DRAW], [t0, LOOSE], [t1 + 0.7, LOOSE], [t1 + 1.1, READY]])
		if _once("w", t > 0.05): raid.sound("bowdraw")
		if _once("s", t > 0.44): slow(0.42, 0.30)
		dart("a", t, t0, t1, chest)
		if t < t1: f_stagger(o, t * 0.35)
		elif t < t1 + 0.55: fly(o, b, 0.55, (t - t1) / 0.55, 1.0, 0.0)
		else: settle(b, v, t - t1 - 0.55, "land")
		if _once("b", t >= t1): blow(chest); raid.burst(chest, 16, 0.4, 0.4, 5.0, Color(1, 0.95, 0.85, 0.5))
		if _once("z", t > t1 + 1.15): burn()
		var go := smoothstep(t0 - 0.02, t1 + 0.04, t); var eye := (p + v * 1.55 + side * 0.95 + Vector3.UP * 1.42).lerp(o + side * 3.0 - v * 1.6 + Vector3.UP * 0.95, go); var look := (p + Vector3.UP * 1.36).lerp(o.lerp(b, smoothstep(t1, t1 + 0.6, t) * 0.7) + Vector3.UP * lerpf(1.0, 0.55, smoothstep(t1, t1 + 0.6, t)), go)
		cam(eye, look if not d.cam_free else (o.lerp(b, smoothstep(t1, t1 + 0.6, t)) + Vector3.UP * lerpf(1.1, 0.5, smoothstep(t1, t1 + 0.6, t))), 46.0))
	await _over(p)
func f_stagger(at: Vector3, t: float) -> void: if f_ok(): f.model.global_transform = Transform3D(Basis(Vector3.UP, yaw + PI), at); Pose.base(f.anim, "Hit", minf(0.1 + t, 0.45))
func _over(at: Vector3) -> void: # staff turns once, the camera goes home
	did.erase("home"); await shot(0.46, func(t: float): whirl(at, yaw, t / 0.42); home(t, 0.46))
func _three() -> void: # three quick arrows: the first two drive it back, the third lifts it off its feet
	var o1 := _ground(_free_way(o, v, 0.35)); var o2 := _ground(_free_way(o1, v, 0.35)); var b := _free_way(o2, v, 3.4 if not d.cam_free else 2.3); var h := Vector3.UP * minf(f.k.tall * 0.52, 1.3); aim = o + h
	await shot(2.35, func(t: float):
		aim = (o if t < 0.42 else (o1 if t < 0.72 else o2)) + h
		act(p, yaw, 0.0, t, [[0.0, READY], [0.22, DRAW], [0.24, DRAW], [0.245, LOOSE], [0.32, LOOSE], [0.50, DRAW], [0.52, DRAW], [0.525, LOOSE], [0.62, LOOSE], [0.90, DRAW], [1.05, DRAW], [1.055, LOOSE], [1.8, LOOSE], [2.2, READY]])
		for i in 3: if _once("d%d" % i, t > [0.02, 0.33, 0.64][i]): raid.sound("bowdraw")
		dart("a", t, 0.24, 0.36, o + h); dart("b", t, 0.52, 0.64, o1 + h); dart("c", t, 1.05, 1.17, o2 + h)
		if t < 0.36: f_stagger(o, 0.0)
		elif t < 0.64: f_stagger(o.lerp(o1, smoothstep(0.36, 0.5, t)), (t - 0.36))
		elif t < 1.17: f_stagger(o1.lerp(o2, smoothstep(0.64, 0.80, t)), minf((t - 0.64), 0.35))
		elif t < 1.80: fly(o2, b, 0.85, (t - 1.17) / 0.63, 1.0, 0.0)
		else: settle(b, v, t - 1.80, "land")
		for i in 2: if _once("h%d" % i, t > [0.36, 0.64][i]): raid.sound("arrowhit"); raid.impact((o if i == 0 else o1) + h, false, 0); d.shake = 0.12; if i == 0: f.voice("hurt")
		if _once("s", t > 0.86): slow(0.36, 0.28)
		if _once("e", t > 1.17): blow(o2 + h)
		if _once("z", t > 2.28): burn()
		var go := smoothstep(1.10, 1.7, t); cam(p.lerp(o, 0.35) + side * lerpf(2.5, 4.2, go) - v * lerpf(0.6, -0.8, go) + Vector3.UP * 1.0, (p.lerp(o, 0.60) + Vector3.UP * 1.0).lerp(p.lerp(b, 0.62) + Vector3.UP * 0.75, go) if not d.cam_free else (o2.lerp(b, go) + Vector3.UP * lerpf(1.1, 0.5, go)), 52.0))
	await _over(p)
func _sky() -> void: # a somersault backwards; at its top one arrow, straight down
	var back := _free_way(p, -v, 1.5); var b := _ground(o + v * 0.5); var h := Vector3.UP * minf(f.k.tall * 0.6, 1.4); aim = o + h
	await shot(1.95, func(t: float):
		var u := clampf((t - 0.18) / 1.02, 0.0, 1.0); var q := p.lerp(back, smoothstep(0.0, 1.0, u)); q.y += (1.0 - pow(absf(u * 2.0 - 1.0), 2.3)) * 2.35; var pitch: float = Pose.key(t, [[0.22, 0.0], [0.62, -TAU]]) if t < 0.62 else 0.0
		act(q, yaw, pitch, t, [[0.0, READY], [0.16, COIL], [0.28, FLOAT], [0.56, FLOAT], [0.74, AIR], [0.86, AIR], [0.865, AIRSHOT], [1.08, AIRSHOT], [1.20, LOW], [1.55, LOW], [1.85, READY]])
		if _once("v", t > 0.18): raid.sound("vault"); raid.wave_ring(p, 1.6, Color(0.85, 0.95, 0.9, 0.4)); Wind.around(raid, d, 1.2, 0.8, 0.5); raid.dust(p)
		if _once("w", t > 0.50): raid.sound("bowdraw")
		dart("a", t, 0.86, 0.97, o + h)
		if t < 0.97: f_stagger(o, minf(t * 0.4, 0.3))
		elif t < 1.12: var k := (t - 0.97) / 0.15; var z := o.lerp(b, k); z.y += 0.35 * (1.0 - k); body(z, -0.9 * (1.0 - k), k * 0.6)
		else: settle(b, v * 0.4, t - 1.12, "land")
		if _once("s", t > 0.60): slow(0.62, 0.27)
		if _once("b", t > 0.97): blow(o + h)
		if _once("g", t > 1.10): raid.sound("slam"); Blaze.cracks(raid, b, 2.8, 0.2); raid.wave_ring(b, 2.6, Color(1.0, 0.75, 0.35, 0.6)); raid.chunks(b, "stone", 9, 5.0, 0.08); d.shake = 0.45
		if _once("l", t > 1.20): raid.sound("land"); raid.dust(back)
		if _once("z", t > 1.86): burn()
		var up: float = Pose.key(t, [[0.15, 1.0], [0.60, 1.9], [0.95, 1.7], [1.25, 0.8]]); var gap := clampf(p.distance_to(o), 3.0, 8.0); cam(p.lerp(o, 0.40) + side * lerpf(3.2, 4.6, clampf((gap - 3.0) / 5.0, 0.0, 1.0)) - v * 0.6 + Vector3.UP * lerpf(0.55, 1.0, smoothstep(0.2, 0.8, t)), p.lerp(o, 0.45) + Vector3.UP * up, 58.0))
	p = back; await _over(back)
func _bat() -> void: # a beast springs once more and is struck out of the air
	var a := o; var back := _free_way(o, v, 1.5); var meet := _ground(p + v * 2.3); var out := v.rotated(Vector3.UP, 0.5 * signf(side.dot(v.cross(Vector3.UP)))); var b := _free_way(meet, out, 3.4 if not d.cam_free else 2.4); var fl := f.lift
	await shot(1.86, func(t: float):
		aim = meet + Vector3.UP * 1.25; act(p, yaw, 0.0, t, [[0.0, READY], [0.12, READY], [0.40, DRAW], [0.63, DRAW], [0.635, LOOSE], [1.20, LOOSE], [1.5, READY]]); dart("a", t, 0.635, 0.70, meet + Vector3.UP * 1.15)
		if t < 0.70:
			var q := a.lerp(back, smoothstep(0.0, 0.30, t)); var clip := 0.10 + t; var tip := 0.0
			if t < 0.30: q.y += fl * (1.0 - t / 0.3) + 0.25 * sin(t / 0.30 * PI)
			else: var u := (t - 0.36) / 0.34; clip = lerpf(0.42, 0.68, clampf(u, 0.0, 1.0)); u = clampf(u, 0.0, 1.0); q = back.lerp(meet, u); q.y += 0.62 * smoothstep(0.0, 0.8, u); tip = lerpf(0.0, -0.35, u)
			if f_ok(): f.model.global_transform = Transform3D(Basis(Vector3.UP, yaw + PI) * Basis(Vector3.RIGHT, tip), q); Pose.base(f.anim, "Pounce", clip * f.anim.get_animation("Pounce").length / 1.33); if f.gaze: f.gaze.goal = p + Vector3.UP * 0.9; f.gaze.snarl = 2.0
		elif t < 1.36: var u := (t - 0.70) / 0.66; fly(meet, b, 0.55, u, 1.0, 0.62)
		else: settle(b, out, t - 1.36, "land")
		if _once("h", t > 0.32): f.voice("attack")
		if _once("w", t > 0.10): raid.sound("bowdraw")
		if _once("s", t > 0.52): slow(0.36, 0.27)
		if _once("b", t > 0.70): blow(meet + Vector3.UP * 1.05)
		if _once("z", t > 1.72): burn()
		var go := smoothstep(0.74, 1.3, t); cam(p.lerp(meet, 0.6) + side * lerpf(3.7, 4.1, go) - v * lerpf(0.4, 1.0, go) + Vector3.UP * lerpf(0.6, 0.95, go), (p.lerp(back, 0.42) + Vector3.UP * 0.9).lerp(p.lerp(b, 0.42) + Vector3.UP * 0.55, go) if not d.cam_free else (meet.lerp(b, go) + Vector3.UP * lerpf(1.35, 0.45, go)), 52.0))
	await _over(p)
# ---- the big ones
func _troll() -> void: # it sinks to its knee; the archer runs, flies up before its face and shoots
	var tall: float = f.k.tall; var open := _free_way(o, -v, 4.8); p = open; var top := tall * 0.72; aim = Vector3.ZERO
	var s1 := _clear_side(o - v * 2.0, 4.6); raid.sound("rumble"); f.voice("hurt"); raid.film.dusk(0.45, 0.3)
	await shot(1.0, func(t: float): # 1. the club sinks, the ground shakes; the bow is drawn
		Pose.base(f.anim, "Yield", f.anim.get_animation("Yield").length * smoothstep(0.0, 0.95, t)); f.model.global_transform = Transform3D(Basis(Vector3.UP, yaw + PI), o); whirl(p, yaw, t / 0.75, 3.0)
		if _once("k", t > 0.55): raid.sound("land"); raid.sound("boom"); d.shake = 0.35; raid.dust(o - v * 0.4); raid.chunks(o - v * 0.6, "stone", 6, 3.0, 0.1)
		cam(p - v * 1.9 + s1 * 0.95 + Vector3.UP * 0.75, p.lerp(o, 0.55) + Vector3.UP * lerpf(1.7, 1.35, t), 48.0, 0.3))
	var jump := _ground(o - v * 2.7); var mid := o + Vector3.UP * (top + 0.75); raid.sound("breath")
	await shot(0.42, func(t: float): # 2. three quick steps
		d.archer.rest(); stand(p.lerp(jump, t / 0.42), yaw, 0.12); Pose.base(d.anim, "Run", fmod(t * 1.7, 0.66)); if _once("st%d" % int(t / 0.14), true): raid.sound("step"); raid.burst(d.global_position + Vector3.UP * 0.1, 6, 0.4, 0.4, 1.6, Color(0.5, 0.44, 0.34, 0.5))
		cam(p.lerp(jump, t / 0.42) + s1 * 2.3 - v * 0.6 + Vector3.UP * 0.5, p.lerp(jump, t / 0.42) + v * 0.9 + Vector3.UP * 1.0, 56.0, 0.0))
	raid.sound("vault"); raid.wave_ring(jump, 2.0, Color(0.85, 0.95, 0.9, 0.5)); raid.chunks(jump, "earth", 6, 3.0, 0.05); Wind.around(raid, d, 1.3, 0.9, 0.6)
	await shot(1.02, func(t: float): # 3. up against the sky, one turn, the string drawn
		var u := minf(t / 0.86, 1.0); var q := jump.lerp(o - v * 1.15, smoothstep(0.0, 1.0, u)); q.y = lerpf(jump.y, o.y + top - 0.35, smoothstep(0.0, 1.0, u)) + sin(u * PI) * 1.7; act(q, yaw, Pose.key(t, [[0.04, 0.0], [0.50, TAU]]) if t < 0.5 else 0.0, t, [[0.0, COIL], [0.12, FLOAT], [0.46, FLOAT], [0.62, AIR], [0.79, AIR], [0.795, AIRSHOT]]); aim = mid - v * 0.45 - Vector3.UP * 0.5; dart("a", t, 0.795, 0.86, aim)
		if _once("s", t > 0.44): slow(0.60, 0.27); raid.sound("bowdraw")
		if _once("b", t > 0.86): blow(mid - v * 0.45 - Vector3.UP * 0.5, true); raid.sound("slam"); raid.sound("thunder"); raid.pillar(o, Color(1.0, 0.8, 0.4), 1.0, 9.0, 0.9)
		cam(o - v * 3.2 + s1 * 4.0 + Vector3.UP * 0.5, q.lerp(o + Vector3.UP * top * 0.7, 0.46), 62.0, 0.0))
	var hero := _ground(o - v * 3.1); var ay := o.y + top + 0.5; var fell := _free_way(o, v, 1.2); var lens := _clear_side(hero - v * 1.5, 2.0)
	await shot(1.5, func(t: float): # 4. Dhira lands in front and does not look back; behind, the giant goes down
		var u := smoothstep(0.0, 0.42, t); var q := (o - v * 2.0).lerp(hero, u); q.y = lerpf(ay, hero.y, u * u) + sin(u * PI) * 0.5; act(q, yaw + lerpf(0.0, PI, smoothstep(0.05, 0.42, t)), 0.0, t, [[0.0, AIRSHOT], [0.2, FLOAT], [0.42, LOW], [0.95, LOW], [1.45, READY]])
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
	await shot(1.10, func(t: float): # 2. it storms on; over its horns, slow motion, the arrow in its back
		var q := o.lerp(hit, minf(t / 0.98, 1.06)); q.y = Ridge.height(q.x, q.z); f.model.global_transform = Transform3D(Basis(Vector3.UP, yaw + PI) * Basis(Vector3.RIGHT, 0.32), q); Pose.base(f.anim, "Run", fmod(t * 1.9, fl))
		var j: float = Pose.key(t, [[0.42, 0.0], [0.80, 2.45], [0.98, 1.95]]); act(p + v * 0.5 * smoothstep(0.42, 0.98, t) + Vector3.UP * j, yaw + PI * smoothstep(0.60, 0.88, t), Pose.key(t, [[0.42, 0.0], [0.80, TAU]]) if t < 0.80 else 0.0, t, [[0.0, READY], [0.42, COIL], [0.52, FLOAT], [0.64, FLOAT], [0.80, AIR], [0.91, AIR], [0.915, AIRSHOT]]); aim = q + Vector3.UP * 1.7; dart("a", t, 0.915, 0.98, hit + Vector3.UP * 1.7)
		if _once("b%d" % int(t / 0.16), true): raid.sound("step"); d.shake = maxf(d.shake, 0.16); raid.burst(q + Vector3.UP * 0.1, 10, 0.6, 0.6, 2.4, Color(0.42, 0.36, 0.26, 0.5))
		if _once("v", t > 0.42): raid.sound("vault"); raid.wave_ring(p, 1.8, Color(0.85, 0.95, 0.9, 0.5)); Wind.around(raid, d, 1.2, 0.8, 0.5)
		if _once("s", t > 0.62): slow(0.62, 0.27); raid.sound("bowdraw")
		if _once("bb", t > 0.98): blow(hit + Vector3.UP * 1.9, true); raid.sound("slam"); raid.pillar(hit, Color(1.0, 0.8, 0.4), 0.9, 8.0, 0.8)
		cam(p + s1 * 4.5 + v * 1.0 + Vector3.UP * 0.7, p + v * lerpf(2.4, 0.3, smoothstep(0.1, 0.75, t)) + Vector3.UP * lerpf(1.1, 1.75, smoothstep(0.4, 0.8, t)), 56.0, 0.0))
	var land := _ground(p + v * 1.5); var top := d.global_position; var lens := _clear_side(land + v * 1.5, 2.0)
	await shot(1.5, func(t: float): # 3. face down, ploughing the earth; Dhira lands with the back to it
		var u := smoothstep(0.0, 0.40, t); var q := top.lerp(land, u); q.y = lerpf(top.y, land.y, u * u); act(q, yaw + PI - PI * smoothstep(0.05, 0.40, t), 0.0, t, [[0.0, AIRSHOT], [0.2, FLOAT], [0.40, LOW], [0.95, LOW], [1.45, READY]])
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
		act(at, yaw + PI, 0.0, t, [[0.0, READY], [0.45, STAND]], t < 0.12); if _once("t", t > 0.42): raid.wave_ring(at, 2.4, Color(1, 0.85, 0.5, 0.7))
		cam(at - v * lerpf(2.5, 2.1, t / 1.35) + lens * lerpf(1.0, 0.75, t / 1.35) + Vector3.UP * lerpf(0.75, 0.95, t / 1.35), at + v * 1.0 + Vector3.UP * 1.1, 48.0, 0.0))
	d.yaw = atan2(v.x, v.z) + PI if d.fpp else d.yaw; d.model.rotation.y = yaw + PI
