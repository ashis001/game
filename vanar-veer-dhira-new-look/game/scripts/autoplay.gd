class_name AutoPlay extends Node
## Plays the whole level through the same stick and buttons a player uses, and takes pictures: godot -- play=<folder>
var lv; var dir := ""; var seen := {}; var t := 0.0; var stuck := 0.0; var last := Vector3.ZERO; var fps := []
static func make(l, d: String) -> AutoPlay: var a := AutoPlay.new(); a.lv = l; a.dir = d; return a
func _snap(n: String) -> void:
	if seen.has(n): return
	seen[n] = true; await get_tree().create_timer(1.3).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(dir + "/p_" + n + ".png"); print("SNAP ", n, " t=%.0f" % t, " at ", lv.dhira.global_position.snapped(Vector3.ONE * 0.1))
func _press(h: Hud, n: String) -> void:
	for on in [true, false]: var e := InputEventScreenTouch.new(); e.index = 7; e.pressed = on; e.position = h.spots()[n][0]; h._input(e)
func _physics_process(dt: float) -> void:
	t += dt; var d: Dhira = lv.dhira; var h: Hud = lv.hud; h.auto = true; fps.append(Engine.get_frames_per_second())
	if lv.story.state == "ask" and not seen.has("tap"): _snap("ask"); seen["tap"] = true; get_tree().create_timer(2.5).timeout.connect(func(): var e := InputEventScreenTouch.new(); e.index = 5; e.pressed = true; e.position = h.spots()["blow"][0]; h._input(e))
	if lv.story.state != "walk" and lv.story.state != "": _snap(lv.story.state)
	if lv.story.state == "scene" and not lv.story.from_tower and seen.has("scene") or lv.story.finished and seen.has("card"):
		if not seen.has("bye"): seen["bye"] = true; get_tree().create_timer(2.0).timeout.connect(func(): fps.sort(); print("DONE t=%.0f fps low5%% %d middle %d" % [t, fps[fps.size() / 20], fps[fps.size() / 2]]); get_tree().quit())
		return
	if d.frozen or not h.buttons_on or lv.story.state == "ask": h.move = Vector2.ZERO; return
	var p := d.global_position
	if d.climbing: h.move = Vector2(0, -1); _snap("climb"); return
	var tz := p.z - 3.0; var goal := Vector3(Ridge.path_x(tz), 0, tz)
	if p.z < lv.tower.z + 6.5: goal = lv.ladders[0].foot
	d.yaw = lerp_angle(d.yaw, atan2(p.x - goal.x, p.z - goal.z), 0.12); h.move = Vector2(0, -1 if p.z > lv.tower.z + 5.0 else -0.5)
	if p.z < 25.6 and p.z > 23.5 and not seen.has("hop"): seen["hop"] = true; h.pressed["jump"] = true
	if p.z < 45.0: _snap("run")
	if p.z < 12.0 and p.z > -30.0 and not d.fpp and not seen.has("fp1"): seen["fp1"] = true; _press(h, "view")
	if p.z < 0.0: _snap("first_person")
	if p.z < -30.0 and d.fpp and not seen.has("fp2"): seen["fp2"] = true; _press(h, "view")
	if p.z < -60.0: _snap("tower")
	stuck = stuck + dt if p.distance_to(last) < 0.02 else 0.0; last = p
	if stuck > 1.5: print("STUCK at ", p); h.pressed["jump"] = true; stuck = 0.0
	if t > 170.0: print("GAVE UP at ", p, " state ", lv.story.state); get_tree().quit()
