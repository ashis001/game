extends Node3D
## A real-looking fire: two layered shader flames (fire.gdshader), glowing embers that
## rise and drift, dark smoke curling up and spreading, and a flickering warm light.
## `size` is roughly the flame height in metres. Used for torches, campfires and
## burning ground.

const SHADER := preload("res://shaders/fire.gdshader")
static var _noise: NoiseTexture2D
static var _ember_mat: StandardMaterial3D
static var _smoke_mat: StandardMaterial3D

var size := 1.0
var smoke := true
var light_energy := 2.5
var _light: OmniLight3D
var _t := 0.0
var parts := "fes"   # f = flames, e = embers, s = smoke (for testing)

func setup(flame_size := 1.0, with_smoke := true, light := 2.5) -> Node3D:
	size = flame_size
	smoke = with_smoke
	light_energy = light
	return self

func _ready() -> void:
	_t = randf() * 10.0
	if _noise == null:
		_noise = NoiseTexture2D.new()
		_noise.seamless = true
		_noise.width = 128
		_noise.height = 128
		_noise.generate_mipmaps = true
		var fn := FastNoiseLite.new()
		fn.frequency = 0.035
		fn.fractal_octaves = 3
		_noise.noise = fn
	# flames: a wide dim back layer and a tighter bright front layer
	for layer in ([[1.0, 1.15, 0.85, 0.0], [0.65, 0.8, 1.15, 0.5], [0.8, 0.95, 0.9, 1.1]] if "f" in parts else []):
		var q := QuadMesh.new()
		q.size = Vector2(1, 1)
		q.center_offset = Vector3(0, 0.5, 0)
		var m := ShaderMaterial.new()
		m.shader = SHADER
		m.set_shader_parameter("noise_tex", _noise)
		m.set_shader_parameter("intensity", layer[2])
		m.set_shader_parameter("seed", randf() * 10.0 + layer[3])
		m.set_shader_parameter("speed", 1.0 + layer[3] * 0.4)
		q.material = m
		var mi := MeshInstance3D.new()
		mi.mesh = q
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.scale = Vector3(size * 1.5 * layer[0], size * 1.7 * layer[1], 1.0)
		mi.position.y = -size * 0.04
		add_child(mi)
	if "e" in parts:
		_add_embers()
	if smoke and "s" in parts and not Settings.is_lite():
		_add_smoke()
	if light_energy > 0.0:
		_light = OmniLight3D.new()
		_light.light_color = Color(1.0, 0.55, 0.22)
		_light.light_energy = light_energy
		_light.omni_range = 3.0 + size * 5.0
		_light.position.y = size * 0.45
		add_child(_light)

func _process(delta: float) -> void:
	if _light == null:
		return
	_t += delta
	var flick := 0.82 + 0.1 * sin(_t * 13.0) + 0.06 * sin(_t * 23.7 + 1.3) + 0.05 * sin(_t * 5.1)
	_light.light_energy = light_energy * flick

func _add_embers() -> void:
	if _ember_mat == null:
		_ember_mat = StandardMaterial3D.new()
		_ember_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_ember_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_ember_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_ember_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		_ember_mat.billboard_keep_scale = true
		_ember_mat.vertex_color_use_as_albedo = true
		var g := GradientTexture2D.new()
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(0.5, 0.5)
		g.fill_to = Vector2(0.5, 0.0)
		var gr := Gradient.new()
		gr.set_color(0, Color(1, 1, 1, 1))
		gr.set_color(1, Color(1, 1, 1, 0))
		g.gradient = gr
		_ember_mat.albedo_texture = g
	var e := CPUParticles3D.new()
	e.amount = 6 if Settings.is_lite() else 14
	e.lifetime = 1.8
	var q := QuadMesh.new()
	q.material = _ember_mat
	e.mesh = q
	e.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	e.emission_sphere_radius = size * 0.2
	e.direction = Vector3.UP
	e.spread = 25.0
	e.initial_velocity_min = size * 0.9
	e.initial_velocity_max = size * 2.0
	e.gravity = Vector3(0.15, 0.4, 0)
	e.damping_min = 0.3
	e.damping_max = 0.8
	e.tangential_accel_min = -1.5
	e.tangential_accel_max = 1.5
	e.scale_amount_min = 0.018 + size * 0.01
	e.scale_amount_max = 0.03 + size * 0.018
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	ramp.colors = PackedColorArray([Color(1.0, 0.85, 0.4, 1), Color(1.0, 0.45, 0.08, 0.9), Color(0.7, 0.12, 0.02, 0)])
	e.color_ramp = ramp
	e.position.y = size * 0.25
	add_child(e)

func _add_smoke() -> void:
	if _smoke_mat == null:
		_smoke_mat = StandardMaterial3D.new()
		_smoke_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_smoke_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_smoke_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		_smoke_mat.billboard_keep_scale = true
		_smoke_mat.vertex_color_use_as_albedo = true
		_smoke_mat.albedo_texture = smoke_tex()
		_smoke_mat.proximity_fade_enabled = true
		_smoke_mat.proximity_fade_distance = 0.8
	var s := CPUParticles3D.new()
	s.amount = 10
	s.lifetime = 3.6
	var q := QuadMesh.new()
	q.material = _smoke_mat
	s.mesh = q
	s.direction = Vector3.UP
	s.spread = 12.0
	s.initial_velocity_min = 0.5 + size * 0.3
	s.initial_velocity_max = 0.8 + size * 0.5
	s.gravity = Vector3(0.25, 0.15, 0.05)
	s.damping_min = 0.2
	s.damping_max = 0.5
	s.angle_min = -180.0
	s.angle_max = 180.0
	s.angular_velocity_min = -20.0
	s.angular_velocity_max = 20.0
	s.scale_amount_min = size * 0.7
	s.scale_amount_max = size * 1.1
	var sc := Curve.new()
	sc.max_value = 3.0
	sc.add_point(Vector2(0, 0.5))
	sc.add_point(Vector2(1, 2.0))
	s.scale_amount_curve = sc
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.18, 0.6, 1.0])
	ramp.colors = PackedColorArray([Color(0.3, 0.26, 0.24, 0.0), Color(0.34, 0.32, 0.32, 0.45), Color(0.5, 0.5, 0.52, 0.25), Color(0.6, 0.6, 0.62, 0.0)])
	s.color_ramp = ramp
	s.position.y = size * 0.75
	add_child(s)

static var _smoke_tex: ImageTexture
## Soft, billowy puff: a round falloff with cloudy noise inside, no hard grain.
static func smoke_tex() -> ImageTexture:
	if _smoke_tex:
		return _smoke_tex
	var n := FastNoiseLite.new()
	n.frequency = 0.06
	n.fractal_octaves = 4
	var img := Image.create(96, 96, false, Image.FORMAT_RGBA8)
	for y in 96:
		for x in 96:
			var d := Vector2(x - 47.5, y - 47.5).length() / 47.5
			var fall := clampf(1.0 - d, 0.0, 1.0)
			fall = fall * fall * (3.0 - 2.0 * fall)
			var v := n.get_noise_2d(x, y) * 0.5 + 0.5
			var a := clampf(fall * (0.45 + v * 0.9), 0.0, 1.0)
			img.set_pixel(x, y, Color(0.75 + v * 0.25, 0.75 + v * 0.25, 0.75 + v * 0.25, a))
	img.generate_mipmaps()
	_smoke_tex = ImageTexture.create_from_image(img)
	return _smoke_tex
