extends SkeletonModifier3D
## Turns a character's head (and a little of the chest) toward a point of interest after
## the animation has posed the skeleton: heroes glance at the nearest foe, skeletons track
## the hero. Limited to natural angles, eased in and out, and it lets go when the target
## swings behind the character.

var target := Vector3.ZERO      # world position to look at
var has_target := false
var max_yaw := deg_to_rad(65.0)
var max_pitch := deg_to_rad(28.0)
var chest_share := 0.3
var speed := 7.0

var _head := -1
var _chest := -1
var _cur := Vector2.ZERO        # eased (yaw, pitch)

func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	if _head < 0:
		_head = sk.find_bone("head")
		_chest = sk.find_bone("chest")
		if _head < 0:
			return
	var want := Vector2.ZERO
	var hp := sk.get_bone_global_pose(_head)
	if has_target:
		var local := sk.global_transform.affine_inverse() * target
		var dir := local - hp.origin
		var flat := Vector2(dir.x, dir.z).length()
		var yaw := atan2(dir.x, dir.z)
		var pitch := atan2(dir.y, max(flat, 0.001))
		# skeleton space is scaled with the model: compare angles, not distances
		if abs(yaw) < max_yaw * 1.6:
			want = Vector2(clamp(yaw, -max_yaw, max_yaw), clamp(pitch, -max_pitch, max_pitch))
	var dt := get_process_delta_time()
	_cur = _cur.lerp(want, clamp(dt * speed, 0.0, 1.0))
	if _cur.length_squared() < 0.00001:
		return
	if _chest >= 0 and chest_share > 0.0:
		var cp := sk.get_bone_global_pose(_chest)
		var cr := Basis(Vector3.UP, _cur.x * chest_share)
		sk.set_bone_global_pose(_chest, Transform3D(cr * cp.basis, cp.origin))
		hp = sk.get_bone_global_pose(_head)
	var yaw_left := _cur.x * (1.0 - chest_share)
	var rot := Basis(Vector3.UP, yaw_left) * Basis(Vector3.RIGHT, -_cur.y)
	sk.set_bone_global_pose(_head, Transform3D(rot * hp.basis, hp.origin))
