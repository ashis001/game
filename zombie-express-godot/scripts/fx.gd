class_name Fx extends Node3D
## Pooled effects. Short bursts go through a few shared particle systems (emit_particle), so a big fight costs no new nodes.
static var I: Fx
static var air := Color(0.5, 0.5, 0.45)      ## linear colour of lit smoke for the current time of day
var sparks: GPUParticles3D; var gore: GPUParticles3D; var puff: GPUParticles3D; var glow: GPUParticles3D; var fireb: GPUParticles3D; var embers: GPUParticles3D; var shells: GPUParticles3D; var chunks: GPUParticles3D; var vapour: GPUParticles3D
var _tracers: Array[MeshInstance3D] = []; var _tr_t: PackedFloat32Array = []; var _tr_i := 0
var _flashes: Array[MeshInstance3D] = []; var _fl_i := 0; var _lights: Array[OmniLight3D] = []; var _li := 0
var _decals: Array[MeshInstance3D] = []; var _de := 0
var _rings: Array[MeshInstance3D] = []; var _ri := 0

static func ramp(keys: Array) -> GradientTexture1D:
	var g := Gradient.new(); g.offsets = PackedFloat32Array(); g.colors = PackedColorArray()
	var o := PackedFloat32Array(); var c := PackedColorArray()
	for k in keys: o.append(k[0]); c.append(k[1])
	g.offsets = o; g.colors = c
	var t := GradientTexture1D.new(); t.gradient = g; t.use_hdr = true
	return t

static func curve(a: Array) -> CurveTexture:
	var c := Curve.new(); c.max_value = 8.0
	for p in a: c.add_point(Vector2(p[0], p[1]))
	var t := CurveTexture.new(); t.curve = c
	return t

static func dot_tex(power: float, ring := false) -> Texture2D:
	var img := Image.create(64, 64, true, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var d := Vector2(x - 31.5, y - 31.5).length() / 31.5
			var a := clampf(1 - absf(d - 0.88) * 14, 0, 1) + clampf(0.88 - d, 0, 1) * 0.22 * float(d < 0.88) if ring else pow(clampf(1 - d, 0, 1), power)
			img.set_pixel(x, y, Color(1, 1, 1, clampf(a, 0, 1)))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

func _ready() -> void:
	I = self
	var soft := dot_tex(2.2); var smoke: Texture2D = load("res://fx/smoke_soft.png")
	sparks = _burst(500, 0.6, soft, true, 0.022, 13.0, [[0.0, Color(3, 2.2, 1.1, 1)], [1.0, Color(2, 0.5, 0.1, 0)]], [[0, 1], [1, 0.4]])
	gore = _burst(420, 0.55, load("res://fx/blood.png"), false, 0.46, 7.5, [[0.0, Color(1, 1, 1, 1)], [0.6, Color(1, 1, 1, 0.8)], [1.0, Color(1, 1, 1, 0)]], [[0, 0.6], [1, 1.6]])
	puff = _burst(260, 1.5, smoke, false, 0.8, -0.5, [[0.0, Color(1, 1, 1, 0.0)], [0.08, Color(1, 1, 1, 0.6)], [1.0, Color(1, 1, 1, 0)]], [[0, 0.5], [1, 2.6]])
	glow = _burst(80, 0.3, soft, true, 1.0, 0.0, [[0.0, Color(1, 1, 1, 1)], [1.0, Color(1, 1, 1, 0)]], [[0, 0.6], [1, 1.4]])
	fireb = _burst(140, 1.7, null, false, 1.0, -1.1, [[0.0, Color.WHITE], [1.0, Color.WHITE]], [[0, 0.45], [0.10, 1.25], [0.4, 1.75], [1, 2.5]]); fireb.process_material.set_shader_parameter("damp", 3.4)
	var fbm := ShaderMaterial.new(); fbm.shader = preload("res://shaders/fireball.gdshader"); fbm.set_shader_parameter("noise", load("res://fx/noise.png")); fireb.draw_pass_1.material = fbm
	embers = _burst(260, 2.2, soft, true, 0.05, 3.2, [[0.0, Color(7, 3.4, 1.0, 1)], [0.5, Color(5, 1.2, 0.2, 1)], [1.0, Color(2, 0.2, 0.02, 0)]], [[0, 1], [1, 0.5]])
	var sm := BoxMesh.new(); sm.material = Mats.card(null, Color.WHITE, true, false); sparks.draw_pass_1 = sm; sparks.process_material.set_shader_parameter("streak", true)
	var gm: StandardMaterial3D = gore.draw_pass_1.material; gm.particles_anim_h_frames = 2; gm.particles_anim_v_frames = 2; gm.particles_anim_loop = false
	chunks = _burst(220, 1.5, null, false, 0.075, 13.0, [[0.0, Color.WHITE], [0.85, Color.WHITE], [1.0, Color.WHITE]], [[0, 1], [0.85, 1], [1, 0]]); var cb := BoxMesh.new(); cb.size = Vector3(1, 0.5, 0.75); var cmt := StandardMaterial3D.new(); cmt.vertex_color_use_as_albedo = true; cmt.vertex_color_is_srgb = false; cmt.roughness = 0.85; cb.material = cmt; chunks.draw_pass_1 = cb; chunks.process_material.set_shader_parameter("tumble", true)
	vapour = _burst(200, 2.6, smoke, false, 1.0, -0.7, [[0.0, Color(1, 1, 1, 0)], [0.06, Color(1, 1, 1, 0.5)], [1.0, Color(1, 1, 1, 0)]], [[0, 0.35], [0.3, 1.9], [1, 4.0]]); vapour.process_material.set_shader_parameter("damp", 1.9)
	shells = _burst(60, 0.8, null, false, 0.05, 14.0, [[0.0, Color(1, 1, 1, 1)], [1.0, Color(1, 1, 1, 1)]], [[0, 1], [1, 1]])
	var bm := BoxMesh.new(); bm.size = Vector3(0.22, 0.22, 0.6); bm.material = Mats.solid(Color(0.8, 0.6, 0.25), 0.3, 1.0); shells.draw_pass_1 = bm; shells.process_material.set_shader_parameter("tumble", true)
	var tm := BoxMesh.new(); tm.size = Vector3(1, 1, 1); var m := Mats.card(null, Color(2.4, 1.6, 0.75, 0.6), true, false); tm.material = m
	for i in 40:
		var t := MeshInstance3D.new(); t.mesh = tm; t.visible = false; t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(t); _tracers.append(t); _tr_t.append(0.0)
	var fm := QuadMesh.new(); fm.size = Vector2(1.5, 1.0); fm.center_offset = Vector3(0.45, 0, 0)
	var fmat := Mats.card(load("res://fx/flash.png"), Color(5, 3.4, 1.8, 1), true, false); fm.material = fmat
	for i in 8:
		var f := MeshInstance3D.new(); f.mesh = fm; f.visible = false; f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(f); _flashes.append(f)
		var fmi := fmat.duplicate(); fmi.uv1_scale = Vector3(0.5, 0.5, 1); fmi.uv1_offset = Vector3((i % 2) * 0.5, (i / 2 % 2) * 0.5, 0); f.material_override = fmi; var cr := MeshInstance3D.new(); cr.mesh = fm; cr.material_override = fmi; cr.rotation.x = PI / 2; cr.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; f.add_child(cr)
		var l := OmniLight3D.new(); l.light_energy = 0; l.omni_range = 8; add_child(l); _lights.append(l)
	var pools: Array = []; for i in 4: pools.append(load("res://fx/pool%d.png" % i))
	var q := PlaneMesh.new(); q.size = Vector2.ONE
	for i in 90:
		var d := MeshInstance3D.new(); d.mesh = q; d.visible = false; d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var dm := StandardMaterial3D.new(); dm.albedo_texture = pools[i % 4]; dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; dm.roughness = 0.25; dm.render_priority = -5
		d.material_override = dm; add_child(d); _decals.append(d)
	var rt := dot_tex(1.0, true)
	for i in 16:
		var r := MeshInstance3D.new(); r.mesh = q; r.visible = false; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.material_override = Mats.card(rt, Color.WHITE, true, false); add_child(r); _rings.append(r)

func _burst(n: int, life: float, t: Texture2D, additive: bool, size: float, grav: float, colors: Array, sizes: Array) -> GPUParticles3D:
	var p := GPUParticles3D.new(); p.amount = n; p.lifetime = life; p.emitting = false; p.local_coords = false
	p.visibility_aabb = AABB(Vector3(-80, -10, -80), Vector3(160, 40, 160))
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/burst.gdshader")
	for k in [["grav", grav], ["size_min", size * 0.6], ["size_max", size * 1.3], ["ramp", ramp(colors)], ["curve", curve(sizes)]]: m.set_shader_parameter(k[0], k[1])
	p.process_material = m
	var q := QuadMesh.new(); q.material = Mats.card(t, Color.WHITE, additive, true, 0.3 if size > 0.5 else 0.0); p.draw_pass_1 = q
	add_child(p)
	return p

const FL := GPUParticles3D.EMIT_FLAG_POSITION | GPUParticles3D.EMIT_FLAG_VELOCITY | GPUParticles3D.EMIT_FLAG_COLOR
static func _rnd(s: float) -> Vector3: return Vector3(randf_range(-s, s), randf_range(-s, s), randf_range(-s, s))
static func _emit(p: GPUParticles3D, n: int, pos: Vector3, dir: Vector3, spread: float, c: Color, jitter := 0.05) -> void:
	for i in n: p.emit_particle(Transform3D(Basis(), pos + _rnd(jitter)), dir * randf_range(0.5, 1.3) + _rnd(spread), c, Color(), FL)

static func spark(pos: Vector3, n: Vector3, count := 6) -> void: _emit(I.sparks, count * 2, pos, n * 5.0 + Vector3.UP * 2.0, 3.2, Color.WHITE, 0.02); I.glow.emit_particle(Transform3D(Basis().scaled(Vector3.ONE * 0.5), pos), Vector3.ZERO, Color(3, 1.8, 0.7), Color(), FL | GPUParticles3D.EMIT_FLAG_ROTATION_SCALE)
static func chunk(pos: Vector3, n: Vector3, count: int, c: Color) -> void: _emit(I.chunks, count, pos, n * 2.4 + Vector3.UP * 2.6, 1.7, c)
static func steam(pos: Vector3, dir: Vector3, count := 12) -> void:
	for i in count: I.vapour.emit_particle(Transform3D(Basis(), pos + _rnd(0.12)), dir * randf_range(1.5, 7.0) + _rnd(0.7), Color(air.r * 1.15, air.g * 1.15, air.b * 1.15, 0.5), Color(), FL)
static func blood(pos: Vector3, dir: Vector3, count := 6, c := Color(0.20, 0.010, 0.006)) -> void:
	var d := G.flat(dir).normalized(); _emit(I.gore, maxi(2, count / 2), pos, d * 2.6 + Vector3.UP * 0.9, 0.9, c); _emit(I.chunks, count / 3, pos, d * 3.4 + Vector3.UP * 2.2, 1.4, Color(c.r * 0.7, c.g * 0.7, c.b * 0.7))
	if count > 7 and randf() < 0.7: decal(pos + d * randf_range(0.6, 1.6) + _rnd(0.3), randf_range(0.5, 1.0), Color(c.r * 0.4, c.g * 0.4, c.b * 0.4, 0.9))
static func dust_puff(pos: Vector3, size := 1.0, count := 6) -> void: _emit(I.puff, count, pos, Vector3.UP * 0.5, 1.2 * size, Color(air.r * 0.9, air.g * 0.82, air.b * 0.7, 0.7), 0.3 * size)
static func flare(pos: Vector3, c: Color, size := 1.0) -> void: I.glow.emit_particle(Transform3D(Basis().scaled(Vector3.ONE * size), pos), Vector3.ZERO, c, Color(), FL | GPUParticles3D.EMIT_FLAG_ROTATION_SCALE)

static func light(pos: Vector3, c: Color, energy: float, time := 0.07, range_ := 8.0) -> void:
	var l := I._lights[I._li]; I._li = (I._li + 1) % I._lights.size()
	l.global_position = pos; l.light_color = c; l.light_energy = energy; l.omni_range = range_
	var t := l.create_tween(); t.tween_property(l, "light_energy", 0.0, time)

static func muzzle(pos: Vector3, dir: Vector3, size := 1.0) -> void:
	var f := I._flashes[I._fl_i]; I._fl_i = (I._fl_i + 1) % I._flashes.size(); var side := dir.cross(Vector3.UP).normalized(); var k := 0.62 * size * randf_range(0.8, 1.25)
	f.visible = true; f.global_transform = Transform3D(Basis(dir, side.cross(dir).rotated(dir, randf() * TAU), side).orthonormalized().scaled_local(Vector3(k, k, k)), pos)
	var t := f.create_tween(); t.tween_interval(0.04); t.tween_callback(f.hide)
	light(pos + Vector3.UP * 0.3, Color(1, 0.72, 0.38), 7.0 * size, 0.08, 9.0)
	for i in 2: I.puff.emit_particle(Transform3D(Basis().scaled(Vector3.ONE * 0.6), pos + dir * 0.3), dir * randf_range(1.5, 3.5) + Vector3.UP * 0.5 + _rnd(0.3), Color(air.r, air.g, air.b, 0.3), Color(), FL | GPUParticles3D.EMIT_FLAG_ROTATION_SCALE)
	if size > 1.2: _emit(I.sparks, 7, pos, dir * 11.0, 2.2, Color.WHITE)
	elif randf() < 0.4: _emit(I.sparks, 2, pos, dir * 9.0, 1.6, Color.WHITE)

static func tracer(a: Vector3, b: Vector3, w := 0.016) -> void:
	var d := a.distance_to(b)
	if d < 0.5: return
	var l := minf(d, 5.0); var at := randf_range(0.0, d - l); a = a + (b - a) / d * at; b = a + (b - a).normalized() * l; d = l
	var t := I._tracers[I._tr_i]; I._tr_t[I._tr_i] = 0.05; I._tr_i = (I._tr_i + 1) % I._tracers.size()
	t.visible = true; t.global_transform = Transform3D(Basis.looking_at((b - a) / d, Vector3.UP).scaled_local(Vector3(w, w, d)), (a + b) / 2)

static func shell(pos: Vector3, side: Vector3) -> void: _emit(I.shells, 1, pos, side * 2.0 + Vector3.UP * 2.4, 0.5, Color.WHITE, 0.0)

static func decal(pos: Vector3, size: float, c: Color) -> void:
	var d := I._decals[I._de]; I._de = (I._de + 1) % I._decals.size()
	d.visible = true; d.global_transform = Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3(size, 1, size)), Vector3(pos.x, G.ground_y(I.get_world_3d(), pos) + 0.02 + randf() * 0.015, pos.z))
	d.material_override.albedo_color = c

static func telegraph(pos: Vector3, radius: float, time: float, c: Color) -> void:
	var r := I._rings[I._ri]; I._ri = (I._ri + 1) % I._rings.size()
	r.visible = true; r.global_position = Vector3(pos.x, G.ground_y(I.get_world_3d(), pos) + 0.06, pos.z); r.material_override.albedo_color = Color(c.r, c.g, c.b, 0.15)
	r.scale = Vector3(radius * 0.7, 1, radius * 0.7) * 1.0
	var t := r.create_tween(); t.tween_property(r, "scale", Vector3(radius * 2.2, 1, radius * 2.2), time); t.parallel().tween_property(r.material_override, "albedo_color:a", c.a, time); t.tween_callback(r.hide)

static func explosion(pos: Vector3, radius: float, c := Color.WHITE) -> void:
	# a hard white pop, a burning ball that rolls into black smoke, dust thrown out along the ground, and embers drifting down after
	var fl := FL | GPUParticles3D.EMIT_FLAG_ROTATION_SCALE; I.fireb.draw_pass_1.material.set_shader_parameter("smoke_c", Vector3(air.r, air.g, air.b) * 0.16)
	for i in 15:
		var v := _rnd(1.0).normalized(); v.y = absf(v.y) * 1.1; var s := radius * randf_range(0.32, 0.54)
		I.fireb.emit_particle(Transform3D(Basis().scaled(Vector3.ONE * s), pos + v * radius * 0.16), v * radius * randf_range(0.8, 2.0), Color(1, 1, 1, 1), Color(), fl)
	for i in 6: I.fireb.emit_particle(Transform3D(Basis().scaled(Vector3.ONE * radius * 0.4), pos + Vector3.UP * 0.4), Vector3.UP * radius * randf_range(1.2, 2.4) + _rnd(0.5), Color(1, 1, 1, 0.85), Color(), fl)
	for i in 16:
		var a := TAU * i / 16.0 + randf() * 0.3; var o := Vector3(cos(a), 0.06, sin(a)); I.puff.emit_particle(Transform3D(Basis(), pos + o * radius * 0.25), o * radius * randf_range(2.0, 3.0), Color(air.r * 0.8, air.g * 0.7, air.b * 0.58, 0.8), Color(), FL)
	_emit(I.sparks, 46, pos, Vector3.UP * 4, 9.0, Color.WHITE, 0.3); _emit(I.embers, 34, pos, Vector3.UP * 5.0, radius * 1.1, Color.WHITE, 0.4)
	if Save.d.set.flash: flare(pos, Color(5, 3.2, 1.6), radius * 1.6); light(pos + Vector3.UP, Color(1, 0.62, 0.28), 22.0, 0.55, radius * 5)
	chunk(pos, Vector3.UP * 2.0, 26, Color(0.05, 0.04, 0.03)); decal(pos, radius * 1.5, Color(0.02, 0.018, 0.015, 0.85))
	var r := I._rings[I._ri]; I._ri = (I._ri + 1) % I._rings.size(); var m := r.material_override as StandardMaterial3D; var old := m.albedo_texture; m.albedo_texture = load("res://fx/shock.png"); m.albedo_color = Color(1, 0.8, 0.55, 0.8); r.visible = true; r.global_position = Vector3(pos.x, 0.35, pos.z); r.scale = Vector3(0.6, 1, 0.6)
	var t := r.create_tween(); t.tween_property(r, "scale", Vector3(radius * 4.4, 1, radius * 4.4), 0.38).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD); t.parallel().tween_property(m, "albedo_color:a", 0.0, 0.38); t.tween_callback(func(): r.hide(); m.albedo_texture = old)

## Run every system once out of sight, so the first explosion neither stutters nor goes missing.
static func warm() -> void:
	for p in [I.embers, I.sparks, I.gore, I.puff, I.glow, I.fireb, I.shells, I.chunks, I.vapour]: _emit(p, 3, G.cam.focus + Vector3.DOWN * 3, Vector3.ZERO, 0.0, Color.WHITE)

func _process(dt: float) -> void:
	for i in _tracers.size():
		if _tr_t[i] > 0:
			_tr_t[i] -= dt
			if _tr_t[i] <= 0: _tracers[i].visible = false

# ---------------------------------------------------------------- lasting effects
static func smoke_col(parent: Node3D, pos: Vector3, size: float, c: Color, height: float, n := 60, life := 5.0) -> GPUParticles3D:
	var p := GPUParticles3D.new(); p.amount = n; p.lifetime = life; p.preprocess = life; p.local_coords = false; p.position = pos
	p.visibility_aabb = AABB(Vector3(-25, -3, -25), Vector3(50, 25, 50))
	var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.16 * size; m.direction = Vector3.UP; m.spread = 9
	m.initial_velocity_min = height / life * 1.1; m.initial_velocity_max = height / life * 1.9; m.damping_min = 0.1; m.damping_max = 0.4
	m.gravity = (G.station.wind if G.station else Vector3(0.55, 0, 0.83)) * 0.5 + Vector3.UP * 0.05
	m.scale_min = size * 0.7; m.scale_max = size * 1.3; m.scale_curve = curve([[0, 0.8], [0.3, 2.0], [1, 4.2]]); m.angle_max = 360; m.angular_velocity_min = -14; m.angular_velocity_max = 14
	m.color = c; m.color_ramp = ramp([[0.0, Color(1, 1, 1, 0)], [0.05, Color(1, 1, 1, 1)], [0.4, Color(1, 1, 1, 0.55)], [1.0, Color(1, 1, 1, 0)]])
	p.process_material = m
	var q := QuadMesh.new(); q.material = Mats.card(load("res://fx/smoke_soft.png"), Color.WHITE, false, true, 0.6); p.draw_pass_1 = q
	parent.add_child(p)
	return p

static func fire(parent: Node3D, pos: Vector3, size: float, smoke := true) -> Node3D:
	var root := Flame.new(); root.position = pos; parent.add_child(root)
	var p := GPUParticles3D.new(); p.amount = 9; p.lifetime = 0.85; p.preprocess = 1.0; p.position = Vector3(0, 0.42 * size, 0)
	var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.16 * size; m.gravity = Vector3(0, 0.6, 0)
	m.scale_min = size * 0.9; m.scale_max = size * 1.45; m.anim_speed_min = 1.0; m.anim_speed_max = 1.0; m.anim_offset_max = 1.0
	m.color_ramp = ramp([[0.0, Color(1, 1, 1, 0)], [0.2, Color(1, 1, 1, 0.9)], [0.7, Color(1, 1, 1, 0.8)], [1.0, Color(1, 1, 1, 0)]]); p.process_material = m
	var fm := Mats.card(load("res://fx/flame_sheet.png"), Color(2.6, 1.7, 0.75), false); fm.particles_anim_h_frames = 4; fm.particles_anim_v_frames = 4; fm.particles_anim_loop = true
	var q := QuadMesh.new(); q.size = Vector2(0.8, 1.15); q.material = fm; p.draw_pass_1 = q; root.add_child(p)
	var e := GPUParticles3D.new(); e.amount = 18; e.lifetime = 1.8; e.position = Vector3(0, 0.4, 0); e.local_coords = false; var em := ParticleProcessMaterial.new(); em.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; em.emission_sphere_radius = 0.2 * size
	em.direction = Vector3.UP; em.spread = 18; em.initial_velocity_min = 1.0; em.initial_velocity_max = 2.4; em.gravity = Vector3(0.4, 0.2, 0.5); em.scale_min = 0.03; em.scale_max = 0.07; em.turbulence_enabled = true; em.turbulence_influence_max = 0.2
	em.color_ramp = ramp([[0.0, Color(6, 2.4, 0.6, 1)], [1.0, Color(3, 0.4, 0.05, 0)]]); e.process_material = em
	var eq := QuadMesh.new(); eq.material = Mats.card(dot_tex(1.5), Color.WHITE, true); e.draw_pass_1 = eq; root.add_child(e)
	if smoke: smoke_col(root, Vector3(0, 1.2 * size, 0), 0.4 * size, Color(0.03, 0.03, 0.03, 0.55), 4.0, 22, 3.5)
	var l := OmniLight3D.new(); l.light_color = Color(1, 0.5, 0.2); l.omni_range = 9.0 * maxf(size, 0.8); l.position = Vector3(0, 0.9, 0); l.shadow_enabled = false; root.add_child(l); root.light = l; root.size = size
	return root

class Flame extends Node3D:
	var light: OmniLight3D; var size := 1.0
	func _process(_d: float) -> void:
		var t := Time.get_ticks_msec() / 1000.0 + position.x
		if light: light.light_energy = (4.0 if G.station and G.station.night else 3.0) * (1.0 + 0.16 * sin(t * 13.0) * sin(t * 7.7 + 1.0) + 0.08 * sin(t * 23.0))

class Beam extends MeshInstance3D:
	## Headlight cone: a card along the lamp's -Z that rolls to face the camera.
	var len_ := 12.0; var wid := 5.5
	func _process(_d: float) -> void:
		if G.cam == null: return
		var o: Transform3D = get_parent().global_transform; var dir := -o.basis.z.normalized()
		var view := G.cam.camera.global_position - o.origin; var x := (-dir).cross(view).normalized()
		global_transform = Transform3D(Basis(x * wid, -dir * len_, x.cross(-dir)), o.origin + dir * len_ / 2)
static func beam(parent: Node3D, len_: float, wid: float, c: Color) -> Beam:
	var b := Beam.new(); b.len_ = len_; b.wid = wid; var q := QuadMesh.new(); q.material = Mats.card(load("res://fx/shaft.png"), c, true, false, 0.8); b.mesh = q; b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(b)
	return b
