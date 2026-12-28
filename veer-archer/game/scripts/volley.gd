class_name Volley extends Finish
## The great shot: he leaps, draws towards the sky, one arrow of light opens the clouds, and a storm of arrows falls on the enemies. The last one is an arrow of light as big as a tree.
const WIDE := 4.6; const TALL := 10.5; const SAFE := 3.0; const MANY := 420
var place: Vector3; var sky: MeshInstance3D; var rainy: MultiMeshInstance3D; var trail: MultiMeshInstance3D; var splash: MultiMeshInstance3D; var drops := []; var rain_t := -1.0; var ticks := 0; var light: OmniLight3D; var day := {}; var lost := 0.0
static var UPDRAW := P(0.0, Vector3(0, 1, -0.12), Vector3(0, 0.95, 0.55), 1.0, 1.0, Vector3(0.16, -0.25, 0.9), Vector3(0, -0.98, -0.45), Vector3(-0.14, -1, -0.20), Vector3(0, -0.75, -0.7))
static var UPNOCK := P(0.0, Vector3(0, 1, 0.05), Vector3(0, 0.5, 0.85), 0.0, 1.0, Vector3(0.16, -0.35, 0.85), Vector3(0, -0.98, -0.55), Vector3(-0.14, -0.95, 0.05), Vector3(0, -0.7, -0.8))
static var UPSHOT := P(0.0, Vector3(0, 1, -0.20), Vector3(0, 0.95, 0.50), 0.0, 1.0, Vector3(0.18, -0.5, 0.75), Vector3(0, -0.98, -0.35), Vector3(-0.18, -1, -0.30), Vector3(0, -0.8, -0.65))
static var BALL := P(0.0, Vector3(0, 0.8, 0.6), Vector3(0.6, -0.3, 0.6), 0.0, 0.25, Vector3(0.13, 0.35, 0.9), Vector3(0, -0.8, -0.7), Vector3(-0.13, 0.25, 0.9), Vector3(0, -0.8, -0.7))
static var KNEEL := P(-0.34, Vector3(0.0, 1, 0.22), Vector3(0.9, -0.2, 0.5), 0.0, 0.6, Vector3(0.22, -0.25, 0.95), Vector3(0, -1, -0.12), Vector3(-0.16, -0.95, 0.15), Vector3(0, -0.25, -1))
func _ready() -> void: pass
func _process(dt: float) -> void: if rain_t >= 0.0: _fall(dt)
func go() -> void:
	on = true; aim = Vector3.ZERO; darts.clear(); did.clear(); clock = 0.0; near = 1.0; fpp = d.fpp; f = null; move = "volley"; ticks = 0
	d.acting = true; d.blocking = false; d.velocity = Vector3.ZERO; d.combo = -1; d.queued = false; d.charge = 0.0; d.model.position = Vector3.ZERO; p = d.global_position; var m = raid.mark(14.0)
	v = m.global_position - p if m else Vector3(sin(d.model.rotation.y), 0, cos(d.model.rotation.y)) * 5.0; v.y = 0.0; var far := clampf(v.length(), 5.6, 14.0); v = v.normalized(); yaw = atan2(v.x, v.z); side = v.cross(Vector3.UP); place = Ridge.at(p.x + v.x * far, p.z + v.z * far); o = place
	for z in raid.foes: if z.state in ["chase", "blow", "rush", "hit"]: z._calm(0.4)
	from = d.cam.global_transform; fov0 = d.cam.fov; raid.film._film(true); if _open(side) < _open(-side): side = -side
	var e: Environment = raid.lv.env
	if day.is_empty(): day = {"x": e.tonemap_exposure, "s": e.adjustment_saturation, "g": e.glow_intensity}
	var w: Tween = raid.create_tween().set_parallel(); w.tween_property(e, "tonemap_exposure", day.x * 0.44, 0.7); w.tween_property(e, "glow_intensity", maxf(day.g, 0.5), 0.7)
	await _rise(); await _storming(); await _last()
	w = raid.create_tween().set_parallel(); w.tween_property(e, "tonemap_exposure", day.x, 0.9); w.tween_property(e, "glow_intensity", day.g, 0.9); from = d.cam.global_transform; fov0 = d.cam.fov; did.erase("home")
	await shot(0.40, func(t: float): act(p, yaw, 0.0, t, [[0.0, KNEEL], [0.35, STAND]]); home(t, 0.40))
	raid.film._film(false); d.cam.global_transform = d.cam_home(); if fpp: d.yaw = yaw + PI
	d.staff_home(); d.model.transform = Transform3D(Basis(Vector3.UP, yaw), Vector3.ZERO); d.anim.play("Idle", 0.2); d.anim.speed_scale = 1.0; d.acting = false; d.leap = 0.0; d.landing = 0.0; raid.hud.pressed.clear(); raid.hud.look = Vector2.ZERO; Engine.time_scale = 1.0; on = false
func _open(way: Vector3) -> float: # how free the picture is on this side
	var a := place + Vector3.UP * 1.2; var n := 0.0
	for q in [a + way * 7.0 - v * 2.0 + Vector3.UP, a + way * 5.0 - v * 5.0, p + way * 2.6 + v * 1.4 + Vector3.UP]: n += 1.0 if raid.film.sees(q, a if q.distance_to(a) < q.distance_to(p) else p + Vector3.UP * 2.0) else 0.0
	return n
func _rise() -> void: # crouch, leap with a somersault, take an arrow of light, draw towards the sky
	var top := p + Vector3.UP * 2.7; raid.sound("swing")
	await shot(0.24, func(t: float): act(p, yaw, 0.0, t, [[0.0, READY], [0.2, COIL]]); cam(p - v * 0.4 + side * 3.0 + v * 2.2 + Vector3.UP * 0.5, p + Vector3.UP * 1.0, 52.0, 0.30))
	var key := OmniLight3D.new(); key.light_color = Color(1.0, 0.90, 0.75); key.light_energy = 0.0; key.omni_range = 5.0; raid.add_child(key); key.global_position = p + side * 2.2 + v * 2.0 + Vector3.UP * 3.4; raid.create_tween().tween_property(key, "light_energy", 2.6, 0.5) # his face stays readable under dark trees
	raid.sound("vault"); raid.wave_ring(p, 2.4, Color(1.0, 0.85, 0.5, 0.7)); raid.chunks(p, "earth", 6, 3.4, 0.05); raid.dust(p); Wind.around(raid, d, 1.4, 1.1, 0.7); d.shake = 0.12
	await shot(0.50, func(t: float): var u := t / 0.50; act(p.lerp(top, 1.0 - pow(1.0 - u, 2.2)), yaw, smoothstep(0.05, 0.92, u) * TAU, t, [[0.0, COIL], [0.12, BALL], [0.36, BALL], [0.50, UPNOCK]]); cam(p + side * 2.7 + v * 2.3 + Vector3.UP * 0.7, d.global_position + Vector3.UP * 0.95, 52.0, 0.0))
	raid.sound("bowdraw"); raid.sound("rumble"); light = OmniLight3D.new(); light.light_color = Color(1.0, 0.78, 0.42); light.light_energy = 0.0; light.omni_range = 6.5; raid.add_child(light); var motes := _motes(); var orb := _orb()
	await shot(0.95, func(t: float):
		var k := smoothstep(0.0, 0.7, t); act(top + Vector3.UP * (sin(t * 3.0) * 0.05 + t * 0.12), yaw, 0.0, t, [[0.0, UPNOCK], [0.12, UPNOCK], [0.55, UPDRAW]]); var tip_: Vector3 = d.archer.tip() + d.archer.bow.basis.z.normalized() * 0.3; motes.global_position = tip_; orb.global_position = tip_; orb.scale = Vector3.ONE * (0.15 + 0.75 * k + 0.08 * sin(t * 40.0)); light.global_position = tip_ - v * 0.2; light.light_energy = 5.0 * k
		cam(d.global_position + side * lerpf(2.3, 1.75, k) + v * lerpf(1.9, 1.35, k) + Vector3.UP * 0.35, d.global_position + Vector3.UP * lerpf(1.1, 1.45, k), lerpf(50.0, 44.0, k), 0.0))
	motes.emitting = false; motes.get_tree().create_timer(1.0).timeout.connect(motes.queue_free); orb.queue_free()
	# let go: a beam into the sky, the clouds open
	var a0: Vector3 = d.archer.tip(); var eye := place + Vector3.UP * TALL; d.archer.loosed(); raid.sound("bowshot"); raid.sound("blast"); raid.sound("crit"); raid.star(a0, 3.6, Color(1.0, 0.88, 0.55)); raid.sparks(a0, Color(1.0, 0.85, 0.5)); d.shake = 0.35; _ring(a0, (eye - a0).normalized()); var beam := _beam(a0, eye); var sk := _heaven(eye)
	await shot(0.70, func(t: float):
		act(top - Vector3.UP * pow(maxf(t - 0.25, 0.0) / 0.45, 2.0) * 2.0, yaw, 0.0, t, [[0.0, UPSHOT], [0.30, UPSHOT], [0.70, FLOAT]]); light.light_energy = 6.0 * (1.0 - t / 0.7); beam.get_active_material(0).set_shader_parameter("power", 1.6 * (1.0 - smoothstep(0.1, 0.55, t))); sk.set_shader_parameter("open", smoothstep(0.05, 0.6, t))
		if _once("open", t > 0.16): raid.sound("thunder"); raid.star(eye - Vector3.UP * 0.5, 7.0, Color(1.0, 0.86, 0.5))
		cam(p - v * 2.6 + side * 1.6 + Vector3.UP * 0.55, (top + Vector3.UP * 1.0).lerp(eye - Vector3.UP * 1.5, smoothstep(0.0, 0.35, t)), lerpf(58.0, 74.0, smoothstep(0.0, 0.4, t)), 0.0))
	beam.queue_free(); light.queue_free(); key.queue_free()
func _storming() -> void: # hundreds of arrows
	_drops(); rain_t = 0.0; raid.sound("fwoosh"); var on_ground := _ground(p)
	await shot(1.75, func(t: float):
		act(on_ground + Vector3.UP * maxf(0.7 * (1.0 - pow(t / 0.16, 2.0)), 0.0), yaw, 0.0, t, [[0.0, FLOAT], [0.16, COIL], [0.42, KNEEL]]); if _once("down", t > 0.16): raid.dust(on_ground); raid.sound("land")
		for i in 6: if _once("s%d" % i, t > 0.10 + i * 0.27): raid.sound("bowshot")
		if t > 0.30 and ticks < 5 and t > 0.30 + ticks * 0.29: ticks += 1; _hit(6.0, false); raid.sound("arrowhit"); raid.sound("thud"); d.shake = 0.16
		var u := t / 1.75; cam(place + side * lerpf(6.2, 4.3, u) - v * lerpf(3.0, 1.2, u) + Vector3.UP * lerpf(0.8, 1.35, u), place + Vector3.UP * lerpf(3.0, 1.35, u), lerpf(72.0, 58.0, u), 0.0))
func _last() -> void: # the arrow of light
	var eye := place + Vector3.UP * TALL; var spear := _spear(); raid.sound("rumble"); var m: ShaderMaterial = sky.get_active_material(0); m.set_shader_parameter("power", 1.8)
	await shot(0.34, func(t: float): var u := pow(t / 0.34, 1.7); spear.global_position = eye.lerp(place + Vector3.UP * 0.4, u); act(_ground(p), yaw, 0.0, t, [[0.0, KNEEL], [1.0, KNEEL]]); cam(place + side * 6.4 - v * 2.4 + Vector3.UP * 1.0, place + Vector3.UP * lerpf(4.6, 2.0, u), 64.0, 0.0))
	raid.sound("slam"); raid.sound("boom"); raid.sound("blast"); raid.sound("thunder"); d.shake = 0.8; raid.pillar(place, Color(1.0, 0.80, 0.42), 1.5, 14.0, 0.9); raid.pillar(place, Color(1.0, 0.95, 0.80), 0.55, 14.0, 0.7); Blaze.cracks(raid, place, 9.0, 0.3)
	for r in [[9.0, 1.0], [6.0, 1.0], [3.2, 1.0]]: raid.wave_ring(place + Vector3.UP * (9.0 - r[0]) * 0.12, r[0], Color(1.0, 0.80, 0.42, r[1]))
	raid.star(place + Vector3.UP * 1.2, 8.0, Color(1.0, 0.88, 0.55)); raid.flash_light(place + Vector3.UP * 1.5, Color(1.0, 0.8, 0.45), 14.0, 1.0); raid.chunks(place, "earth", 22, 8.0, 0.13); raid.burst(place + Vector3.UP * 0.5, 90, 1.3, 0.13, 13.0, Color(1.0, 0.82, 0.42), -8.0, true); raid.burst(place + Vector3.UP * 0.4, 34, 1.5, 1.7, 7.0, Color(0.52, 0.44, 0.34, 0.6), 0.8); _hit(24.0, true); raid._stop(0.5, 0.22); spear.queue_free()
	for l in raid.get_tree().get_nodes_in_group("loot_pot"): if l.global_position.distance_to(place) < WIDE + 1.0: l.smash()
	var w: Tween = raid.create_tween(); w.tween_interval(0.35); w.tween_method(func(k: float): m.set_shader_parameter("open", k); m.set_shader_parameter("power", k * 1.8), 1.0, 0.0, 0.7); w.tween_callback(sky.queue_free)
	await shot(0.75, func(t: float): act(_ground(p), yaw, 0.0, t, [[0.0, KNEEL], [1.0, KNEEL]]); cam(place + side * (6.4 + t * 1.6) - v * (2.4 + t) + Vector3.UP * (1.0 + t * 0.9), place + Vector3.UP * lerpf(2.0, 1.2, t), 64.0, 0.0))
func _hit(dmg: float, big: bool) -> void:
	var n := 0; raid.striking = false
	for z in raid.foes.duplicate():
		if is_instance_valid(z) and not z.state in ["gone", "enter", "film", "spent"] and Vector2(z.global_position.x - place.x, z.global_position.z - place.z).length() < WIDE + 1.2 + z.girth: z.hurt(dmg * Bag.power(), place if big else z.global_position + Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)), big); n += 1; if z.state != "gone": z.daze(1.3)
	if n > 0: raid._count(n)
# ---- pieces of light
func _put(m: Mesh, mat: Material, at: Vector3) -> MeshInstance3D: var q := MeshInstance3D.new(); q.mesh = m; q.material_override = mat; q.set_surface_override_material(0, mat); q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; raid.add_child(q); q.global_position = at; return q
func _orb() -> MeshInstance3D: var m := QuadMesh.new(); m.size = Vector2.ONE * 0.9; var s: StandardMaterial3D = Raid._soft(true).duplicate(); s.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; s.billboard_keep_scale = true; s.albedo_color = Color(1.0, 0.82, 0.46); s.vertex_color_use_as_albedo = false; return _put(m, s, p)
func _motes() -> CPUParticles3D: # sparks of light run to the point of the arrow
	var q := CPUParticles3D.new(); q.amount = 70; q.lifetime = 0.55; q.local_coords = true; q.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE_SURFACE; q.emission_sphere_radius = 1.7; q.gravity = Vector3.ZERO; q.radial_accel_min = -14.0; q.radial_accel_max = -10.0; q.tangential_accel_min = 3.0; q.tangential_accel_max = 5.0; q.initial_velocity_max = 0.0; q.scale_amount_min = 0.5; q.scale_amount_max = 1.2; var g := Gradient.new(); g.colors = PackedColorArray([Color(1.0, 0.75, 0.35, 0.0), Color(1.0, 0.9, 0.6, 1.0)]); q.color_ramp = g
	var m := QuadMesh.new(); m.size = Vector2.ONE * 0.09; m.material = Raid._soft(true); q.mesh = m; raid.add_child(q); q.emitting = true; return q
func _ring(at: Vector3, way: Vector3) -> void: # a ring of air where the arrow breaks through
	for i in 3: var m := TorusMesh.new(); m.inner_radius = 0.90; m.outer_radius = 1.0; m.rings = 40; m.ring_segments = 5; var s := Raid.light_mat(Color(1.0, 0.86, 0.55, 0.7)); var q := _put(m, s, at + way * i * 1.1); q.global_basis = Basis(Quaternion(Vector3.UP, way)).scaled(Vector3.ONE * 0.1); var w: Tween = raid.create_tween().set_parallel(); w.tween_property(q, "scale", Vector3.ONE * (2.4 - i * 0.6), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC); w.tween_property(s, "albedo_color:a", 0.0, 0.5); w.chain().tween_callback(q.queue_free)
func _beam(a: Vector3, b: Vector3) -> MeshInstance3D:
	var m := CylinderMesh.new(); m.top_radius = 0.30; m.bottom_radius = 0.16; m.height = a.distance_to(b); m.cap_top = false; m.cap_bottom = false; m.radial_segments = 16; m.rings = 1; var s := ShaderMaterial.new(); s.shader = load("res://shaders/lance.gdshader"); s.set_shader_parameter("tone", Color(1.0, 0.82, 0.46)); var q := _put(m, s, (a + b) * 0.5); q.global_basis = Basis(Quaternion(Vector3.UP, (b - a).normalized())); return q
func _spear() -> MeshInstance3D: # head down, a long tail of light
	var m := CylinderMesh.new(); m.top_radius = 0.75; m.bottom_radius = 0.0; m.height = 7.0; m.cap_top = false; m.cap_bottom = false; m.radial_segments = 20; m.rings = 1; var s := ShaderMaterial.new(); s.shader = load("res://shaders/lance.gdshader"); s.set_shader_parameter("tone", Color(1.0, 0.86, 0.55)); s.set_shader_parameter("power", 1.8); s.set_shader_parameter("tail", 1.0); var q := _put(m, s, place + Vector3.UP * TALL)
	var g: Node3D = load("res://assets/loot/arrow.glb").instantiate(); q.add_child(g); g.scale = Vector3.ONE * 5.0; g.rotation.x = PI / 2; g.position.y = 0.6; return q
func _heaven(at: Vector3) -> ShaderMaterial:
	var m := PlaneMesh.new(); m.size = Vector2.ONE * 24.0; var s := ShaderMaterial.new(); s.shader = load("res://shaders/vortex.gdshader"); sky = _put(m, s, at); return s
func _many(m: Mesh, n: int, tint: bool) -> MultiMeshInstance3D:
	var q := MultiMeshInstance3D.new(); var x := MultiMesh.new(); x.transform_format = MultiMesh.TRANSFORM_3D; x.use_colors = tint; x.mesh = m; x.instance_count = n; q.multimesh = x; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.custom_aabb = AABB(Vector3(-12, -4, -12), Vector3(24, 24, 24)); raid.add_child(q); q.global_position = place; for i in n: x.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO)); if tint: x.set_instance_color(i, Color(0, 0, 0, 0))
	return q
func _drops() -> void:
	drops.clear(); var g: Node3D = load("res://assets/loot/arrow.glb").instantiate(); var am: Mesh = (g.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).mesh if not g is MeshInstance3D else (g as MeshInstance3D).mesh; g.free(); rainy = _many(am, MANY, false)
	var t := CylinderMesh.new(); t.top_radius = 0.013; t.bottom_radius = 0.0; t.height = 1.0; t.radial_segments = 5; t.rings = 1; t.cap_top = false; t.cap_bottom = false; var tm := Raid.light_mat(Color(1.0, 0.78, 0.40, 0.9)); tm.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; tm.distance_fade_min_distance = 1.5; tm.distance_fade_max_distance = 3.5; t.material = tm; trail = _many(t, MANY, false)
	var r := QuadMesh.new(); r.size = Vector2.ONE; r.orientation = PlaneMesh.FACE_Y; var s := Raid.light_mat(Color.WHITE); s.vertex_color_use_as_albedo = true; var x := GradientTexture2D.new(); x.fill = GradientTexture2D.FILL_RADIAL; x.fill_from = Vector2(0.5, 0.5); x.fill_to = Vector2(0.5, 0.0); var c := Gradient.new(); c.offsets = PackedFloat32Array([0.0, 0.55, 0.82, 1.0]); c.colors = PackedColorArray([Color(1, 1, 1, 0.35), Color(1, 1, 1, 0.08), Color.WHITE, Color(1, 1, 1, 0)]); x.gradient = c; s.albedo_texture = x; r.material = s; splash = _many(r, MANY, true)
	for i in MANY:
		var a := i * 2.399963; var q := place + Vector3(cos(a), 0, sin(a)) * sqrt(fmod(i * 0.754878, 1.0)) * WIDE
		if Vector2(q.x - p.x, q.z - p.z).length() < SAFE: q = place + v * absf((q - place).dot(v)) * randf_range(0.2, 1.0) + side * (q - place).dot(side) # nothing falls on Veer: it comes down on the far side of the enemies
		q = Ridge.at(q.x, q.z); var way := Vector3(randf_range(-0.10, 0.10), -1, randf_range(-0.10, 0.10)).normalized(); drops.append([(i / float(MANY)) * 1.45 + randf() * 0.10, q - place, way, randf_range(0.16, 0.34), false])
	var low := 99.0; for z in drops: low = minf(low, Vector2(place.x + z[1].x - p.x, place.z + z[1].z - p.z).length())
	print("RAIN nearest arrow to Veer %.2f m" % low)
func _fall(dt: float) -> void:
	rain_t += dt; const SPEED_ := 30.0; var puffs := 0
	for i in drops.size():
		var z: Array = drops[i]; var t: float = rain_t - z[0]; if t < 0.0: continue
		var way: Vector3 = z[2]; var end: Vector3 = z[1] + way * z[3] * 0.6; var start := end - way * TALL; var u := minf(t * SPEED_ / TALL, 1.0); var gone := 1.0 - smoothstep(3.4, 4.0, rain_t)
		if u >= 1.0 and z[4] and t > 0.9 and gone >= 1.0: continue
		var at := start.lerp(end, u); var b := Basis.looking_at(-way, Vector3.RIGHT); rainy.multimesh.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * maxf(gone, 0.001)), at - way * 0.72)) # the point leads
		var l := minf(u * TALL, 3.4) * (1.0 if u < 1.0 else maxf(1.0 - (t - TALL / SPEED_) * 7.0, 0.0)); trail.multimesh.set_instance_transform(i, Transform3D(Basis(Quaternion(Vector3.UP, -way)).scaled_local(Vector3(1, maxf(l, 0.001), 1)), at - way * (0.6 + l * 0.5)))
		if u >= 1.0:
			var k := (t - TALL / SPEED_) / 0.45; if not z[4]: z[4] = true; if i % 6 == 0 and puffs < 2: puffs += 1; raid.burst(place + end + Vector3.UP * 0.1, 6, 0.45, 0.28, 2.4, Color(0.62, 0.52, 0.38, 0.55)); raid.burst(place + end + Vector3.UP * 0.1, 7, 0.35, 0.06, 5.0, Color(1.0, 0.82, 0.45), -9.0, true)
			splash.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * lerpf(0.2, 1.5, minf(k, 1.0))), z[1] + Vector3.UP * 0.07)); splash.multimesh.set_instance_color(i, Color(1.0, 0.78, 0.42, maxf(1.0 - k, 0.0) * 0.8))
	if rain_t > 4.1: rain_t = -1.0; for q in [rainy, trail, splash]: q.queue_free()
