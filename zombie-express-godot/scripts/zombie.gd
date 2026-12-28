class_name Zombie extends CharacterBody3D
enum S { IDLE, WANDER, SEEK, CHASE, ATTACK, STAGGER, SCREAM, DEAD }
static var all: Array[Zombie] = []
## What they know: each has its own eyes and ears, must notice you before it attacks, forgets you when it loses you,
## and then searches the last place it saw you. Horde members and hunting packs always know the way.
var after_you := false; var hunt := false; var wave := 0; var leader: Zombie; var eyes := randf_range(0.85, 1.2); var ears := randf_range(0.65, 1.3)
var aware := 0.0; var seen_at := Vector3.ZERO; var _lost := 0.0; var _search := 0; var _itv := 0.25; var shout := 0.0
var crawl := false; var headless := false; var _gone: Lost; var holding := false; var _seen := false
var kind := "walker"; var def: Dictionary; var horde := false; var diff := 1.0
var hp := 1.0; var max_hp := 1.0; var state := S.IDLE; var t := 0.0
var rig: ZombieRig; var anim: Anim; var model: Node3D; var meshes: Array = []; var body_h := 1.85; var radius := 0.38
var home := Vector3.ZERO; var seek := Vector3.ZERO; var alerted := false; var target: Node3D; var tp := Vector3.ZERO
var _path := PackedVector3Array(); var _pi := 0; var _think := 0.0; var _cd := 0.0; var _wind := 0.0; var _landed := false; var _flash := 0.0
var _knock := Vector3.ZERO; var _growl := 3.0; var _screamed := false; var _dead_t := 0.0; var _stuck := 0.0; var _last := Vector3.ZERO; var _blew := false; var _still := 0.0; var _shove := 1.5; var _bias := PackedFloat32Array(); var _b0 := 0.0; var _spot := Vector3.ZERO
const HUES := [Vector3(1.07, 1.11, 1.11), Vector3(0.85, 1.05, 1.29), Vector3(1.33, 1.07, 0.89), Vector3(0.96, 1.22, 0.96), Vector3(1.41, 1.41, 1.29), Vector3(0.74, 0.81, 0.89)]
static var _flash_mat: StandardMaterial3D

static func noise(pos: Vector3, r: float) -> void:
	for z in all:
		var d: float = z.global_position.distance_to(pos)
		if z.state in [S.IDLE, S.WANDER, S.SEEK] and not z.alerted and d < r * z.ears: z.aware = maxf(z.aware, 0.35 * (1 - d / (r * z.ears)) + 0.2); z.investigate(pos, 1.0 + d * 0.15)
func investigate(pos: Vector3, off: float) -> void: seek = pos + Vector3(randf_range(-off, off), 0, randf_range(-off, off)); _search = 2; _go(S.SEEK, 14.0); _repath(seek)

func setup(k: String, pos: Vector3, difficulty: float, is_horde: bool) -> void:
	kind = k; def = Defs.Z[k]; diff = difficulty; horde = is_horde; position = pos; home = pos

func _ready() -> void:
	all.append(self)
	for i in 5: _bias.append(randf() * 14.0)
	_b0 = _bias[0]
	max_hp = def.hp * (0.8 + 0.2 * diff) * (0.8 if Run.has("swarm") else 1.0) * (1.25 if Run.has("armored") and kind == "walker" else 1.0) * (1.0 + 0.08 * maxi(wave - 1, 0) if not big else 1.0); hp = max_hp; radius = def.r; body_h = def.h * randf_range(0.95, 1.05)
	collision_layer = 0; collision_mask = G.OBSTACLE | G.TRAIN; motion_mode = MOTION_MODE_FLOATING
	var c := CollisionShape3D.new(); var cs := CapsuleShape3D.new(); cs.radius = radius; cs.height = 1.5; c.shape = cs; c.position.y = 1.15; add_child(c)
	var n: String = "Zombie" + def.models.pick_random()
	model = Models.scene("res://characters/%s/%s.fbx" % [n, n], n).instantiate(); add_child(model)
	meshes = model.find_children("*", "MeshInstance3D", true, false)
	var hue: Vector3 = HUES[randi() % HUES.size()]      # clothes and skin vary, so a crowd is not a row of twins
	for m in meshes:
		m.layers |= Station.CAST; m.material_override = Models.tinted(m.mesh.surface_get_material(0), hue) if m.mesh.get_surface_count() == 1 else null
	var a: AABB = Models.bounds(model); model.scale = Vector3.ONE * body_h / maxf(a.size.y, 0.1)
	anim = Anim.new(model); anim.loop("Idle", 1.0, 0.0); anim.seek_random()
	rig = ZombieRig.new(); rig.root = self; rig.hunch = randf_range(0.22, 0.5) if kind != "runner" else 0.42; model.find_children("*", "Skeleton3D", true, false)[0].add_child(rig)
	if big: _club()
	if kind in ["spitter", "exploder"]:
		var l := OmniLight3D.new(); l.light_color = Color(0.6, 1, 0.2) if kind == "spitter" else Color(1, 0.45, 0.1); l.light_energy = 0.7; l.omni_range = 3.2; l.position = Vector3(0, 1.3, 0.3); add_child(l)
	if _flash_mat == null: _flash_mat = Mats.card(null, Color(0.5, 0.2, 0.14, 0.5), true, false); _flash_mat.cull_mode = BaseMaterial3D.CULL_BACK
	rotation.y = randf() * TAU; _last = position
func _exit_tree() -> void: all.erase(self)

func _club() -> void:
	var sk: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]; var b := sk.find_bone("mixamorig_RightHand")
	if b < 0: return
	var ba := BoneAttachment3D.new(); ba.bone_name = "mixamorig_RightHand"; sk.add_child(ba)
	var mi := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.075; cm.bottom_radius = 0.035; cm.height = 1.25; cm.radial_segments = 8; cm.material = Mats.ze("WoodDark"); mi.mesh = cm; mi.position = Vector3(0, 0.1, 0.04); mi.rotation.x = PI / 2; ba.add_child(mi)

var big: bool:
	get: return kind == "brute" or kind == "boss"
func wide() -> float: return 1.7 if kind == "boss" else 1.0
## The last one: calls others as it weakens and breaks into a charge when the prey keeps its distance.
var _calls := 0; var _rush := 0.0
func _boss(dt: float) -> void:
	_rush -= dt
	if hp < max_hp * (0.75 - 0.25 * _calls) and _calls < 3 and state != S.ATTACK:
		_calls += 1; _go(S.SCREAM, 1.3); anim.once("Scream", 1.2); Sfx.play("scream", global_position, 1.0, 0.02); G.cam.shake(0.5); G.director.reinforce(global_position); Fx.telegraph(global_position, 7.0, 0.9, Color(1, 0.3, 0.1, 0.7)); G.hud.banner("THE STOKER CALLS THE DEAD", Hud.RED, 2.0)
	if _rush < -9.0 and state == S.CHASE and _reach() > 6.0: _rush = 2.6; Sfx.play("boss", global_position, 1.0); G.hud.toast("THE STOKER IS CHARGING!", Hud.RED)
func alive() -> bool: return state != S.DEAD
func aim_point() -> Vector3: return global_position + Vector3.UP * (0.35 if crawl else body_h * 0.62)
func alert() -> void:
	if not alive(): return
	_notice(G.player.global_position)
	if state != S.ATTACK and state != S.STAGGER: _go(S.CHASE, 0)
func _go(s: int, time: float) -> void: state = s as S; t = time; _landed = false

## Drawn between physics steps, like the survivor, so a crowd moves smoothly at any frame rate.
var _v0 := Transform3D(); var _v1 := Transform3D(); var _mt := Transform3D(); var _mk := false
func _process(_dt: float) -> void:
	if not alive() or model == null: return
	if not _mk: _mk = true; _mt = model.transform; _v0 = global_transform; _v1 = _v0
	if _v1.origin.distance_to(global_position) > 1.2: _v0 = global_transform; _v1 = _v0
	model.transform = global_transform.affine_inverse() * _v0.interpolate_with(_v1, Engine.get_physics_interpolation_fraction()) * _mt
func _physics_process(dt: float) -> void:
	_v0 = _v1; _v1 = global_transform
	if state == S.DEAD: _dying(dt); return
	if not G.playing(): anim.loop("Idle"); return
	t -= dt; _cd -= dt; _think -= dt; shout -= dt
	if _flash > 0:
		_flash -= dt
		if _flash <= 0:
			for m in meshes: m.material_overlay = null
	if kind == "boss": _boss(dt)
	if _think <= 0: _itv = randf_range(0.2, 0.32); _think = _itv; _decide()
	var want := Vector3.ZERO; var sp := 0.0
	match state:
		S.IDLE:
			anim.loop("Idle")
			if t <= 0 and _search > 0: var left := _search - 1; investigate(seek, 5.0); _search = left
			elif t <= 0: _wander()
		S.WANDER, S.SEEK:
			sp = def.wander * (1.6 if state == S.SEEK else 1.0); want = _steer()
			if t <= 0 or want == Vector3.ZERO: _go(S.IDLE, randf_range(1.5, 4.0) if state == S.WANDER else 1.2)
		S.CHASE: sp = def.speed * (0.9 + 0.1 * diff) * lerpf(1.0, G.director.rank, 0.45) * (1.4 if kind == "walker" and (horde or hunt) else 1.0) * (2.7 if _rush > 0 else 1.0) * (0.55 if crawl else 1.0); want = _steer(); _try_attack()
		S.ATTACK:
			_face(tp, dt); _wind -= dt
			if not _landed and _wind <= 0: _landed = true; _land()
			if state == S.ATTACK and t <= 0 and not holding: _go(S.CHASE, 0)
		S.STAGGER, S.SCREAM:
			if t <= 0: _go(S.CHASE, 0)
	if state == S.DEAD: return
	_knock = _knock.move_toward(Vector3.ZERO, 14.0 * dt)
	var push := Vector3.ZERO
	for z in all:
		if z == self or not z.alive(): continue
		var o := G.flat(global_position - z.global_position); var d := o.length(); var r := radius + z.radius + 0.12
		if d < r: push += (o / d if d > 0.01 else Vector3(randf() - 0.5, 0, randf() - 0.5)) * (r - d) * 5.0
	velocity = want * sp + _knock + push.limit_length(2.5); move_and_slide()
	var gy := G.ground_y(get_world_3d(), global_position); global_position.y = lerpf(global_position.y, gy, minf(1, dt * 12))
	if want != Vector3.ZERO: _face(global_position + want, dt); _gait(sp)
	else: rig.stride = 1.0
	_pose(dt)
	if state == S.CHASE and want != Vector3.ZERO:      # wedged on something: look for another way round
		_stuck += dt
		if _stuck > 1.2:
			if _last.distance_to(global_position) < 0.25: _knock += Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)); _path.clear()
			_stuck = 0; _last = global_position
	if G.flat_dist(global_position, _spot) > 1.0 or state == S.ATTACK: _spot = global_position; _still = 0
	else: _still += dt
	if horde and _still > 7.0 and G.player.global_position.distance_to(global_position) > 12.0: _still = 0; global_position = G.station.reachable(G.director.far(global_position, 18)); _path.clear()
	_growl -= dt
	if _growl <= 0: _growl = randf_range(5, 13); Sfx.any("brute" if big else "growl" if state == S.CHASE else "moan", 3 if big else 8 if state == S.CHASE else 4, global_position, 0.9 if big else 0.5, 0.1)

## Clip and stride chosen together, so the feet grip the ground at every speed.
func _gait(v: float) -> void:
	var c := ["Run", STEP_RUN] if v > 2.6 else ["Walk2", STEP_W2] if v > 1.25 else ["Walk", STEP_W1]; var need: float = v / (c[1] * body_h / 1.85); var rate := clampf(pow(need, 0.62), 0.8, 1.75); anim.loop(c[0], rate, 0.25); rig.stride = clampf(need / rate, 0.8, 1.7)
const STEP_RUN := 2.73; const STEP_W2 := 0.62; const STEP_W1 := 0.42
func _pose(_dt: float) -> void:
	var far := G.cam.camera.global_position.distance_to(global_position) > 46.0; rig.active = not far or crawl
	if far: return
	rig.feet = not crawl and global_position.distance_squared_to(G.player.global_position) < 320.0; rig.plant = rig.feet and velocity.length() > 0.5; rig.move_dir = G.flat(velocity).normalized() if velocity.length() > 0.3 else Vector3.ZERO
	var hunting := state in [S.CHASE, S.ATTACK] and target != null; rig.look = tp + Vector3.UP * 1.4 if hunting else Vector3.INF
	rig.reach = (0.75 if state != S.IDLE else 0.3) if crawl else 0.0 if big or not hunting else (1.0 if _reach() < 5.0 else 0.55) if kind != "runner" else (1.0 if _reach() < 4.0 else 0.0)
	rig.grab = 1.0 if holding else clampf(1.0 - absf(_wind) / 0.32, 0, 1) if state == S.ATTACK and not big and not kind in ["spitter", "exploder"] else 0.0
	rig.lean = Vector2(0.28 if kind == "runner" and velocity.length() > 2 else 0.0, 0)
func _face(p: Vector3, dt: float) -> void:
	var d := G.flat(p - global_position)
	if d.length() > 0.05: rotation.y = rotate_toward(rotation.y, atan2(d.x, d.z), 8.0 * dt)
func _repath(p: Vector3) -> void:
	_path = NavigationServer3D.map_get_path(get_world_3d().navigation_map, global_position, p, true); _pi = 1
func _steer() -> Vector3:
	while _pi < _path.size():
		var d := G.flat(_path[_pi] - global_position)
		if d.length() > 0.35: return d.normalized()
		_pi += 1
	return Vector3.ZERO
func _wander() -> void:
	_go(S.WANDER, 8.0)
	if is_instance_valid(leader) and leader.alive(): _repath(leader.global_position + Vector3(randf_range(-3, 3), 0, randf_range(-3, 3)))
	else: _repath(home + Vector3(randf_range(-7, 7), 0, randf_range(-7, 7)))
## Found the player: remember where, and the rest of the pack is told.
func _notice(p: Vector3) -> void:
	seen_at = p; _lost = 0
	if alerted: return
	alerted = true; aware = 1.0; _search = 0
	if horde or hunt: return
	shout = 0.9
	for z in all:
		if not z.alerted and not z.horde and z.alive() and (z.leader == self or z == leader or (leader != null and z.leader == leader) or z.global_position.distance_to(global_position) < 6.0): z.aware = maxf(z.aware, 0.7); if z.state in [S.IDLE, S.WANDER, S.SEEK]: z.investigate(p, 1.0)
func _forget() -> void:
	alerted = false; aware = 0.5; target = null; investigate(seen_at, 0.5); G.hud.lost_()

func _decide() -> void:
	if is_instance_valid(Bomb.live) and not big and not holding and state in [S.IDLE, S.WANDER, S.SEEK, S.CHASE] and G.flat_dist(Bomb.live.global_position, global_position) < Bomb.LURE:      # the beeping is all they can think of
		target = null; state = S.CHASE; if G.flat_dist(Bomb.live.global_position, global_position) < 1.3: _path.clear()
		else: _repath(Bomb.live.global_position)
		return
	var p := G.player; var ok := p.alive() and not p.hidden_; var pd := G.flat_dist(p.global_position, global_position) if ok else 999.0
	target = null
	if horde:
		if big or kind == "exploder" or G.train.cars[0].hp > G.train.cars[0].max_hp * 0.4 * G.director.rank: _bias[0] = _b0
		else: _bias[0] = _b0 + 11.0      # a nearly dead engine ends the run, so the crowd drifts to the other cars
		var car := G.train.closest_car(global_position, _bias); var cp := car.closest(global_position) if car else Vector3.ZERO; var cd := G.flat_dist(cp, global_position) if car else 999.0
		if ok and (after_you or pd < 7.0 or pd < cd * 0.6): target = p; tp = p.global_position
		elif car: target = car; tp = cp
		var b := _in_the_way()
		if b and pd > 2.6: target = b; tp = b.closest(global_position)
	elif ok:
		_seen = _sees(p, pd)
		if hunt or _seen and alerted: _notice(p.global_position)
		elif _seen:
			aware += _itv / lerpf(0.22, 1.5, clampf(pd / _view(), 0, 1)) / (1.7 if p.sneak else 1.0)
			if aware >= 1.0: _notice(p.global_position)
			elif aware > 0.45 and state in [S.IDLE, S.WANDER]: investigate(p.global_position, 0.5)
		elif not alerted: aware = maxf(0, aware - _itv * 0.16)
		else:
			_lost += _itv
			if _lost < 1.0: seen_at = p.global_position      # it can guess the first few steps
			elif _lost > 9.0 or G.flat_dist(seen_at, global_position) < 1.2: _forget()
		if alerted: target = p; tp = p.global_position if _lost < 1.0 else seen_at
	if target and state in [S.IDLE, S.WANDER, S.SEEK]:
		if kind == "screamer" and not _screamed and target is Player: _scream(); return
		_go(S.CHASE, 0); Sfx.any("brute" if big else "growl", 3 if big else 8, global_position, 0.7, 0.12)
	if state == S.CHASE:
		if target == null: _go(S.IDLE, 2.0); return
		var dest := tp
		if kind == "spitter":
			var away := G.flat(global_position - tp); var d := away.length()
			if d < 6.0: dest = tp + away.normalized() * 8.5
			elif d < def.range * 0.9: dest = global_position
		_repath(dest)
		if target is Player and (_path.size() < 2) and pd > 0.5 and kind != "spitter": _path = PackedVector3Array([global_position, dest]); _pi = 1

## The barricade between this one and where it is going, if any.
func _in_the_way() -> Barricade:
	for b in Barricade.all:
		if not b.up(): continue
		var to := G.flat(b.closest(global_position) - global_position)
		if to.length() < 1.6 and (to.length() < 0.7 or to.normalized().dot(global_basis.z) > 0.2): return b
	return null
func _view() -> float: return (10.5 if G.station.night else 14.0) * (0.7 if Run.has("fog") else 1.0) * eyes * (0.55 if G.player.sneak else 1.15 if G.player.loud > 0 else 1.0)
func _sees(p: Player, d: float) -> bool:
	if d > _view() * (1.25 if alerted else 1.0): return false
	if d < (1.2 if p.sneak else 2.2): return true
	if not alerted and G.flat(p.global_position - global_position).normalized().dot(global_basis.z) < 0.34: return false      # about 140 degrees in front
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.5, p.global_position + Vector3.UP * 1.3, G.OBSTACLE | G.TRAIN)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()
func _reach() -> float:
	if target == null: return 999.0
	return G.flat_dist(target.global_position if target is Player else target.closest(global_position), global_position)

func _try_attack() -> void:
	if target == null or _cd > 0: return
	var d := _reach(); var rng: float = def.range + (0.0 if target is Player else 0.35)
	if kind == "spitter":
		if d < rng and (not target is Player or (d > 2.5 and _sees(target, d * 0.6))): _begin(1.0)
	elif d <= rng: _begin(1.0 if big else 0.75 if kind == "exploder" else 0.5)
func _begin(wind: float) -> void:
	_go(S.ATTACK, wind + 0.45); _cd = def.cd / lerpf(1, 1.25, clampf(diff - 1, 0, 1)); _wind = wind
	match kind:
		"brute", "boss": anim.once("Attack", 1.15); Fx.telegraph(global_position + global_basis.z * 1.6, 1.5 * wide(), wind, Color(1, 0.15, 0.08, 0.8)); Sfx.any("brute", 3, global_position, 1.0)
		"exploder": anim.once("Scream", 1.6); Fx.telegraph(global_position, 3.8, wind, Color(1, 0.5, 0.1, 0.8))
		"spitter": anim.once("Scream", 1.6)
		_: anim.loop("Idle", 1.6, 0.12)
## Both hands on you: the player has to shove it off.
func let_go(shoved: bool) -> void:
	holding = false
	if not alive(): return
	_cd = 1.6
	if shoved and not crawl: _go(S.STAGGER, 0.8); anim.once("Hit_reaction", 1.2); _knock += G.flat(global_position - G.player.global_position).normalized() * 8.0
	else: _go(S.CHASE, 0)
func _land() -> void:
	var dmg: float = def.dmg * (0.85 + 0.15 * diff)
	match kind:
		"brute", "boss":
			var c := global_position + global_basis.z * 1.6; Fx.dust_puff(c + Vector3.UP * 0.2, 2.0, 12); Sfx.play("slam", c, 1.0); G.cam.shake(0.5)
			if G.flat_dist(G.player.global_position, c) < 2.4 * wide(): G.player.hurt(dmg, global_basis.z, 9.0)
			var car := G.train.closest_car(c)
			if car and G.flat_dist(car.closest(c), c) < 2.0: car.damage(dmg * 1.4, car.closest(c))
		"exploder": die(Vector3.ZERO, false)
		"spitter":
			if target:
				var to: Vector3 = tp + (target.velocity * 0.6 if target is Player else Vector3.ZERO)
				var a := Acid.new(); a.from = global_position + Vector3.UP * body_h * 0.82 + global_basis.z * 0.4; a.to = to; a.dmg = dmg; G.run.add_child(a); Sfx.play("spit", global_position, 0.9)
		_:
			if target and _reach() <= def.range + 0.6:
				if target is Player:
					if kind == "walker" and not crawl and randf() < 0.3 and target.grabbed(self): holding = true; t = 99.0
					else: target.hurt(dmg * (0.6 if crawl else 1.0), global_basis.z, 2.0)
				else:
					target.damage(dmg * 0.55, tp)
					if target is Barricade: hit(7.0, aim_point(), -global_basis.z, false, 0.2, false)
				Sfx.play("hit", global_position, 0.6)
func _scream() -> void:
	_screamed = true; _go(S.SCREAM, 1.4); anim.once("Scream"); Sfx.play("scream", global_position, 1.0); G.hud.toast("A SCREAMER CALLED THE HORDE!", Hud.RED)
	for z in all:
		if z != self and z.global_position.distance_to(global_position) < 36: z.alert()
	G.director.reinforce(global_position); Fx.telegraph(global_position, 6.0, 0.8, Color(0.6, 0.7, 1, 0.6))

func hit(a: float, point: Vector3, dir: Vector3, crit := false, knock := 0.4, by_player := true, heavy := false) -> void:
	if not alive(): return
	if by_player and G.mission.powers.has("one"): a = maxf(a, hp) if not big else a * 4.0
	hp -= a; _flash = 0.07
	for m in meshes: m.material_overlay = _flash_mat
	Fx.blood(point, dir, 9 if crit else 5)
	if Save.d.set.numbers: G.hud.number(point + Vector3.UP * 0.4, a, crit)
	Sfx.play("crit" if crit else "hit", point, 0.6, 0.15); if randf() < 0.3: Sfx.any("zhit", 3, global_position, 0.5, 0.1)
	if not horde: _notice(G.player.global_position)
	rig.flinch(dir, (5.0 if heavy else 2.6) * (0.35 if big else 1.0))
	if by_player and crit: G.main.hit_stop(0.03)
	_shove = 5.5 if heavy else 2.4 if crit else 1.7
	if big: _shove *= 0.5
	if hp <= 0: headless = crit and by_player and not big; die(dir, true); return
	if heavy and not crawl and kind in ["walker", "screamer"] and hp < max_hp * 0.5 and randf() < 0.5: _cripple()
	_knock += G.flat(dir).normalized() * knock * (0.2 if big else 1.0) * 3.0
	if (heavy or a > max_hp * 0.3) and not big and not crawl and state != S.ATTACK: _go(S.STAGGER, 0.35); anim.once("Hit_reaction", 1.5)
	elif state in [S.IDLE, S.WANDER, S.SEEK]: _go(S.CHASE, 0)

func _limbs() -> Lost:
	if _gone == null: _gone = Lost.new(); rig.get_parent().add_child(_gone)
	return _gone
## Legs gone: it keeps coming on its elbows, slow and easy to miss in the crowd.
func _cripple() -> void:
	if _mk: model.transform = _mt
	crawl = true; holding = false; _limbs().take(["LeftLeg", "RightLeg"].pick_random(), 0.052); _go(S.CHASE, 0); rig.hunch = 1.45; rig.prone = true; model.rotation.x = 1.32; model.position = Vector3(0, 0.24, -0.85); _mt = model.transform; Sfx.any("splat", 3, global_position, 0.7, 0.1); Fx.blood(global_position + Vector3.UP * 0.5, Vector3.UP, 16)
func die(dir: Vector3, reward: bool) -> void:
	if state == S.DEAD: return
	if headless: _limbs().take("Head", 0.055); Fx.blood(global_position + Vector3.UP * body_h * 0.92, Vector3.UP, 18)
	if _mk: model.transform = _mt
	state = S.DEAD; holding = false; all.erase(self); collision_mask = 0; _dead_t = 0
	for m in meshes: m.material_overlay = null
	rig.active = false
	if crawl: anim.ap.pause(); rig.active = true; rig.reach = 0.0; rig.look = Vector3.INF
	else: anim.once(["Die", "Die2"].pick_random(), 1.25, 0.1)
	Sfx.play("boss" if kind == "boss" else ["zdeath", "zdeath2", "zdeath3"].pick_random(), global_position, 0.7, 0.12); Sfx.any("splat", 3, global_position, 0.5, 0.12)
	Fx.blood(global_position + Vector3.UP * body_h * 0.6, dir, 12); Fx.decal(global_position + G.flat(dir) * 0.5, randf_range(1.2, 1.9), Color(0.055, 0.004, 0.003, 0.9))
	if kind == "exploder": _explode()
	if reward: G.mission.kill(self)
func _explode() -> void:
	if _blew: return
	_blew = true; model.visible = false; _dead_t = 5.5; var c := global_position + Vector3.UP
	Fx.explosion(c, 3.2, Color(1, 0.9, 0.5)); Fx.blood(c, Vector3.UP, 30); Sfx.play("explode", c, 1.0); G.cam.shake(0.6)
	var d := G.flat_dist(G.player.global_position, c)
	if d < 3.8: G.player.hurt(def.dmg * (1 - d / 5.5), G.flat(G.player.global_position - c), 8.0)
	for z in all.duplicate():
		var zd: float = G.flat_dist(z.global_position, c)
		if zd < 3.8: z.hit(120.0 * (1 - zd / 6.0), z.aim_point(), z.global_position - c, false, 3.0, false, true)
	var car := G.train.closest_car(c)
	if car and G.flat_dist(car.closest(c), c) < 3.2: car.damage(def.dmg * 1.5, car.closest(c))
func _dying(dt: float) -> void:
	_dead_t += dt
	if _dead_t > 5: position.y -= dt * 0.4
	if _dead_t > 7.5: queue_free()

class Acid extends Node3D:
	var from: Vector3; var to: Vector3; var dmg := 10.0; var k := 0.0; var dur := 0.8; var pool := 0.0; var tick := 0.0; var ball: MeshInstance3D
	func _ready() -> void:
		to.y = 0.05; dur = clampf(from.distance_to(to) / 11.0, 0.45, 1.1); Fx.telegraph(to, 1.6, dur, Color(0.5, 1, 0.2, 0.7))
		ball = MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.17; s.height = 0.34; s.material = Mats.solid(Color(0.45, 0.8, 0.1), 0.2, 0.0, 2.5); ball.mesh = s; add_child(ball); global_position = from
	func _physics_process(dt: float) -> void:
		if pool > 0:
			pool -= dt; tick -= dt
			if tick <= 0:
				tick = 0.5; Fx.flare(to + Vector3.UP * 0.3, Color(0.25, 0.6, 0.08), 1.6)
				if G.playing() and G.flat_dist(G.player.global_position, to) < 1.4: G.player.hurt(dmg * 0.3, Vector3.ZERO, 0)
			if pool <= 0: queue_free()
			return
		k += dt / dur; global_position = from.lerp(to, minf(k, 1)) + Vector3.UP * sin(minf(k, 1) * PI) * 3.0
		if k >= 1:
			ball.visible = false; pool = 3.5; Fx.blood(to + Vector3.UP * 0.3, Vector3.UP, 14, Color(0.2, 0.45, 0.04)); Fx.decal(to, 2.6, Color(0.18, 0.36, 0.03, 0.85)); Sfx.play("splash", to, 0.8)
			if G.flat_dist(G.player.global_position, to) < 1.6: G.player.hurt(dmg, Vector3.ZERO, 0)
			var car := G.train.closest_car(to)
			if car and G.flat_dist(car.closest(to), to) < 1.6: car.damage(dmg, car.closest(to))
