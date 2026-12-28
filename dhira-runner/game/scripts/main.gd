extends Node3D
## Dhira: Honey Run. Dhira borrows a honeycomb, the bees want it back, and the forest is full of surprises.
const G := 30.0; const JUMP := 11.4; const SAVE := "user://honey_run.cfg"
var world := World.new(); var course := Course.new(); var hero := Hero.new(); var bees := Bees.new(); var hud := Hud.new(); var cam := Camera3D.new(); var mode := "title"; var t := 0.0
var x := 0.0; var y := 0.0; var z := 0.0; var vy := 0.0; var speed := 0.0; var ground := true; var jumps := 0; var slide := 0.0; var safe := 0.0; var danger := 0.0; var honey := 0; var best := 0.0; var total := 0; var chain := 0; var chain_t := 0.0
var power := ""; var power_t := 0.0; var fly := {}; var swing := {}; var shake := 0.0; var place := ""; var step_t := 0.0; var cam_y := 0.0; var intro: Node3D; var wait_jump := 0.0; var zoom := 0.0; var pet: Node3D; var crumbs := []; var music: AudioStreamPlayer; var birds: AudioStreamPlayer; var crickets: AudioStreamPlayer; var rain: AudioStreamPlayer
var bot := false; var chase := 0.0; var photo := PackedFloat64Array(); var dull := 999.0; var shots := []; var till := 0.0; var log_ := false; var start := 0.0; var stats := {}; var touch := {}; var told := {}
func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a == "bot": bot = true
		if a.begins_with("shots="): for s in a.substr(6).split(","): shots.append(float(s))
		if a.begins_with("long="): Places.LONG = float(a.substr(5)) # shorter places, for films only
		if a.begins_with("photo="): photo = a.substr(6).split_floats(",") # cover pictures: distance, look ahead, height, turn of the face, bees
		if a.begins_with("bees="): chase = float(a.substr(5)) # the swarm stays at least this near, for films
		if a.begins_with("dull="): dull = float(a.substr(5))
		if a.begins_with("till="): till = float(a.substr(5))
		if a.begins_with("from="): start = float(a.substr(5))
		if a.begins_with("seed="): course.rng.seed = int(a.substr(5)); world.rng.seed = int(a.substr(5))
	if not bot: course.rng.randomize()
	get_tree().quit_on_go_back = false; Sound.root = self; var c := Web.read(SAVE); best = c.get_value("run", "best", 0.0); total = c.get_value("run", "honey", 0)
	add_child(world); course.world = world; add_child(course); add_child(hero); add_child(bees); add_child(hud); cam.fov = 42; cam.far = 700; cam.near = 0.3; add_child(cam); cam.current = true; hud.pressed.connect(_button); Web.hold.connect(_hold)
	music = _loop("music", -13.0); birds = _loop("birds", -14.0); crickets = _loop("crickets", -60.0); rain = _loop("rain", -60.0)
	x = start; for r in world.rows: r.x += start
	course.next = start + 34.0; if start > 0.0: course.n = 12
	_stage(); y = World.h(x); cam_y = y; course.fill(x + 95.0); world.grow(Vector3(x, y + 3, 10), Vector3(x, y, 0), 0.0); bees.jump_to(bees.goal); _camera(1.0)
func _loop(n: String, db: float) -> AudioStreamPlayer: var p := AudioStreamPlayer.new(); p.stream = Sound.loop(n); p.volume_db = db; p.process_mode = Node.PROCESS_MODE_ALWAYS; add_child(p); p.play(); return p
func _stage() -> void: # the first picture: a bough with honeycombs over Dhira's head
	intro = Node3D.new(); add_child(intro); intro.position = Vector3(start + 1.0, World.h(start + 1.0), 0)
	var tr := Art.piece("banyan", 11.0, {"sway": 0.10, "shadow": true}); tr.position = Vector3(-1.0, -0.1, -3.2); intro.add_child(tr)
	for i in 3: var c := Art.piece("combs", 1.75, {"tint": Color.WHITE.darkened(i * 0.2), "shadow": i == 0}); c.position = Vector3(0.15 * i + 0.3, 2.05, 0.1 - i * 0.28); intro.add_child(c)
	bees.goal = Vector3(start + 1.6, World.h(start) + 2.9, 0.2); bees.spread = 0.62; hero.face = 0.55
func _button(n: String) -> void:
	if n == "again": Web.ad(false, again)
	if n == "pause": rest(not get_tree().paused)
func rest(on: bool) -> void:
	if mode != "run" and on: return
	if on != get_tree().paused: Web.play(not on)
	get_tree().paused = on; hud.paused_l.visible = on
func _hold() -> void: rest(true)
func again() -> void: Sound.root = null; get_tree().paused = false; Fresh.quick = true; get_tree().reload_current_scene()
class Fresh:
	static var quick := false
func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_PAUSED or w == NOTIFICATION_APPLICATION_FOCUS_OUT: if not bot and is_inside_tree(): rest(true)
	if w == NOTIFICATION_WM_GO_BACK_REQUEST:
		if mode == "run" and not get_tree().paused: rest(true)
		else: get_tree().quit()
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			touch[e.index] = [e.position, false]
			if mode == "title": go(); touch[e.index][1] = true
		elif touch.has(e.index):
			if not touch[e.index][1]: jump()
			touch.erase(e.index)
	elif e is InputEventScreenDrag:
		if not touch.has(e.index) or touch[e.index][1]: return
		var d: Vector2 = e.position - touch[e.index][0]
		if d.length() < 42.0: return
		touch[e.index][1] = true
		if absf(d.x) > absf(d.y) * 1.1:
			if d.x > 0: hit()
		elif d.y > 0: duck()
		else: jump()
	elif e is InputEventKey and e.pressed and not e.echo:
		if mode == "title" and e.keycode != KEY_ESCAPE: go(); return
		if mode == "over" and e.keycode in [KEY_ENTER, KEY_SPACE]: Web.ad(false, again); return
		match e.keycode:
			KEY_SPACE, KEY_UP, KEY_W: jump()
			KEY_DOWN, KEY_S: duck()
			KEY_RIGHT, KEY_D, KEY_J, KEY_ENTER: hit()
			KEY_P, KEY_ESCAPE: rest(not get_tree().paused)
func go() -> void: if mode == "title": Web.ad(true, _go)
func _go() -> void: if mode == "title": mode = "intro"; t = 0.0; hud.mode("none"); hero.set_act("reach"); Sound.play("tap")
func jump() -> void:
	if get_tree().paused: rest(false); return
	if mode != "run" or not swing.is_empty() or not fly.is_empty(): return
	if ground: vy = JUMP; ground = false; jumps = 1; slide = 0.0; hero.set_act("air"); hero.at = 0.0; Sound.play("jump", -4); dust(Vector3(x, y, 0.1), 6)
	elif jumps < 2: jumps = 2; vy = JUMP * 0.92; hero.flip = 0.0; Sound.play("flip", -4); burst("bit2", hero.position + Vector3(0, 0.8, 0), 7, 3.0, 0.17, -3.0, 0.7)
	else: wait_jump = 0.13
func duck() -> void:
	if mode != "run" or not swing.is_empty() or not fly.is_empty(): return
	if not ground: vy = minf(vy, -17.0)
	elif slide <= 0.0: Sound.play("slide", -5)
	slide = 0.72
func hit() -> void: if mode == "run" and swing.is_empty() and hero.strike < 0.0: hero.strike = 0.0; Sound.play("swish", -3)
func burst(pic: String, at: Vector3, count: int, v: float, size: float, fall: float, life: float, spread := 180.0, dir := Vector3.UP, tint := Color.WHITE) -> void:
	var p := CPUParticles3D.new(); p.one_shot = true; p.emitting = true; p.amount = count; p.lifetime = life; p.explosiveness = 1.0; p.direction = dir; p.spread = spread; p.initial_velocity_min = v * 0.4; p.initial_velocity_max = v; p.gravity = Vector3(0, fall, 0); p.angular_velocity_min = -320; p.angular_velocity_max = 320; p.angle_max = 360; p.scale_amount_min = 0.55; p.scale_amount_max = 1.2; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = 0.18
	var tx := Art.tex(pic); var q := QuadMesh.new(); q.size = Vector2(size * tx.get_width() / tx.get_height(), size) if tx.get_width() < tx.get_height() else Vector2(size, size * tx.get_height() / tx.get_width()); p.mesh = q; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_texture = tx; var g: Color = world.now.get("mul", Color.WHITE) if pic != "glow" else Color.WHITE; m.albedo_color = Color(minf(g.r, 1), minf(g.g, 1), minf(g.b, 1)) * tint; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.vertex_color_use_as_albedo = true
	if pic == "glow": m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	p.material_override = m; var r := Gradient.new(); r.colors = [Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)]; r.offsets = [0.0, 0.6, 1.0]; p.color_ramp = r; var cv := Curve.new(); cv.add_point(Vector2(0, 0.5)); cv.add_point(Vector2(0.2, 1)); cv.add_point(Vector2(1, 0.5)); p.scale_amount_curve = cv; p.position = at; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(p); p.finished.connect(p.queue_free)
func dust(at: Vector3, n := 5) -> void: burst("puff", at + Vector3(0, 0.08, 0.1), n * 2 + 1, 1.5, 0.30, 0.7, 0.42, 75.0, Vector3(-0.5, 1, 0), Color(0.93, 0.80, 0.62, 0.55))
func pop(text: String, at: Vector3, c := Color("ffd45e"), size := 72) -> void: # a word that jumps up in the world
	var l := Label3D.new(); l.text = text; l.font = hud.font; l.font_size = size; l.pixel_size = 0.0075; l.outline_size = 22; l.modulate = c; l.outline_modulate = Color("14231f"); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.position = at; add_child(l); var w := create_tween(); l.scale = Vector3.ONE * 0.4; w.tween_property(l, "scale", Vector3.ONE, 0.14).set_trans(Tween.TRANS_BACK); w.parallel().tween_property(l, "position", at + Vector3(0.8 + speed * 0.9, 1.3, 0), 0.9); w.tween_property(l, "modulate:a", 0.0, 0.2); w.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.2); w.tween_callback(l.queue_free)
func _process(dt: float) -> void:
	dt = minf(dt, 0.05); t += dt
	match mode:
		"title": hero.set_act("idle"); bees.near = 0.18
		"intro": _intro(dt)
		"run":
			if bot and _clock < dull: _bot()
			_run(dt)
		"fall": _fall(dt)
		"wet", "over": _wet(dt)
	if Fresh.quick and mode == "title": Fresh.quick = false; _go()
	hero.speed = speed; hero.vy = vy; hero.show_it(dt); hero.position = Vector3(x, y, z)
	bees.fly(dt, Vector3(speed if mode == "run" else 0.0, 0, 0)); _camera(dt); course.fill(x + 95.0); course.clear_behind(x - 22.0); world.grow(cam.position, hero.position, dt); _sounds(dt); hud.power.icon = power; hud.update(x - start, honey, danger, dt); _crumbs(dt); _test()
func _intro(dt: float) -> void:
	bees.near = 0.3
	if t > 0.45 and not hero.comb.visible: hero.comb.visible = true; Sound.play("quill", -2); burst("i_drop", hero.position + Vector3(0.3, 1.9, 0.2), 9, 2.4, 0.16, -8.0, 0.8); shake = 0.15
	if t > 0.75 and hero.act == "reach": hero.set_act("scared"); pop("!", hero.position + Vector3(0.1, 1.9, 0.3), Color("ffd45e"), 130); Sound.play("ouch", -7, 1.5); bees.near = 1.0; bees.spread = 0.9; bees.goal += Vector3(-1.2, -0.5, 0)
	if t > 1.35: hero.face = lerp_angle(hero.face, PI / 2 - 0.32, minf(1.0, dt * 14.0))
	if t > 1.5: mode = "run"; hud.mode("run"); hero.set_act("run"); speed = 4.0; danger = 0.75; Web.play(true); hud.tip("Tap to jump.  Tap again in the air to flip." if Web.fingers else "SPACE to jump.  SPACE again in the air to flip.")
func _run(dt: float) -> void:
	var d := x - start; var top := 7.9 + minf(5.0, d * 0.0034); if power == "p_mango": top *= 1.32
	speed = move_toward(speed, top, dt * (9.0 if speed < 7.0 else 3.0)); hero.face = lerp_angle(hero.face, PI / 2 - 0.32, minf(1.0, dt * 14.0)); safe = maxf(0.0, safe - dt); wait_jump = maxf(0.0, wait_jump - dt); danger = maxf(chase, danger - dt / 8.0); slide = maxf(0.0, slide - dt); chain_t -= dt; if chain_t < 0.0: chain = 0
	if power != "": power_t -= dt; hud.power.left = clampf(power_t / {"p_mango": 5.0, "p_garland": 10.0, "p_lotus": 25.0}[power], 0.0, 1.0); if power_t <= 0.0: power = ""; hud.power.left = 0.0; hero.glow(Color(1, 1, 1, 0))
	if power == "p_mango": hero.glow(Color(1.0, 0.78, 0.25, 0.22 + 0.12 * sin(t * 14.0))); step_t -= dt * 0.5; if fmod(t, 0.06) < dt: burst("bit1", hero.position + Vector3(-0.2, 0.8, 0), 1, 1.0, 0.2, -1.0, 0.5)
	if not swing.is_empty(): _swing(dt)
	elif not fly.is_empty(): _thrown(dt)
	else: _walk(dt)
	_meet(dt); if mode != "run": return
	bees.near = clampf(0.15 + danger, 0.0, 1.0); bees.spread = 1.0; bees.goal = Vector3(x - lerpf(3.7, 1.5, smoothstep(0.0, 0.8, danger)), World.h(x) + 1.7 + sin(t * 1.3) * 0.3 + maxf(0.0, y - World.h(x)) * 0.5, -0.1)
	var p := Places.at(x); if p.name != place: place = p.name; hud.say(p.name, p.say); Sound.play("place", -6)
	_teach()
func _teach() -> void: # each new thing is explained once, just before it comes
	for th in course.things:
		if not is_instance_valid(th.node) and th.kind != "gap": continue
		var far: float = th.x - x; if far < 6.0 or far > 16.0 or told.has(th.kind): continue
		var s: String = {"slide": "Swipe down to slide under" if Web.fingers else "DOWN to slide under", "gate": "Swipe right to break it with the staff" if Web.fingers else "RIGHT to break it with the staff", "gap": "Jump over the water", "elephant": "The little elephant wants to play", "boar": "A boar! Jump over", "vine": "Jump and catch the vine", "ledge": "Jump up for more honey", "hornbill": "Slide under the hornbill", "porcupine": "Careful, quills! Jump"}.get(th.kind, ""); if s != "" and start == 0.0: told[th.kind] = true; hud.tip(s, 2.4); return
func _walk(dt: float) -> void:
	x += speed * dt; var gy := World.h(x); var on_gap := world.in_gap(x); var floor_y := -99.0 if on_gap else gy
	for th in course.things: if th.kind == "ledge" and absf(x - th.x) < th.half and y >= th.y - 0.30 and vy <= 0.1: floor_y = maxf(floor_y, th.y)
	if ground and floor_y < y - 0.45: ground = false; vy = 0.0; jumps = 1; hero.set_act("air")
	if ground: y = floor_y
	else:
		vy -= G * dt; y += vy * dt
		if y <= floor_y and (vy <= 0.0) and y > floor_y - 1.1: y = floor_y; ground = true; vy = 0.0; hero.land = 0.16; Sound.play("land", -7); dust(Vector3(x, y, 0.1), 6); if wait_jump > 0.0: jump(); return
		if y < gy - 1.3: _lose("water"); return
	hero.set_act("air" if not ground else ("slide" if slide > 0.0 else "run"))
	if ground: step_t -= dt * speed
	if ground and step_t <= 0.0:
		step_t += 2.35
		if slide > 0.0: dust(Vector3(x + 0.2, y, 0.1), 3)
		else: Sound.play("step%d" % (randi() % 4), -9); dust(Vector3(x - 0.3, y, 0.1), 1)
func _swing(dt: float) -> void:
	swing.u += dt; var T: float = swing.time; var u: float = clampf(swing.u / T, 0.0, 1.0); var a := -cos(u * PI) * 0.66; var L := 5.55; var hand := Vector3(swing.at.x + sin(a) * L, swing.at.y - cos(a) * L, 0); var foot := hand - Vector3(0, 1.72, 0); var k := smoothstep(0.0, 0.14, swing.u); x = lerpf(x + speed * dt, foot.x, k); y = lerpf(y, foot.y, k); if is_instance_valid(swing.node): swing.node.rotation.z = a
	hero.tilt = a; hero.set_act("swing")
	if u >= 1.0: swing = {}; vy = 7.2; ground = false; jumps = 1; hero.set_act("air"); hero.flip = 0.0; Sound.play("flip", -3); pop("Wheee!", hero.position + Vector3(0.2, 1.9, 0.3))
func _thrown(dt: float) -> void:
	x += 10.5 * dt; var u: float = (x - fly.from) / 13.6; y = World.h(x) + 5.6 * maxf(0.0, 1.0 - pow(u * 2.0 - 1.0, 2.0)); hero.set_act("thrown" if u < 0.62 else "air"); vy = 5.0 if u < 0.5 else -6.0
	if u >= 1.0: fly = {}; ground = true; vy = 0.0; hero.land = 0.16; Sound.play("land", -4); dust(Vector3(x, y, 0.1), 12); shake = 0.12
func _meet(dt: float) -> void:
	var tall := 0.62 if hero.act == "slide" else 1.35; var strong := power == "p_mango" or not fly.is_empty() or not swing.is_empty()
	for th in course.things:
		var far: float = th.x - x; if far > 45.0 or not th.on: continue
		match th.kind:
			"drop":
				if not is_instance_valid(th.node): continue
				var p: Vector3 = th.node.position; th.node.rotation.y += dt * 3.0; var to := Vector3(x + 0.1, y + 0.8, 0) - p
				if power == "p_garland" and to.length() < 6.0: p += to.normalized() * dt * 24.0; th.node.position = p; th.x = p.x
				if absf(to.x) < 0.62 and absf(to.y) < 1.05: th.on = false; honey += 1; chain = mini(chain + 1, 7) if chain_t > 0.0 else 0; chain_t = 0.6; Sound.play("drop%d" % chain, -11); hud.bump = 1.0; burst("glow", p, 1, 0.1, 0.9, 0.0, 0.25, 180, Vector3.UP, Color(1, 0.8, 0.3)); burst("i_drop", p, 3, 2.2, 0.10, -7.0, 0.45)
			"power":
				if not is_instance_valid(th.node): continue
				th.node.rotation.y = sin(t * 2.0) * 0.5; th.node.position.y = th.y + sin(t * 3.0) * 0.12
				if absf(far) < 0.75 and absf(th.y - y - 0.7) < 1.25: th.on = false; power = th.what; power_t = {"p_mango": 5.0, "p_garland": 10.0, "p_lotus": 25.0}[power]; Sound.play("power", -4); hud.flash.color = Color(1, 0.9, 0.6, 0.28); burst("bit2", th.node.position, 14, 5.0, 0.22, -6.0, 0.8); pop({"p_mango": "Mango dash!", "p_garland": "Honey garland!", "p_lotus": "Lotus shield!"}[power], hero.position + Vector3(0.4, 2.0, 0.3)); if power != "p_mango": hero.glow(Color(1, 1, 1, 0))
			"vine":
				if th.free and not is_instance_valid(th.node): continue
				if th.free: th.node.rotation.z = -0.62 + sin(t * 1.4) * 0.05
				if th.free and far < 4.0 and far > -0.5 and not ground and y > World.h(x) - 0.6: th.free = false; ground = false; swing = {"u": 0.0, "at": th.node.position, "time": 7.0 / speed * 1.05, "node": th.node}; Sound.play("swish", -4, 0.7); hero.flip = -1.0; stats.vine = stats.get("vine", 0) + 1
			"elephant":
				if absf(far - 0.4) < 0.5 and y < World.h(x) + 1.7 and fly.is_empty(): th.node.act = "throw"; th.node.at = 0.0; th.w = -9.0; fly = {"from": x}; ground = false; Sound.play("elephant", -3); pop("Wheee!", hero.position + Vector3(0.3, 2.0, 0.3)); burst("bit2", hero.position + Vector3(0, 0.6, 0), 16, 6.0, 0.22, -6.0, 0.9); shake = 0.12; th.kind = "friend"; stats.throw_ = stats.get("throw_", 0) + 1
			"jump", "slide", "gate", "boar", "hornbill", "porcupine":
				if th.has("v") and is_instance_valid(th.node):
					if far < th.wake:
						if not th.has("awake"): th.awake = true; Sound.play({"boar": "boar", "hornbill": "hornbill", "porcupine": "quill"}[th.kind], -5)
						th.x += th.v * dt; th.node.position = Vector3(th.x, World.h(th.x) + th.get("fly", 0.0), th.node.position.z); if th.kind == "boar" and fmod(t + th.x * 0.01, 0.10) < dt: dust(th.node.position + Vector3(0.7, 0, 0.1), 2)
				if th.kind == "gate" and hero.strike > 0.04 and far > -0.4 and far < 2.3: smash(th); chain_t = 0.0; honey += 3; pop("+3", Vector3(th.x, World.h(th.x) + 2.4, 0.4)); continue
				if absf(far) > th.w + 0.24: continue
				var gy := World.h(th.x); if y + tall < gy + th.lo or y > gy + th.hi: continue
				if safe > 0.0: continue
				if strong:
					if th.kind in ["gate", "jump"]: smash(th)
					elif th.has("v"): th.v = 9.0; th.w = -9.0; pop("!", th.node.position + Vector3(0, 1.4, 0.2))
					continue
				_stumble(th); return
func smash(th: Dictionary) -> void:
	th.on = false; shake = 0.16; Sound.play("crack", -2); var at := Vector3(th.x, World.h(th.x) + 1.1, 0.2); burst("glow", at, 1, 0.1, 3.4, 0.0, 0.16); dust(at, 8); stats.smash = stats.get("smash", 0) + 1
	for i in 9: var c := Art.piece("chip", randf_range(0.8, 1.9), {"tint": Color.WHITE.darkened(randf() * 0.2)}); c.position = at + Vector3(randf_range(-0.2, 0.2), randf_range(-1.0, 0.6), randf_range(-0.3, 0.3)); add_child(c); crumbs.append([c, Vector3(speed * randf_range(0.7, 1.5), randf_range(3, 9), randf_range(-3, 4)), randf_range(-14, 14), 0.0])
func _crumbs(dt: float) -> void: for i in range(crumbs.size() - 1, -1, -1): var c: Array = crumbs[i]; c[1].y -= 20.0 * dt; c[0].position += c[1] * dt; c[0].rotation.z += c[2] * dt; c[0].rotation.y += c[2] * 0.6 * dt; c[3] += dt; if c[3] > 1.4: c[0].queue_free(); crumbs.remove_at(i)
func _stumble(th: Dictionary) -> void:
	stats.hits = stats.get("hits", 0) + 1; if log_ or bot: print("HIT ", th.kind, " x=", snappedf(x, 0.1), " y=", snappedf(y - World.h(x), 0.01), " far=", snappedf(th.x - x, 0.01), " speed=", snappedf(speed, 0.1))
	if th.kind == "gate": smash(th)
	safe = 1.3; shake = 0.28; Sound.play("ouch", -3); burst("bit0", hero.position + Vector3(0.4, 0.7, 0.2), 8, 4.0, 0.2, -7.0, 0.7); hero.hurt = 0.55
	if power == "p_lotus": power_t = 0.01; pop("Saved!", hero.position + Vector3(0.2, 2.0, 0.3), Color("f7b3c8")); burst("bit2", hero.position + Vector3(0, 0.8, 0), 20, 6.0, 0.24, -5.0, 0.9); return
	speed *= 0.62; if danger > 0.30: _lose("bees"); return
	danger = 0.82; hud.tip("The bees are close! Do not trip again", 2.2)
func _lose(why: String) -> void:
	Web.play(false); mode = "fall"; t = 0.0; fly = {}; hud.mode("none"); hero.glow(Color(1, 1, 1, 0)); hero.flip = -1.0; hero.strike = -1.0; pet = null; swing = {"why": why, "x": x, "y": y, "vy": 8.5 if why == "bees" else minf(vy, -2.0)}; hero.set_act("scared" if why == "bees" else "air"); print("LOST ", why, " at ", int(x - start), " honey ", honey, " ", stats); if why == "bees": hero.set_act("dive"); Sound.play("jump", -2, 0.8)
	bees.near = 1.0
func _fall(dt: float) -> void: # into the pond, where bees do not follow
	var w: float = World.WATER; swing.vy -= G * 0.8 * dt; y += swing.vy * dt; z = move_toward(z, 5.0 if swing.why == "bees" else 0.6, dt * (6.5 if swing.why == "bees" else 2.0)); x += dt * (3.0 if swing.why == "bees" else 1.2); hero.face = lerp_angle(hero.face, 0.5, minf(1.0, dt * 5.0)); bees.goal = Vector3(x - 0.6, maxf(y + 1.6, w + 2.0), z - 0.3); bees.spread = 0.7
	if y < w - 0.5: Sound.play("splash", -1); var c := Vector3(x, w + 0.1, z); burst("drop", c, 46, 9.0, 0.30, -16.0, 1.0, 42.0); burst("puff", c, 12, 4.0, 0.7, -3.0, 0.7, 80.0); shake = 0.2; mode = "wet"; t = 0.0; hero.visible = false; _keep()
func _wet(dt: float) -> void: # a lotus leaf comes up with two eyes under it
	var w: float = World.WATER; speed = 0.0; bees.ring = true; bees.goal = Vector3(x, w + 1.9, z); bees.near = 0.55
	if t > 0.55 and pet == null:
		pet = Node3D.new(); add_child(pet); hero.visible = true; hero.set_act("idle"); hero.comb.visible = true; hero.face = 0.25
		for i in 2: var l := Art.piece("lotus", 0.78, {"tint": Color.WHITE.darkened(i * 0.2)}); l.position = Vector3(0, 1.28, 0.10 - i * 0.2); pet.add_child(l)
		Sound.play("drop1", -6, 0.6); burst("drop", Vector3(x, w + 0.1, z), 12, 3.4, 0.2, -12.0, 0.7, 60.0)
	if pet: y = w - 1.02 + minf(0.0, -0.6 + (t - 0.55) * 3.0) + sin(t * 2.4) * 0.04; pet.position = Vector3(x, y, z); hero.face = 0.25 + sin(t * 1.6) * 0.5
	if t > 1.5 and mode == "wet": mode = "over"; hud.mode("over"); var d := int(x - start); hud.over_t.text = "New best run!" if stats.get("best", false) else "The bees win... this time"; hud.over_s.text = "%d m          %d honey drops\nBest run  %d m" % [d, honey, int(best)]; Sound.play("power" if stats.get("best", false) else "lose", -6)
func _keep() -> void:
	if bot: return
	total += honey; if x - start > best and start == 0.0: best = x - start; stats.best = true; Web.cheer()
	var c := ConfigFile.new(); c.set_value("run", "best", best); c.set_value("run", "honey", total); Web.keep(c, SAVE)
func _camera(dt: float) -> void:
	var gy := World.h(x); var up := maxf(0.0, y - gy); cam_y = lerpf(cam_y, gy + up * 0.68, minf(1.0, dt * 4.5)); shake = maxf(0.0, shake - dt * 0.6); zoom = lerpf(zoom, {"title": -2.9, "intro": -3.2, "run": (speed - 8.0) * 0.18 + up * 0.10, "fall": -1.0}.get(mode, -1.9), minf(1.0, dt * (2.2 if mode != "run" else 1.5))); var far := 9.1 + zoom; var ahead := 3.3
	if mode in ["title", "intro"]: ahead = 1.0
	var box := get_viewport().get_visible_rect().size; var slim := clampf(box.x / box.y / 1.70, 0.3, 1.0); ahead *= slim * slim; if mode == "run": far += (1.0 - slim) * 5.0 # narrow windows: stand further back and look less ahead
	if mode in ["wet", "over", "fall"]: ahead = 0.6; cam_y = lerpf(cam_y, World.WATER - 0.55, minf(1.0, dt * 3.0)); far = lerpf(far, 6.2 + z, clampf(z / 4.0, 0.0, 1.0) if z > 0.7 else 0.0)
	_ahead = lerpf(_ahead, ahead, minf(1.0, dt * 2.4)) if dt < 1.0 else ahead; var side := _ahead * 0.12; var j := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * 0.35; cam.position = Vector3(x + side - 0.1, cam_y + 2.75 + far * 0.03, far) + j; cam.look_at(Vector3(x + _ahead, cam_y + 1.72, z) + j * 0.5)
	if photo.size() > 0 and mode == "run": hud.visible = false; cam.fov = 40; cam.position = Vector3(x + photo[1] * 0.75, cam_y + photo[2], photo[0]); cam.look_at(Vector3(x + photo[1], cam_y + photo[2] - 0.15, 0)); hero.face = PI / 2 - photo[3]; danger = photo[4]
var _ahead := 1.0
func _sounds(dt: float) -> void: var n: float = world.now.get("night", 0.0); var r: float = world.now.get("rain", 0.0); var k := minf(1.0, dt * 2.0); birds.volume_db = lerpf(birds.volume_db, -15.0 if n + r < 0.5 else -60.0, k); crickets.volume_db = lerpf(crickets.volume_db, -16.0 if n > 0.5 else -60.0, k); rain.volume_db = lerpf(rain.volume_db, -14.0 if r > 0.5 else -60.0, k); music.volume_db = lerpf(music.volume_db, -11.0 if mode == "run" else -17.0, k)
var _bot_double := false
func _bot() -> void: # a careful player for tests and films
	if not swing.is_empty() or not fly.is_empty(): return
	var by := World.h(x)
	if not ground:
		for g in world.gaps: if x > g[0] - 0.3 and x < g[1] and vy < -5.0 and y < by + 0.9 and g[1] - x > 0.4 and jumps < 2: jump()
		return
	for th in course.things:
		var far: float = th.x - x; if far < -1.0 or far > 16.0 or not th.on or th.has("done"): continue
		var time: float = far / maxf(1.0, speed - th.get("v", 0.0))
		match th.kind:
			"jump", "boar", "porcupine": if time < 0.36 and y < by + 1.0: th.done = true; jump(); return
			"slide": if far - 1.3 < speed * 0.16: th.done = true; duck(); return
			"hornbill": if time < 0.30: th.done = true; duck(); return
			"gate": if far < speed * 0.16 + 0.9: th.done = true; hit(); return
			"gap": if far < 0.55: th.done = true; jump(); return
			"ledge": if far < 2.5 + speed * 0.33 and y < th.y - 0.3: th.done = true; jump(); return
func _test() -> void:
	if mode == "title" and bot and t > (3.0 if till > 0.0 else 0.6): go()
	if shots.size() > 0 and Engine.get_process_frames() > 5 and _clock >= shots[0]: shots.pop_front(); var s := get_viewport().get_texture().get_image(); s.save_png("res://shots/s%02d.png" % _shot); _shot += 1; if shots.is_empty() and till == 0.0: print("DONE x=", int(x), " honey ", honey, " ", stats, " fps ", Engine.get_frames_per_second()); get_tree().quit()
	_clock += get_process_delta_time(); if till > 0.0 and _clock > till: print("DONE x=", int(x), " honey ", honey, " ", stats, " fps ", Engine.get_frames_per_second()); get_tree().quit()
var _clock := 0.0; var _shot := 0
