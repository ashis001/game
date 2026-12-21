extends Node3D
## Third-person orbit camera with collision, lock-on framing, shake and cinematic overrides.

var target: Node3D
var lock_target: Node3D
var yaw := PI
var pitch := -0.32
var distance := 5.6
var height := 1.55
var camera: Camera3D
var arm: SpringArm3D
var _shake := 0.0
var _shake_time := 0.0
var cinematic := false
var cine_from := Vector3.ZERO
var cine_look := Vector3.ZERO
var cine_cut := false   # place the cinematic camera exactly at cine_from (no easing)
var cine_cam: Camera3D
var base_fov := 64.0
var _fov_kick := 0.0
var _idle_look := 0.0
var _yaw_vel := 0.0

func _ready() -> void:
	arm = SpringArm3D.new()
	arm.spring_length = distance
	arm.margin = 0.25
	var sph := SphereShape3D.new()
	sph.radius = 0.25
	arm.shape = sph
	add_child(arm)
	camera = Camera3D.new()
	camera.fov = base_fov
	camera.far = 260.0
	camera.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	arm.add_child(camera)
	camera.make_current()
	cine_cam = Camera3D.new()
	cine_cam.fov = 55.0
	cine_cam.far = 260.0
	add_child(cine_cam)
	cine_cam.top_level = true

func add_shake(strength: float, duration: float) -> void:
	_shake = max(_shake, strength)
	_shake_time = max(_shake_time, duration)

## Brief FOV kick (negative = zoom-in punch for heavy hits, positive = speed burst).
func punch(deg: float) -> void:
	_fov_kick = deg

func _target_pos() -> Vector3:
	# read the *interpolated* transform so the camera follows the smooth, rendered
	# position of the Warden instead of stepping at the physics tick rate
	return target.get_global_transform_interpolated().origin

func snap() -> void:
	if target:
		global_position = target.global_position + Vector3(0, height, 0)

func _process(delta: float) -> void:
	if not target:
		return
	if cinematic:
		if not cine_cam.current:
			cine_cam.global_transform = camera.global_transform
			cine_cam.make_current()
		if cine_cut:
			cine_cam.global_position = cine_from
		else:
			cine_cam.global_position = cine_cam.global_position.lerp(cine_from, min(1.0, delta * 2.5))
		cine_cam.look_at(cine_look, Vector3.UP)
		return
	if cine_cam.current:
		camera.make_current()
	var look := Controls.take_look()
	yaw -= look.x * 0.0055
	pitch = clamp(pitch - look.y * 0.004, -1.05, 0.35)
	var tp := _target_pos()
	if look.length_squared() > 0.01:
		_idle_look = 0.0
	else:
		_idle_look += delta
	var locked := is_instance_valid(lock_target)
	if locked:
		var to: Vector3 = lock_target.global_position - tp
		var desired := atan2(-to.x, -to.z)
		yaw = lerp_angle(yaw, desired, 1.0 - exp(-delta * 7.0))
		pitch = lerp(pitch, -0.28, 1.0 - exp(-delta * 3.0))
	elif Controls.auto_camera and _idle_look > 1.1 and Controls.move.length() > 0.5:
		# auto-recenter behind the Warden while running (sideways/back input is left alone)
		var vel: Vector3 = target.velocity if "velocity" in target else Vector3.ZERO
		vel.y = 0
		if vel.length() > 3.0 and Controls.move.y < 0.3:
			var desired := atan2(-vel.x, -vel.z)
			yaw = lerp_angle(yaw, desired, 1.0 - exp(-delta * 1.4))
	var goal := tp + Vector3(0, height, 0)
	# frame-rate independent smoothing; tighter vertically so jumps don't feel floaty
	var g := global_position
	var kx := 1.0 - exp(-delta * 16.0)
	var ky := 1.0 - exp(-delta * 9.0)
	global_position = Vector3(lerp(g.x, goal.x, kx), lerp(g.y, goal.y, ky), lerp(g.z, goal.z, kx))
	rotation = Vector3(pitch, yaw, 0)
	var want_dist := distance + (0.8 if locked else 0.0)
	arm.spring_length = lerp(arm.spring_length, want_dist, 1.0 - exp(-delta * 4.0))
	# FOV: widen when sprinting, kick on punches, ease back
	var sprinting: bool = Controls.sprint_held and Controls.move.length() > 0.3
	_fov_kick = lerp(_fov_kick, 0.0, 1.0 - exp(-delta * 7.0))
	camera.fov = lerp(camera.fov, base_fov + (6.0 if sprinting else 0.0) + _fov_kick, 1.0 - exp(-delta * 10.0))
	camera.h_offset = 0.0
	camera.v_offset = 0.0
	if _shake_time > 0.0:
		_shake_time -= delta
		var k: float = _shake * clamp(_shake_time * 4.0, 0.0, 1.0)
		camera.h_offset = randf_range(-k, k) * 0.12
		camera.v_offset = randf_range(-k, k) * 0.12

func forward_flat() -> Vector3:
	return Vector3(-sin(yaw), 0, -cos(yaw))

func right_flat() -> Vector3:
	return Vector3(cos(yaw), 0, -sin(yaw))
