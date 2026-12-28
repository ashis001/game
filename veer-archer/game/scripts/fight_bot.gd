class_name FightBot extends Node
## Plays the fights with the same touch buttons as a player: godot -- play=<folder> [fight=2] [lazy]   (lazy never defends, to test losing)
var lv; var dir := ""; var seen := {}; var t := 0.0; var fps := []; var tag := ""; var lazy := false; var next := 0.0; var low := 100.0; var menu_t := 0.0; var seen_kills := 0; var until := -1; var perched := 0; var cut_t := 0.0; var shots := 0; var view_t := 0.0; var hop_t := 6.0; var shot_t := 0.0
static func make(l, d: String) -> FightBot: var a := FightBot.new(); a.lv = l; a.dir = d; return a
func _ready() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("until="): until = int(a.trim_prefix("until="))
	process_mode = Node.PROCESS_MODE_ALWAYS; lazy = "lazy" in OS.get_cmdline_user_args(); lv.hud.pressed.clear(); tag = "lazy_" if lazy else "f%d_" % Raid.from_fight
func snap(n: String, late := 0.0) -> void:
	if seen.has(n): return
	if "nopics" in OS.get_cmdline_user_args(): seen[n] = true; return
	seen[n] = true; await get_tree().create_timer(late).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(dir + "/" + tag + n + ".png"); print("SNAP ", tag, n, " t=%.0f hp=%.0f" % [t, lv.dhira.hp])
var limit := 300.0
func finished() -> bool: return lv.hunt != null # level 1 is won, the jungle begins
func onward(p: Vector3) -> Vector3: return Vector3(Ridge.path_x(p.z - 3.0), 0, p.z - 3.0)
var last_us := 0
func _process(_dt: float) -> void: # frames that took too long, and when
	if "skipfilms" in OS.get_cmdline_user_args() and lv.raid and lv.raid.cut and Engine.get_physics_frames() % 20 < 3: lv.raid.hud.skip = true # taps through every entrance
	var now := Time.get_ticks_usec(); if last_us > 0 and now - last_us > 70000: print("SLOW %d ms at t=%.1f state=%s cut=%s" % [(now - last_us) / 1000, t, lv.raid.state, lv.raid.film.who if lv.raid.cut else "-"])
	last_us = now
var inside := 0 # frames with the camera inside a boulder or trunk
var film_s := 0.0 # seconds spent in entrances
func press(n: String, on := true) -> void: var e := InputEventScreenTouch.new(); e.index = 7 + n.length(); e.pressed = on; e.position = lv.hud.spots()[n][0]; lv.hud._input(e)
func tap(n: String) -> void: press(n); press(n, false)
var eye := [0, 0, 0, 9.0, 0] # FPP fight frames, frames with an enemy's bone nearer than 0.5 m and in view, the longest run of them, the nearest, the present run
var who_ := ""; var swap_w := 0.0
func _eye() -> void:
	var d: Dhira = lv.dhira; if not d.fpp or lv.raid.cut or lv.raid.foes.is_empty(): return
	eye[0] += 1; var c := d.cam.global_transform.affine_inverse(); var m := 9.0
	for f: Foe in lv.raid.foes:
		if f.state in ["gone", "enter"] or f.away() > 6.0: continue
		for i in f.sk.get_bone_count(): var q: Vector3 = c * (f.sk.global_transform * f.sk.get_bone_global_pose(i).origin); if q.z < 0.0 and absf(q.y) < -q.z * 0.8 + 0.2 and absf(q.x) < -q.z * 1.3 + 0.2: if q.length() < m: m = q.length(); who_ = "%s %s t%.2f away %.2f room %.2f bone %s leap %.2f" % [f.kind, f.state, f.t, f.away(), f.room(), f.sk.get_bone_name(i), d.leap]
	eye[3] = minf(eye[3], m)
	if m < 0.5 and eye[4] % 8 == 0: print("NEAR %.2f " % m, who_)
	if m < 0.5: eye[1] += 1; eye[4] += 1; eye[2] = maxi(eye[2], eye[4])
	else: eye[4] = 0
func _physics_process(dt: float) -> void:
	_eye()
	if lv.raid.cut: film_s += dt
	var pq := PhysicsPointQueryParameters3D.new(); pq.position = lv.dhira.cam.global_position; pq.collision_mask = 16; if not lv.get_world_3d().direct_space_state.intersect_point(pq, 1).is_empty(): inside += 1
	t += dt; next -= dt; var r: Raid = lv.raid; var h: Hud = lv.hud; var d: Dhira = lv.dhira; h.auto = true; fps.append(Engine.get_frames_per_second()); low = minf(low, d.hp)
	if r.shown > 0: snap("storm%d" % r.fight, 0.03)
	if d.global_position.y > Ridge.height(d.global_position.x, d.global_position.z) + 1.0 and not r.cut and d.leap <= 0.0 and d.is_on_floor(): perched += 1
	if finished() and "goon" in OS.get_cmdline_user_args() and not self is HuntBot: print("ON INTO THE JUNGLE at ", d.global_position.snapped(Vector3.ONE)); lv.add_child(HuntBot.make2(lv, dir)); queue_free(); return
	if finished() or r.state.begins_with("card") or t > limit or (until >= 0 and r.fight == until and r.state == "walk"):
		snap(r.state, 0.4)
		if "goon" in OS.get_cmdline_user_args() and r.state.begins_with("card"): # presses the first button of the card, once
			if not seen.has("goon"): seen["goon"] = true; await get_tree().create_timer(1.0).timeout; for b in lv.hud.find_children("*", "Button", true, false): if b.text in ["Into the jungle", "Try again"]: print("PRESS ", b.text, " home ", Bag.wild.get("home"), " stage ", Bag.stage, " freed ", Bag.wild.get("freed")); b.pressed.emit(); break
			return
		if not seen.has("bye"): seen["bye"] = true; get_tree().create_timer(1.6).timeout.connect(func(): fps.sort(); print("EYE fight frames %d, enemy in the face %d, longest %d frames, nearest %.2f m" % [eye[0], eye[1], eye[2], eye[3]]); print("BOW largest size %.3f" % lv.dhira.archer.big); print("FILM %.1f s, camera inside something: %d frames" % [film_s, inside]); print("DONE %s state=%s t=%.0f beaten=%d blows=%d lowest_hp=%.0f level=%d coins=%d weapon=%s best=%d perched=%d fps low5%% %d middle %d" % [tag, r.state, t, r.beaten, r.blows, low, Bag.level, Bag.coins, Bag.weapon, r.best, perched, fps[fps.size() / 20], fps[fps.size() / 2]]); get_tree().quit())
		return
	if r.menu:
		menu_t += dt
		if menu_t > 0.45: snap("shop" if r.menu.shop else "cards")
		if menu_t > 0.9:
			menu_t = 0.0
			if not r.menu.shop: r.menu.picks[0].pressed.emit()
			elif not seen.has("bought") and not r.menu.picks[3].disabled: seen["bought"] = true; r.menu.picks[3].pressed.emit()
			else: r.menu.closer.pressed.emit()
		return
	if "mix" in OS.get_cmdline_user_args() and h.buttons_on and not r.cut: # for the video: the second fight from the chest, and more jumps on the way
		var want: bool = r.fight == 1 and r.state != "walk"
		if want != d.fpp and t > view_t: view_t = t + 1.0; tap("view")
		if r.foes.is_empty() and r.state == "walk" and t > hop_t and h.move.length() > 0.5: hop_t = t + 3.2; tap("jump")
	if not r.cut: cut_t = 0.0
	else:
		cut_t += dt; var who: String = r.film.who; for m in [0.35, 0.8, 1.3, 2.0, 2.6]: if cut_t > m: snap("in_%s_%d" % [who, int(m * 100)])
	if not h.buttons_on: return
	if d.fpp and d.combo >= 0 and shots < 24:
		shot_t += dt; if shot_t > 0.1: shot_t = 0.0; shots += 1; snap("swing%02d" % shots)
	if d.charge >= 100.0 and d.leap <= 0.0 and r.nearest(d.global_position, 9.0 if d.bow_on else 5.0) and not lazy: tap("leap"); snap("leap%d" % r.fight, 0.45); snap("slam%d" % r.fight, 0.85)
	if r.beaten_now > seen_kills: seen_kills = r.beaten_now; snap("kill%d" % r.fight, 0.10); snap("burn%d" % r.fight, 1.5)
	if r.chest and not r.chest.opened and r.chest.age > 0.35: snap("box%d" % r.fight)
	if r.chest and r.chest.opened: snap("chest%d" % r.fight, 0.55); if r.state == "calm" and not seen.has("shopped") and Bag.coins >= 180: seen["shopped"] = true; tap("bag")
	var f := r.nearest(d.global_position, 30.0); var p := d.global_position; var goal: Vector3
	if f: goal = f.global_position
	elif r.chest and not r.chest.opened: goal = r.chest.global_position
	else: goal = onward(p)
	d.yaw = lerp_angle(d.yaw, atan2(p.x - goal.x, p.z - goal.z), 0.10); var far := Vector2(p.x - goal.x, p.z - goal.z).length()
	if f == null: h.move = Vector2(0, -1); press("block", false); if p.z < 26.0 and p.z > 23.6 and not seen.has("hop"): seen["hop"] = true; tap("jump")
	if f == null and r.fight < 0 and p.z < 60.0: snap("jumpstart", 0.0); if not seen.has("hop2"): seen["hop2"] = true; tap("jump")
	if f == null: return
	if ("both" in OS.get_cmdline_user_args() and d.bow_on == (int(t / 11.0) % 2 == 1)) and swap_w <= 0.0: swap_w = 1.0; tap("swap"); snap("swap", 0.2)
	swap_w -= dt; var bow := d.bow_on; h.move = Vector2(0, -1) if far > (7.5 if bow else 1.7) + f.girth or not r.film.sees(p + Vector3.UP * 1.3, r.middle(f)) else (Vector2(0.45, 0.9) if bow and far < 3.4 + f.girth else Vector2.ZERO); if d.combo >= 0: snap("combo%d" % r.fight, 0.05)
	if lazy: h.move = Vector2.ZERO if far < 3.0 else h.move; if d.hp < 60.0: snap("hurt")
	if lazy: return
	var danger := false; for q in r.foes: if q.state == "blow" and q.ring.visible and q.t > 0.30 and q.global_position.distance_to(p) < q.k.reach + 0.8 and q.kind != "shaman": danger = true
	if danger and d.combo < 0 and next <= 0.0:
		if r.beaten % 2 == 1 and f.kind != "troll": press("block"); snap("block", 0.15); get_tree().create_timer(0.5).timeout.connect(func(): press("block", false)); next = 0.6
		else: h.move = Vector2(0.9, 0.4); tap("dodge"); snap("dodge%d" % r.fight, 0.16); next = 0.6
	elif not danger and far < (9.5 if bow else 2.4) + f.girth and next <= 0.0: tap("attack"); next = 0.16; snap("impact%d" % r.fight, 0.38)
