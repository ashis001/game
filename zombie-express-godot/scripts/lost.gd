class_name Lost extends SkeletonModifier3D
## Limbs shot off: the bone is shrunk to nothing after every other pose step, and a dark stump covers the hole.
var bones: PackedInt32Array = []
static var _cap: SphereMesh
func _process_modification_with_delta(_d: float) -> void:
	var sk := get_skeleton()
	for b in bones: sk.set_bone_pose_scale(b, Vector3.ONE * 0.001)
func take(bone: String, r: float) -> void:
	var sk: Skeleton3D = get_parent(); var b := sk.find_bone("mixamorig_" + bone)
	if b < 0 or bones.has(b): return
	bones.append(b)
	if _cap == null: _cap = SphereMesh.new(); _cap.radius = 1.0; _cap.height = 2.0; _cap.radial_segments = 10; _cap.rings = 5; _cap.material = Mats.solid(Color(0.10, 0.012, 0.009), 0.95)
	var ba := BoneAttachment3D.new(); ba.bone_idx = sk.get_bone_parent(b); sk.add_child(ba); var m := MeshInstance3D.new(); m.mesh = _cap; m.scale = Vector3.ONE * r; ba.add_child(m); m.position = sk.get_bone_rest(b).origin
