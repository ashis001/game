class_name CamRig extends Node3D
## High three-quarter camera. It tips steeper when the player is behind the train, so the platform stays in view.
var camera: Camera3D; var follow: Node3D; var cine := false; var focus := Vector3.ZERO; var menu := false
var _pitch := 30.0; var _shake := 0.0; var _look := Vector3.ZERO; var _dist := 25.0; var _yaw := 0.0
const DIR := Vector3(0.885, 0, 0.465)      ## flat view direction: across the tracks to the train
func _ready() -> void: camera = Camera3D.new(); camera.fov = 45; camera.near = 0.3; camera.far = 260; add_child(camera); camera.make_current()
func shake(a: float) -> void: Inp.buzz(a); _shake = minf(1.0, maxf(_shake, a) * Save.d.set.shake)
func cut() -> void: var v := _sv; _sv = Vector3.ZERO; _tick(100.0); _sv = v
func flat_forward() -> Vector3: return DIR.rotated(Vector3.UP, _yaw).normalized()
func _process(dt: float) -> void: _tick(dt)
var _shot := 0.0; var _sp := Vector3.ZERO; var _sl := Vector3.ZERO; var _sv := Vector3.ZERO; var _sf := 45.0; var _on := false; var _rel := 1.0
## Directed shot: world position, target, lens, slow drift. Without one the normal game view returns smoothly.
func shot(pos: Vector3, look: Vector3, fov := 45.0, drift := Vector3.ZERO, blend := false) -> void: _sp = pos; _sl = look; _sf = fov; _sv = drift; _on = true; _rel = 1.6 if blend else 100.0; if not blend: _shot = 1.0
func look_at_point(p: Vector3) -> void: _sl = p
func release(time := 1.6) -> void: _on = false; _rel = 1.0 / time
func _tick(dt: float) -> void:
	if follow == null or not is_instance_valid(follow): return
	var p: Vector3 = follow.shown().origin if follow is Player else follow.global_position; var t := Time.get_ticks_msec() / 1000.0; var pitch := 23.0; var dist := 11.6; var yaw := 0.0; var want := p
	if menu: want = p + Vector3(-1.5, 0.1, 5.5); pitch = 3.2 + sin(t * 0.11) * 0.3; dist = 17; yaw = -0.16 + sin(t * 0.07) * 0.015
	elif cine: want = p + Vector3(-3, 0, 3); dist = 22; pitch = 17
	elif follow is Player:
		var behind: float = clampf((p.x - 3.2) / 2.0, 0, 1); pitch = lerpf(23, 46, behind); dist = lerpf(10.8 if Inp.touch else 11.6, 13.4, behind)
		_look = _look.lerp(G.player.aim * 2.2 if G.player.alive() else Vector3.ZERO, 1 - exp(-3 * dt)); want = p + _look + flat_forward() * lerpf(1.1, 0.3, behind)
		if G.player.ads: dist -= 2.5
	var k := 1 - exp(-6 * dt); focus = focus.lerp(want, k); var s := 1 - exp(-2.5 * dt); _pitch = lerpf(_pitch, pitch, s); _dist = lerpf(_dist, dist, s); _yaw = lerpf(_yaw, yaw, s)
	_shake = maxf(0, _shake - dt * 1.7); var q := _shake * _shake * 0.9; var o := Vector3(sin(t * 61), sin(t * 73 + 1), sin(t * 67 + 2)) * q
	var dir := (flat_forward() * cos(deg_to_rad(_pitch)) + Vector3.DOWN * sin(deg_to_rad(_pitch))).normalized()
	camera.global_position = focus + Vector3.UP * 1.0 - dir * _dist + o; camera.look_at(focus + Vector3.UP * 1.0 + o * 0.4); camera.fov = 45.0
	_shot = move_toward(_shot, 1.0 if _on else 0.0, dt * _rel)
	if _shot > 0:
		_sp += _sv * dt; var k2 := _shot * _shot * (3 - 2 * _shot); var sb := Transform3D(Basis(), _sp + o * 0.5).looking_at(_sl, Vector3.UP); camera.global_transform = camera.global_transform.interpolate_with(sb, k2); camera.fov = lerpf(45.0, _sf, k2)
