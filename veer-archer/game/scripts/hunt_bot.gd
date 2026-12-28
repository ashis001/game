class_name HuntBot extends FightBot
## The test player for the jungle: godot res://level2.tscn -- play=<folder> [camps=2] [secs=100] [freed=3] [fpp] [lazy]
var camps := 2; var off := 0.0; var old := Vector3.ZERO; var idle := 0.0; var side := 1.0; var lost_ := 0; var under := 0
var map_t := 0.0
func finger(p: Vector2, how: int, by := Vector2.ZERO) -> void: # 1 down, 0 up, 2 drag: as a phone sends it
	if how == 2: var g := InputEventScreenDrag.new(); g.index = 0; g.position = p; g.relative = by; Input.parse_input_event(g); return
	var e := InputEventScreenTouch.new(); e.index = 0; e.position = p; e.pressed = how == 1; Input.parse_input_event(e)
static func make2(l, d: String) -> HuntBot: var a := HuntBot.new(); a.lv = l; a.dir = d; return a
func _ready() -> void:
	super(); tag = "j%d_" % Bag.wild.freed; for a in OS.get_cmdline_user_args():
		if a.begins_with("camps="): camps = int(a.trim_prefix("camps="))
		if a.begins_with("go="):
			var n := a.trim_prefix("go=").split_floats(","); aim = Vector2(n[2], n[3]); lv.dhira.global_position = Ridge.at(n[0], n[1]) + Vector3.UP * 0.3; lv.hunt.quiet = true; lv.hunt.state = "walk"
		if a.begins_with("secs="): limit = float(a.trim_prefix("secs="))
func finished() -> bool: return lv.hunt.freed_now >= camps and lv.hunt.state == "walk" and lv.hunt.walked > 14.0
var aim := Vector2.INF # go=x,z,x2,z2: starts at the first point and walks straight to the second, to look at one spot
func onward(_p: Vector3) -> Vector3:
	if aim != Vector2.INF: return Vector3(aim.x, 0, aim.y)
	var q: Vector2 = lv.hunt.ahead(4.0); return Vector3(q.x, 0, q.y)
func _physics_process(dt: float) -> void:
	super(dt); var d: Dhira = lv.dhira; var h: Hud = lv.hud; if d.global_position.y < Ridge.height(d.global_position.x, d.global_position.z) - 0.6: under += 1
	if lv.hunt.menu_open and not seen.has("closed"): # a finger drags the map, then taps the real Back button
		map_t += dt; if map_t > 0.8 and map_t < 1.8: finger(Vector2(640, 300), 2, Vector2(2.5, 2.0))
		if map_t > 2.6: seen["closed"] = true; var c: Vector2 = lv.hunt.menu_open.get_node("Back").get_global_rect().get_center(); finger(c, 1); finger.call_deferred(c, 0); get_tree().create_timer(0.3).timeout.connect(func(): print("MAP CLOSED ", lv.hunt.menu_open == null, ", paused ", get_tree().paused))
	if Engine.get_physics_frames() % 120 == 0 and "talk" in OS.get_cmdline_user_args(): print("GILU ", lv.gilu.visible, " ", lv.gilu.global_position.snapped(Vector3.ONE * 0.1), " from Dhira %.1f" % lv.gilu.global_position.distance_to(d.global_position), " ", lv.hunt.gilu_a.current_animation, " state ", lv.hunt.state, " film ", lv.hunt.cut)
	if lv.hunt.cut or get_tree().paused or (h.move.length() < 0.5 and not "talk" in OS.get_cmdline_user_args()): idle = 0.0; old = d.global_position; return
	idle += dt; if Engine.get_physics_frames() % 60 == 0 and "talk" in OS.get_cmdline_user_args(): print("BOT ", d.global_position.snapped(Vector3.ONE * 0.1), " move ", h.move, " yaw %.2f" % d.yaw, " to ", lv.hunt.ahead(4.0).snapped(Vector2.ONE * 0.1), " way ", lv.hunt.way, " line ", lv.hunt.line.size(), " vel ", d.velocity.snapped(Vector3.ONE * 0.1), " floor ", d.is_on_floor(), " paused ", get_tree().paused, " combo ", d.combo, " leap %.2f" % d.leap, " hit ", d.get_last_slide_collision().get_collider() if d.get_last_slide_collision() else null, " n ", d.get_last_slide_collision().get_normal() if d.get_last_slide_collision() else null, " t %.1f" % t)
	if idle > 0.6 and old.distance_to(d.global_position) < 0.4 and d.combo < 0:
		off = 0.55; side = -side; lost_ += 1; var w := d.get_last_slide_collision(); var o: Object = w.get_collider() if w else null
		print("STUCK at ", d.global_position.snapped(Vector3.ONE * 0.1), " state ", lv.hunt.state, " by ", o.get_parent().name if o else "-", " ", o.global_position.snapped(Vector3.ONE * 0.1) if o else "-", " ", w.get_collider_shape().shape if w and w.get_collider_shape() else "-", " at ", w.get_collider_shape().global_position.snapped(Vector3.ONE * 0.1) if w and w.get_collider_shape() else "-")
	if idle > 0.6: idle = 0.0; old = d.global_position
	if off > 0.0: off -= dt; h.move = Vector2(side, -0.35)
	if "atlas" in OS.get_cmdline_user_args() and lv.hunt.state == "walk" and not lv.hunt.cut and lv.hunt.walked > 12.0 and not seen.has("atlas"): tap("map"); snap("atlas", 0.6); print("ATLAS")
	if lv.hunt.state == "walk" and lv.hunt.walked > 20.0: snap("trail%d" % lv.hunt.freed_now)
	if seen.has("bye") and not seen.has("sum"): seen["sum"] = true; print("END paused %s cut %s film %s menu %s atlas %s down %s buttons %s frozen %s" % [get_tree().paused, lv.hunt.cut, lv.hunt.film.who, lv.hunt.menu, lv.hunt.menu_open, d.down, h.buttons_on, d.frozen]); print("JUNGLE camps %d stuck %d under ground %d frames, squares %d, places seen %d, at %s" % [lv.hunt.freed_now, lost_, under, lv.chunks.size(), Bag.wild.seen.size(), d.global_position.snapped(Vector3.ONE)])
