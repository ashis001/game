extends Node3D
## Close pictures of every demon in plain light: whole body, face, both hands.   godot --path . res://tools/rigview.tscn -- out=DIR [clip=Idle at=0.5]
func _ready() -> void:
	var out := ""; var clip := ""; var at := 0.0; var names := ["FootSoldier", "CaveTroll", "Minotaur", "LizardWarrior", "GoblinShaman", "Gargoyle", "Hellhound"]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("out="): out = a.trim_prefix("out=")
		if a.begins_with("clip="): clip = a.trim_prefix("clip=")
		if a.begins_with("at="): at = float(a.trim_prefix("at="))
		if a.begins_with("who="): names = Array(a.trim_prefix("who=").split(","))
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0.45, 0.5, 0.52); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(0.8, 0.85, 0.9); e.environment.ambient_light_energy = 0.6; add_child(e)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-35, 30, 0); l.light_energy = 1.4; add_child(l)
	var c := Camera3D.new(); c.fov = 30; add_child(c); c.current = true
	for n in names:
		var m: Node3D = load("res://assets/characters/" + n + "_game.glb").instantiate(); add_child(m); var sk: Skeleton3D = m.find_children("*", "Skeleton3D", true, false)[0]; var an: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]
		var sk_: String = "res://assets/characters/skins/" + (n if n != "Hellhound" else "Hellhound_fur") + ".png"
		for g in m.find_children("*", "MeshInstance3D", true, false):
			if Life.is_face(g): g.set_surface_override_material(0, Life.face(n)); continue
			if ResourceLoader.exists(sk_) and not str(g.name).contains("Eye"): var o := StandardMaterial3D.new(); o.albedo_texture = load(sk_); o.roughness = 0.8; o.normal_enabled = true; o.normal_texture = (g.mesh.surface_get_material(0) as BaseMaterial3D).normal_texture; g.set_surface_override_material(0, o)
		if clip != "" and an.has_animation(clip): an.play(clip); an.seek(at, true); an.pause()
		else: an.stop(); sk.reset_bone_poses()
		var li := Life.born(sk, n, m); if "live" in OS.get_cmdline_user_args(): li.look = 1.0; li.mood = 0.6; li.grip = 1.0; li.goal = Vector3(0.6, 1.4, 4.0); li.say(1.0, 60.0); li.next_blink = 99.0; an.play(clip if clip != "" else "Idle"); for i in 40: await get_tree().process_frame
		await get_tree().process_frame; await get_tree().process_frame
		var head := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head")).origin; var lh := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("LeftHand")).origin; var rh := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("RightHand")).origin
		var tall := maxf(head.y * 1.2, 0.8); var beast: bool = n in ["Gargoyle", "Hellhound"]; var r := tall * (0.62 if not beast else 0.8); var pics := []
		var s := tall * 0.30
		var views := [[Vector3(0, tall * 0.52, 0), Vector3(0.35, 0.1, 1), r * 2.0], [head + Vector3(0, s * 0.3, 0), Vector3(0.0, 0.0, 1), s * 1.5], [head + Vector3(0, s * 0.3, 0), Vector3(1, 0.05, 0.35), s * 1.5], [lh, Vector3(0.5, 0.2, 1), s * 1.1], [rh, Vector3(-0.5, 0.2, 1), s * 1.1], [rh, Vector3(-1.0, 0.1, -0.4), s * 1.1]]
		if "hands" in OS.get_cmdline_user_args(): var q := lh - Vector3(0, s * 0.25, 0); var q2 := rh - Vector3(0, s * 0.25, 0); views = [[q, Vector3(1, 0, 0), s * 1.0], [q, Vector3(-1, 0, 0.2), s * 1.0], [q, Vector3(0, 0, 1), s * 1.0], [q, Vector3(0, -0.2, -1), s * 1.0], [q2, Vector3(1, 0, 0.3), s * 1.0], [q2, Vector3(0, 0, 1), s * 1.0]]
		if "face" in OS.get_cmdline_user_args(): views = [[head + Vector3(0, s * 0.1, s * 0.2), Vector3(0, 0.1, 1), s * 1.0], [head + Vector3(0, s * 0.1, s * 0.2), Vector3(0.6, 0.0, 1), s * 1.0], [head + Vector3(0, s * 0.1, s * 0.2), Vector3(1, 0.0, 0), s * 1.0], [head + Vector3(0, -s * 0.05, s * 0.2), Vector3(0.3, -0.7, 1), s * 0.9], [head + Vector3(0, s * 0.2, s * 0.3), Vector3(0.2, 0.3, 1), s * 0.6], [Vector3(0, tall * 0.52, 0), Vector3(0.35, 0.1, 1), r * 2.0]]
		for v in views:
			var d: Vector3 = (v[1] as Vector3).normalized(); c.global_position = v[0] + d * (v[2] / 2.0 / tan(deg_to_rad(15.0)) + 0.1); c.look_at(v[0]); c.near = 0.02
			await get_tree().process_frame; await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var h := im.get_height(); im = im.get_region(Rect2i((im.get_width() - h) / 2, 0, h, h)); im.resize(480, 480, Image.INTERPOLATE_LANCZOS); pics.append(im)
		var sh := Image.create(480 * 6, 480, false, Image.FORMAT_RGB8); for i in 6: sh.blit_rect(pics[i], Rect2i(0, 0, 480, 480), Vector2i(i * 480, 0))
		sh.save_jpg(out + "/rv_" + n + ".jpg", 0.9); m.queue_free()
	get_tree().quit()
