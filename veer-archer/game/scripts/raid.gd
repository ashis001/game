class_name Raid extends Node3D
## Level 1 as a fight: raiders attack the ridge. Three fights, the last against the cave troll at the watch tower.
static var stay := false # play level 1 again although level 2 is open
var title_ := "LEVEL 1  ·  FIRST WATCH"; var needs := "The ridge still needs you."; var menu_open: Control
static var from_fight := 0 # try again starts at the fight you reached
var lv; var foes: Array[Foe] = []; var turns: Array[Foe] = []; var state := "start"; var fight := -1; var told := {}; var air: AudioStreamPlayer; var drums: AudioStreamPlayer; var music: AudioStreamPlayer; var theme: AudioStreamPlayer; var most := 3; var bold := 1.0; var tough := 2; var beaten := 0; var over := false; var calls := 0; var blows := 0
var d: Dhira:
	get: return lv.dhira
var hud: Hud:
	get: return lv.hud
const WAVES := [[["soldier", "soldier"], ["soldier", "hound", "soldier"]], [["soldier", "soldier", "soldier", "shaman"], ["lizard", "hound", "hound"]], [["troll"]]]
func said(n: String) -> bool: var first := not told.has(n); told[n] = true; return first
func sound(n: String, far := 0.0, loop := false) -> AudioStreamPlayer: return Sfx.play(self, n, far, loop)
func wait(s: float) -> void: await tree_.create_timer(s, false).timeout
func tip(text: String, s := 3.5) -> void: hud.say("Gilu", text); get_tree().create_timer(s).timeout.connect(func(): if hud.story.text == text: hud.say("", ""))
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("fight=") and from_fight == 0: from_fight = int(a.trim_prefix("fight="))
	_pots(); show_bag()
	_run()
func _run() -> void:
	await get_tree().process_frame
	Sfx.setup(); air = sound("morning", 0.0, true); drums = sound("drums", 0.0, true); music = sound("music", 0.0, true); _tune(); air.process_mode = PROCESS_MODE_ALWAYS; drums.process_mode = PROCESS_MODE_ALWAYS; music.process_mode = PROCESS_MODE_ALWAYS; drums.volume_db = -60; music.volume_db = -60; hud.show_bar = true; create_tween().tween_property(hud.fade, "color:a", 0.0, 1.2); lv.gilu.visible = false
	if from_fight > 0: d.global_position = Ridge.at(Ridge.path_x(lv.ARENAS[from_fight] + 13.0), lv.ARENAS[from_fight] + 13.0) + Vector3.UP * 0.1
	d.yaw = 0.0; film = Entry.new(); film.raid = self; add_child(film)
	if from_fight == 0: await film.dhira(); tip("Raiders are on our ridge! Ready your bow, Veer!", 4.0)
	hud.task.text = "Raiders! Follow the path"
	for n in range(from_fight, 3):
		state = "walk"; while d.global_position.z > lv.ARENAS[n] + 7.5: await tree_.physics_frame
		from_fight = n; fight = n; state = "fight"; _drum(true); await _fight(n)
		_drum(false); state = "calm"; var g: Dictionary = [{"coins": 45, "weapon": "iron"}, {"coins": 75, "lotus": 2}, {"coins": 130, "lotus": 1}][n]; chest = _reward(g); hud.task.text = "Open the treasure chest!"
		while not chest.opened: await tree_.physics_frame
		await wait(2.6); await level_cards()
		if n < 2: d.heal(45.0); tip("Tap the staff button to change your weapon. More raiders are ahead!" if n == 0 else "The biggest one is at the watch tower. Get ready!", 4.0); hud.task.text = "Jump the fallen trunk and go on" if n == 0 else "Save the watch tower!"
	_won()
func _tune() -> void: # the flute melody (tools/make_theme.py): heard on the way, it steps back while he fights
	theme = sound("theme", 0.0, true); theme.process_mode = PROCESS_MODE_ALWAYS; var full := theme.volume_db; theme.volume_db = -60.0; create_tween().tween_property(theme, "volume_db", full, 1.5).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
func _drum(on: bool) -> void:
	_fade(theme, "theme", not on); _fade(music, "music", on); if not on: _fade(drums, "drums", false)
func _fade(a: AudioStreamPlayer, n: String, on: bool) -> void: create_tween().tween_property(a, "volume_db", Sfx.db(n, n + ".wav") if on else -60.0, 0.8 if on else 2.5) # drums is the second layer of the same music: it comes in when a fight gets hard
func _fight(n: int) -> void:
	hud.task.text = ["Beat the raiders", "Beat the raiders in the clearing", "Beat the cave troll!"][n]
	for w in WAVES[n].size():
		var list: Array = WAVES[n][w]; if w > 0 or n == 2: _fade(drums, "drums", true)
		for i in list.size(): _add(list[i], lv.ARENAS[n] - 5.5 - (i % 2) * 1.5, (i - (list.size() - 1) / 2.0) * 3.0)
		await meet()
		if n == 0 and w == 0: tip("Tap Shoot three times! The third arrow is the strongest.", 3.0)
		if n == 0 and w == 1: tip("A red ring means a blow is coming: tap Dodge, or hold Block!", 3.5)
		if n == 1 and w == 0: tip("The shaman throws fire. Dodge it and shoot him first!", 3.0)
		if n == 2: tip("So big! Keep away from his club, then shoot!", 3.0)
		while foes.size() > 0: await tree_.physics_frame
		await wait(1.0); await level_cards()
func _add(kind: String, z: float, x: float) -> void:
	z = minf(z, d.global_position.z - 9.0) # never on top of Dhira
	var p := Ridge.at(Ridge.path_x(z) + x, z) + Vector3.UP * 0.15; var f := Foe.make(self, kind, p); foes.append(f); f.tree_exiting.connect(func(): foes.erase(f); beaten += 1; free_turn(f)); add_child(f)
# ---- whose turn is it: only two may strike at one time
func my_turn(f: Foe) -> bool:
	if turns.has(f): return true
	if turns.size() < most and f.wait <= 0.2: turns.append(f); return true
	return false
func free_turn(f: Foe) -> void: turns.erase(f)
var tree_: SceneTree = Engine.get_main_loop() # stays valid while the scene is left ("Try again")
var film: Entry; var cut := false
func meet() -> void: # a film shot for a kind of raider never seen before
	for f in foes.duplicate():
		if is_instance_valid(f) and not Entry.met.has(f.kind): f.state = "enter"; f.t = 0.0; f.struck = false; f.landed = false; await film.foe(f)
	var i := 0
	for f in foes: if is_instance_valid(f) and f.state != "chase": f.state = "enter"; f.t = -0.15 - i * 0.22; f.struck = false; f.landed = false; f.model.visible = false; i += 1 # the rest follow one after the other
func nearest(p: Vector3, far: float) -> Foe:
	var b: Foe = null
	for f in foes: if is_instance_valid(f) and not f.state in ["gone", "enter", "film"] and f.global_position.distance_to(p) - f.girth < far: far = f.global_position.distance_to(p) - f.girth; b = f
	return b
func face_foe(p: Dhira) -> void:
	var f := nearest(p.global_position, 8.0)
	if f: var v := f.global_position - p.global_position; p.model.rotation.y = lerp_angle(p.model.rotation.y, atan2(v.x, v.z), 0.35)
var volley: Volley; var finish_bow: Finish; var finish_staff: FinishStaff; var finish: # the last blows belong to the weapon in the hand
	get: return volley if volley.on else finish_bow if finish_bow.on else (finish_staff if finish_staff.on else (finish_bow if d.bow_on else finish_staff))
var striking := false # striking: the blow comes from an arrow
func player_blow(dmg: float, reach: float, step: int) -> void:
	striking = true; _player_blow(dmg, reach, step); striking = false
func _player_blow(dmg: float, reach: float, step: int) -> void:
	var look := Vector3(sin(d.model.rotation.y), 0, cos(d.model.rotation.y)); var any := false
	for f: Foe in foes.duplicate():
		var v := f.global_position - d.global_position; v.y = 0
		if f.state != "gone" and f.state != "enter" and v.length() - f.girth < reach and look.dot(v.normalized()) > (0.0 if step == 0 else 0.45): f.hurt(dmg, d.global_position, step == 2); any = true; blows += 1
	for l in get_tree().get_nodes_in_group("loot_pot"): if not l.is_queued_for_deletion() and l.global_position.distance_to(d.global_position) < reach + 0.2: l.smash()
	if any: d.shake = 0.08 + step * 0.05; _stop(0.045 + step * 0.025); _count(1)
	if any and step == 2 and Bag.weapon == "storm": striking = false; _storm()
func middle(f: Node3D) -> Vector3: return f.global_position + Vector3.UP * (minf(f.k.tall * 0.58, 1.9) + f.lift if f is Foe else 0.35)
func mark(reach: float) -> Node3D: # whom the bow points at: near and in the view; without enemies a clay pot
	var best: Node3D = null; var low := 99.0; var look := -d.cam.global_basis.z; look.y = 0; look = look.normalized(); var eye := d.global_position + Vector3.UP * 1.3
	for f in foes:
		if not is_instance_valid(f) or f.state in ["gone", "enter", "film", "spent"]: continue
		var v: Vector3 = f.global_position - d.global_position; v.y = 0; var far: float = v.length() - f.girth; var on := look.dot(v.normalized())
		if far > reach or (d.fpp and on < 0.55 and far > 1.5): continue
		if far > 3.0 and not film.sees(eye, middle(f)): far += 6.0
		var score := far * (1.7 - 0.7 * on); if score < low: low = score; best = f
	if best: return best
	for l in get_tree().get_nodes_in_group("loot_pot"): var v: Vector3 = l.global_position - d.global_position; if not l.is_queued_for_deletion() and v.length() < minf(reach, 9.0) and Vector3(sin(d.model.rotation.y), 0, cos(d.model.rotation.y)).dot(v.normalized()) > 0.6 and v.length() < low: low = v.length(); best = l
	return best
func shoot(dmg: float, step: int, at: Node3D, dir: Vector3) -> void: # the arrow leaves the string; the third one brings two more for other enemies
	var from := d.archer.tip(); sound("bowshot"); d.shake = maxf(d.shake, 0.03 + step * 0.03); star(from, 0.55 if not d.fpp else 0.2, Bag.WEAPON[Bag.weapon].glow); Arrow.fly(self, from, at, dir, dmg, step, true)
	if step < 2: return
	var n := 0; for f in foes: if f != at and n < 2 and not f.state in ["gone", "enter", "film", "spent"]: var v: Vector3 = f.global_position - d.global_position; v.y = 0; if v.length() < Bag.WEAPON[Bag.weapon].reach and v.normalized().dot(dir) > 0.3: n += 1; Arrow.fly(self, from, f, (middle(f) - from).normalized(), dmg * 0.6, 1, false)
func struck(f: Foe, dmg: float, step: int, first: bool) -> void: # an arrow has reached an enemy
	striking = true; f.hurt(dmg, d.global_position, step == 2); striking = false; blows += 1; sound("arrowhit", f.away() * 0.5); d.shake = maxf(d.shake, 0.05 + step * 0.05); _count(1)
	if first: _stop(0.035 + step * 0.025)
	if first and step == 2 and Bag.weapon == "sbow": _storm()
var slow_id := 0; var slow_on := false
func _stop(s: float, sc := 0.08) -> void: # a short freeze on a hit; a longer slow motion wins over it
	if slow_on and sc < 0.2: return
	slow_id += 1; var me := slow_id; slow_on = sc >= 0.2; Engine.time_scale = sc; await tree_.create_timer(s, true, false, true).timeout
	if me == slow_id: Engine.time_scale = 1.0; slow_on = false
# ---- rewards
var menu: Menu; var chest: Loot; var hits := 0; var hit_t := 0.0; var best := 0; var earned := 0; var beaten_now := 0; var shown := 0
func show_bag() -> void: hud.level = Bag.level; hud.xp = float(Bag.xp) / Bag.need(); hud.coins = Bag.coins; hud.pad.queue_redraw()
func _count(n: int) -> void:
	hits += n; hit_t = 2.6; best = maxi(best, hits); hud.combo = hits; hud.pop = 1.0; d.charge = minf(d.charge + (5.0 * n * (1.0 + 0.35 * Bag.boon("leap")) if not volley.on else 0.0), 100.0); d.heal(1.2 * Bag.boon("dew")); hud.pad.queue_redraw()
func collect(kind: String, n: int, p: Vector3) -> void:
	burst(p, 6, 0.3, 0.09, 2.5, Color(1.0, 0.85, 0.35), 0.0, true)
	if kind == "coin": Bag.coins += n; earned += n; hud.coin_pop = 1.0; sound("coin")
	else: d.heal(n); sound("choose"); word(d.global_position + Vector3.UP * 1.7, "+%d health" % n, Color(0.5, 1.0, 0.45), 48)
	show_bag()
func killed(f: Foe, _dir: Vector3, staged := false) -> void: # the last blow: slow motion, star, experience, coins
	beaten_now += 1; fell = f.global_position
	var c: Vector3 = f.global_position + Vector3.UP * f.k.tall * 0.5; var last: bool = foes.filter(func(q): return q != f and q.state != "gone").is_empty(); var big: bool = f.kind in ["troll", "minotaur"]; star(c, 3.4 if big or last else 2.2, Color(1.0, 0.88, 0.5)); sound("crit"); burst(c, 34, 0.7, 0.13, 8.5, Color(1.0, 0.7, 0.25), -10.0, true); flash_light(c, Color(1.0, 0.7, 0.35), 4.0, 0.35); d.charge = minf(d.charge + (9.0 if not volley.on else 0.0), 100.0)
	if (last or big) and not staged: _stop(0.55 if not big else 1.1, 0.25); sound("boom"); var w := create_tween(); w.tween_property(d.cam, "fov", d.cam.fov - 9.0, 0.10); w.tween_property(d.cam, "fov", 72.0 if d.fpp else 58.0, 0.30)
	var n: int = f.k.coins; var parts := clampi(n / 2, 2, 18); for i in parts: Loot.drop(self, "coin", n / parts + (n % parts if i == 0 else 0), c, big)
	if randf() < 0.12: Loot.drop(self, "lotus", 25, c)
	word(c + Vector3.UP * 1.5, "+%d XP" % f.k.xp, Color(0.80, 0.62, 1.0), 50); Bag.xp += f.k.xp
	while Bag.xp >= Bag.need(): Bag.xp -= Bag.need(); Bag.level += 1; Bag.points += 1; _level_up()
	Bag.save(); show_bag()
func _level_up() -> void:
	d.refresh(); d.heal(40.0); sound("levelup"); var p := d.global_position; if finish.on: p.y = Ridge.height(p.x, p.z)
	pillar(p, Color(1.0, 0.7, 0.25), 0.9, 6.0, 1.3); wave_ring(p, 3.2, Color(1.0, 0.82, 0.4)); embers(p, 2.4); flash_light(p + Vector3.UP, Color(1.0, 0.8, 0.4), 4.0, 0.9); hud.say("", ""); word(p + Vector3.UP * 2.0, "LEVEL UP!", Color(1.0, 0.85, 0.35), 90, 1.5)
func level_cards() -> void: while Bag.points > 0 and not d.down: await Menu.open_(self, false).done
var fell := Vector3.ZERO # where the last raider was beaten
func _reward(g: Dictionary) -> Loot: # the chest comes up where the fight ended: near the last beaten raider, a few steps from Dhira, on the side the player looks at
	var p := d.global_position; var look := -Vector3(sin(d.yaw), 0, cos(d.yaw)); var best_p := Ridge.on_way(p + look * 3.0); var least := INF; var space := d.get_world_3d().direct_space_state
	for far: float in [4.4, 5.2, 3.4]:
		for i in 24:
			var v := look.rotated(Vector3.UP, i * TAU / 24.0); var q := Ridge.at(p.x + v.x * far, p.z + v.z * far); var turn := absf(look.angle_to(v) - 0.28) # a little to the side, so that Dhira does not hide it
			var cost := minf(Vector2(q.x - fell.x, q.z - fell.z).length(), 8.0) * 0.6 + turn * 3.0 + (2.0 if far < 4.0 else 0.0) + (0.0 if Ridge.wild else absf(q.x - Ridge.path_x(q.z)) * 0.12)
			if cost >= least or absf(q.y - p.y) > 1.1 or Ridge.normal(q.x, q.z).y < 0.86 or (not Ridge.wild and Ridge.depth(q.x, q.z) > -0.05): continue
			var ball := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = 0.6; ball.shape = s; ball.collision_mask = 17; ball.transform.origin = q + Vector3.UP * 1.05
			if not space.intersect_shape(ball, 1).is_empty() or not space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.9, q + Vector3.UP * 0.9, 17)).is_empty(): continue
			least = cost; best_p = q
	var c := Loot.place(self, "chest", best_p, g); c.rotation.y = atan2(p.x - best_p.x, p.z - best_p.z); var to := best_p - p
	print("CHEST from Dhira %.1f m, from the last raider %.1f m, off the view %d deg%s" % [Vector2(to.x, to.z).length(), Vector2(best_p.x - fell.x, best_p.z - fell.z).length(), roundi(rad_to_deg(look.angle_to(Vector3(to.x, 0, to.z)))), "" if least < INF else " NO FREE PLACE"]); return c
func chest_opened(c: Loot) -> void:
	var w: String = c.gift.get("weapon", "")
	if w == "": return
	if Bag.owned.has(w) and Bag.owned.has(Bag.PAIR[w]): Bag.coins += 40; show_bag(); return
	for q in [w, Bag.PAIR[w]]: if not Bag.owned.has(q): Bag.owned[q] = 1; Bag.hands[Bag.kind(q)] = q # a staff and a bow of the same make
	w = Bag.PAIR[w] if d.bow_on else w; Bag.use(w); Bag.save(); d.equip(); var m: Node3D = d._make(w); add_child(m); m.global_position = c.global_position + Vector3.UP * 0.8; m.rotation.z = 0.6; star(c.global_position + Vector3.UP * 1.9, 1.8, Bag.WEAPON[w].glow); word(c.global_position + Vector3.UP * 3.1, "New: %s and %s" % [Bag.WEAPON[w].name, Bag.WEAPON[Bag.PAIR[w]].name], Color(1.0, 0.8, 0.45), 60, 2.8)
	var u := create_tween(); u.tween_property(m, "position:y", m.position.y + 1.2, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); u.parallel().tween_property(m, "rotation:y", TAU * 2.0, 2.3); u.tween_callback(m.queue_free)
func _pots() -> void: # things to break and coins to find along the way
	var g := RandomNumberGenerator.new(); g.seed = 5
	for z in [63.0, 57.5, 50.0, 33.0, 29.0, 17.0, 13.0, -8.0, -14.0, -21.0, -28.0, -36.0, -45.0, -52.0]:
		var s := 1.0 if g.randf() < 0.5 else -1.0; for i in g.randi_range(1, 3): var x: float = Ridge.path_x(z) + s * g.randf_range(1.5, 2.5); var q: float = z + (i - 1) * 0.75; Loot.place(self, "pot", Ridge.at(x, q) - Vector3.UP * 0.03)
	for a in [[60.0, 5], [21.5, 6], [-11.0, 5], [-24.0, 7], [-40.0, 6]]: for i in a[1]: var q: float = a[0] - i * 0.9; Loot.place(self, "coin", Ridge.at(Ridge.path_x(q) + sin(i * 0.8) * 0.6, q))
func slam_blow(p: Vector3) -> void:
	var v := p if not d.fpp or d.bow_on else p - Vector3(sin(d.yaw), 0, cos(d.yaw)) * 2.4 # seen from the chest the blow lands in front, not inside the camera
	sound("slam"); sound("blast"); d.shake = 0.5; dust(v); dust(v); wave_ring(v, 6.0 if not d.fpp else (3.5 if d.bow_on else 1.9), Color(1.0, 0.75, 0.3, 1.0 if not d.fpp else 0.5)); chunks(v, "earth", 12, 6.0 if not d.fpp else 3.2); Wind.leaves(self, v, 18, 1.5); flash_light(v + Vector3.UP, Color(1.0, 0.75, 0.35), 5.0 if not d.fpp else 2.0, 0.5); star(v + Vector3.UP * 0.8, 3.0, Color(1.0, 0.85, 0.45)); _stop(0.09); var n := 0
	for f: Foe in foes.duplicate(): if f.state != "gone" and f.state != "enter" and f.global_position.distance_to(p) < 5.2 + f.girth: f.hurt(28.0 * Bag.power(), p, true); f.daze(1.2); n += 1
	for l in get_tree().get_nodes_in_group("loot_pot"): if l.global_position.distance_to(p) < 5.0: l.smash()
	if n > 0: _count(n)
func _storm() -> void:
	var n := 0
	for f: Foe in foes.duplicate():
		if f.state == "gone" or f.global_position.distance_to(d.global_position) > 7.0 or n >= 3: continue
		n += 1; bolt(f.global_position); f.hurt(16.0 * Bag.power(), d.global_position, false)
	if n > 0: sound("thunder"); shown += 1
func _physics_process(_dt: float) -> void:
	if lv.dhira == null: return
	if not cut: _fell()
	if absf(hud.bar - d.hp / d.max_hp) > 0.001: hud.bar = d.hp / d.max_hp; hud.pad.queue_redraw()
	if absf(hud.charge - d.charge) > 0.5: hud.charge = d.charge; hud.pad.queue_redraw()
	if hits > 0: hit_t -= _dt; if hit_t <= 0.0: hits = 0; hud.combo = 0; hud.pad.queue_redraw()
	if hud.take("bag") and menu == null and not d.down and state != "won": Menu.open_(self, true).done.connect(show_bag)
	_boss()
	for f in foes: # nobody stands on or inside anybody
		if f.state != "gone" and not finish.on and d.leap <= 0.0:
			var v := d.global_position - f.global_position; v.y = 0; var need: float = f.girth + 0.30; if v.length() < need: d.global_position += (v.normalized() if v.length() > 0.01 else Vector3.RIGHT) * (need - v.length()) * 0.5
	if d.fpp and d.leap <= 0.0 and not finish.on: _elbow_room(_dt)
	_bounds()
	if d.down and not over: over = true; _lost()
func _elbow_room(dt: float) -> void: # FPP: whoever stands too near in front of the camera steps back; big ones stand firm and Dhira steps back
	var look := -Vector3(sin(d.yaw), 0, cos(d.yaw))
	for f in foes:
		if f.state in ["gone", "enter", "film"]: continue
		var v: Vector3 = f.global_position - d.global_position; v.y = 0; var far := v.length(); var miss: float = f.room() - far
		if miss <= 0.0 or far < 0.01 or look.dot(v / far) < 0.2: continue
		var by := v / far * minf(miss, dt * (7.0 if miss > 0.3 else 3.5))
		if f.big: d.move_and_collide(-by)
		else:
			f.move_and_collide(by); if f.global_position.distance_to(d.global_position) - far < by.length() * 0.4: d.move_and_collide(-by * 0.7) # it stands against a tree
func _near(p: Vector3) -> float: return clampf(p.distance_to(d.cam.global_position) / 4.0, 0.25, 1.0) if d.fpp else 1.0 # close to the camera everything looks bigger
func _fell() -> void: # fell off the ridge: back on the path
	if d.global_position.y < Ridge.height(Ridge.path_x(clampf(d.global_position.z, -88.0, 78.0)), clampf(d.global_position.z, -88.0, 78.0)) - 9.0: var z := clampf(d.global_position.z, -76.0, 70.0); d.global_position = Ridge.at(Ridge.path_x(z), z) + Vector3.UP * 0.4; d.velocity = Vector3.ZERO; dust(d.global_position) # fell off the ridge: back on the path
func _boss() -> void:
	if fight == 2 and state == "fight":
		for f in foes:
			if f.kind == "troll":
				hud.boss_name = "Cave Troll"; hud.boss = maxf(f.hp / f.k.hp, 0.0); hud.pad.queue_redraw()
				if calls < 1 and f.hp < f.k.hp * 0.5: calls = 1; _add("soldier", -66.0, -5.0); _add("hound", -66.0, 5.0); tip("He called for help!", 2.5)
	else: hud.boss = -1.0
func _bounds() -> void:
	if state != "won" and d.global_position.z < -84.0: d.global_position.z = -84.0; if said("way"): tip("Not yet! First we save the tower.", 3.0)
	if state == "fight": # stay in the clearing until the fight is over
		var z: float = lv.ARENAS[fight]; var c := Vector3(Ridge.path_x(z), d.global_position.y, z); var v := d.global_position - c
		if v.length() > 11.0: var q := c + v.normalized() * 11.0; d.global_position.x = q.x; d.global_position.z = q.z
func _lost() -> void: # story rule 9: no death, friends help Dhira away
	Bag.save(); state = "lost"; hud.controls(false); _drum(false); var g := ColorRect.new(); g.color = Color(1.0, 0.80, 0.42, 0.0); g.set_anchors_preset(Control.PRESET_FULL_RECT); g.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(g); create_tween().tween_property(g, "color:a", 0.5, 1.8); await wait(2.0)
	_card("Rest, little lookout", "Friends help you up. " + needs, "Try again", false)
func _won() -> void:
	Bag.stage = maxi(Bag.stage, 2); Bag.save(); sound("levelup"); state = "won"; from_fight = 0; hud.controls(false); hud.task.text = ""; d.model.rotation.y = d.yaw; lv.gilu.visible = true; lv.gilu.position = Ridge.at(d.global_position.x + 1.1, d.global_position.z + 0.4); lv.gilu.rotation.y = 0.0; var a: AnimationPlayer = lv.gilu.find_children("*", "AnimationPlayer", true, false)[0]; a.get_animation("Cheer").loop_mode = Animation.LOOP_LINEAR; a.play("Cheer"); d.look_face("Smile", 1.0)
	stay = false; d.frozen = true; _banner("The tower is saved", "Raiders beaten: %d     Mangoes won: %d     Longest combo: %d hits" % [beaten, earned, best], 4.2); await wait(2.6); lv.go_on() # the path goes on into the jungle
func _banner(head: String, text: String, s: float) -> void: # like a card, but the game does not stop
	var b := VBoxContainer.new(); b.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); b.position.y += 118; b.grow_horizontal = Control.GROW_DIRECTION_BOTH; b.modulate.a = 0.0; hud.add_child(b)
	for l in [[title_, 20, Color(1.0, 0.85, 0.5)], [head, 50, Color.WHITE], [text, 22, Color(1, 0.97, 0.9)]]: var t := hud._label(l[1], l[2]); t.text = l[0]; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(t)
	var w := create_tween(); w.tween_property(b, "modulate:a", 1.0, 0.4); w.tween_interval(s); w.tween_property(b, "modulate:a", 0.0, 0.6); w.tween_callback(b.queue_free)
func _card(head: String, text: String, go: String, ok: bool, to := "") -> void:
	var b := VBoxContainer.new(); b.set_anchors_and_offsets_preset(Control.PRESET_CENTER); b.grow_horizontal = Control.GROW_DIRECTION_BOTH; b.grow_vertical = Control.GROW_DIRECTION_BOTH; b.add_theme_constant_override("separation", 14); hud.add_child(b)
	for l in [[title_, 22, Color(1.0, 0.85, 0.5)], [head, 54, Color.WHITE], [text, 24, Color(1, 0.97, 0.9)]]: var t := hud._label(l[1], l[2]); t.text = l[0]; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.add_child(t)
	var p := Button.new(); p.name = "Go"; p.text = go; p.add_theme_font_size_override("font_size", 28); p.custom_minimum_size = Vector2(260, 70); p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; p.pressed.connect(func(): _go(to)); b.add_child(p)
	if to != "": var a := Button.new(); a.text = "Play again"; a.add_theme_font_size_override("font_size", 22); a.custom_minimum_size = Vector2(200, 54); a.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; a.pressed.connect(func(): stay = true; _go("")); b.add_child(a)
	state = "card_won" if ok else "card_lost"
func _go(to: String) -> void: # another level, or this one from the start
	Engine.time_scale = 1.0; get_tree().paused = false
	if to == "": get_tree().reload_current_scene()
	else: get_tree().change_scene_to_file(to)
# state = "card_won" if ok else "card_lost"
# ---- effects
func burst(p: Vector3, n: int, life: float, size: float, speed: float, c: Color, up := 0.0, glow := false) -> void:
	var q := CPUParticles3D.new(); q.amount = n; q.lifetime = life; q.one_shot = true; q.explosiveness = 1.0; q.spread = 180; q.gravity = Vector3(0, up, 0); q.initial_velocity_min = speed * 0.4; q.initial_velocity_max = speed; q.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; q.emission_sphere_radius = size * 0.6; var g := Gradient.new(); g.colors = PackedColorArray([c, Color(c, 0.0)]); q.color_ramp = g; q.scale_amount_min = 0.5; q.scale_amount_max = 1.3
	var m := QuadMesh.new(); m.size = Vector2.ONE * size; m.material = _soft(glow); q.mesh = m; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q); q.global_position = p; q.emitting = true; get_tree().create_timer(life + 0.3, false).timeout.connect(q.queue_free)
static var soft := {}
static func light_mat(c: Color) -> StandardMaterial3D: var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.cull_mode = BaseMaterial3D.CULL_DISABLED; s.albedo_color = c; return s
static func _soft(glow: bool) -> StandardMaterial3D: # one shared round soft dot, so many effects stay cheap
	if not soft.has(glow): var s := light_mat(Color.WHITE); s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if glow else BaseMaterial3D.BLEND_MODE_MIX; s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; s.vertex_color_use_as_albedo = true; var g := GradientTexture2D.new(); g.fill = GradientTexture2D.FILL_RADIAL; g.fill_from = Vector2(0.5, 0.5); g.fill_to = Vector2(0.5, 0.0); var c := Gradient.new(); c.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)]); g.gradient = c; s.albedo_texture = g; s.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; s.distance_fade_min_distance = 0.4; s.distance_fade_max_distance = 1.3; soft[glow] = s
	return soft[glow]
static var star_tex: ImageTexture
func star(p: Vector3, size: float, c: Color) -> void: # a bright eight-pointed flash
	size *= _near(p)
	if star_tex == null:
		var im := Image.create(128, 128, false, Image.FORMAT_RGBA8)
		for y in 128: for x in 128: var v := Vector2(x - 63.5, y - 63.5) / 64.0; var e := 1.0 - v.length(); var u := v.rotated(PI / 4); var k := 0.022 / (absf(v.x * v.y) * 9.0 + 0.012) * 0.5 + 0.012 / (absf(u.x * u.y) * 16.0 + 0.012) * 0.35 + maxf(0.0, 0.42 - v.length()) * 1.6; im.set_pixel(x, y, Color(1, 1, 1, clampf(k * maxf(e, 0.0) * 1.3, 0.0, 1.0)))
		star_tex = ImageTexture.create_from_image(im)
	var q := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2.ONE; var s := light_mat(c); s.albedo_texture = star_tex; s.no_depth_test = true; m.material = s; q.mesh = m; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q); q.global_position = p; q.look_at(p * 2.0 - d.cam.global_position); q.rotate_object_local(Vector3.FORWARD, randf() * TAU); q.scale = Vector3.ONE * size * 0.35
	var w := create_tween(); w.tween_property(q, "scale", Vector3.ONE * size, 0.07); w.tween_property(q, "scale", Vector3.ONE * size * 0.15, 0.18); w.parallel().tween_property(s, "albedo_color:a", 0.0, 0.18); w.tween_callback(q.queue_free)
func word(p: Vector3, text: String, c: Color, size: int, life := 0.9) -> void:
	var l := Label3D.new(); l.text = text; l.font_size = size; l.outline_size = 16; l.modulate = c; l.outline_modulate = Color(0.12, 0.06, 0.02, 0.9); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.fixed_size = true; l.pixel_size = 0.00105; add_child(l); l.global_position = p; l.scale = Vector3.ONE * 0.3; var u := create_tween(); u.tween_property(l, "scale", Vector3.ONE * 1.15, 0.12); u.tween_property(l, "scale", Vector3.ONE, 0.08); u.parallel().tween_property(l, "position:y", l.position.y + 0.9, life); u.tween_property(l, "modulate:a", 0.0, 0.25); u.parallel().tween_property(l, "outline_modulate:a", 0.0, 0.25); u.tween_callback(l.queue_free)
func flash_light(p: Vector3, c: Color, e: float, life: float) -> void: var o := OmniLight3D.new(); o.light_color = c; o.light_energy = e; o.omni_range = 7.0; add_child(o); o.global_position = p; var w := create_tween(); w.tween_property(o, "light_energy", 0.0, life); w.tween_callback(o.queue_free)
func pillar(p: Vector3, c: Color, r: float, h: float, life: float) -> MeshInstance3D: # a beam of light; life 0 stays
	var q := MeshInstance3D.new(); var m := CylinderMesh.new(); m.top_radius = r * 1.15; m.bottom_radius = r; m.height = h; m.cap_top = false; m.cap_bottom = false; m.radial_segments = 24; m.rings = 1; var s := ShaderMaterial.new(); s.shader = load("res://shaders/beam.gdshader"); s.set_shader_parameter("tone", c); s.set_shader_parameter("power", 0.6); m.material = s; q.mesh = m; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q); q.global_position = p + Vector3.UP * h / 2.0
	if life > 0.0: q.scale = Vector3(0.2, 1, 0.2); var w := create_tween(); w.tween_property(q, "scale", Vector3.ONE, 0.18); w.tween_property(s, "shader_parameter/power", 0.0, life).from(0.6); w.tween_callback(q.queue_free)
	return q
func wave_ring(p: Vector3, r: float, c: Color) -> void: # rings of light running over the ground
	for i in 2: var q := MeshInstance3D.new(); var m := TorusMesh.new(); m.inner_radius = 0.80 + i * 0.08; m.outer_radius = 1.0; m.rings = 40; m.ring_segments = 6; var s := light_mat(Color(c, 0.55 * c.a)); m.material = s; q.mesh = m; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q); q.global_position = p + Vector3.UP * (0.15 + i * 0.25); q.scale = Vector3(0.3, 0.5, 0.3); var w := create_tween().set_parallel(); w.tween_property(q, "scale", Vector3(r, 0.8, r) * (1.0 - i * 0.3), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); w.tween_property(s, "albedo_color:a", 0.0, 0.5); w.chain().tween_callback(q.queue_free)
func embers(p: Vector3, tall: float) -> void: burst(p + Vector3.UP * tall * 0.3, 46, 1.5, 0.10, 2.4, Color(1.0, 0.72, 0.25), 3.5, true); burst(p + Vector3.UP * tall * 0.3, 10, 1.2, 0.7, 1.0, Color(1.0, 0.55, 0.15, 0.35), 1.8, true)
func shards(p: Vector3, c: Color) -> void: # solid pieces that fly and fall
	var q := CPUParticles3D.new(); q.amount = 16; q.lifetime = 0.9; q.one_shot = true; q.explosiveness = 1.0; q.direction = Vector3.UP; q.spread = 75; q.initial_velocity_min = 2.5; q.initial_velocity_max = 6.0; q.gravity = Vector3(0, -13, 0); q.angular_velocity_min = -500; q.angular_velocity_max = 500; q.scale_amount_min = 0.5; q.scale_amount_max = 1.6; var m := BoxMesh.new(); m.size = Vector3(0.10, 0.03, 0.08); var s := StandardMaterial3D.new(); s.albedo_color = c; m.material = s; q.mesh = m; add_child(q); q.global_position = p; q.emitting = true; get_tree().create_timer(1.2, false).timeout.connect(q.queue_free)
func bolt(p: Vector3) -> void: # lightning from the sky
	var q := MeshInstance3D.new(); var im := ImmediateMesh.new(); q.mesh = im; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(q); var side := (d.cam.global_basis.x * Vector3(1, 0, 1)).normalized()
	for k in 3:
		var x := 0.0; im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, light_mat([Color(0.35, 0.6, 1.0, 0.45), Color(0.9, 0.97, 1.0, 1.0), Color(0.5, 0.8, 1.0, 0.7)][k])); var w: float = [0.34, 0.08, 0.05][k]; var g := RandomNumberGenerator.new(); g.seed = 7 + k / 2 + int(p.x * 100.0)
		for i in 13: x = g.randf_range(-0.45, 0.45) * (1.0 if i < 12 else 0.0); var c := p + Vector3.UP * (12.0 - i) * 0.8 + side * x; im.surface_add_vertex(c - side * w); im.surface_add_vertex(c + side * w)
		im.surface_end()
	flash_light(p + Vector3.UP * 1.5, Color(0.6, 0.8, 1.0), 7.0, 0.3); star(p + Vector3.UP, 2.0, Color(0.7, 0.88, 1.0)); burst(p + Vector3.UP * 0.5, 24, 0.5, 0.1, 6.0, Color(0.6, 0.85, 1.0), -6.0, true); var u := create_tween(); u.tween_interval(0.10); u.tween_property(q, "transparency", 1.0, 0.16); u.tween_callback(q.queue_free)
func sparks(p: Vector3, c: Color) -> void: burst(p, 22, 0.35, 0.12, 7.0, c, -9.0, true)
static var bits := 0
func chunks(p: Vector3, what: String, n: int, speed: float, size := 0.1) -> void: # real pieces (Jolt): they fly, tumble, knock into each other and roll downhill
	for i in n:
		if bits > 46: return
		bits += 1; var b := RigidBody3D.new(); b.collision_layer = 8; b.collision_mask = 9; b.mass = 0.4; var s := size * randf_range(0.6, 1.7); var m: Mesh; var q := PhysicsMaterial.new(); q.friction = 0.9; q.bounce = 0.25; b.physics_material_override = q
		if what in ["clay", "slate"]: m = PrismMesh.new(); m.size = Vector3(1.7, 1.3, 0.28 if what == "clay" else 0.9) * s; m.left_to_right = randf(); m.material = _clay() if what == "clay" else lv.mat("mossy_rock", 2.0, Color(0.62, 0.64, 0.68))
		else: m = SphereMesh.new(); m.radius = s * 0.75; m.height = s * 1.2; m.radial_segments = 6; m.rings = 2; m.material = lv.mat("mossy_rock", 1.4, Color(0.75, 0.68, 0.58) if what == "stone" else Color(0.95, 0.70, 0.48))
		var o := MeshInstance3D.new(); o.mesh = m; b.add_child(o); var c := CollisionShape3D.new(); var x := BoxShape3D.new(); x.size = m.get_aabb().size * 0.8; c.shape = x; b.add_child(c); add_child(b); var a := randf() * TAU; b.global_position = p + Vector3(cos(a), 0, sin(a)) * randf_range(0.1, 0.35) + Vector3.UP * randf_range(0.1, 0.4); b.rotation = Vector3(randf(), randf(), randf()) * TAU
		b.linear_velocity = Vector3(cos(a), randf_range(0.7, 1.6), sin(a)) * speed * randf_range(0.4, 1.0); b.angular_velocity = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 16.0; var w := b.create_tween(); w.tween_interval(randf_range(3.0, 4.5)); w.tween_property(o, "scale", Vector3.ONE * 0.01, 0.4); w.tween_callback(b.queue_free); b.tree_exited.connect(func(): bits -= 1)
static var clay_mat: StandardMaterial3D
static func _clay() -> StandardMaterial3D:
	if clay_mat == null: clay_mat = StandardMaterial3D.new(); clay_mat.albedo_color = Color(0.72, 0.38, 0.22); clay_mat.roughness = 0.85
	return clay_mat
func smoke(p: Vector3, tall: float) -> void: # a beaten or arriving raider: grey smoke and glowing embers
	burst(p + Vector3.UP * tall * 0.4, 20, 1.2, 0.8, 2.6, Color(0.30, 0.26, 0.36, 0.45), 1.4); burst(p + Vector3.UP * tall * 0.4, 30, 1.3, 0.07, 3.2, Color(1.0, 0.55, 0.15), 2.5, true)
func impact(p: Vector3, heavy: bool, n: int) -> void: # white star, golden ring, sparks and the number
	sparks(p, Color(1.0, 0.75, 0.3)); star(p, 1.9 if heavy else 1.2, Bag.WEAPON[Bag.weapon].glow.lightened(0.4)); if n == 0 or (volley.on and not heavy): return
	var r := MeshInstance3D.new(); var m := TorusMesh.new(); m.inner_radius = 0.42; m.outer_radius = 0.5; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.albedo_color = Color(1.0, 0.8, 0.4, 0.9); m.material = s; r.mesh = m; add_child(r); r.global_position = p; r.look_at(d.cam.global_position); r.rotate_object_local(Vector3.RIGHT, PI / 2); r.scale = Vector3.ONE * 0.2
	var w := create_tween().set_parallel(); w.tween_property(r, "scale", Vector3.ONE * (2.4 if heavy else 1.4) * _near(p) * (0.7 if d.fpp else 1.0), 0.22); w.tween_property(s, "albedo_color:a", 0.0, 0.22); w.chain().tween_callback(r.queue_free)
	var l := Label3D.new(); l.text = str(n); l.font_size = 72 if heavy else 52; l.outline_size = 14; l.modulate = Color(1.0, 0.72, 0.2) if heavy else Color.WHITE; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.fixed_size = true; l.pixel_size = 0.0012; add_child(l); l.global_position = p + d.cam.global_basis.x * randf_range(-.6, .6) + Vector3.UP * randf_range(0.3, 0.8); var u := create_tween().set_parallel(); u.tween_property(l, "position:y", l.position.y + 0.8, 0.6); u.tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.2); u.chain().tween_callback(l.queue_free)
func p_shake(v: float) -> void: d.shake = maxf(d.shake, v)
func dust(p: Vector3) -> void: burst(p + Vector3.UP * 0.2, 24, 0.8, 0.8, 4.0, Color(0.62, 0.52, 0.40, 0.7))
func orb(p: Vector3, to: Dhira, dmg: float) -> void: # the shaman's slow fire
	var o := Node3D.new(); add_child(o); o.global_position = p; var h := MeshInstance3D.new(); var s := SphereMesh.new(); s.radius = 0.13; s.height = 0.26; s.material = light_mat(Color(1.0, 0.85, 0.45)); h.mesh = s; o.add_child(h); var l := OmniLight3D.new(); l.light_color = Color(1.0, 0.5, 0.15); l.light_energy = 2.5; l.omni_range = 4.0; o.add_child(l)
	for z in [[34, 0.5, 0.55, Color(1.0, 0.42, 0.08, 0.9), true], [16, 0.9, 0.4, Color(0.55, 0.14, 0.04, 0.5), true]]: var q := CPUParticles3D.new(); q.amount = z[0]; q.lifetime = z[1]; q.local_coords = false; q.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; q.emission_sphere_radius = 0.10; q.spread = 180; q.initial_velocity_max = 0.6; q.gravity = Vector3(0, 1.6, 0); var g := Gradient.new(); g.colors = PackedColorArray([z[3], Color(z[3], 0.0)]); q.color_ramp = g; var cv := Curve.new(); cv.add_point(Vector2(0, 1)); cv.add_point(Vector2(1, 0.25)); q.scale_amount_curve = cv; var m := QuadMesh.new(); m.size = Vector2.ONE * z[2]; m.material = _soft(z[4]); q.mesh = m; o.add_child(q)
	var v := (to.global_position + Vector3.UP * 0.9 - p).normalized() * 8.0; var t := 0.0; sound("fwoosh")
	while t < 2.2:
		await tree_.physics_frame; if get_tree().paused: continue
		t += get_physics_process_delta_time(); o.global_position += v * get_physics_process_delta_time()
		if o.global_position.distance_to(to.global_position + Vector3.UP * 0.8) < 0.65 and to.take_hit(dmg, p) != "miss": break
	sparks(o.global_position, Color(1.0, 0.6, 0.2)); o.queue_free()
var air_trail := 0.0; var trail: MeshInstance3D; var path := []
func _enter_tree() -> void: volley = Volley.new(); volley.raid = self; add_child(volley); finish_bow = Finish.new(); finish_bow.raid = self; add_child(finish_bow); finish_staff = FinishStaff.new(); finish_staff.raid = self; add_child(finish_staff)
func _process(_dt: float) -> void: # golden light following the staff
	if lv.dhira == null: return
	if trail == null: trail = MeshInstance3D.new(); trail.mesh = ImmediateMesh.new(); var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.cull_mode = BaseMaterial3D.CULL_DISABLED; s.vertex_color_use_as_albedo = true; trail.material_override = s; add_child(trail)
	var im: ImmediateMesh = trail.mesh; im.clear_surfaces()
	if not d.bow_on and ((d.whirl > 0.0 and not d.fpp) or d.combo >= 0 or (finish.glow and d.loose)):
		var o := d.staff.global_position; var y := d.staff.global_basis.y.normalized(); if d.whirl <= 0.0 and not d.loose: var g := d.skel.global_transform * d.skel.get_bone_global_pose(d.skel.find_bone("RightHandProp")); o = g.origin; y = g.basis.y.normalized()
		var was: Array = path[0] if path.size() > 0 else [o, y]
		for i in [0.25, 0.5, 0.75, 1.0]: path.push_front([was[0].lerp(o, i), (was[1] as Vector3).slerp(y, i) if absf(was[1].dot(y)) < 0.999 else y])
	elif path.size() > 0: path.resize(maxi(path.size() - 4, 0))
	while path.size() > 30: path.pop_back()
	if path.size() < 3: return
	var glow: Color = Bag.WEAPON[Bag.weapon].glow if d.whirl <= 0.0 else Color(0.75, 0.95, 1.0); if d.fpp: glow = glow.darkened(0.65)
	if d.whirl > 0.0: air_trail = 0.35
	else: air_trail = maxf(air_trail - _dt, 0.0) if d.combo < 0 and not finish.glow else 0.0
	var inner := 0.62; var top := 0.75 if air_trail <= 0.0 else 0.4
	if air_trail > 0.0: glow = Color(0.75, 0.95, 1.0) # only the two tips draw a thin line of air
	for e in [1.0, -1.0]:
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in path.size(): var k := pow(1.0 - float(i) / path.size(), 1.6); k *= smoothstep(0.7, 1.7, d.cam.global_position.distance_to(path[i][0] + path[i][1] * e)) if d.fpp else 1.0; im.surface_set_color(Color(glow.darkened(0.2), 0.0)); im.surface_add_vertex(path[i][0] + path[i][1] * e * inner); im.surface_set_color(Color(glow, k * top)); im.surface_add_vertex(path[i][0] + path[i][1] * e * 1.0)
		im.surface_end()
