class_name Player extends CharacterBody3D
var hp := 100.0; var max_hp := 100.0; var stamina := 100.0; var hidden_ := false; var aim := Vector3.FORWARD; var ads := false
var anim: Anim; var model: Node3D; var w := 0; var mags := [0, 0, 0]; var reloading := 0.0; var cd := 0.0; var point: Point; var hold := 0.0
var _guns: Array[Node3D] = []; var _bones: Skeleton3D; var grip: GunHold; var _dodge := 0.0; var _ddir := Vector3.ZERO; var _melee := 0.0; var _struck := false; var _since := 9.0; var _fired := 9.0; var _kick := 0.0; var _step := 0.0; var _push := Vector3.ZERO; var _dead := false; var _heal := 0.0; var _started: Point
var bloom := 0.0; var _beat := 0.0
var sneak := false; var loud := 0.0; var held: Zombie; var _ht := 0.0; var _hk := 0.0; var _safe := 4.0; var _slow := 8.0; var _streak: Array[float] = []

## The survivor (also used, in other clothes, for the mechanic).
static func survivor(tint := Vector3.ONE) -> Node3D:
	var m: Node3D = Models.scene("res://characters/Hero/Hero.fbx", "Hero").instantiate()
	if tint != Vector3.ONE:
		for mi in m.find_children("*", "MeshInstance3D", true, false): mi.material_override = Models.tinted(mi.mesh.surface_get_material(0), tint)
	return m

## One of the thirty-one: same body, own clothes colour and height, no pack or gun in hand.
static func person(i: int) -> Node3D:
	var c: Array = [Vector3(1.6, 0.9, 0.6), Vector3(0.6, 0.85, 1.5), Vector3(1.4, 1.35, 1.2), Vector3(0.9, 1.2, 0.7), Vector3(1.5, 0.6, 0.55), Vector3(0.7, 0.7, 0.8), Vector3(1.25, 1.1, 0.6)]; var m := survivor(c[i % c.size()]); m.scale *= 0.9 + 0.14 * fmod(i * 0.618, 1.0); return m
## Weapon in a wrapper whose origin is the grip and whose muzzle points along -Z.
static func gun(id: String, parent: Node3D) -> Node3D:
	var d := Defs.gun(id); var g := Models.tree(d.model, parent, Vector3.ZERO, 0, d.len); g.top_level = true; var im: Node3D = g.get_child(0); var sw := Node3D.new(); g.add_child(sw); im.reparent(sw, false)
	sw.rotation.y = PI / 2; sw.position = Vector3(0, d.grip.y, d.grip.x); return g
## A survivor for story scenes, rifle in hand.
static func actor(parent: Node3D) -> Node3D:
	var m := survivor(); parent.add_child(m); var h := GunHold.new(); m.find_children("*", "Skeleton3D", true, false)[0].add_child(h); h.gun = gun(Save.d.loadout[0], m); h.fore = Defs.gun(Save.d.loadout[0]).fore; h.name = "Hold"; h.root = m; h.crouch = 0.02; m.set_meta("hold", h)
	return m
func _ready() -> void:
	max_hp = Save.max_hp(); hp = max_hp; collision_layer = 0; collision_mask = G.OBSTACLE | G.TRAIN; motion_mode = MOTION_MODE_FLOATING
	var c := CollisionShape3D.new(); var cs := CapsuleShape3D.new(); cs.radius = 0.36; cs.height = 1.5; c.shape = cs; c.position.y = 1.25; add_child(c)
	model = survivor(); add_child(model); anim = Anim.new(model); _bones = model.find_children("*", "Skeleton3D", true, false)[0]; grip = GunHold.new(); grip.root = self; grip.feet = true; grip.plant = true; grip.on_step = _footfall; _mt = model.transform; _v0 = global_transform; _v1 = _v0; _bones.add_child(grip)
	var x := ShaderMaterial.new(); x.shader = preload("res://shaders/xray.gdshader")
	for mi in model.find_children("*", "MeshInstance3D", true, false): mi.material_overlay = x; mi.layers |= Station.CAST
	for i in 3: _guns.append(gun(Save.d.loadout[i], self)); mags[i] = mag(i)
	if Save.d.res.ammo < 120: Save.d.res.ammo = 120
	var l := OmniLight3D.new(); l.light_color = Color(1, 0.86, 0.66); l.omni_range = 7; l.light_energy = 1.4 if G.station.night else 0.35; l.position = Vector3(0, 2.6, 0); add_child(l)
	if G.station.night: var s := SpotLight3D.new(); s.spot_range = 24; s.spot_angle = 24; s.light_energy = 9; s.light_color = Color(1, 0.93, 0.8); s.position = Vector3(0, 1.5, -0.3); s.rotation.x = -0.1; s.shadow_enabled = true; s.name = "Torch"; add_child(s)
	var rg := MeshInstance3D.new(); var rq := PlaneMesh.new(); rq.size = Vector2(1.7, 1.7); rq.material = Mats.card(Fx.dot_tex(1, true), Color(1, 0.8, 0.35, 0.4), true, false); rg.mesh = rq; rg.position.y = 0.05; rg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(rg)
	switch(0)

func def() -> Dictionary: return Defs.gun(Save.d.loadout[w])
func reload_time() -> float: return def().reload * (1 - 0.12 * Save.d.wreload) / Run.k("reload", 0.33)
## The body is simulated 60 times a second but drawn between those steps, so it glides at any frame rate.
var _v0 := Transform3D(); var _v1 := Transform3D(); var _mt := Transform3D()
func shown() -> Transform3D: return _v1 if _v0.origin.distance_to(_v1.origin) > 1.2 or _v1.origin.distance_to(global_position) > 1.2 else _v0.interpolate_with(_v1, Engine.get_physics_interpolation_fraction())
func _process(_dt: float) -> void:
	if _v1.origin.distance_to(global_position) > 1.2: _v0 = global_transform; _v1 = _v0
	if model and not hidden_: model.transform = global_transform.affine_inverse() * shown() * _mt
## A foot came down: that is when it is heard.
func _footfall(at: Vector3) -> void:
	if not G.playing() or hidden_ or _dead or _dodge > 0 or _now - _heard < 0.14: return
	var v := G.flat(velocity).length(); _heard = _now
	if v < 1.0: return
	var hard: bool = global_position.y > 0.18 or G.station.hard(at); var fast := v > 5.8
	Sfx.any("stone" if hard else "soft", 6, at, 0.12 if sneak else 0.25 if v < 3.2 else 0.4 if not fast else 0.65, 0.08, 0)
	if sneak: return
	Zombie.noise(global_position, 9.0 if fast else 3.5)
	if fast: loud = maxf(loud, 0.6); Fx.dust_puff(at, 0.25, 1)
var _now := 0.0; var _heard := 0.0
func mag(i: int) -> int: return roundi(Defs.gun(Save.d.loadout[i]).mag * (1 + 0.2 * Save.d.wmag) * Run.k("mags", 0.3))
func alive() -> bool: return not _dead
func hide_(on: bool) -> void:
	hidden_ = on; visible = not on
	for g in _guns: g.visible = false
	if not on: switch(w)
	if held and is_instance_valid(held): held.let_go(false)
	held = null; sneak = false; point = null; hold = 0; velocity = Vector3.ZERO
func switch(i: int) -> void:
	w = posmod(i, 3); reloading = 0; cd = 0.2
	for k in 3: _guns[k].visible = k == w
	grip.gun = _guns[w]; grip.pistol = w == 2; grip.fore = def().fore
func reload() -> void:
	if reloading > 0 or mags[w] >= mag(w): return
	if not def().get("free", false) and Save.d.res.ammo <= 0: G.hud.toast("NO SPARE AMMO - USE THE PISTOL", Hud.RED, "bullets"); switch(2); return
	reloading = reload_time(); Coach.did("reload"); Sfx.play(def().rel, global_position, 0.7, 0.02, clampf(1.6 / def().reload, 0.7, 1.1) if def().slot != 2 else 1.0)
func medkit() -> void:
	if Save.d.medkits <= 0 or hp >= max_hp - 1 or _heal > 0: return
	Coach.did("medkit"); Save.d.medkits -= 1; _heal = 0.8; var heal := roundi(55 * (1 + 0.2 * Save.sk("medic")) * Run.k("medpack", 0.3)); hp = minf(max_hp, hp + heal); Sfx.play("medkit", global_position, 0.9); G.hud.toast("+%d HEALTH" % heal, Hud.GREEN, "first-aid-kit"); Fx.flare(global_position + Vector3.UP, Color(0.3, 1.2, 0.4), 2.5)

func hurt(a: float, dir: Vector3, knock: float) -> void:
	if _dead or hidden_ or _dodge > 0.1 or not G.playing(): return
	a *= lerpf(1.0, G.director.rank, 0.5) * Save.ease([0.6, 1.0, 1.35]); hp -= a; _since = 0; G.director.hurt(a, a / max_hp); _push += G.flat(dir).normalized() * knock; grip.flinch(dir, 2.0 + a * 0.06); G.hud.hurt = minf(1, G.hud.hurt + a / 30.0); G.cam.shake(0.16 + a * 0.012); Sfx.play("hurt", global_position, 0.8); Fx.blood(global_position + Vector3.UP * 1.2, dir, 5)
	if _started: hold = 0
	if hp <= 0: hp = 0; _dead = true; _drop_gun(); anim.once("Death", 1.3); grip.active = false; G.mission.fail("YOU WERE OVERRUN")

func _physics_process(dt: float) -> void:
	RenderingServer.global_shader_parameter_set("ze_player", global_position if visible else Vector3(0, -100, 0))
	if not G.playing() or hidden_ or _dead: return
	if hp < max_hp * 0.35:
		_beat -= dt
		if _beat <= 0: _beat = lerpf(0.55, 1.0, hp / max_hp / 0.35); Sfx.ui("heart", 0.8)
	_now += dt; _v0 = _v1; _v1 = global_transform; _since += dt; _fired += dt; cd -= dt; _heal -= dt; _kick = move_toward(_kick, 0, dt * 2.5); bloom = move_toward(bloom, 0, dt * 2.2)
	if _since > 6 - Save.sk("medic"): hp = minf(max_hp, hp + (3 + Save.sk("medic")) * dt)
	var mv := Inp.move(); var f := G.cam.flat_forward(); var dir := (f * -mv.y + f.cross(Vector3.UP) * mv.x).limit_length(1)
	if Inp.hit("sneak"): sneak = not sneak; Coach.did("sneak"); Sfx.ui("click", 0.5)
	_tossed -= dt; loud -= dt; _safe -= dt; _slow -= dt
	ads = Inp.ads(); _aim(dir)
	if held: dir = Vector3.ZERO; _struggle(dt)
	if Inp.hit("switch"): switch(w + 1); Coach.did("switch")
	if Inp.hit("bomb"): bomb()
	for i in 3: if Inp.hit("weapon%d" % (i + 1)): switch(i); Coach.did("switch")
	if Inp.hit("reload"): reload()
	if Inp.hit("medkit"): medkit()
	if not held and Inp.hit("dodge") and stamina >= 22 and _dodge <= 0: Coach.did("dodge"); _dodge = 0.5; stamina -= 22; _ddir = dir.normalized() if dir.length() > 0.1 else aim; anim.once("Roll", 2.2); Sfx.play("dodge", global_position, 0.7); Fx.dust_puff(global_position + Vector3.UP * 0.2, 0.6, 5); _melee = 0; reloading = 0
	if not held and Inp.hit("melee") and _melee <= 0 and _dodge <= 0: Coach.did("melee"); _melee = 0.55; _struck = false; Sfx.play("swing", global_position, 0.8)
	var sprint := Inp.sprint() and dir.length() > 0.5 and stamina > 0 and not ads and _fired > 0.25; if sprint: sneak = false
	var sp := 7.2 if sprint else 2.3 if sneak else 2.9 if ads else 5.0; sp *= (1 + 0.05 * Save.sk("swift")) * Run.k("boots", 0.1) * def().get("quick", 1.0)
	stamina = clampf(stamina + (-14.0 * (1 - 0.15 * Save.sk("swift")) if sprint else 18.0) * dt, 0, 100)
	var vel := dir * sp; var face := aim
	if _dodge > 0: _dodge -= dt; vel = _ddir * 11.5 * clampf(_dodge / 0.3, 0.35, 1); face = _ddir
	elif _melee > 0:
		_melee -= dt; vel *= 0.45
		if not _struck and _melee < 0.36: _struck = true; _strike()
	elif sprint: face = dir
	if point and hold > 0: vel = Vector3.ZERO; face = G.flat(point.global_position - global_position)
	_push = _push.move_toward(Vector3.ZERO, 22 * dt); 
	if _dodge > 0: velocity = velocity.lerp(vel, 1 - exp(-20 * dt))
	else: velocity = velocity.move_toward(vel, (34.0 if vel.length() < velocity.length() or vel.dot(velocity) < 0 else 27.0) * dt)      # weight: a short push to get going, a firm brake
	var mine := velocity; velocity += _push; move_and_slide(); velocity = mine.limit_length(maxf(G.flat(get_real_velocity()).length(), 1.0)); velocity.y = 0
	var b: Rect2 = G.station.bounds; global_position.x = clampf(global_position.x, b.position.x, b.end.x); global_position.z = clampf(global_position.z, b.position.y, b.end.y)
	global_position.y = lerpf(global_position.y, G.ground_y(get_world_3d(), global_position), minf(1, dt * 14))
	if face.length() > 0.05:      # turns quickly, but as a body does: up to a top turning speed, easing in at the end
		var a := angle_difference(rotation.y, atan2(face.x, face.z)); var quick := _dodge > 0 or _fired < 0.3 or _melee > 0
		var most := (26.0 if quick else 13.0) * dt; rotation.y += clampf(a * (1 - exp((-24.0 if quick else -13.0) * dt)), -most, most)
	_shoot(dt, sprint); _clips(sprint, dir); _use(dt)
	_v1 = global_transform

func _aim(dir: Vector3) -> void:
	if Inp.mouse_aim:
		var c := G.cam.camera; var m := get_viewport().get_mouse_position(); var o := c.project_ray_origin(m); var n := c.project_ray_normal(m)
		if n.y < -0.01: var h := o + n * ((global_position.y + 1.1 - o.y) / n.y); var d := G.flat(h - global_position); if d.length() > 0.4: aim = d.normalized()
		return
	var s := Inp.aim_stick(); var f := G.cam.flat_forward()
	if s.length() > 0.25: aim = (f * -s.y + f.cross(Vector3.UP) * s.x).normalized(); if Save.d.set.assist: _snap(0.94)
	elif Inp.fire(): _snap(-1.0)
	elif dir.length() > 0.2: aim = dir.normalized()
func _snap(min_dot: float) -> void:      # thumb-stick aim help: lean to the nearest visible target in the cone
	var best := INF; var to := aim
	for z in Zombie.all:
		var d := G.flat(z.global_position - global_position); var l := d.length()
		if l < def().range and d.normalized().dot(aim) > min_dot and l < best and not _wall(global_position, z.global_position): best = l; to = d.normalized()
	aim = to
## Thrown to the cursor, or on a stick to the thick of them.
func bomb() -> void:
	if held or _dodge > 0 or _tossed > 0: return
	if Save.d.bombs <= 0: G.hud.toast("NO PIPE BOMBS LEFT", Hud.RED, "w_PipeBomb"); return
	var at := global_position + aim * 9.0
	if Inp.mouse_aim:
		var m := get_viewport().get_mouse_position(); var o := G.cam.camera.project_ray_origin(m); var n := G.cam.camera.project_ray_normal(m)
		if n.y < -0.01: at = o + n * ((global_position.y - o.y) / n.y)
	else:
		var best := 0
		for z in Zombie.all:
			var d := G.flat_dist(z.global_position, global_position); if d < 4.0 or d > 14.0: continue
			var c := Zombie.all.filter(func(q): return G.flat_dist(q.global_position, z.global_position) < 5.0).size()
			if c > best: best = c; at = z.global_position
	at = global_position + G.flat(at - global_position).limit_length(14.0); var hit_ := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 1.6, at + Vector3.UP * 1.0, G.OBSTACLE | G.TRAIN))
	if hit_: at = hit_.position - G.flat(at - global_position).normalized() * 0.5
	at.y = G.ground_y(get_world_3d(), Vector3(at.x, global_position.y, at.z)); _tossed = 0.6; reloading = 0; Save.d.bombs -= 1; Coach.did("bomb"); aim = G.flat(at - global_position).normalized() if G.flat_dist(at, global_position) > 0.3 else aim
	Bomb.throw(global_position + Vector3.UP * 1.7 + aim * 0.3, at); Sfx.play("swing", global_position, 0.8, 0.05, 0.8)
var _tossed := 0.0
func _wall(a: Vector3, b: Vector3) -> bool: return not get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a + Vector3.UP * 1.35, b + Vector3.UP * 1.35, G.OBSTACLE | G.TRAIN)).is_empty()

func muzzle() -> Vector3: return global_position + Vector3.UP * 1.46 + aim * ((0.46 if w == 2 else 0.2) - def().grip.x + def().len * 0.5) + aim.cross(Vector3.UP) * 0.12
func _shoot(dt: float, sprint: bool) -> void:
	if reloading > 0:
		reloading -= dt
		if reloading <= 0:
			var need: int = mag(w) - mags[w]
			if not def().get("free", false): need = mini(need, Save.d.res.ammo); Save.d.res.ammo -= need
			mags[w] += need
	if _dodge > 0 or _melee > 0 or hold > 0 or _tossed > 0.25: return
	if not (Inp.fire() if def().auto or not Inp.mouse_aim else Inp.hit("fire")): return
	if mags[w] <= 0: if cd <= 0: cd = 0.25; Sfx.play("dry", global_position, 0.6); reload()
	if cd > 0 or reloading > 0 or mags[w] <= 0: return
	var d := def(); mags[w] -= 1; cd = 1.0 / d.rate / (1 + 0.07 * Save.sk("rapid")); _fired = 0; _kick = 1; var steady: float = 1 - 0.2 * Save.d.wrecoil; _hold_gun()
	var mz := muzzle();  Fx.muzzle(mz, aim, 1.5 if d.pellets > 1 else 1.0); Fx.shell(mz - aim * 0.5, -aim.cross(Vector3.UP)); Sfx.play(d.get("snd", d.id) + str(randi() % 3), mz, 0.95, 0.04, d.get("pitch", 1.0)); Coach.did("fire"); if d.recoil > 0.28: Sfx.play("thud", mz, 0.8, 0.05, 0.6)
	Sfx.play("casing", global_position + aim * 0.6, 0.3, 0.2); G.cam.shake(d.recoil * steady * 0.9); Zombie.noise(global_position, d.noise); loud = 1.5; sneak = false
	var spread: float = deg_to_rad(d.spread) * steady * (0.45 if ads else 1.0) * (0.55 + bloom); bloom = minf(1.3, bloom + 0.16)
	for i in d.pellets: _bullet(aim.rotated(Vector3.UP, randf_range(-1, 1) * spread * 0.5), d, mz)
	if mags[w] == 0: reload()
func _bullet(dir: Vector3, d: Dictionary, mz: Vector3) -> void:
	var o := global_position + Vector3.UP * 1.35; var q := PhysicsRayQueryParameters3D.create(o, o + dir * d.range, G.OBSTACLE | G.TRAIN); var h := get_world_3d().direct_space_state.intersect_ray(q)
	var reach: float = o.distance_to(h.position) if h else d.range; var line: Array = []
	for z in Zombie.all:
		var to := G.flat(z.global_position - global_position); var along := to.dot(dir)
		if along >= 0 and along - z.radius <= reach and (to - dir * along).length() < z.radius + 0.16: line.append([along, z])
	line.sort_custom(func(a, b): return a[0] < b[0]); line = line.slice(0, 1 + d.get("pierce", 0)); var n := 0; var end := Vector3.ZERO
	for e in line:
		var z: Zombie = e[1]
		if not is_instance_valid(z) or not z.alive(): continue
		# a head is a narrow target: the shot has to pass dead centre, so short bursts and steady aim find it and spraying does not
		var off := G.flat(z.global_position - global_position); off -= dir * off.dot(dir); var crit: bool = n == 0 and d.pellets == 1 and not z.crawl and off.length() < (0.085 if w == 2 or d.id == "rifle" else 0.06) + (0.05 if ads else 0.0) + 0.018 * Save.sk("deadeye") + 0.03 * Run.n("eagle") and (ads or Inp.mouse_aim or randf() < 0.45)
		var p := z.aim_point() - dir * z.radius * 0.6; if crit: p.y = z.global_position.y + z.body_h * 0.93
		var fall := (1.0 - 0.45 * clampf(e[0] / d.range - 0.35, 0, 1)) * pow(0.8, n); end = p; n += 1
		z.hit(d.dmg * (1 + 0.12 * Save.d.wdmg) * Run.k("dmg", 0.2) * (2.3 if crit else 1.0) * fall * randf_range(0.92, 1.08), p, dir, crit, 0.9 if d.pellets > 1 or d.dmg > 60 else 0.35, true, (d.pellets > 1 and e[0] < 5) or d.dmg > 90)
	if n > 0: Fx.tracer(mz, end); return
	var e: Vector3 = h.position if h else o + dir * d.range + Vector3.DOWN * 1.2; Fx.tracer(mz, e)
	if h:
		if h.collider.has_meta("boom"): Run.blow(h.collider)
		if h.collider.collision_layer == G.TRAIN: Fx.spark(e, h.normal, 5); Sfx.play("ricochet", e, 0.5, 0.15)
		else: Fx.spark(e, h.normal, 2); Fx.chunk(e, h.normal, 4, Color(0.16, 0.14, 0.11)); Fx.dust_puff(e, 0.4, 3); Sfx.play("thud", e, 0.45, 0.2)
func _strike() -> void:
	var n := 0
	for z in Zombie.all.duplicate():      # unnoticed and behind it: one quiet blow is enough
		var v := G.flat(z.global_position - global_position)
		if not z.alerted and not z.horde and not z.big and v.length() < 2.3 and v.normalized().dot(aim) > 0.35 and v.normalized().dot(z.global_basis.z) > 0.1:
			z.hit(9999.0, z.aim_point(), v, false, 1.0); G.hud.toast("SILENT TAKEDOWN", Hud.GREEN, "bowie-knife"); Feats.add("quiet"); Save.xp(8); G.cam.shake(0.12); return
	Zombie.noise(global_position, 6.0)
	for z in Zombie.all.duplicate():
		var to := G.flat(z.global_position - global_position)
		if to.length() < 2.3 + z.radius and to.normalized().dot(aim) > 0.35: z.hit(38.0 * (1 + 0.4 * Save.sk("bruiser")) * Run.k("fists", 0.6) * (1 + 0.12 * Save.d.wdmg), z.aim_point(), to, randf() < 0.15, 2.4, true, true); n += 1
	if n: G.cam.shake(0.25); G.main.hit_stop(0.04)

## A walker got its hands on you. Strike or roll to shove it off; its neighbours will not wait.
func grabbed(z: Zombie) -> bool:
	if held or _safe > 0 or _dodge > 0 or _dead or hidden_: return false
	held = z; _ht = 2.6; _hk = 0.5; _safe = 7.0; sneak = false; hold = 0; reloading = 0; G.cam.shake(0.3); Sfx.play("growl1", global_position, 1.0, 0.1); return true
func _struggle(dt: float) -> void:
	_ht -= dt; _hk -= dt
	if not is_instance_valid(held) or not held.alive() or not held.holding: held = null; return
	if _hk <= 0: _hk = 0.55; hurt(5.0, Vector3.ZERO, 0)
	var out := Inp.hit("melee") or Inp.hit("dodge")
	if out or _ht <= 0: held.let_go(true); held = null; _safe = 7.0; Sfx.play("swing", global_position, 0.9); G.cam.shake(0.2); anim.once("Idle_Gun_Shoot", 1.0); if out: stamina = maxf(0, stamina - 8)
## Several kills in a breath, or a clean headshot in a crowd, slow the world for a moment (Killing Floor calls it Zed Time).
func scored(head: bool) -> void:
	var now := Time.get_ticks_msec() / 1000.0; _streak.append(now)
	while _streak[0] < now - 0.7: _streak.pop_front()
	if _slow > 0 or not G.director.active or Zombie.all.size() < 4: return
	if _streak.size() >= 4 or (head and randf() < 0.10): _slow = 24.0; _streak.clear(); G.main.hit_stop(1.4, 0.3); Sfx.ui("heart", 0.9); G.hud.slow = 1.0
func _clips(sprint: bool, dir: Vector3) -> void:
	_hold_gun()
	grip.crouch = 0.0; grip.hip_yaw = 0.0; grip.stride = 1.0; grip.lean = Vector2.ZERO; grip.still = false; grip.plant = _dodge <= 0
	if _dodge > 0: return
	if held: grip.still = true; anim.loop("Idle_Gun_Pointing", 1.4, 0.1); grip.crouch = 0.14; grip.lean = Vector2(-0.2 + sin(_ht * 22.0) * 0.06, sin(_ht * 17.0) * 0.12); return
	if hold > 0: grip.still = true; anim.loop("Interact"); grip.crouch = 0.20; grip.lean = Vector2(0.45, 0); return
	var v := G.flat(velocity).length(); var ready: bool = _fired < 1.6 or ads
	if v < 0.6: grip.still = true; _gait = 0; anim.loop("Idle_Gun_Pointing" if ready else "Idle_Gun", 1.0, 0.22); grip.crouch = 0.10 if ready else 0.035; grip.lean = Vector2(0.10 if ready else 0.02, 0); if sneak: grip.crouch = 0.24; grip.lean.x = 0.3
	if v < 0.6: return
	# legs run where the body goes, chest stays on the target: forward run up to 100 degrees off, beyond that backpedal
	var off := angle_difference(rotation.y, atan2(velocity.x, velocity.z)); grip.move_dir = G.flat(velocity).normalized(); var back := absf(off) > (1.9 if _bk else 1.65); _bk = back
	grip.hip_yaw = clampf(angle_difference(PI, off) if back else off, -1.45, 1.45)
	# a real walk below a jog, matched stride for stride; faster means quicker steps first and longer ones second, never the splits
	_gait = 1 if v < (3.1 if _gait == 1 else 2.6) and not back else 2
	var base := STEP_B if back else STEP_W if _gait == 1 else STEP; var need := v / base; var longer := clampf(pow(need, 0.42), 0.6, 1.32 if _gait == 1 else 1.42); var rate := clampf(need / longer, 0.6, 1.9); grip.stride = need / rate
	anim.gait("Run_Back" if back else "Walk" if _gait == 1 else "Run", rate, 0.2)
	grip.crouch = 0.22 if sneak else 0.06 if not sprint else 0.03; var acc := (G.flat(velocity) - _pv) / maxf(get_physics_process_delta_time(), 0.001); _pv = G.flat(velocity); _ac = _ac.lerp(acc, 0.12); var f := global_basis.z; var rt := f.cross(Vector3.UP)
	grip.lean = Vector2(clampf((0.24 if sneak else 0.0) + velocity.dot(f) * (0.034 if sprint else 0.018) + _ac.dot(f) * 0.010, -0.18, 0.42), clampf(velocity.dot(rt) * 0.014 + _ac.dot(rt) * 0.012, -0.22, 0.22))
var _gait := 0; const STEP_W := 1.35; const STEP := 2.9; const STEP_B := 3.0      ## ground speed (m/s) of the recorded run clips
var _bk := false; var _pv := Vector3.ZERO; var _ac := Vector3.ZERO
func _drop_gun() -> void:
	var g := _guns[w]; g.visible = true; var t := g.global_transform; var body := RigidBody3D.new(); body.collision_layer = 0; body.collision_mask = G.GROUND | G.OBSTACLE | G.TRAIN; var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(0.07, 0.2, def().len * 0.9); c.shape = b; body.add_child(c); G.run.add_child(body); body.global_transform = t
	g.top_level = false; g.reparent(body); body.linear_velocity = aim * 1.5 + Vector3.UP * 2.2; body.angular_velocity = Vector3(randf_range(-4, 4), randf_range(-3, 3), randf_range(-4, 4))
func _hold_gun() -> void:
	if _dead: return
	var use_ := hold > 0; var busy := use_ or _dodge > 0; var fwd := global_basis.z
	grip.carry = "back" if use_ else "hand" if _dodge > 0 else ""; grip.weight = 0.0 if busy else 1.0; grip.strike = 1.0 - _melee / 0.55 if _melee > 0 else -1.0
	grip.ready_k = 1.0 if (_fired < 1.6 or ads) and reloading <= 0 else 0.0; grip.run_k = 1.0 if velocity.length() > 5.9 else 0.0; grip.aim_dir = aim if grip.ready_k > 0 or _melee > 0 else fwd; grip.kick = _kick; grip.toss = 1.0 - _tossed / 0.6 if _tossed > 0 else -1.0
	grip.reload_t = 1.0 - reloading / reload_time() if reloading > 0 else -1.0; _guns[w].visible = visible
func _use(dt: float) -> void:
	var best: Point = null; var bd := INF
	for p in Point.all:
		var d := G.flat_dist(p.global_position, global_position)
		if d >= p.radius or not p.ok(): continue
		if p.has_meta("gap"): d += 1.5      # climbing through never gets in the way of something to pick up or do
		if d < bd: bd = d; best = p
	if best != point: point = best; hold = 0; _started = null
	if point and Inp.use() and _dodge <= 0:
		if _started != point: _started = point; if point.on_start.is_valid(): point.on_start.call()
		hold += dt
		var need: float = point.hold * (point.rate.call() if point.rate.is_valid() else 1.0) * (1 - 0.15 * Save.sk("fixer"))
		if hold >= need: hold = 0; _started = null; var u := point.on_use; Coach.did("build" if point.icon == "barricade" else "use"); point = null; if u.is_valid(): u.call()
	else: hold = 0; _started = null
func use_k() -> float: return 0.0 if point == null else clampf(hold / (point.hold * (point.rate.call() if point.rate.is_valid() else 1.0) * (1 - 0.15 * Save.sk("fixer"))), 0, 1)
