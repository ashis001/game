class_name Mission extends Node
## Arrive, do the stop's three jobs (fuel cans, log jams, people, generators or signal fires: each one wakes a wave),
## hold out until the boiler is hot, board, leave. At the coast, boarding means the ship, and the ending plays.
enum P { ARRIVAL, SCAVENGE, DEFEND, BOARD, DEPART, DONE, FAILED }
var def: Dictionary; var index := 0; var phase := P.ARRIVAL; var carried := 0; var rescued := false; var kills := 0; var gained := {}; var started := 0.0
var waves_started := 0; var waves_cleared := 0
var objective := ""; var wave_text := ""; var waypoint = null; var way_icon := "jerrycan"
var cans: Array[Point] = []; var mech: Node3D; var _mech_anim: Anim; var _mech_path := PackedVector3Array(); var _mi := 0; var _mech_go := false
var _refuel: Point; var _board: Point; var _cut := 0.0; var scene_on := false; var _stage := 0; var _st := 0.0; var _walk: Node3D; var _wa: Anim; var story: Dictionary; var skip_k := 0.0; var _said := {}; var _low := false
var goal: Dictionary; var boss: Zombie; var people: Array = []; var _boom: Node3D; var _ship: Node3D; var stars := 0; var _ended := false
var powers := {}; var _dry := 0; var _since_p := 0; var _given := {}; var brk := 0.0; var heads := 0; var _cry := 0

func begin(d_: Dictionary, i: int) -> void:
	index = i; def = d_; var d := G.director; d.diff = def.diff * Save.ease([0.85, 1.0, 1.18]); d.cleared.connect(_cleared); started = Time.get_ticks_msec() / 1000.0
	goal = Defs.GOAL[def.goal]; d.boss = def.get("boss", false); _ship = G.station.ship; G.station.dock(0.0)
	var run: bool = def.has("endless"); if run: Run.rng.seed = def.seed
	var where: PackedVector3Array = (G.station.spots if def.goal == "logs" else Run.ground(3, 13.0, 1.3, true, 9.0, 25.0, 9.0)) if run else G.station.fuel if def.goal == "fuel" else G.station.spots
	if def.goal == "fuel":
		for p in where: _can(p)
	else:
		for k in where.size(): _job(k, where[k])
	if run:
		for ci in G.train.cars.size(): if ci < Run.cars.size(): G.train.cars[ci].hp = G.train.cars[ci].max_hp * Run.cars[ci]
		if Run.has("fog"): var e := G.station.we.environment; e.fog_density *= 3.0; e.volumetric_fog_density *= 2.0
	_crates(); _points(); _gate()
	if def.mechanic and not Save.d.mechanic: _mechanic()
	var g: Dictionary = G.station.L.game
	if run:      # packs wherever the generator puts them, more of them further down the line
		var ex := ["", "", "runner", "brute" if def.diff > 1.6 else "", "spitter" if def.diff > 1.3 else "", "screamer" if def.night else ""]
		for p in Run.ground(3 + mini(Run.stop / 2, 4), 10.0, 1.0, true, 8.0, 99.0, 17.0): d.group(p, roundi(Run.rng.randi_range(2, 4) * lerpf(1.0, def.diff, 0.6) * (1.5 if Run.has("swarm") else 1.0)), ex[Run.rng.randi() % ex.size()])
	else:
		for e in g.groups + (g.get("groups_night", []) if def.night else []): d.group(Vector3(-e[0], 0, e[1]), roundi(e[2] * lerpf(1.0, def.diff, 0.6)), e[3])
	if run: Run.clear_step(15.0)
	_arrive()

func _can(p: Vector3) -> void:
	var c := Point.make(G.run, p, "COLLECT FUEL", "jerrycan", 0.6, 2.4, Callable()); c.ring(Color(1, 0.5, 0.12, 0.8), 2.4); var jm := Models.place("PH_metal_jerrycan", c, Vector3.ZERO, 0, 0.62, true, Vector3(1.0, 0.16, 0.08)); jm.name = "can"
	_glow(c, Color(1, 0.55, 0.2), 2.5)
	c.on_use = func(): carried += 1; once("can"); cans.erase(c); Sfx.play("fuel", c.global_position, 1.0); Fx.flare(c.global_position + Vector3.UP * 0.5, Color(2, 1, 0.3), 3.0); G.hud.toast("FUEL CAN COLLECTED", Hud.ORANGE, "jerrycan"); Zombie.noise(c.global_position, 16); c.queue_free(); if G.train.fuel + carried >= 3: G.hud.banner("RETURN TO THE ENGINE", Hud.ORANGE, 2.0)
	cans.append(c); G.director.group(p + Vector3(randf_range(-5, 5), 0, randf_range(-5, 5)), roundi(2 * def.diff), "runner" if def.night else "walker")
func _glow(c: Node3D, col: Color, e: float, y := 1.0, rng := 4.0) -> void: var l := OmniLight3D.new(); l.light_color = col; l.omni_range = rng; l.light_energy = e; l.position.y = y; c.add_child(l)
## The other four kinds of job. Each is a thing in the world that visibly changes when it is done.
func _job(i: int, p: Vector3) -> void:
	var c := Point.make(G.run, p, goal.prompt, goal.icon, goal.hold, 3.2, Callable()); c.set_meta("job", true); var r := c.ring(Color(1, 0.6, 0.15, 0.7), 4.4 if def.goal in ["logs", "beacon"] else 3.0); var rnd := randf_range(-0.2, 0.2)
	match def.goal:
		"logs":
			var m := Models.place("LogJam", c, Vector3.ZERO, rnd, -1.0); Models.box_body(c, Vector3(5.2, 0.7, 2.6), Vector3(0, 0.35, 0), Vector3(0, rnd, 0), G.GROUND)
			c.on_start = func(): Sfx.play("saw", c.global_position, 0.9, 0.03); Zombie.noise(c.global_position, 24); for k in 5: Fx.chunk(p + Vector3(randf_range(-1.5, 1.5), 1.1, 0), Vector3.UP, 5, Color(0.42, 0.28, 0.14))
			c.on_use = func():
				r.queue_free(); m.queue_free(); for b in c.get_children(): if b is StaticBody3D: b.queue_free()
				for k in 14: Fx.chunk(p + Vector3(randf_range(-2.4, 2.4), 0.7, randf_range(-1, 1)), Vector3.UP, 6, Color(0.36, 0.23, 0.12))
				Fx.dust_puff(p + Vector3.UP * 0.4, 2.4, 16); Sfx.play("woodbreak", p, 1.0); G.cam.shake(0.3); _step(c)
		"rescue":
			for k in 4: var a := Player.person(k + i * 4); c.add_child(a); var an := Anim.new(a); an.loop("Idle_Neutral"); an.seek_random(); a.position = Vector3(cos(k * 1.57 + rnd) * 1.1, 0, sin(k * 1.57 + rnd) * 1.1); a.rotation.y = randf() * TAU; people.append({"n": a, "a": an, "g": i, "path": PackedVector3Array(), "i": 0, "go": false, "v": randf_range(4.4, 5.6)})
			_glow(c, Color(1, 0.75, 0.45), 2.0, 1.6, 5.0)
			c.cond = func(): return not c.has_meta("done")
			c.on_use = func(): r.queue_free(); c.set_meta("done", true); cans.erase(c); once("can"); Sfx.play("objective", p, 0.8); G.hud.banner("%d SURVIVORS FREED" % [10, 10, 11][i], Hud.GREEN, 2.0); Save.xp(25); Feats.add("saved"); _lead(i)
		"power":
			var m := Models.place("PH2_Generator", c, Vector3.ZERO, rnd + PI / 2, 1.5); Models.box_body(c, Vector3(0.9, 1.1, 1.4), Vector3(0, 0.55, 0), Vector3(0, rnd, 0), G.OBSTACLE)
			c.on_start = func(): Sfx.play("crank", p, 0.9)
			c.on_use = func(): r.queue_free(); Sfx.play("genstart", p, 1.0); _glow(c, Color(0.75, 1.0, 0.7), 5.0, 2.6, 9.0); Fx.smoke_col(c, Vector3(0, 1.1, 0), 0.3, Color(0.1, 0.1, 0.1, 0.5), 2.0, 14, 2.5); Fx.spark(p + Vector3.UP, Vector3.UP, 14); m.set_meta("on", true); _step(c)
		"beacon":
			Models.place("Beacon", c, Vector3.ZERO, rnd, -1.0); Models.box_body(c, Vector3(1.5, 2.0, 1.5), Vector3(0, 1, 0), Vector3.ZERO, G.OBSTACLE)
			c.on_start = func(): Sfx.play("match", p, 0.9)
			c.on_use = func(): r.queue_free(); Fx.fire(c, Vector3(0, 0.7, 0), 2.6); Fx.smoke_col(c, Vector3(0, 2.4, 0), 1.0, Color(0.5, 0.46, 0.42, 0.55), 10.0, 60, 5.0); Sfx.play("ignite", p, 1.0); G.station.dock((G.train.fuel + 1) / 3.0 * 0.8); Sfx.ui("ship", 0.5); _step(c)
	cans.append(c); var off := Vector3(randf_range(3, 6) * (1 if p.x < 0 else -1), 0, randf_range(-4, 4)); G.director.group(p + off, roundi(1.6 * def.diff), "runner" if i == 1 else "walker")
## One job done: the same beat as pouring a can.
func _step(c: Point) -> void:
	c.cond = func(): return false
	cans.erase(c); if def.goal != "rescue": once("can")
	var tr := G.train; tr.fuel += 1; waves_started += 1; tr.running = true; tr.turret_on = true; G.hud.toast("%s %d/3" % [goal.done, tr.fuel], Hud.ORANGE, goal.icon); Save.xp(20); Zombie.noise(c.global_position, 30)
	if not G.director.active and brk <= 0: _wave(waves_cleared + 1)
	if tr.fuel >= 3: phase = P.DEFEND; _open_gate()
func _lead(i: int) -> void:
	var k := 0
	for q in people:
		if q.g != i: continue
		var t := G.train.side(1 + k % 3, randf_range(-3, 3), 2.7); q.path = NavigationServer3D.map_get_path(q.n.get_world_3d().navigation_map, q.n.global_position, t, true); q.go = true; q.wait = k * 0.25; k += 1
func _walk_people(dt: float) -> void:
	for q in people.duplicate():
		if not q.go: continue
		q.wait -= dt; var n: Node3D = q.n
		if q.wait > 0: continue
		if q.i >= q.path.size():
			people.erase(q); Sfx.play("land", n.global_position, 0.5); n.queue_free()
			if not people.any(func(o): return o.g == q.g): var c := Point.new(); G.run.add_child(c); c.global_position = G.train.side(2); _step(c); c.queue_free()
			continue
		var d := G.flat(q.path[q.i] - n.global_position)
		if d.length() < 0.35: q.i += 1; continue
		n.global_position += d.normalized() * q.v * dt; n.rotation.y = lerp_angle(n.global_rotation.y, atan2(d.x, d.z), dt * 9); q.a.loop("Run", q.v / 3.6); n.global_position.y = lerpf(n.global_position.y, G.ground_y(n.get_world_3d(), n.global_position), dt * 12)
## A boom barrier across the main line, lifted once the yard has power again.
func _gate() -> void:
	var g: Dictionary = G.station.L.game
	if not g.has("gate"): return
	var p := Vector3(-g.gate[0] + 3.0, 0, g.gate[1]); Models.place("GatePost", G.run, p, 0, -1.0); _boom = Node3D.new(); G.run.add_child(_boom); _boom.position = p + Vector3(-0.2, 1.75, 0); Models.place("GateBoom", _boom, Vector3.ZERO, PI, -1.0)
func _open_gate() -> void:
	if _boom: create_tween().tween_property(_boom, "rotation:z", -1.35, 3.0).set_trans(Tween.TRANS_SINE); Sfx.play("gate", _boom.global_position, 1.0); G.hud.toast("THE GATE IS OPEN", Hud.GREEN, "gear-hammer")

func _crates() -> void:
	var loot := [["PH_old_military_crate", {"ammo": [25, 40], "scrap": [3, 6]}], ["PH_wooden_crate_01", {"wood": [4, 8], "food": [2, 4]}], ["PH_metal_tool_chest", {"parts": [1, 2], "scrap": [6, 12]}], ["PH_wooden_crate_01", {"medicine": [1, 2], "food": [1, 3]}, true], ["PH_old_military_crate", {"ammo": [20, 35], "scrap": [4, 8]}], ["PH_wooden_crate_01", {"scrap": [8, 14], "wood": [3, 6]}], ["PH_metal_tool_chest", {"scrap": [5, 9], "rare": [0, 1]}, true], ["PH_old_military_crate", {"ammo": [15, 30], "food": [2, 3]}]]
	var at: Array = Array(G.station.crates); if def.has("endless"): at.shuffle()
	for i in mini(loot.size(), at.size()):
		var e: Array = loot[i]; var c := Point.make(G.run, at[i], "SEARCH", "wooden-crate", 1.1, 2.3, Callable()); var r := c.ring(Color(1, 0.75, 0.3, 0.5), 2.6)
		Models.place(e[0], c, Vector3.ZERO, randf_range(-0.4, 0.4), 1.2 if e[0] != "PH_wooden_crate_01" else 0.95)
		c.on_start = func(): Sfx.play("search", c.global_position, 0.6)
		c.on_use = func():
			c.cond = func(): return false
			r.queue_free(); var mul: float = (1.0 + 0.2 * Save.d.storage) * (2.0 if Run.has("rich") else 1.0)
			for k in e[1]:
				var n := roundi(randi_range(e[1][k][0], e[1][k][1]) * mul)
				if n > 0: gain(k, n); G.hud.toast("+%d %s" % [n, k.to_upper()], Defs.COLOR[k], Defs.ICON[k])
			if e[0] == "PH_old_military_crate" and Save.d.bombs < 5: Save.d.bombs += 1; G.hud.toast("+1 PIPE BOMB", Hud.ORANGE, "w_PipeBomb")
			if e.size() > 2: Save.d.medkits += 1; G.hud.toast("+1 MEDICAL KIT", Hud.GREEN, "first-aid-kit")
			Sfx.play("pickup", c.global_position, 0.9); Fx.dust_puff(c.global_position + Vector3.UP * 0.5, 0.7); Save.xp(4)

func _points() -> void:
	var tr := G.train; var last: bool = def.goal == "beacon"
	for car in tr.cars:
		var c: Train.Car = car
		var p := Point.make(c, Vector3(-2.5, 0, 0), "REPAIR " + c.kind, "wrench", 1.6, 2.4, Callable(), func(): return c.hp < c.max_hp - 1 and not c.dead and (Save.d.repair_kits > 0 or Save.has("scrap", 6)))
		p.rate = func(): return 0.55 if Save.d.mechanic else 1.0
		p.on_use = func():
			var kit: bool = Save.d.repair_kits > 0
			if kit: Save.d.repair_kits -= 1
			else: Save.spend({"scrap": 6})
			c.repair(c.max_hp if kit else 90.0 * (1 + 0.25 * Save.sk("fixer"))); Sfx.play("repair", c.global_position, 0.9); G.hud.toast("REPAIR KIT USED" if kit else "-6 SCRAP   +90 ARMOR", Hud.GREEN, "wrench")
	_refuel = Point.make(tr.cars[0], Vector3(-2.5, 0, -0.5), "REFUEL ENGINE", "jerrycan", 1.8, 2.8, _pour, func(): return (carried > 0 or Save.has("fuel", 1)) and def.goal == "fuel" and tr.fuel < 3 and phase == P.SCAVENGE)
	if last: var pr: Array = G.station.L.game.pier; _board = Point.make(G.run, Vector3(-pr[0] - 0.5, 0, pr[1]), "BOARD THE MARGARET", "person", 1.2, 3.4, _finale, func(): return phase == P.BOARD)
	else: _board = Point.make(tr.cars[0], Vector3(-2.5, 0, 4.6), "BOARD THE TRAIN", "steam-locomotive", 1.2, 3.0, _depart, func(): return phase == P.BOARD)

func _mechanic() -> void:
	mech = Node3D.new(); G.run.add_child(mech); mech.global_position = G.station.snap(G.station.mechanic)
	var m := Player.survivor(Vector3(1.5, 0.85, 0.5)); mech.add_child(m); _mech_anim = Anim.new(m); _mech_anim.loop("Idle_Neutral")
	Point.make(mech, Vector3.ZERO, "RESCUE MECHANIC", "person", 2.2, 2.6, func():
		rescued = true; _mech_go = true; _mech_path = NavigationServer3D.map_get_path(mech.get_world_3d().navigation_map, mech.global_position, G.train.side(3, 0, 3.0), true); G.hud.banner("MECHANIC RESCUED!", Hud.GREEN, 2.2); G.hud.toast("REPAIRS ARE NOW FASTER", Hud.GREEN, "gear-hammer"); Sfx.ui("objective"); Save.xp(40)
	, func(): return not rescued)
	G.director.group(G.station.mechanic + Vector3(4, 0, 4), roundi(3 * def.diff), "brute")

# ---------------------------------------------------------------- the opening, shot by shot
func _arrive() -> void:
	story = def.story if def.has("story") else Defs.STORY[index]; var tr := G.train; tr.distance = G.station.L.track.stop - 74.0; tr.place(); tr.running = true
	scene_on = true; G.player.hide_(true); G.cam.follow = G.player; objective = ""; _stage = 0 if index == 0 and not Save.d.completed.has(def.id) else 1; _st = 0
	if _stage == 1: _roll()
	else: G.hud.fade = 1.0
func _stop_at(v: Vector3) -> Vector3: var e := G.train.path.at(G.station.L.track.stop - G.train.offsets[0]); return Transform3D(Basis(Vector3.UP, atan2(-e[1].x, -e[1].z)), e[0]) * v
func _roll() -> void:
	_stage = 1; _st = 0; G.train.speed = 12.5; G.train.target_speed = 12.5; G.hud.card = ""; G.hud.fade = 0; G.hud.banner(def.title, Hud.YELLOW, 3.6); Sfx.ui("horn", 0.8)
	for l in story.arrive: G.hud.say(l[0], l[1])
	G.cam.shot(_stop_at(Vector3(-17, 7.5, 4)), _stop_at(Vector3(0, 2.6, 60)), 40, Vector3(0.5, -0.3, -0.7)); G.cam.cut(); _low = false
func _halt() -> void:
	var tr := G.train; tr.speed = 0; tr.target_speed = 0; tr.distance = G.station.L.track.stop; tr.place(); tr.running = false
func _step_off() -> void:
	_stage = 3; _st = 0; _halt(); Sfx.ui("brake", 0.45); Sfx.play("steam", G.train.cars[0].global_position, 1.0)
	for s in [-1, 1]: Fx.steam(G.train.cars[0].to_global(Vector3(1.5 * s, 0.9, -4.4)), G.train.cars[0].global_basis * Vector3(s, 0.15, -0.2), 34)
	G.hud.hush(); for l in story.step: G.hud.say(l[0], l[1])
	_walk = Player.actor(G.run); _wa = Anim.new(_walk); _wa.loop("Idle_Neutral", 1, 0); _walk.global_position = G.train.cars[0].to_global(Vector3(-1.45, 1.75, 4.1)); _walk.rotation.y = G.train.cars[0].rotation.y - PI / 2
	G.cam.shot(G.train.cars[0].to_global(Vector3(-7.6, 1.5, 7.6)), _walk.global_position + Vector3.UP * 0.8, 36, Vector3(0.12, 0, -0.1))
func _control() -> void:
	_stage = 9; scene_on = false; phase = P.SCAVENGE; G.hud.card = ""; G.hud.fade = 0
	if _walk: _walk.queue_free(); _walk = null
	_halt(); var out := G.train.cars[0].to_global(Vector3(-5.6, 0, 3.4)); G.player.global_position = out; G.player.aim = G.train.cars[0].global_basis * Vector3(-1, 0, 0); G.player.rotation.y = atan2(G.player.aim.x, G.player.aim.z); G.player.hide_(false); G.cam.follow = G.player; G.cam.focus = out; G.cam.release(1.8)
	if def.has("endless"): Run.clear_step(12.0)
	_shop(); _works(); _gaps()
	G.director.calm = 14.0; G.director.ambient = true; G.hud.banner(goal.start, Hud.ORANGE, 2.6); Sfx.ui("objective"); started = Time.get_ticks_msec() / 1000.0
func _opening(dt: float) -> void:
	if _walk: _walk.get_meta("hold").aim_dir = _walk.global_basis.z; _walk.get_meta("hold").ready_k = 1.0 if _stage == 4 and _st > 2.6 else 0.0
	_st += dt; var tr := G.train
	skip_k = move_toward(skip_k, 1.0 if Inp.skip() else 0.0, dt / (0.8 if Inp.skip() else 0.25))      # held, so a stray click never costs the player the scene
	if skip_k >= 1: Inp.clear(); G.hud.hush(); _control(); return
	match _stage:
		0:
			var i := int(_st / 3.4); var k := fmod(_st, 3.4)
			if i >= Defs.PROLOGUE.size(): _roll(); return
			G.hud.card = Defs.PROLOGUE[i]; G.hud.card_a = clampf(minf(k * 2, (3.4 - k) * 2), 0, 1); G.hud.fade = 0.93; tr.speed = 0; tr.target_speed = 0
		1, 2:
			var rem: float = G.station.L.track.stop - tr.distance; tr.target_speed = minf(12.5, sqrt(2 * 2.3 * maxf(rem, 0))); tr.speed = minf(tr.speed, tr.target_speed + 0.4)
			if _stage == 1:
				G.cam.look_at_point(tr.cars[0].global_position + Vector3(0, 2.2, 0))
				if not _low and rem < 42: _low = true; G.cam.shot(_stop_at(Vector3(-5.4, 1.15, -13.5)), tr.cars[0].global_position, 34, Vector3(0.05, 0.1, 0))
				if rem < 13: _stage = 2; Sfx.ui("brake", 0.4); G.cam.shot(_stop_at(Vector3(-4.6, 0.75, 3.2)), _stop_at(Vector3(-0.6, 1.1, -1.2)), 42, Vector3(0, 0.03, -0.25))
			elif fmod(_st, 0.25) < dt: Fx.steam(tr.cars[0].to_global(Vector3(-1.4, 0.7, randf_range(-5, 2))), Vector3(-1, 0.2, 0), 4)
			if rem < 0.12 or (_stage == 2 and tr.speed < 0.15): _step_off()
		3:
			var car := tr.cars[0]
			if _st > 1.3:
				var k := clampf((_st - 1.3) / 0.55, 0, 1); var a := car.to_global(Vector3(-1.45, 1.75, 4.1)); var g := car.to_global(Vector3(-2.9, 0, 4.0)); g.y = G.ground_y(_walk.get_world_3d(), g); _walk.global_position = a.lerp(g, k) + Vector3.UP * sin(k * PI) * 0.22
				if k >= 1: _stage = 4; _st = 0; Sfx.play("land", g, 0.9); Fx.dust_puff(g + Vector3.UP * 0.1, 0.8, 10)
			G.cam.look_at_point(_walk.global_position + Vector3.UP * 0.95)
		4:
			var to := tr.cars[0].to_global(Vector3(-5.6, 0, 3.4)); var d := G.flat(to - _walk.global_position)
			if _st > 0.45 and d.length() > 0.1:
				_wa.loop("Walk", 1.15); _walk.global_position += d.normalized() * minf(1.75 * dt, d.length()); _walk.rotation.y = lerp_angle(_walk.rotation.y, atan2(d.x, d.z), dt * 7); _walk.global_position.y = lerpf(_walk.global_position.y, G.ground_y(_walk.get_world_3d(), _walk.global_position), dt * 12)
				if fmod(_st, 0.6) < dt: Sfx.any("stone", 6, _walk.global_position, 0.5, 0.08, 0)
			elif _st > 0.45: _wa.loop("Idle_Neutral", 1, 0.3); if _st > 3.6: _control(); return
			G.cam.look_at_point(_walk.global_position + Vector3.UP * 1.15)

func once(k: String) -> void:
	if not _said.has(k): _said[k] = true; G.hud.say(story[k][0], story[k][1])

func gain(r: String, n: int) -> void: Save.add(r, n); gained[r] = gained.get(r, 0) + n
func kill(z: Zombie) -> void:
	kills += 1; Save.d.kills += 1; Feats.add("kills"); Feats.add("heads", int(z.headless)); Feats.add("boss", int(z.kind == "boss")); heads += int(z.headless); G.director.killed(z, z.headless); G.player.scored(z.headless); var p := z.global_position; var loot := (2 if powers.has("scrap") else 1) * Run.k("scav", 0.4) * (1.5 if Run.has("scarce") else 1.0) + 0.25 * Save.sk("scrapper"); var s := roundi(randi_range(z.def.scrap / 2, z.def.scrap) * loot)
	if s > 0: Pickup.drop("scrap", s, p)
	# what drops leans towards what is missing: nearly dry means ammunition, hurt with no kits left means a kit
	var r: int = Save.d.res.ammo; if randf() < (0.62 if r < 80 else 0.40 if r < 200 else 0.2) * (0.5 if Run.has("scarce") else 1.0): Pickup.drop("ammo", roundi(randi_range(8, 16) * loot), p)
	_dry += 1; var want: float = (0.018 + 0.004 * _dry if Save.d.medkits == 0 else 0.0) * (2.2 if G.player.hp < G.player.max_hp * 0.45 else 1.0) / G.director.rank
	if randf() < want: _dry = 0; Pickup.drop("medkit", 1, p)
	_since_p += int(z.horde); if z.horde and _since_p > 9 and randf() < 0.09 * Run.k("lucky", 0.6) and powers.is_empty() and G.run.find_children("*", "Pickup", false, false).all(func(q): return q.power == ""): _since_p = 0; Pickup.reward(_pick(), p)
	if z.big: Pickup.drop("parts", 1, p); if Save.d.bombs < 5 and randf() < 0.5: Pickup.drop("bomb", 1, p)
	if randf() < 0.08: Pickup.drop("medicine", 1, p)
	if Run.n("vamp") > 0 and G.player.alive(): G.player.hp = minf(G.player.max_hp, G.player.hp + 2.0 * Run.n("vamp"))
	if Save.xp(roundi(z.def.xp * (1.5 if z.headless else 1.0))): Feats.top("level", Save.d.level); G.hud.banner("LEVEL UP!   LV. %d" % Save.d.level, Hud.YELLOW, 2.0); Sfx.ui("levelup"); G.hud.toast("SKILL POINT EARNED", Hud.YELLOW, "spark-plug"); G.player.max_hp = Save.max_hp(); G.player.hp = G.player.max_hp

## Never the same one twice running, and never one that would do nothing.
func _pick() -> String:
	var o := ["one", "blast", "scrap"]
	if Save.d.res.ammo < 260: o.append("ammo")
	if G.train.hp() < G.train.max_hp() * 0.85: o.append("fix")
	o.erase(_given.get("last", "")); var k: String = o.pick_random(); _given["last"] = k; return k
func power(k: String) -> void:
	var d: Dictionary = Defs.POWER[k]; G.hud.banner(d.name, d.c, 1.8); Sfx.ui("levelup", 0.8); Fx.flare(G.player.global_position + Vector3.UP, d.c * 2.0, 4.0)
	if d.time > 0: powers[k] = d.time
	match k:
		"ammo": Save.d.res.ammo = maxi(Save.d.res.ammo, 0) + 150; for i in 3: G.player.mags[i] = G.player.mag(i)
		"fix": for c in G.train.cars: if not c.dead and c.hp < c.max_hp: c.repair(c.max_hp * 0.35)
		"blast":
			G.cam.shake(0.8); Sfx.play("explode", G.player.global_position, 1.0)
			for z in Zombie.all.duplicate():
				if G.flat_dist(z.global_position, G.player.global_position) > 26: continue
				Fx.explosion(z.global_position + Vector3.UP * 0.8, 1.5); z.hit(260.0 if z.big else 999.0, z.aim_point(), G.flat(z.global_position - G.player.global_position), false, 2.0, true, true)
				await get_tree().create_timer(0.05, false).timeout
				if G.mission != self: return
## The workshop car trades while no wave is running.
func _shop() -> void:
	var open := func(): return not G.director.active and phase in [P.SCAVENGE, P.DEFEND] and not G.train.cars[3].dead
	var a := Point.make(G.train.cars[3], Vector3(-2.5, 0, -2.9), "TAKE AMMO x45   7 SCRAP", "bullets", 0.7, 1.9, Callable(), func(): return open.call() and Save.has("scrap", 7))
	a.on_use = func(): Save.spend({"scrap": 7}); gain("ammo", 45); G.hud.toast("+45 AMMO", Hud.YELLOW, "bullets"); Sfx.play("reload_shotgun", G.player.global_position, 0.8)
	var m := Point.make(G.train.cars[3], Vector3(-2.5, 0, 2.9), "TAKE MEDICAL KIT   14 SCRAP", "first-aid-kit", 0.9, 1.9, Callable(), func(): return open.call() and Save.has("scrap", 14) and Save.d.medkits < 4)
	m.on_use = func(): Save.spend({"scrap": 14}); Save.d.medkits += 1; G.hud.toast("+1 MEDICAL KIT", Hud.GREEN, "first-aid-kit"); Sfx.play("pickup", G.player.global_position, 0.8)
## Three gaps between the cars to climb through, so the far side is seconds away and not a run around the engine.
func _gaps() -> void:
	for i in [0, 1, 3]:
		var c: Train.Car = G.train.cars[i]; var z: float = c.length / 2 + 0.1; var a := G.station.snap(c.to_global(Vector3(-2.5, 0, z))); var b := G.station.snap(c.to_global(Vector3(2.5, 0, z)))
		if G.flat_dist(a, c.to_global(Vector3(-2.5, 0, z))) > 1.4 or G.flat_dist(b, c.to_global(Vector3(2.5, 0, z))) > 1.4: continue
		for e in [[a, b], [b, a]]:
			var to: Vector3 = e[1]; var pt := Point.make(G.run, e[0], "CLIMB THROUGH", "dodge", 0.45, 1.5, Callable(), func(): return phase in [P.SCAVENGE, P.DEFEND, P.BOARD])
			pt.set_meta("gap", to); pt.on_use = func(): G.player.global_position = to; G.player.aim = G.flat(to - pt.global_position).normalized(); Sfx.any("stone", 6, to, 0.8, 0.1, 0); Fx.dust_puff(to + Vector3.UP * 0.2, 0.6, 5); Zombie.noise(to, 5.0)
## Places beside the train where a barricade can stand, kept clear of anything already there.
func _works() -> void:
	var sp := get_viewport().get_world_3d().direct_space_state; var sh := BoxShape3D.new(); sh.size = Vector3(1.4, 1.0, 3.8)
	for i in [0, 1, 2, 3, 4]:
		for e in [6.6, 7.6, 8.6]:
			var p := G.train.side(i, 1.5 if i % 2 else -1.5, e); var q := PhysicsShapeQueryParameters3D.new(); q.shape = sh; q.collision_mask = G.OBSTACLE | G.TRAIN; q.transform = Transform3D(G.train.cars[i].global_basis.orthonormalized(), p + Vector3.UP * 0.9)
			if not sp.intersect_shape(q, 1).is_empty() or G.flat_dist(G.station.snap(p), p) > 0.6: continue
			var b := Barricade.new(); G.run.add_child(b); b.global_transform = Transform3D(G.train.cars[i].global_basis.orthonormalized(), Vector3(p.x, G.ground_y(b.get_world_3d(), p), p.z)); break

func _pour() -> void:
	var tr := G.train
	if carried == 0: Save.spend({"fuel": 1}); carried = 1; G.hud.toast("USED STORED FUEL", Hud.ORANGE, "jerrycan")
	while carried > 0 and tr.fuel < 3: carried -= 1; tr.fuel += 1; waves_started += 1
	carried = 0; tr.running = true; tr.turret_on = true; Sfx.play("fuel", tr.cars[0].global_position, 1.0); G.hud.toast("ENGINE REFUELED %d/3" % tr.fuel, Hud.ORANGE, "jerrycan")
	if not G.director.active and brk <= 0: _wave(waves_cleared + 1)
	if tr.fuel >= 3: phase = P.DEFEND
func _wave(w: int) -> void:
	G.director.start(w); once("wave")
	if w >= 3 and def.get("boss", false): Sfx.music("finale")
	Sfx.ui("horde", 0.75); G.hud.banner("WAVE %d/3   THE HORDE IS COMING" % w, Hud.RED, 2.8); Sfx.ui("scream", 0.5); G.cam.shake(0.25)
func _cleared(w: int) -> void:
	waves_cleared = w; G.hud.banner("WAVE %d CLEARED" % w, Hud.GREEN, 2.0); Save.xp(15 * w)
	if waves_started > w: brk = 16.0; G.hud.toast("WORKSHOP CAR IS OPEN: AMMO AND KITS", Hud.YELLOW, "wooden-crate")
func _board_mech() -> void: _mech_go = false; Save.d.mechanic = true; mech.queue_free(); mech = null; G.hud.toast("MECHANIC JOINED THE CREW", Hud.GREEN, "person")
func _depart() -> void:
	phase = P.DEPART
	if _mech_go: _board_mech()
	scene_on = true; G.player.hide_(true); G.director.stop(); G.train.running = true; G.train.target_speed = 15; objective = ""; G.hud.banner("ALL ABOARD!", Hud.YELLOW, 2.4); Sfx.ui("horn", 0.9); Sfx.play("steam", G.train.cars[0].global_position, 1.0); _cut = 9.0; G.hud.hush()
	for l in story.leave: G.hud.say(l[0], l[1])
	for s in [-1, 1]: Fx.steam(G.train.cars[0].to_global(Vector3(1.5 * s, 0.9, -4.4)), G.train.cars[0].global_basis * Vector3(s, 0.15, -0.2), 30)
	G.cam.shot(_stop_at(Vector3(-9.5, 2.2, -19)), _stop_at(Vector3(0, 2.4, 0)), 42, Vector3(-0.1, 0.35, -0.3))
# ---------------------------------------------------------------- the ending
## Shot by shot: people file down the pier, a last look at the engine, the ship sails, and the words over the sea.
var _fs := -1; var _ft := 0.0; var _line_up: Array = []; var _cole: Node3D; var _ca: Anim
func _finale() -> void:
	phase = P.DEPART; scene_on = true; G.player.hide_(true); G.director.stop(); objective = ""; G.hud.hush(); _ended = true; Sfx.finale(); _fs = 0; _ft = 0; G.station.dock(1.0)
	for z in Zombie.all.duplicate(): z.queue_free()
	var pr: Array = G.station.L.game.pier; var o := Vector3(-pr[0], 0, pr[1])
	for k in 11:
		var a := Player.person(k); G.run.add_child(a); var an := Anim.new(a); an.loop("Walk", randf_range(1.0, 1.25)); an.seek_random(); a.global_position = o + Vector3(-9.0 + k * 1.35, 0, randf_range(-1.3, 1.3)); a.rotation.y = PI / 2; _line_up.append([a, an, randf_range(1.25, 1.5)])
	_cole = Player.actor(G.run); _ca = Anim.new(_cole); _ca.loop("Idle_Neutral"); _cole.global_position = o + Vector3(-3.0, 0, 2.2); _cole.rotation.y = -PI / 2
	for l in story.leave: G.hud.say(l[0], l[1])
	G.cam.shot(o + Vector3(-13, 2.4, -9.5), o + Vector3(6, 1.4, 1), 40, Vector3(0.35, 0.05, 0.15)); Sfx.ui("ship", 0.8)
func _ending(dt: float) -> void:
	_ft += dt; var pr: Array = G.station.L.game.pier; var o := Vector3(-pr[0], 0, pr[1])
	for e in _line_up: e[0].global_position.x += e[2] * dt; if e[0].global_position.x > o.x + 26: e[0].visible = false
	_cole.get_meta("hold").aim_dir = _cole.global_basis.z
	match _fs:
		0:
			if _ft > 8.0: _fs = 1; _ft = 0; G.cam.shot(o + Vector3(1.2, 1.7, 5.2), _cole.global_position + Vector3(-1.0, 1.35, 0), 34, Vector3(-0.08, 0.02, -0.12)); Sfx.play("steam", G.train.cars[0].global_position, 1.0)
		1:
			if _ft > 3.6: _cole.rotation.y = lerp_angle(_cole.rotation.y, PI / 2, dt * 2.2)
			if _ft > 5.4: _ca.loop("Walk", 1.1, 0.4); _cole.global_position.x += 1.45 * dt
			if _ft > 7.6: _fs = 2; _ft = 0; _cole.visible = false; for e in _line_up: e[0].visible = false
		2:
			if _ft < 0.1 and not _said.has("sail"): _said["sail"] = true; G.station.sail(); Sfx.ui("ship", 0.9); G.cam.shot(o + Vector3(-17, 9.5, 16), o + Vector3(30, 2, 6), 46, Vector3(0.5, 0.18, 0.2))
			var k := int((_ft - 3.0) / 4.4); var f := fmod(_ft - 3.0, 4.4)
			if _ft > 3.0 and k < Defs.EPILOGUE.size(): G.hud.card = Defs.EPILOGUE[k]; G.hud.card_a = clampf(minf(f * 1.6, (4.4 - f) * 1.6), 0, 1); G.hud.fade = clampf((_ft - 2.6) / 2.0, 0, 0.45) + clampf((_ft - 13.0) / 6.0, 0, 0.3)
			elif _ft > 3.0: G.hud.card = ""; G.hud.fade = minf(1, G.hud.fade + dt * 0.6); if _ft > 3.0 + 4.4 * Defs.EPILOGUE.size() + 1.2: _fs = 3; _done()
	if _fs < 2: skip_k = 0
	if _fs < 3: skip_k = move_toward(skip_k, 1.0 if Inp.skip() else 0.0, dt / 0.8); if skip_k >= 1: _fs = 3; G.hud.card = ""; G.hud.hush(); _done()
func fail(why: String) -> void:
	if phase in [P.FAILED, P.DONE, P.DEPART]: return
	phase = P.FAILED; G.director.stop()
	if def.has("endless"): Run.kills += kills; Run.heads += heads; Run.record()
	Save.store(); G.main.ended(false, why, 0)

func _process(dt: float) -> void:
	if not G.playing(): return
	var tr := G.train
	if phase == P.ARRIVAL: _opening(dt); return
	if _ended:
		if phase == P.DEPART: _ending(dt)
		return
	if phase == P.DEPART:
		G.cam.look_at_point(tr.cars[0 if _cut > 5.5 else 2].global_position + Vector3.UP * 2)
		_cut -= dt; if _cut < 1.2: G.hud.fade = 1.0 - maxf(_cut, 0) / 1.2
		if _cut <= 0: _done()
		return
	if def.goal == "fuel":
		for c in cans: c.get_node("can").rotation.y += dt * 0.8
	_walk_people(dt)
	for k in powers.keys():
		powers[k] -= dt
		if powers[k] <= 0: powers.erase(k)
	if brk > 0:
		brk -= dt
		if brk <= 0 and phase in [P.SCAVENGE, P.DEFEND] and not G.director.active: _wave(waves_cleared + 1)
	if _mech_go and mech:
		if _mi >= _mech_path.size(): _board_mech()
		else:
			var d := G.flat(_mech_path[_mi] - mech.global_position)
			if d.length() < 0.4: _mi += 1
			else: mech.global_position += d.normalized() * 5.0 * dt; mech.rotation.y = lerp_angle(mech.rotation.y, atan2(d.x, d.z), dt * 10); _mech_anim.loop("Run"); mech.global_position.y = G.ground_y(mech.get_world_3d(), mech.global_position)
	if tr.fuel > 0: tr.pressure = move_toward(tr.pressure, tr.fuel / 3.0, dt / 75.0 * (1 + 0.3 * Save.d.engine))
	if tr.cars[0].dead: fail("THE ENGINE WAS DESTROYED")
	elif tr.hp() < tr.max_hp() * 0.18: fail("THE TRAIN WAS OVERRUN")
	if phase == P.DEFEND and tr.pressure >= 0.999 and waves_cleared >= 3 and not G.director.active: phase = P.BOARD; once("ready"); if def.goal == "beacon": G.station.dock(1.0); Sfx.ui("ship", 0.9)
	elif phase == P.BOARD and not _said.has("rb"): _said["rb"] = true; G.hud.banner("THE SHIP HAS DOCKED   GET TO THE PIER" if def.goal == "beacon" else "ENGINE READY   BOARD THE TRAIN", Hud.GREEN, 3.0); Sfx.ui("horn", 0.7)
	_text()

func _text() -> void:
	var tr := G.train; var d := G.director; waypoint = null; var help := "  /  RESCUE THE MECHANIC" if mech and not rescued else ""
	wave_text = "WAVE %d/3   %d INFECTED LEFT" % [d.wave, d.horde_left()] if d.active else "NEXT WAVE IN %d   RESUPPLY, REPAIR, BUILD" % ceili(brk) if brk > 0 else "WAVE %d/3 CLEARED" % waves_cleared if waves_cleared > 0 and waves_cleared < 3 else ""
	# the car that is being torn at, if the player is not already there
	var sos: Train.Car = null; var sk := 0.7
	for c in tr.cars: if c.under > 0 and not c.dead and c.hp / c.max_hp < sk and G.flat_dist(c.closest(G.player.global_position), G.player.global_position) > 9.0: sk = c.hp / c.max_hp; sos = c
	if sos and Time.get_ticks_msec() > _cry: _cry = Time.get_ticks_msec() + 14000; G.hud.toast(sos.kind + " IS UNDER ATTACK", Hud.RED, "shield"); Sfx.ui("horn", 0.35)
	match phase:
		P.SCAVENGE:
			if carried > 0: objective = "REFUEL THE ENGINE (%d/3)" % (tr.fuel + carried); waypoint = _refuel.global_position; way_icon = "steam-locomotive"
			else:
				objective = ("DEFEND THE TRAIN  /  " if d.active else "") + "%s (%d/3)" % [goal.verb, tr.fuel] + help; var bd := INF
				for c in cans:
					var k := G.flat_dist(c.global_position, G.player.global_position)
					if k < bd: bd = k; waypoint = c.global_position; way_icon = goal.icon
		P.DEFEND:
			objective = "DEFEND THE TRAIN  /  %s %d%%" % [def.get("meter", "PRESSURE"), roundi(tr.pressure * 100)] + help
			if mech and not rescued and not d.active: waypoint = mech.global_position; way_icon = "person"
			if sos: waypoint = sos.global_position; way_icon = "shield"
		P.BOARD: objective = "BOARD THE SHIP AT THE PIER" if def.goal == "beacon" else "BOARD THE TRAIN" + help; waypoint = _board.global_position; way_icon = "steam-locomotive"
## One star for getting out, one for a train in good shape, one for beating the clock.
func _done() -> void:
	Feats.add("stops")
	if def.has("endless"): phase = P.DONE; Run.cleared(self); G.main.ended(true, "", 0); return
	phase = P.DONE; var d: Dictionary = Save.d; var t := Time.get_ticks_msec() / 1000.0 - started
	stars = 1 + int(G.train.hp() >= G.train.max_hp() * 0.7) + int(t <= def.par); d.stars[def.id] = maxi(int(d.stars.get(def.id, 0)), stars)
	if not d.completed.has(def.id): d.completed.append(def.id)
	if def.goal == "beacon": d.ended = true
	Save.advance(); var bonus := roundi((20 * G.train.hp() / G.train.max_hp() + 5 * stars) * def.diff); gain("scrap", bonus); Save.xp(60 + kills * 2); Save.store(); G.main.ended(true, "", bonus)
