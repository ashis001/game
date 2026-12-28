class_name Run
## THE ENDLESS LINE. A run is a chain of stops, each one generated from a seed: the place, day or night, the job,
## special rules, the cover scattered over the ground, where the jobs, crates and packs are, and how hard it all is.
## Between stops the player keeps the train's damage and picks one of three upgrades for the rest of the run.
## Every fifth stop ends in a boss. The run ends when the train or the player is lost.

static var on := false; static var stop := 0; static var seed_ := 0; static var perks := {}; static var cars: Array = []
static var kills := 0; static var heads := 0; static var score := 0; static var last := ""; static var def: Dictionary = {}
static var daily := ""; static var rng := RandomNumberGenerator.new(); static var _rec := false

## Which jobs make sense where. Log jams need the sawmill's own track spots; the ship and its ending belong to the campaign.
const JOBS := {"station": ["fuel", "rescue", "power"], "sawmill": ["logs", "logs", "fuel", "rescue", "power"], "harrow": ["rescue", "rescue", "fuel", "power"], "iron": ["power", "power", "fuel", "rescue"], "coast": ["fuel", "rescue", "power"]}
const NAMES := {"station": ["Kestrel Station", "Kestrel Junction", "Old Kestrel Yard"], "sawmill": ["Blackwater Sawmill", "Blackwater Cut", "Millpond Siding"], "harrow": ["Harrow Bridge", "Harrow Crossing", "South Harrow"], "iron": ["The Ironworks", "Furnace Row", "Slag Yard"], "coast": ["Saltmere", "Saltmere Pier", "Gull Point"]}
## Special rules. Each stop past the second rolls some; they stack with the climbing difficulty.
const MODS := {
	"bloodmoon": {"name": "BLOOD MOON", "desc": "Night. Twice the runners.", "icon": "sprint"},
	"fog": {"name": "THICK FOG", "desc": "You see less. So do they.", "icon": "dodge"},
	"scarce": {"name": "SCARCE AMMO", "desc": "Half the ammo drops, half again the scrap.", "icon": "bullets"},
	"armored": {"name": "HEAVY HITTERS", "desc": "Brutes from the first wave on.", "icon": "shield"},
	"swarm": {"name": "SWARM", "desc": "Far more of them, a little weaker.", "icon": "person"},
	"toxic": {"name": "TOXIC", "desc": "Spitters and exploders in every wave.", "icon": "pill"},
	"screamers": {"name": "SCREAMERS", "desc": "A screamer in every wave.", "icon": "spark-plug"},
	"hunted": {"name": "HUNTED", "desc": "Hunting packs come twice as often.", "icon": "crosshair"},
	"jammed": {"name": "TURRET JAMMED", "desc": "The train's gun is silent this stop.", "icon": "turret"},
	"rich": {"name": "SUPPLY CACHE", "desc": "Crates hold twice as much.", "icon": "wooden-crate"}}
## Upgrades for the rest of the run, three offered after every stop. Most stack three times.
const PERKS := {
	"dmg": {"name": "HOLLOW POINTS", "desc": "+20% gun damage", "icon": "bullets"},
	"reload": {"name": "SPEED LOADER", "desc": "Reload 25% faster", "icon": "anticlockwise-rotation"},
	"mags": {"name": "DRUM MAGAZINES", "desc": "+30% magazine size", "icon": "heavy-bullets"},
	"boots": {"name": "RUNNER'S BOOTS", "desc": "+10% move speed", "icon": "sprint"},
	"plate": {"name": "BOILER PLATE", "desc": "The train takes 20% less damage", "icon": "shield"},
	"turret": {"name": "OILED TURRET", "desc": "Turret fires 40% faster", "icon": "turret"},
	"vamp": {"name": "ADRENALINE", "desc": "Every kill heals 2 health", "icon": "heart-plus"},
	"scav": {"name": "SCAVENGER", "desc": "+40% scrap and ammo from kills", "icon": "gear-hammer"},
	"medpack": {"name": "FIELD KIT", "desc": "+2 medkits now; medkits heal 30% more", "icon": "first-aid-kit"},
	"patch": {"name": "FULL OVERHAUL", "desc": "Repair the whole train now", "icon": "wrench"},
	"barbed": {"name": "BARBED WIRE", "desc": "Barricades cost 2 wood, +50% toughness", "icon": "barricade"},
	"eagle": {"name": "EAGLE EYE", "desc": "Headshots are easier to land", "icon": "crosshair"},
	"fists": {"name": "IRON STOCK", "desc": "Rifle-butt strikes +60% damage", "icon": "bowie-knife"},
	"lucky": {"name": "LUCKY FIND", "desc": "Power-ups drop 60% more often", "icon": "spark-plug"}}
const ONCE := ["patch"]

static func n(id: String) -> int: return int(perks.get(id, 0)) if on else 0
static func k(id: String, per: float) -> float: return 1.0 + per * n(id)
static func has(mod: String) -> bool: return on and def.get("mods", []).has(mod)

## Everyone who plays the daily run on the same date gets the same line.
static func today() -> String: return Time.get_date_string_from_system()
static func start(day := "") -> void:
	daily = day; on = true; stop = 0; seed_ = randi() if day == "" else absi(hash("ze" + day)) % 1000000007; perks = {}; cars = []; kills = 0; heads = 0; score = 0; last = ""; _rec = false
static func quit() -> void:
	if on and not _rec: record()
	on = false
static func record() -> void:
	_rec = true; Save.d.run = {}
	var b: Dictionary = Save.d.best
	if score > int(b.get("score", 0)): b.score = score; b.stop = stop; b.kills = kills
	if daily != "" and score > int(Save.d.daily.get("score", 0) if Save.d.daily.get("date", "") == daily else 0): Save.d.daily = {"date": daily, "score": score, "stop": stop}
	Save.d.runs = int(Save.d.runs) + 1; Save.store()

## The run is written down between stops, so closing the game (or a phone closing it) costs at most the stop being played.
static func keep(pick: bool) -> void:
	if not pick:      # a restock on the way to the next stop; starting over or reopening the game only tops up to the minimum, so it cannot be farmed
		var had: bool = saved() and int(Save.d.run.seed) == seed_ and int(Save.d.run.stop) == stop and not Save.d.run.pick; var extra := int(stop > 0 and not had)
		Save.d.res.ammo = maxi(int(Save.d.res.ammo) + 40 * extra, 160); Save.d.bombs = clampi(int(Save.d.bombs) + extra, 2, maxi(5, int(Save.d.bombs)))
	Save.d.run = {"seed": seed_, "stop": stop, "perks": perks.duplicate(), "cars": cars.duplicate(), "kills": kills, "heads": heads, "score": score, "last": last, "daily": daily, "pick": pick}; Save.store()
static func saved() -> bool: return Save.d.run.has("seed")
## Picks a saved run up again; true when an upgrade is still to be chosen.
static func restore() -> bool:
	var r: Dictionary = Save.d.run; on = true; _rec = false; seed_ = int(r.seed); stop = int(r.stop); kills = int(r.kills); heads = int(r.heads); score = int(r.score); last = str(r.last); daily = str(r.get("daily", "")); cars = (r.cars as Array).duplicate(); perks = {}
	for p in r.perks: if PERKS.has(p): perks[p] = int(r.perks[p])
	return bool(r.pick)

## The next stop, worked out from the run's seed so a stop is the same whichever way you reach it.
static func make() -> Dictionary:
	rng.seed = seed_ + stop * 7919; var places := JOBS.keys(); places.erase(last); var place: String = places[rng.randi() % places.size()]; last = place
	var mods: Array = []; var pool := MODS.keys()
	for i in clampi((stop + 1) / 3, 0, 3):
		if rng.randf() < 0.75: var m: String = pool[rng.randi() % pool.size()]; pool.erase(m); mods.append(m)
	var night := mods.has("bloodmoon") or (stop >= 2 and rng.randf() < 0.35)
	var boss := stop % 5 == 4
	var jobs: Array = JOBS[place]; var goal: String = jobs[rng.randi() % jobs.size()]
	var nm: String = NAMES[place][rng.randi() % 3]
	def = {"id": "run", "level": place, "place": nm, "title": "STOP %d   %s" % [stop + 1, nm.to_upper()], "sub": nm, "night": night, "goal": goal, "mods": mods, "boss": boss,
		"diff": 0.62 + 0.13 * minf(stop, 5) + 0.1 * clampf(stop - 5, 0, 13) + 0.05 * maxf(stop - 18, 0), "par": 99999, "mechanic": false, "endless": true, "seed": rng.randi(), "meter": "PRESSURE"}
	def.story = _story(goal, nm, night, boss, mods)
	return def

static func _pick(a: Array) -> String: return a[rng.randi() % a.size()]
static func _story(goal: String, place: String, night: bool, boss: bool, mods: Array) -> Dictionary:
	var why := {"fuel": "The tender is nearly dry. Three cans, then we roll.", "logs": "Trunks across the line again. Three jams to cut.", "rescue": "People are signalling from the buildings. Three groups.", "power": "The points are electric and the power is out. Three generators."}
	var hint := {"fuel": "Look for the red cans.", "logs": "The saw will be loud. Be ready.", "rescue": "Get them to the train alive.", "power": "Every generator you start will wake them."}
	var arrive := [["WREN, RADIO", "Stop %d. %s. %s" % [stop + 1, place, _pick(["Nobody's answered from there in days.", "Last report said it was quiet.", "Go in quiet, come out fast.", "Map says there's a siding and not much else."])]], ["COLE", _pick(["I see it.", "Bringing her in.", "Lights are out. Of course they are.", "Here we go again."]) + (" It's dark as a cellar." if night else "")]]
	if not mods.is_empty(): arrive.append(["WREN, RADIO", "Watch out: " + ", ".join(mods.map(func(m): return MODS[m].name.to_lower())) + "."])
	var s := {"arrive": arrive, "step": [["COLE", why[goal]], ["WREN, RADIO", hint[goal]]],
		"can": ["WREN, RADIO", _pick(["That's one.", "One down.", "Good. Keep going."])], "wave": ["COLE", _pick(["Here they come!", "They heard that. Get ready!", "Movement, all sides!"])],
		"ready": ["WREN, RADIO", _pick(["Pressure's up! Get aboard!", "She's ready. Move!", "Boiler's hot. Go, go!"])], "leave": [["COLE", _pick(["On to the next one.", "Still breathing. Still rolling.", "How much more of this line is there, Wren?"])]]}
	s.boss = ["WREN, RADIO", "Something big is coming. Bigger than anything yet."] if boss else ["WREN, RADIO", "Big one."]
	return s

# ---------------------------------------------------------------- building the stop
## Where the survivor steps down from the engine.
static func step() -> Vector3: var e := G.train.path.at(G.station.L.track.stop - G.train.offsets[0]); return Transform3D(Basis(Vector3.UP, atan2(-e[1].x, -e[1].z)), e[0]) * Vector3(-5.6, 0, 3.4)
## Nobody waits right where the survivor lands: anything too close starts somewhere else.
static func clear_step(r: float) -> void:
	var near := Zombie.all.filter(func(z): return G.flat_dist(z.global_position, step()) < r)
	if near.is_empty(): return
	var to := ground(4, 8.0, 1.0, true, 6.0, 99.0, 18.0)
	if to.is_empty(): return
	for i in near.size():
		var p: Vector3 = to[i % to.size()] + Vector3(rng.randf_range(-1.5, 1.5), 0, rng.randf_range(-1.5, 1.5)); near[i].global_position = G.station.snap(p); near[i].home = to[i % to.size()]
static func _free(sp: PhysicsDirectSpaceState3D, p: Vector3, r: float) -> bool:
	var q := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = r; q.shape = s; q.collision_mask = G.OBSTACLE | G.TRAIN; q.transform = Transform3D(Basis(), p + Vector3.UP * (r + 0.2))
	return sp.intersect_shape(q, 1).is_empty()
static func _track_d(p: Vector3) -> float:
	var best := INF; var pts: PackedVector3Array = G.station.track_points()
	for i in pts.size() - 1: best = minf(best, G.flat_dist(Geometry3D.get_closest_point_to_segment(G.flat(p), G.flat(pts[i]), G.flat(pts[i + 1])), p))
	return best
## Random open ground: inside the bounds, clear of buildings, off the track, away from where the player steps off and from each other.
static func ground(count: int, sep: float, clear: float, near_nav := true, from_train := 12.0, reach := 99.0, off := 0.0) -> PackedVector3Array:
	var st := G.station; var b: Rect2 = st.bounds; var sp := st.get_world_3d().direct_space_state; var out := PackedVector3Array(); var yard := st.snap(st.yard)
	for i in 400:
		if out.size() >= count: break
		var p := Vector3(rng.randf_range(b.position.x + 3, b.end.x - 3), 0, rng.randf_range(b.position.y + 3, b.end.y - 3))
		if near_nav:
			var q := st.snap(p)
			if G.flat_dist(q, p) > 0.4: continue
			p = q
		else: p.y = G.ground_y(st.get_world_3d(), p + Vector3.UP * 2)
		if _track_d(p) < from_train or G.flat_dist(p, yard) < 7.0 or G.flat_dist(p, yard) > reach or G.flat_dist(p, step()) < off or not _free(sp, p, clear): continue
		var ok := true
		for o in out: if G.flat_dist(o, p) < sep: ok = false; break
		if ok and near_nav: ok = G.flat_dist(st.reachable(p), p) < 0.5
		if ok: out.append(p)
	return out

## Cover and clutter for this visit, put down before the ground's walkable map is built so the infected path around it.
const KITS := [
	[["PH2_CoveredCar", 4.4, true], ["PH2_Tyre", 0.8, false, Vector3(2.6, 0, 1.2)], ["PH2_TrashBag", 0.7, false, Vector3(-2.4, 0, -1)]],
	[["Container", 6.0, true], ["PH_Barrel_01", -1.0, true, Vector3(0, 0, 2.2), "boom"], ["PH2_Crate", 1.1, true, Vector3(2.6, 0, 2.0)]],
	[["Sandbags", 2.6, true, Vector3(0, 0, 1.6)], ["Sandbags", 2.6, true, Vector3(1.6, 0, 0), PI / 2], ["Sandbags", 2.6, true, Vector3(0, 0, -1.6)], ["PH2_AmmoBox", 0.7, false, Vector3(-0.2, 0, 0)]],
	[["Tent", 3.6, true], ["PH2_MilCrate", 1.2, true, Vector3(2.4, 0, -1.0)], ["PH2_Crate", 1.0, true, Vector3(2.5, 0, 0.4)]],
	[["LumberStack", 4.2, true], ["PH2_Propane", -1.0, true, Vector3(2.8, 0, 0.6), "boom"]],
	[["PH_Barrel_01", -1.0, true, Vector3.ZERO, "boom"], ["PH_Barrel_01", -1.0, true, Vector3(0.8, 0, 0.3), "boom"], ["PH2_Propane", -1.0, true, Vector3(0.3, 0, -0.9), "boom"]],
	[["Rubble", 3.4, true], ["PH2_WheelRim", 0.6, false, Vector3(2.0, 0, 0.5)]],
	[["PH2_Cart", 2.4, true], ["PH2_HandTruck", 1.2, false, Vector3(-1.8, 0, 0.6)], ["PH2_TrashCan", 0.7, true, Vector3(1.6, 0, -1.0)]]]
static var dressed: Array[Node3D] = []
static func dress() -> void:
	for d in dressed: if is_instance_valid(d): d.queue_free()
	dressed.clear(); rng.seed = seed_ + stop * 7919 + 1
	for p in ground(6 + mini(stop / 2, 6), 9.0, 2.6, false, 6.5):
		var root := Node3D.new(); root.name = "Kit"; G.station.add_child(root); root.position = p; root.rotation.y = rng.randf() * TAU; dressed.append(root)
		for e in KITS[rng.randi() % KITS.size()]:
			var off: Vector3 = e[3] if e.size() > 3 else Vector3.ZERO; var rot: float = e[4] if e.size() > 4 and e[4] is float else rng.randf_range(-0.3, 0.3)
			var hot: bool = e.size() > 4 and e[4] is String; var m := Models.place(e[0], root, off, rot, e[1], false, Vector3(1.5, 0.32, 0.22) if hot else Vector3(0.46, 0.41, 0.32) if e[0] in ["Sandbags", "Tent"] else null); var a := m.get_aabb(); var sc := m.basis.get_scale()
			if e[2]:
				var body := Models.box_body(root, a.size * sc, off + Basis(Vector3.UP, rot) * (a.get_center() * sc), Vector3(0, rot, 0), G.OBSTACLE)
				if hot: body.set_meta("boom", m)
## Kit pieces marked "boom" are fuel drums: a bullet sets them off.
static func blow(body: Node) -> void:
	if not body.has_meta("boom") or body.has_meta("gone"): return
	body.set_meta("gone", true); Feats.add("drums"); var c: Vector3 = body.global_position + Vector3.UP * 0.6; var m = body.get_meta("boom")
	if is_instance_valid(m): m.visible = false
	body.collision_layer = 0; Fx.explosion(c, 3.6, Color(1, 0.75, 0.4)); Fx.fire(G.run, c - Vector3.UP * 0.6, 1.2, true); Sfx.play("explode", c, 1.0); G.cam.shake(0.6); Zombie.noise(c, 30)
	for z in Zombie.all.duplicate():
		var d := G.flat_dist(z.global_position, c)
		if d < 5.0: z.hit(300.0 * (1.0 - d / 6.5), z.aim_point(), z.global_position - c, false, 3.0, true, true)
	var pd := G.flat_dist(G.player.global_position, c)
	if pd < 4.0: G.player.hurt(30.0 * (1.0 - pd / 5.0), G.flat(G.player.global_position - c), 8.0)

## A finished stop: keep the train's condition, add to the score, move on.
static func cleared(m: Mission) -> void:
	kills += m.kills; heads += m.heads; cars = G.train.cars.map(func(c): return clampf(c.hp / c.max_hp, 0.4, 1.0) if not c.dead else 0.4)
	score += 1000 + 250 * stop + m.kills * 10 + m.heads * 5 + roundi(500 * G.train.hp() / G.train.max_hp()) + (1500 if def.boss else 0); stop += 1
	for i in cars.size(): cars[i] = minf(1.0, cars[i] + 0.3)      # the crew patches what it can on the way
	if score > int(Save.d.best.get("score", 0)): Save.d.best.score = score; Save.d.best.stop = stop; Save.d.best.kills = kills
	Feats.top("far", stop); keep(true)
static func offer() -> Array:
	var o := PERKS.keys().filter(func(p): return n(p) < (1 if p in ONCE else 3)); rng.seed = seed_ + stop * 7919 + 2      # the same three however often the screen is opened
	var out := []
	while out.size() < 3 and not o.is_empty(): var p: String = o[rng.randi() % o.size()]; o.erase(p); out.append(p)
	return out
static func take(p: String) -> void:
	perks[p] = n(p) + 1
	match p:
		"patch":
			for i in cars.size(): cars[i] = 1.0
		"medpack": Save.d.medkits += 2
