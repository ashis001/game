extends SceneTree

func _walk(n: Node, depth: int, out: Array) -> void:
	out.append("  ".repeat(depth) + n.name + " <" + n.get_class() + ">")
	for c in n.get_children():
		_walk(c, depth + 1, out)

func _init() -> void:
	for path in ["res://assets/characters/Knight.glb", "res://assets/characters/Skeleton_Warrior.glb"]:
		var inst: Node = load(path).instantiate()
		var out: Array = []
		_walk(inst, 0, out)
		print("=== ", path)
		print("\n".join(out.slice(0, 40)))
		var ap: AnimationPlayer = inst.find_child("AnimationPlayer", true, false)
		if ap:
			print("ANIMS (", ap.get_animation_list().size(), "): ", ", ".join(ap.get_animation_list()))
		var sk: Skeleton3D = inst.find_child("Skeleton3D", true, false)
		if sk:
			var b: Array = []
			for i in sk.get_bone_count():
				b.append(sk.get_bone_name(i))
			print("BONES: ", ", ".join(b))
	for path in ["res://assets/nature/NormalTree_1.fbx", "res://assets/nature/PineTree_1.fbx", "res://assets/nature/Rock_1.fbx", "res://assets/props/chest_gold.glb"]:
		var inst: Node = load(path).instantiate()
		var out: Array = []
		_walk(inst, 0, out)
		print("=== ", path)
		print("\n".join(out))
		for m in inst.find_children("*", "MeshInstance3D", true, false):
			var mi := m as MeshInstance3D
			var aabb := mi.get_aabb()
			var mats: Array = []
			for s in mi.mesh.get_surface_count():
				var mat = mi.mesh.surface_get_material(s)
				mats.append(str(mat.resource_name if mat else "null") + (" tex=" + str(mat.albedo_texture.resource_path if mat is StandardMaterial3D and mat.albedo_texture else "none") if mat else ""))
			print("  mesh ", mi.name, " aabb=", aabb, " scale=", mi.global_transform.basis.get_scale() if mi.is_inside_tree() else mi.transform.basis.get_scale(), " mats=", mats)
		var ap2: AnimationPlayer = inst.find_child("AnimationPlayer", true, false)
		if ap2:
			print("  ANIMS: ", ap2.get_animation_list())
	quit()
