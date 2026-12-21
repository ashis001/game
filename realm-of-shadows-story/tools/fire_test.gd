extends SceneTree
## Close-up render of the fire effect (RS_OUT=png).
func _initialize() -> void:
	var root := Node3D.new()
	get_root().add_child(root)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.08, 0.09, 0.14)
	env.ambient_light_color = Color(0.3, 0.32, 0.4)
	env.ambient_light_energy = 0.5
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.1
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(20, 20)
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.25, 0.3, 0.18)
	pm.material = gm
	ground.mesh = pm
	root.add_child(ground)
	for i in 2:
		var f: Node3D = load("res://scripts/fire.gd").new().setup(1.1 if i == 0 else 0.55, true, 2.5)
		f.position = Vector3(-1.3 + i * 2.8, 0.1, 0)
		root.add_child(f)
	var pt = load("res://shaders/portal.gdshader")
	var pmi := MeshInstance3D.new()
	var ppm := PlaneMesh.new()
	ppm.size = Vector2(2.4, 2.4)
	var psm := ShaderMaterial.new()
	psm.shader = pt
	psm.set_shader_parameter("open", 1.0)
	ppm.material = psm
	pmi.mesh = ppm
	pmi.position = Vector3(0.2, 0.03, 1.6)
	root.add_child(pmi)
	var cam := Camera3D.new()
	cam.position = Vector3(0.3, 1.4, 4.2)
	root.add_child(cam)
	cam.look_at_from_position(Vector3(0, 1.4, 5.0), Vector3(0, 0.9, 0))
	for i in 90:
		await process_frame
	await RenderingServer.frame_post_draw
	get_root().get_texture().get_image().save_png(OS.get_environment("RS_OUT"))
	quit()
