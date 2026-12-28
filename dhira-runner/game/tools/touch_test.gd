extends SceneTree
## Plays with fake fingers: tap, second tap, swipe down, swipe right, pause, resume, lose, run again.
var g; var ok := 0; var bad := 0
func _initialize() -> void: change_scene_to_file("res://run.tscn"); go()
func secs(s: float) -> void: for i in int(s * 60): await process_frame
func finger(a: Vector2, b: Vector2) -> void:
	var e := InputEventScreenTouch.new(); e.index = 1; e.position = a; e.pressed = true; Input.parse_input_event(e); await process_frame
	if a != b: var d := InputEventScreenDrag.new(); d.index = 1; d.position = b; d.relative = b - a; Input.parse_input_event(d); await process_frame
	var u := InputEventScreenTouch.new(); u.index = 1; u.position = b; u.pressed = false; Input.parse_input_event(u); await process_frame
func check(n: String, v: bool) -> void:
	print("OK   " if v else "BAD  ", n)
	if v: ok += 1
	else: bad += 1
func go() -> void:
	await secs(0.5); g = current_scene; var m := Vector2(600, 400); check("title", g.mode == "title"); await finger(m, m); check("first tap starts", g.mode == "intro"); await secs(1.7); check("running", g.mode == "run" and g.ground)
	await finger(m, m); await secs(0.1); check("tap jumps", not g.ground and g.jumps == 1); await finger(m, m); await secs(0.1); check("second tap flips", g.jumps == 2 and g.hero.flip >= 0.0); await secs(1.0)
	await finger(m, m + Vector2(0, 90)); check("swipe down slides", g.slide > 0.0 and g.ground); await secs(0.8); await finger(m, m + Vector2(90, 0)); check("swipe right strikes", g.hero.strike >= 0.0)
	await finger(m, m + Vector2(0, -90)); await secs(0.1); check("swipe up jumps", not g.ground); g.rest(true); var x: float = g.x; await secs(0.3); check("pause holds", g.x == x and paused); g.rest(false); await secs(0.2); check("goes on", g.x > x)
	g._lose("bees"); await secs(5.0); check("pond, then the end screen", g.mode == "over" and g.hud.over.visible); g.again(); await secs(0.6); g = current_scene; check("run again skips the title", g.mode == "intro"); await secs(2.0); check("runs again", g.mode == "run" and g.x - g.start < 20.0); print("DONE ok ", ok, " bad ", bad); quit()
