extends Node
## Pictures of finishing moves and falls, one sheet for each: see tools/moves.sh.   finish=<kind>:<move>,<kind>:<move>...  (move "fall-heavy", "fall-light": without a finishing move)
var fin; var out := ""; var step := 3
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; var raid = fin.raid; if "quiet" in raid: raid.quiet = true
	var list := PackedStringArray()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("finish="): list = a.trim_prefix("finish=").split(",")
		if a.begins_with("out="): out = a.trim_prefix("out=")
		if a.begins_with("step="): step = int(a.trim_prefix("step="))
	for i in 50: await get_tree().process_frame
	var d: Dhira = raid.d; raid.state = "walk"; raid.hud.fade.color.a = 0.0; raid.hud.say("", ""); d.cam_free = true; d.frozen = false; raid.lv.gilu.visible = false
	for l in list:
		var k := l.split(":"); if k[0] == "fpp": d.first_person(true); for i in 20: await get_tree().process_frame
		if k[0] == "fpp": continue
		var home: Vector3 = d.global_position; var dir := Vector3(sin(d.yaw), 0, cos(d.yaw)) * -1.0; d.model.rotation.y = d.yaw + PI
		var f := Foe.make(raid, k[0], Ridge.at(home.x + dir.x * 1.9, home.z + dir.z * 1.9)); raid.foes.append(f); f.tree_exiting.connect(func(): raid.foes.erase(f)); raid.add_child(f); f.state = "chase"; f.wait = 9.0; f.landed = true; f.hp = 1.0; f.play("Idle"); f.model.rotation.y = d.yaw
		if f.kind == "gargoyle": f.lift = 1.4
		for i in (8 if not "movie" in OS.get_cmdline_user_args() else 24): await get_tree().process_frame
		var pics: Array[Image] = []; raid.finish.ago = 99.0; d.combo = 0 # noqa
		if k[1].begins_with("fall"): d.combo = -1; f.hurt(20.0, d.global_position, k[1] == "fall-heavy")
		else: Finish.turn[k[0]] = maxi(Finish.MOVES.get(k[0], []).find(k[1]), 0); raid.striking = true; f.hurt(20.0, d.global_position, true); raid.striking = false
		var n := 0; var after := 0
		if "movie" in OS.get_cmdline_user_args(): # only plays, for tools/film.sh
			while raid.finish.on or after < 22: await get_tree().process_frame; after += 0 if raid.finish.on else 1
			after = 999
		while pics.size() < 36 and after < (26 if not k[1].begins_with("fall") else 75):
			await RenderingServer.frame_post_draw
			if n % step == 0:
				var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8)
				if "full" in OS.get_cmdline_user_args(): im.save_jpg(out + "/full_%03d.jpg" % n, 0.9)
				im.resize(480, 270, Image.INTERPOLATE_BILINEAR); pics.append(im)
			n += 1; if not raid.finish.on: after += 1
			await get_tree().process_frame
		if pics.is_empty(): pics.append(Image.create(480, 270, false, Image.FORMAT_RGB8))
		var rows := ceili(pics.size() / 6.0); var s := Image.create(480 * 6, 270 * maxi(rows, 1), false, Image.FORMAT_RGB8)
		for i in pics.size(): s.blit_rect(pics[i], Rect2i(0, 0, 480, 270), Vector2i(i % 6 * 480, i / 6 * 270))
		if after < 999: s.save_jpg(out + "/" + l.replace(":", "_") + ("_fpp" if d.fpp else "") + ".jpg", 0.86); print("SHEET ", l, " pictures ", pics.size(), " frames ", raid.finish.frames, " done ", f.done if is_instance_valid(f) else true)
		if is_instance_valid(f): f.queue_free()
		for i in 25: await get_tree().process_frame
		d.global_position = home; d.velocity = Vector3.ZERO
	get_tree().quit()
