extends Node2D

const OUTLINE := Color(0.14, 0.10, 0.08)
const BotScript = preload("res://scripts/clockwork_bot.gd")
const UITheme = preload("res://scripts/ui_theme.gd")
const DrawUtils = preload("res://scripts/draw_utils.gd")

signal laser_fired(cavern_idx: int, amount: int, world_pos: Vector2, is_crit: bool)
signal upgrade_requested(cavern_idx: int)
signal unlock_requested(cavern_idx: int)
signal manager_requested(cavern_idx: int)

enum ThemeKind { TIMBER, AMBER, CRYSTAL, MAGMA }
enum BotState { WALK_RIGHT, MINING, WALK_LEFT, DUMPING }

var index := 0
var theme_kind: ThemeKind = ThemeKind.TIMBER
var cavern_name := "Timber Mine"
var unlocked := false
var level := 1
var has_manager := false
var unlock_cost := 0
var stored_ore := 0

var vein_pos := Vector2(398, 108)
var vein_flash := 0.0
var vein_shake := 0.0
var vein_cracks := 0

var _pusher: Node2D
var _laser_bot: Node2D
var _bot_state: BotState = BotState.WALK_RIGHT
var _bot_timer := 0.0
var _auto_laser_timer := 0.0

var _action_btn: Button
var _mgr_btn: Button
var _ore_lbl: Label
var _sparks: CPUParticles2D
var _time := 0.0
var _last_affordable := false
var _overdrive_mult := 1.0
var _crit_bonus := 0.0


func setup(p_idx: int, p_theme: ThemeKind, p_name: String, p_unlocked: bool, p_cost: int) -> void:
	index = p_idx
	theme_kind = p_theme
	cavern_name = p_name
	unlocked = p_unlocked
	unlock_cost = p_cost

	_build_particles()
	_build_ui_controls()
	if unlocked:
		_spawn_bots()
	_refresh_button()


func unlock_cavern() -> void:
	if unlocked:
		return
	unlocked = true
	_spawn_bots()
	_sparks.position = Vector2(280, 74)
	_sparks.amount = 28
	_sparks.restart()
	_sparks.emitting = true
	_refresh_button()
	queue_redraw()


func upgrade_cavern() -> void:
	level += 1
	_refresh_button()
	_action_btn.pivot_offset = _action_btn.size / 2.0
	var tw := create_tween()
	tw.tween_property(_action_btn, "scale", Vector2(1.12, 1.12), 0.1)
	tw.tween_property(_action_btn, "scale", Vector2.ONE, 0.15)
	queue_redraw()


func hire_manager() -> void:
	if has_manager:
		return
	has_manager = true
	if is_instance_valid(_laser_bot):
		_laser_bot.hat_color = Color(0.32, 0.92, 1.0)
	_refresh_button()
	queue_redraw()


func set_overdrive(mult: float, p_crit_bonus: float = 0.0) -> void:
	_overdrive_mult = mult
	_crit_bonus = p_crit_bonus


func get_upgrade_cost() -> int:
	var base := 25.0 * pow(2.6, float(index))
	return int(round(base * pow(1.45, float(level - 1))))


func get_manager_cost() -> int:
	return int(round(90.0 * pow(2.8, float(index))))


func get_mine_power() -> int:
	var base := 8.0 * pow(2.4, float(index))
	return int(round(base * pow(1.28, float(level - 1))))


func get_next_mine_power() -> int:
	var base := 8.0 * pow(2.4, float(index))
	return int(round(base * pow(1.28, float(level))))


func refresh_affordability(coins: int) -> void:
	if not is_instance_valid(_action_btn):
		return
	var cost := get_upgrade_cost() if unlocked else unlock_cost
	var can_buy := coins >= cost
	_action_btn.disabled = not can_buy
	if can_buy and not _last_affordable:
		_action_btn.pivot_offset = _action_btn.size / 2.0
		var tw := create_tween()
		tw.tween_property(_action_btn, "scale", Vector2(1.08, 1.08), 0.12)
		tw.tween_property(_action_btn, "scale", Vector2.ONE, 0.14)
	_last_affordable = can_buy

	if is_instance_valid(_mgr_btn):
		_mgr_btn.visible = unlocked and not has_manager
		_mgr_btn.disabled = coins < get_manager_cost()


func fire_active_laser(local_click: Vector2, crit_bonus: float = 0.0) -> void:
	if not unlocked:
		return
	var target := vein_pos + Vector2(randf_range(-10, 10), randf_range(-12, 10))
	if local_click.x > 260.0:
		target.x = clampf(local_click.x, vein_pos.x - 18.0, vein_pos.x + 14.0)
	if is_instance_valid(_laser_bot):
		_laser_bot.fire_laser_at(target - _laser_bot.position)

	vein_flash = 1.0
	vein_shake = 1.0
	vein_cracks = (vein_cracks + 1) % 4

	_sparks.position = target
	_sparks.amount = 16
	_sparks.restart()
	_sparks.emitting = true

	var is_crit := randf() < (0.20 + crit_bonus)
	var amt := get_mine_power() * (2 if is_crit else 1)
	stored_ore += amt
	laser_fired.emit(index, amt, global_position + target, is_crit)


func _process(delta: float) -> void:
	_time += delta
	if vein_flash > 0.0:
		vein_flash = maxf(vein_flash - delta * 6.5, 0.0)
	if vein_shake > 0.0:
		vein_shake = maxf(vein_shake - delta * 7.5, 0.0)

	if not unlocked:
		return

	var spd_mult := (1.25 if has_manager else 1.0) * _overdrive_mult
	var spd := (56.0 + float(level - 1) * 7.0) * spd_mult

	if has_manager or _overdrive_mult > 1.0:
		_auto_laser_timer += delta * _overdrive_mult
		if _auto_laser_timer >= 1.65:
			_auto_laser_timer = 0.0
			fire_active_laser(vein_pos, _crit_bonus)

	if is_instance_valid(_pusher):
		match _bot_state:
			BotState.WALK_RIGHT:
				_pusher.is_moving = true
				_pusher.is_mining = false
				_pusher.facing = 1.0
				_pusher.position.x = move_toward(_pusher.position.x, 366.0, spd * delta)
				if absf(_pusher.position.x - 366.0) < 1.0:
					_bot_state = BotState.MINING
					_bot_timer = 0.45 / spd_mult
			BotState.MINING:
				_pusher.is_moving = false
				_pusher.is_mining = true
				_bot_timer -= delta
				if _bot_timer <= 0.0:
					_pusher.cargo_amount = maxi(4, get_mine_power())
					vein_shake = 0.45
					AudioManager.play_clink()
					_bot_state = BotState.WALK_LEFT
			BotState.WALK_LEFT:
				_pusher.is_moving = true
				_pusher.is_mining = false
				_pusher.facing = -1.0
				_pusher.position.x = move_toward(_pusher.position.x, 146.0, spd * delta)
				if absf(_pusher.position.x - 146.0) < 1.0:
					_bot_state = BotState.DUMPING
					_bot_timer = 0.25 / spd_mult
			BotState.DUMPING:
				_pusher.is_moving = false
				_pusher.is_mining = false
				_bot_timer -= delta
				if _bot_timer <= 0.0:
					stored_ore += _pusher.cargo_amount
					_pusher.cargo_amount = 0
					AudioManager.play_clink()
					_bot_state = BotState.WALK_RIGHT

	if is_instance_valid(_ore_lbl):
		_ore_lbl.text = "%d" % stored_ore
	queue_redraw()


func _build_particles() -> void:
	_sparks = CPUParticles2D.new()
	_sparks.emitting = false
	_sparks.one_shot = true
	_sparks.explosiveness = 0.92
	_sparks.amount = 16
	_sparks.lifetime = 0.42
	_sparks.direction = Vector2(-0.5, -1)
	_sparks.spread = 115.0
	_sparks.initial_velocity_min = 65.0
	_sparks.initial_velocity_max = 165.0
	_sparks.gravity = Vector2(0, 340.0)
	_sparks.scale_amount_min = 3.0
	_sparks.scale_amount_max = 6.5
	_sparks.color = Color(0.45, 0.95, 1.0)
	add_child(_sparks)


func _build_ui_controls() -> void:
	_ore_lbl = UITheme.make_label("0", 14, Color(1.0, 0.90, 0.28))
	_ore_lbl.position = Vector2(112, 92)
	add_child(_ore_lbl)

	_action_btn = Button.new()
	_action_btn.add_theme_font_size_override("font_size", 12)
	_action_btn.pressed.connect(_on_action_pressed)
	add_child(_action_btn)

	_mgr_btn = Button.new()
	_mgr_btn.position = Vector2(442, 14)
	_mgr_btn.custom_minimum_size = Vector2(88, 38)
	_mgr_btn.add_theme_font_size_override("font_size", 10)
	_mgr_btn.text = "MGR %d$\nAuto+25%%" % get_manager_cost()
	UITheme.style_arcade_button(_mgr_btn, Color(0.62, 0.36, 0.88), 10)
	_mgr_btn.pressed.connect(func(): manager_requested.emit(index))
	add_child(_mgr_btn)


func _refresh_button() -> void:
	if not is_instance_valid(_action_btn):
		return
	if unlocked:
		var gain := get_next_mine_power() - get_mine_power()
		_action_btn.position = Vector2(438, 60)
		_action_btn.custom_minimum_size = Vector2(92, 62)
		_action_btn.text = "Lv.%d  %d$\n+%d/hit" % [level, get_upgrade_cost(), gain]
		UITheme.style_arcade_button(_action_btn, Color(0.18, 0.62, 0.96), 12)
		_ore_lbl.visible = true
		if is_instance_valid(_mgr_btn):
			_mgr_btn.visible = not has_manager
	else:
		_action_btn.position = Vector2(196, 46)
		_action_btn.custom_minimum_size = Vector2(210, 58)
		_action_btn.text = "%s\nOPEN %d$ (+%d/hit)" % [cavern_name, unlock_cost, get_mine_power()]
		UITheme.style_arcade_button(_action_btn, Color(0.20, 0.78, 0.42), 14)
		_ore_lbl.visible = false
		if is_instance_valid(_mgr_btn):
			_mgr_btn.visible = false


func _on_action_pressed() -> void:
	if unlocked:
		upgrade_requested.emit(index)
	else:
		unlock_requested.emit(index)


func _spawn_bots() -> void:
	_pusher = BotScript.new()
	_pusher.role = BotScript.Role.PUSHER
	_pusher.position = Vector2(200, 128)
	add_child(_pusher)

	_laser_bot = BotScript.new()
	_laser_bot.role = BotScript.Role.LASER
	_laser_bot.body_color = Color(0.32, 0.74, 0.96)
	_laser_bot.position = Vector2(276, 128)
	_laser_bot.facing = 1.0
	add_child(_laser_bot)


func _draw() -> void:
	var x0 := 98.0
	var w := 442.0
	var h := 148.0

	var bg_col := Color(0.55, 0.36, 0.20)
	var rock_col := Color(0.42, 0.26, 0.14)
	var ore_col := Color(1.0, 0.84, 0.20)
	match theme_kind:
		ThemeKind.AMBER:
			bg_col = Color(0.62, 0.38, 0.16)
			rock_col = Color(0.46, 0.25, 0.10)
			ore_col = Color(1.0, 0.74, 0.16)
		ThemeKind.CRYSTAL:
			bg_col = Color(0.24, 0.18, 0.38)
			rock_col = Color(0.16, 0.12, 0.28)
			ore_col = Color(0.32, 0.92, 1.0)
		ThemeKind.MAGMA:
			bg_col = Color(0.38, 0.14, 0.16)
			rock_col = Color(0.24, 0.08, 0.10)
			ore_col = Color(1.0, 0.32, 0.28)

	draw_rect(Rect2(x0, 0, w, h), bg_col)
	draw_line(Vector2(x0, h), Vector2(540, h), OUTLINE, 3.0)

	if not unlocked:
		DrawUtils.draw_capsule(self, Rect2(x0 + 8, 8, w - 16, h - 16), rock_col, OUTLINE, 2.5)
		for i in 10:
			var rx := x0 + 28.0 + float((i * 41) % 380)
			var ry := 24.0 + float((i * 53) % 96)
			draw_circle(Vector2(rx, ry), 4.0, ore_col * Color(1, 1, 1, 0.55))
		draw_line(Vector2(x0 + 20, 30), Vector2(520, h - 30), Color(0.52, 0.34, 0.18, 0.72), 8.0)
		draw_line(Vector2(x0 + 20, h - 30), Vector2(520, 30), Color(0.52, 0.34, 0.18, 0.72), 8.0)
		# Padlock emblem on locked barricade
		DrawUtils.draw_capsule(self, Rect2(160, 56, 26, 22), Color(0.95, 0.78, 0.22), OUTLINE, 2.2)
		draw_arc(Vector2(173, 56), 8.0, PI, TAU, 10, Color(0.75, 0.80, 0.86), 3.5)
		return

	# Rounded Cavern Interior
	DrawUtils.draw_capsule(self, Rect2(x0 + 8, 10, w - 20, h - 18), rock_col.darkened(0.28), OUTLINE, 2.5)

	# Hanging stalactites & swaying warm lantern
	for sx in [195.0, 255.0, 340.0]:
		draw_colored_polygon(PackedVector2Array([Vector2(sx - 6, 12), Vector2(sx + 6, 12), Vector2(sx, 28)]), rock_col.lightened(0.1))
	var lan_pos := Vector2(235 + sin(_time * 2.0 + float(index)) * 2.5, 32)
	draw_line(Vector2(235, 12), lan_pos, OUTLINE, 2.0)
	draw_circle(lan_pos, 26.0, Color(1.0, 0.85, 0.40, 0.16))
	draw_circle(lan_pos, 6.0, Color(1.0, 0.90, 0.50))

	# Floor Railway Sleepers + Rail Line
	draw_rect(Rect2(x0 + 10, h - 20, w - 24, 10), Color(0.24, 0.20, 0.18))
	for sl in range(int(x0 + 18), 515, 22):
		draw_rect(Rect2(sl, h - 20, 8, 8), Color(0.45, 0.28, 0.16))
	draw_line(Vector2(x0 + 10, h - 20), Vector2(526, h - 20), Color(0.78, 0.82, 0.88), 2.5)

	# Left Ore Bin (pile scales with stored_ore!)
	var bin_rect := Rect2(104, 114, 34, 22)
	DrawUtils.draw_capsule(self, bin_rect, Color(0.48, 0.30, 0.18), OUTLINE, 2.2)
	if stored_ore > 0:
		var fill_n := clampi(1 + stored_ore / 15, 1, 5)
		for b in fill_n:
			draw_circle(Vector2(112 + float(b * 4), 113 - float(b % 2) * 3), 4.5, ore_col)

	# Theme-Specific Detailing
	if theme_kind == ThemeKind.TIMBER:
		var wood := Color(0.56, 0.34, 0.18)
		for bx in [165.0, 315.0]:
			draw_rect(Rect2(bx, 12, 12, h - 32), wood)
			draw_rect(Rect2(bx, 12, 12, h - 32), OUTLINE, false, 2.0)
			draw_line(Vector2(bx + 12, 34), Vector2(bx + 28, 16), wood, 5.0)
	elif theme_kind == ThemeKind.AMBER:
		DrawUtils.draw_faceted_crystal(self, Vector2(180, h - 20), ore_col, 26.0, 10.0, OUTLINE)
		_draw_fossil_egg(Vector2(305, h - 42))
	elif theme_kind == ThemeKind.CRYSTAL:
		_draw_mushroom(Vector2(175, h - 20), Color(0.68, 0.38, 1.0))
		DrawUtils.draw_faceted_crystal(self, Vector2(212, h - 20), ore_col, 24.0, 9.0, OUTLINE)
	elif theme_kind == ThemeKind.MAGMA:
		# Glowing magma pool with bubbling embers
		DrawUtils.draw_capsule(self, Rect2(150, h - 16, 220, 9), Color(1.0, 0.42, 0.12), OUTLINE, 2.0)
		draw_circle(Vector2(200 + sin(_time * 3.0) * 8.0, h - 15), 4.0, Color(1.0, 0.88, 0.3))
		draw_circle(Vector2(290 + cos(_time * 2.5) * 10.0, h - 16), 3.5, Color(1.0, 0.88, 0.3))
		DrawUtils.draw_faceted_crystal(self, Vector2(175, h - 20), ore_col, 28.0, 10.0, OUTLINE)

	# Physical Tappable Ore Vein on the right! (Shakes, flashes, cracks!)
	var v_off := Vector2(sin(_time * 65.0) * vein_shake * 4.0, cos(_time * 55.0) * vein_shake * 3.0)
	var vp := vein_pos + v_off
	var v_col := Color.WHITE if vein_flash > 0.35 else ore_col
	DrawUtils.draw_faceted_crystal(self, vp + Vector2(-12, 20), v_col.darkened(0.15), 32.0, 12.0, OUTLINE)
	DrawUtils.draw_faceted_crystal(self, vp + Vector2(6, 20), v_col, 42.0, 15.0, OUTLINE)
	DrawUtils.draw_faceted_crystal(self, vp + Vector2(20, 20), v_col.lightened(0.15), 26.0, 10.0, OUTLINE)
	for c in vein_cracks:
		var ang := float(c) * 1.1 - 0.8
		draw_line(vp, vp + Vector2(cos(ang), sin(ang)) * 16.0, OUTLINE, 2.2)


func _draw_mushroom(base: Vector2, cap_col: Color) -> void:
	var stem := Rect2(base.x - 4, base.y - 22, 8, 22)
	draw_rect(stem, Color(0.82, 0.86, 0.94))
	draw_rect(stem, OUTLINE, false, 2.0)
	draw_arc(base + Vector2(0, -22), 14.0, PI, TAU, 16, cap_col, 12.0)
	draw_arc(base + Vector2(0, -22), 19.0, PI, TAU, 16, OUTLINE, 2.0)
	draw_circle(base + Vector2(-5, -27), 3.0, Color(0.95, 0.98, 1.0))
	draw_circle(base + Vector2(5, -25), 2.5, Color(0.95, 0.98, 1.0))


func _draw_fossil_egg(center: Vector2) -> void:
	var pts := PackedVector2Array()
	for i in 16:
		var a := float(i) * TAU / 16.0
		pts.append(center + Vector2(cos(a) * 16.0, sin(a) * 21.0))
	draw_colored_polygon(pts, Color(0.92, 0.86, 0.72))
	draw_polyline(pts + PackedVector2Array([pts[0]]), OUTLINE, 2.2)
	draw_line(center + Vector2(-8, -4), center + Vector2(2, 2), Color(0.45, 0.34, 0.24), 2.0)
	draw_line(center + Vector2(2, 2), center + Vector2(9, -3), Color(0.45, 0.34, 0.24), 2.0)
