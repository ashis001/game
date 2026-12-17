extends SceneTree
## Renders the world from a few camera spots and saves PNGs.

var shots := [
	[Vector3(4, 4.5, 62), Vector3(10, 1.5, 48), "path"],
	[Vector3(0, 9, -42), Vector3(0, 1, -64), "arena"],
	[Vector3(-8, 2.2, 20), Vector3(-14, 1.2, 10), "grass"],
]

func _initialize() -> void:
	if OS.get_environment("SHOT_LEVEL") != "":
		Terrain.generate(int(OS.get_environment("SHOT_LEVEL")))
	var world: Node3D = load("res://scripts/world.gd").new()
	root.add_child(world)
	world.build(true)
	var cam := Camera3D.new()
	cam.fov = 60
	root.add_child(cam)
	cam.make_current()
	for s in shots:
		cam.position = s[0]
		cam.position.y += Terrain.height(s[0].x, s[0].z)
		var tgt: Vector3 = s[1]
		tgt.y += Terrain.height(tgt.x, tgt.z)
		cam.look_at_from_position(cam.position, tgt, Vector3.UP)
		world.set_player_position(tgt)
		for i in 20:
			await process_frame
		var img := root.get_viewport().get_texture().get_image()
		img.save_png(OS.get_environment("SHOT_DIR") + "/shot_" + s[2] + ".png")
	quit()
