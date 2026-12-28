class_name Director extends Node
## Decides when the infected come. It follows the published rules of Left 4 Dead's director: measure how hard-pressed the
## player is, build up until that peaks, hold for a few seconds, then hold everything back until the player has had a rest.
## Underneath sits a slow skill rank (after Resident Evil 4) that leans on players who do well and eases off those who struggle.
signal cleared(w: int)
enum Ph { BUILD, PEAK, FADE, RELAX }
static var MAX_ALIVE := 20 if OS.has_feature("mobile") else 26
var calm := 0.0; var diff := 1.0; var ambient := false; var wave := 0; var active := false
var boss := false; var queue: Array[String] = []; var _amb := 4.0; var _sp := 0.0
var stress := 0.0; var ph := Ph.BUILD; var _pt := 0.0; var peaks := 0; var engaged := 0
var rank := 1.0; var _mob := 50.0; var _gap := 0.0; var _burst := 0; var _from := Vector3.ZERO; var _think := 0.0; var _tired := 0.0; var _top := 0.0; var _more := true; var _surge := false

func _ready() -> void: rank = clampf(float(Save.d.rank), 0.7, 1.6)

# ---------------------------------------------------------------- how the player is doing
func feel(a: float) -> void: stress = minf(stress + a, 1.0); _top = maxf(_top, stress)
func hurt(a: float, share: float) -> void: feel(share * 1.8); judge(-share * 0.16); _tired += a
func killed(z: Zombie, head: bool) -> void:
	feel((0.22 if z.big else 0.12) / maxf(1.0, G.flat_dist(z.global_position, G.player.global_position) / 4.0))
	judge(0.005 if head else 0.0025)
func judge(a: float) -> void: rank = clampf(rank + a, 0.7, 1.6)
func _pace(dt: float) -> void:
	_think -= dt
	if _think <= 0:
		_think = 0.25; engaged = 0
		for z in Zombie.all: if (z.target is Player or z.horde) and z.state in [Zombie.S.CHASE, Zombie.S.ATTACK] and G.flat_dist(z.global_position, G.player.global_position) < 9.0: engaged += 1
	if engaged == 0: stress = move_toward(stress, 0, dt * 0.05)      # no calming down while something is on you
	elif engaged < 3: stress = move_toward(stress, 0, dt * 0.01)
	_pt += dt
	match ph:
		Ph.BUILD: if stress >= 0.85: _phase(Ph.PEAK); peaks += 1
		Ph.PEAK: if _pt > 4.0: _phase(Ph.FADE)
		Ph.FADE: if stress < 0.5 or _pt > (9.0 if active else 25.0): _phase(Ph.RELAX)
		Ph.RELAX: if _pt > (5.0 if active else 22.0) / rank: _phase(Ph.BUILD)
func _phase(p: Ph) -> void: ph = p; _pt = 0.0
func holding() -> bool: return ph == Ph.FADE or ph == Ph.RELAX

# ---------------------------------------------------------------- putting them in the world
func spawn(kind: String, pos: Vector3, horde: bool) -> Zombie:
	var z := Zombie.new(); z.setup(kind, G.station.reachable(pos), diff, horde); z.wave = wave if horde else 0; G.run.add_child(z)
	if horde: z.after_you = _surge or randf() < 0.12 + 0.34 * rank and not z.big; z.alert()
	return z
func rnd(r: float) -> Vector3: var a := randf() * TAU; return Vector3(cos(a), 0, sin(a)) * sqrt(randf()) * r
## A pack drifts along behind its leader and hears about it when one of them finds something.
func pack(kinds: Array, c: Vector3, home := Vector3.INF, hunting := false) -> Array[Zombie]:
	var l: Zombie = null; var o: Array[Zombie] = []
	for k in kinds:
		if Zombie.all.size() >= MAX_ALIVE + 8: break      # the map never fills past what a phone can draw; later stops are tougher, not fuller
		var z := spawn(k, c + rnd(3.5), false); o.append(z)
		if l == null: l = z; z.home = home if home != Vector3.INF else z.home
		else: z.leader = l; z.home = l.home
		if hunting: z.hunt = true; z.alert()
	return o
func group(c: Vector3, n: int, extra := "") -> void:
	var k := []
	for i in n: k.append("runner" if randf() < 0.15 * diff else "walker")
	if extra != "": k.append(extra)
	pack(k, c)
func horde_left() -> int:
	var n := queue.size()
	for z in Zombie.all: if z.horde: n += 1
	return n
func start(w: int) -> void:
	wave = w; active = true; queue.clear(); var small: Array[String] = []; var big: Array[String] = []; var k := minf(diff, 2.2 + (diff - 2.2) * 0.25) * lerpf(1.0, rank, 0.5) if diff > 2.2 else diff * lerpf(1.0, rank, 0.5)
	for i in roundi((6 + w * 4) * k): small.append("walker")
	for i in roundi((1 + w * 3) * k): small.append("runner")
	if w >= 2: big.append_array(["spitter", "exploder"])
	if w >= 2 and diff > 1.3: big.append("spitter")
	if w >= 3: big.append_array(["exploder", "screamer", "brute"])
	if w >= 3 and diff > 1.6: big.append("brute")
	if Run.has("bloodmoon"): for i in roundi((1 + w * 3) * k): small.append("runner")
	if Run.has("swarm"): for i in roundi((4 + w * 3) * k): small.append("walker")
	if Run.has("armored"): big.append("brute")
	if Run.has("toxic"): big.append_array(["spitter", "exploder"])
	if Run.has("screamers"): big.append("screamer")
	if Run.on and diff > 2.0: big.append("brute")
	small.shuffle(); var half := small.size() / 2
	queue.append_array(small.slice(0, half)); var rest := small.slice(half) + big; rest.shuffle(); queue.append_array(rest)
	if w >= 3 and boss: queue.insert(queue.size() / 3, "boss")
	_sp = 1.5; _burst = 0; _top = 0.0; _more = true; _surge = false; Sfx.intensity = 1.0; _phase(Ph.BUILD); stress *= 0.5
func stop() -> void: active = false; ambient = false; queue.clear(); Save.d.rank = rank
func reinforce(near: Vector3) -> void:
	for i in roundi(3 * diff):
		if Zombie.all.size() < MAX_ALIVE + 4: var z := spawn("runner" if randf() < 0.4 else "walker", far(near, 14), false); z.hunt = true; z.alert()
## A way in that is away from the player, out of the picture and, if asked, at their back.
func far(around: Vector3, min_d: float, behind := false) -> Vector3:
	var best := Vector3.ZERO; var bs := -INF; var p0 := G.player.global_position; var goal = G.mission.waypoint if G.mission else null; var ahead := G.flat(goal - p0).normalized() if goal != null else Vector3.ZERO
	for i in 8:
		var p: Vector3 = G.station.spawns[randi() % G.station.spawns.size()]
		var s := (100.0 if p.distance_to(p0) > min_d else 0.0) - p.distance_to(around) * 0.5 + randf() * 10 - (40.0 if G.cam.camera.is_position_in_frustum(p + Vector3.UP) else 0.0)
		if behind: s -= 25.0 * G.flat(p - p0).normalized().dot(ahead)
		if s > bs: bs = s; best = p
	return best + rnd(2.5)
func _wave_point() -> Vector3:
	var f := G.train.cars[0].global_position; var b := G.train.cars[-1].global_position; var mid := (f + b) / 2
	var pat := 0 if wave == 1 else randi() % 2 if wave == 2 else randi() % 4
	var aim: Vector3 = [f + Vector3(-8, 0, -20), b + Vector3(-8, 0, 20), mid + Vector3(30, 0, 0), mid + Vector3(-34, 0, 0)][pat]
	var best := G.station.spawns[0]; var bd := INF
	for p in G.station.spawns:
		var d := p.distance_to(aim) + randf() * 14 + (100.0 if p.distance_to(G.player.global_position) < 12 else 0.0) + (12.0 if G.cam.camera.is_position_in_frustum(p + Vector3.UP) else 0.0)
		if d < bd: bd = d; best = p
	return best
func _physics_process(dt: float) -> void:
	if not G.playing(): return
	_pace(dt)
	if active: _wave(dt)
	elif ambient: _explore(dt)

## A wave arrives in pushes from one side at a time. When the player is at the limit the next push waits; the boss never does.
func _wave(dt: float) -> void:
	_sp -= dt
	if not queue.is_empty() and _sp <= 0 and Zombie.all.size() < MAX_ALIVE and (not holding() or queue[0] == "boss" or horde_left() - queue.size() < 3):
		if _burst <= 0: _burst = randi_range(3, 4 + wave); _from = _wave_point()
		_burst -= 1; _sp = 0.35 if _burst > 0 else lerpf(4.6, 2.9, (wave - 1) / 2.0) / sqrt(diff) / rank * lerpf(0.4, 1.0, clampf(_top / 0.6, 0, 1))      # coasting? the next push comes sooner
		var k: String = queue.pop_front(); var bz := spawn(k, _from + rnd(2.6), true)
		if k == "boss": G.mission.boss = bz; G.mission.once("boss"); G.hud.banner("THE STOKER", Hud.RED, 3.0); Sfx.ui("scream", 0.8); G.cam.shake(0.5)
	if queue.is_empty() and _more and horde_left() <= 4:      # never came close to trouble: one last surge, straight at the player
		_more = false
		if _top < 0.75 and rank > 1.02:
			for i in roundi((2 + 2 * wave) * rank): queue.append("runner" if randf() < 0.45 else "walker")
			_sp = 2.0; _burst = 0; _top = 0.0; Sfx.ui("horde", 0.6); G.hud.toast("ANOTHER SURGE IS COMING FOR YOU", Hud.RED, "person"); G.cam.shake(0.2); _surge = true
	if queue.is_empty() and horde_left() == 0:
		active = false; _surge = false; Sfx.intensity = 0.3; G.main.hit_stop(0.22, 0.25); Sfx.ui("clear", 0.7); judge(0.03 if _tired < G.player.max_hp * 0.4 else -0.02); _tired = 0; _phase(Ph.RELAX); _mob = randf_range(45, 75); cleared.emit(wave)

## Between waves: small packs wander in, and now and then a hunting mob comes, three times out of four from behind.
## The longer since the last mob, the bigger it is. While the player recovers, nothing new comes at all.
func _explore(dt: float) -> void:
	Sfx.intensity = clampf(maxf(engaged / 5.0, stress * 0.8), 0, 1); calm -= dt
	if calm > 0: return
	_gap += dt
	if holding(): return
	_amb -= dt; _mob -= dt; var cap := roundi(12 * diff * rank)
	if _amb <= 0:
		_amb = randf_range(13, 22) / diff / rank
		if Zombie.all.size() < cap:
			var k := []; for i in randi_range(1, 3): k.append("runner" if randf() < 0.2 else "walker")
			pack(k, far(G.player.global_position, 22), G.player.global_position + rnd(13))
	if _mob <= 0:
		_mob = randf_range(50, 85) / rank / (2.0 if Run.has("hunted") else 1.0); var n := roundi(clampf(_gap / 16.0, 3, 8) * lerpf(1.0, diff * rank, 0.6)); _gap = 0; var k := []
		for i in n: if Zombie.all.size() + k.size() < MAX_ALIVE: k.append("runner" if randf() < 0.3 else "walker")
		if not k.is_empty(): pack(k, far(G.player.global_position, 20, randf() < 0.75), Vector3.INF, true); Sfx.ui("horde", 0.45); G.hud.toast("A PACK HAS FOUND YOUR TRAIL", Hud.RED, "person")
