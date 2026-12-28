class_name Hunt extends Raid
## Level 2: free the jungle camp by camp. No end: every camp makes the next one a little harder, every fourth has a big one.
var carried := false; var named := false; var good := Vector3.ZERO; var quiet := false; var camp := Vector2i(9999, 0); var way: Array[Vector2i] = []; var line := PackedVector2Array(); var walked := 0.0; var was := Vector3.ZERO; var next := 12.0; var look_t := 0.0; var fled := false; var freed_now := 0; var gilu_a: AnimationPlayer; var spark := 0.0
func _pots() -> void: pass
func _ready() -> void:
	most = 4; bold = 0.55; tough = 1; needs = "The jungle still needs you."; title_ = "LEVEL 2  ·  THE DEEP JUNGLE"; show_bag(); _run()
func _run() -> void:
	await get_tree().process_frame; Sfx.setup(); air = sound("jungle", 0.0, true); drums = sound("drums", 0.0, true); music = sound("music", 0.0, true); _tune()
	for a in [air, drums, music]: a.process_mode = PROCESS_MODE_ALWAYS
	drums.volume_db = -60; music.volume_db = -60; hud.show_bar = true; hud.map = Chart.new(); hud.map.hunt = self; hud.pad.add_child(hud.map); gilu_a = lv.gilu.find_children("*", "AnimationPlayer", true, false)[0]; was = d.global_position; film = Entry.new(); film.raid = self; add_child(film); _plan()
	if carried: # straight on from level 1: no film, no curtain
		air.volume_db = -60; _fade(air, "jungle", true); d.frozen = false; hud.controls(true); state = "walk"; tip("The raiders ran into the jungle! Come, I know the way!", 5.0); return
	named = true; if quiet: return
	d.yaw = _ahead_yaw(); d.model.rotation.y = d.yaw + PI
	if Bag.wild.home == Vector2i.ZERO and Bag.wild.freed == 0: await film.jungle(); tip("The raiders ran into the jungle! Follow me, and look at the map!", 5.0)
	else: create_tween().tween_property(hud.fade, "color:a", 0.0, 1.0); tip("Welcome back! Tap the map to see the whole jungle.", 4.0)
	state = "walk"
func _pos() -> Vector2: return Vector2(d.global_position.x, d.global_position.z)
func wanted(c: Vector2i) -> bool: return Wild.kind(c) == "camp" and not Bag.wild.done.has(c)
func _plan() -> void: # the way over the trails to the nearest raider camp
	var c := Wild.cell(_pos()); way = Wild.route(c, wanted); if wanted(c): way.assign([c])
	line = PackedVector2Array()
	if c == Vector2i.ZERO and d.global_position.z > Wild.START + 4.0: # from the hilltop, past the tower and down the slope
		var z := d.global_position.z; while z > Wild.START: line.append(Vector2(Ridge.walk_x(z), z)); z -= 2.0
	var best := 4.0; var from := c # Dhira may still be on the trail that leads to c: then the line begins there
	for n in Wild.ways(c):
		var t := Wild.trail(n, c); for i in range(t.size() / 2, t.size()): var e := t[i].distance_to(_pos()); if e < best: best = e; from = n
	if from != c and (way.size() < 2 or from != way[1]): var t := Wild.trail(from, c); line.append_array(t.slice(t.size() / 2))
	if way.size() == 1 and line.is_empty(): line = PackedVector2Array([_pos(), Wild.spot(c)])
	for i in way.size() - 1: line.append_array(Wild.trail(way[i], way[i + 1]))
func _on_line() -> int: # the point of the way that is nearest to Dhira
	var p := _pos(); var b := 0; var far := 1e9
	for i in line.size(): var e := line[i].distance_to(p); if e < far: far = e; b = i
	return b
func ahead(m: float) -> Vector2: # the point m metres further on the way
	if line.is_empty(): return _pos()
	var i := _on_line(); var s := 0.0
	while i < line.size() - 1 and s < m: s += line[i].distance_to(line[i + 1]); i += 1
	return line[i]
func left() -> float: # metres still to go
	var i := _on_line(); if line.is_empty(): return 0.0
	var s := _pos().distance_to(line[i]); while i < line.size() - 1: s += line[i].distance_to(line[i + 1]); i += 1
	return s
func _ahead_yaw() -> float: var q := _pos() - ahead(9.0); return atan2(q.x, q.y)
# ---- walking
func _fell() -> void:
	var g := Ridge.height(d.global_position.x, d.global_position.z)
	if d.global_position.y < g - 4.0: d.global_position.y = g + 0.4; d.velocity = Vector3.ZERO
func _bounds() -> void: # the old ridge may be walked again, but only near its path
	var p := d.global_position; if p.z > -108.0 and (absf(p.x - Ridge.path_x(p.z)) > 13.0 or p.z > 76.0): d.global_position.x = good.x; d.global_position.z = good.z
	else: good = p
func _boss() -> void:
	hud.boss = -1.0
	for f in foes:
		if f.kind in ["troll", "minotaur"] and f.state != "gone":
			hud.boss_name = "Cave Troll" if f.kind == "troll" else "Horned Brute"; hud.boss = maxf(f.hp / f.k.hp, 0.0); hud.pad.queue_redraw()
			if calls < 1 and f.hp < f.k.hp * 0.5 and state == "fight" and not cut: calls = 1; for s in [-4.0, 4.0]: spawn("soldier" if s < 0 else "hound", Wild.spot(camp) + Vector2(s, -3.0)); tip("It called for help!", 2.5)
func _physics_process(dt: float) -> void:
	super(dt); if lv.dhira == null or hud.map == null: return
	if hud.take("map") and menu == null and not d.down and not cut: Atlas.open_(self)
	if not named and d.global_position.z < -112.0: named = true; sound("arrive"); film._name("THE DEEP JUNGLE", "Level 2", Color(0.55, 1.0, 0.4)); get_tree().create_timer(3.4, false).timeout.connect(func(): if not cut: film._unname())
	_guide(dt); if quiet: return
	var p := _pos(); var c := Wild.cell(p); var gap := Wild.spot(c).distance_to(p); look_t -= dt
	if look_t <= 0.0:
		look_t = 0.4; hud.map.queue_redraw(); if state == "walk" or state == "calm": _plan()
		if gap < Wild.ROOM[Wild.kind(c)] + 13.0 and not Bag.wild.seen.has(c): Bag.wild.seen[c] = 1; Bag.save(); if c != Vector2i.ZERO: found(c)
		if state == "walk" and not way.is_empty(): hud.task.text = "Raider camp %d:  %d m" % [Bag.wild.freed + 1, int(left())]
	if (state == "fight" or state == "ambush") and not cut and p.distance_to(Wild.spot(camp) if state == "fight" else Vector2(was.x, was.z)) > 34.0: fled = true; for f in foes.duplicate(): smoke(f.global_position, f.k.tall); f.queue_free()
	if state != "walk": return
	walked += Vector2(d.global_position.x - was.x, d.global_position.z - was.z).length(); was = d.global_position
	if wanted(c) and gap < Wild.ROOM.camp + 0.5: camp = c; _camp(c)
	elif walked > next and gap > 17.0 and p.y < -94.0 and Wild.at(p).z < 2.0: _ambush()
func found(c: Vector2i) -> void:
	var k := Wild.kind(c); if k == "camp": return
	word(d.global_position + Vector3.UP * 2.2, {"treasure": "Treasure glade!", "fruit": "Mango grove!", "pool": "Lotus pool", "stones": "Old stones"}[k], Color(0.85, 1.0, 0.6), 62, 1.8); sound("choose")
	if k == "pool" and not Bag.wild.done.has(c): Bag.wild.done[c] = 1; tip("Rest a little. The pool gives your strength back.", 3.5); d.heal(999.0); burst(d.global_position + Vector3.UP, 30, 1.4, 0.09, 1.6, Color(0.5, 1.0, 0.8), 1.5, true)
	if k == "fruit": Bag.wild.done[c] = 1
	Bag.save()
func _guide(dt: float) -> void: # Gilu runs ahead on the trail, waits, looks back
	var g: Node3D = lv.gilu; g.visible = (state == "walk" or state == "calm") and not cut and foes.is_empty()
	if not g.visible or line.is_empty(): return
	var here := Vector2(g.position.x, g.position.z); var p := _pos(); if here.distance_to(p) > 22.0: var q := ahead(5.0); here = q
	var to := ahead(3.8); var on := to - ahead(2.0); if on.length() > 0.1: to += on.normalized().orthogonal() * -1.05 # beside the trail, so Dhira does not hide Gilu
	if state == "calm" and is_instance_valid(chest): to = Vector2(chest.global_position.x + 1.5, chest.global_position.z)
	var v := to - here; var run := v.length() > (0.4 if gilu_a.current_animation == "Run" else 2.2)
	if run: here += v.normalized() * minf(6.4 * dt, v.length()); g.rotation.y = lerp_angle(g.rotation.y, atan2(v.x, v.y), 1.0 - exp(-dt * 10.0))
	else: var b := p - here; g.rotation.y = lerp_angle(g.rotation.y, atan2(b.x, b.y), 1.0 - exp(-dt * 6.0))
	var n := "Run" if run else "Idle"; if gilu_a.current_animation != n: gilu_a.play(n, 0.15)
	g.position = Ridge.at(here.x, here.y); g.scale = Vector3.ONE * 2.2; spark -= dt # a squirrel is small: golden sparks show where Gilu runs
	if spark <= 0.0: spark = 0.14 if run else 0.5; burst(g.position + Vector3.UP * 0.5, 7, 1.1, 0.12, 0.7, Color(1.0, 0.82, 0.30), 0.4, true)
# ---- fights
func spawn(k: String, p: Vector2) -> void:
	var v := p - _pos(); if v.length() < 6.0: p = _pos() + v.normalized() * 6.0
	var f := Foe.make(self, k, Ridge.at(p.x, p.y) + Vector3.UP * 0.15); var s := 1.0 + 0.09 * minf(Bag.wild.freed, 25.0); f.k = f.k.duplicate(); f.k.hp *= s * (2.5 if not f.big else 2.0); f.k.dmg *= 1.55 + (s - 1.0) * 0.5; f.k.speed *= 1.18; f.k.coins = int(f.k.coins * s); f.hp = f.k.hp; foes.append(f); f.tree_exiting.connect(func(): foes.erase(f); beaten += 1; free_turn(f)); add_child(f)
func waves(n: int) -> Array: # what waits in the n-th camp
	if n < 4: return [[["soldier", "soldier", "soldier"], ["hound", "shaman", "hound"]], [["hound", "soldier", "soldier", "hound"], ["gargoyle", "lizard", "soldier"]], [["soldier", "shaman", "soldier", "hound"], ["gargoyle", "lizard", "gargoyle"]], [["soldier", "lizard", "soldier", "shaman"], ["minotaur"]]][n]
	var g := RandomNumberGenerator.new(); g.seed = hash(camp) + n; if n % 4 == 3: return [["gargoyle", "gargoyle"], ["troll" if n % 8 == 7 else "minotaur"]]
	var r := []; var cost := {"soldier": 1.0, "hound": 1.0, "shaman": 1.4, "gargoyle": 1.5, "lizard": 2.0}
	for w in 2 + int(n > 9):
		var l := []; var m := 3.4 + minf(n, 16.0) * 0.22
		while m > 0.7 and l.size() < 5: var k: String = cost.keys()[g.randi() % 5]; if l.count(k) < 2 or k == "soldier": l.append(k); m -= cost[k]
		r.append(l)
	return r
func _camp(c: Vector2i) -> void:
	state = "fight"; fight = Bag.wild.freed; calls = 0; fled = false; var o := Wild.spot(c); var list := waves(fight); _drum(true); hud.task.text = "Free the camp!"; hud.say("", "")
	for w in list.size():
		if w > 0: _fade(drums, "drums", true)
		var v := (o - _pos()).normalized() if o.distance_to(_pos()) > 2.0 else -Vector2(sin(d.yaw), cos(d.yaw)); var m: int = list[w].size()
		for i in m: spawn(list[w][i], o + v * (3.2 + (i % 2) * 1.6) + v.orthogonal() * (i - (m - 1) / 2.0) * 2.8)
		await meet()
		if "gargoyle" in list[w] and said("garg"): tip("It is made of stone and flies! Shoot it out of the sky!", 3.5)
		if "minotaur" in list[w]: tip("Dodge when it runs! Let it hit a tree!", 4.0)
		while foes.size() > 0: await tree_.physics_frame
		if d.down: return
		if fled: _drum(false); state = "walk"; was = d.global_position; tip("They went back to their camp. Come again when you are ready.", 3.5); return
		await wait(1.0); await level_cards()
	_drum(false); state = "calm"; freed_now += 1; Bag.wild.freed += 1; Bag.wild.done[c] = 1; Bag.wild.home = c; Bag.wild.seen[c] = 1; Bag.save(); if lv.rooms.has(c): lv.rooms[c].freed()
	sound("levelup"); word(d.global_position + Vector3.UP * 2.4, "CAMP FREED!", Color(0.65, 1.0, 0.45), 90, 2.2); wave_ring(d.global_position, 5.0, Color(0.6, 1.0, 0.4)); hud.task.text = "Open the treasure chest!"
	var g := {"coins": 45 + 9 * fight, "lotus": 1 + int(fight % 4 == 3) * 2, "weapon": {1: "spear", 3: "storm"}.get(fight, "")}; chest = _reward(g); while not chest.opened: await tree_.physics_frame
	await wait(2.4); await level_cards(); d.heal(40.0); var old := chest; chest = null; get_tree().create_timer(6.0).timeout.connect(func(): if is_instance_valid(old): old.queue_free())
	was = d.global_position; walked = 0.0; next = randf_range(16.0, 26.0); _plan(); state = "walk"; tip("Another camp is free! I know the way to the next one." if fight != 3 else "You beat the big one! The jungle goes on and on. Come!", 4.0)
func _ambush() -> void:
	var l: Array = [["soldier", "hound", "soldier"]] if Bag.wild.freed < 1 else [["soldier", "soldier", "hound"], ["hound", "hound", "soldier"], ["lizard", "soldier"]] if Bag.wild.freed < 3 else [["hound", "hound", "soldier", "soldier"], ["gargoyle", "soldier", "hound"], ["lizard", "lizard"], ["gargoyle", "gargoyle", "soldier"], ["shaman", "soldier", "lizard"]]; var k: Array = l.pick_random(); var q := ahead(10.0)
	if q.distance_to(_pos()) < 6.0 or Wild.at(q).y > 1.5: walked = next - 8.0; return
	state = "ambush"; fled = false; was = d.global_position; _drum(true); hud.task.text = "Ambush!"; hud.say("", ""); var v := (q - _pos()).normalized()
	for i in k.size(): spawn(k[i], q + v.orthogonal() * (i - (k.size() - 1) / 2.0) * 2.0 + v * (i % 2) * 1.5)
	await meet(); while foes.size() > 0: await tree_.physics_frame
	if d.down: return
	_drum(false); if not fled: await wait(0.8); await level_cards()
	was = d.global_position; walked = 0.0; next = randf_range(30.0, 50.0); state = "walk"
func treasure(room: Room, p: Vector3, g: Dictionary) -> void: var l := Loot.place(self, "chest", p, g); room.tree_exiting.connect(func(): if is_instance_valid(l): l.queue_free())
func chest_opened(c: Loot) -> void:
	super(c); if c.gift.has("cell"): Bag.wild.done[c.gift.cell] = 1; Bag.save(); if state == "walk": walked = maxf(walked, next - 25.0)
