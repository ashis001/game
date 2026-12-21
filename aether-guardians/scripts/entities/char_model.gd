class_name CharModel
extends Node3D
## AnimationController: wraps an imported character .glb (skeleton + clips), re-skins it, cross-fades clips,
## exposes bone sockets for projectile origins and flashes on hit.

static var _scenes := {}
static var _loops_set := {}

var anim: AnimationPlayer
var skeleton: Skeleton3D
var meshes: Array[MeshInstance3D] = []
var current := ""
var _flash_t := 0.0
var _sockets := {}
var _flash_mat: Material

static func scene_for(id: String) -> PackedScene:
	if not _scenes.has(id):
		_scenes[id] = load("res://assets/characters/%s.glb" % id)
	return _scenes[id]

func setup(id: String, rim: Color, glow_tint: Color, shadows := true) -> void:
	var inst: Node3D = scene_for(id).instantiate()
	add_child(inst)
	meshes = Mats.reskin(inst, rim, glow_tint, shadows)
	anim = inst.find_child("AnimationPlayer", true, false)
	skeleton = inst.find_child("Skeleton3D", true, false)
	_flash_mat = Mats.flash_mat()
	if anim and not _loops_set.has(id):
		_loops_set[id] = true
		for n in ["idle", "move"]:
			if anim.has_animation(n):
				anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	if anim:
		anim.playback_default_blend_time = 0.15
		play("idle")

func has(name: String) -> bool:
	return anim != null and anim.has_animation(name)

func play(name: String, speed := 1.0, blend := 0.15, restart := false) -> void:
	if not has(name):
		return
	if name == current and not restart and anim.is_playing():
		anim.speed_scale = speed
		return
	current = name
	anim.speed_scale = speed
	anim.play(name, blend)
	if restart:
		anim.seek(0.0, true)

func length(name: String) -> float:
	return anim.get_animation(name).length if has(name) else 0.0

func is_done() -> bool:
	return anim == null or not anim.is_playing()

## A node that follows a bone (created on demand).
func socket(bone: String) -> Node3D:
	if _sockets.has(bone):
		return _sockets[bone]
	if skeleton == null or skeleton.find_bone(bone) < 0:
		return self
	var ba := BoneAttachment3D.new()
	ba.bone_name = bone
	skeleton.add_child(ba)
	_sockets[bone] = ba
	return ba

func socket_pos(bone: String, fallback_h := 1.2) -> Vector3:
	var s := socket(bone)
	if s == self:
		return global_position + Vector3(0, fallback_h, 0)
	return s.global_position

func flash(col := Color(1, 1, 1, 0.55), t := 0.09) -> void:
	_flash_t = t
	var m := Mats.flash_mat(col)
	for mi in meshes:
		mi.material_overlay = m
	set_process(true)

func _process(delta: float) -> void:
	if _flash_t > 0.0:
		_flash_t -= delta
		if _flash_t <= 0.0:
			for mi in meshes:
				mi.material_overlay = null
			set_process(false)
	else:
		set_process(false)
