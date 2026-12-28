class_name Inp
## One place for keyboard and mouse, gamepad and touch.
static var mouse_aim := true; static var touch := false; static var t_move := Vector2.ZERO; static var t_aim := Vector2.ZERO; static var t_fire := false; static var t_use := false; static var t_sprint := false; static var q := {}
static var bot := false; static var fingers := {}
static func skip() -> bool: return Input.is_action_pressed("dodge") or Input.is_action_pressed("use") or not fingers.is_empty()
const KEYS := {"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN], "sprint": [KEY_SHIFT], "dodge": [KEY_SPACE], "reload": [KEY_R], "use": [KEY_E], "melee": [KEY_F, KEY_V], "sneak": [KEY_C], "medkit": [KEY_H], "bomb": [KEY_G], "switch": [KEY_Q], "weapon1": [KEY_1], "weapon2": [KEY_2], "weapon3": [KEY_3], "pause": [KEY_ESCAPE, KEY_P]}
const PAD := {"dodge": JOY_BUTTON_B, "reload": JOY_BUTTON_X, "use": JOY_BUTTON_A, "melee": JOY_BUTTON_RIGHT_STICK, "medkit": JOY_BUTTON_DPAD_UP, "switch": JOY_BUTTON_Y, "pause": JOY_BUTTON_START, "sprint": JOY_BUTTON_LEFT_STICK, "sneak": JOY_BUTTON_LEFT_SHOULDER, "bomb": JOY_BUTTON_RIGHT_SHOULDER}
const PADN := {"dodge": "B", "reload": "X", "use": "A", "melee": "R3", "medkit": "UP", "switch": "Y", "pause": "START", "sprint": "L3", "sneak": "LB", "bomb": "RB", "fire": "RT", "ads": "LT", "up": "L"}
const NAMES := [["up", "Move up"], ["down", "Move down"], ["left", "Move left"], ["right", "Move right"], ["sprint", "Sprint"], ["dodge", "Roll"], ["use", "Use, hold"], ["reload", "Reload"], ["melee", "Shove, strike"], ["bomb", "Pipe bomb"], ["medkit", "Medkit"], ["sneak", "Crouch"], ["switch", "Next gun"], ["pause", "Pause"]]
## The key as printed on this keyboard, or the pad button.
static func label(a: String) -> String:
	if touch: return ""
	if not mouse_aim: return PADN.get(a, "")
	if a == "fire": return "LMB"
	if a == "ads": return "RMB"
	var k: int = key(a); var s := OS.get_keycode_string(DisplayServer.keyboard_get_keycode_from_physical(k) if DisplayServer.get_name() != "headless" else k); return {"Escape": "ESC", "Space": "SPACE", "Shift": "SHIFT"}.get(s, s.to_upper())
static func key(a: String) -> int: return int(Save.d.keys.get(a, KEYS[a][0]))
static func bind(a: String, k: int) -> void:
	for o in KEYS: if o != a and key(o) == k: Save.d.keys[o] = key(a)      # swap, so no action is ever left without a key
	Save.d.keys[a] = k; keys()
static func keys() -> void:
	for a in KEYS:
		for e in InputMap.action_get_events(a): if e is InputEventKey: InputMap.action_erase_event(a, e)
		var used: Array = KEYS.keys().map(func(o): return key(o)); var l: Array = [key(a)]
		for k in KEYS[a].slice(1): if not used.has(k): l.append(k)
		for k in l: var e := InputEventKey.new(); e.physical_keycode = k; InputMap.action_add_event(a, e)
## A short rumble in the hand, on phone or pad.
static var _bz := 0
static func buzz(a: float) -> void:
	if bot or not Save.d.set.vibrate or a < 0.14 or Time.get_ticks_msec() < _bz: return
	_bz = Time.get_ticks_msec() + 90
	if touch: Input.vibrate_handheld(int(12 + 70 * a), clampf(a, 0.1, 1.0))
	elif not mouse_aim: Input.start_joy_vibration(0, a * 0.5, a, 0.08 + 0.2 * a)
static func setup() -> void:
	for a in KEYS:
		if not InputMap.has_action(a): InputMap.add_action(a)
		if PAD.has(a): var j := InputEventJoypadButton.new(); j.button_index = PAD[a]; InputMap.action_add_event(a, j)
	for x in [["fire", MOUSE_BUTTON_LEFT, JOY_AXIS_TRIGGER_RIGHT], ["ads", MOUSE_BUTTON_RIGHT, JOY_AXIS_TRIGGER_LEFT]]:
		InputMap.add_action(x[0]); var m := InputEventMouseButton.new(); m.button_index = x[1]; InputMap.action_add_event(x[0], m); var t := InputEventJoypadMotion.new(); t.axis = x[2]; t.axis_value = 1; InputMap.action_add_event(x[0], t)
	for x in [["left", JOY_AXIS_LEFT_X, -1], ["right", JOY_AXIS_LEFT_X, 1], ["up", JOY_AXIS_LEFT_Y, -1], ["down", JOY_AXIS_LEFT_Y, 1]]: var t := InputEventJoypadMotion.new(); t.axis = x[1]; t.axis_value = x[2]; InputMap.action_add_event(x[0], t)
	keys(); touch = OS.has_feature("mobile"); mouse_aim = not touch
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
