extends SceneTree
## When does each blow land? Follows the far end of the weapon through every attack:  Godot --headless --path . --script tools/hits.gd
## prints for each clip: "time speed(m/s) x forward up" at the fastest moments, the stride speed of Walk and Run, and the weapon's far end for foe.gd TIP
func _initialize() -> void:
	await process_frame
	for n in ["FootSoldier", "LizardWarrior", "GoblinShaman", "Minotaur", "CaveTroll", "Hellhound", "Gargoyle"]:
		var m: Node3D = load("res://assets/characters/" + n + "_game.glb").instantiate(); root.add_child(m); var sk: Skeleton3D = m.find_children("*", "Skeleton3D", true, false)[0]; var an: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]; var beast: bool = n in ["Hellhound", "Gargoyle"]
		var hb := sk.find_bone("RightHand"); var tip := Vector3.ZERO; var bone := hb
		if beast: bone = sk.find_bone("Head"); tip = sk.get_bone_global_rest(bone).affine_inverse() * (sk.get_bone_global_rest(bone).origin + Vector3(0, -0.1, 0.25))
		else:
			for g: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
				if g.skin == null: continue
				for s in g.mesh.get_surface_count():
					var a := g.mesh.surface_get_arrays(s); var bo = a[Mesh.ARRAY_BONES]; var we = a[Mesh.ARRAY_WEIGHTS]; var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var k: int = bo.size() / v.size()
					for i in v.size(): for j in k:
						if we[i * k + j] > 0.9 and (g.skin.get_bind_name(bo[i * k + j]) in ["RightHand", "RightHandProp"] or g.skin.get_bind_bone(bo[i * k + j]) == hb):
							var pose := g.skin.get_bind_pose(bo[i * k + j]); var p := pose * v[i]; if str(g.skin.get_bind_name(bo[i * k + j])) == "RightHandProp": p = sk.get_bone_rest(sk.find_bone("RightHandProp")) * p
							if p.length() > tip.length(): tip = p
		if n == "FootSoldier": print([sk.find_bone("RightHandProp"), sk.get_bone_children(hb).size()]); for g in m.find_children("*", "MeshInstance3D", true, false): print("   ", g.name, " ", g.get_parent().name, " ", g.get_aabb(), " skin ", g.skin != null)
		print("== ", n, " tip ", tip.snapped(Vector3.ONE * 0.01), " len ", snappedf(tip.length(), 0.01))
		for c in an.get_animation_list():
			var A := an.get_animation(c); var was := Vector3.ZERO; var rows := []; an.play(c)
			if c in ["Walk", "Run"]:
				var sp := []; var fb := sk.find_bone("LeftFoot"); var lo := 9.0; var pts := []
				for i in int(A.length * 60): an.seek(i / 60.0, true); var f := sk.get_bone_global_pose(fb).origin; pts.append(f); lo = minf(lo, f.y)
				for i in range(1, pts.size()): if pts[i].y < lo + 0.03 and pts[i].z < pts[i - 1].z: sp.append((pts[i - 1].z - pts[i].z) * 60.0)
				sp.sort(); print("  ", c, " stride ", snappedf(sp[sp.size() / 2] if sp.size() > 0 else 0.0, 0.01)); continue
			if c in ["Idle", "Guard", "Yield", "Cheer", "Taunt", "KnockBack", "Hit", "Hit2", "Fly"]: continue
			var line := "  " + c + " %.2f: " % A.length
			for i in int(A.length * 30):
				an.seek(i / 30.0, true); var g := sk.get_bone_global_pose(bone) * tip; if i > 0: rows.append([i / 30.0, was.distance_to(g) * 30.0, g]); was = g
			for i in range(1, rows.size() - 1): if rows[i][1] > 6.0 * (0.4 if beast else 1.0): line += "[%.2f v%.0f x%.1f z%.1f y%.1f] " % [rows[i][0], rows[i][1], rows[i][2].x, rows[i][2].z, rows[i][2].y]
			print(line)
	quit()
