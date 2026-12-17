extends Node
## Automated campaign smoke test (RS_SMOKE=adventure). Plays each level's tasks
## (camps, relics, hunt, shrines), beats the boss, enters the portal, checks the
## results screen and loads the next level, until level RS_UNTIL (default 2).
var frame := 0
var game
var phase := "tasks"
var titan_at := 0
var _n_thunder := 0
var _n_portal := 0
var _portal_at := -1
var _seen_portals := 0
var _fin_at := -1
var _n_fin := 0
var _fin_tag := ""
var _n_fight := 0
var _last_action := 0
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
	if OS.get_environment("RS_ROSTER") != "":
		_roster(p)
		return
	if OS.get_environment("RS_TREASURE") != "":
		_treasure(p)
		return
	if OS.get_environment("RS_PROF") != "":
		_prof(p)
		return
	if OS.get_environment("RS_CHOP") != "":
		_chop(p)
		return
	if OS.get_environment("RS_FIRECAM") != "":
		if frame == 60:
			var c: Vector2 = Terrain.CLEARINGS[Terrain.CAMPS[0]][0]
			var r: float = Terrain.CLEARINGS[Terrain.CAMPS[0]][1]
			var f := Terrain.ground(c + Vector2(r * 0.55, -r * 0.35))
			tp(p, f + Vector3(-2.0, 0, 1.6))
			for e in game.enemies:
				e.process_mode = Node.PROCESS_MODE_DISABLED
			game.input_enabled = false
			game.hud.hud.visible = false
			game.cam.cinematic = true
			game.cam.cine_cut = true
			game.cam.cine_from = f + Vector3(2.6, 1.5, 3.2)
			game.cam.cine_look = f + Vector3(-0.6, 0.7, 0)
		if frame == 240: shot("fire_close")
		if frame == 250:
			var c2: Vector2 = Terrain.CLEARINGS[Terrain.CAMPS[0]][0]
			var f2 := Terrain.ground(c2)
			game.cam.cine_from = f2 + Vector3(0, 5.0, 16.0)
			game.cam.cine_look = f2 + Vector3(0, 0.5, 0)
		if frame == 400:
			shot("fire_wide")
			get_tree().quit()
		return
	# finishers: a strip of shots through each one (first three)
	if game.finisher_busy and _fin_at < 0 and (_n_fin < 2 or (game.finisher_target and game.finisher_target.is_boss)):
		_fin_at = frame
		_n_fin += 1
		_fin_tag = "boss" if game.finisher_target and game.finisher_target.is_boss else str(_n_fin)
	if _fin_at >= 0:
		var k := frame - _fin_at
		if k in [8, 30, 52, 72, 95, 125]:
			shot("fin%s_%d" % [_fin_tag, k])
		if k > 130 and not game.finisher_busy:
			_fin_at = -1
	# death rifts: a shot while the body is pulled in
	if Fx.portal_count != _seen_portals:
		_seen_portals = Fx.portal_count
		if _portal_at < 0 and _n_portal < 5 and not game.boss_fight and Fx.last_portal_pos.distance_to(p.global_position) < 10.0:
			_portal_at = frame + 42
	if _portal_at > 0 and frame == _portal_at:
		_n_portal += 1
		_portal_at = -1
		shot("rift_%d" % _n_portal)
	# action shots: thunder strikes and busy fights
	if p._thunder_cd > 2.38 and _n_thunder < 5 and frame - _last_action > 20:
		_n_thunder += 1
		_last_action = frame
		shot("thunder_%d" % _n_thunder)
	elif frame % 140 == 0 and _n_fight < 8 and game.enemies.filter(func(e): return e.alive and e.global_position.distance_to(p.global_position) < 6.0).size() >= 2:
		_n_fight += 1
		_last_action = frame
		shot("fight_%d" % _n_fight)
	if frame == 90: shot("start")
	if frame in [20, 45, 62, 80, 110]: shot("land_%d" % frame)
	_qa(p)
	if frame % 300 == 0:
		print("L", Terrain.level, " ", Terrain.biome["name"], " tasks ", game.objectives.tasks, " frame ", frame, " phase ", phase, " quest '", game.hud.quest_title.text, "' | ", game.hud.quest_text.text.replace("\n", " | "), " coins ", Shop.coins, " gems ", Shop.gems, " paused ", get_tree().paused, " screen ", game.hud.screen != null, " alive ", game.enemies.filter(func(e): return e.alive).size(), " awake ", game.enemies.filter(func(e): return e.alive and e.process_mode != Node.PROCESS_MODE_DISABLED).size(), " fps ", Engine.get_frames_per_second(), " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " prims ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), " nodes ", Performance.get_monitor(Performance.OBJECT_NODE_COUNT), " proc_ms ", snappedf(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, 0.1), " phys_ms ", snappedf(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0, 0.1), " objs ", Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME))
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
			if frame in [7060, 7100, 7130, 7170, 7240, 7420]: shot("boss_%d" % frame)
			if titan_at == 0 and game.input_enabled and game.hud.boss != null:
				titan_at = frame
				Controls.press("power")
			if titan_at > 0 and frame - titan_at in [12, 45, 80, 140, 220, 330]: shot("titan_%d" % (frame - titan_at))
			if game.guardian.alive:
				var d = steer(p, game.guardian.global_position, 2.5)
				if d < 3.2 and frame % 10 == 0 and titan_at > 0: Controls.press("attack" if frame % 60 else "heavy")
				if titan_at > 0 and frame - titan_at > 700: game.guardian.take_damage(99999, game.guardian.global_position, true, 0)
			else:
				phase = "portal"; frame = 8000
		"portal":
			if frame == 8060: shot("portal")
			if game._level_done and game.hud.screen != null: phase = "results"; frame = 9000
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


## RS_ROSTER=1: line up every monster in the game for a group photo, then quit.
var _lineup: Array = []
func _roster(p) -> void:
	if frame == 60:
		game.input_enabled = false
		for e in game.enemies:
			e.queue_free()
		game.enemies.clear()
		var kinds := [["minion", false, ""], ["rogue", false, ""], ["pyro", false, ""], ["warrior", false, ""], ["mage", false, ""], ["warrior", true, ""],
			["boss", false, "colossus"], ["boss", false, "lich"], ["boss", false, "varkhul"], ["boss", false, "stalker"], ["boss", false, "tyrant"]]
		var ar: Vector2 = Terrain.CLEARINGS["arena"][0]
		var base := Vector3(ar.x, 0, ar.y + 3.0)
		tp(p, Vector3(ar.x, 0, ar.y + 26.0))
		for i in kinds.size():
			var k: Array = kinds[i]
			var row := 0 if i < 6 else 1
			var col := i if i < 6 else i - 6
			var pos := base + (Vector3((col - 2.5) * 2.4, 0, 0) if row == 0 else Vector3((col - 2) * 5.2, 0, -7.0))
			var e = game.spawn_enemy(k[0], pos, k[1], false, "roster", k[2])
			e.process_mode = Node.PROCESS_MODE_DISABLED
			e.facing = 0.0
			e.visual.rotation.y = 0.0
			_lineup.append(e)
		p.visible = false
	if frame == 240:
		game.hud.hud.visible = false
		var ar2: Vector2 = Terrain.CLEARINGS["arena"][0]
		var c := Terrain.ground(Vector2(ar2.x, ar2.y)) 
		game.cam.cinematic = true
		game.cam.cine_cut = true
		game.cam.cine_from = c + Vector3(0, 6.5, 17.0)
		game.cam.cine_look = c + Vector3(0, 1.8, -1.0)
	if frame == 270:
		shot("roster")
		get_tree().quit()


## Showcase: a chest with coins and gems spilling round it; then the low-health blood screen
## and a heal (RS_TREASURE=1).
var _chest_node: Node3D
func _treasure(p: Node3D) -> void:
	if frame == 400:
		for it in game.interactables:
			if it.kind == "chest":
				_chest_node = it
				if it.golden:
					break
		var c := _chest_node.global_position
		var fw := _chest_node.global_transform.basis.z
		tp(p, c + _chest_node.global_transform.basis.x * 7.0)
		for e in game.enemies:
			e.process_mode = Node.PROCESS_MODE_DISABLED
			e.global_position += Vector3(0, -60, 0)
		game.input_enabled = false
		game.hud.hud.visible = false
		game.cam.cinematic = true
		game.cam.cine_cut = true
		game.cam.cine_from = c + fw * 4.2 + Vector3(0, 3.6, 0) - _chest_node.global_transform.basis.x * 1.2
		game.cam.cine_look = c + Vector3(0, 1.4, 0)
	if frame == 520: shot("chest_closed")
	if frame == 530:   # walk up: the chest opens by itself
		_chest_node.guarded_by.clear()
		tp(p, _chest_node.global_position + _chest_node.global_transform.basis.x * 1.9)
	if frame == 548: shot("chest_fountain_a")
	if frame == 575: shot("chest_fountain_b")
	if frame == 600: shot("chest_open")
	if frame == 606: print("CHEST used=", _chest_node.used)
	if frame == 610:
		game.hud.hud.visible = true
		game.cam.cinematic = false
		p.hp = p.max_hp * 0.3
	if frame == 640:
		p.take_damage(1.0, p.global_position + Vector3(1, 0, 0), null, true)
	if frame == 646: shot("hit_at_30pct")
	if frame == 655: p.hp = p.max_hp * 0.1
	if frame == 700: shot("low_health")
	if frame == 710:
		p._regen = p.max_hp * 0.1
		p._regen_time = 3.0
		Fx.heal_plus(p.global_position + Vector3(0, 1.0, 0), 14, 1.2)
	if frame == 735: shot("heal")
	if frame == 760:
		p.hp = 1.0
		game.second_wind_used = true
		p.iframes = 0.0
		p.take_damage(99999, p.global_position + Vector3(1, 0, 0), null, true)
	if frame == 900: shot("dead")
	if frame == 1000:
		shot("dead2")
		get_tree().quit()


## Breakable scenery (RS_CHOP=1): the hero walks up to a tree, a big rock, a crystal-or-bush and
## swings; shots catch the chop, the fall, the shatter and the leftovers.
var _target: Dictionary
func _nearest(p, kinds: Array) -> Dictionary:
	var best := {}
	var bd := 1e9
	for k in game.world.destruct._grid:
		for e in game.world.destruct._grid[k]:
			if e["hp"] > 0 and e["kind"] in kinds:
				var d: float = e["pos"].distance_to(p.global_position)
				# open ground around it so the camera can see
				if d < bd and Terrain.path_distance(Vector2(e["pos"].x, e["pos"].z)) < 12.0:
					bd = d
					best = e
	return best

func _approach(p, e: Dictionary, side := 1.0) -> void:
	var to: Vector3 = e["pos"] - p.global_position
	to.y = 0
	var stand: Vector3 = e["pos"] - to.normalized() * (e["r"] + 1.0)
	tp(p, stand)
	var d: Vector3 = e["pos"] - stand
	p.facing = atan2(d.x, d.z)
	p.visual.rotation.y = p.facing if "visual" in p else 0.0
	var right := Vector3(d.z, 0, -d.x).normalized() * side
	game.cam.cinematic = true
	game.cam.cine_cut = true
	game.cam.cine_from = stand + right * (5.0 + e["h"] * 0.5) - d.normalized() * 2.5 + Vector3(0, 2.2 + e["h"] * 0.25, 0)
	game.cam.cine_look = (stand + e["pos"]) * 0.5 + Vector3(0, max(1.0, e["h"] * 0.3), 0)

func _swing(p, heavy := false) -> void:
	p.melee_sweep(2.6, 120.0, 1.0, heavy)
	Fx.slash(p.global_position + Vector3(0, 1.05, 0), p.facing, 2.4, 0.0, Color(1, 0.9, 0.7))

func _chop(p) -> void:
	if frame == 400:
		for e in game.enemies:
			e.process_mode = Node.PROCESS_MODE_DISABLED
			e.global_position += Vector3(0, -60, 0)
		game.input_enabled = false
		game.hud.hud.visible = false
		_target = _nearest(p, ["tree"])
		print("CHOP tree target ", _target.get("pos"), " h=", _target.get("h"))
		_approach(p, _target)
	if frame in [430, 460, 490]: _swing(p)
	if frame == 462: shot("chop_hit")
	if frame == 500: shot("tree_tipping")
	if frame == 530: shot("tree_fall")
	if frame == 570: shot("tree_down")
	if frame == 600:
		print("CHOP broken=", game.world.destruct.broken)
		_target = _nearest(p, ["rock_big"])
		print("CHOP rock target ", _target.get("pos"))
		if not _target.is_empty(): _approach(p, _target, -1.0)
	if frame in [630, 650]: _swing(p, true)
	if frame == 655: shot("rock_burst")
	if frame == 675: shot("rock_chunks")
	if frame == 720:
		_target = _nearest(p, ["crystal", "bush", "small", "flower"])
		print("CHOP small target ", _target.get("kind"), " ", _target.get("pos"))
		if not _target.is_empty(): _approach(p, _target)
	if frame in [750, 770]: _swing(p, true)
	if frame == 758: shot("small_break")
	if frame == 800: shot("small_after")
	if frame == 820:
		print("CHOP total broken=", game.world.destruct.broken)
		get_tree().quit()


# ---------------------------------------------------------------- QA monitor
## Runs alongside every playthrough. Looks for "ghost" bugs: people walking through solid things,
## solid-looking things with no collision, enemies stacked inside each other, sinking or floating.
var _qa_t := 0
var _qa_shapes: Array = []       # [global xform, shape, owner name]
var _qa_n := {"clip": 0, "overlap": 0, "sink": 0, "float": 0, "samples": 0}
var _qa_ex := {}
func _qa_note(kind: String, text: String) -> void:
	_qa_n[kind] += 1
	if not _qa_ex.has(kind):
		_qa_ex[kind] = []
	if _qa_ex[kind].size() < 6:
		_qa_ex[kind].append(text)

func _qa_owner(n: Node) -> String:
	var a := n
	for i in 4:
		if a.get_parent() == null or a.get_parent() == game or a.get_parent() == game.world:
			break
		a = a.get_parent()
	return "%s/%s" % [a.name, n.get_parent().name]

func _qa(p) -> void:
	_qa_t += 1
	if _qa_t == 360:
		_qa_scan(p)
	if _qa_t < 360 or _qa_t % 10 != 0:
		return
	_qa_n["samples"] += 1
	var chars: Array = []
	if p.alive and not p.scripted:
		chars.append([p, 0.35, "hero"])
	for e in game.enemies:
		if is_instance_valid(e) and e.alive and e.process_mode != Node.PROCESS_MODE_DISABLED and e.visual.visible and not e.finishing:
			chars.append([e, e.body_radius * 0.8, String(e.get("kind")) if e.get("kind") != null else "enemy"])
	for c in chars:
		var n: Node3D = c[0]
		var pos := n.global_position
		# inside a solid collider (physics let it through)
		for sh in _qa_shapes:
			var xf: Transform3D = sh[0]
			if not is_instance_valid(sh[3]):
				continue
			var local: Vector3 = xf.affine_inverse() * (pos + Vector3(0, 0.6, 0))
			var inside := false
			if sh[1] is CylinderShape3D:
				var cy: CylinderShape3D = sh[1]
				inside = Vector2(local.x, local.z).length() < cy.radius * 0.6 and absf(local.y) < cy.height * 0.5
			elif sh[1] is BoxShape3D:
				var bx: Vector3 = (sh[1] as BoxShape3D).size * 0.5 * 0.6
				inside = absf(local.x) < bx.x and absf(local.y) < bx.y + 0.6 and absf(local.z) < bx.z
			if inside:
				_qa_note("clip", "%s inside %s at %s" % [c[2], sh[2], pos.snapped(Vector3.ONE * 0.1)])
				break
		# on the ground, not under or above it
		var g: float = Terrain.height(pos.x, pos.z)
		if pos.y < g - 0.6:
			_qa_note("sink", "%s %.1fm under ground at %s" % [c[2], g - pos.y, pos.snapped(Vector3.ONE * 0.1)])
		elif pos.y > g + 4.0 and n.has_method("is_on_floor") and n.is_on_floor():
			_qa_note("float", "%s standing %.1fm above ground at %s" % [c[2], pos.y - g, pos.snapped(Vector3.ONE * 0.1)])
	# enemies merged into each other or into the hero
	for i in chars.size():
		for j in range(i + 1, chars.size()):
			var a: Node3D = chars[i][0]
			var b: Node3D = chars[j][0]
			var d: float = Vector2(a.global_position.x - b.global_position.x, a.global_position.z - b.global_position.z).length()
			if d < (chars[i][1] + chars[j][1]) * 0.45 and absf(a.global_position.y - b.global_position.y) < 1.5:
				_qa_note("overlap", "%s and %s %.2fm apart at %s" % [chars[i][2], chars[j][2], d, a.global_position.snapped(Vector3.ONE * 0.1)])
	if _qa_n["samples"] % 60 == 0:
		_qa_report()

func _qa_report() -> void:
	print("QA L%d samples=%d clip=%d overlap=%d sink=%d float=%d" % [Terrain.level, _qa_n["samples"], _qa_n["clip"], _qa_n["overlap"], _qa_n["sink"], _qa_n["float"]])
	for k in _qa_ex:
		for t in _qa_ex[k]:
			print("QA   ", k, ": ", t)

## Once per level: every solid collider, and every solid-looking mesh that has none.
func _qa_scan(_p) -> void:
	_qa_shapes.clear()
	for cn in game.find_children("*", "CollisionShape3D", true, false):
		var cs := cn as CollisionShape3D
		var body: Node = cs.get_parent()
		if not (body is StaticBody3D) or cs.shape is HeightMapShape3D or cs.disabled:
			continue
		if cs.shape is CylinderShape3D or cs.shape is BoxShape3D:
			_qa_shapes.append([cs.global_transform, cs.shape, _qa_owner(cs), cs])
	# big visible meshes in the play area with no collider under them
	var ghosts: Array = []
	for n in game.find_children("*", "MeshInstance3D", true, false):
		var m := n as MeshInstance3D
		if m.mesh == null or not m.is_visible_in_tree():
			continue
		var path := String(m.get_path())
		if "Enemy" in path or "Player" in path or "Fx" in path or "HUD" in path or "Hud" in path:
			continue
		var bb: AABB = m.global_transform * m.get_aabb()
		var c := bb.get_center()
		if max(absf(c.x), absf(c.z)) > Terrain.PLAY_HALF or bb.size.y < 1.4 or min(bb.size.x, bb.size.z) < 0.7 or bb.size.x * bb.size.z > 400.0:
			continue
		if bb.position.y > Terrain.height(c.x, c.z) + 1.0:
			continue    # hanging above head height (signs, banners up high)
		var covered := false
		for sh in _qa_shapes:
			var xf: Transform3D = sh[0]
			if Vector2(xf.origin.x - c.x, xf.origin.z - c.z).length() < max(bb.size.x, bb.size.z) * 0.6 + 0.3:
				covered = true
				break
		if not covered:
			ghosts.append("%s (%.1fx%.1fx%.1f) at %s" % [_qa_owner(m), bb.size.x, bb.size.y, bb.size.z, c.snapped(Vector3.ONE * 0.1)])
	# scattered trees/rocks drawn in the play area without a collider
	var nocol := 0
	for k in game.world.destruct._grid:
		for e in game.world.destruct._grid[k]:
			if e["kind"] in ["tree", "rock_big"] and e["cs"] == null and max(absf(e["pos"].x), absf(e["pos"].z)) < Terrain.PLAY_HALF - 2.0:
				nocol += 1
	print("QA L%d solids=%d ghost_meshes=%d scatter_without_collider=%d" % [Terrain.level, _qa_shapes.size(), ghosts.size(), nocol])
	for gh in ghosts.slice(0, 25):
		print("QA   ghost: ", gh)


# ---------------------------------------------------------------- CPU cost breakdown
## RS_PROF=1: stand in the open world and switch each part of the game off in turn for 40
## frames; the drop in script time per frame is what that part costs.
var _pf_groups: Array = []
var _pf_i := -1
var _pf_acc := 0.0
var _pf_n := 0
var _pf_base := 0.0
func _pf_cost() -> float:
	return (Performance.get_monitor(Performance.TIME_PROCESS) + Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)) * 1000.0

var _pf_off := false
var _pf_last := 0
var _pf_dt := 0.0
func _prof(p) -> void:
	var now := Time.get_ticks_usec()
	if _pf_last > 0:
		_pf_dt += (now - _pf_last) / 1000.0
	_pf_last = now
	if frame == 390:
		_pf_dt = 0.0
	if frame == 400:
		print("PROF frame interval %.2f ms; process monitor %.2f; physics %.2f" % [_pf_dt / 10.0, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0, Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
	if frame < 400:
		return
	if frame == 400:
		var by := {}
		for c in game.get_children():
			if c == self:
				continue
			var key: String = c.get_script().resource_path.get_file() if c.get_script() else c.get_class()
			if not by.has(key):
				by[key] = []
			by[key].append(c)
		for k in by:
			_pf_groups.append([k, by[k]])
		for a in get_tree().root.get_children():
			if a != game and a.get_script():
				_pf_groups.append(["autoload " + a.name, [a]])
		_pf_i = 0
		return
	_pf_acc += _pf_cost()
	_pf_n += 1
	if _pf_n < 40:
		return
	var avg := _pf_acc / _pf_n
	_pf_acc = 0.0
	_pf_n = 0
	var g: Array = _pf_groups[_pf_i]
	if not _pf_off:
		_pf_base = avg
		for n in g[1]:
			if is_instance_valid(n):
				n.process_mode = Node.PROCESS_MODE_DISABLED
		_pf_off = true
		return
	for n in g[1]:
		if is_instance_valid(n):
			n.process_mode = Node.PROCESS_MODE_INHERIT
	_pf_off = false
	print("PROF %-28s x%-3d base %6.2f  saves %6.2f ms" % [g[0], g[1].size(), _pf_base, _pf_base - avg])
	_pf_i += 1
	if _pf_i >= _pf_groups.size():
		print("PROF done")
		get_tree().quit()
