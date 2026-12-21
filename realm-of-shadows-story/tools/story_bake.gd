extends SceneTree
## Rebuilds the opening film's set: Godot --headless --path . -s tools/story_bake.gd
func _init() -> void:
	var S = load("res://scripts/story_set.gd")
	for k in ["castle", "fallen_tower", "house", "land"]:
		var m: ArrayMesh = S.call(k)
		var t := 0
		for i in m.get_surface_count():
			var a := m.surface_get_arrays(i)
			t += (a[Mesh.ARRAY_INDEX].size() if a[Mesh.ARRAY_INDEX] else a[Mesh.ARRAY_VERTEX].size()) / 3
		print(k, " tris ", t, " save ", ResourceSaver.save(m, "res://assets/story/%s.res" % k, ResourceSaver.FLAG_COMPRESS))
	quit()
