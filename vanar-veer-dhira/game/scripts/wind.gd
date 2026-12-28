class_name Wind extends Node3D
## Air turning around somebody: white ribbons, leaves pulled up from the ground. Follows its host, fades by itself.
static var ribbon: ArrayMesh; static var leaf: ImageTexture
var host: Node3D; var life := 0.8; var t := 0.0; var bands := []; var mat: StandardMaterial3D
static func around(raid: Node3D, who: Node3D, size := 1.0, time := 0.8, strength := 0.6) -> void:
	var w := Wind.new(); w.host = who; w.life = time; raid.add_child(w); w.global_position = who.global_position; w._make(size, strength) # only air: leaves and petals come from the trees, see breeze.gd
static func _ribbon() -> ArrayMesh: # a thin band on a circle, pointed at both ends, clear at its tail
	if ribbon: return ribbon
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := 96
	for i in n + 1:
		var u := float(i) / n; var a := u * 4.4; var o := Vector3(cos(a), u * 0.35, sin(a)); var h := 0.062 * sin(u * PI)
		for e in [1.0, -1.0]: s.set_color(Color(1, 1, 1, pow(1.0 - u, 0.8) if u > 0.08 else u / 0.08)); s.set_uv(Vector2(u, e * 0.5 + 0.5)); s.add_vertex(o * Vector3(1.0 + e * h * 0.5, 1, 1.0 + e * h * 0.5) + Vector3.UP * h * e)
	ribbon = s.commit(); return ribbon
static var soft_: GradientTexture2D
static func _soft() -> GradientTexture2D: # clear at both edges, so a ribbon of air has no hard side
	if soft_ == null: soft_ = GradientTexture2D.new(); soft_.width = 4; soft_.height = 64; soft_.fill_from = Vector2(0, 0); soft_.fill_to = Vector2(0, 1); var g := Gradient.new(); g.offsets = PackedFloat32Array([0.0, 0.5, 1.0]); g.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color(1, 1, 1, 0)]); g.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CUBIC; soft_.gradient = g
	return soft_
func _make(size: float, strength: float) -> void:
	mat = StandardMaterial3D.new(); mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mat.cull_mode = BaseMaterial3D.CULL_DISABLED; mat.vertex_color_use_as_albedo = true; mat.albedo_texture = _soft(); mat.albedo_color = Color(0.94, 1.0, 0.97, strength)
	for k in [[0.25, 0.70, 0.0, 0.0], [0.65, 0.95, 2.1, 0.12], [1.05, 0.80, 4.2, -0.15], [1.45, 0.60, 1.0, 0.1], [0.75, 1.05, 3.0, 0.75], [0.80, 1.00, 5.2, -0.8]]: # height, radius, start, lean
		var tilt := Node3D.new(); tilt.position.y = k[0] * size; tilt.rotation = Vector3(k[3], 0, k[3] * 0.6); add_child(tilt); var m := MeshInstance3D.new(); m.mesh = _ribbon(); m.material_override = mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.rotation.y = k[2]; m.scale = Vector3.ONE * k[1] * size; tilt.add_child(m); bands.append([m, k[1] * size, 11.0 + k[2]])
	set_meta("strength", strength)
func _process(dt: float) -> void:
	t += dt; if t >= life or not is_instance_valid(host): queue_free(); return
	var u := t / life; global_position = global_position.lerp(host.global_position, 1.0 - exp(-dt * 20.0)); mat.albedo_color.a = get_meta("strength") * smoothstep(0.0, 0.15, u) * (1.0 - smoothstep(0.55, 1.0, u))
	for b in bands: b[0].rotation.y += dt * b[2]; b[0].scale = Vector3.ONE * b[1] * (0.7 + u * 0.7)
static func leaves(raid: Node3D, p: Vector3, n: int, size := 1.0) -> void:
	if leaf == null:
		var im := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		for y in 32: for x in 32: var v := Vector2(x - 15.5, y - 15.5) / 15.5; var w := 0.42 * (1.0 - v.x * v.x); im.set_pixel(x, y, Color(1, 1, 1, 1.0 if absf(v.y) < w else 0.0) if absf(v.y) > 0.05 else Color(0.75, 0.75, 0.75, 1.0 if w > 0.05 else 0.0))
		leaf = ImageTexture.create_from_image(im)
	var q := CPUParticles3D.new(); q.amount = maxi(n, 4); q.lifetime = 1.5; q.one_shot = true; q.explosiveness = 0.75; q.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING; q.emission_ring_axis = Vector3.UP; q.emission_ring_radius = 0.8 * size; q.emission_ring_inner_radius = 0.4; q.emission_ring_height = 0.2; q.direction = Vector3.UP; q.spread = 35; q.initial_velocity_min = 1.6 * size; q.initial_velocity_max = 3.4 * size; q.gravity = Vector3(0, -2.6, 0); q.tangential_accel_min = 5.0; q.tangential_accel_max = 10.0; q.radial_accel_min = -3.0; q.radial_accel_max = -0.5; q.damping_min = 0.5; q.damping_max = 1.2; q.angle_min = -180; q.angle_max = 180; q.angular_velocity_min = -400; q.angular_velocity_max = 400; q.scale_amount_min = 0.6; q.scale_amount_max = 1.3
	var g := Gradient.new(); g.colors = PackedColorArray([Color(0.30, 0.62, 0.14), Color(0.62, 0.80, 0.22), Color(0.88, 0.72, 0.25)]); g.offsets = PackedFloat32Array([0.0, 0.6, 1.0]); q.color_initial_ramp = g
	var m := QuadMesh.new(); m.size = Vector2.ONE * 0.12; var s := StandardMaterial3D.new(); s.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; s.vertex_color_use_as_albedo = true; s.albedo_texture = leaf; s.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material = s; q.mesh = m; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; raid.add_child(q); q.global_position = p + Vector3.UP * 0.15; q.emitting = true; raid.get_tree().create_timer(1.9, false).timeout.connect(q.queue_free)
