extends Node
## Unified input state fed by the touch overlay, keyboard/mouse and gamepads.
## Button presses are buffered for a short window so a tap made slightly early
## (mid-swing, mid-roll) still fires, but a stale tap never fires seconds later.

const ACTIONS := ["attack", "heavy", "dodge", "jump", "special", "potion", "switch", "interact", "lock", "power"]
const BUFFER_MS := 280
const STICK_DEADZONE := 0.18

var move := Vector2.ZERO
var touch_move := Vector2.ZERO
var look := Vector2.ZERO
var block_held := false
var sprint_held := false
var touch_block := false
var touch_sprint := false
var look_sensitivity := 1.0
var move_scale := 1.0
var auto_camera := true
var _pressed := {}

func press(action: String) -> void:
	_pressed[action] = Time.get_ticks_msec()

func consume(action: String) -> bool:
	var t: int = _pressed.get(action, -1)
	if t < 0:
		return false
	_pressed.erase(action)
	return Time.get_ticks_msec() - t <= BUFFER_MS

## True if the action was pressed recently, without using it up.
func peek(action: String) -> bool:
	var t: int = _pressed.get(action, -1)
	return t >= 0 and Time.get_ticks_msec() - t <= BUFFER_MS

func clear() -> void:
	_pressed.clear()
	look = Vector2.ZERO

func take_look() -> Vector2:
	var l := look
	look = Vector2.ZERO
	return l

static func shape_stick(v: Vector2, dead := STICK_DEADZONE) -> Vector2:
	var l := v.length()
	if l < dead:
		return Vector2.ZERO
	var k: float = clamp((l - dead) / (1.0 - dead), 0.0, 1.0)
	# gentle response curve: precise near centre, full speed at the rim
	k = k * (0.55 + 0.45 * k)
	return v / l * k

func _process(delta: float) -> void:
	var k := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_W):
		k.y -= 1
	if Input.is_physical_key_pressed(KEY_S):
		k.y += 1
	if Input.is_physical_key_pressed(KEY_A):
		k.x -= 1
	if Input.is_physical_key_pressed(KEY_D):
		k.x += 1
	var pad := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	pad = shape_stick(pad)
	if touch_move.length() > 0.02:
		move = touch_move
	elif pad != Vector2.ZERO:
		move = pad
	else:
		move = k.limit_length(1.0)
	block_held = touch_block or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_SHOULDER) or Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT) > 0.4
	sprint_held = touch_sprint or Input.is_physical_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_STICK)
	var rs := shape_stick(Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)), 0.15)
	look += Vector2(rs.x * 900.0, rs.y * 520.0) * delta * look_sensitivity
	var arrows := Vector2(int(Input.is_physical_key_pressed(KEY_RIGHT)) - int(Input.is_physical_key_pressed(KEY_LEFT)), int(Input.is_physical_key_pressed(KEY_DOWN)) - int(Input.is_physical_key_pressed(KEY_UP)))
	look += Vector2(arrows.x * 420.0, arrows.y * 220.0) * delta * look_sensitivity

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_J:
				press("attack")
			KEY_K, KEY_F:
				press("heavy")
			KEY_CTRL, KEY_C:
				press("dodge")
			KEY_SPACE:
				press("jump")
			KEY_Q:
				press("special")
			KEY_R:
				press("potion")
			KEY_TAB:
				press("switch")
			KEY_E:
				press("interact")
			KEY_T:
				press("lock")
			KEY_G, KEY_V:
				press("power")
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		press("attack")
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		look += event.relative * 0.8 * look_sensitivity
	elif event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_X:
				press("attack")
			JOY_BUTTON_Y:
				press("heavy")
			JOY_BUTTON_B:
				press("dodge")
			JOY_BUTTON_A:
				press("jump")
			JOY_BUTTON_RIGHT_SHOULDER:
				press("special")
			JOY_BUTTON_DPAD_UP:
				press("potion")
			JOY_BUTTON_DPAD_RIGHT:
				press("switch")
			JOY_BUTTON_DPAD_DOWN:
				press("interact")
			JOY_BUTTON_RIGHT_STICK:
				press("lock")
			JOY_BUTTON_DPAD_LEFT:
				press("power")
	elif event is InputEventJoypadMotion and event.axis == JOY_AXIS_TRIGGER_RIGHT and event.axis_value > 0.6:
		press("heavy")
