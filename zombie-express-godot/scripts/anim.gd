class_name Anim
## Plays clips by their short name, whatever prefix the importer gave them.
const LOOPS := ["Idle", "Idle_Gun", "Idle_Gun_Pointing", "Idle_Gun_Shoot", "Idle_Neutral", "Run", "Run_Back", "Run_Left", "Run_Right", "Run_Shoot", "Walk", "Walk2", "Interact"]
var ap: AnimationPlayer
var names := {}
var cur := ""
func _init(root: Node) -> void:
	ap = root.find_children("*", "AnimationPlayer", true, false)[0]
	for n in ap.get_animation_list():
		var s: String = n.get_slice("|", n.get_slice_count("|") - 1); names[s] = n
		if s in LOOPS: ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
func loop(n: String, speed := 1.0, blend := 0.2) -> void:
	if not names.has(n): return
	if cur != n: cur = n; ap.play(names[n], blend)
	ap.speed_scale = speed
## Changes between two walking cycles without losing step: the new clip starts at the same point of the stride.
func gait(n: String, speed := 1.0, blend := 0.2) -> void:
	if not names.has(n): return
	if cur != n:
		var k := -1.0
		if cur in GAITS and ap.is_playing(): k = fposmod(ap.current_animation_position / maxf(ap.current_animation_length, 0.01) - GAITS[cur], 1.0)
		cur = n; ap.play(names[n], blend)
		if k >= 0: ap.seek(fposmod(k + GAITS[n], 1.0) * ap.current_animation_length)
	ap.speed_scale = speed
static var GAITS := {"Walk": 0.05, "Run": 0.48, "Run_Back": 0.32}      ## where in each clip the left foot comes down (0..1)
func once(n: String, speed := 1.0, blend := 0.08) -> float:
	if not names.has(n): return 0.0
	cur = "!" + n; ap.stop(true); ap.play(names[n], blend); ap.speed_scale = speed
	return ap.get_animation(names[n]).length / speed
func seek_random() -> void: ap.seek(randf() * ap.current_animation_length)
