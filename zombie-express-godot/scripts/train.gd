class_name Train extends Node3D
## Locomotive, tank car, boxcar, workshop and turret car on the main line. Front of every car is its local -Z.
const CONSIST := [["ArmoredLocomotive", "ENGINE", 13.6, 1000.0], ["TankCar", "FUEL TENDER", 12.1, 380.0], ["Boxcar", "STORAGE", 12.1, 420.0], ["WorkshopCar", "WORKSHOP", 12.1, 360.0], ["TurretCar", "TURRET CAR", 12.1, 450.0]]
const FUEL_NEEDED := 3
var path: TrackPath; var cars: Array[Car] = []; var offsets := PackedFloat32Array()
var distance := 0.0; var speed := 0.0; var target_speed := 0.0
var fuel := 0; var pressure := 0.0; var running := false; var last_hurt := -10.0
var turret_on := false; var _chuff := 0.0
var _chimney: GPUParticles3D; var _lamp: SpotLight3D; var _beam: Fx.Beam
var _wheels: Array = []; var _small: Array = []; var _sides: Array = []; var _metres := 0.0; var _k := 1.0
var _head: Node3D; var _muzzle: Node3D; var _tt: Zombie; var _tcd := 0.0; var _tre := 0.0
var _extras: Array[Node] = []

class Car extends Node3D:
	var kind := ""; var hp := 1.0; var max_hp := 1.0; var length := 12.0; var half := Vector3(1.5, 2, 6); var smoke: GPUParticles3D; var dead := false; var hurt := 0.0; var under := 0.0
	func closest(p: Vector3) -> Vector3:
		var l := to_local(p); return to_global(Vector3(clampf(l.x, -half.x, half.x), 0, clampf(l.z, -half.z, half.z)))
	func damage(a: float, at := Vector3.INF) -> void:
		if dead or not G.playing(): return
		a = a * Save.ease([0.7, 1.0, 1.2]) * (1.0 - 0.15 * Save.d.armor) / Run.k("plate", 0.25); hp = maxf(0, hp - a); hurt = 0.25; under = 2.5; G.director.judge(-0.00022 * a); G.train.last_hurt = Time.get_ticks_msec() / 1000.0
		if at != Vector3.INF: Fx.spark(Vector3(at.x, global_position.y + 1.2, at.z), (at - global_position).normalized(), 4)
		if hp < max_hp * 0.5 and smoke == null: smoke = Fx.smoke_col(self, Vector3(0, 3, 0), 0.9, Color(0.03, 0.03, 0.03, 0.8), 6.0, 30, 4.0)
		if hp <= 0:
			dead = true; Fx.fire(self, Vector3(0, 2.4, 0), 2.2); Fx.explosion(global_position + Vector3.UP * 2, 3.0); Sfx.play("explode", global_position, 1.0); G.cam.shake(0.6); G.hud.toast(kind + " DESTROYED!", Hud.RED)
	func repair(a: float) -> void:
		hp = minf(max_hp, hp + a); Fx.spark(global_position + Vector3(-1.8, 1.4, 0), Vector3.LEFT, 12)
		if hp > max_hp * 0.5 and smoke: smoke.queue_free(); smoke = null

func _ready() -> void:
	path = TrackPath.new(G.station.track_points())
	var off := 0.0
	for i in CONSIST.size():
		var c: Array = CONSIST[i]; var car := Car.new(); car.kind = c[1]; car.length = c[2]; car.max_hp = c[3]; car.hp = c[3]; add_child(car); cars.append(car)
		var m: Node3D
		if i == 0 or i == 4: m = Models.tree(c[0], car, Vector3(0, 0.45, 0), 0.0, c[2])
		else: m = Models.place(c[0], car, Vector3(0, 0.45, 0), 0.0, c[2])
		car.half = Vector3(1.5, 2, c[2] / 2 - 0.3)
		Models.box_body(car, Vector3(3.0, 3.6, c[2] - 0.5), Vector3(0, 1.9, 0), Vector3.ZERO, G.TRAIN)
		if i > 0: off += CONSIST[i - 1][2] / 2 + c[2] / 2 + 0.25
		offsets.append(CONSIST[0][2] / 2 + off)
		if i == 0: _engine(car, m)
		if i == 4: _head = m.find_child("TurretHead", true, false); _muzzle = m.find_child("Muzzle", true, false)
	upgrades(); place()

func _engine(car: Car, m: Node3D) -> void:
	var b: Node3D = m.find_child("Body", true, false)
	_k = b.global_basis.get_scale().y
	for n in b.get_children():
		if n.name.begins_with("Wheel_"): _wheels.append(n)
		elif n.name.begins_with("SmallWheel_"): _small.append(n)
	var centre: Vector3 = b.get_node("Wheel_1").position
	for id in ["L", "R"]:
		var s := {"c": b.get_node("SideRod_" + id), "m": b.get_node("MainRod_" + id), "x": b.get_node("Crosshead_" + id)}
		s.c0 = s.c.position; s.m0 = s.m.position; s.x0 = s.x.position
		var pin: Vector3 = s.c0 - centre; s.r = Vector2(pin.y, pin.z).length(); s.ph = atan2(pin.y, -pin.z)
		var rod: Vector3 = s.x0 - s.m0; s.l = Vector2(rod.y, rod.z).length(); s.h = s.x0.y - centre.y; s.t0 = atan2(rod.y, -rod.z); _sides.append(s)
	_chimney = Fx.smoke_col(b.get_node("Chimney"), Vector3.ZERO, 1.15, Color(0.11, 0.11, 0.115, 0.62), 8.0, 110, 6.0)
	var h: Node3D = b.get_node("Headlight")
	_lamp = SpotLight3D.new(); _lamp.spot_range = 34; _lamp.spot_angle = 30; _lamp.light_color = Color(1, 0.85, 0.6); _lamp.light_energy = 10; _lamp.rotation.x = -0.22; _lamp.spot_attenuation = 0.8; h.add_child(_lamp)
	_beam = Fx.beam(_lamp, 12.0, 5.5, Color(1.0, 0.78, 0.48, 0.3))
	var gl := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.5, 1.5); q.material = Mats.card(Fx.dot_tex(2.2), Color(2.4, 1.7, 0.9, 0.8), true); q.material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; gl.mesh = q; h.add_child(gl); gl.position.z = -0.5
	for s in [-1, 1]: Fx.smoke_col(car, Vector3(1.4 * s, 0.8, -4.75), 0.3, Color(0.5, 0.5, 0.48, 0.3), 0.8, 16, 2.2)

func place() -> void:
	for i in cars.size():
		var e := path.at(distance - offsets[i]); cars[i].position = e[0]; cars[i].rotation.y = atan2(-e[1].x, -e[1].z)

func _process(dt: float) -> void:
	speed = move_toward(speed, target_speed, (2.2 if target_speed > speed else 4.5) * dt)
	if speed > 0: distance = minf(distance + speed * dt, path.length); place(); _roll(speed * dt)
	_chimney.amount_ratio = 1.0 if running else 0.5
	_lamp.light_energy = 14.0 if running else 7.0
	Sfx.engine(clampf(speed / 16.0 + pressure * 0.3, 0, 1), running and not get_tree().paused)
	if speed > 0.4:
		_chuff += speed * dt
		if _chuff > 1.23:      # four beats to every turn of the drivers
			_chuff = 0; Sfx.play("chuff", cars[0].global_position, clampf(1.1 - speed * 0.02, 0.6, 1.0), 0.05); var cp := _chimney.global_position; for i in 3: Fx.I.puff.emit_particle(Transform3D(Basis().scaled(Vector3.ONE * 2.2), cp + Fx._rnd(0.1)), Vector3.UP * 5.0 + Fx._rnd(0.7), Color(0.12, 0.12, 0.125, 0.9), Color(), Fx.FL | GPUParticles3D.EMIT_FLAG_ROTATION_SCALE)
	for c in cars: c.hurt = maxf(0, c.hurt - dt); c.under = maxf(0, c.under - dt)
	if turret_on and G.playing() and not cars[4].dead and not Run.has("jammed"): _turret(dt)

func _roll(m: float) -> void:
	_metres = fmod(_metres + m / _k, TAU * 0.78 * 7.0); var turn := _metres / 0.78
	for w in _wheels: w.rotation.x = -turn
	for w in _small: w.rotation.x = -_metres / 0.42
	for s in _sides:
		var a: float = s.ph - turn; var up: float = s.r * sin(a); var ahead: float = s.r * cos(a); var up0: float = s.r * sin(s.ph); var ahead0: float = s.r * cos(s.ph)
		var mv := Vector3(0, up - up0, -(ahead - ahead0)); s.c.position = s.c0 + mv; s.m.position = s.m0 + mv
		var rise: float = s.h - up; var reach := sqrt(maxf(0, s.l * s.l - rise * rise)); var rise0: float = s.h - up0; var reach0 := sqrt(maxf(0, s.l * s.l - rise0 * rise0))
		s.m.rotation.x = atan2(rise, reach) - s.t0; s.x.position = s.x0 + Vector3(0, 0, -(ahead + reach - ahead0 - reach0))

func _turret(dt: float) -> void:
	_tre -= dt; var lv: int = Save.d.turret
	if lv <= 0 or _head == null: return
	if _tre <= 0 or not is_instance_valid(_tt) or not _tt.alive():
		_tre = 0.4; _tt = null; var bd := 18.0 + lv * 3.0
		for z in Zombie.all:
			var d := z.global_position.distance_to(_head.global_position)
			if z.alive() and d < bd: bd = d; _tt = z
	if _tt == null: return
	var mz := _muzzle.global_position; var aim := _tt.aim_point()
	var ang := G.flat(mz - _head.global_position).signed_angle_to(G.flat(aim - _head.global_position), Vector3.UP)
	_head.global_rotate(Vector3.UP, clampf(ang, -4.5 * dt, 4.5 * dt)); _tcd -= dt
	if absf(ang) < 0.14 and _tcd <= 0:
		_tcd = 1.0 / (3.5 + lv * 1.5) / Run.k("turret", 0.4); var dir := (aim - mz).normalized()
		Fx.muzzle(mz, dir, 1.1); Fx.tracer(mz, aim, 0.05); Sfx.play("turret", mz, 0.5); _tt.hit((9.0 + lv * 5.0) * (1 + 0.25 * Save.sk("gunnery")), aim, dir, false, 0.3, false)

func hp() -> float:
	var s := 0.0
	for c in cars: s += c.hp
	return s
func max_hp() -> float:
	var s := 0.0
	for c in cars: s += c.max_hp
	return s
func closest_car(p: Vector3, bias := PackedFloat32Array()) -> Car:
	var best: Car = null; var bd := INF
	for i in cars.size():
		var c := cars[i]
		if c.dead: continue
		var d := G.flat_dist(c.closest(p), p) + (bias[i] if not bias.is_empty() else 0.0)
		if d < bd: bd = d; best = c
	return best
## Spot beside a car on the yard side, where the camera can see it.
func side(i: int, along := 0.0, out := 2.6) -> Vector3: return cars[i].to_global(Vector3(-out, 0, -along))

## Every upgrade shows on the train.
func upgrades() -> void:
	for e in _extras: e.queue_free()
	_extras.clear()
	var plate := Mats.ze("RustAccent"); var steel := Mats.ze("Steel"); var d: Dictionary = Save.d
	for c in cars:
		for l in d.armor:
			for s in [-1, 1]:
				var z: float = -c.length * 0.32 + l * c.length * 0.32
				_box(c, Vector3(s * 1.62, 1.5 + (l % 2) * 0.35, z), Vector3(0.08, 0.85, c.length * 0.28), plate); _box(c, Vector3(s * 1.67, 1.88 + (l % 2) * 0.35, z), Vector3(0.05, 0.07, c.length * 0.27), steel)
	if d.armor >= 2:
		for i in 5: _box(cars[0], Vector3(-1.0 + i * 0.5, 1.0, -cars[0].length / 2 - 0.3), Vector3(0.1, 0.1, 0.9), steel)
	for i in d.engine: _box(cars[0], Vector3(-0.8 + i * 0.8, 2.6, -cars[0].length / 2 + 1.1), Vector3(0.25, 0.25, 0.2), Mats.ze("Lamp"))
	for i in d.storage * 2: _extras.append(Models.place("PH_old_military_crate", cars[3], Vector3(0.7, 1.35 + (i / 2) * 0.16, -3.6 + (i % 2) * 1.1), PI / 2, 0.95))
func _box(p: Node3D, pos: Vector3, size: Vector3, m: Material) -> void:
	var mi := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = size; b.material = m; mi.mesh = b; mi.position = pos; p.add_child(mi); _extras.append(mi)
