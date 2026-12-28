extends SceneTree
## Godot --headless --path . --script tools/make_veer_staff.gd : carries the staff movements of the first hero over to Veer -> Veer_staff.res, and his bamboo staff -> bamboo_staff.res
func _initialize() -> void:
	var a: Node = load("res://assets/characters/Dhira_game.glb").instantiate(); var b: Node = load("res://assets/characters/Veer_game.glb").instantiate(); var sa: Skeleton3D = a.find_children("*", "Skeleton3D", true, false)[0]; var sb: Skeleton3D = b.find_children("*", "Skeleton3D", true, false)[0]
	var pa_: AnimationPlayer = a.find_children("*", "AnimationPlayer", true, false)[0]; var pb: AnimationPlayer = b.find_children("*", "AnimationPlayer", true, false)[0]; var bone_way := ""; var face_way := ""; var idle := pb.get_animation("Idle")
	for i in idle.get_track_count():
		if idle.track_get_type(i) == Animation.TYPE_BLEND_SHAPE: face_way = str(idle.track_get_path(i)).get_slice(":", 0)
		else: bone_way = str(idle.track_get_path(i)).get_slice(":", 0)
	var lib := AnimationLibrary.new()
	for n in ["Idle", "Walk", "Run", "StaffCombo", "BlowConch"]:
		var s := pa_.get_animation(n); var o := Animation.new(); o.length = s.length; var kept := 0
		for t in s.get_track_count():
			var sub := str(s.track_get_path(t)).get_slice(":", 1); var ty := s.track_get_type(t)
			if ty == Animation.TYPE_BLEND_SHAPE: var k := o.add_track(ty); o.track_set_path(k, NodePath(face_way + ":" + sub)); for x in s.track_get_key_count(t): o.blend_shape_track_insert_key(k, s.track_get_key_time(t, x), s.track_get_key_value(t, x))
			if ty == Animation.TYPE_BLEND_SHAPE: continue
			var ia := sa.find_bone(sub); var ib := sb.find_bone(sub); if ia < 0 or ib < 0 or sub.contains("Sash") or sub.contains("Cloth"): continue
			if ty == Animation.TYPE_ROTATION_3D or (ty == Animation.TYPE_POSITION_3D and sub == "Hips"):
				var k := o.add_track(ty); o.track_set_path(k, NodePath(bone_way + ":" + sub)); kept += 1; var up := sb.get_bone_global_rest(ib).origin.y / sa.get_bone_global_rest(ia).origin.y
				var pa := sa.get_bone_parent(ia); var ga := sa.get_bone_global_rest(pa).basis.get_rotation_quaternion() if pa >= 0 else Quaternion.IDENTITY; var bp := sb.get_bone_parent(ib); var gb := sb.get_bone_global_rest(bp).basis.get_rotation_quaternion() if bp >= 0 else Quaternion.IDENTITY; var ra := sa.get_bone_rest(ia).basis.get_rotation_quaternion(); var rb := sb.get_bone_rest(ib).basis.get_rotation_quaternion(); var plain := sub.contains("Index") or sub.contains("Middle") or sub.contains("Ring") or sub.contains("Little") or sub.contains("Thumb")
				for x in s.track_get_key_count(t):
					var at := s.track_get_key_time(t, x); var v = s.track_get_key_value(t, x)
					if ty == Animation.TYPE_POSITION_3D: o.position_track_insert_key(k, at, v * up)
					elif plain: o.rotation_track_insert_key(k, at, (rb * (ra.inverse() * v)).normalized())
					else: var turn: Quaternion = ga * (v * ra.inverse()) * ga.inverse(); o.rotation_track_insert_key(k, at, (gb.inverse() * turn * gb * rb).normalized())
		o.loop_mode = Animation.LOOP_LINEAR if n in ["Idle", "Walk", "Run"] else Animation.LOOP_NONE; lib.add_animation(n, o); print(n, " ", o.length, " s, bones ", kept)
	print(ResourceSaver.save(lib, "res://assets/characters/Veer_staff.res", ResourceSaver.FLAG_COMPRESS)); var q: MeshInstance3D = a.find_child("Dhira_Staff*", true, false); var m: Mesh = q.mesh.duplicate(true); print("staff ", m.get_aabb(), q.transform, " parent ", q.get_parent().name, " ", ResourceSaver.save(m, "res://assets/loot/bamboo_staff.res", ResourceSaver.FLAG_COMPRESS)); quit()
