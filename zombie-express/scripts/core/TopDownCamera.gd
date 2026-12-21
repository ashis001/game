class_name TopDownCamera
extends Node3D

@export var follow_speed := 8.5
@export var zoom_min := 10.0
@export var zoom_max := 26.0
@export var shake_decay := 2.4
@export var max_shake_offset := 0.45

var camera: Camera3D
var target: Node3D
var distance := 16.0
var _desired_dist := 16.0
var _yaw := -0.72
var _pitch := 0.68
var _pan_offset := Vector3.ZERO
var _orbit_dragging := false
var _pan_dragging := false
var _trauma := 0.0
var _shake_t := 0.0


func _ready() -> void:
	camera = Camera3D.new()
	camera.fov = 42.0
	camera.near = 0.2
	camera.far = 180.0
	camera.current = true
	add_child(camera)


func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_desired_dist = clampf(_desired_dist - 1.4, zoom_min, zoom_max)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_desired_dist = clampf(_desired_dist + 1.4, zoom_min, zoom_max)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_orbit_dragging = event.pressed
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			_pan_dragging = event.pressed
	elif event is InputEventMouseMotion:
		if _orbit_dragging:
			_yaw -= event.relative.x * 0.006
			_pitch = clampf(_pitch + event.relative.y * 0.004, 0.42, 1.15)
		elif _pan_dragging:
			var right := Vector3(cos(_yaw), 0.0, -sin(_yaw))
			var fwd := Vector3(-sin(_yaw), 0.0, -cos(_yaw))
			_pan_offset += (-right * event.relative.x + fwd * event.relative.y) * 0.03
			_pan_offset.x = clampf(_pan_offset.x, -18.0, 18.0)
			_pan_offset.z = clampf(_pan_offset.z, -14.0, 14.0)
	elif event is InputEventMagnifyGesture:
		_desired_dist = clampf(_desired_dist / maxf(event.factor, 0.5), zoom_min, zoom_max)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_C:
		_pan_offset = Vector3.ZERO
		_yaw = -0.72
		_pitch = 0.68


func _process(delta: float) -> void:
	distance = lerpf(distance, _desired_dist, 1.0 - exp(-9.0 * delta))
	var focus := Vector3.ZERO
	if is_instance_valid(target):
		focus = Vector3(
			clampf(target.global_position.x, -22.0, 22.0),
			target.global_position.y,
			clampf(target.global_position.z, -16.0, 16.0)
		) + _pan_offset

	var shake_vec := Vector3.ZERO
	if _trauma > 0.0:
		_trauma = maxf(_trauma - shake_decay * delta, 0.0)
		var mag := _trauma * _trauma * max_shake_offset
		_shake_t += delta * 42.0
		shake_vec = Vector3(
			sin(_shake_t * 1.7) * mag,
			sin(_shake_t * 2.3) * mag * 0.6,
			cos(_shake_t * 1.9) * mag
		)

	var horiz := cos(_pitch) * distance
	var vert := sin(_pitch) * distance
	var offset := Vector3(sin(_yaw) * horiz, vert, cos(_yaw) * horiz)
	var desired_pos := focus + offset + shake_vec
	camera.global_position = camera.global_position.lerp(desired_pos, 1.0 - exp(-follow_speed * delta))
	camera.look_at(focus + Vector3(0.0, 0.85, 0.0) + shake_vec * 0.35, Vector3.UP)
