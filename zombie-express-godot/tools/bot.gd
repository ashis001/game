extends Node
## Automated play: --bot=shots takes pictures, --bot=play:<mission> plays a mission through the real controls.
var arg := ""; var out := "user://shots/"; var t := 0.0; var mode := ""; var idx := 0; var shot_t := 0.0; var n := 0; var log_t := 0.0; var path := PackedVector3Array(); var rp := 0.0; var last := -1; var worst := 0.0; var frames := 0; var acc := 0.0
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS; DirAccess.make_dir_recursive_absolute(out); var a := arg.get_slice("=", 1); mode = a.get_slice(":", 0); idx = int(a.get_slice(":", 1)) if ":" in a else 0
	if mode == "shots": shots()
	elif mode == "perf": perf()
	elif mode == "intro": intro()
	elif mode == "pose": pose()
	elif mode == "look": look()
	elif mode == "ui": ui()
	elif mode == "rig": rig()
	elif mode == "zrig": zrig()
	elif mode == "tour": tour()
	elif mode == "end": end_()
	elif mode == "jobs": jobs()
	elif mode == "rules": rules()
	elif mode == "gen": gen()
	elif mode == "resume": resume_()
	elif mode == "move": move_()
	elif mode == "endless": endless_()
	elif mode == "crawl": crawl_()
	elif mode == "kit": kit()
	elif mode == "pages": pages()
	elif mode == "boom": boom()
	elif mode == "store": store_()
	elif mode == "play" or mode == "rookie":
		_rookie = mode == "rookie"; Inp.bot = true; Inp.mouse_aim = false; Save.d = Save.fresh(); Save.d.res.ammo = 400; for k in idx: Save.d.completed.append(Defs.M[k].id)
		Save.advance(); mode = "wait"
		if idx >= 1: Save.d.level = 1 + idx * 4; Save.d.turret = 1 + idx / 2; Save.d.wdmg = mini(idx, 5); Save.d.armor = idx / 2; Save.d.mechanic = true; Save.d.repair_kits = 2
		for k in mini(idx * 4, 15): Save.d.skill[["tough", "gunnery", "rapid", "deadeye", "medic"][k % 5]] += 1
		await G.main.begin(idx); Engine.time_scale = 1; mode = "play"
func snap(name_: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(out + name_ + ".png"); print("SHOT ", name_)
func wait(s: float) -> void: await get_tree().create_timer(s).timeout
func tour() -> void:
	Inp.bot = true; Inp.mouse_aim = false; Save.d = Save.fresh(); await G.main.begin(idx); await wait(2.6); await snap("t%d_0" % idx); G.mission._control(); G.hud.reset(); G.cam.release(0.01); G.director.ambient = false; var p := G.player; p.max_hp = 9999; p.hp = 9999; var k := 1
	for a in [Vector3(-9, 0, 4), Vector3(-14, 0, 24), Vector3(-12, 0, -26), Vector3(12, 0, 6), Vector3(14, 0, -28), Vector3(14, 0, 34)]:
		p.global_position = G.station.snap(a); G.cam.focus = p.global_position; await wait(0.9); await snap("t%d_%d" % [idx, k]); k += 1
	G.main.clean = true; G.cam.shot(Vector3(-46, 34, -44), Vector3(6, 0, 4), 50); await wait(0.5); await snap("t%d_7" % idx); G.cam.shot(Vector3(-20, 5, 22), Vector3(20, 3, -18), 50); await wait(0.5); await snap("t%d_8" % idx); get_tree().quit()
func jobs() -> void:
	Inp.bot = true; Inp.mouse_aim = false; Save.d = Save.fresh(); await G.main.begin(idx); G.mission._control(); G.hud.reset(); G.cam.release(0.01); G.director.ambient = false; var p := G.player; p.max_hp = 9999; p.hp = 9999
	for z in Zombie.all.duplicate(): z.queue_free()
	var c: Point = G.mission.cans[0]; p.global_position = G.station.snap(c.global_position + Vector3(-2.6, 0, 1.2)); G.cam.focus = p.global_position; await wait(0.8); Inp.t_use = true; await wait(1.1); await snap("j%d_a" % idx); await wait(2.6); Inp.t_use = false; await snap("j%d_b" % idx); await wait(1.6); await snap("j%d_c" % idx)
	if idx == 5: G.station._dock = 1.0; G.station._at = 1.0; G.director.boss = true; var b := G.director.spawn("boss", p.global_position + Vector3(6, 0, 3), true); G.mission.boss = b; await wait(1.6); await snap("j5_d"); await wait(1.2); await snap("j5_e"); G.main.clean = true; G.cam.shot(Vector3(-2, 12, 12), Vector3(34, 0, -14), 46); await wait(0.6); await snap("j5_f")
	if idx == 4: G.mission._open_gate(); p.global_position = Vector3(-4, 0, -20); G.cam.focus = p.global_position; await wait(1.4); await snap("j4_d")
	get_tree().quit()
func end_() -> void:
	Inp.bot = true; Save.d = Save.fresh(); await G.main.begin(5); G.mission._control(); await wait(0.5); var m := G.mission; m.phase = Mission.P.BOARD; m._finale(); var k := 0
	while m.phase == Mission.P.DEPART: await wait(2.6); await snap("e%d" % k); k += 1
	await wait(6); await snap("e_credits"); await press("CONTINUE"); await wait(1.4); await snap("e_result"); get_tree().quit()
func shots() -> void:
	Inp.bot = true; Inp.mouse_aim = false; await wait(2.5); await snap("title")
	for p in ["missions", "workshop"]: G.main.menu.call(p); await wait(0.4); await snap(p)
	for i in [0, 1]:
		await G.main.begin(i); await wait(2.0); await snap("arrive%d" % i); G.train.distance = G.station.L.track.stop - 0.1; await wait(1.5); G.player.global_position = Vector3(-4, 0, -2); G.player.aim = Vector3(0.6, 0, 0.5)
		for k in ["walker", "walker", "walker", "runner", "brute", "spitter", "exploder", "screamer"]: G.director.spawn(k, Vector3(randf_range(-6, 0.0), 0, randf_range(3, 13)), false)
		await wait(0.7); G.cam.cut(); Inp.t_aim = Vector2(0.4, -0.9); Inp.t_fire = true; await wait(0.8); await snap("fight%d" % i); Inp.clear()
	G.player.global_position = Vector3(9, 0.9, 2); G.player.hp = 100; await wait(2.0); await snap("platform"); get_tree().quit()
func _process(dt: float) -> void:
	if mode != "play": return
	t += dt; log_t += dt; shot_t += dt; frames += 1; acc += dt; if t > 12: worst = maxf(worst, Performance.get_monitor(Performance.TIME_PROCESS))
	var m := G.mission; var p := G.player
	if G.main.state == G.main.RESULT and Run.on: _next(); return
	if OS.has_environment("DBG") and Engine.get_physics_frames() % 600 == 0 and G.player: print("DBG at ", G.player.global_position, " vel ", G.player.velocity, " mv ", Inp.t_move, " use ", Inp.t_use, " pt ", G.player.point.label if G.player.point and "label" in G.player.point else G.player.point, " hold ", G.player.hold, " way ", G.mission.waypoint, " all ", Point.all.filter(func(q): return G.flat_dist(q.global_position, G.player.global_position) < 2.5).map(func(q): return [q.text if "text" in q else "", q.icon, q.radius, snappedf(G.flat_dist(q.global_position, G.player.global_position), 0.01), q.ok()]), " cans ", G.mission.cans.filter(func(c): return is_instance_valid(c)).map(func(c): return c.global_position), " gaps ", Point.all.filter(func(q): return q.has_meta("gap")).map(func(q): return [q.global_position, q.ok()]))
	if G.main.state == G.main.RESULT: print("CARS ", G.train.cars.map(func(c): return roundi(c.hp / c.max_hp * 100)) if "hp" in G.train.cars[0] else ""); print("RESULT phase=%d won=%s t=%.0f kills=%d train=%d%% waves=%d" % [m.phase, m.phase == Mission.P.DONE, t, m.kills, 100 * G.train.hp() / G.train.max_hp(), m.waves_cleared]); mode = ""; await wait(2.2); await snap("result%d" % idx); get_tree().quit(); return
	if m.phase != last: last = m.phase; print("PHASE %d at %.0f" % [last, t])
	if log_t > 15: log_t = 0; print("t=%.0f fps=%d hp=%d pos=%s fuel=%d carry=%d wave=%d alive=%d left=%d press=%.2f train=%d%% ammo=%d lv=%d ph=%s stress=%.2f/%.2f low=%d rank=%.2f peaks=%d grabs=%d heads=%d pw=%s bars=%d kits=%d | %s" % [t, roundi(frames / acc), p.hp, p.global_position.snapped(Vector3.ONE * 0.1), G.train.fuel, m.carried, G.director.wave, Zombie.all.size(), G.director.horde_left(), G.train.pressure, 100 * G.train.hp() / G.train.max_hp(), Save.d.res.ammo, Save.d.level, Director.Ph.keys()[G.director.ph], G.director.stress, _top, _low, G.director.rank, G.director.peaks, _grabs, m.heads, m.powers.keys(), Barricade.all.filter(func(b): return b.up()).size(), Save.d.medkits, m.objective]); frames = 0; acc = 0; _top = 0; _low = 999
	if fmod(t, 15.0) < dt and t > 20:
		for z in Zombie.all: if z.horde and z._still > 4: print("   STILL ", z.kind, z.global_position.snapped(Vector3.ONE * 0.1), " st=", z.state, " path=", z._path.size(), " end=", z._path[-1].snapped(Vector3.ONE * 0.1) if z._path.size() else null, " tgt=", z.target, " reach=", snappedf(z._reach(), 0.1), " wall=", p._wall(p.global_position, z.global_position))
	if shot_t > 20 and DisplayServer.get_name() != "headless": shot_t = 0; n += 1; snap("play%d_%02d" % [idx, n])
	if t > 900: print("TIMEOUT"); get_tree().quit(1); return
	if p.hidden_ or not p.alive(): return
	_drive(m, p, dt)
func _side(v: Vector3) -> bool: var c := G.train.closest_car(v); return c == null or c.to_local(v).x < 0
func _stick(v: Vector3) -> Vector2: var f := G.cam.flat_forward(); var r := f.cross(Vector3.UP); return Vector2(v.dot(r), -v.dot(f))
var _rookie := false; var _top := 0.0; var _low := 999.0; var _grabs := 0; var _lp := Vector3.ZERO; var _lt := 0.0; var _turn := 1.3
func _drive(m: Mission, p: Player, dt: float) -> void:
	var near: Zombie = null; var bd := 99.0
	for z in Zombie.all: var d := G.flat_dist(z.global_position, p.global_position); if d < bd and not p._wall(p.global_position, z.global_position): bd = d; near = z
	Inp.t_fire = near != null and bd < (11.0 if _rookie else 22.0) and (not _rookie or fmod(t, 1.3) < 0.6); _top = maxf(_top, G.director.stress); _low = minf(_low, p.hp); Inp.t_aim = _stick(G.flat(near.global_position - p.global_position).normalized()) if near else Vector2.ZERO
	if p.hp < 50: Inp.q["medkit"] = true
	if p.held: _grabs += 1; Inp.q["melee"] = true
	var goal = m.waypoint
	if m.mech and not m.rescued: goal = m.mech.global_position
	if G.director.active and m.carried == 0: var from: Vector3 = m.waypoint if m.waypoint != null and m.way_icon == "shield" else p.global_position; goal = null; var bz := INF; for z in Zombie.all: if z.horde and z.global_position.distance_to(from) < bz: bz = z.global_position.distance_to(from); goal = z.global_position
	var over: bool = goal != null and _side(goal) != _side(p.global_position)
	if over:
		var near_: Point = null; for q in Point.all: if q.has_meta("gap") and _side(q.global_position) == _side(p.global_position) and (near_ == null or G.flat_dist(q.global_position, p.global_position) < G.flat_dist(near_.global_position, p.global_position)): near_ = q
		if near_ and G.flat_dist(near_.global_position, p.global_position) < G.flat_dist(goal, p.global_position) + 8.0: goal = near_.global_position
	Inp.t_use = over and p.point != null and p.point.has_meta("gap") or p.point != null and not p.point.has_meta("gap") and (p.point.icon in ["jerrycan", "steam-locomotive", "person", "barricade", "bullets"] or p.point.has_meta("job") or bd > 8)
	rp -= dt
	if rp <= 0 and goal != null: rp = 0.3; path = NavigationServer3D.map_get_path(p.get_world_3d().navigation_map, p.global_position, goal, true)
	var mv := Vector3.ZERO; for q in path: if G.flat_dist(q, p.global_position) > 0.4: mv = G.flat(q - p.global_position).normalized(); break
	if goal != null and not p._wall(p.global_position, goal) and G.flat_dist(goal, p.global_position) < (0.6 if over else 9.0 if G.director.active and m.carried == 0 else 1.2): mv = Vector3.ZERO
	if near and bd < 4: mv = G.flat(p.global_position - near.global_position).normalized().rotated(Vector3.UP, 0.7); if bd < 2 and randf() < 0.05 and not _rookie: Inp.q["dodge"] = true
	if Inp.t_use and bd > 3: mv = Vector3.ZERO
	if p.global_position.distance_to(_lp) > 0.8 or mv == Vector3.ZERO: _lp = p.global_position; _lt = 0.0
	else:
		_lt += dt
		if _lt > 1.5: mv = mv.rotated(Vector3.UP, _turn)
		if _lt > 2.1: _lt = 0.8; _turn = -_turn * 1.1 if absf(_turn) < 2.6 else 1.3
	Inp.t_move = _stick(mv)
	if OS.has_environment("TRACE") and G.director.active and G.director.horde_left() <= 2 and fmod(t, 1.0) < dt:
		for z in Zombie.all: if z.horde: print("TR t=%d me=%s z=%s %s st=%d tgt=%s wall=%s goal=%s over=%s mv=%s pt=%s use=%s fire=%s way=%s" % [t, p.global_position.snapped(Vector3.ONE * 0.1), z.kind, z.global_position.snapped(Vector3.ONE * 0.1), z.state, z.target, p._wall(p.global_position, z.global_position), goal, over, mv.snapped(Vector3.ONE * 0.1), p.point.prompt if p.point else "-", Inp.t_use, Inp.t_fire, m.way_icon])
func perf() -> void:
	Inp.bot = true; Inp.mouse_aim = false; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); await G.main.begin(idx); G.train.distance = G.station.L.track.stop - 0.1; await wait(2.0); G.player.global_position = Vector3(-4, 0, -2); G.player.max_hp = 99999; G.player.hp = 99999
	for i in 20: G.director.spawn("walker", Vector3(randf_range(-12, 0), 0, randf_range(4, 18)), false)
	await wait(1.0); var v := get_viewport(); var vr := v.get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vr, true); var st := G.station; var env := st.we.environment
	var mmi := st.find_children("*", "MultiMeshInstance3D", true, false); var parts := G.main.find_children("*", "GPUParticles3D", true, false); var cards: Array = st._mist + st._shafts
	var go := func(n_: String) -> void:
		await wait(0.5); var g := 0.0; var c := 0.0; var t0 := Time.get_ticks_usec()
		for i in 25: await get_tree().process_frame; g += RenderingServer.viewport_get_measured_render_time_gpu(vr); c += RenderingServer.viewport_get_measured_render_time_cpu(vr)
		print("%-22s frame %.1f ms  gpu %.1f  cpu %.1f  process %.1f  physics %.1f  draws %d prims %dk" % [n_, (Time.get_ticks_usec() - t0) / 25000.0, g / 25, c / 25, Performance.get_monitor(Performance.TIME_PROCESS) * 1000, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	print("size ", v.get_visible_rect().size, " win ", DisplayServer.window_get_size(), " scale ", v.scaling_3d_scale, " msaa ", v.msaa_3d); await go.call("base")
	for q in [2, 1, 0]: Save.d.set.quality = q; G.main.quality(); await go.call("quality %d" % q)
	Save.d.set.quality = 2; G.main.quality(); st.sun.shadow_enabled = false; await go.call("high -shadow"); st.sun.shadow_enabled = true; env.ssao_enabled = false; await go.call("high -ssao"); env.ssao_enabled = true
	for m in mmi: m.visible = false
	await go.call("high -plants"); for m in mmi: m.visible = true
	for p in parts: if is_instance_valid(p): p.visible = false
	await go.call("high -particles"); for z in Zombie.all: z.visible = false
	await go.call("high -zombies"); get_tree().quit()

func intro() -> void:
	Inp.bot = true; Save.d = Save.fresh(); await G.main.begin(idx); var m := G.mission; var k := 0
	if idx == 0: await wait(1.5); await snap("i0_card"); m._roll()
	while m._stage < 3: await wait(1.6); await snap("i%d_%02d" % [idx, k]); k += 1
	while m.scene_on: await wait(0.9); await snap("i%d_%02d" % [idx, k]); k += 1
	await wait(2.4); await snap("i%d_game" % idx); get_tree().quit()
func pose() -> void:
	Inp.bot = true; Inp.mouse_aim = false; Save.d = Save.fresh(); await G.main.begin(0); G.mission._control(); G.hud.reset(); await wait(0.6); var p := G.player; p.global_position = Vector3(-6, 0, -2); p.max_hp = 9999; p.hp = 9999; for z in Zombie.all.duplicate(): z.queue_free()
	G.director.ambient = false; G.main.clean = true; var view := func(a: Vector3) -> void: G.cam.shot(p.global_position + Vector3.UP * 1.15 + a, p.global_position + Vector3.UP * 1.05, 34)
	for w in 3:
		p.switch(w); p.mags[w] = p.mag(w); Inp.clear(); await wait(0.7); view.call(Vector3(-1.2, 0.4, 3.0)); await wait(0.1); await snap("p%d_low" % w)
		Inp.t_aim = Vector2(0.2, 0.9); Inp.t_fire = true; await wait(0.45); view.call(p.global_basis * Vector3(1.9, 0.4, 2.2)); await wait(0.06); await snap("p%d_fire" % w); view.call(p.global_basis * Vector3(-2.6, 0.5, 0.6)); await wait(0.3); await snap("p%d_side" % w); Inp.clear(); p.mags[w] = 0; p.reload(); await wait(p.def().reload * 0.45); view.call(p.global_basis * Vector3(1.4, 0.4, 2.6)); await wait(0.05); await snap("p%d_reload" % w); await wait(p.def().reload)
	p.switch(0); Inp.t_move = Vector2(0, 1); await wait(0.5); view.call(p.global_basis * Vector3(2.0, 0.5, 2.4)); await wait(0.02); await snap("p_run"); Inp.t_sprint = true; await wait(0.6); view.call(p.global_basis * Vector3(2.0, 0.5, 2.4)); await wait(0.02); await snap("p_sprint"); get_tree().quit()

func look() -> void:
	Inp.bot = true; Inp.mouse_aim = false; Save.d = Save.fresh(); await wait(1.6); await snap("title")
	await G.main.begin(idx); G.mission._control(); G.hud.reset(); G.cam.release(0.01); await wait(0.5); var p := G.player; p.global_position = Vector3(-5, 0, -4); p.max_hp = 9999; p.hp = 9999
	for k in ["walker", "walker", "walker", "walker", "runner", "brute", "spitter"]: G.director.spawn(k, Vector3(randf_range(-8, 0), 0, randf_range(3, 11)), false)
	G.cam.cut(); await wait(1.2); Inp.t_fire = true; Inp.t_aim = Vector2(0.9, -0.3)
	for i in 4: await wait(0.55); await snap("fight%d" % i)
	G.director.spawn("exploder", p.global_position + Vector3(2, 0, 5), false).die(Vector3.ZERO, false); await wait(0.04); await snap("boom"); await wait(0.1); await snap("boom2"); p.switch(1); p.mags[1] = 6; await wait(0.7); await snap("shotgun")
	p.global_position = Vector3(9, 0.9, 2); Inp.clear(); await wait(1.4); await snap("platform"); get_tree().quit()

var bad := 0
func ok(c: bool, s: String) -> void: print("PASS " if c else "FAIL ", s); bad += int(not c)
func tap(k: int) -> void:
	for d in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = d; Input.parse_input_event(e); await wait(0.09)
func press(s: String) -> bool:
	for b in G.main.menu.find_children("*", "Button", true, false):
		if b.text.begins_with(s) and not b.disabled and not b.is_queued_for_deletion(): b.grab_focus(); await wait(0.05); await tap(KEY_ENTER); await wait(0.15); return true
	return false
func touch_(i: int, p: Vector2, d: bool) -> void: var e := InputEventScreenTouch.new(); e.index = i; e.position = G.hud.touch_pos(p) if G.hud.has_method("touch_pos") else get_viewport().get_screen_transform() * p; e.pressed = d; Input.parse_input_event(e)
func ui() -> void:
	Save.d = Save.fresh(); Save.d.res = Save.d.res.duplicate()
	for k in Save.d.res: Save.d.res[k] = 200
	for k in 3: Save.d.completed.append(Defs.M[k].id); Save.d.stars[Defs.M[k].id] = 3 - k
	Save.d.level = 6; Save.advance(); while G.main.state != G.main.MENU: await wait(0.2)
	await G.main.to_menu(); await wait(1.5); var M = G.main; ok(Save.d.next == 3 and G.station.id == "harrow", "title screen shows the next stop"); await snap("u_title")
	ok(await press("THE LINE"), "open the route"); await wait(0.4); var mp: RouteMap = M.menu.find_children("*", "RouteMap", true, false)[0]; ok(mp.sel == 3 and not mp.dots[3].disabled and mp.dots[4].disabled, "next stop chosen, later ones locked"); await snap("u_missions")
	mp.dots[1].grab_focus(); await wait(0.3); ok(mp.sel == 1, "another stop can be chosen"); ok(await press("BACK"), "back")
	ok(await press("SKILLS"), "open skills"); ok(Save.points() == 5, "five points at level six"); ok(await press("LEARN"), "learn"); ok(Save.sk("tough") == 1 and Save.points() == 4 and Save.max_hp() == 145, "skill raises health"); await wait(0.2); await snap("u_skills"); ok(await press("TAKE BACK"), "take back"); ok(Save.points() == 5, "points returned"); ok(await press("BACK"), "back from skills"); ok(await press("SETTINGS"), "open settings"); var q: int = Save.d.set.quality; ok(await press("GRAPHICS"), "graphics button"); ok(Save.d.set.quality == (q + 1) % 3, "quality changes"); await snap("u_settings"); Save.d.set.quality = q; M.quality(); ok(await press("BACK"), "back from settings")
	ok(await press("TRAIN WORKSHOP"), "open workshop"); var a: int = Save.d.armor + Save.d.turret + Save.d.wdmg; await snap("u_workshop"); ok(await press("UPGRADE"), "buy upgrade"); var md: int = Save.d.medkits + Save.d.repair_kits + Save.d.res.ammo; ok(await press("CRAFT"), "craft"); ok(Save.d.medkits + Save.d.repair_kits + Save.d.res.ammo != md, "craft gives item"); ok(await press("BACK"), "back from workshop")
	ok(await press("CONTINUE") or await press("PLAY"), "play"); for k in 60: if M.state != M.PLAYING: await wait(0.25)
	ok(M.state == M.PLAYING, "mission starts"); await wait(0.5)
	for i in 4:
		for d in [true, false]: var c := InputEventMouseButton.new(); c.button_index = MOUSE_BUTTON_LEFT; c.pressed = d; c.position = Vector2(700, 400); Input.parse_input_event(c); await wait(0.08)
	await tap(KEY_SPACE); await wait(0.3); ok(G.mission.scene_on, "clicks and a tap do not skip the opening")
	var sp := InputEventKey.new(); sp.physical_keycode = KEY_SPACE; sp.pressed = true; Input.parse_input_event(sp); await wait(0.5); await snap("u_skip"); await wait(0.6); sp = sp.duplicate(); sp.pressed = false; Input.parse_input_event(sp); await wait(0.3)
	ok(not G.mission.scene_on and not G.player.hidden_, "holding space skips the opening"); G.player.max_hp = 9999; G.player.hp = 9999
	await tap(KEY_ESCAPE); ok(M.state == M.PAUSED and get_tree().paused, "escape pauses"); await snap("u_pause"); ok(await press("SETTINGS"), "settings in pause"); ok(await press("BACK"), "back to pause"); await tap(KEY_ESCAPE); ok(M.state == M.PLAYING and not get_tree().paused, "escape resumes")
	await tap(KEY_2); ok(G.player.w == 1, "2 = shotgun"); await tap(KEY_Q); ok(G.player.w == 2, "Q = next gun"); await tap(KEY_1); var p0: Vector3 = G.player.global_position; var e := InputEventKey.new(); e.physical_keycode = KEY_S; e.pressed = true; Input.parse_input_event(e); await wait(0.8); e = e.duplicate(); e.pressed = false; Input.parse_input_event(e); ok(G.player.global_position.distance_to(p0) > 1.5, "S walks")
	var mb := InputEventMouseButton.new(); mb.button_index = MOUSE_BUTTON_LEFT; mb.pressed = true; mb.position = Vector2(900, 400); var am: int = G.player.mags[0]; Input.parse_input_event(mb); await wait(0.5); mb = mb.duplicate(); mb.pressed = false; Input.parse_input_event(mb); ok(G.player.mags[0] < am, "mouse fires"); await tap(KEY_R); await wait(0.2); await wait(2.8); ok(G.player.mags[0] == G.player.mag(0), "R reloads")
	var j := InputEventJoypadButton.new(); j.button_index = JOY_BUTTON_Y; j.pressed = true; Input.parse_input_event(j); await wait(0.2); j = j.duplicate(); j.pressed = false; Input.parse_input_event(j); ok(G.player.w == 1 and not Inp.mouse_aim, "pad Y switches gun"); await tap(KEY_1)
	var T: Control = G.hud.find_children("*", "Touch", true, false)[0]; p0 = G.player.global_position; am = G.player.mags[0]; touch_(0, Vector2(300, T.size.y - 250), true); await wait(0.1); ok(Inp.touch, "touch detected"); var dr := InputEventScreenDrag.new(); dr.index = 0; dr.position = G.hud.touch_pos(Vector2(300, T.size.y - 155)); Input.parse_input_event(dr); touch_(1, T.fire_c() + Vector2(60, -40), true); await wait(0.8); await snap("u_touch"); ok(G.player.global_position.distance_to(p0) > 1.2, "touch stick walks"); ok(G.player.mags[0] < am, "touch stick fires"); touch_(0, Vector2(300, 700), false); touch_(1, T.fire_c(), false); await wait(0.2); ok(Inp.t_move == Vector2.ZERO and not Inp.t_fire, "sticks release")
	await tap(KEY_C); ok(G.player.sneak, "C crouches"); await snap("u_sneak"); await tap(KEY_C); ok(not G.player.sneak, "C stands up")
	touch_(3, T.at(T.B[5]), true); touch_(3, T.at(T.B[5]), false); await wait(0.15); ok(G.player.sneak, "touch crouch button")
	touch_(2, T.at(T.B[4]), true); touch_(2, T.at(T.B[4]), false); await wait(0.3); ok(M.state == M.PAUSED, "touch pause"); ok(await press("RESTART"), "restart"); await wait(0.3); ok(M.state == M.PLAYING and not get_tree().paused, "restarted"); M.pause(); await wait(0.2); ok(await press("ABANDON"), "abandon"); await wait(1.0); ok(M.state == M.MENU, "back on title"); print("BAD ", bad); get_tree().quit(bad)

## Film strips of the survivor and the infected, close up, six frames per movement.
var strip: Array[Image] = []
func cell(a: Vector3, off: Vector3, fov := 34.0) -> void:
	G.cam.shot(a + off + Vector3.UP * 1.0, a + Vector3.UP * 0.95, fov); G.cam.cut(); await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw
	var im := get_viewport().get_texture().get_image(); var h := im.get_height(); var w := int(h * 0.8); im = im.get_region(Rect2i((im.get_width() - w) / 2, 0, w, h)); im.resize(288, 360, Image.INTERPOLATE_LANCZOS); strip.append(im)
func sheet_(name_: String, cols := 6) -> void:
	var o := Image.create(288 * cols, 360 * ((strip.size() + cols - 1) / cols), false, strip[0].get_format())
	for i in strip.size(): o.blit_rect(strip[i], Rect2i(0, 0, 288, 360), Vector2i(i % cols * 288, i / cols * 360))
	o.save_png(out + name_ + ".png"); strip.clear(); print("SHOT ", name_)
func stage_() -> Player:
	Inp.bot = true; Inp.mouse_aim = false; Save.d = Save.fresh(); await G.main.begin(0); G.mission._control(); G.hud.reset(); G.hud.visible = false; await wait(0.4); G.director.ambient = false
	for z in Zombie.all.duplicate(): z.queue_free()
	G.player.max_hp = 9999; G.player.hp = 9999; return G.player
func rig() -> void:
	var p: Player = await stage_(); var side := Vector3(-3.2, 0.5, 1.6)
	for m in [["idle", Vector2.ZERO, Vector2.ZERO, false], ["fwd", Vector2(0, 1), Vector2(0, 1), true], ["back", Vector2(0, -1), Vector2(0, 1), true], ["left", Vector2(-1, 0), Vector2(0, 1), true], ["diag", Vector2(0.7, 0.7), Vector2(0, 1), true], ["run", Vector2(0, 1), Vector2.ZERO, false]]:
		p.global_position = Vector3(-9.5, 0, 4); Inp.clear(); Inp.t_move = m[1]; Inp.t_aim = m[2]; Inp.t_fire = m[3]; p.mags[0] = 30; await wait(0.45)
		for i in 6: await cell(p.global_position, p.global_basis * Vector3(2.6, 0.35, 2.2)); await wait(0.07)
	sheet_("rig_move"); Inp.clear(); await wait(0.4); p.global_position = Vector3(-9.5, 0, 4)
	for a in ["sprint", "reload", "dodge", "melee", "use", "death"]:
		Inp.clear(); p.global_position = Vector3(-9.5, 0, 4); await wait(0.3)
		match a:
			"sprint": Inp.t_move = Vector2(0, 1); Inp.t_sprint = true; await wait(0.5)
			"reload": p.mags[0] = 0; p.reload()
			"dodge": Inp.q["dodge"] = true
			"melee": Inp.q["melee"] = true
			"use": p.anim.loop("Interact"); p.set_physics_process(false); p.grip.weight = 0
			"death": p.set_physics_process(true); p.hp = 1; p.hurt(50, Vector3.BACK, 1)
		var gap: float = {"sprint": 0.07, "reload": 0.28, "dodge": 0.07, "melee": 0.06, "use": 0.2, "death": 0.25}[a]
		for i in 6: await cell(p.global_position, p.global_basis * Vector3(2.6, 0.35, 2.2)); await wait(gap)
	sheet_("rig_act"); get_tree().quit()
func zrig() -> void:
	await stage_(); G.player.global_position = Vector3(-9, 0, 30); var ks := ["walker", "runner", "brute", "spitter", "exploder", "screamer"]
	for act in ["move", "Attack", "Die"]:
		for k in ks:
			var z := G.director.spawn(k, Vector3(-9.5, 0, -6), false); await wait(0.15); z.set_physics_process(false); z.global_position = Vector3(-9.5, 0, -6); z.rotation.y = 0
			var v: float = z.def.speed
			if act == "move": z._gait(v)
			else: z.anim.once(act, 1.2)
			await wait(0.2)
			for i in 6: await cell(z.global_position, Vector3(2.6, 0.35, 2.2) * (1.35 if k == "brute" else 1.0)); await wait(0.1 if act != "Die" else 0.2)
			z.queue_free()
		sheet_("z_" + act)
	get_tree().quit()

## Each new rule on its own, with nothing else going on.
func clear_() -> void:
	for z in Zombie.all.duplicate(): z.queue_free()
	await get_tree().physics_frame; await get_tree().physics_frame
func put(k: String, at: Vector3, face: Vector3, horde := false) -> Zombie:
	var z := G.director.spawn(k, at, horde); z.global_position = G.station.snap(at); z.rotation.y = atan2(face.x, face.z); z.t = 60.0; return z
func rules() -> void:
	var p := await stage_(); G.hud.visible = true; var d := G.director; var b := G.station.snap(Vector3(-11, 0, 4)); p.global_position = b; p.aim = Vector3(0, 0, 1); Inp.t_aim = Vector2.ZERO
	var z := put("walker", b + Vector3(0, 0, 8), Vector3(0, 0, 1)); await wait(2.0); ok(not z.alerted, "a walker facing away does not notice you (aware %.2f)" % z.aware); await clear_()
	z = put("walker", b + Vector3(0, 0, 8), Vector3(0, 0, -1)); var t0 := t_(); while not z.alerted and t_() - t0 < 6: await get_tree().physics_frame
	var quick := t_() - t0; ok(z.alerted and quick > 0.2, "facing you it notices after %.1f s" % quick); await clear_()
	p.sneak = true; z = put("walker", b + Vector3(0, 0, 9), Vector3(0, 0, -1)); z.eyes = 1.0; await wait(2.0); ok(not z.alerted, "crouched at nine metres you stay unseen"); await clear_()
	z = put("walker", b + Vector3(0, 0, 1.7), Vector3(0, 0, 1)); p._aim(Vector3(0, 0, 1)); p.aim = Vector3(0, 0, 1); Inp.q["melee"] = true; await wait(0.1); p.aim = Vector3(0, 0, 1); await wait(0.6); ok(not is_instance_valid(z) or not z.alive(), "one quiet blow from behind kills"); await clear_(); p.sneak = false
	z = put("walker", b + Vector3(0, 0, 16), Vector3(0, 0, 1)); z.ears = 1.0; Zombie.noise(b, 26); ok(z.state == Zombie.S.SEEK, "a shot sixteen metres away is heard"); await clear_()
	var pk := d.pack(["walker", "walker", "walker"], b + Vector3(0, 0, 15)); pk[0]._notice(b); ok(pk[1].state == Zombie.S.SEEK and pk[2].aware >= 0.7, "a pack is told when one finds you"); await clear_()
	z = put("walker", b + Vector3(0, 0, 6), Vector3(0, 0, -1)); z._notice(b); p.global_position = G.station.snap(Vector3(-16, 0, -40)); await wait(16.0); ok(not z.alerted, "out of sight, it gives up (state %d)" % z.state); await clear_()
	p.global_position = b; p.hp = 9999; p._safe = 0; z = put("walker", b + Vector3(0, 0, 1.2), Vector3(0, 0, -1)); ok(p.grabbed(z), "a walker can grab"); z.holding = true; z._go(Zombie.S.ATTACK, 99); await wait(0.7); await snap("r_grab"); var h := p.hp; ok(h < 9999, "the grab hurts"); Inp.q["melee"] = true; await wait(0.2); ok(p.held == null and z.state == Zombie.S.STAGGER, "a strike shoves it off"); await clear_()
	var bar_: Barricade = Barricade.all[0] if not Barricade.all.is_empty() else null; ok(bar_ != null, "%d barricade places" % Barricade.all.size()); Save.d.res.wood = 40; p.global_position = G.station.snap(bar_._pt.global_position); await wait(0.4); ok(p.point == bar_._pt, "barricade offered"); Inp.t_use = true; await wait(1.8); Inp.t_use = false; ok(bar_.up() and Save.d.res.wood == 36, "four wood builds it"); await snap("r_barricade")
	var out := bar_.global_basis * Vector3(-1, 0, 0); p.global_position = G.station.snap(Vector3(-16, 0, -42)); for i in 4: put("walker", bar_.global_position + out * (3.0 + i * 0.6) + Vector3(0, 0, i - 1.5), -out, true)
	h = bar_.hp; await wait(9.0); ok(bar_.hp < h, "the horde tears at it (%d of %d)" % [bar_.hp, bar_.max_hp]); G.cam.follow = null; G.cam.shot(bar_.global_position + Vector3(-7, 7, -5), bar_.global_position, 45); G.cam.cut(); await wait(0.2); await snap("r_tear"); await clear_(); G.cam.release(0.01); G.cam.follow = p
	p.global_position = b; p.aim = Vector3(0, 0, 1); z = put("walker", b + Vector3(0, 0, 5), Vector3(0, 0, -1)); z._cripple(); await wait(0.8); z.set_physics_process(false); G.cam.shot(z.global_position + Vector3(-2.6, 1.6, -2.0), z.global_position + Vector3.UP * 0.2, 36); G.cam.cut(); await wait(0.2); await snap("r_crawl"); z.set_physics_process(true); z.headless = true; z.die(Vector3.BACK, false); await wait(1.0); await snap("r_dead"); await clear_(); G.cam.release(0.01)
	d.stress = 0.9; d._phase(Director.Ph.BUILD); await wait(0.2); ok(d.ph == Director.Ph.PEAK, "stress reaches the peak"); await wait(4.2); ok(d.ph == Director.Ph.FADE, "the peak is held four seconds, then nothing new comes"); await wait(8.0); ok(d.ph == Director.Ph.RELAX, "then the rest"); ok(d.holding(), "no spawns while resting")
	for k in Defs.POWER: await G.mission.power(k); await wait(0.2)
	ok(G.mission.powers.size() == 2, "timed powers run"); Pickup.reward("blast", p.global_position + Vector3(3, 0, 2)); await wait(1.2); await snap("r_power"); z = put("walker", b + Vector3(0, 0, 6), Vector3(0, 0, -1)); z.hit(1, z.aim_point(), Vector3.BACK); ok(not z.alive(), "one shot, one kill")
	await clear_(); var gp := Point.all.filter(func(q): return q.has_meta("gap")); ok(gp.size() >= 2, "%d ways through the train" % (gp.size() / 2)); p.global_position = gp[0].global_position; await wait(0.3); Inp.t_use = true; await wait(0.9); Inp.t_use = false; await wait(0.4); ok(G.flat_dist(p.global_position, gp[0].get_meta("gap")) < 1.0, "climbed to the other side"); await snap("r_gap")
	p.switch(0); G.mission.powers.clear(); p.max_hp = 100; p.hp = 100; print("BAD ", bad); get_tree().quit(bad)
func t_() -> float: return Time.get_ticks_msec() / 1000.0

func crawl_() -> void:
	var p := await stage_(); p.global_position = Vector3(-16, 0, -30); var i := 0
	for n in ["Worker", "Old", "Woman"]:
		Defs.Z.walker.models; var z: Zombie = null
		for k in 40:
			z = put("walker", Vector3(-9.5, 0, -4), Vector3(0, 0, 1)); await get_tree().physics_frame
			if z.model.name.contains(n) or z.model.scene_file_path.contains(n): break
			z.queue_free(); await get_tree().physics_frame
		z.hunt = true; z.alert(); await cell(z.global_position, Vector3(-2.4, 0.6, 2.0)); z._cripple(); await wait(0.6)
		for j in 4: await cell(z.global_position + Vector3.DOWN * 0.6, Vector3(-2.2, 1.4, 1.7)); await wait(0.3)
		z.die(Vector3.BACK, false); await wait(0.8); await cell(z.global_position + Vector3.DOWN * 0.6, Vector3(-2.2, 1.4, 1.7)); await clear_()
	sheet_("crawl"); var b: Barricade = Barricade.all[1]; Save.d.res.wood = 8; b.build(); p.global_position = G.station.snap(b._pt.global_position); G.hud.visible = true; G.cam.release(0.01); for k in 4: put("walker", b.global_position + b.global_basis * Vector3(-4.0, 0, k * 0.7 - 1), b.global_basis * Vector3(1, 0, 0), true)
	await wait(1.0); p.hide_(true); await wait(4.0); await snap("r_tear"); get_tree().quit()

## Plays the endless line on and on, taking the first upgrade offered, until the run ends.
var _busy := false; var _t0 := 0.0
func endless_() -> void:
	Inp.bot = true; Inp.mouse_aim = false; Save.d = Save.fresh(); _rookie = OS.has_environment("ROOKIE"); mode = "wait"; await wait(0.5); Run.start()
	if idx > 0: Run.seed_ = idx
	Run.stop = int(OS.get_environment("STOP")); await G.main.endless(); _log_stop(); mode = "play"
func _log_stop() -> void:
	var d := Run.def; _t0 = t; print("MEM %.0f MB  objects %d  nodes %d  orphans %d" % [Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6, Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)]); print("STOP %d %s goal=%s night=%s boss=%s diff=%.2f mods=%s hp=%s kits=%d" % [Run.stop + 1, d.level, d.goal, d.night, d.boss, d.diff, d.mods, Run.cars.map(func(c): return roundi(c * 100)), Run.dressed.size()])
func _next() -> void:
	if _busy: return
	_busy = true; var m := G.mission; var won: bool = m.phase == Mission.P.DONE
	print("ENDED stop=%d won=%s t=%.0f kills=%d heads=%d train=%d%% score=%d rank=%.2f" % [Run.stop, won, t - _t0, m.kills, m.heads, 100 * G.train.hp() / G.train.max_hp(), Run.score, G.director.rank])
	if not won: print("RUN OVER at stop %d score %d kills %d perks %s best %s" % [Run.stop, Run.score, Run.kills, Run.perks, Save.d.best]); get_tree().quit(); return
	var o := Run.offer(); print("PERK ", o[0], " of ", o); Run.take(o[0]); mode = "wait"; await G.main.endless(); t = 21; last = -1; _log_stop(); mode = "play"; _busy = false
## Builds many stops and checks each one can actually be played: three jobs in reach, packs, cover and barricade spots.
func gen() -> void:
	Inp.bot = true; Save.d = Save.fresh(); mode = "wait"; await wait(0.3); Run.start(); Run.seed_ = 4242
	var wrong := 0; var pics := DisplayServer.get_name() != "headless"; var from := idx
	for i in (6 if pics else 10):
		Run.stop = from + i; var d := Run.make(); await G.main.play(d, -1); var m := G.mission; m._control(); await get_tree().physics_frame; await get_tree().physics_frame; var far := 0; var me := G.station.snap(G.player.global_position)
		for c in m.cans:
			var q := NavigationServer3D.map_get_path(G.station.get_world_3d().navigation_map, me, G.station.snap(c.global_position), true)
			if q.is_empty() or G.flat_dist(q[-1], c.global_position) > 3.0: far += 1
		var near := INF
		for z in Zombie.all: near = minf(near, G.flat_dist(z.global_position, Run.step()))
		var tr := INF
		for c in m.cans: tr = minf(tr, Run._track_d(c.global_position))
		if d.goal != "logs": near = minf(near, 99.0 if tr > 5.5 else -tr)
		for q in Run.dressed: if Run._track_d(q.global_position) < 5.0: near = -99.0
		var ok_: bool = near > 11.0 and m.cans.size() == 3 and far == 0 and Zombie.all.size() >= 4 and Run.dressed.size() >= 4 and Barricade.all.size() >= 2
		wrong += int(not ok_); print("%s near=%.0f stop %d %s %s jobs=%d unreachable=%d zombies=%d kits=%d bars=%d crates=%d night=%s diff=%.2f mods=%s" % ["OK  " if ok_ else "BAD ", near, Run.stop + 1, d.level, d.goal, m.cans.size(), far, Zombie.all.size(), Run.dressed.size(), Barricade.all.size(), Point.all.filter(func(p): return p.icon == "wooden-crate").size(), d.night, d.diff, d.mods])
		if pics: G.director.ambient = false; G.main.clean = true; G.cam.shot(Vector3(-46, 38, 0), Vector3(-2, 0, 0), 62); G.cam.cut(); await wait(0.5); await snap("g%02d" % i); G.main.clean = false; G.cam.release(0.01)
	print("GEN BAD ", wrong); get_tree().quit(wrong)

## Measures how the survivor moves: how far planted feet slide, how evenly the body travels on screen, and pictures of each move.
var _f := {}; var _rows: Array = []; var _rec := false
func _track(p: Player) -> void:
	if not _rec: return
	var now := Time.get_ticks_usec() / 1e6; var sk := p._bones; var row := {"t": now, "c": sk.global_transform * sk.get_bone_global_pose(sk.find_bone("mixamorig_Hips")).origin, "yaw": p.model.global_rotation.y}
	for s in ["Left", "Right"]: row[s] = sk.global_transform * sk.get_bone_global_pose(sk.find_bone("mixamorig_" + s + "Foot")).origin
	_rows.append(row)
func _report(name_: String) -> void:
	var slide := 0.0; var n := 0; var jit := 0.0; var jn := 0; var ys := {"Left": INF, "Right": INF}; var spd := 0.0
	for r in _rows: for s in ys: ys[s] = minf(ys[s], r[s].y)
	for i in range(1, _rows.size()):
		var a: Dictionary = _rows[i - 1]; var b: Dictionary = _rows[i]; var dt: float = b.t - a.t
		if dt < 0.002 or dt > 0.05: continue
		var v: float = G.flat_dist(a.c, b.c) / dt; spd += v
		if i > 1: var z: Dictionary = _rows[i - 2]; var v0: float = G.flat_dist(z.c, a.c) / maxf(a.t - z.t, 0.002); jit += absf(v - v0); jn += 1
		for s in ys: if a[s].y < ys[s] + 0.035 and b[s].y < ys[s] + 0.035: slide += G.flat_dist(a[s], b[s]) / dt; n += 1
	var top := 0.0; var worst := ""
	for i in range(1, _rows.size()):
		for q in ys:
			var dd := (_rows[i][q] as Vector3).distance_to(_rows[i - 1][q]); var vv: float = dd / maxf(_rows[i].t - _rows[i - 1].t, 0.004)
			if vv > top: top = vv; worst = "%s frame %d dt %.3f moved %.2f" % [q, i, _rows[i].t - _rows[i - 1].t, dd]
	print("   fastest foot %.1f m/s (%s)" % [top, worst]); print("MOVE %-10s body %.2f m/s  planted foot slides %.2f m/s  frame-to-frame speed jitter %.2f m/s  frames %d" % [name_, spd / maxi(jn, 1), slide / maxi(n, 1), jit / maxi(jn, 1), _rows.size()]); _rows.clear()
func move_() -> void:
	var p := await stage_(); p._bones.skeleton_updated.connect(_track.bind(p)); var set_: Array = [["idle", Vector2.ZERO, Vector2.ZERO, false], ["walk", Vector2(0, 0.4), Vector2.ZERO, false], ["run", Vector2(0, 1), Vector2.ZERO, false], ["sprint", Vector2(0, 1), Vector2.ZERO, true], ["aim_fwd", Vector2(0, 1), Vector2(0, 1), false], ["aim_back", Vector2(0, -1), Vector2(0, 1), false], ["aim_left", Vector2(-1, 0), Vector2(0, 1), false], ["aim_diag", Vector2(0.7, -0.7), Vector2(0, 1), false]]
	for m in set_:
		Inp.clear(); p.global_position = Vector3(-9.5, 0, 4); p.velocity = Vector3.ZERO; await wait(0.5); Inp.t_move = m[1]; Inp.t_aim = m[2]; Inp.t_sprint = m[3]; await wait(0.6); _rec = true; await wait(1.1); _rec = false; _report(m[0])
	for m in set_:
		Inp.clear(); p.global_position = Vector3(-9.5, 0, 4); p.velocity = Vector3.ZERO; await wait(0.5); Inp.t_move = m[1]; Inp.t_aim = m[2]; Inp.t_sprint = m[3]; await wait(0.5)
		for i in 8: await cell(p.global_position, G.cam.flat_forward() * 0.6 + G.cam.flat_forward().cross(Vector3.UP) * 3.2 + Vector3.UP * 0.4); await wait(0.03)
	sheet_("mv_cycle", 8)
	for m in [["turn", Vector2(0, 1), Vector2(0, -1)], ["stop", Vector2(0, 1), Vector2.ZERO], ["start", Vector2.ZERO, Vector2(0, 1)], ["spin", Vector2.ZERO, Vector2.ZERO]]:
		Inp.clear(); p.global_position = Vector3(-9.5, 0, 4); p.velocity = Vector3.ZERO; Inp.t_aim = Vector2(0, 1) if m[0] == "spin" else Vector2.ZERO; await wait(0.4); Inp.t_move = m[1]; await wait(0.7); Inp.t_move = m[2]; if m[0] == "spin": Inp.t_aim = Vector2(1, 0)
		_rec = true
		for i in 8: await cell(p.global_position, G.cam.flat_forward() * 0.6 + G.cam.flat_forward().cross(Vector3.UP) * 3.2 + Vector3.UP * 0.4); await wait(0.02)
		_rec = false; _report(m[0])
	sheet_("mv_change", 8)
	for side in [1.0, -1.0]:
		Inp.clear(); p.global_position = Vector3(-9.5, 0, 4); await wait(0.4); Inp.t_move = Vector2(0, 1); await wait(0.7); Inp.t_move = Vector2.ZERO
		for i in 8: await cell(p.global_position + Vector3.DOWN * 0.65, G.cam.flat_forward().cross(Vector3.UP) * 2.2 * side + G.cam.flat_forward() * 0.5 + Vector3.DOWN * 0.45, 30); await wait(0.01)
	sheet_("mv_feet", 8); get_tree().quit()

## Saving a run between stops, closing the game and picking it up again.
func resume_() -> void:
	Inp.bot = true; Save.d = Save.fresh(); mode = "wait"; await wait(0.3); await G.main.endless(true); G.mission._control(); var first: Dictionary = Run.def.duplicate(); Save.d = Save._read(Save.PATH, {}); G.main.pause(); await wait(0.2); await snap("e_pause")
	Run.on = false; await G.main.to_menu(); ok(Run.saved(), "a run is saved as soon as it starts"); G.main.menu.endless_intro(); await wait(0.3); await snap("e_intro"); await G.main.carry_on(); await wait(0.2); ok(Run.on and Run.stop == 0 and Run.def.title == first.title and Run.def.goal == first.goal and Run.def.level == first.level, "it resumes at the same stop: %s" % Run.def.title)
	G.mission._control(); G.mission.kills = 40; G.train.cars[2].hp = G.train.cars[2].max_hp * 0.4; G.mission._done(); await wait(0.6); ok(G.main.state == G.main.RESULT and Run.stop == 1, "clearing a stop moves the run on"); await snap("e_between"); ok(absf(Run.cars[2] - 0.7) < 0.02, "damage carries over, part repaired (%.2f)" % Run.cars[2])
	var sc := Run.score; Save.store(); Save.d = Save._read(Save.PATH, {}); Run.on = false; await G.main.to_menu(); await G.main.carry_on(); await wait(0.3); ok(Run.stop == 1 and Run.score == sc and G.main.state == G.main.RESULT, "closing before choosing keeps the choice"); Run.take("plate"); await G.main.endless(); ok(Run.n("plate") == 1 and absf(G.train.cars[2].hp / G.train.cars[2].max_hp - 0.7) < 0.02, "upgrade and damage are in the next stop")
	var am: int = Save.d.res.ammo; var bm: int = Save.d.bombs
	for q in 3: Run.on = false; Run.restore(); Run.keep(false)
	ok(int(Save.d.res.ammo) == am and int(Save.d.bombs) == bm, "reopening a run gives nothing extra (ammo %d, bombs %d)" % [am, bm])
	G.mission._control(); G.player.hurt(99999, Vector3.BACK, 1); await wait(2.4); await snap("e_over"); ok(not Run.saved() and int(Save.d.best.score) == sc, "a lost run is over and its score is kept")
	Run.dressed.clear(); var kit := Node3D.new(); G.station.add_child(kit); Run.dressed.append(kit); G.station.id = Defs.M[0].level; await G.main.begin(0); ok(not is_instance_valid(kit), "cover from a run is gone even in the same place"); print("   on ", Run.on, " plate ", Run.n("plate"), " kit left ", Run.dressed.filter(func(q): return is_instance_valid(q) and q.is_inside_tree()).map(func(q): return [q.name, q.is_queued_for_deletion()])); ok(not Run.on and Run.n("plate") == 0 and Run.dressed.filter(func(q): return is_instance_valid(q) and q.is_inside_tree()).is_empty() , "the campaign is untouched by the run"); print("BAD ", bad); get_tree().quit()

## Guns, pipe bombs, medals, keys and the daily run: one check each.
func kit() -> void:
	var p := await stage_(); G.hud.visible = true; var b := G.station.snap(Vector3(-11, 0, 4)); p.global_position = b; Save.d.stat = {}; Save.d.feats = []; Coach.reset()
	for d in Defs.W:
		Save.d.loadout[d.slot] = d.id; Save.d.guns = Defs.W.map(func(g): return g.id); await clear_()
		for g in p._guns: g.queue_free()
		p._guns.clear(); for i in 3: p._guns.append(Player.gun(Save.d.loadout[i], p))
		p.switch(d.slot); p.mags[d.slot] = p.mag(d.slot); p._show() if p.has_method("_show") else null; await wait(0.8); var m0: int = p.mags[d.slot]; Inp.t_aim = Vector2(0, 1); Inp.t_fire = true; await wait(0.5); await cell(p.global_position, p.global_basis * Vector3(2.4, 0.35, 1.8)); await wait(0.1); Inp.clear(); ok(p.mags[d.slot] < m0 and p.def().id == d.id, "%s fires (%d of %d left)" % [d.name, p.mags[d.slot], m0]); await cell(p.global_position, p.global_basis * Vector3(-2.4, 0.35, 1.8)); G.cam.release(0.01)
	sheet_("k_guns", 7); await clear_()
	Save.d.loadout[0] = "rifle"; p.switch(0); p.mags[0] = 8; p.global_position = b; p.aim = Vector3(0, 0, -1); await wait(0.6); var zs := []; for i in 5: var z := put("walker", b + Vector3(0, 0, -4 - i * 1.2), Vector3(0, 0, -1)); z.set_physics_process(false); z.hp = 1000; z.max_hp = 1000; z.global_position = b + Vector3(0, 0, -4 - i * 1.2); zs.append(z)
	p._bullet(Vector3(0, 0, -1), p.def(), p.global_position + Vector3.UP * 1.4); ok(zs.filter(func(z): return z.hp < 1000).size() == 4, "a rifle round goes through four, not five (%d)" % zs.filter(func(z): return z.hp < 1000).size()); await clear_()
	Save.d.loadout[0] = "ar"; p.switch(0); Save.d.bombs = 2; p.global_position = b; zs = []; for i in 6: zs.append(put("walker", b + Vector3(i * 1.4 - 3.5, 0, -14), Vector3(0, 0, 1)))
	var br := put("brute", b + Vector3(5, 0, -14), Vector3(0, 0, 1)); Bomb.throw(b + Vector3.UP * 1.7, G.station.snap(b + Vector3(0, 0, -9))); await wait(0.25); await snap("k_throw"); while Bomb.live == null or Bomb.live.fuse > 0.2: await get_tree().physics_frame
	var at := Bomb.live.global_position if Bomb.live else Vector3.ZERO; var near := zs.filter(func(z): return is_instance_valid(z) and G.flat_dist(z.global_position, at) < 3.0).size(); ok(near >= 5, "walkers run to the noise (%d of 6)" % near); await snap("k_lure")
	while Bomb.live: await get_tree().physics_frame
	for i in 5: await snap("k_boom%d" % i); await wait(0.12)
	var left := zs.filter(func(z): return is_instance_valid(z) and z.alive()).size(); ok(left <= 1, "the blast clears them (%d left)" % left); ok(Feats.val("bombed") >= 5 and Feats.val("blast") >= 5, "bomb kills are counted"); await clear_()
	p.global_position = b; Inp.q["bomb"] = true; await wait(0.15); ok(Save.d.bombs == 1 and p._tossed > 0, "the bomb button throws one"); await wait(4.5)
	var sc: int = Save.d.res.scrap; Save.d.stat.kills = 99; Save.d.feats = []; Feats.add("kills"); ok(Feats.has("k1") and Save.d.res.scrap == sc + 20, "a medal pays once"); Feats.add("kills"); ok(Save.d.res.scrap == sc + 20, "and only once"); await wait(0.8); await snap("k_medal")
	Inp.bind("bomb", KEY_F); ok(Inp.key("bomb") == KEY_F and Inp.key("melee") == KEY_G, "binding a taken key swaps the two"); Save.d.keys = {}; Inp.keys(); ok(Inp.key("bomb") == KEY_G, "default keys come back")
	for l in 3: Save.d.set.level = l; p.hp = 1000; p.max_hp = 9999; p._safe = 0; p.hurt(10, Vector3.BACK, 0); print("   level ", l, " a 10 point hit takes ", 1000 - p.hp)
	Save.d.set.level = 1; Run.start("2026-01-01"); var s1 := Run.seed_; var o1 := Run.offer(); var d1 := Run.make(); Run.start("2026-01-01"); ok(Run.seed_ == s1 and Run.offer() == o1 and Run.offer() == o1 and Run.make().level == d1.level, "the daily run is the same every time, and so is its choice"); Run.start("2026-01-02"); ok(Run.seed_ != s1, "another day, another line"); Run.on = false
	print("BAD ", bad); get_tree().quit(bad)
func pages() -> void:
	Save.d = Save.fresh(); for k in Save.d.res: Save.d.res[k] = 90
	Save.d.level = 6; Save.d.stat = {"kills": 640, "heads": 71, "stops": 6}; Save.d.feats = ["k1", "h1"]; Save.d.guns.append("smg"); while G.main.state != G.main.MENU: await wait(0.2)
	await wait(1.0); await snap("g_title")
	for k in ["armory", "workshop", "record", "skills", "missions", "endless_intro"]: G.main.menu.call(k); await wait(0.4); await snap("g_" + k)
	G.main.menu.settings("title"); await wait(0.3); await snap("g_settings"); G.main.menu.binds("title"); await wait(0.3); await snap("g_binds"); get_tree().quit()
## An explosion in even time steps. Run with --fixed-fps 60, or saving the pictures eats the time in between.
func boom() -> void:
	var p := await stage_(); var b := G.station.snap(Vector3(-11, 0, 4)); p.global_position = b; await wait(0.6); Fx.explosion(b + Vector3(3, 0.4, -3), 5.0)
	for i in 9: await wait([0.03, 0.07, 0.1, 0.15, 0.2, 0.25, 0.3, 0.3, 0.3][i]); await snap("x%d" % i)
	get_tree().quit()

## Staged but real moments for the store page: --bot=store:<mission>
func store_() -> void:
	Inp.bot = true; Inp.mouse_aim = false; Save.d = Save.fresh(); Save.d.level = 7; Save.d.xp = 120; Save.d.set.tips = false; Save.d.set.quality = 2; G.main.quality(); Save.d.res = {"fuel": 0, "scrap": 84, "wood": 22, "food": 5, "medicine": 4, "ammo": 236, "parts": 7, "rare": 1}; Save.d.loadout = [["ar", "shotgun", "pistol"], ["smg", "lmg", "revolver"], ["rifle", "shotgun", "revolver"]][idx % 3]
	if idx == 9: await wait(2.0); G.main.menu.visible = false; await wait(0.3); await snap("st_title"); get_tree().quit(); return
	await G.main.begin(idx); G.mission._control(); G.hud.reset(); G.cam.release(0.01); G.director.ambient = false; var p := G.player; p.global_position = G.station.snap(Vector3(-9, 0, 2)); p.max_hp = 130; p.hp = 118; await clear_()
	for i in 13: put(["walker", "walker", "runner", "walker", "brute", "walker", "spitter"][i % 7], p.global_position + Vector3(randf_range(-7, 6), 0, randf_range(6, 14)), Vector3(0, 0, -1), true)
	G.cam.cut(); if idx % 3 == 1: p.switch(1); p.mags[1] = p.mag(1)
	await wait(1.0); Inp.t_fire = true; var tw := 0
	for i in 5:
		p.hp = 118 - i * 7; p._safe = 9.0; var near: Zombie = null
		for z in Zombie.all: if near == null or G.flat_dist(z.global_position, p.global_position) < G.flat_dist(near.global_position, p.global_position): near = z
		if near: Inp.t_aim = _stick(G.flat(near.global_position - p.global_position).normalized())
		if i == 2: Bomb.throw(p.global_position + Vector3.UP * 1.7, G.station.snap(p.global_position + Vector3(1, 0, 9)))
		await wait(0.45); await snap("st%d_%d" % [idx, i])
	while Bomb.live: await get_tree().physics_frame
	await wait(0.12); await snap("st%d_b" % idx); get_tree().quit()
