extends Node2D

const OUTLINE := Color(0.14, 0.10, 0.08)
const BotScript = preload("res://scripts/clockwork_bot.gd")
const DrawUtils = preload("res://scripts/draw_utils.gd")

signal ore_delivered(amount: int)

enum State { IDLE_TOP, MOVING_TO_FLOOR, LOADING_FLOOR, RETURNING_TOP, UNLOADING_TOP }

var level := 1
var capacity := 60
var speed := 135.0
var cab_y := 335.0
var carried_ore := 0
var shaft_bottom := 520.0

var _state: State = State.IDLE_TOP
var _stop_queue: Array = []
var _current_floor_idx := -1
var _wait_timer := 0.0
var _cab_vel := 0.0

var _bot: Node2D
var _pulley_angle := 0.0
var _caverns: Array = []


func _ready() -> void:
	_bot = BotScript.new()
	_bot.role = BotScript.Role.MINER
	_bot.scale = Vector2(0.75, 0.75)
	_bot.position = Vector2(58, cab_y + 24)
	add_child(_bot)


func set_caverns(caverns: Array) -> void:
	_caverns = caverns


func get_upgrade_cost() -> int:
	return int(round(35.0 * pow(1.55, float(level - 1))))


func get_next_capacity() -> int:
	return int(round(60.0 * pow(1.38, float(level))))


func upgrade() -> void:
	level += 1
	capacity = int(round(60.0 * pow(1.38, float(level - 1))))
	speed = 135.0 + float(level - 1) * 26.0


func _process(delta: float) -> void:
	var deepest := 490.0
	for c in _caverns:
		if c.unlocked:
			deepest = maxf(deepest, c.position.y + 148.0)
	shaft_bottom = deepest + 16.0

	_cab_vel = 0.0
	match _state:
		State.IDLE_TOP:
			_stop_queue.clear()
			for i in _caverns.size():
				if _caverns[i].unlocked and _caverns[i].stored_ore > 0:
					_stop_queue.append(i)
			if not _stop_queue.is_empty():
				_current_floor_idx = _stop_queue.pop_front()
				_state = State.MOVING_TO_FLOOR
		State.MOVING_TO_FLOOR:
			var target_y: float = _caverns[_current_floor_idx].position.y + 78.0
			var prev_y := cab_y
			cab_y = move_toward(cab_y, target_y, speed * delta)
			_cab_vel = (cab_y - prev_y) / maxf(delta, 0.001)
			if absf(cab_y - target_y) < 1.5:
				AudioManager.play_lift_stop()
				_state = State.LOADING_FLOOR
				_wait_timer = 0.30
		State.LOADING_FLOOR:
			_wait_timer -= delta
			if _wait_timer <= 0.0:
				var c = _caverns[_current_floor_idx]
				var take: int = mini(c.stored_ore, capacity - carried_ore)
				if take > 0:
					c.stored_ore -= take
					carried_ore += take
					AudioManager.play_clink()
				if carried_ore < capacity and not _stop_queue.is_empty():
					_current_floor_idx = _stop_queue.pop_front()
					_state = State.MOVING_TO_FLOOR
				else:
					_state = State.RETURNING_TOP
		State.RETURNING_TOP:
			var prev_y := cab_y
			cab_y = move_toward(cab_y, 335.0, speed * delta)
			_cab_vel = (cab_y - prev_y) / maxf(delta, 0.001)
			if absf(cab_y - 335.0) < 1.5:
				_state = State.UNLOADING_TOP
				_wait_timer = 0.22
		State.UNLOADING_TOP:
			_wait_timer -= delta
			if _wait_timer <= 0.0:
				if carried_ore > 0:
					ore_delivered.emit(carried_ore)
					carried_ore = 0
				_state = State.IDLE_TOP

	_pulley_angle += _cab_vel * 0.025 * delta
	if is_instance_valid(_bot):
		_bot.position = Vector2(58, cab_y + 24)
	queue_redraw()


func _draw() -> void:
	# Above-ground steel Headframe Tower with dark ink outlines
	draw_line(Vector2(26, 322), Vector2(44, 270), OUTLINE, 9.0)
	draw_line(Vector2(26, 322), Vector2(44, 270), Color(0.36, 0.42, 0.52), 5.0)
	draw_line(Vector2(90, 322), Vector2(72, 270), OUTLINE, 9.0)
	draw_line(Vector2(90, 322), Vector2(72, 270), Color(0.36, 0.42, 0.52), 5.0)
	draw_line(Vector2(40, 274), Vector2(76, 274), OUTLINE, 9.0)
	draw_line(Vector2(40, 274), Vector2(76, 274), Color(0.48, 0.56, 0.66), 5.0)

	# Vertical Steel Shaft + Cross Truss
	var top_y := 320.0
	var h := maxf(180.0, shaft_bottom - top_y)
	draw_rect(Rect2(20, top_y, 76, h), Color(0.16, 0.20, 0.26))
	draw_rect(Rect2(20, top_y, 76, h), OUTLINE, false, 3.0)
	for ty in range(int(top_y + 20), int(top_y + h - 20), 48):
		draw_line(Vector2(26, ty), Vector2(90, ty + 36), Color(0.24, 0.28, 0.36), 2.5)
		draw_line(Vector2(90, ty), Vector2(26, ty + 36), Color(0.24, 0.28, 0.36), 2.5)

	draw_rect(Rect2(24, top_y, 10, h), Color(0.32, 0.38, 0.46))
	draw_rect(Rect2(24, top_y, 10, h), OUTLINE, false, 2.0)
	draw_rect(Rect2(82, top_y, 10, h), Color(0.32, 0.38, 0.46))
	draw_rect(Rect2(82, top_y, 10, h), OUTLINE, false, 2.0)
	for ry in range(int(top_y + 18), int(top_y + h - 14), 36):
		draw_circle(Vector2(29, ry), 2.2, Color(0.75, 0.80, 0.88))
		draw_circle(Vector2(87, ry), 2.2, Color(0.75, 0.80, 0.88))

	# Glowing Cyan Cables
	draw_line(Vector2(44, 282), Vector2(44, cab_y - 26), Color(0.35, 0.92, 1.0), 3.0)
	draw_line(Vector2(72, 282), Vector2(72, cab_y - 26), Color(0.35, 0.92, 1.0), 3.0)

	# Velocity-Synced Pulley Wheel
	var pul := Vector2(58, 280)
	DrawUtils.draw_toothed_gear(self, pul, 16.0, 8, _pulley_angle, Color(0.88, 0.68, 0.26), OUTLINE)

	# Elevator Cab Frame + Roof Hazard Trim
	var cab := Rect2(32, cab_y - 26, 52, 56)
	DrawUtils.draw_capsule(self, cab, Color(0.45, 0.55, 0.66), OUTLINE, 2.5)
	draw_rect(Rect2(37, cab_y - 20, 42, 44), Color(0.12, 0.16, 0.24))
	draw_rect(Rect2(36, cab_y - 25, 44, 5), Color(0.96, 0.78, 0.18))

	# Capacity-Scaled Ore Hopper on Cab Roof
	if carried_ore > 0:
		var ratio := clampf(float(carried_ore) / float(maxi(capacity, 1)), 0.15, 1.0)
		var count := clampi(int(ceil(ratio * 5.0)), 1, 5)
		for i in count:
			var ox := 42.0 + float(i) * 8.0
			var oy := cab_y - 28.0 - float(i % 2) * 3.0
			DrawUtils.draw_coin_token(self, Vector2(ox, oy), 5.0, OUTLINE)
