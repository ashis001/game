class_name Locomotion
## Matches walk/run clip playback to how fast a character really moves, so feet plant
## instead of skating. Speeds are the ground speed each in-place clip's planted foot
## implies at model scale 1 (measured from the bone tracks by tools/measure_anim.gd).
## "kk2/" clips come from KayKit Adventurers 2.0 (Rig_Medium, same skeleton).

const CLIP_SPEED := {
	"Walking_A": 0.69,
	"Walking_B": 0.72,
	"Walking_C": 0.46,
	"Walking_Backwards": 0.65,
	"Walking_D_Skeletons": 0.50,
	"Running_A": 3.62,
	"Running_B": 2.11,
	"Running_C": 3.69,
	"Running_Strafe_Left": 3.61,
	"Running_Strafe_Right": 3.61,
	"kk2/Walking_B": 0.93,
	"kk2/Running_A": 3.14,
	"kk2/Running_B": 7.81,
}

## Playback rate for `clip` so its feet keep pace with `speed` (m/s) at `model_scale`.
## Clamped so a clip never looks frantic or frozen; the caller picks a faster clip
## when the rate would run past the top.
static func rate(clip: String, speed: float, model_scale: float, lo := 0.6, hi := 1.9) -> float:
	var ref: float = CLIP_SPEED.get(clip, 0.0) * model_scale
	if ref <= 0.0:
		return 1.0
	return clamp(speed / ref, lo, hi)

## KayKit Adventurers 2.0 animations retargeted onto a KayKit character: both rigs share
## bone names and rest pose, so only the skeleton's node path inside the model differs.
static var _kit_libs := {}

static func kit_library(skel_path: String, names: Array) -> AnimationLibrary:
	var key := skel_path + "|" + ",".join(names)
	if _kit_libs.has(key):
		return _kit_libs[key]
	var lib := AnimationLibrary.new()
	for f in ["res://assets/animations/Rig_Medium_General.glb", "res://assets/animations/Rig_Medium_MovementBasic.glb"]:
		var s: Node = load(f).instantiate()
		var sap: AnimationPlayer = s.find_child("AnimationPlayer", true, false)
		for n in names:
			if sap and sap.has_animation(n) and not lib.has_animation(n):
				var a: Animation = sap.get_animation(n).duplicate(true)
				for i in range(a.get_track_count() - 1, -1, -1):
					var p := str(a.track_get_path(i))
					var c := p.find(":")
					if c < 0:
						a.remove_track(i)
						continue
					a.track_set_path(i, NodePath(skel_path + p.substr(c)))
				lib.add_animation(n, a)
		s.free()
	_kit_libs[key] = lib
	return lib
