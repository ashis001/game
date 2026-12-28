extends Node3D
## Godot --path . --resolution 300x380 res://tools/move_look.tscn -- [staff] : every movement as a row of pictures (shots/moves.png): walk, run, shot, jump, dodge
var d: Dhira; var hud: Hud; var im: Image; var row := 0
class Fake extends Node:
	var foe: Node3D; func mark(_r): return null
	func nearest(_p, _r): return null
	func sound(_n, _f := 0.0, _l := false): return null
	func shoot(_a, _b, _c, _d): pass
	func player_blow(_a, _b, _c): pass
	var volley = {"on": false}; func dust(_p): pass
	func face_foe(_d): pass
	func sparks(_a, _b): pass
	func star(_a, _b, _c): pass
	func chunks(_a, _b, _c, _d, _e): pass
	func wave_ring(_a, _b, _c): pass
	func burst(_a, _b, _c, _d, _e, _f, _g := 0.0, _h := false): pass
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0.32, 0.38, 0.38); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(0.8, 0.85, 0.9); e.environment.ambient_light_energy = 0.7; add_child(e)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-40, 30, 0); l.light_energy = 1.2; add_child(l); hud = Hud.new(); add_child(hud); hud.visible = false; hud.auto = true; Bag.path = ""; Engine.physics_ticks_per_second = 60
	var fl := StaticBody3D.new(); var cs := CollisionShape3D.new(); cs.shape = WorldBoundaryShape3D.new(); fl.add_child(cs); fl.position.y = -0.0; add_child(fl); if "staff" in OS.get_cmdline_user_args(): Bag.use("bamboo")
	d = Dhira.new(); d.process_mode = PROCESS_MODE_PAUSABLE; d.hud = hud; add_child(d); d.raid = null; var c := Camera3D.new(); add_child(c); c.fov = 24
	var fake := Fake.new(); add_child(fake); d.raid = fake; d.model.position = Vector3.ZERO; im = Image.create(2400, 380 * 7, false, Image.FORMAT_RGB8); for i in 20: await get_tree().physics_frame
	c.current = true
	if "run" in OS.get_cmdline_user_args(): # running from the bow's side, from behind and from the front
		im = Image.create(2400, 1140, false, Image.FORMAT_RGB8)
		for r in 3:
			hud.move = Vector2(0, -1 if r > 0 else -0.6); for i in 50: await get_tree().physics_frame
			for k in 8:
				for i in 5: await get_tree().physics_frame
				var from: Vector3 = Vector3(3.6, 1.3, 1.4) if r < 2 else (Vector3(0.9, 1.7, -3.7) if k < 4 else Vector3(0.9, 1.3, 3.7))
				c.global_position = d.global_position + Basis(Vector3.UP, d.model.rotation.y) * from; c.look_at(d.global_position + Vector3.UP * 0.9); await RenderingServer.frame_post_draw; var p := get_viewport().get_texture().get_image(); p.convert(Image.FORMAT_RGB8); p.resize(300, 380); im.blit_rect(p, Rect2i(0, 0, 300, 380), Vector2i(k * 300, r * 380))
		im.save_png("res://shots/run.png"); get_tree().quit(); return
	if "hold" in OS.get_cmdline_user_args(): # where is the string? it must be between the bow and the body: standing, walking, running, block, jump up, jump down, landing, roll
		im = Image.create(2400, 760, false, Image.FORMAT_RGB8); var list := [["", Vector2.ZERO, 5], ["", Vector2(0, -0.6), 5], ["", Vector2(0, -1), 5], ["block", Vector2.ZERO, 12], ["jump", Vector2(0, -1), 5], ["jump", Vector2(0, -1), 48], ["jump", Vector2(0, -1), 62], ["dodge", Vector2(0, -1), 24]]
		for k in 8:
			hud.held.clear(); hud.move = list[k][1]; for i in 70: await get_tree().physics_frame
			if list[k][0] == "block": hud.held["block"] = true
			elif list[k][0] != "": hud.pressed[list[k][0]] = true
			for i in list[k][2]: await get_tree().physics_frame
			var b: Transform3D = d.archer.bow; var mid := d.skel.global_transform * d.skel.get_bone_global_pose(d.skel.find_bone("Spine")).origin; var to := mid - b.origin; to.y = 0; var st := -b.basis.z; print("STRING ", ["stand", "walk", "run", "block", "jump up", "jump down", "land", "roll"][k], " towards body %.2f" % st.dot(to.normalized())); get_tree().paused = true
			for r in 2:
				c.global_position = d.global_position + Basis(Vector3.UP, d.model.rotation.y) * (Vector3(3.6, 1.3, 1.6) if r == 0 else Vector3(1.4, 1.9, -3.6)); c.look_at(d.global_position + Vector3.UP * 0.9); await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; var p := get_viewport().get_texture().get_image(); p.convert(Image.FORMAT_RGB8); p.resize(300, 380); im.blit_rect(p, Rect2i(0, 0, 300, 380), Vector2i(k * 300, r * 380))
			get_tree().paused = false
		im.save_png("res://shots/hold.png"); get_tree().quit(); return
	var tests := [["", Vector2.ZERO, 20, 1.3], ["", Vector2(0, -0.6), 9, -1.3], ["", Vector2(0, -1), 6, -1.3], ["attack", Vector2.ZERO, 6, 1.2], ["attack", Vector2(0, -1), 6, -1.2], ["jump", Vector2(0, -1), 7, 1.3], ["dodge", Vector2(0, -1), 4, 1.3]]
	for t in tests:
		hud.move = t[1]; for i in 50: await get_tree().physics_frame
		if t[0] != "": hud.pressed[t[0]] = true
		for k in 8:
			for i in t[2]: await get_tree().physics_frame
			c.global_position = d.global_position + Basis(Vector3.UP, d.model.rotation.y) * Vector3(-signf(t[3]) * 5.6, 1.4, 1.6); c.look_at(d.global_position + Vector3.UP * 0.95); await RenderingServer.frame_post_draw; var p := get_viewport().get_texture().get_image(); p.convert(Image.FORMAT_RGB8); p.resize(300, 380); im.blit_rect(p, Rect2i(0, 0, 300, 380), Vector2i(k * 300, row * 380))
		row += 1; hud.move = Vector2.ZERO; for i in 40: await get_tree().physics_frame
	im.save_png("res://shots/moves.png"); get_tree().quit()
