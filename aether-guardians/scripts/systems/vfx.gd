class_name VFX
extends Node3D
## VFXManager. Every effect is pooled: particles, fireballs, flashes, rings, beams and lightning are re-used.

static var inst: VFX

var _particles := {}      # kind -> Array[GPUParticles3D]
var _balls: Array[MeshInstance3D] = []
var _rings: Array[MeshInstance3D] = []
var _beams: Array[MeshInstance3D] = []
var _bolts: Array[MeshInstance3D] = []
var _lights: Array[OmniLight3D] = []
var _active := []         # [{node, t, life, kind, ...}]
var cross_mesh: ArrayMesh
var quality := 1
var shake_cb: Callable

func _ready() -> void:
	inst = self
	cross_mesh = _make_cross()
	for i in (6 if quality >= 1 else 3):
		var l := OmniLight3D.new()
		l.visible = false
		l.omni_range = 9.0
		l.shadow_enabled = false
		add_child(l)
		_lights.append(l)

# ------------------------------------------------------------------ particles

func _particle_node(kind: String) -> GPUParticles3D:
	var arr: Array = _particles.get(kind, [])
	_particles[kind] = arr
	for p in arr:
		if not p.emitting:
			return p
	if arr.size() >= 14:
		return arr[randi() % arr.size()]
	var ps := GPUParticles3D.new()
	ps.one_shot = true
	ps.explosiveness = 0.92
	ps.emitting = false
	ps.local_coords = false
	var pm := ParticleProcessMaterial.new()
	pm.spread = 180.0
	var grad := Gradient.new()
	match kind:
		"spark":
			ps.amount = 14 if quality >= 1 else 8
			ps.lifetime = 0.45
			pm.initial_velocity_min = 5.0; pm.initial_velocity_max = 11.0
			pm.gravity = Vector3(0, -14, 0)
			pm.scale_min = 0.08; pm.scale_max = 0.16
			grad.set_color(0, Color(4, 3, 2, 1)); grad.set_color(1, Color(2, 0.6, 0.2, 0))
		"energy":
			ps.amount = 18 if quality >= 1 else 10
			ps.lifetime = 0.55
			pm.initial_velocity_min = 3.0; pm.initial_velocity_max = 7.0
			pm.gravity = Vector3(0, 0, 0)
			pm.damping_min = 4.0; pm.damping_max = 6.0
			pm.scale_min = 0.15; pm.scale_max = 0.35
			grad.set_color(0, Color(1, 1, 1, 1)); grad.set_color(1, Color(1, 1, 1, 0))
		"smoke":
			ps.amount = 10 if quality >= 1 else 6
			ps.lifetime = 1.6
			ps.explosiveness = 0.8
			pm.initial_velocity_min = 1.0; pm.initial_velocity_max = 3.0
			pm.direction = Vector3(0, 1, 0); pm.spread = 50.0
			pm.gravity = Vector3(0, 1.2, 0)
			pm.damping_min = 1.0; pm.damping_max = 2.0
			pm.scale_min = 1.4; pm.scale_max = 2.6
			grad.set_color(0, Color(0.2, 0.19, 0.18, 0.7)); grad.set_color(1, Color(0.1, 0.1, 0.1, 0))
		"debris":
			ps.amount = 10
			ps.lifetime = 0.9
			pm.initial_velocity_min = 5.0; pm.initial_velocity_max = 9.0
			pm.direction = Vector3(0, 1, 0); pm.spread = 60.0
			pm.gravity = Vector3(0, -18, 0)
			pm.scale_min = 0.12; pm.scale_max = 0.28
			grad.set_color(0, Color(0.25, 0.24, 0.24, 1)); grad.set_color(1, Color(0.2, 0.2, 0.2, 1))
		"web":
			ps.amount = 12
			ps.lifetime = 0.6
			pm.initial_velocity_min = 2.0; pm.initial_velocity_max = 5.0
			pm.gravity = Vector3(0, -3, 0)
			pm.scale_min = 0.1; pm.scale_max = 0.22
			grad.set_color(0, Color(1.6, 1.4, 1.5, 1)); grad.set_color(1, Color(1, 0.4, 0.5, 0))
	var gt := GradientTexture1D.new(); gt.gradient = grad
	pm.color_ramp = gt
	ps.process_material = pm
	var q := QuadMesh.new()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if kind != "smoke" and kind != "debris" else BaseMaterial3D.BLEND_MODE_MIX
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = preload("res://scripts/entities/spire.gd").soft_texture() if kind != "debris" else null
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	q.material = m
	ps.draw_pass_1 = q
	ps.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ps)
	arr.append(ps)
	return ps

func burst(kind: String, pos: Vector3, col := Color.WHITE, scale := 1.0) -> void:
	var ps := _particle_node(kind)
	ps.global_position = pos
	(ps.process_material as ParticleProcessMaterial).color = col
	(ps.process_material as ParticleProcessMaterial).scale_min = _base_scale(kind) * scale
	(ps.process_material as ParticleProcessMaterial).scale_max = _base_scale(kind) * 2.0 * scale
	ps.restart()
	ps.emitting = true

func _base_scale(kind: String) -> float:
	return {"spark": 0.08, "energy": 0.15, "smoke": 1.3, "debris": 0.12, "web": 0.1}[kind]

# ------------------------------------------------------------------ fireballs / flashes / rings

func _ball() -> MeshInstance3D:
	for b in _balls:
		if not b.visible:
			return b
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 16; sm.rings = 8
	mi.mesh = sm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(1, 1, 1)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	_balls.append(mi)
	return mi

func _ring_node() -> MeshInstance3D:
	for r in _rings:
		if not r.visible:
			return r
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(2, 2); q.orientation = PlaneMesh.FACE_Y
	mi.mesh = q
	mi.material_override = Mats.shader("res://shaders/ring.gdshader")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	_rings.append(mi)
	return mi

func light_flash(pos: Vector3, col: Color, energy := 4.0, rng := 9.0, life := 0.25) -> void:
	for l in _lights:
		if not l.visible:
			l.visible = true
			l.global_position = pos + Vector3(0, 1.0, 0)
			l.light_color = col
			l.light_energy = energy
			l.omni_range = rng
			_active.append({"node": l, "t": 0.0, "life": life, "kind": "light", "e": energy})
			return

func fireball(pos: Vector3, col: Color, radius: float, life := 0.4) -> void:
	var b := _ball()
	b.visible = true
	b.global_position = pos
	b.scale = Vector3.ONE * radius * 0.3
	(b.material_override as StandardMaterial3D).albedo_color = col
	_active.append({"node": b, "t": 0.0, "life": life, "kind": "ball", "r": radius, "col": col})

func shockwave(pos: Vector3, col: Color, radius: float, life := 0.45) -> void:
	var r := _ring_node()
	r.visible = true
	r.global_position = pos + Vector3(0, 0.15, 0)
	r.scale = Vector3.ONE * 0.2
	(r.material_override as ShaderMaterial).set_shader_parameter("color", col)
	_active.append({"node": r, "t": 0.0, "life": life, "kind": "ring", "r": radius})

## Telegraph circle on the ground (for ult targeting / boss slams).
func ground_marker(pos: Vector3, col: Color, radius: float, life: float) -> void:
	var r := _ring_node()
	r.visible = true
	r.global_position = pos + Vector3(0, 0.12, 0)
	r.scale = Vector3.ONE * radius
	(r.material_override as ShaderMaterial).set_shader_parameter("color", col)
	_active.append({"node": r, "t": 0.0, "life": life, "kind": "marker", "r": radius})

func explosion(pos: Vector3, radius: float, col := Color(1.0, 0.55, 0.2), big := false) -> void:
	fireball(pos + Vector3(0, 0.6, 0), Color(col.r * 3.0, col.g * 2.2, col.b * 1.5, 0.9), radius, 0.35 if not big else 0.6)
	fireball(pos + Vector3(0, 0.6, 0), Color(3, 2.6, 2, 0.9), radius * 0.5, 0.18)
	burst("spark", pos + Vector3(0, 0.6, 0), col, 1.2 if big else 1.0)
	burst("smoke", pos + Vector3(0, 0.4, 0), Color(1, 1, 1), radius * 0.45)
	if big:
		burst("debris", pos, Color(1, 1, 1))
	shockwave(pos, col, radius * 1.4, 0.4)
	light_flash(pos, col, 5.0 if big else 3.0, radius * 3.5, 0.3)
	if shake_cb.is_valid():
		shake_cb.call(0.35 if big else 0.15)

func impact(pos: Vector3, col: Color, size := 1.0) -> void:
	fireball(pos, Color(col.r * 2.5, col.g * 2.5, col.b * 2.5, 0.85), 0.7 * size, 0.18)
	burst("energy", pos, col, size)
	if quality >= 1:
		burst("spark", pos, col, 0.7 * size)

# ------------------------------------------------------------------ beams & lightning

func _make_cross() -> ArrayMesh:
	# two perpendicular unit quads along +Z (length 1, width 1) so beams read from any angle
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quads := [
		[Vector3(-0.5, 0, 0), Vector3(0.5, 0, 0), Vector3(0.5, 0, -1), Vector3(-0.5, 0, -1)],
		[Vector3(0, -0.5, 0), Vector3(0, 0.5, 0), Vector3(0, 0.5, -1), Vector3(0, -0.5, -1)],
	]
	var uv := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for q in quads:
		for k in [0, 1, 2, 0, 2, 3]:
			st.set_uv(uv[k])
			st.add_vertex(q[k])
	return st.commit()

func _beam_node() -> MeshInstance3D:
	for b in _beams:
		if not b.visible:
			return b
	var mi := MeshInstance3D.new()
	mi.mesh = cross_mesh
	mi.material_override = Mats.shader("res://shaders/beam.gdshader")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	_beams.append(mi)
	return mi

## Returns the beam node so callers can keep re-aiming it; it fades out after `life`.
func beam(a: Vector3, b: Vector3, col: Color, width: float, life: float, intensity := 3.0) -> MeshInstance3D:
	var mi := _beam_node()
	mi.visible = true
	aim_beam(mi, a, b, width)
	var m := mi.material_override as ShaderMaterial
	m.set_shader_parameter("color", col)
	m.set_shader_parameter("intensity", intensity)
	m.set_shader_parameter("fade", 1.0)
	_active.append({"node": mi, "t": 0.0, "life": life, "kind": "beam"})
	return mi

func aim_beam(mi: MeshInstance3D, a: Vector3, b: Vector3, width: float) -> void:
	var L := a.distance_to(b)
	if L < 0.01:
		return
	mi.global_position = a
	var up := Vector3.UP if abs((b - a).normalized().y) < 0.95 else Vector3.RIGHT
	mi.look_at(b, up)
	mi.scale = Vector3(width, width, L)

func lightning(a: Vector3, b: Vector3, col := Color(0.6, 0.9, 1.0), width := 0.5, life := 0.28, branches := 1) -> void:
	_bolt(a, b, col, width, life)
	for i in branches:
		var mid := a.lerp(b, randf_range(0.3, 0.7))
		var off := Vector3(randf_range(-2, 2), randf_range(-1.5, 0.5), randf_range(-2, 2))
		_bolt(mid, mid + off, col, width * 0.5, life * 0.8)

func _bolt(a: Vector3, b: Vector3, col: Color, width: float, life: float) -> void:
	var mi: MeshInstance3D = null
	for x in _bolts:
		if not x.visible:
			mi = x
			break
	if mi == null:
		mi = MeshInstance3D.new()
		mi.material_override = Mats.shader("res://shaders/beam.gdshader")
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		_bolts.append(mi)
	var segs := 8
	var pts := [a]
	var dir := b - a
	var side := dir.cross(Vector3.UP).normalized()
	if side.length() < 0.1:
		side = Vector3.RIGHT
	var up2 := dir.cross(side).normalized()
	for i in range(1, segs):
		var t := float(i) / segs
		var amp := dir.length() * 0.09 * sin(t * PI)
		pts.append(a + dir * t + side * randf_range(-amp, amp) + up2 * randf_range(-amp, amp))
	pts.append(b)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in pts.size() - 1:
		var p0: Vector3 = pts[i]; var p1: Vector3 = pts[i + 1]
		var d := (p1 - p0).normalized()
		var s1 := d.cross(Vector3.UP).normalized() * width * 0.5
		if s1.length() < 0.01:
			s1 = Vector3.RIGHT * width * 0.5
		var s2 := d.cross(s1).normalized() * width * 0.5
		for s in [s1, s2]:
			var v := [p0 - s, p0 + s, p1 + s, p1 - s]
			var uv := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
			for k in [0, 1, 2, 0, 2, 3]:
				st.set_uv(uv[k])
				st.add_vertex(v[k])
	mi.mesh = st.commit()
	mi.global_transform = Transform3D.IDENTITY
	mi.visible = true
	var m := mi.material_override as ShaderMaterial
	m.set_shader_parameter("color", col)
	m.set_shader_parameter("intensity", 4.0)
	m.set_shader_parameter("fade", 1.0)
	_active.append({"node": mi, "t": 0.0, "life": life, "kind": "beam"})

## Sky lightning strike (Tempest's ult / storm): bolt from high above plus ground effects.
func sky_strike(pos: Vector3, col := Color(0.6, 0.9, 1.0)) -> void:
	var top := pos + Vector3(randf_range(-3, 3), 28.0, randf_range(-3, 3))
	lightning(top, pos, col, 0.9, 0.3, 2)
	impact(pos + Vector3(0, 0.3, 0), col, 1.6)
	shockwave(pos, col, 4.0, 0.35)
	light_flash(pos, col, 6.0, 14.0, 0.18)

# ------------------------------------------------------------------ update

func _process(delta: float) -> void:
	var i := 0
	while i < _active.size():
		var a: Dictionary = _active[i]
		a["t"] += delta
		var k: float = clamp(a["t"] / a["life"], 0.0, 1.0)
		var n: Node3D = a["node"]
		match a["kind"]:
			"ball":
				n.scale = Vector3.ONE * a["r"] * (0.3 + 0.9 * ease(k, 0.4))
				var c: Color = a["col"]
				((n as MeshInstance3D).material_override as StandardMaterial3D).albedo_color = Color(c.r, c.g, c.b, c.a * (1.0 - k))
			"ring":
				n.scale = Vector3.ONE * a["r"] * ease(k, 0.5)
				((n as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("fade", 1.0 - k)
			"marker":
				((n as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("fade", 0.5 + 0.5 * sin(a["t"] * 14.0))
			"beam":
				((n as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("fade", 1.0 - ease(k, 3.0))
			"light":
				(n as OmniLight3D).light_energy = a["e"] * (1.0 - k)
		if a["t"] >= a["life"]:
			n.visible = false
			_active.remove_at(i)
		else:
			i += 1
