extends Node3D
## Godot --path . --resolution 1600x1000 res://tools/bow_close.tscn -- [draw=1] : close pictures of the bow hold from eight sides (shots/close.png)
func _ready() -> void:
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0.32, 0.38, 0.38); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(0.8, 0.85, 0.9); e.environment.ambient_light_energy = 0.7; add_child(e)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-40, 30, 0); l.light_energy = 1.2; add_child(l); var hud := Hud.new(); add_child(hud); hud.visible = false; Bag.path = ""
	var d := Dhira.new(); d.hud = hud; add_child(d); d.set_physics_process(false); d.set_process(false); d.cam.current = false; var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 24
	if "hand" in OS.get_cmdline_user_args(): # the pulling hand very near, from six sides at half draw and full draw
		var h := Image.create(1800, 1200, false, Image.FORMAT_RGB8); var m := 0; get_viewport().size = Vector2i(600, 600); c.fov = 20; c.near = 0.02
		for v in [[Vector3(-1, 0.15, 0.1), 1.0], [Vector3(-0.8, 0.25, 0.9), 1.0], [Vector3(0.1, 0.2, 1), 1.0], [Vector3(-0.7, 0.5, -0.9), 1.0], [Vector3(-0.3, 1, 0.2), 1.0], [Vector3(-1, 0.15, 0.1), 0.5]]:
			d.archer.force(Vector3(0, 0, 1), v[1], 1.0); d.archer.stance = 1.0; d.archer.want_stance = 1.0; d.archer.nocked = true; for i in 4: await get_tree().process_frame
			var at: Vector3 = d.skel.global_transform * d.archer.hold_n; c.position = at + (v[0] as Vector3).normalized() * 1.25; c.look_at(at); for i in 2: await get_tree().process_frame
			await RenderingServer.frame_post_draw; var p := get_viewport().get_texture().get_image(); p.convert(Image.FORMAT_RGB8); p.resize(600, 600); h.blit_rect(p, Rect2i(0, 0, 600, 600), Vector2i((m % 3) * 600, m / 3 * 600)); m += 1
		h.save_png("res://shots/hand.png"); var sk_ := d.skel; for b in ["Thumb", "Index", "Middle", "Little"]: for j in ["Metacarpal", "Proximal", "Intermediate", "Distal"]: var i := sk_.find_bone("Right" + b + j); if i >= 0: var hh := sk_.get_bone_global_rest(sk_.find_bone("RightHand")).affine_inverse() * sk_.get_bone_global_rest(i); print(b, j, " ", hh.origin, " y ", hh.basis.y, " x ", hh.basis.x)
		get_tree().quit(); return
	var im := Image.create(1600, 1000, false, Image.FORMAT_RGB8); var k := 0; get_viewport().size = Vector2i(400, 500)
	for draw in [0.0, 1.0]: for v in [[Vector3(-1, 0.1, 0.05), Vector3(0, 1.2, 0.2), 2.6], [Vector3(1, 0.1, 0.05), Vector3(0, 1.2, 0.2), 2.6], [Vector3(-0.7, 0.35, -1.0), Vector3(0, 1.2, 0.1), 2.8], [Vector3(0.05, 0.1, 1), Vector3(0, 1.1, 0), 3.2]]:
		d.archer.force(Vector3(0, 0, 1), draw, 1.0); d.archer.stance = 1.0; d.archer.want_stance = 1.0; d.archer.nocked = true; c.position = v[1] + (v[0] as Vector3).normalized() * v[2]; c.look_at(v[1]); for i in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw; var p := get_viewport().get_texture().get_image(); p.convert(Image.FORMAT_RGB8); p.resize(400, 500); im.blit_rect(p, Rect2i(0, 0, 400, 500), Vector2i((k % 4) * 400, k / 4 * 500)); k += 1
	im.save_png("res://shots/close.png")
	var sk := d.skel; for b in ["LeftHand", "LeftHandProp", "RightHand", "RightHandProp", "RightMiddleProximal", "LeftMiddleProximal"]: var i := sk.find_bone(b); print(b, " ", i, " ", sk.get_bone_name(sk.get_bone_parent(i)) if i >= 0 else "", " ", sk.get_bone_rest(i) if i >= 0 else "")
	var names := []; for i in sk.get_bone_count(): names.append(sk.get_bone_name(i))
	print(names); get_tree().quit()
