extends "res://tools/bow_close.gd"
## chest camera pictures of the shot: res://tools/fpp_look.tscn -> shots/fpp.png
func _ready() -> void:
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0.32, 0.45, 0.42); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(0.8, 0.85, 0.9); add_child(e)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-40, 160, 0); add_child(l); var hud := Hud.new(); add_child(hud); hud.visible = false; Bag.path = ""; Dhira.liked_fpp = true
	var d := Dhira.new(); d.hud = hud; add_child(d); d.set_physics_process(false); var im := Image.create(1920, 720, false, Image.FORMAT_RGB8); d.yaw = PI
	for k in 6:
		for i in 25:
			d.archer.force(-d.cam.global_basis.z, [0.0, 0.0, 0.4, 0.8, 1.0, 0.0][k], 1.0); d.archer.nocked = k < 5; d.archer.quiver = [0.6, 0.0, 0.0, 0.0, 0.0, 0.0][k]
			if k == 5: d.archer.after = 0.9
			await get_tree().process_frame
		await RenderingServer.frame_post_draw; var p := get_viewport().get_texture().get_image(); p.convert(Image.FORMAT_RGB8); p.resize(640, 360); im.blit_rect(p, Rect2i(0, 0, 640, 360), Vector2i(k % 3 * 640, k / 3 * 360))
	im.save_png("res://shots/fpp.png"); get_tree().quit()
