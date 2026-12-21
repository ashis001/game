extends Node2D

const OUTLINE := Color(0.14, 0.10, 0.08)
const DrawUtils = preload("res://scripts/draw_utils.gd")

enum Role { MINER, PUSHER, LASER }

@export var role: Role = Role.MINER
@export var body_color: Color = Color(0.92, 0.64, 0.24)
@export var hat_color: Color = Color(1.0, 0.82, 0.18)

var facing := 1.0
var walk_phase := 0.0
var is_moving := false
var is_mining := false
var cargo_amount := 0
var laser_target := Vector2.ZERO
var laser_flash := 0.0
var _recoil := 0.0
var _wheel_rot := 0.0


func _process(delta: float) -> void:
	if is_moving:
		walk_phase += delta * 12.0
		_wheel_rot += facing * delta * 10.0
	elif is_mining:
		walk_phase += delta * 18.0
	else:
		walk_phase += delta * 3.0
	if laser_flash > 0.0:
		laser_flash = maxf(laser_flash - delta * 6.0, 0.0)
	if _recoil > 0.0:
		_recoil = maxf(_recoil - delta * 8.0, 0.0)
	queue_redraw()


func fire_laser_at(local_target: Vector2) -> void:
	laser_target = local_target
	laser_flash = 1.0
	_recoil = 1.0
	facing = 1.0 if local_target.x >= 0.0 else -1.0


func _draw() -> void:
	var bob := absf(sin(walk_phase)) * (4.0 if is_moving else 1.2)
	var recoil_off := Vector2(-facing * _recoil * 5.0, 0.0)
	var base := Vector2(0, -bob) + recoil_off

	# Ground shadow
	draw_circle(Vector2(0, 2), 14.0, Color(0, 0, 0, 0.28))

	# Spinning dorsal brass wind-up key
	var key_x := base.x - facing * 13.0
	var key_y := base.y - 14.0
	var key_r := 3.0 + absf(sin(walk_phase * 0.5)) * 3.5
	draw_line(Vector2(base.x - facing * 10.0, key_y), Vector2(key_x - facing * 4.0, key_y), OUTLINE, 2.5)
	draw_circle(Vector2(key_x - facing * 5.0, key_y), key_r, Color(0.95, 0.78, 0.25))
	draw_arc(Vector2(key_x - facing * 5.0, key_y), key_r, 0, TAU, 10, OUTLINE, 2.0)

	# Leg struts + Feet
	var foot_off := sin(walk_phase) * 4.5 if is_moving else 0.0
	draw_line(base + Vector2(-5, -4), Vector2(-6 + foot_off, -2), OUTLINE, 3.5)
	draw_line(base + Vector2(5, -4), Vector2(6 - foot_off, -2), OUTLINE, 3.5)
	draw_circle(Vector2(-6 + foot_off, 0), 5.0, Color(0.28, 0.30, 0.36))
	draw_arc(Vector2(-6 + foot_off, 0), 5.0, 0, TAU, 10, OUTLINE, 2.0)
	draw_circle(Vector2(6 - foot_off, 0), 5.0, Color(0.28, 0.30, 0.36))
	draw_arc(Vector2(6 - foot_off, 0), 5.0, 0, TAU, 10, OUTLINE, 2.0)

	# Rounded Capsule Brass Torso + Specular Highlight + Rivets
	var body_rect := Rect2(base.x - 13, base.y - 26, 26, 24)
	DrawUtils.draw_capsule(self, body_rect, body_color, OUTLINE, 2.5)
	draw_circle(base + Vector2(-5, -20), 4.0, body_color.lightened(0.32))

	# Rounded Visor + Glowing Cyan Eyes (squint on laser fire!)
	var visor := Rect2(base.x - 10, base.y - 22, 20, 10)
	DrawUtils.draw_capsule(self, visor, Color(0.08, 0.12, 0.20), OUTLINE, 1.8)
	var eye_shift := facing * 2.5
	var eye_r := 2.2 if laser_flash > 0.3 else 2.9
	draw_circle(Vector2(base.x - 4 + eye_shift, base.y - 17), eye_r, Color(0.32, 0.96, 1.0))
	draw_circle(Vector2(base.x + 4 + eye_shift, base.y - 17), eye_r, Color(0.32, 0.96, 1.0))

	# Dome Hard-Hat + Specular Highlight + Additive Headlamp Cone
	var hat_pts := PackedVector2Array()
	for i in 13:
		var a := PI + float(i) * PI / 12.0
		hat_pts.append(base + Vector2(cos(a) * 14.0, -23.0 + sin(a) * 11.0))
	draw_colored_polygon(hat_pts, hat_color)
	draw_arc(base + Vector2(-3, -27), 7.0, PI * 1.1, PI * 1.6, 8, Color(1.0, 1.0, 1.0, 0.55), 2.5)
	draw_polyline(hat_pts + PackedVector2Array([hat_pts[0]]), OUTLINE, 2.5)
	draw_line(base + Vector2(-16, -23), base + Vector2(16, -23), OUTLINE, 3.0)
	var lamp := base + Vector2(facing * 9, -27)
	draw_circle(lamp, 4.0, Color(1.0, 0.96, 0.6))
	draw_colored_polygon(
		PackedVector2Array([lamp, lamp + Vector2(facing * 36, -12), lamp + Vector2(facing * 36, 12)]),
		Color(1.0, 0.96, 0.65, 0.14)
	)

	# Articulated Arm + Role Prop
	var shoulder := base + Vector2(facing * 8, -13)
	if role == Role.MINER:
		# Elevator operator holding brass wrench
		var hand := base + Vector2(facing * 15, -10)
		draw_line(shoulder, hand, body_color.darkened(0.2), 4.0)
		draw_line(hand, hand + Vector2(facing * 4, -10), Color(0.75, 0.80, 0.86), 3.0)
		draw_circle(hand + Vector2(facing * 4, -11), 3.5, Color(0.75, 0.80, 0.86))
	elif role == Role.PUSHER:
		var cart_x := base.x + facing * 16.0
		var cart := Rect2(cart_x - 16, base.y - 18, 32, 15)
		# Arm gripping handle
		draw_line(shoulder, Vector2(cart_x - facing * 14, base.y - 14), body_color.darkened(0.2), 4.5)
		draw_circle(shoulder, 3.5, Color(0.75, 0.78, 0.84))
		# Cart body + rotating spoked wheels
		DrawUtils.draw_capsule(self, cart, Color(0.54, 0.62, 0.70), OUTLINE, 2.2)
		for wx in [cart.position.x + 7, cart.position.x + 25]:
			var wc := Vector2(wx, base.y - 2)
			draw_circle(wc, 5.0, Color(0.26, 0.28, 0.34))
			draw_arc(wc, 5.0, 0, TAU, 10, OUTLINE, 2.0)
			draw_line(wc, wc + Vector2(cos(_wheel_rot), sin(_wheel_rot)) * 4.0, Color(0.85, 0.88, 0.94), 1.5)
		# Gold nuggets ONLY when carrying cargo!
		if cargo_amount > 0:
			draw_circle(cart.position + Vector2(10, -1), 5.5, Color(1.0, 0.84, 0.2))
			draw_circle(cart.position + Vector2(20, -3), 6.5, Color(1.0, 0.90, 0.35))
			draw_arc(cart.position + Vector2(20, -3), 6.5, 0, TAU, 10, OUTLINE, 1.8)
		# Mining pick swing flash when actively mining
		if is_mining:
			var swing := sin(walk_phase) * 0.6
			var tip := shoulder + Vector2(facing * 16 * cos(swing), -10 + 14 * sin(swing))
			draw_line(shoulder, tip, Color(0.7, 0.45, 0.22), 3.0)
			draw_circle(tip, 3.5, Color(0.82, 0.88, 0.95))
	elif role == Role.LASER:
		var gun_pos := base + Vector2(facing * 13, -12)
		draw_line(shoulder, gun_pos, body_color.darkened(0.2), 4.5)
		DrawUtils.draw_capsule(self, Rect2(gun_pos.x - 6, gun_pos.y - 5, 16, 10), Color(0.32, 0.40, 0.52), OUTLINE, 2.0)
		draw_circle(gun_pos + Vector2(facing * 9, 0), 4.0, Color(0.35, 0.96, 1.0))
		if laser_flash > 0.0:
			var muzzle := gun_pos + Vector2(facing * 10, 0)
			var tgt := laser_target - recoil_off
			draw_line(muzzle, tgt, Color(0.22, 0.94, 1.0, laser_flash * 0.95), 9.0 * laser_flash)
			draw_line(muzzle, tgt, Color(1.0, 1.0, 1.0, laser_flash), 3.2 * laser_flash)
			draw_circle(tgt, 18.0 * laser_flash, Color(0.45, 0.98, 1.0, laser_flash * 0.65))
