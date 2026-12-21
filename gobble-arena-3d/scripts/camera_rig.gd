extends Camera3D

@export var follow_speed := 8.0
@export var decay := 2.4
@export var max_offset := 0.65

var target: Node3D
# Telephoto/diorama lens (48 deg) makes low-poly 3D toys look crisp, grounded & miniature-studio quality
var base_height := 22.0
var base_back := 17.5
var _desired_zoom := 1.0
var _current_zoom := 1.0
var _desired_fov := 48.0
var _trauma := 0.0
var _time := 0.0
var _hit_stop_id := 0


func _ready() -> void:
	current = true
	fov = 48.0


func set_zoom_factor(factor: float) -> void:
	_desired_zoom = clampf(factor, 1.0, 2.55)


func set_boost_fov(boosted: bool) -> void:
	_desired_fov = 53.0 if boosted else 48.0


func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


func trigger_hit_stop(duration := 0.055, slow := 0.08) -> void:
	_hit_stop_id += 1
	var my_id := _hit_stop_id
	Engine.time_scale = slow
	await get_tree().create_timer(duration, true, false, true).timeout
	if my_id == _hit_stop_id:
		Engine.time_scale = 1.0


func _process(delta: float) -> void:
	var real_dt := delta / maxf(Engine.time_scale, 0.0001)
	_current_zoom = lerpf(_current_zoom, _desired_zoom, 1.0 - exp(-3.8 * real_dt))
	fov = lerpf(fov, _desired_fov, 1.0 - exp(-5.0 * real_dt))

	var focus := Vector3.ZERO
	if is_instance_valid(target):
		focus = Vector3(target.global_position.x, 0.0, target.global_position.z)
		if "velocity" in target:
			var vel: Vector3 = target.velocity
			focus += Vector3(vel.x, 0.0, vel.z).limit_length(8.0) * 0.22

	var desired_pos := focus + Vector3(0.0, base_height * _current_zoom, base_back * _current_zoom)
	global_position = global_position.lerp(desired_pos, 1.0 - exp(-follow_speed * real_dt))

	var shake_vec := Vector3.ZERO
	if _trauma > 0.0:
		_trauma = maxf(_trauma - decay * real_dt, 0.0)
		var shake := _trauma * _trauma
		_time += real_dt * 34.0
		shake_vec = Vector3(
			max_offset * shake * sin(_time * 1.7),
			max_offset * 0.45 * shake * sin(_time * 2.9),
			max_offset * shake * cos(_time * 2.1)
		)

	global_position += shake_vec
	look_at(focus + Vector3(0.0, 0.4, 0.0), Vector3.UP)
