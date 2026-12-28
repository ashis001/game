extends Node3D
## Strips of a demon's movements:  tools/clips.sh <out folder> <Name> <Clip,Clip,...> [n=10] [side]   (one row for each clip, first to last picture)
func _ready() -> void:
	var u := OS.get_cmdline_user_args(); var out := u[0]; var n := u[1]; var list := u[2].split(","); var cnt := 10; for a in u: if a.begins_with("n="): cnt = int(a.trim_prefix("n="))
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0.5, 0.56, 0.58); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(0.85, 0.9, 1); e.environment.ambient_light_energy = 0.6; add_child(e)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-45, 40, 0); l.shadow_enabled = true; l.light_energy = 1.3; add_child(l); var f := MeshInstance3D.new(); f.mesh = PlaneMesh.new(); f.mesh.size = Vector2(30, 30); var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.4, 0.45, 0.4); f.material_override = fm; add_child(f)
	var c := Camera3D.new(); c.fov = 28; add_child(c); c.current = true; var m: Node3D = bring(u, n); add_child(m); var sk: Skeleton3D = m.find_children("*", "Skeleton3D", true, false)[0]; var an: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]
	for g in m.find_children("*", "MeshInstance3D", true, false):
		if Life.is_face(g): g.set_surface_override_material(0, Life.face(n))
		elif n != "FootSoldier": var o := StandardMaterial3D.new(); o.albedo_texture = Life.skin_of(n); o.roughness = 0.85; g.set_surface_override_material(0, o)
	var tall := sk.get_bone_global_rest(sk.find_bone("Head")).origin.y * (1.25 if n not in ["Hellhound", "Gargoyle"] else 1.7); var d := Vector3(1, 0.25, 0.75).normalized() if "side" in u else Vector3(0.55, 0.22, 1).normalized(); c.position = Vector3(0, tall * 0.5, 0) + d * tall * 3.0; c.look_at(Vector3(0, tall * 0.5, 0)); var W := 240; for a in u: if a.begins_with("w="): W = int(a.trim_prefix("w="))
	var at := []; for a in u: if a.begins_with("at="): at = Array(a.trim_prefix("at=").split(",")).map(func(x): return float(x)); cnt = at.size()
	var sh := Image.create(W * cnt, W * list.size(), false, Image.FORMAT_RGB8)
	for i in 20: await get_tree().process_frame
	for r in list.size():
		if not an.has_animation(list[r]): continue
		an.play(list[r])
		for i in cnt:
			an.seek(an.get_animation(list[r]).length * ((i + 0.001) / (cnt - 0.99) if at.is_empty() else at[i]), true); an.pause(); await get_tree().process_frame; await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); var h := im.get_height(); im = im.get_region(Rect2i((im.get_width() - h) / 2, 0, h, h)); im.resize(W, W, Image.INTERPOLATE_LANCZOS); sh.blit_rect(im, Rect2i(0, 0, W, W), Vector2i(i * W, r * W)); an.play(list[r])
	sh.save_jpg(out + "/clips_" + n + ".jpg", 0.9); get_tree().quit()

func bring(u: PackedStringArray, n: String) -> Node3D: # dir=<folder>: a model that is not in the game yet
	for a in u: if a.begins_with("dir="): var g := GLTFDocument.new(); var st := GLTFState.new(); g.append_from_file(a.trim_prefix("dir=") + "/" + n + "_game.glb", st); return g.generate_scene(st)
	return load("res://assets/characters/" + n + "_game.glb").instantiate()
