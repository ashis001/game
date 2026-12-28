class_name Gaze extends SkeletonModifier3D
## On top of any clip: the head follows a point, the jaw snarls. Used by the hound, in play and in its film.
var goal := Vector3.ZERO; var w := 0.0; var snarl := 0.0; var t := 0.0; var now := Vector3(0, 0, 1)
static func on(sk: Skeleton3D) -> Gaze: var g := Gaze.new(); sk.add_child(g); return g
func _process_modification_with_delta(dt: float) -> void:
	var sk := get_skeleton(); t += dt; if sk == null or w <= 0.01: return
	var n := sk.get_bone_global_pose(sk.find_bone("Neck")).origin; var v := sk.global_transform.affine_inverse() * goal - n; v = v.normalized(); var yaw := clampf(atan2(v.x, v.z), -0.9, 0.9); var up := clampf(asin(v.y), -0.55, 0.5) - 0.12
	now = now.slerp(Vector3(sin(yaw) * cos(up), sin(up), cos(yaw) * cos(up)).normalized(), 1.0 - exp(-dt * 9.0)); Pose.aim(sk, "Neck", "Head", now, w)
	var j := sk.find_bone("Jaw"); if j >= 0 and snarl > 0.0: sk.set_bone_pose_rotation(j, sk.get_bone_pose_rotation(j) * Quaternion(Vector3.RIGHT, snarl * (0.10 + 0.07 * sin(t * 31.0))))
