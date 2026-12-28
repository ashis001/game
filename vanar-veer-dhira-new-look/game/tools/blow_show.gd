extends Node
## Films or photographs the demons' own attacks in the real game: tools/blows.sh.   blows=<kind>:<move>,...   Dhira stands still and is hit; "block" holds the staff up; "away" steps back in time
var fin; var out := ""
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; var raid = fin.raid; var u := OS.get_cmdline_user_args(); if "quiet" in raid: raid.quiet = true
	var list := PackedStringArray(); var movie: bool = "movie" in u; var step := 2; var side := 1.0
	for a in u:
		if a.begins_with("blows="): list = a.trim_prefix("blows=").split(",")
		if a.begins_with("out="): out = a.trim_prefix("out=")
		if a.begins_with("step="): step = int(a.trim_prefix("step="))
	for i in 50: await get_tree().process_frame
	var d: Dhira = raid.d; raid.state = "walk"; raid.hud.fade.color.a = 0.0; raid.hud.say("", ""); raid.lv.gilu.visible = false; raid.hud.visible = false; var home: Vector3 = d.global_position; var cam := Camera3D.new(); cam.fov = 42; add_child(cam)
	if "fpp" in u: d.first_person(true)
	else: cam.current = true
	for l in list:
		var k := l.split(":"); var dir := Vector3(sin(d.yaw), 0, cos(d.yaw)) * -1.0; d.model.rotation.y = d.yaw + PI; d.hp = 100.0; var tall: float = Foe.KIND[k[0]].tall; var from: float = {"Dash": 4.6, "Pounce": 4.2}.get(k[1], 2.6 if k[0] != "troll" and k[0] != "minotaur" else 3.8); if k[0] == "shaman" and not k[1].begins_with("Cut"): from = 5.0
		var f := Foe.make(raid, k[0], Ridge.at(home.x + dir.x * from, home.z + dir.z * from)); raid.foes.append(f); f.tree_exiting.connect(func(): raid.foes.erase(f)); raid.add_child(f); f.state = "chase"; f.wait = 9.0; f.landed = true; f.play("Idle"); f.model.rotation.y = d.yaw; Foe.force = k[1]; raid.turns.clear(); raid.turns.append(f)
		if f.kind == "gargoyle": f.lift = 1.4
		var mid := home + dir * from * 0.42 + Vector3.UP * maxf(1.0, tall * 0.5); var r := dir.cross(Vector3.UP) * side; side = -side if movie else side; cam.global_position = mid + (r * 0.92 - dir * 0.38).normalized() * (1.7 + tall * 1.25) + Vector3.UP * 0.35; cam.look_at(mid)
		for i in (6 if not movie else 14): await get_tree().physics_frame
		f._start_blow(k[1] == "Dash"); f.wait = 9.0; var pics: Array[Image] = []; var n := 0; var end := f.span + (0.35 if not (f.big and f.how in ["over", "horn"]) else 1.0)
		while is_instance_valid(f) and n < int(end * 60.0 / (1 if not movie else 2)) and n < 330:
			if movie: await get_tree().process_frame
			else:
				await RenderingServer.frame_post_draw
				if n % step == 0 and pics.size() < 48: var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(480, 270, Image.INTERPOLATE_BILINEAR); pics.append(im)
				await get_tree().process_frame
			n += 1; f.wait = 9.0
		if not movie:
			var s := Image.create(480 * 6, 270 * ceili(pics.size() / 6.0), false, Image.FORMAT_RGB8); for i in pics.size(): s.blit_rect(pics[i], Rect2i(0, 0, 480, 270), Vector2i(i % 6 * 480, i / 6 * 270))
			s.save_jpg(out + "/" + l.replace(":", "_") + ("_fpp" if d.fpp else "") + ".jpg", 0.86); print("SHEET ", l, " hp left ", d.hp, " span ", snappedf(end, 0.01), " lands ", f.land)
		if is_instance_valid(f): f.queue_free()
		for i in (12 if movie else 20): await get_tree().process_frame
		d.global_position = home; d.velocity = Vector3.ZERO; d.hurt = 0.0
	get_tree().quit()
