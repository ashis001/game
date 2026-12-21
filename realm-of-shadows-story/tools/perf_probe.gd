extends SceneTree
## Where do the frame's triangles and draw calls go? Builds a level's world at a quality,
## looks down the path like the gameplay camera, then hides one group of things at a time
## and reports what each costs.
## PROBE_LEVEL=n PROBE_Q=0..2 godot --path . -s res://tools/perf_probe.gd --rendering-method mobile

func _measure() -> Array:
	for i in 6:
		await process_frame
	return [int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))]

func _initialize() -> void:
	var lvl := int(OS.get_environment("PROBE_LEVEL")) if OS.get_environment("PROBE_LEVEL") != "" else 1
	var q := int(OS.get_environment("PROBE_Q")) if OS.get_environment("PROBE_Q") != "" else 1
	Terrain.generate(lvl)
	var world: Node3D = load("res://scripts/world.gd").new()
	root.add_child(world)
	world.build(q)
	if OS.get_environment("PROBE_TRIM") != "":
		world.trim_all(world)
	var cam := Camera3D.new()
	cam.fov = 62
	cam.far = 400
	root.add_child(cam)
	cam.make_current()
	var P: Array = Terrain.PATH
	var a := Vector3(P[1].x, Terrain.height(P[1].x, P[1].y), P[1].y)
	var b := Vector3(P[2].x, Terrain.height(P[2].x, P[2].y), P[2].y)
	var fwd := (b - a).normalized()
	cam.look_at_from_position(a - fwd * 5.0 + Vector3(0, 3.2, 0), a + fwd * 6.0 + Vector3(0, 0.8, 0), Vector3.UP)
	world.set_player_position(a)
	for i in 40:
		await process_frame
	var base: Array = await _measure()
	print("PROBE L%d q%d total draws=%d tris=%d" % [lvl, q, base[0], base[1]])
	# group every visible geometry node by what it draws
	var groups := {}
	for n in world.find_children("*", "GeometryInstance3D", true, false):
		var gi := n as GeometryInstance3D
		if not gi.visible:
			continue
		var key := gi.get_class()
		if gi is MultiMeshInstance3D and gi.multimesh and gi.multimesh.mesh:
			var m: Mesh = gi.multimesh.mesh
			key = "MM:" + (m.resource_path.get_file() if m.resource_path != "" else m.resource_name if m.resource_name != "" else "%s(%dv)" % [m.get_class(), m.surface_get_array_len(0) if m.get_surface_count() > 0 else 0])
		elif gi is MeshInstance3D and gi.mesh:
			var mm: Mesh = gi.mesh
			var tri := 0
			for si in mm.get_surface_count():
				var arr: Array = mm.surface_get_arrays(si)
				var ia = arr[Mesh.ARRAY_INDEX]
				tri += (ia.size() / 3) if ia != null and ia.size() > 0 else (arr[Mesh.ARRAY_VERTEX].size() / 3)
			key = "MI:" + (mm.resource_path.get_file() if mm.resource_path != "" else "%s %s %dtri mat=%s" % [mm.get_class(), mm.resource_name, tri, (gi.material_override.shader.resource_path.get_file() if gi.material_override is ShaderMaterial and gi.material_override.shader else str(gi.material_override))])
		if not groups.has(key):
			groups[key] = []
		groups[key].append(gi)
	var rows: Array = []
	for k in groups:
		for gi in groups[k]:
			gi.visible = false
		var m: Array = await _measure()
		for gi in groups[k]:
			gi.visible = true
		rows.append([base[1] - m[1], base[0] - m[0], k, groups[k].size()])
	rows.sort_custom(func(x, y): return x[0] > y[0])
	for r in rows.slice(0, 22):
		print("PROBE   tris=%8d draws=%4d  x%-4d %s" % [r[0], r[1], r[3], r[2]])
	var lights := world.find_children("*", "Light3D", true, false)
	var omni := lights.filter(func(l): return l is OmniLight3D and l.visible).size()
	var parts := world.find_children("*", "GPUParticles3D", true, false).size() + world.find_children("*", "CPUParticles3D", true, false).size()
	print("PROBE lights omni=%d particles=%d nodes=%d" % [omni, parts, world.get_child_count()])
	quit()
