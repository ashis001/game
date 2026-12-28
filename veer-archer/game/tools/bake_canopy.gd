extends SceneTree
## Pictures of the real tree crown (leaves and twigs), used on the big jungle trees: godot --path . --script tools/bake_canopy.gd
func _initialize(): _go()
func _go():
	var v := SubViewport.new(); v.size = Vector2i(2048, 2048); v.transparent_bg = true; v.own_world_3d = true; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(v); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; v.add_child(c)
	await process_frame
	for q in 7:
		var s: Node3D = load("res://assets/nature/island_tree_02.glb").instantiate(); v.add_child(s); s.rotation = Vector3(0.0 if q < 4 else 0.7, q * TAU / 4.0 + (0.6 if q > 3 else 0.0), 0); s.position = Vector3(sin(q * 2.1) * 0.55, -0.3 + 0.35 * (q % 3) - (0.8 if q > 3 else 0.0), cos(q * 2.1) * 0.55)
		for m: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
			if m.name.ends_with("_001"): m.visible = false; continue
			m.lod_bias = 100.0; var o: BaseMaterial3D = m.mesh.surface_get_material(0).duplicate(); o.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; o.cull_mode = BaseMaterial3D.CULL_DISABLED; o.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR if m.name.ends_with("_002") else BaseMaterial3D.TRANSPARENCY_DISABLED; var g := (0.65 + 0.12 * q); o.albedo_color = Color(g, g, g); m.material_override = o
	var i := 0; var mid := Vector3(0.0, 2.1, 0.0)
	for d in [[Vector3(0, 1, 0.001), 5.4], [Vector3(1, 0.35, 0.4), 5.4]]:
		c.size = d[1]; c.position = mid + d[0].normalized() * 10.0; c.look_at(mid, Vector3.UP if i > 0 else Vector3.FORWARD); for k in 4: await process_frame
		await RenderingServer.frame_post_draw; var im := v.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); im.fix_alpha_edges(); im.resize(1024, 1024, Image.INTERPOLATE_LANCZOS); im.save_png("res://assets/jungle/crown%d.png" % i); i += 1
	quit()
