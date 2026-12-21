class_name CameraRig
extends Node3D
## CameraController: elevated isometric 3D view. Touch: 1 finger pan, pinch zoom, 2-finger twist (limited).
## Mouse: drag pan (right/middle), wheel zoom, Q/E rotate, WASD pan. Boss focus + screen shake.

var cam: Camera3D
var yaw := 0.0
var pitch := deg_to_rad(54.0)
var dist := 60.0
var target_dist := 60.0
var focus := Vector3(0, 0, 2)
var target_focus := Vector3(0, 0, 2)
var min_dist := 26.0
var max_dist := 84.0
var yaw_limit := deg_to_rad(35.0)
var bounds := 30.0
var _shake := 0.0
var _touches := {}
var _pinch_d := 0.0
var _pinch_a := 0.0
var drag_enabled := true
var _focus_lock := 0.0
var input_blocker: Callable    # returns true if a screen position is over UI

func _ready() -> void:
	cam = Camera3D.new()
	cam.fov = 38.0
	cam.near = 0.5
	cam.far = 400.0
	add_child(cam)
	cam.make_current()
	_apply(1.0)

func shake(a: float) -> void:
	if not bool(Save.setting("shake")):
		return
	_shake = min(1.2, max(_shake, a))

func focus_on(p: Vector3, d := -1.0, hold := 0.0) -> void:
	target_focus = Vector3(p.x, 0, p.z)
	if d > 0.0:
		target_dist = d
	_focus_lock = hold

func _process(delta: float) -> void:
	_focus_lock = max(0.0, _focus_lock - delta)
	var pan := Vector3.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): pan.z -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): pan.z += 1
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): pan.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): pan.x += 1
	if pan != Vector3.ZERO:
		target_focus += pan.normalized().rotated(Vector3.UP, yaw) * delta * dist * 0.8
	if Input.is_key_pressed(KEY_Q): yaw = clamp(yaw - delta * 1.2, -yaw_limit, yaw_limit)
	if Input.is_key_pressed(KEY_E): yaw = clamp(yaw + delta * 1.2, -yaw_limit, yaw_limit)
	_apply(delta)

func _apply(delta: float) -> void:
	target_focus.x = clamp(target_focus.x, -bounds, bounds)
	target_focus.z = clamp(target_focus.z, -bounds, bounds + 6.0)
	target_dist = clamp(target_dist, min_dist, max_dist)
	var k := 1.0 - exp(-delta * 8.0)
	focus = focus.lerp(target_focus, k)
	dist = lerp(dist, target_dist, k)
	# pitch eases flatter when zoomed in so heroes read better
	var p: float = lerp(deg_to_rad(44.0), pitch, clamp((dist - min_dist) / (max_dist - min_dist) * 1.4, 0.0, 1.0))
	var off := Vector3(0, sin(p), cos(p)) * dist
	off = off.rotated(Vector3.UP, yaw)
	var sh := Vector3.ZERO
	if _shake > 0.0:
		sh = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * _shake * 0.6
		_shake = max(0.0, _shake - delta * 2.5)
	cam.global_position = focus + off + sh
	cam.look_at(focus + sh * 0.5, Vector3.UP)

func _blocked(pos: Vector2) -> bool:
	return input_blocker.is_valid() and input_blocker.call(pos)

## Returns true when the event was used for camera control.
func handle_input(ev: InputEvent) -> bool:
	if ev is InputEventScreenTouch:
		if ev.pressed:
			if _blocked(ev.position):
				return false
			_touches[ev.index] = ev.position
		else:
			_touches.erase(ev.index)
		if _touches.size() == 2:
			var v: Array = _touches.values()
			_pinch_d = (v[0] as Vector2).distance_to(v[1])
			_pinch_a = ((v[1] as Vector2) - (v[0] as Vector2)).angle()
		return false
	if ev is InputEventScreenDrag:
		if not _touches.has(ev.index):
			return false
		_touches[ev.index] = ev.position
		if _touches.size() == 1 and drag_enabled and _focus_lock <= 0.0:
			_pan_pixels(ev.relative)
			return ev.relative.length() > 2.0
		if _touches.size() == 2:
			var v2: Array = _touches.values()
			var d := (v2[0] as Vector2).distance_to(v2[1])
			var a := ((v2[1] as Vector2) - (v2[0] as Vector2)).angle()
			if _pinch_d > 0.0:
				target_dist *= _pinch_d / max(d, 1.0)
				yaw = clamp(yaw - wrapf(a - _pinch_a, -PI, PI), -yaw_limit, yaw_limit)
			_pinch_d = d
			_pinch_a = a
			return true
	if ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP and ev.pressed:
			target_dist *= 0.9
			return true
		if ev.button_index == MOUSE_BUTTON_WHEEL_DOWN and ev.pressed:
			target_dist *= 1.1
			return true
	if ev is InputEventMouseMotion and (ev.button_mask & (MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE)) != 0:
		_pan_pixels(ev.relative)
		return true
	if ev is InputEventMagnifyGesture:
		target_dist /= ev.factor
		return true
	if ev is InputEventPanGesture:
		_pan_pixels(-ev.delta * 12.0)
		return true
	return false

func _pan_pixels(rel: Vector2) -> void:
	var s := dist / get_viewport().get_visible_rect().size.y * 1.6
	target_focus += Vector3(-rel.x, 0, -rel.y).rotated(Vector3.UP, yaw) * s

## Ground point under a screen position (y = 0 plane).
func ground_at(screen: Vector2) -> Vector3:
	var o := cam.project_ray_origin(screen)
	var d := cam.project_ray_normal(screen)
	if abs(d.y) < 0.0001:
		return Vector3.ZERO
	var t := -o.y / d.y
	return o + d * t
