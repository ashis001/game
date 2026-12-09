extends Node
## Level tasks. The four lands (biomes) repeat, but every level brings a new mix
## of tasks, a new boss and new unlocks. All tasks must be done before the boss
## arena opens.
##   camps    clear every enemy camp
##   relics   collect glowing relics hidden off the path (each guarded)
##   hunt     find and slay the marked elite champions
##   shrines  stand in each shrine circle until it is lit while enemies attack

const KINDS := ["camps", "relics", "hunt", "shrines"]
const FIXED := {1: ["camps"], 2: ["camps", "relics"], 3: ["hunt"], 4: ["shrines", "camps"], 5: ["relics", "hunt"], 6: ["shrines", "hunt"]}

## Headline unlocks per level (shown on the title card and the results screen).
const NEWS := {
	2: "NEW POWER: Thunder Call (free!)  ·  Ash Seers join the fight  ·  Staff in the Shop",
	3: "Varkhul the Hollow King awaits  ·  Grave Wardens  ·  Greatsword in the Shop",
	4: "NEW POWER: Frost Nova  ·  Shrine defence  ·  Twin Fangs in the Shop",
	5: "NEW POWER: Healing Light  ·  New boss: Gorrak",
	7: "NEW POWER: Meteor",
}

var game: Node
var tasks: Array = []          # kinds active this level
var relics: Array = []         # Node3D, meta "taken"
var hunt: Array = []           # enemies
var shrines: Array = []        # Dictionary {node, pos, progress, lit, spawn_t}
var _shrine_rate := 1.0 / 12.0

static func plan_for(level: int) -> Array:
	if FIXED.has(level):
		return FIXED[level]
	var r := RandomNumberGenerator.new()
	r.seed = 7919 * level + 77
	var pool := KINDS.duplicate()
	var out := []
	for i in 2:
		out.append(pool.pop_at(r.randi() % pool.size()))
	return out

func setup() -> void:
	tasks = plan_for(Terrain.level)
	var r := RandomNumberGenerator.new()
	r.seed = Terrain.seed_value + 501
	var L := Terrain.level
	if tasks.has("relics"):
		var n := mini(3 + L / 3, 5)
		for i in n:
			var k: float = (i + 0.5) / n
			var a: Vector2 = Terrain.PATH[int(k * 6) + 1]
			var b: Vector2 = Terrain.PATH[int(k * 6) + 2]
			var p := a.lerp(b, r.randf_range(0.3, 0.7))
			var dir := (b - a).normalized()
			var side := Vector2(-dir.y, dir.x) * (1.0 if r.randf() < 0.5 else -1.0)
			p += side * r.randf_range(7.0, 12.0)
			p = p.clamp(Vector2(-66, -66), Vector2(66, 66))
			relics.append(_make_relic(Terrain.ground(p)))
			for e in game._group(p, ["rogue", game._enemy_pool(L).pick_random()], "relic%d" % i, 3.0):
				game._scale_enemy(e)
	if tasks.has("hunt"):
		var n := mini(2 + L / 4, 4)
		var picks := [2, 3, 4, 5, 6]
		for i in n:
			var pidx: int = picks.pop_at(r.randi() % picks.size())
			var p: Vector2 = Terrain.PATH[pidx] + Vector2(r.randf_range(-5, 5), r.randf_range(-5, 5))
			var kind: String = ["warrior", "rogue", "mage", "warrior"][i % 4]
			var e: Node = game.spawn_enemy(kind, Vector3(p.x, 0, p.y), true, false, "hunt")
			game._scale_enemy(e)
			e.max_hp *= 1.4
			e.hp = e.max_hp
			e.display_name = ["Gravecaller", "Bonereaver", "Ashmonger", "Dreadlord", "Skullbreaker"][(i + L) % 5] + " (Champion)"
			_mark(e)
			hunt.append(e)
	if tasks.has("shrines"):
		for pidx in [3, 5]:
			var a: Vector2 = Terrain.PATH[pidx]
			var b: Vector2 = Terrain.PATH[pidx + 1]
			var dir := (b - a).normalized()
			var p := a + Vector2(-dir.y, dir.x) * 6.0
			shrines.append({"node": _make_shrine(Terrain.ground(p)), "pos": Terrain.ground(p), "progress": 0.0, "lit": false, "spawn_t": 2.0})

# ---------------- progress ----------------

func done(kind: String) -> bool:
	match kind:
		"camps":
			return game.camps_left() == 0
		"relics":
			return relics.all(func(x): return x.get_meta("taken", false))
		"hunt":
			return hunt.all(func(e): return not is_instance_valid(e) or not e.alive)
		"shrines":
			return shrines.all(func(s): return s["lit"])
	return true

func all_done() -> bool:
	return tasks.all(func(k): return done(k))

func line(kind: String) -> String:
	var mark := "✓ " if done(kind) else "• "
	match kind:
		"camps":
			var total: int = Terrain.CAMPS.size()
			return mark + "Clear the camps  %d/%d" % [total - game.camps_left(), total]
		"relics":
			var got := relics.filter(func(x): return x.get_meta("taken", false)).size()
			return mark + "Recover the relics  %d/%d" % [got, relics.size()]
		"hunt":
			var dead := hunt.filter(func(e): return not is_instance_valid(e) or not e.alive).size()
			return mark + "Slay the champions  %d/%d" % [dead, hunt.size()]
		"shrines":
			var lit := shrines.filter(func(s): return s["lit"]).size()
			var cur := ""
			for s in shrines:
				if not s["lit"] and s["progress"] > 0.0:
					cur = "  (%d%%)" % int(s["progress"] * 100)
			return mark + "Light the shrines  %d/%d%s" % [lit, shrines.size(), cur]
	return ""

## Nearest unfinished target for the HUD marker.
func target(from: Vector3):
	var pts: Array[Vector3] = []
	if tasks.has("camps"):
		for c in Terrain.CAMPS:
			if game._group_alive(c) > 0:
				pts.append(Terrain.ground(Terrain.CLEARINGS[c][0]) + Vector3(0, 2.0, 0))
	for x in relics:
		if not x.get_meta("taken", false):
			pts.append(x.global_position + Vector3(0, 1.8, 0))
	for e in hunt:
		if is_instance_valid(e) and e.alive:
			pts.append(e.global_position + Vector3(0, 3.0, 0))
	for s in shrines:
		if not s["lit"]:
			pts.append(s["pos"] + Vector3(0, 2.5, 0))
	var best = null
	var bd := 1e9
	for p in pts:
		var d := p.distance_to(from)
		if d < bd:
			bd = d
			best = p
	return best

func update(delta: float) -> void:
	var p: Node3D = game.player
	if not p.alive:
		return
	for x in relics:
		if x.get_meta("taken", false):
			continue
		x.rotation.y += delta * 1.5
		if x.global_position.distance_to(p.global_position) < 1.7:
			_take_relic(x)
	for s in shrines:
		if s["lit"]:
			continue
		var inside: bool = Vector2(p.global_position.x, p.global_position.z).distance_to(Vector2(s["pos"].x, s["pos"].z)) < 4.0
		if inside:
			s["progress"] = min(1.0, s["progress"] + delta * _shrine_rate)
			s["spawn_t"] -= delta
			if s["spawn_t"] <= 0.0 and _near_alive(s["pos"], 12.0) < 3 + Terrain.level / 3:
				s["spawn_t"] = 3.2
				var a := randf() * TAU
				var sp: Vector3 = s["pos"] + Vector3(cos(a), 0, sin(a)) * 9.0
				var e: Node = game.spawn_enemy(game._enemy_pool(Terrain.level).pick_random(), sp, false, true, "shrine")
				game._scale_enemy(e)
			if s["progress"] >= 1.0:
				_light(s)
		var beam: MeshInstance3D = s["node"].get_meta("beam")
		beam.scale.y = 0.2 + s["progress"] * 0.8
		(s["node"].get_meta("light") as OmniLight3D).light_energy = 0.4 + s["progress"] * 2.5

func _near_alive(pos: Vector3, r: float) -> int:
	var n := 0
	for e in game.enemies:
		if e.alive and e.global_position.distance_to(pos) < r:
			n += 1
	return n

func _take_relic(x: Node3D) -> void:
	x.set_meta("taken", true)
	Sfx.play("chest")
	Fx.sparks(x.global_position + Vector3(0, 1, 0), Color(0.6, 0.9, 1.0), 40, 5.0, 0.25)
	Fx.shockwave(x.global_position, 2.5, Color(0.6, 0.9, 1.0))
	game.hud.toast("Relic recovered!", Color(0.6, 0.9, 1.0))
	game.add_xp(20)
	Shop.add_coins(15 + Terrain.level * 3)
	var tw := x.create_tween()
	tw.tween_property(x, "scale", Vector3.ONE * 0.01, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(x.hide)
	game._update_quest()

func _light(s: Dictionary) -> void:
	s["lit"] = true
	var n: Node3D = s["node"]
	var beam: MeshInstance3D = n.get_meta("beam")
	beam.material_override = Fx.glow_material(Color(1.0, 0.85, 0.4), 4.0)
	(n.get_meta("light") as OmniLight3D).light_color = Color(1.0, 0.85, 0.4)
	Sfx.play("level")
	Fx.shockwave(s["pos"], 6.0, Color(1.0, 0.85, 0.4))
	game.hud.toast("Shrine lit!", Color(1.0, 0.85, 0.4))
	game.add_xp(30)
	Shop.add_coins(25 + Terrain.level * 4)
	for e in game.enemies:
		if e.alive and e.get_meta("group", "") == "shrine" and e.global_position.distance_to(s["pos"]) < 14.0:
			e.take_damage(9999, s["pos"], true, 0)
	game._update_quest()

# ---------------- visuals ----------------

func _make_relic(pos: Vector3) -> Node3D:
	var n := Node3D.new()
	game.add_child(n)
	n.global_position = pos + Vector3(0, 0.9, 0)
	var mi := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(0.5, 0.9, 0.5)
	mi.mesh = pm
	mi.material_override = Fx.glow_material(Color(0.5, 0.85, 1.0), 4.0)
	n.add_child(mi)
	var mi2 := MeshInstance3D.new()
	mi2.mesh = pm
	mi2.rotation.z = PI
	mi2.position.y = -0.9
	mi2.material_override = mi.material_override
	n.add_child(mi2)
	var l := OmniLight3D.new()
	l.light_color = Color(0.5, 0.85, 1.0)
	l.light_energy = 1.6
	l.omni_range = 5.0
	n.add_child(l)
	var p := Fx.trail_particles(Color(0.6, 0.9, 1.0))
	p.amount = 16
	p.gravity = Vector3(0, 0.8, 0)
	n.add_child(p)
	p.emitting = true
	return n

func _make_shrine(pos: Vector3) -> Node3D:
	var n := Node3D.new()
	game.add_child(n)
	n.global_position = pos
	for i in 6:
		var a := TAU * i / 6.0
		var st := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.5, 1.6, 0.5)
		st.mesh = bm
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.45, 0.45, 0.5)
		m.roughness = 0.9
		st.material_override = m
		st.position = Vector3(cos(a) * 4.0, 0.7, sin(a) * 4.0)
		n.add_child(st)
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 3.85
	tm.outer_radius = 4.1
	ring.mesh = tm
	ring.material_override = Fx.glow_material(Color(0.6, 0.8, 1.0), 2.0)
	ring.position.y = 0.08
	n.add_child(ring)
	var beam := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.35
	cm.bottom_radius = 0.6
	cm.height = 10.0
	beam.mesh = cm
	var bmat := Fx.glow_material(Color(0.55, 0.75, 1.0), 2.0)
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bmat.albedo_color.a = 0.45
	beam.material_override = bmat
	beam.position.y = 5.0
	n.add_child(beam)
	n.set_meta("beam", beam)
	var l := OmniLight3D.new()
	l.light_color = Color(0.55, 0.75, 1.0)
	l.light_energy = 0.4
	l.omni_range = 9.0
	l.position.y = 2.0
	n.add_child(l)
	n.set_meta("light", l)
	return n

func _mark(e: Node3D) -> void:
	var m := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(0.45, 0.5, 0.1)
	m.mesh = pm
	m.rotation.z = PI
	m.material_override = Fx.glow_material(Color(1.0, 0.3, 0.2), 5.0)
	e.add_child(m)
	m.position.y = 2.6 * e.scale_factor
	var tw := m.create_tween().set_loops()
	tw.tween_property(m, "position:y", m.position.y + 0.25, 0.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(m, "position:y", m.position.y, 0.6).set_trans(Tween.TRANS_SINE)
