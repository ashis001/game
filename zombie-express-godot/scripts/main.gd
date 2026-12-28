extends Node3D
enum { LOADING, MENU, PLAYING, PAUSED, RESULT }
var state := LOADING; var clean := false; var menu: Menu; var _stop := 0.0; var _grade: ShaderMaterial; var _load: Control
func _ready() -> void:
	G.main = self; process_mode = PROCESS_MODE_ALWAYS; Inp.setup(); window(); _ui(); await get_tree().process_frame; await get_tree().process_frame
	add_child(Fx.new()); _pausable(get_child(-1)); G.cam = CamRig.new(); add_child(G.cam); _pausable(G.cam)
	get_window().size_changed.connect(quality); await to_menu()
	for a in OS.get_cmdline_user_args(): if a.begins_with("--bot") and ResourceLoader.exists("res://tools/bot.gd"): var b = load("res://tools/bot.gd").new(); b.arg = a; Save.PATH = "user://bot_%d.json" % OS.get_process_id(); add_child(b)
func _pausable(n: Node) -> void: n.process_mode = PROCESS_MODE_PAUSABLE
func _ui() -> void:
	var bb := CanvasLayer.new(); bb.layer = 1; add_child(bb); var r := ColorRect.new(); r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; _grade = ShaderMaterial.new(); _grade.shader = preload("res://shaders/grade.gdshader"); r.material = _grade; bb.add_child(r); bb.name = "Grade"
	var l := CanvasLayer.new(); l.layer = 10; add_child(l); G.hud = Hud.new(); G.hud.grade = _grade; l.add_child(G.hud); menu = Menu.new(); l.add_child(menu)
	_load = LoadCard.new(); l.add_child(_load)
## Travels to another place: shows the loading card, builds the level and its navigation, then uncovers it.
func go_to(id: String, fresh := false) -> void:
	if G.station and G.station.id == id and not fresh: return
	state = LOADING; menu.close(); _load.open(id); Sfx.intensity = 0; get_tree().paused = false; Engine.time_scale = 1
	for i in 3: await get_tree().process_frame
	if G.run: remove_child(G.run); G.run.queue_free(); G.run = null
	G.mission = null; G.player = null; G.director = null; G.train = null; Zombie.all.clear(); Point.all.clear(); G.cam.follow = null
	if G.station: remove_child(G.station); G.station.queue_free(); G.station = null; await get_tree().process_frame
	G.station = Station.new(); G.station.id = id; add_child(G.station); _pausable(G.station); _world(false); quality()
	await get_tree().physics_frame; await get_tree().physics_frame
	Run.dressed.clear()      # they went with the old station
	if Run.on: Run.dress(); await get_tree().physics_frame; await get_tree().physics_frame
	var map := get_world_3d().navigation_map; G.station.bake(); var it := NavigationServer3D.map_get_iteration_id(map)
	for i in 180:
		await get_tree().physics_frame
		if i > 3 and NavigationServer3D.map_get_iteration_id(map) > it and NavigationServer3D.map_get_closest_point(map, G.station.yard).distance_to(G.station.yard) < 2.5: break
	_load.shut()
## Fresh train (and, in a mission, everything else); the place itself stays.
func _world(night: bool) -> void:
	if G.run: remove_child(G.run); G.run.queue_free()
	G.mission = null; G.player = null; G.director = null; Zombie.all.clear(); Point.all.clear(); G.run = Node3D.new(); add_child(G.run); _pausable(G.run); G.station.set_time(night)
	var e: Dictionary = G.station.env_def; _grade.set_shader_parameter("vignette", e.vignette); _grade.set_shader_parameter("shadows_tone", Vector3(e.shadowsTone[0], e.shadowsTone[1], e.shadowsTone[2])); _grade.set_shader_parameter("highlights_tone", Vector3(e.highlightsTone[0], e.highlightsTone[1], e.highlightsTone[2]))
	G.train = Train.new(); G.run.add_child(G.train); G.train.distance = G.station.L.track.stop; G.train.place()
func to_menu() -> void:
	if Run.on: Run.quit()
	var nm: Dictionary = Defs.M[mini(Save.d.next, Defs.M.size() - 1)]; await go_to(nm.level, not Run.dressed.is_empty())
	for k in Run.dressed: if is_instance_valid(k): k.queue_free()
	Run.dressed.clear()
	get_tree().paused = false; Engine.time_scale = 1; Inp.clear(); _world(nm.night); G.hud.reset(); Sfx.intensity = 0; Sfx.music("menu"); G.cam.release(0.01); G.cam.menu = true; G.cam.cine = false; G.cam.follow = G.train.cars[0]; G.cam.cut(); Fx.warm(); _hero(); state = MENU; menu.title()
## The survivor waits beside the engine on the title screen.
func _hero() -> void:
	var h := Player.actor(G.run); Anim.new(h).loop("Idle_Gun"); var c := G.cam.camera.global_transform; var p := Vector3.ZERO; var map := get_world_3d().navigation_map
	for o in [Vector2(4.4, 1.5), Vector2(4.4, 1.0), Vector2(4.6, 2.0), Vector2(5.2, 1.6), Vector2(3.8, 1.2), Vector2(5.8, 2.2)]:      # first clear spot beside the frame's centre
		p = c.origin - G.flat(c.basis.z).normalized() * o.x + G.flat(c.basis.x).normalized() * o.y; p.y = 0
		if G.flat_dist(NavigationServer3D.map_get_closest_point(map, p), p) < 0.15: break
	p.y = G.ground_y(get_world_3d(), Vector3(p.x, 0.3, p.z)); h.global_position = p
	var f := G.flat(c.origin - p).normalized().rotated(Vector3.UP, 0.55); h.rotation.y = atan2(f.x, f.z); h.get_meta("hold").aim_dir = f
func begin(i: int) -> void: Run.on = false; await play(Defs.M[i], i)
## The endless line: a fresh run, or the next stop of the current one.
func endless(new := false, day := "") -> void:
	if new:
		if day != "" and Save.d.stat.get("day", "") != day: Save.d.stat["day"] = day; Feats.add("days")
		Run.start(day)
	Run.keep(false); await play(Run.make(), -1)
func carry_on() -> void:
	if Run.restore(): state = RESULT; menu.between()
	else: await endless()
func play(d: Dictionary, i: int) -> void:
	await go_to(d.level, Run.on or not Run.dressed.is_empty())
	get_tree().paused = false; Engine.time_scale = 1; Inp.clear(); menu.close(); G.hud.reset(); Fx.warm(); Sfx.music("stage"); _world(d.night); G.cam.menu = false; state = PLAYING
	G.player = Player.new(); G.run.add_child(G.player); G.cam.release(0.01); G.director = Director.new(); G.run.add_child(G.director); G.mission = Mission.new(); G.run.add_child(G.mission); G.mission.begin(d, i); _cursor()
func _cursor() -> void: Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if state == PLAYING and Inp.mouse_aim else Input.MOUSE_MODE_VISIBLE
func pause() -> void: state = PAUSED; get_tree().paused = true; menu.pause()
func resume() -> void: menu.close(); Inp.clear(); get_tree().paused = false; state = PLAYING; _cursor()
func ended(won: bool, why: String, bonus: int) -> void:
	var run := G.run; state = RESULT; if won and G.mission.def.goal == "beacon": G.hud.fade = 0.75
	else: Sfx.calm()
	Sfx.intensity = 0; Sfx.ui("victory" if won else "defeat"); Save.store()
	if not won: await get_tree().create_timer(1.6).timeout
	if G.run != run or state != RESULT: return
	if won and G.mission.def.goal == "beacon": menu.credits(func(): menu.result(won, why, bonus))
	else: menu.result(won, why, bonus)
func hit_stop(t: float, k := 0.08) -> void:
	if _stop > 0.2 and t < _stop: return      # a short jolt never cuts a slow-motion moment off
	_stop = t; Engine.time_scale = k
func _process(dt: float) -> void:
	_adapt(dt)
	if _stop > 0:
		_stop -= dt / maxf(Engine.time_scale, 0.01)
		if _stop <= 0: Engine.time_scale = 1.0
func _input(e: InputEvent) -> void:
	var was := Inp.mouse_aim; Inp.note(e)
	if was != Inp.mouse_aim: _cursor()
func _physics_process(_d: float) -> void:
	if not Inp.hit("pause"): return
	if state == PAUSED: resume()
	elif state == PLAYING: pause()
func _notification(w: int) -> void:
	if w in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST] and state != LOADING and not Inp.bot: Save.store()      # a phone may never come back to us
	if w in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED] and state == PLAYING and not Inp.bot and G.player and not G.player.hidden_: pause()
	if w == NOTIFICATION_WM_GO_BACK_REQUEST:      # the phone's back button
		if state == PLAYING: pause()
		elif state == PAUSED: resume()
		elif state == MENU:
			if menu.at_title: get_tree().quit()
			else: menu.title()
func window() -> void:
	if OS.get_cmdline_user_args().is_empty(): Engine.max_fps = int(Save.d.set.fps)
	if not OS.has_feature("mobile") and DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().is_empty(): DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if Save.d.set.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
## Trades sharpness for speed while playing: down a step when frames run late, back up only after a long smooth stretch.
var _base := 1.0; var _dyn := 1.0; var _ad := 0.0; var _an := 0; var _good := 0
func _adapt(dt: float) -> void:
	if state != PLAYING or Inp.bot or Engine.time_scale < 1.0: _ad = 0; _an = 0; return
	if not Save.d.set.adapt:
		if _dyn < 1.0: _dyn = 1.0; get_viewport().scaling_3d_scale = _base
		return
	_ad += dt; _an += 1
	if _ad < 1.5: return
	var fps := _an / _ad; var cap := float(Save.d.set.fps); var goal := minf(cap if cap > 0 else 60.0, maxf(DisplayServer.screen_get_refresh_rate(), 60.0) if cap > 60 else 60.0); _ad = 0; _an = 0; var was := _dyn
	if fps < goal * 0.86: _dyn = maxf(0.62, _dyn - 0.09); _good = 0
	elif fps > goal * 0.96: _good += 1; if _good >= 6: _good = 0; _dyn = minf(1.0, _dyn + 0.05)
	if was != _dyn: get_viewport().scaling_3d_scale = _base * _dyn
func quality() -> void:
	var q: int = Save.d.set.quality; var v := get_viewport(); var phone := OS.has_feature("mobile")
	v.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_2X][q]
	var k := clampf([620.0, 720.0, 1000.0][q] / maxf(DisplayServer.window_get_size().y, 1), 0.35, 1.0); _base = k; v.scaling_3d_scale = k * _dyn
	v.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR if k >= 1 or phone else Viewport.SCALING_3D_MODE_METALFX_SPATIAL if RenderingServer.get_current_rendering_driver_name() == "metal" else Viewport.SCALING_3D_MODE_FSR
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096][q] if not phone else [1024, 2048, 2048][q], true); RenderingServer.directional_soft_shadow_filter_set_quality([RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_LOW][q]); G.station.quality(q)
func _grade_rect(on: bool) -> void: get_node("Grade").visible = on
