extends Control
## Mobile touch overlay: floating joystick (left), action buttons (right),
## drag-to-look on any free area. Works with mouse via touch emulation.

signal pause_pressed

const GOLD := Color(0.95, 0.78, 0.38)
const DARK := Color(0.05, 0.06, 0.09, 0.55)

var special_fill := 0.0
var potions := 0
var interact_label := ""
var weapon_name := ""
var lock_active := false
var buttons := {}
var _touches := {}
var _joy_origin := Vector2.ZERO
var _joy_pos := Vector2.ZERO
var _joy_active := false
var _press_time := {}
var _flash := {}
var _scale := {}
var button_scale := 1.0
var power_id := ""
var power_frac := 0.0
var power_left := 0.0
const JOY_R := 78.0

var _ci: CanvasItem
var _vp: SubViewport
var _cv: Control
var _tex: TextureRect
var _joy_sig := []

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ci = self
	_vp = SubViewport.new()
	_vp.transparent_bg = true
	_vp.disable_3d = true
	_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(_vp)
	_cv = Control.new()
	_cv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cv.draw.connect(_paint)
	_vp.add_child(_cv)
	_tex = TextureRect.new()
	_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_tex.stretch_mode = TextureRect.STRETCH_SCALE
	_tex.texture = _vp.get_texture()
	_tex.show_behind_parent = false
	add_child(_tex)

## Size the off-screen canvas to real screen pixels so buttons stay sharp on any phone.
func _fit_canvas() -> void:
	var logical := get_viewport_rect().size
	var phys := Vector2(DisplayServer.window_get_size())
	var f: float = clamp(phys.y / max(logical.y, 1.0), 1.0, 3.0)
	if _tex.size != logical:
		_tex.position = -global_position
		_tex.size = logical
	var want := Vector2i(ceili(logical.x * f), ceili(logical.y * f))
	if _vp.size != want:
		_vp.size = want
		_cv.scale = Vector2(f, f)
		_cv.size = logical

func _layout() -> void:
	var s := get_viewport_rect().size
	var k := button_scale
	var a := Vector2(s.x - 128 * k, s.y - 122 * k)
	# arc layout around the thumb: attack in the corner, skills fanned around it
	buttons = {
		"attack": [a, 66.0, "sword", "ATTACK"],
		"heavy": [a + Vector2(-150, 16), 42.0, "burst", "HEAVY"],
		"dodge": [a + Vector2(-122, -108), 42.0, "roll", "ROLL"],
		"block": [a + Vector2(-16, -158), 42.0, "shield", "BLOCK"],
		"special": [a + Vector2(-262, -40), 40.0, "star", "ART"],
		"jump": [a + Vector2(80, -262), 34.0, "jump", ""],
		"lock": [a + Vector2(-110, -238), 32.0, "lock", ""],
		"potion": [a + Vector2(-268, 72), 32.0, "potion", ""],
		"power": [a + Vector2(-236, -152), 40.0, "pw_" + (power_id if power_id != "" else "none"), "POWER"],
		"switch": [Vector2(s.x - 124, 50), 28.0, "switch", ""],
		"pause": [Vector2(s.x - 52, 50), 28.0, "pause", ""],
	}
	if interact_label != "":
		buttons["interact"] = [a + Vector2(-392, -96), 46.0, "hand", interact_label]
	if k != 1.0:
		for key in buttons:
			if key == "switch" or key == "pause":
				continue
			var b: Array = buttons[key]
			b[0] = a + (b[0] - a) * k
			b[1] = b[1] * k

var _sig := []

func _process(d: float) -> void:
	_layout()
	var animating := false
	for k in _scale.keys():
		var held: bool = _touches.values().has("btn:" + k)
		var target := 0.92 if held else 1.0
		_scale[k] = lerp(float(_scale[k]), target, 1.0 - exp(-d * 18.0))
		if abs(float(_scale[k]) - target) > 0.003:
			animating = true
	for k in _flash.keys():
		if _flash[k] > 0.0:
			_flash[k] = max(0.0, _flash[k] - d * 4.2)
			animating = true
	# the overlay is ~80 shapes and labels: only rebuild it when something on it changed
	var sig := [get_viewport_rect().size, button_scale, snappedf(special_fill, 0.01), potions, interact_label,
		weapon_name, lock_active, power_id, snappedf(power_frac, 0.01), ceili(power_left)]
	if special_fill >= 1.0:
		sig.append(int(Time.get_ticks_msec() / 66))  # ready-glow pulse, 15 updates a second
	if animating or sig != _sig:
		_sig = sig
		_fit_canvas()
		_cv.queue_redraw()
		_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	var jsig := [_joy_active, _joy_origin, _joy_pos, get_viewport_rect().size]
	if jsig != _joy_sig:
		_joy_sig = jsig
		queue_redraw()

func _hit_button(p: Vector2) -> String:
	for k in buttons:
		var b: Array = buttons[k]
		if p.distance_to(b[0]) <= b[1] * 1.22 + 6.0:
			return k
	return ""

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventScreenTouch:
		var idx: int = event.index
		if event.pressed:
			var btn := _hit_button(event.position)
			var s := get_viewport_rect().size
			if btn != "":
				_touches[idx] = "btn:" + btn
				_press_time[btn] = Time.get_ticks_msec()
				_flash[btn] = 1.0
				_scale[btn] = 0.86
				if OS.has_feature("mobile"):
					Input.vibrate_handheld(12)
				_button_down(btn)
			elif _joy_zone(event.position):
				_touches[idx] = "joy"
				_joy_active = true
				# fixed stick: the base stays at its home spot; floating: it appears under the thumb
				_joy_origin = _joy_home() if _joy_fixed() else event.position
				_joy_pos = event.position
				_update_stick()
			else:
				_touches[idx] = "look"
			get_viewport().set_input_as_handled()
		else:
			var role: String = _touches.get(idx, "")
			if role == "joy":
				_joy_active = false
				Controls.touch_move = Vector2.ZERO
			elif role.begins_with("btn:"):
				_button_up(role.substr(4))
			_touches.erase(idx)
	elif event is InputEventScreenDrag:
		var role: String = _touches.get(event.index, "")
		if role == "joy":
			_joy_pos = event.position
			_update_stick()
			get_viewport().set_input_as_handled()
		elif role == "look":
			var norm: float = 720.0 / max(get_viewport_rect().size.y, 1.0)
			Controls.look += event.relative * 1.05 * norm * Controls.look_sensitivity
			get_viewport().set_input_as_handled()

## Where the stick rests: bottom-left corner.
func _joy_home() -> Vector2:
	return Vector2(170, get_viewport_rect().size.y - 160)

func _joy_fixed() -> bool:
	return Settings.get_opt("joystick") == "fixed"

## Fixed: only a touch on or near the stick grabs it. Floating: anywhere on the lower-left area.
func _joy_zone(p: Vector2) -> bool:
	var s := get_viewport_rect().size
	if _joy_fixed():
		return p.distance_to(_joy_home()) <= JOY_R * 1.9
	return p.x < s.x * 0.45 and p.y > 110

## Floating (default): the stick appears under the thumb and its base follows the thumb past
## the rim, so reversing direction is instant. Fixed: the base never moves.
func _update_stick() -> void:
	var v: Vector2 = (_joy_pos - _joy_origin) / JOY_R
	if v.length() > 1.0:
		if not _joy_fixed():
			_joy_origin = _joy_pos - v.normalized() * JOY_R
		v = v.normalized()
	Controls.touch_move = Controls.shape_stick(v, 0.1)

func _button_down(b: String) -> void:
	match b:
		"block":
			Controls.touch_block = true
		"dodge":
			pass
		"pause":
			pause_pressed.emit()
		_:
			Controls.press(b)

func _button_up(b: String) -> void:
	match b:
		"block":
			Controls.touch_block = false
		"dodge":
			var held := Time.get_ticks_msec() - int(_press_time.get(b, 0))
			Controls.touch_sprint = false
			if held < 260:
				Controls.press("dodge")

func _physics_process(_d: float) -> void:
	if _touches.values().has("btn:dodge"):
		var held := Time.get_ticks_msec() - int(_press_time.get("dodge", 0))
		Controls.touch_sprint = held >= 260

func reset() -> void:
	_touches.clear()
	_joy_active = false
	Controls.touch_move = Vector2.ZERO
	Controls.touch_block = false
	Controls.touch_sprint = false

func _draw() -> void:
	_ci = self
	var s := get_viewport_rect().size
	# joystick
	var base := _joy_origin if _joy_active else _joy_home()
	var knob := _joy_pos if _joy_active else base
	if _joy_active and knob.distance_to(base) > JOY_R:
		knob = base + (knob - base).normalized() * JOY_R
	var ja := 1.0 if _joy_active else 0.55
	_ci.draw_circle(base, JOY_R + 6, Color(0, 0, 0, 0.18 * ja))
	_ci.draw_arc(base, JOY_R, 0, TAU, 64, Color(1, 1, 1, 0.16 * ja), 2.0, true)
	for i in 4:
		var ang := i * PI * 0.5
		var tip := base + Vector2.from_angle(ang) * (JOY_R - 10)
		_ci.draw_colored_polygon(PackedVector2Array([tip + Vector2.from_angle(ang) * 6, tip + Vector2.from_angle(ang + 1.9) * 6, tip + Vector2.from_angle(ang - 1.9) * 6]), Color(GOLD, 0.35 * ja))
	_bevel_circle(knob, 34, Color(0.85, 0.82, 0.76, 0.5 * ja + 0.15), ja)

## Buttons are painted into an off-screen texture only when they change (press, cooldown,
## focus fill...) and shown as one image, instead of ~280 separate draws every frame.
func _paint() -> void:
	_ci = _cv
	var font := ThemeDB.fallback_font
	# shapes first, every label last: text in between would split the GPU batches
	var _texts := []
	for k in buttons:
		var b: Array = buttons[k]
		var c: Vector2 = b[0]
		var sc: float = _scale.get(k, 1.0)
		var r: float = b[1] * sc
		var held: bool = _touches.values().has("btn:" + k)
		var fl: float = _flash.get(k, 0.0)
		var tint := Color(0.13, 0.11, 0.09, 0.62)
		if k == "attack":
			tint = Color(0.32, 0.12, 0.08, 0.7)
		elif k == "special" and special_fill >= 1.0:
			tint = Color(0.1, 0.24, 0.36, 0.75)
		elif k == "lock" and lock_active:
			tint = Color(0.36, 0.26, 0.08, 0.8)
		elif k == "interact":
			tint = Color(0.3, 0.24, 0.08, 0.8)
		elif k == "power" and power_id != "" and power_frac <= 0.0:
			tint = Color(0.12, 0.2, 0.42, 0.8)
		_bevel_circle(c, r, tint, 1.0, held)
		if fl > 0.0:
			_ci.draw_arc(c, r + 4 + (1.0 - fl) * 14.0, 0, TAU, 48, Color(1, 0.85, 0.5, fl * 0.7), 3.0, true)
		if k == "special":
			_ci.draw_arc(c, r + 6, 0, TAU, 48, Color(0, 0, 0, 0.45), 6.0, true)
			var col := Color(0.55, 0.85, 1.0) if special_fill < 1.0 else Color(1.0, 0.86, 0.4, 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.008))
			_ci.draw_arc(c, r + 6, -PI * 0.5, -PI * 0.5 + TAU * special_fill, 48, col, 5.0, true)
		var ic := Color(1, 0.96, 0.88) if not (k == "special" and special_fill < 1.0) else Color(1, 1, 1, 0.45)
		if k == "power" and (power_id == "" or power_frac > 0.0):
			ic = Color(1, 1, 1, 0.4)
		_icon(b[2], c, r * 0.5, ic)
		if k == "power" and power_frac > 0.0:
			# cooldown: dark sweep + seconds left
			var pts := PackedVector2Array([c])
			var steps := 32
			for i in steps + 1:
				var ang := -PI * 0.5 + TAU * power_frac * float(i) / steps
				pts.append(c + Vector2.from_angle(ang) * r)
			if pts.size() >= 3:
				_ci.draw_colored_polygon(pts, Color(0, 0, 0, 0.55))
			var txt := str(int(ceil(power_left)))
			var tw := font.get_string_size(txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
			_texts.append([c + Vector2(-tw * 0.5, 8), txt, 22, 5, Color(0, 0, 0, 0.9), true])
			_texts.append([c + Vector2(-tw * 0.5, 8), txt, 22, 0, Color.WHITE, false])
		var cap: String = b[3]
		if k == "potion":
			cap = "×%d" % potions if potions > 0 else "◆%d" % Shop.potion_price()
		if cap != "":
			var cs := 12 if k != "interact" else 17
			var cw := font.get_string_size(cap, HORIZONTAL_ALIGNMENT_LEFT, -1, cs).x
			var cp := c + Vector2(-cw * 0.5, r + 15)
			if k == "potion":
				cp = c + Vector2(r * 0.45, r * 0.75)
			_texts.append([cp, cap, cs, 4, Color(0, 0, 0, 0.85), true])
			_texts.append([cp, cap, cs, 0, Color(1, 0.88, 0.6), false])
	# queued labels: [pos, text, font size, outline size, colour, is_outline]
	for t in _texts:
		if t[5]:
			_ci.draw_string_outline(font, t[0], t[1], HORIZONTAL_ALIGNMENT_LEFT, -1, t[2], t[3], t[4])
	for t in _texts:
		if not t[5]:
			_ci.draw_string(font, t[0], t[1], HORIZONTAL_ALIGNMENT_LEFT, -1, t[2], t[4])
	if weapon_name != "":
		var sw: Array = buttons["switch"]
		var ww := font.get_string_size(weapon_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		_ci.draw_string_outline(font, sw[0] + Vector2(-ww * 0.5, 46), weapon_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 4, Color(0, 0, 0, 0.8))
		_ci.draw_string(font, sw[0] + Vector2(-ww * 0.5, 46), weapon_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 0.88, 0.6))

## Glassy, beveled disc: drop shadow, radial body, top highlight, metallic rim.
func _bevel_circle(c: Vector2, r: float, body: Color, alpha := 1.0, pressed := false) -> void:
	_ci.draw_circle(c + Vector2(0, 3), r + 2, Color(0, 0, 0, 0.35 * alpha))
	var steps := 6
	for i in steps:
		var t := float(i) / steps
		var col := body.lightened(0.18 * t) if not pressed else body.darkened(0.1 * t)
		col.a = body.a * alpha
		_ci.draw_circle(c + Vector2(0, -r * 0.12 * t), r * (1.0 - t * 0.55), col)
	# specular crescent
	if not pressed:
		_ci.draw_arc(c, r * 0.8, PI * 1.15, PI * 1.85, 24, Color(1, 1, 1, 0.16 * alpha), r * 0.18, true)
	_ci.draw_arc(c, r, 0, TAU, 56, Color(0.08, 0.06, 0.04, 0.9 * alpha), 4.0, true)
	_ci.draw_arc(c, r - 1.5, PI, TAU, 40, Color(1.0, 0.85, 0.5, 0.95 * alpha), 2.0, true)
	_ci.draw_arc(c, r - 1.5, 0, PI, 40, Color(0.62, 0.44, 0.18, 0.9 * alpha), 2.0, true)

## Vector icons, so they render identically on every device (no emoji fonts needed).
func _icon(kind: String, c: Vector2, u: float, col: Color) -> void:
	var sh := Color(0, 0, 0, 0.55)
	var w: float = max(2.0, u * 0.16)
	match kind:
		"sword":
			for pass_i in 2:
				var o := Vector2(1.5, 2) if pass_i == 0 else Vector2.ZERO
				var cc := sh if pass_i == 0 else col
				var tip := c + Vector2(u * 0.85, -u * 0.85) + o
				var hilt := c + Vector2(-u * 0.45, u * 0.45) + o
				var d := (tip - hilt).normalized()
				var n := Vector2(-d.y, d.x)
				_ci.draw_colored_polygon(PackedVector2Array([tip, hilt + n * u * 0.16, hilt - n * u * 0.16]), cc)
				_ci.draw_line(hilt + n * u * 0.42, hilt - n * u * 0.42, cc, w * 1.2, true)
				_ci.draw_line(hilt, hilt - d * u * 0.42, cc, w * 1.2, true)
				_ci.draw_circle(hilt - d * u * 0.5, w * 0.9, cc)
		"burst":
			var pts := PackedVector2Array()
			for i in 16:
				var rr := u * (0.95 if i % 2 == 0 else 0.42)
				pts.append(c + Vector2.from_angle(i * TAU / 16.0 - PI * 0.5) * rr)
			_ci.draw_colored_polygon(pts, col)
			_ci.draw_circle(c, u * 0.22, Color(0.3, 0.12, 0.05, 0.9))
		"roll":
			for i in 2:
				var x := c.x - u * 0.45 + i * u * 0.55
				_ci.draw_polyline(PackedVector2Array([Vector2(x, c.y - u * 0.6), Vector2(x + u * 0.45, c.y), Vector2(x, c.y + u * 0.6)]), col, w * 1.3, true)
		"shield":
			var pts := PackedVector2Array([c + Vector2(-u * 0.7, -u * 0.75), c + Vector2(u * 0.7, -u * 0.75), c + Vector2(u * 0.65, u * 0.05), c + Vector2(0, u * 0.9), c + Vector2(-u * 0.65, u * 0.05)])
			_ci.draw_colored_polygon(pts, col)
			_ci.draw_line(c + Vector2(0, -u * 0.62), c + Vector2(0, u * 0.68), Color(0.35, 0.2, 0.1, 0.8), w, true)
			_ci.draw_line(c + Vector2(-u * 0.55, -u * 0.2), c + Vector2(u * 0.55, -u * 0.2), Color(0.35, 0.2, 0.1, 0.8), w, true)
		"star":
			var pts := PackedVector2Array()
			for i in 8:
				var rr := u * (1.0 if i % 2 == 0 else 0.3)
				pts.append(c + Vector2.from_angle(i * TAU / 8.0 - PI * 0.5) * rr)
			_ci.draw_colored_polygon(pts, col)
		"jump":
			_ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -u * 0.85), c + Vector2(u * 0.7, -u * 0.05), c + Vector2(-u * 0.7, -u * 0.05)]), col)
			_ci.draw_rect(Rect2(c + Vector2(-u * 0.22, -u * 0.1), Vector2(u * 0.44, u * 0.8)), col)
		"lock":
			_ci.draw_arc(c, u * 0.62, 0, TAU, 32, col, w, true)
			_ci.draw_circle(c, u * 0.16, col)
			for i in 4:
				var dd := Vector2.from_angle(i * PI * 0.5)
				_ci.draw_line(c + dd * u * 0.4, c + dd * u * 0.95, col, w, true)
		"potion":
			_ci.draw_circle(c + Vector2(0, u * 0.25), u * 0.6, Color(0.9, 0.2, 0.25))
			_ci.draw_arc(c + Vector2(0, u * 0.25), u * 0.6, 0, TAU, 24, col, w * 0.8, true)
			_ci.draw_rect(Rect2(c + Vector2(-u * 0.2, -u * 0.75), Vector2(u * 0.4, u * 0.5)), col)
			_ci.draw_circle(c + Vector2(-u * 0.2, u * 0.08), u * 0.14, Color(1, 1, 1, 0.6))
		"switch":
			_ci.draw_line(c + Vector2(-u * 0.7, -u * 0.3), c + Vector2(u * 0.6, -u * 0.3), col, w, true)
			_ci.draw_colored_polygon(PackedVector2Array([c + Vector2(u * 0.85, -u * 0.3), c + Vector2(u * 0.4, -u * 0.62), c + Vector2(u * 0.4, 0.02 * u)]), col)
			_ci.draw_line(c + Vector2(u * 0.7, u * 0.35), c + Vector2(-u * 0.6, u * 0.35), col, w, true)
			_ci.draw_colored_polygon(PackedVector2Array([c + Vector2(-u * 0.85, u * 0.35), c + Vector2(-u * 0.4, u * 0.03), c + Vector2(-u * 0.4, u * 0.67)]), col)
		"pause":
			_ci.draw_rect(Rect2(c + Vector2(-u * 0.5, -u * 0.6), Vector2(u * 0.32, u * 1.2)), col)
			_ci.draw_rect(Rect2(c + Vector2(u * 0.18, -u * 0.6), Vector2(u * 0.32, u * 1.2)), col)
		"pw_titan":
			_ci.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -u), c + Vector2(u * 0.2, -u * 0.72), c + Vector2(u * 0.2, u * 0.35), c + Vector2(-u * 0.2, u * 0.35), c + Vector2(-u * 0.2, -u * 0.72)]), col)
			_ci.draw_rect(Rect2(c + Vector2(-u * 0.55, u * 0.35), Vector2(u * 1.1, u * 0.16)), col)
			_ci.draw_rect(Rect2(c + Vector2(-u * 0.09, u * 0.51), Vector2(u * 0.18, u * 0.42)), col)
		"pw_lightning", "pw_none":
			var pts := PackedVector2Array([c + Vector2(u * 0.15, -u), c + Vector2(-u * 0.5, u * 0.1), c + Vector2(-u * 0.02, u * 0.1), c + Vector2(-u * 0.2, u), c + Vector2(u * 0.55, -u * 0.15), c + Vector2(u * 0.05, -u * 0.15)])
			_ci.draw_colored_polygon(pts, col if kind != "pw_none" else Color(col, 0.35))
		"pw_frost":
			for i in 3:
				var d := Vector2.from_angle(i * PI / 3.0)
				_ci.draw_line(c - d * u * 0.9, c + d * u * 0.9, col, w, true)
				for sgn in [-1.0, 1.0]:
					var tip: Vector2 = c + d * u * 0.55 * sgn
					_ci.draw_line(tip, tip + d.rotated(0.8 * sgn) * u * 0.3 * sgn, col, w * 0.8, true)
					_ci.draw_line(tip, tip + d.rotated(-0.8 * sgn) * u * 0.3 * sgn, col, w * 0.8, true)
		"pw_heal":
			_ci.draw_rect(Rect2(c + Vector2(-u * 0.25, -u * 0.8), Vector2(u * 0.5, u * 1.6)), col)
			_ci.draw_rect(Rect2(c + Vector2(-u * 0.8, -u * 0.25), Vector2(u * 1.6, u * 0.5)), col)
		"pw_meteor":
			_ci.draw_circle(c + Vector2(u * 0.25, u * 0.25), u * 0.45, col)
			for i in 3:
				var o := Vector2(-u * 0.2 + i * u * 0.12, -u * 0.2 - i * u * 0.12)
				_ci.draw_line(c + o, c + o + Vector2(-u * 0.6, -u * 0.6), Color(col, 0.7), w, true)
		"hand":
			_ci.draw_rect(Rect2(c + Vector2(-u * 0.5, -u * 0.05), Vector2(u * 1.0, u * 0.75)), col)
			for i in 4:
				var x := c.x - u * 0.38 + i * u * 0.25
				_ci.draw_line(Vector2(x, c.y), Vector2(x, c.y - u * (0.7 + 0.12 * (1 - abs(i - 1.5)))), col, u * 0.2, true)
			_ci.draw_line(c + Vector2(-u * 0.5, u * 0.15), c + Vector2(-u * 0.85, -u * 0.25), col, u * 0.2, true)
