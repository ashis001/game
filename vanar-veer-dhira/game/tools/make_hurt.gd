extends SceneTree
## Godot --headless --path . --script tools/make_hurt.gd -- <glb with HurtDown, HurtUp>   -> assets/characters/Dhira_hurt.res
func _initialize() -> void:
	var g := GLTFDocument.new(); var st := GLTFState.new(); g.append_from_file(OS.get_cmdline_user_args()[0], st); var m := g.generate_scene(st); var a: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]
	var r: Node = load("res://assets/characters/Dhira_game.glb").instantiate(); var b: AnimationPlayer = r.find_children("*", "AnimationPlayer", true, false)[0]; var good := {}; var idle := b.get_animation("Idle"); for i in idle.get_track_count(): good[str(idle.track_get_path(i))] = true
	var lib := AnimationLibrary.new()
	for n in ["HurtDown", "HurtUp"]:
		var c: Animation = a.get_animation(n).duplicate(); var lost := 0
		for i in c.get_track_count(): if not good.has(str(c.track_get_path(i))): lost += 1; if lost < 3: print("not in Idle: ", c.track_get_path(i))
		print(n, " ", c.length, " s, tracks ", c.get_track_count(), " unknown ", lost, " e.g. ", c.track_get_path(0), " / ", idle.track_get_path(0)); c.loop_mode = Animation.LOOP_NONE; lib.add_animation(n, c)
	# HurtBend: only the first moment of HurtDown, feet still on the ground, drawn out: an ordinary blow doubles Dhira over but does not lift the body
	var down: Animation = lib.get_animation("HurtDown"); var bend := Animation.new(); bend.length = 0.6
	for i in down.get_track_count():
		var ty := down.track_get_type(i); if ty == Animation.TYPE_VALUE: continue
		var n := bend.add_track(ty); bend.track_set_path(n, down.track_get_path(i))
		for j in 5:
			var at := 0.6 * j / 4.0; var u := 0.045 * j / 4.0
			if ty == Animation.TYPE_POSITION_3D: bend.position_track_insert_key(n, at, down.position_track_interpolate(i, u))
			elif ty == Animation.TYPE_ROTATION_3D: bend.rotation_track_insert_key(n, at, down.rotation_track_interpolate(i, u))
			elif ty == Animation.TYPE_SCALE_3D: bend.scale_track_insert_key(n, at, down.scale_track_interpolate(i, u))
			elif ty == Animation.TYPE_BLEND_SHAPE: bend.blend_shape_track_insert_key(n, at, down.blend_shape_track_interpolate(i, u))
	lib.add_animation("HurtBend", bend)
	print(ResourceSaver.save(lib, "res://assets/characters/Dhira_hurt.res", ResourceSaver.FLAG_COMPRESS)); quit()
