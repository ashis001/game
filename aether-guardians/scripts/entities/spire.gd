extends Node3D
## The Aether Spire: TowerHealthSystem + visuals (rotating rings, flowing conduits, core light, damage stages).

signal damaged(amount: float, hp: float, max_hp: float)
signal destroyed

var max_hp := 3000.0
var hp := 3000.0
var rings: Array[Node3D] = []
var core_light: OmniLight3D
var core_mat: ShaderMaterial
var conduit_mat: ShaderMaterial
var tower_meshes: Array[MeshInstance3D] = []
var _smoke: Array[GPUParticles3D] = []
var _fires: Array[GPUParticles3D] = []
var _stage := 0
var _hit_flash := 0.0
var dead := false

const RADIUS := 6.5   # enemies hit the Spire's surface around this radius

func _ready() -> void:
	var sc: Node3D = load("res://assets/props/spire.glb").instantiate()
	add_child(sc)
	sc.scale = Vector3.ONE * 0.92
	conduit_mat = Mats.shader("res://shaders/conduit.gdshader")
	core_mat = Mats.shader("res://shaders/glow.gdshader", {"energy": 3.0, "pulse": 0.15, "tint": Color(0.7, 0.95, 1.0)})
	for mi in sc.find_children("*", "MeshInstance3D", true, false):
		var m: MeshInstance3D = mi
		var nm := String(m.name)
		if nm.begins_with("ring"):
			rings.append(m)
		if nm.begins_with("conduit"):
			m.material_override = conduit_mat
			continue
		if nm.begins_with("core"):
			m.material_override = core_mat
			continue
		for i in m.mesh.get_surface_count():
			var src := m.mesh.surface_get_material(i)
			var k := src.resource_name if src else "metal"
			var kind := "glow" if k.begins_with("glow") else "metal"
			m.set_surface_override_material(i, Mats.char_mat(kind, Color(0.3, 0.6, 1.0), Color(0.8, 1.0, 1.0)))
		if nm.begins_with("tower") or nm.begins_with("base"):
			tower_meshes.append(m)
	core_light = OmniLight3D.new()
	core_light.position = Vector3(0, 19.8, 0)
	core_light.light_color = Color(0.45, 0.8, 1.0)
	core_light.light_energy = 4.0
	core_light.omni_range = 34.0
	core_light.omni_attenuation = 1.2
	add_child(core_light)
	var base_light := OmniLight3D.new()
	base_light.position = Vector3(0, 3.0, 0)
	base_light.light_color = Color(0.4, 0.75, 1.0)
	base_light.light_energy = 1.6
	base_light.omni_range = 16.0
	add_child(base_light)
	# damage emitters around the shaft (activated by stage)
	for i in 3:
		var a := TAU * i / 3.0 + 0.4
		var p := Vector3(cos(a) * 2.4, 9.0 + i * 3.5, sin(a) * 2.4)
		_smoke.append(_make_smoke(p))
		_fires.append(_make_fire(p + Vector3(0, -0.5, 0)))

func _process(delta: float) -> void:
	var spd := 0.4 + 1.2 * (hp / max_hp)
	if rings.size() >= 3:
		rings[0].rotate_y(delta * 0.6 * spd)
		rings[1].rotate_y(-delta * 0.35 * spd)
		rings[1].rotation.x = sin(Time.get_ticks_msec() * 0.0004) * 0.18
		rings[2].rotate_y(delta * 1.1 * spd)
	_hit_flash = max(0.0, _hit_flash - delta * 3.0)
	var frac := hp / max_hp
	core_light.light_energy = 3.0 + 1.5 * frac + _hit_flash * 6.0 + (randf() * 1.5 if frac < 0.3 else 0.0)
	core_light.light_color = Color(0.45, 0.8, 1.0).lerp(Color(1.0, 0.35, 0.25), 1.0 - frac)
	core_mat.set_shader_parameter("tint", Color(0.7, 0.95, 1.0).lerp(Color(1.0, 0.45, 0.35), 1.0 - frac))
	conduit_mat.set_shader_parameter("health", frac)

func take_damage(amount: float) -> void:
	if dead:
		return
	hp = max(0.0, hp - amount)
	_hit_flash = 1.0
	damaged.emit(amount, hp, max_hp)
	var frac := hp / max_hp
	var stage := 0
	if frac < 0.66:
		stage = 1
	if frac < 0.33:
		stage = 2
	if stage != _stage:
		_stage = stage
		_apply_stage()
	if hp <= 0.0:
		dead = true
		destroyed.emit()

func heal(amount: float) -> void:
	hp = min(max_hp, hp + amount)

func _apply_stage() -> void:
	for i in _smoke.size():
		_smoke[i].emitting = _stage >= 1 and i <= _stage
		_fires[i].emitting = _stage >= 2 and i < 2
	# scorch the shaft: swap to a darkened, ember-rimmed armour material
	var scorched := Mats.char_mat("metal", Color(1.0, 0.35, 0.15) if _stage >= 2 else Color(0.6, 0.45, 0.4))
	for m in tower_meshes:
		for i in m.mesh.get_surface_count():
			var src := m.mesh.surface_get_material(i)
			if src and not src.resource_name.begins_with("glow"):
				m.set_surface_override_material(i, scorched)

func _make_smoke(p: Vector3) -> GPUParticles3D:
	var ps := GPUParticles3D.new()
	ps.position = p
	ps.amount = 24
	ps.lifetime = 3.5
	ps.emitting = false
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0.2, 1, 0)
	pm.spread = 12.0
	pm.initial_velocity_min = 1.5
	pm.initial_velocity_max = 2.5
	pm.gravity = Vector3(0.4, 0.3, 0)
	pm.scale_min = 1.2
	pm.scale_max = 2.2
	var curve := CurveTexture.new()
	var c := Curve.new(); c.add_point(Vector2(0, 0.4)); c.add_point(Vector2(1, 1.6))
	curve.curve = c
	pm.scale_curve = curve
	var grad := Gradient.new()
	grad.set_color(0, Color(0.15, 0.15, 0.17, 0.75))
	grad.set_color(1, Color(0.1, 0.1, 0.1, 0.0))
	var gt := GradientTexture1D.new(); gt.gradient = grad
	pm.color_ramp = gt
	ps.process_material = pm
	ps.draw_pass_1 = _soft_quad(Color(1, 1, 1, 1), false)
	add_child(ps)
	return ps

func _make_fire(p: Vector3) -> GPUParticles3D:
	var ps := GPUParticles3D.new()
	ps.position = p
	ps.amount = 20
	ps.lifetime = 0.8
	ps.emitting = false
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 20.0
	pm.initial_velocity_min = 2.0
	pm.initial_velocity_max = 3.5
	pm.gravity = Vector3(0, 1.0, 0)
	pm.scale_min = 0.6
	pm.scale_max = 1.1
	var grad := Gradient.new()
	grad.set_color(0, Color(3.0, 1.6, 0.4, 1))
	grad.set_color(1, Color(1.5, 0.2, 0.05, 0))
	var gt := GradientTexture1D.new(); gt.gradient = grad
	pm.color_ramp = gt
	ps.process_material = pm
	ps.draw_pass_1 = _soft_quad(Color(1, 1, 1, 1), true)
	add_child(ps)
	return ps

static var _soft_tex: Texture2D

static func soft_texture() -> Texture2D:
	if _soft_tex:
		return _soft_tex
	var g := GradientTexture2D.new()
	g.width = 64; g.height = 64
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5); g.fill_to = Vector2(1.0, 0.5)
	var gr := Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 1)); gr.set_color(1, Color(1, 1, 1, 0))
	g.gradient = gr
	_soft_tex = g
	return g

static func _soft_quad(col: Color, additive: bool) -> QuadMesh:
	var q := QuadMesh.new()
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = soft_texture()
	m.albedo_color = col
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	q.material = m
	return q
