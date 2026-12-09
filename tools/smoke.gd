extends Node
## Automated campaign smoke test (RS_SMOKE=adventure). Plays each level's tasks
## (camps, relics, hunt, shrines), beats the boss, enters the portal, checks the
## results screen and loads the next level, until level RS_UNTIL (default 2).
var frame := 0
var game
var phase := "tasks"
var shots := OS.get_environment("RS_SHOTS")
var until_level := int(OS.get_environment("RS_UNTIL")) if OS.get_environment("RS_UNTIL") != "" else 2

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func shot(n: String) -> void:
	if shots == "": return
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/L%d_%s.png" % [shots, Terrain.level, n])

func steer(p, target: Vector3, stop := 1.6) -> float:
	var to = target - p.global_position
	to.y = 0
	var f = game.cam.forward_flat(); var r = game.cam.right_flat()
	Controls.move = Vector2(to.dot(r), -to.dot(f)).normalized() if to.length() > stop else Vector2.ZERO
	return to.length()

func tp(p, pos: Vector3) -> void:
	p.global_position = Terrain.ground(Vector2(pos.x, pos.z)) + Vector3(0, 0.4, 0)

func _process(_d):
	frame += 1
	if frame == 5: game = get_parent()
	if not game or game.mode != "adventure": return
	var p = game.player
	if frame == 90: shot("start")
	if frame % 300 == 0:
		print("L", Terrain.level, " ", Terrain.biome["name"], " tasks ", game.objectives.tasks, " frame ", frame, " phase ", phase, " quest '", game.hud.quest_title.text, "' | ", game.hud.quest_text.text.replace("\n", " | "), " coins ", Shop.coins, " gems ", Shop.gems, " paused ", get_tree().paused, " screen ", game.hud.screen != null, " alive ", game.enemies.filter(func(e): return e.alive).size(), " awake ", game.enemies.filter(func(e): return e.alive and e.process_mode != Node.PROCESS_MODE_DISABLED).size(), " fps ", Engine.get_frames_per_second(), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " prims ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	if frame == 7500 and OS.get_environment("RS_BREAKDOWN") != "":
		_breakdown()
	if Terrain.level > until_level and frame == 200:
		shot("arrival")
		print("REACHED LEVEL ", Terrain.level, " OK")
		get_tree().quit()
		return
	p.hp = p.max_hp
	var O = game.objectives
	match phase:
		"tasks":
			if O.all_done():
				phase = "guardian"; return
			# work the nearest unfinished task
			if frame % 200 == 20:
				var t = O.target(p.global_position)
				if t != null:
					tp(p, t + Vector3(2.0, 0, 2.0))
			for x in O.relics:
				if not x.get_meta("taken", false) and frame % 200 == 60:
					tp(p, x.global_position)
					break
			for s in O.shrines:
				if not s["lit"] and p.global_position.distance_to(s["pos"]) < 4.0:
					s["progress"] = max(s["progress"], 0.9)
			var best = null; var bd = 1e9
			for e in game.enemies:
				if e.alive and not e.is_boss:
					var d = e.global_position.distance_to(p.global_position)
					if d < bd: bd = d; best = e
			if best and bd < 14.0:
				steer(p, best.global_position, 1.8)
				if bd < 2.6 and frame % 12 == 0: Controls.press("attack")
				if frame % 97 == 0: Controls.press("heavy")
				if frame % 150 == 0: Controls.press("power")
			else:
				Controls.move = Vector2.ZERO
			if frame % 200 == 190:
				# finish off whatever is near so the test keeps moving
				for e in game.enemies.duplicate():
					if e.alive and not e.is_boss and e.global_position.distance_to(p.global_position) < 16.0:
						e.take_damage(99999, e.global_position, true, 0)
			if frame == 330: shot("task")
			if frame > 6000:
				print("STUCK on tasks: ", game.hud.quest_text.text)
				get_tree().quit()
		"guardian":
			var ar: Vector2 = Terrain.CLEARINGS["arena"][0]
			if not game.boss_fight and game.guardian.alive:
				tp(p, Vector3(ar.x, 0, ar.y + 11))
				phase = "fight"; frame = 7000
		"fight":
			if frame == 7240: shot("boss")
			if game.guardian.alive:
				var d = steer(p, game.guardian.global_position, 2.5)
				if d < 3.2 and frame % 10 == 0: Controls.press("attack")
				if frame % 150 == 0: Controls.press("power")
				if frame > 7600: game.guardian.take_damage(99999, game.guardian.global_position, true, 0)
			elif is_instance_valid(game.portal):
				phase = "portal"; frame = 8000
		"portal":
			if frame == 8060: shot("portal")
			if frame > 8080: steer(p, game.portal.global_position, 0.2)
			if game._level_done: phase = "results"; frame = 9000
		"results":
			if frame == 9120: shot("results")
			if frame == 9140:
				print("results L", Terrain.level, " stars ", game.level_stars(), " stats ", game.level_stats, " coins ", Shop.coins)
				game.next_level()


## Debug: which visible geometry near the camera costs draw calls (RS_BREAKDOWN=1).
func _breakdown() -> void:
	var cam3: Camera3D = get_viewport().get_camera_3d()
	var tally := {}
	for n in get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		var g := n as GeometryInstance3D
		if not g.is_visible_in_tree():
			continue
		var surf := 1
		if g is MeshInstance3D and g.mesh:
			surf = g.mesh.get_surface_count()
		elif g is MultiMeshInstance3D and g.multimesh and g.multimesh.mesh:
			surf = g.multimesh.mesh.get_surface_count()
		var aabb: AABB = g.global_transform * g.get_aabb()
		if not cam3.is_position_in_frustum(aabb.get_center()) and aabb.size.length() < 40.0:
			continue
		if g.visibility_range_end > 0.0 and aabb.get_center().distance_to(cam3.global_position) > g.visibility_range_end + aabb.size.length() * 0.5:
			continue
		var owner_n: Node = g
		var key := g.get_class()
		while owner_n and owner_n.get_parent() and owner_n.get_parent() != get_parent():
			owner_n = owner_n.get_parent()
		if owner_n:
			key = owner_n.get_class() + ":" + (owner_n.get_script().resource_path.get_file() if owner_n.get_script() else String(owner_n.name)) + " " + g.get_class()
		tally[key] = tally.get(key, 0) + surf
	var dc := func(): return Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	await get_tree().process_frame
	await get_tree().process_frame
	print("  DRAWS all ", dc.call())
	var hud: Node = game.hud.hud
	for c in hud.get_children():
		if c is CanvasItem or c is CanvasLayer:
			c.visible = false
			await get_tree().process_frame
			await get_tree().process_frame
			print("  DRAWS without ", c.name, " (", c.get_class(), " ", c.get_script().resource_path.get_file() if c.get_script() else "", " ", c.text if "text" in c else "", ") ", dc.call())
			c.visible = true
	game.post.visible = false
	await get_tree().process_frame
	await get_tree().process_frame
	print("  DRAWS without post ", dc.call())
	game.world.visible = false
	await get_tree().process_frame
	await get_tree().process_frame
	print("  DRAWS without world ", dc.call())
	game.world.visible = true
	var keys := tally.keys()
	keys.sort_custom(func(a, b): return tally[a] > tally[b])
	for k in keys.slice(0, 15):
		print("  BREAKDOWN ", tally[k], "  ", k)
