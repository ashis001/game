extends SceneTree
## Godot --headless --path . --script tools/make_veer_hurt.gd : carries the three hurt movements over from the first hero to Veer (same bones, other size)
func _initialize() -> void:
	var a: Node = load("res://assets/characters/Dhira_game.glb").instantiate(); var b: Node = load("res://assets/characters/Veer_game.glb").instantiate(); var sa: Skeleton3D = a.find_children("*", "Skeleton3D", true, false)[0]; var sb: Skeleton3D = b.find_children("*", "Skeleton3D", true, false)[0]
	var pb: AnimationPlayer = b.find_children("*", "AnimationPlayer", true, false)[0]; var where := str(pb.get_animation("Idle").track_get_path(0)).get_slice(":", 0); var from: AnimationLibrary = load("res://assets/characters/Dhira_hurt.res"); var lib := AnimationLibrary.new(); var worst := 0.0; var bad := ""
	for i in sb.get_bone_count(): var n := sb.get_bone_name(i); var j := sa.find_bone(n); if j >= 0: var q := rad_to_deg(sa.get_bone_global_rest(j).basis.get_rotation_quaternion().angle_to(sb.get_bone_global_rest(i).basis.get_rotation_quaternion())); if q > worst: worst = q; bad = n
	print("rest directions differ at most %.1f degrees (%s)" % [worst, bad])
	for n in from.get_animation_list():
		var s := from.get_animation(n); var o := Animation.new(); o.length = s.length; var kept := 0
		for t in s.get_track_count():
			var bone := str(s.track_get_path(t)).get_slice(":", 1); var ia := sa.find_bone(bone); var ib := sb.find_bone(bone); if ia < 0 or ib < 0: continue
			var ty := s.track_get_type(t); if ty == Animation.TYPE_ROTATION_3D or (ty == Animation.TYPE_POSITION_3D and bone == "Hips"):
				var k := o.add_track(ty); o.track_set_path(k, NodePath(where + ":" + bone)); kept += 1; var up := sb.get_bone_global_rest(ib).origin.y / sa.get_bone_global_rest(ia).origin.y
				# the turn away from the rest pose, seen in the whole body, is what must stay the same
				var pa := sa.get_bone_parent(ia); var ga := sa.get_bone_global_rest(pa).basis.get_rotation_quaternion() if pa >= 0 else Quaternion.IDENTITY; var bp := sb.get_bone_parent(ib); var gb := sb.get_bone_global_rest(bp).basis.get_rotation_quaternion() if bp >= 0 else Quaternion.IDENTITY; var ra := sa.get_bone_rest(ia).basis.get_rotation_quaternion(); var rb := sb.get_bone_rest(ib).basis.get_rotation_quaternion()
				for x in s.track_get_key_count(t):
					var at := s.track_get_key_time(t, x); var v = s.track_get_key_value(t, x)
					if ty == Animation.TYPE_POSITION_3D: o.position_track_insert_key(k, at, v * up)
					else: var turn: Quaternion = ga * (v * ra.inverse()) * ga.inverse(); o.rotation_track_insert_key(k, at, (gb.inverse() * turn * gb * rb).normalized())
		lib.add_animation(n, o); print(n, " ", o.length, " s, tracks ", kept, " of ", s.get_track_count())
	print(ResourceSaver.save(lib, "res://assets/characters/Veer_hurt.res", ResourceSaver.FLAG_COMPRESS)); quit()
