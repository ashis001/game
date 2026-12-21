class_name Inp
## One place for keyboard and mouse, gamepad and touch.
static var mouse_aim := true; static var touch := false; static var t_move := Vector2.ZERO; static var t_aim := Vector2.ZERO; static var t_fire := false; static var t_use := false; static var t_sprint := false; static var q := {}
static var bot := false; static var fingers := {}
static func skip() -> bool: return Input.is_action_pressed("dodge") or Input.is_action_pressed("use") or not fingers.is_empty()
const KEYS := {"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN], "sprint": [KEY_SHIFT], "dodge": [KEY_SPACE], "reload": [KEY_R], "use": [KEY_E], "melee": [KEY_F, KEY_V], "sneak": [KEY_C], "medkit": [KEY_H], "switch": [KEY_Q], "weapon1": [KEY_1], "weapon2": [KEY_2], "weapon3": [KEY_3], "pause": [KEY_ESCAPE, KEY_P]}
const PAD := {"dodge": JOY_BUTTON_B, "reload": JOY_BUTTON_X, "use": JOY_BUTTON_A, "melee": JOY_BUTTON_RIGHT_STICK, "medkit": JOY_BUTTON_DPAD_UP, "switch": JOY_BUTTON_Y, "pause": JOY_BUTTON_START, "sprint": JOY_BUTTON_LEFT_STICK, "sneak": JOY_BUTTON_LEFT_SHOULDER}
static func setup() -> void:
	for a in KEYS:
		if not InputMap.has_action(a): InputMap.add_action(a)
		for k in KEYS[a]: var e := InputEventKey.new(); e.physical_keycode = k; InputMap.action_add_event(a, e)
		if PAD.has(a): var j := InputEventJoypadButton.new(); j.button_index = PAD[a]; InputMap.action_add_event(a, j)
	for x in [["fire", MOUSE_BUTTON_LEFT, JOY_AXIS_TRIGGER_RIGHT], ["ads", MOUSE_BUTTON_RIGHT, JOY_AXIS_TRIGGER_LEFT]]:
		InputMap.add_action(x[0]); var m := InputEventMouseButton.new(); m.button_index = x[1]; InputMap.action_add_event(x[0], m); var t := InputEventJoypadMotion.new(); t.axis = x[2]; t.axis_value = 1; InputMap.action_add_event(x[0], t)
	for x in [["left", JOY_AXIS_LEFT_X, -1], ["right", JOY_AXIS_LEFT_X, 1], ["up", JOY_AXIS_LEFT_Y, -1], ["down", JOY_AXIS_LEFT_Y, 1]]: var t := InputEventJoypadMotion.new(); t.axis = x[1]; t.axis_value = x[2]; InputMap.action_add_event(x[0], t)
	touch = OS.has_feature("mobile"); mouse_aim = not touch
static func note(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed: fingers[e.index] = true
		else: fingers.erase(e.index)
	if bot: return
	if e is InputEventScreenTouch: touch = true; mouse_aim = false
	elif e is InputEventMouseMotion and e.relative.length() > 2 and not OS.has_feature("mobile"): mouse_aim = true; touch = false
	elif e is InputEventJoypadMotion and absf(e.axis_value) > 0.4 or e is InputEventJoypadButton: mouse_aim = false; touch = false
static func move() -> Vector2: return t_move if t_move != Vector2.ZERO or bot else Input.get_vector("left", "right", "up", "down")
static func aim_stick() -> Vector2: return t_aim if touch or bot else Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
static func fire() -> bool: return t_fire or (not bot and Input.is_action_pressed("fire") and not touch)
static func ads() -> bool: return not bot and Input.is_action_pressed("ads")
static func use() -> bool: return t_use or (not bot and Input.is_action_pressed("use"))
static func sprint() -> bool: return t_sprint or (not bot and Input.is_action_pressed("sprint"))
static func hit(a: String) -> bool:
	if q.get(a, false): q.erase(a); return true
	return not bot and not (a == "fire" and touch) and Input.is_action_just_pressed(a)
static func clear() -> void: t_move = Vector2.ZERO; t_aim = Vector2.ZERO; t_fire = false; t_use = false; t_sprint = false; q.clear()
