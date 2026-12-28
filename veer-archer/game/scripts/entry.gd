class_name Entry extends Node3D
## The first time somebody appears in a level: a short film shot with its own movement, sound and name. A tap skips it.
const WHO := {"soldier": ["RAIDER", "Foot soldier of the night army"], "hound": ["EMBER HOUND", "It never stops running"], "lizard": ["MARSH LIZARD", "Strikes with a long spear"], "shaman": ["FIRE SHAMAN", "Throws fire from far away"], "troll": ["CAVE TROLL", "Breaker of towers"], "gargoyle": ["STONE GARGOYLE", "A statue, until you come near"], "minotaur": ["HORNED BRUTE", "Nothing stops its charge, but a tree"]}
static var met := {}
var raid; var bars: Array[ColorRect] = []; var card: Control; var who := ""; var hidden := []
func _hide(n: Node3D) -> void: if n and n.visible: n.visible = false; hidden.append(n)
func _back() -> void:
	for n in hidden: if is_instance_valid(n): n.visible = true
	hidden.clear()
func _film(on: bool) -> void:
	raid.cut = on; raid.hud.controls(not on); raid.hud.pad.visible = not on; raid.d.frozen = on; raid.d.cam_free = not on; if raid.d.fpp: raid.d.show_head(on)
	raid.hud.skip = false; Engine.time_scale = 1.0
	if on:
		raid.d.velocity = Vector3.ZERO
		for i in 2: var b := ColorRect.new(); b.color = Color.BLACK; b.set_anchors_preset(Control.PRESET_TOP_WIDE if i == 0 else Control.PRESET_BOTTOM_WIDE); b.offset_top = 0; b.offset_bottom = 0; raid.hud.add_child(b); bars.append(b); create_tween().tween_property(b, "offset_bottom" if i == 0 else "offset_top", 66.0 * (1 if i == 0 else -1), 0.2)
	else:
		for b in bars: b.queue_free()
		bars.clear(); raid.d.cam.fov = 72.0 if raid.d.fpp else 58.0
func _name(head: String, text: String, c: Color) -> void:
	card = VBoxContainer.new(); card.position = Vector2(-500, 500); raid.hud.add_child(card); var a: Label = raid.hud._label(58, Color.WHITE); a.text = head; var r := ColorRect.new(); r.color = c; r.custom_minimum_size = Vector2(420, 4); var b: Label = raid.hud._label(28, c.lightened(0.8)); b.text = text; for l in [a, b]: l.add_theme_constant_override("outline_size", 8); l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	for n in [a, r, b]: card.add_child(n)
	create_tween().tween_property(card, "position:x", 80.0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
func _unname() -> void: if card: card.queue_free(); card = null
func _look(p: Vector3, at: Vector3, fov: float) -> void: var c: Camera3D = raid.d.cam; p.y = maxf(p.y, Ridge.height(p.x, p.z) + 0.3); var s: float = raid.d.shake; raid.d.shake = maxf(s - get_physics_process_delta_time() * 1.2, 0.0); c.global_position = p + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * s * 0.25; c.look_at(at); c.fov = fov
# ---- the demons: every film has a build-up, the arrival, a close look with the name, and a view over Dhira's shoulder that goes over into play
var mid: Vector3 # always to the left on the screen: aiming a little that way puts the demon on the right, next to its name
var o: Vector3; var v: Vector3; var side: Vector3 # where it stands, the way to Dhira, and across
var f: Foe; var gloomy: Tween
func shot(dur: float, step: Callable) -> void: # step(u 0..1, t seconds) runs every physics frame
	var t := 0.0; if is_instance_valid(f): step.call(0.0, 0.0)
	while t < dur and not raid.hud.skip and is_instance_valid(f):
		await get_tree().physics_frame; if get_tree().paused: continue
		t += get_physics_process_delta_time(); step.call(minf(t / dur, 1.0), t)
func sees(eye: Vector3, target: Vector3) -> bool: # nothing solid between the lens and the demon
	for r: AABB in raid.lv.rocks: if absf(r.position.z - eye.z) < 6.0 and (r.grow(0.15).has_point(eye) or r.grow(-0.15).intersects_segment(target, eye)): return false
	return raid.d.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(target, eye, 17)).is_empty()
func view(eye: Vector3, target: Vector3, fov: float) -> void: # like _look, but comes nearer when something is in the way
	eye.y = maxf(eye.y, Ridge.height(eye.x, eye.z) + 0.3); var e := eye
	for i in 7: e = eye.lerp(target, i * 0.1); e.y = maxf(e.y, Ridge.height(e.x, e.z) + 0.3); if sees(e, target): break
	_look(e, target, fov + (eye.distance_to(e)) * 6.0)
func at(front: float, across: float, up: float) -> Vector3: var p := o + v * front + side * across; p.y = maxf(Ridge.height(p.x, p.z), o.y - 0.5) + up; return p
func ground(p: Vector3) -> Vector3: p.y = Ridge.height(p.x, p.z); return p
func dusk(k: float, s: float) -> void:
	if gloomy: gloomy.kill()
	gloomy = create_tween(); gloomy.tween_method(raid.lv.set_gloom, raid.lv.gloom, k, s)
func clear(p: Vector3) -> void: for l in get_tree().get_nodes_in_group("loot_pot"): if l.global_position.distance_to(p) < 2.6 or l.global_position.distance_to(o) < 1.6: _hide(l)
func put(p: Vector3, face: Vector3, pitch := 0.0) -> void: f.model.global_position = p; var y := atan2(face.x, face.z); f.model.global_basis = Basis(Vector3.UP, y) * Basis(Vector3.RIGHT, pitch)
func title(c := Color(1.0, 0.35, 0.18)) -> void: if card == null: _name(WHO[f.kind][0], WHO[f.kind][1], c); raid.sound("arrive")
func slow(s: float, k: float) -> void: Engine.time_scale = k; get_tree().create_timer(s, true, false, true).timeout.connect(func(): Engine.time_scale = 1.0)
func foe(who_: Foe) -> void:
	f = who_; met[f.kind] = true; who = f.kind; _film(true); f.state = "film"; f.velocity = Vector3.ZERO; raid.d.play("Idle")
	f.global_position = Ridge.on_way(f.global_position) + Vector3.UP * 0.05; o = f.global_position; v = raid.d.global_position - o; v.y = 0; v = v.normalized(); side = v.cross(Vector3.UP)
	mid = side; var bad := [0, 0]
	for i in 2: for q in [[3.9, 2.3, 0.5], [3.3, 0.5, 0.45], [2.0, 0.8, 0.6], [5.0, 1.2, 0.8], [4.3, 1.8, 0.5]]: side = mid * (1.0 - 2.0 * i); if not sees(at(q[0], q[1], q[2]), o + Vector3.UP * 0.9): bad[i] += 1
	side = mid if bad[0] <= bad[1] else -mid # the side with an open view
	for k in ["pot", "coin", "lotus"]: for l in get_tree().get_nodes_in_group("loot_" + k): if l.global_position.distance_to(o) < 9.0: _hide(l)
	for q in raid.foes:
		if q == f: continue
		_hide(q); if q.state == "enter": q.state = "film" # waits its turn
	_hide(raid.d.model); f.model.visible = false; clear(at(3.2, 0.5, 0.5)); raid.d.model.rotation.y = atan2(-v.x, -v.z)
	match f.kind:
		"hound": await _hound()
		"soldier": await _soldier()
		"lizard": await _lizard()
		"shaman": await _shaman()
		"gargoyle": await _gargoyle()
		"minotaur": await _minotaur()
		_: await _troll()
	Engine.time_scale = 1.0; if not is_instance_valid(f): _back(); _unname(); dusk(0.0, 0.5); _film(false); return
	_unname(); f.model.visible = true; f.model.position = Vector3.UP * f.lift; f.model.scale = Vector3.ONE; f.model.rotation = Vector3(0, atan2(v.x, v.z), 0); f.whole(); if f.gaze: f.gaze.snarl = 0.4
	f.play("Guard" if f.kind == "soldier" else "Idle"); raid.d.model.visible = true; raid.d.yaw = atan2(v.x, v.z); dusk(0.0, 0.9) # over the shoulder: how far away it stands, then the player takes over without a cut
	var last: Transform3D = raid.d.cam_home(); var near := last; near.origin = last.origin.lerp(raid.d.global_position + Vector3.UP * 1.35, 0.42); await shot(0.75, func(u: float, _t: float): raid.d.cam.global_transform = near.interpolate_with(last, smoothstep(0.0, 1.0, u)); raid.d.cam.fov = 58.0)
	raid.d.cam.global_transform = last; _back(); f.state = "chase"; f.t = 0.0; f.wait = 0.9; _film(false)
func _hound() -> void:
	var g := f.gaze; var dir := v; f.embers(false); dusk(0.8, 0.45); raid.sound("rumble"); Blaze.cracks(raid, o, 3.4, 1.15); var did := {}
	await shot(1.25, func(u: float, t: float): # 1. the road splits
		raid.d.shake = maxf(raid.d.shake, u * 0.22); view(at(3.3 - u * 0.7, 0.5, 0.42), o + Vector3.UP * lerpf(0.05, 0.35, u), 46.0)
		for k in [0.35, 0.65, 0.9]: if t > k and not did.has(k): did[k] = true; raid.chunks(o, "earth", 4, 1.6 + k * 1.6, 0.05); raid.burst(o + Vector3.UP * 0.1, 16, 0.9, 0.06, 2.2, Color(1.0, 0.55, 0.15), 2.0, true)
		if t > 0.7 and not did.has("g"): did["g"] = true; raid.sound("hound_show"))
	if raid.hud.skip: f.embers(true); return
	Blaze.column(raid, o, 1.5, 4.2); raid.sound("boom"); raid.sound("fwoosh"); raid.chunks(o, "stone", 12, 7.0, 0.11); raid.chunks(o, "earth", 10, 5.5, 0.07); raid.d.shake = 0.5; f.model.visible = true; f.embers(true); var land := ground(o + v * 1.9); g.w = 0.85; g.snarl = 1.0; did.clear(); clear(at(3.6, 2.6, 0.5))
	await shot(0.78, func(u: float, t: float): # 2. it tears itself out of the fire, over the stones, straight at us
		var p := (o - v * 0.7 - Vector3.UP * 1.0).lerp(land, u); p.y = lerpf(o.y - 1.0, land.y, smoothstep(0.0, 0.45, u)) + sin(clampf(u, 0.0, 1.0) * PI) * 0.75; put(p, dir, lerpf(-0.75, 0.42, smoothstep(0.05, 0.95, u))); Pose.base(f.anim, "Pounce", lerpf(0.46, 0.74, u)); g.goal = p + v * 4.0 + Vector3.UP * lerpf(1.6, 0.2, u)
		if t > 0.22 and not did.has("s"): did["s"] = true; slow(0.45, 0.35)
		view(at(3.9, 2.3, 0.45), p.lerp(land, 0.25) + Vector3.UP * 0.75, 50.0))
	raid.sound("land"); raid.sound("hound_attack"); raid.d.shake = 0.38; raid.burst(land + Vector3.UP * 0.1, 22, 0.8, 0.6, 3.6, Color(0.50, 0.42, 0.34, 0.6)); raid.chunks(land, "earth", 6, 3.4, 0.05); var stop := ground(land + v * 0.9); did.clear()
	await shot(0.5, func(u: float, t: float): # weight: the legs give, it slides and claws the road
		var k := 1.0 - pow(1.0 - u, 2.2); var p := land.lerp(stop, k); put(p, dir.rotated(Vector3.UP, sin(u * PI) * 0.35)); Pose.base(f.anim, "Pounce", lerpf(0.76, 0.98, k)); g.goal = p + v * 4.0 + Vector3.UP * 0.5
		for q in [0.05, 0.13, 0.22]: if t > q and not did.has(q): did[q] = true; raid.burst(p - v * 0.1 + Vector3.UP * 0.08, 10, 0.7, 0.45, 1.8, Color(0.50, 0.42, 0.34, 0.5)); raid.sparks(p + v * 0.35 + Vector3.UP * 0.08, Color(1.0, 0.6, 0.2))
		view(at(3.9 + u * 0.35, 2.3 - u * 0.5, 0.45), p + Vector3.UP * 0.6, 48.0))
	title(); did.clear(); var eye := stop + v * 0.75
	await shot(1.45, func(u: float, t: float): # 3. eye to eye: low, stalking, fire between the teeth
		var p := stop + v * u * 0.18; put(p, dir); Pose.base(f.anim, "Pounce", 0.24 + 0.035 * sin(t * 5.0)); var c := eye + v * (1.35 - u * 0.25) + side * 0.75; c.y = Ridge.height(c.x, c.z) + 0.52; g.goal = c + Vector3.UP * 0.12; g.snarl = 1.0 + 1.3 * smoothstep(0.35, 0.5, u) * (1.0 - smoothstep(0.75, 0.9, u))
		if t > 0.55 and not did.has("b"): did["b"] = true; raid.sound("hound_bark"); raid.d.shake = 0.14; var m := Node3D.new(); f.sk.add_child(m); m.global_position = f.sk.global_transform * f.sk.get_bone_global_pose(f.sk.find_bone("Jaw")).origin + (c - eye).normalized() * 0.20 - Vector3.UP * 0.05; var q := Blaze.fire(m, 14, 0.20, 0.35, 0.8, 0.05, true); q.direction = (c - eye).normalized() - Vector3.UP * 0.25; q.gravity = Vector3.UP * 0.6; get_tree().create_timer(1.0).timeout.connect(m.queue_free)
		view(c, eye + mid * 0.42 + Vector3.UP * 0.44, 44.0))
	raid.sound("hound_bark"); raid.sound("swing")
	await shot(0.34, func(u: float, _t: float): # 4. it springs at the camera
		var p := stop + v * (0.18 + u * 1.75) - Vector3.UP * 0.05 * u; put(p, dir, 0.18); Pose.base(f.anim, "Pounce", lerpf(0.40, 0.58, u)); g.snarl = 2.4; var c := stop + v * 3.3 + side * 0.35; c.y = Ridge.height(c.x, c.z) + 1.05; g.goal = c; view(c, p + v * 0.6 + Vector3.UP * lerpf(0.62, 0.95, u), 50.0))
func _soldier() -> void:
	var did := {}; dusk(0.45, 0.4); var side_man: Foe = null
	for q in raid.foes: if q != f and q.kind == "soldier" and side_man == null: side_man = q
	if side_man: side_man.state = "film"; side_man.visible = true; hidden.erase(side_man); side_man.global_position = ground(o - side * 1.7 - v * 1.3); side_man.model.visible = false; side_man.model.rotation = Vector3(0, atan2(v.x, v.z), 0)
	f.model.visible = true
	await shot(1.0, func(_u: float, t: float): # 1. two shadows, two heavy landings
		var k := clampf((t + 0.12) / 0.42, 0.0, 1.0); put(o - v * 2.4 * (1.0 - k) + Vector3.UP * 6.0 * (1.0 - k * k), v); Pose.base(f.anim, "Run" if k < 1.0 else "KnockBack", 0.2 if k < 1.0 else 0.0)
		if k >= 1.0 and not did.has("a"): did["a"] = true; raid.sound("land"); raid.sound("soldier_attack"); raid.d.shake = 0.3; raid.dust(o); raid.chunks(o, "earth", 7, 3.6, 0.06); f.play("Guard", 1.0)
		if did.has("a"): f.anim.play("Guard", 0.35); f.anim.speed_scale = 1.0
		if side_man:
			var k2 := clampf((t - 0.34) / 0.42, 0.0, 1.0); side_man.model.visible = k2 > 0.0; side_man.model.position = -Vector3(v.x, 0, v.z) * 2.4 * (1.0 - k2) + Vector3.UP * 6.0 * (1.0 - k2 * k2); if k2 < 1.0: Pose.base(side_man.anim, "Run", 0.2)
			elif not did.has("b"): did["b"] = true; raid.sound("land"); raid.d.shake = 0.22; raid.dust(side_man.global_position); Pose.base(side_man.anim, "KnockBack", 0.0); side_man.anim.play("Guard", 0.35)
		view(at(4.2, 1.1, 0.4), o + Vector3.UP * lerpf(2.0, 1.0, smoothstep(0.1, 0.6, t)), 52.0))
	title(); f.play("Cheer", 1.3); raid.sound("soldier_show"); did.clear()
	await shot(1.35, func(u: float, t: float): # 2. the leader: club up, a war cry, then the club points at Dhira
		if t > 0.75 and not did.has("s"): did["s"] = true; f.anim.play("Strike", 0.15); f.anim.seek(0.25, true); f.anim.speed_scale = 1.5; raid.sound("swing")
		view(at(2.35 - u * 0.3, 0.75, 1.25), o + mid * 0.40 + Vector3.UP * 1.45, 46.0))
	if side_man: side_man.state = "chase"; side_man.wait = 1.4
func _lizard() -> void:
	var did := {}; dusk(0.75, 0.4); raid.sound("rumble")
	await shot(0.8, func(u: float, t: float): # 1. something moves under the grass
		raid.d.shake = maxf(raid.d.shake, u * 0.16)
		for k in [0.1, 0.35, 0.6]: if t > k and not did.has(k): did[k] = true; var p := ground(o - v * (1.6 - k * 2.4)); raid.chunks(p, "earth", 5, 2.2, 0.07); raid.burst(p + Vector3.UP * 0.1, 10, 0.7, 0.5, 1.6, Color(0.36, 0.30, 0.22, 0.6))
		view(at(3.6, 1.0, 0.5), ground(o - v * (1.6 - u * 1.6)) + Vector3.UP * 0.3, 48.0))
	raid.chunks(o, "earth", 18, 6.5, 0.09); raid.dust(o); raid.sound("land"); raid.sound("lizard_show"); raid.d.shake = 0.35; f.model.visible = true; f.anim.play("Strike", 0.0); f.anim.speed_scale = 0.8
	await shot(0.65, func(u: float, _t: float): # 2. up out of the mud with a half turn, spear first
		var k := 1.0 - pow(1.0 - u, 2.6); put(o + Vector3.UP * (-2.3 * (1.0 - k) + sin(k * PI) * 0.35), v.rotated(Vector3.UP, (1.0 - k) * 2.6)); view(at(3.7, 1.0, 0.55), o + Vector3.UP * lerpf(0.5, 1.25, k), 48.0))
	raid.sound("land"); raid.d.shake = 0.2; put(o, v); title(Color(0.45, 0.95, 0.35)); f.anim.play("Strike", 0.12); f.anim.seek(0.1, true); f.anim.speed_scale = 1.0; did.clear()
	await shot(1.3, func(u: float, t: float): # 3. the spear stops just before the lens
		if t > 0.42 and not did.has("s"): did["s"] = true; raid.sound("swing"); raid.sound("lizard_attack")
		view(at(2.0 - u * 0.2, 2.1, 1.45), o + mid * 0.25 + v * 0.35 + Vector3.UP * 1.45, 46.0))
func _shaman() -> void:
	var did := {}; dusk(0.85, 0.4); raid.sound("fwoosh"); var fires := []
	for i in 5: var n := Node3D.new(); raid.add_child(n); n.global_position = o; Blaze.fire(n, 12, 0.42, 0.55, 1.3, 0.06); fires.append(n)
	Blaze.cracks(raid, o, 2.6, 0.9)
	await shot(0.95, func(u: float, t: float): # 1. five flames circle and close in
		for i in 5: var a := i * TAU / 5.0 + t * (3.0 + u * 7.0); fires[i].global_position = o + (v * cos(a) + side * sin(a)) * lerpf(1.7, 0.15, u * u) + Vector3.UP * (0.15 + u * 0.7)
		view(at(3.7 - u * 0.4, 0.9, 0.7), o + Vector3.UP * 0.7, 46.0))
	for n in fires: n.queue_free()
	if raid.hud.skip: return
	Blaze.column(raid, o, 1.3, 3.6); raid.sound("boom"); raid.d.shake = 0.3; f.model.visible = true; f.form(0.8); put(o, v); f.play("Idle")
	await shot(0.75, func(u: float, _t: float): view(at(3.3 - u * 0.2, 0.9, 0.75), o + Vector3.UP * 0.85, 46.0)) # 2. the fire takes a shape
	title(); f.anim.play("Strike", 0.15); f.anim.speed_scale = 1.0; raid.sound("shaman_show")
	await shot(1.35, func(u: float, t: float): # 3. the staff wakes up
		if t > 0.5 and not did.has("s"): did["s"] = true; raid.sound("fwoosh"); var p := at(0.95, 0.15, 1.35); raid.flash_light(p, Color(1.0, 0.5, 0.15), 6.0, 0.9); raid.burst(p, 30, 0.8, 0.10, 3.0, Color(1.0, 0.6, 0.2), 1.0, true); var n := Node3D.new(); raid.add_child(n); n.global_position = p; Blaze.fire(n, 16, 0.36, 0.5, 1.1, 0.08, true); get_tree().create_timer(1.2).timeout.connect(n.queue_free)
		view(at(2.3 - u * 0.2, 0.75, 1.0), o + mid * 0.38 + Vector3.UP * 1.12, 46.0))
func _troll() -> void:
	var did := {}; dusk(0.6, 0.6)
	await shot(1.35, func(_u: float, t: float): # 1. steps we cannot see: stones hop on the road
		for k in [0.15, 0.6, 1.05]: if t > k and not did.has(k): did[k] = true; raid.sound("slam"); raid.d.shake = 0.25 + k * 0.25; raid.chunks(at(2.2, 0.0, 0.0), "stone", 5, 2.0 + k, 0.06); raid.burst(at(2.0, 0.0, 0.1), 12, 0.8, 0.5, 1.4, Color(0.55, 0.47, 0.37, 0.5))
		view(at(5.0, 0.9, 0.45), at(1.5, 0.0, 0.5), 50.0))
	if raid.hud.skip: return
	f.model.visible = true; did.clear(); raid.sound("swing")
	await shot(1.25, func(_u: float, t: float): # 2. it drops in and the club breaks the road
		var k := clampf(t / 0.5, 0.0, 1.0); put(o - v * 2.6 * (1.0 - k) + Vector3.UP * 7.5 * (1.0 - k * k), v); if k < 1.0: Pose.base(f.anim, "Strike", lerpf(0.45, 0.62, k))
		elif not did.has("a"): did["a"] = true; f.anim.play("Strike", 0.0); f.anim.seek(0.92, true); f.anim.speed_scale = 0.75; raid.sound("slam"); raid.sound("boom"); raid.sound("blast"); raid.d.shake = 1.0; raid.dust(o + v); raid.dust(o); raid.wave_ring(o, 7.0, Color(1.0, 0.7, 0.45, 0.6)); raid.chunks(o + v * 1.3, "stone", 22, 8.5, 0.17); Blaze.cracks(raid, o + v * 1.2, 5.5, 0.12); slow(0.4, 0.35)
		view(at(6.6, 1.5, 0.55), o + Vector3.UP * lerpf(5.2, 1.5, smoothstep(0.05, 0.55, t)), 58.0))
	title(); raid.sound("troll_show"); f.anim.play("Idle", 0.3); f.anim.speed_scale = 1.6
	await shot(1.35, func(u: float, t: float): # 3. face to face, at the height of its eyes
		raid.d.shake = maxf(raid.d.shake, 0.16 * (1.0 - u)); f.model.rotation.y = atan2(v.x, v.z) + sin(t * 16.0) * 0.045 * (1.0 - u); f.model.rotation.x = -0.10 * sin(minf(u * 1.4, 1.0) * PI); view(at(4.3 - u * 0.5, 1.2, 2.15), o + mid * 0.75 + v * 0.5 + Vector3.UP * 1.95, 47.0))
	f.model.rotation.x = 0.0; f.anim.play("Strike", 0.2); f.anim.seek(0.2, true); f.anim.speed_scale = 1.2; did.clear()
	await shot(1.0, func(_u: float, t: float): # 4. one blow for us
		if t > 0.56 and not did.has("s"): did["s"] = true; raid.sound("slam"); raid.d.shake = 0.7; raid.chunks(at(2.2, 0, 0.1), "stone", 12, 6.0, 0.13); raid.dust(at(2.2, 0, 0))
		view(at(5.4, -1.4, 0.7), o + v * 0.8 + Vector3.UP * 1.6, 54.0))
func _glow(e: float) -> void: for q in f.skin: (q.get_surface_override_material(0) as BaseMaterial3D).emission_energy_multiplier = e
func _gargoyle() -> void:
	var did := {}; dusk(0.8, 0.5); f.model.visible = true; put(o, v); _glow(0.0); raid.sound("rumble")
	await shot(1.35, func(u: float, t: float): # 1. an old statue in the grass; light creeps through its cracks
		Pose.base(f.anim, "Idle", 0.0); _glow(5.0 * smoothstep(0.35, 1.0, u)); f.model.rotation.z = sin(t * 50.0) * 0.012 * u; raid.d.shake = maxf(raid.d.shake, u * 0.10)
		for k in [0.55, 0.85, 1.15]: if t > k and not did.has(k): did[k] = true; raid.chunks(o + Vector3.UP * 1.2, "stone", 3, 1.2, 0.05); raid.burst(o + Vector3.UP * 1.1, 12, 0.9, 0.35, 0.8, Color(0.62, 0.64, 0.60, 0.5), -2.0)
		view(at(3.4 - u * 0.7, 0.9, 0.6), o + Vector3.UP * 0.9, 45.0))
	raid.chunks(o + Vector3.UP * 0.8, "stone", 18, 6.5, 0.11); raid.dust(o); raid.dust(o); raid.sound("gargoyle_show"); raid.sound("blast"); raid.d.shake = 0.4; raid.flash_light(o + Vector3.UP, Color(0.35, 1.0, 0.8), 6.0, 0.7); raid.wave_ring(o, 3.5, Color(0.35, 1.0, 0.8, 0.7)); did.clear(); _glow(3.5)
	await shot(0.85, func(u: float, t: float): # 2. the stone bursts, the wings open, it rises
		var k := 1.0 - pow(1.0 - u, 2.0); put(o + Vector3.UP * 2.1 * k, v, -0.25 * sin(u * PI)); Pose.base(f.anim, "Fly", fmod(t * 1.9, 1.3))
		for q in [0.05, 0.5]: if t > q and not did.has(q): did[q] = true; raid.sound("wings"); Wind.leaves(raid, o, 22, 1.6)
		view(at(4.6, 1.5, 0.5), o + Vector3.UP * lerpf(1.0, 2.6, k), 54.0))
	title(Color(0.35, 1.0, 0.8)); did.clear()
	await shot(1.35, func(u: float, t: float): # 3. it hangs in the air and looks at us
		put(o + v * 0.4 * u + Vector3.UP * (2.1 - u * 0.6 + sin(t * 4.6) * 0.10), v); Pose.base(f.anim, "Fly", fmod(t * 1.25, 1.3)); if t > 0.75 and not did.has("w"): did["w"] = true; raid.sound("wings"); raid.sound("gargoyle_attack")
		view(at(4.1 - u * 0.4, 1.1, 1.3), o + mid * 0.45 + v * 0.3 + Vector3.UP * (3.75 - u * 0.75), 52.0))
	raid.sound("swing")
	await shot(0.38, func(u: float, _t: float): put(o + v * (0.4 + u * 2.0) + Vector3.UP * (1.5 - u * 0.4), v, 0.35 * u); Pose.base(f.anim, "Pounce", lerpf(0.55, 0.8, u)); view(at(4.0, 0.35, 1.5), o + v * (0.8 + u) + Vector3.UP * 1.7, 52.0)) # 4. and dives
	f.lift = 1.4; _glow(2.4)
func _minotaur() -> void:
	var did := {}; dusk(0.9, 0.5); var eyes := []; for s in [-0.10, 0.10]: var e := MeshInstance3D.new(); var m := SphereMesh.new(); m.radius = 0.045; m.height = 0.09; m.material = Raid.light_mat(Color(1.0, 0.55, 0.12)); e.mesh = m; raid.add_child(e); eyes.append([e, s])
	await shot(1.5, func(u: float, t: float): # 1. steps in the dark, two burning eyes, leaves fall
		for q in eyes: q[0].global_position = o - v * (7.0 - u * 2.0) + side * (q[1] + sin(t * 3.0) * 0.12) + Vector3.UP * (1.75 + absf(sin(t * 5.0)) * 0.07)
		for k in [0.1, 0.55, 0.95, 1.3]: if t > k and not did.has(k): did[k] = true; raid.sound("slam" if k > 0.5 else "rumble"); raid.d.shake = 0.12 + k * 0.22; Wind.leaves(raid, o - v * 3.0 + Vector3.UP * 2.0, 20, 2.4); raid.chunks(at(1.6, 0.0, 0.0), "earth", 3, 1.2 + k, 0.045)
		view(at(3.6, 0.5, 0.75), o - v * 5.0 + Vector3.UP * 1.5, 40.0))
	for q in eyes: q[0].queue_free()
	if raid.hud.skip: return
	f.model.visible = true; did.clear(); raid.sound("minotaur_attack"); raid.sound("blast")
	await shot(0.8, func(u: float, t: float): # 2. it breaks out of the leaves, head down
		put(o - v * 7.5 * (1.0 - u), v, 0.22); Pose.base(f.anim, "Run", fmod(t * 1.7, 0.96)); raid.d.shake = maxf(raid.d.shake, 0.12)
		for k in [0.0, 0.2, 0.4, 0.6]: if t > k and not did.has(k): did[k] = true; var p: Vector3 = f.model.global_position; raid.burst(p + Vector3.UP * 0.2, 14, 0.8, 0.7, 2.6, Color(0.42, 0.36, 0.26, 0.55)); Wind.leaves(raid, p, 16, 1.6)
		view(at(4.4, 1.9, 0.5), o - v * 3.2 * (1.0 - u) + Vector3.UP * 1.2, 52.0))
	raid.sound("land"); raid.d.shake = 0.5; raid.dust(o); raid.dust(o + v); raid.chunks(o + v * 0.8, "earth", 14, 5.0, 0.07); put(o, v); title(Color(1.0, 0.55, 0.18)); raid.sound("minotaur_show"); did.clear()
	await shot(1.5, func(u: float, _t: float): # 3. the axe goes up, a long bellow
		Pose.base(f.anim, "Strike", lerpf(0.0, 0.62, smoothstep(0.1, 0.8, u))); f.model.rotation.x = -0.10 * sin(minf(u * 1.3, 1.0) * PI); raid.d.shake = maxf(raid.d.shake, 0.10); view(at(3.3 - u * 0.4, 0.95, 1.25), o + mid * 0.55 + Vector3.UP * 1.75, 46.0))
	f.model.rotation.x = 0.0; did.clear()
	await shot(0.8, func(u: float, t: float): # 4. and the ground splits
		Pose.base(f.anim, "Strike", minf(0.62 + t * 1.5, 1.15)); if t > 0.2 and not did.has("s"): did["s"] = true; raid.sound("slam"); raid.sound("boom"); raid.d.shake = 0.8; Blaze.cracks(raid, o + v * 1.5, 4.0, 0.12); raid.chunks(o + v * 1.6, "stone", 14, 6.0, 0.12); raid.dust(o + v * 1.6)
		view(at(4.9, -1.2, 0.7), o + v * 0.7 + Vector3.UP * 1.3, 52.0))
func jungle() -> void: # level 2: a last look at the saved tower, then along the trail into the green; then Dhira
	var d: Dhira = raid.d; who = "jungle"; f = null; _film(true); _hide(d.model); create_tween().tween_property(raid.hud.fade, "color:a", 0.0, 0.9); var t: Vector3 = raid.lv.tower; var way := PackedVector2Array(); for k in 40: way.append(Vector2(Ridge.walk_x(-84.0 - k * 1.25), -84.0 - k * 1.25)) # from the tower down the slope
	var on := func(i: float) -> Vector3: var q := way[int(i)].lerp(way[mini(int(i) + 1, way.size() - 1)], i - floorf(i)); return Vector3(q.x, Ridge.height(q.x, q.y), q.y)
	var n: Vector3 = on.call(8.0) - t; n.y = 0; n = n.normalized(); var x := n.cross(Vector3.UP); var s := 0.0; Wind.leaves(raid, t + n * 4.0 + Vector3.UP * 3.0, 24, 2.4)
	while s < 1.9 and not raid.hud.skip:
		await get_tree().physics_frame; if get_tree().paused: continue
		s += get_physics_process_delta_time(); var u := s / 1.9; _look(t + n * lerpf(9.0, 11.0, u) + x * lerpf(-3.0, 2.0, u) + Vector3.UP * lerpf(1.0, 1.8, u), t + Vector3.UP * lerpf(3.2, 4.4, u), 58.0)
	_name("THE DEEP JUNGLE", "Level 2", Color(0.55, 1.0, 0.4)); s = 0.0; var at := Vector3.ZERO; var to := Vector3.ZERO; Wind.leaves(raid, on.call(16.0) + Vector3.UP * 3.0, 24, 2.6)
	while s < 3.4 and not raid.hud.skip:
		await get_tree().physics_frame; if get_tree().paused: continue
		s += get_physics_process_delta_time(); var u := smoothstep(-0.15, 1.1, s / 3.4); var i := lerpf(6.0, 27.0, u); var p: Vector3 = on.call(i) + Vector3.UP * lerpf(1.5, 2.9, u); var l: Vector3 = on.call(minf(i + 7.0, 38.0)) + Vector3.UP * lerpf(1.9, 3.4, u)
		at = p if at == Vector3.ZERO else at.lerp(p, 0.2); to = l if to == Vector3.ZERO else to.lerp(l, 0.12); _look(at, to, 60.0)
	_unname(); _back(); _film(false); await dhira()
func dhira() -> void: # out of the tree tops: a somersault, a low landing, then the bow is drawn and an arrow flies
	var d: Dhira = raid.d; if not d.bow_on: Bag.use(Bag.hands.bow); d.equip()
	_film(true); d.set_physics_process(false); var to := d.global_position; var fwd := Vector3(sin(d.yaw + PI), 0, cos(d.yaw + PI)); var side := fwd.cross(Vector3.UP); var from := to - fwd * 5.5 + Vector3.UP * 5.2; var ry := atan2(fwd.x, fwd.z); var t := 0.0; var did := {}; who = "dhira"
	for p in get_tree().get_nodes_in_group("loot_pot"): if p.global_position.distance_to(to) < 6.0: _hide(p)
	_hide(d.model); while raid.hud.fade.visible and raid.hud.fade.color.a > 0.12 and t < 2.0: t += get_physics_process_delta_time(); _look(to + fwd * cos(0.5) * 4.6 + side * sin(-0.5) * 4.6 + Vector3.UP * 0.9, to + Vector3.UP * 2.0, 50.0); await get_tree().physics_frame
	t = 0.0; d.model.visible = true; raid.sound("vault"); Wind.around(raid, d, 1.2, 1.0, 0.7)
	while t < 3.9 and not raid.hud.skip:
		await get_tree().physics_frame; if get_tree().paused: continue
		t += get_physics_process_delta_time()
		if t < 0.95:
			var u := t / 0.95; var p := from.lerp(to, u); p.y = lerpf(from.y, to.y, u * u) + sin(u * PI) * 0.9; d.global_position = p; var turn := smoothstep(0.05, 0.8, u) * TAU; var r := Basis(Vector3.UP, ry) * Basis(Vector3.RIGHT, turn); d.model.transform = Transform3D(r, Vector3.UP * 0.7 - r * (Vector3.UP * 0.7)); d.pose_tuck(sin(clampf(u * 1.15, 0.0, 1.0) * PI))
		elif t < 1.45:
			if not did.has("hit"): did["hit"] = true; d.global_position = to; d.model.transform = Transform3D(Basis(Vector3.UP, ry), Vector3.ZERO); raid.sound("land"); raid.burst(to + Vector3.UP * 0.05, 14, 0.6, 0.45, 3.2, Color(0.62, 0.54, 0.42, 0.45)); raid.wave_ring(to, 3.4, Color(1.0, 0.75, 0.35)); raid.chunks(to + fwd * 0.5, "earth", 9, 4.0); d.shake = 0.35
			d.pose_land(1.0 - smoothstep(1.15, 1.45, t), to + fwd * 0.55)
		elif t < 2.75:
			if not did.has("spin"): did["spin"] = true; d.model.position = Vector3.ZERO; raid.sound("bowdraw"); Wind.around(raid, d, 1.1, 1.1, 0.5); _name("VEER", "Young archer of the forest ashram", Color(1.0, 0.72, 0.28)); raid.sound("arrive"); d.anim.play("Idle", 0.2); d.anim.speed_scale = 1.0; d.archer.want_w = 1.0; d.archer.nocked = true
			var k := t - 1.45; d.archer.goal = (fwd + side * 0.55 + Vector3.UP * lerpf(-0.2, 0.30, smoothstep(0.0, 0.6, k))).normalized(); if not did.has("shot"): d.archer.want_draw = smoothstep(0.25, 0.75, k)
			if k > 0.98 and not did.has("shot"): did["shot"] = true; raid.sound("bowshot"); raid.star(d.archer.tip(), 1.2, Color(1.0, 0.82, 0.45)); Arrow.fly(raid, d.archer.tip(), null, d.archer.goal, 0.0, 2, false); d.archer.loosed(); d.shake = 0.12
		else:
			if not did.has("rest"): did["rest"] = true; d.archer.rest(); d.combo = -1; d.anim.play("Idle", 0.3); d.anim.speed_scale = 1.0
		var u2 := clampf(t / 3.4, 0.0, 1.0); var a := lerpf(-0.55, 0.35, smoothstep(0.0, 1.0, u2)); var gap := lerpf(4.6, 2.5, smoothstep(0.25, 1.0, u2)); _look(to + (fwd * cos(a) + side * sin(a)) * gap + Vector3.UP * lerpf(0.9, 1.15, u2), d.global_position.lerp(to, 0.35) + Vector3.UP * lerpf(1.0, 1.12, u2), 50.0)
	d.global_position = to; d.staff_home(); d.model.transform = Transform3D(Basis(Vector3.UP, ry), Vector3.ZERO); d.combo = -1; d.anim.play("Idle", 0.2); d.anim.speed_scale = 1.0; d.set_physics_process(true); _back(); _unname(); _film(false)
