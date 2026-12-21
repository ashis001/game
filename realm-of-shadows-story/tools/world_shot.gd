extends SceneTree
## Photographs a level's world (no game, no enemies) from four spots picked from its layout:
## along the path, toward the nearest lake, low beside the path, and a high overview.
## SHOT_LEVEL=n SHOT_DIR=dir godot --path . -s res://tools/world_shot.gd --resolution 1280x720

func _initialize() -> void:
	var lvl := int(OS.get_environment("SHOT_LEVEL")) if OS.get_environment("SHOT_LEVEL") != "" else 1
	Terrain.generate(lvl)
	var world: Node3D = load("res://scripts/world.gd").new()
	root.add_child(world)
	world.build(int(OS.get_environment("SHOT_Q")) if OS.get_environment("SHOT_Q") != "" else 2)
	var cam := Camera3D.new()
	cam.fov = 62
	root.add_child(cam)
	cam.make_current()
	var P: Array = Terrain.PATH
	var g := func(v: Vector2, up: float) -> Vector3:
		return Vector3(v.x, Terrain.height(v.x, v.y) + up, v.y)
	var views: Array = []
	views.append([g.call(P[1], 3.2), g.call(P[1].lerp(P[2], 0.7), 0.8), "path"])
	# the nearest lake to the path
	var best := Vector2.ZERO
	var best_d := 1e9
	var best_src := Vector2.ZERO
	for i in range(1, P.size() - 1):
		for k in 60:
			var a := k * TAU / 60.0
			for r in [10.0, 14.0, 18.0, 24.0]:
				var q: Vector2 = P[i] + Vector2(cos(a), sin(a)) * r
				if Terrain.land_style == "marsh" and Terrain.height(q.x, q.y) < Terrain.WATER_LEVEL - 0.3 and r < best_d:
					best_d = r
					best = q
					best_src = P[i]
	if best != Vector2.ZERO:
		var from: Vector2 = best + (best_src - best).normalized() * (best_d + 3.0)
		views.append([g.call(from, 3.0), g.call(best, -0.5), "lake"])
	var side: Vector2 = P[3] + (P[4] - P[3]).orthogonal().normalized() * 3.0
	views.append([g.call(side, 1.4), g.call(side + (P[4] - P[3]).orthogonal().normalized() * 9.0 + (P[4] - P[3]).normalized() * 6.0, 0.8), "side"])
	views.append([g.call(P[2], 26.0) + Vector3(0, 0, 12), g.call(P[4], 0.0), "overview"])
	for v in views:
		var tgt: Vector3 = v[1]
		cam.look_at_from_position(v[0], tgt, Vector3.UP)
		if world.has_method("set_player_position"):
			world.set_player_position(tgt)
		for i in 30:
			await process_frame
		root.get_viewport().get_texture().get_image().save_png(OS.get_environment("SHOT_DIR") + "/L%d_%s.png" % [lvl, v[2]])
	quit()
