class_name Coach
## Teaches each control the first time it matters, one at a time, and puts it away for good once it has been done.
const T := [["move", "MOVE", ["up", "left", "down", "right"], "LEFT THUMB TO MOVE"], ["fire", "AIM AND FIRE", ["fire"], "DRAG THE RIGHT STICK TO AIM AND FIRE"], ["goal", "FOLLOW THE ORANGE MARKER", [], "FOLLOW THE ORANGE MARKER"],
	["use", "HOLD TO USE", ["use"], "HOLD THE HAND BUTTON"], ["melee", "SHOVE THEM OFF", ["melee"], "TAP THE KNIFE TO SHOVE THEM OFF"], ["dodge", "ROLL CLEAR", ["dodge"], "TAP THE ROLL BUTTON TO GET CLEAR"], ["medkit", "PATCH YOURSELF UP", ["medkit"], "TAP THE MEDKIT TO HEAL"],
	["reload", "RELOAD", ["reload"], "TAP THE ROUND ARROW TO RELOAD"], ["bomb", "THROW A PIPE BOMB: THEY RUN TO THE NOISE", ["bomb"], "TAP THE BOMB: THEY RUN TO THE NOISE"], ["build", "FOUR WOOD BUILDS A BARRICADE", ["use"], "HOLD THE HAND TO BUILD A BARRICADE"], ["switch", "CHANGE GUN", ["switch"], "TAP THE GUN TO CHANGE IT"], ["sneak", "CROUCH AND COME UP BEHIND THEM", ["sneak"], "CROUCH AND COME UP BEHIND THEM"]]
static var cur := ""; static var a := 0.0; static var _t := 0.0; static var _walk := 0.0; static var _shots := 0; static var _think := 0.0; static var _good := 0.0; static var _gap := 0.0
static func reset() -> void: cur = ""; a = 0; _t = 0; _gap = 1.5; _good = 0
static func known(id: String) -> bool: return Save.d.tips.has(id)
static func did(id: String) -> void:
	if id == "fire":
		_shots += 1
		if _shots < 4: return
	if not known(id): Save.d.tips.append(id)
	if cur == id and _good <= 0: _good = 0.7
static func row() -> Array: return T.filter(func(e): return e[0] == cur)[0]
static func done() -> bool: return _good > 0
static func _want(p: Player) -> String:
	var m := G.mission; var near := 0; var close := INF; var calm := false
	for z in Zombie.all:
		var d := G.flat_dist(z.global_position, p.global_position); close = minf(close, d); near += int(d < 11.0); calm = calm or (not z.alerted and not z.horde and d < 12.0)
	if not known("move"): return "move"
	if not known("melee") and (p.held or close < 1.9): return "melee"
	if not known("medkit") and p.hp < p.max_hp * 0.5 and Save.d.medkits > 0: return "medkit"
	if not known("use") and p.point and not p.point.has_meta("gap"): return "use"
	if not known("fire"): return "fire"
	if not known("goal") and m.waypoint != null: return "goal"
	if not known("reload") and p.mags[p.w] <= p.mag(p.w) * 0.3 and p.reloading <= 0: return "reload"
	if not known("dodge") and close < 3.0 and G.director.engaged >= 2: return "dodge"
	if not known("bomb") and near >= 4 and Save.d.bombs > 0 and G.director.active: return "bomb"
	if not known("build") and p.point and p.point.icon == "barricade": return "build"
	if not known("switch") and G.director.wave >= 2: return "switch"
	if not known("sneak") and calm and close > 5.0 and not G.director.active and m.waves_cleared >= 1: return "sneak"
	return ""
static func tick(dt: float) -> void:
	var p := G.player
	if not Save.d.set.tips or p == null or p.hidden_ or p.held or not p.alive() or Run.on and Run.stop > 2: a = move_toward(a, 0, dt * 4); return
	if not known("move"): _walk += p.velocity.length() * dt; if _walk > 5.0: did("move")
	if cur == "goal" and _t > 5.0: did("goal")
	if _good > 0:
		_good -= dt; if _good <= 0: cur = ""; _gap = 1.2
		return
	_gap -= dt; _t += dt; _think -= dt; a = move_toward(a, 1.0 if cur != "" else 0.0, dt * 5)
	if _think > 0 or _gap > 0: return
	_think = 0.3; var w := _want(p)
	if w == cur or (cur != "" and _t < 2.5 and w == ""): return
	if w != "" and cur != "" and _t < 1.5: return
	cur = w; _t = 0; if w != "": a = 0
