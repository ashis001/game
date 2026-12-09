extends Node
## Visual-effect helpers: slash arcs, sparks, damage numbers, shake, hit-stop, rings.

var scene_root: Node3D
var camera_rig: Node
var _arc_mesh: ArrayMesh
var _slash_shader: Shader
var _ring_shader: Shader
var _spark_mat: StandardMaterial3D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_slash_shader = load("res://shaders/slash.gdshader")
	_ring_shader = load("res://shaders/ring.gdshader")
	_arc_mesh = _make_arc(1.0, 0.55, 150.0, 24)
	_spark_mat = StandardMaterial3D.new()
	_spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_spark_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_spark_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_spark_mat.vertex_color_use_as_albedo = true
	_spark_mat.albedo_texture = load("res://scripts/world.gd").soft_dot()

func _make_arc(outer: float, inner: float, degrees: float, segs: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := deg_to_rad(degrees) * 0.5
	for i in segs:
		var t0 := float(i) / segs
		var t1 := float(i + 1) / segs
		var a0: float = lerp(-half, half, t0)
		var a1: float = lerp(-half, half, t1)
		var p := [
			[Vector3(sin(a0) * inner, 0, cos(a0) * inner), Vector2(t0, 0)],
			[Vector3(sin(a0) * outer, 0, cos(a0) * outer), Vector2(t0, 1)],
			[Vector3(sin(a1) * outer, 0, cos(a1) * outer), Vector2(t1, 1)],
			[Vector3(sin(a1) * inner, 0, cos(a1) * inner), Vector2(t1, 0)],
		]
		for idx in [0, 1, 2, 0, 2, 3]:
			st.set_uv(p[idx][1])
			st.add_vertex(p[idx][0])
	return st.commit()

func slash(origin: Vector3, yaw: float, reach: float, tilt: float, color: Color, mirror := false) -> void:
	if not scene_root:
		return
	var mi := MeshInstance3D.new()
	mi.mesh = _arc_mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = _slash_shader
	m.set_shader_parameter("color", color)
	mi.material_override = m
	scene_root.add_child(mi)
	mi.global_position = origin
	mi.rotation = Vector3(0, yaw, tilt)
	mi.scale = Vector3(-reach if mirror else reach, 1, reach)
	var tw := mi.create_tween()
	tw.tween_method(func(v: float): m.set_shader_parameter("progress", v), 0.0, 1.35, 0.16)
	tw.parallel().tween_method(func(v: float): m.set_shader_parameter("fade", v), 1.0, 0.0, 0.24).set_delay(0.06)
	tw.tween_callback(mi.queue_free)

func sparks(pos: Vector3, color: Color, count := 16, speed := 5.0, size := 0.12) -> void:
	if not scene_root:
		return
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = count
	p.lifetime = 0.45
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -9, 0)
	p.scale_amount_min = size * 0.5
	p.scale_amount_max = size
	var q := QuadMesh.new()
	q.material = _spark_mat
	p.mesh = q
	var g := Gradient.new()
	g.set_color(0, Color(color, 1.0))
	g.set_color(1, Color(color, 0.0))
	p.color_ramp = g
	scene_root.add_child(p)
	p.global_position = pos
	p.emitting = true
	get_tree().create_timer(0.8).timeout.connect(p.queue_free)

func number(pos: Vector3, text: String, color: Color, big := false) -> void:
	if not scene_root:
		return
	var l := Label3D.new()
	l.text = text
	var numeric := text.is_valid_int()
	l.font_size = 72 if big else (56 if numeric else 40)
	l.pixel_size = 0.0009
	l.fixed_size = true
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.modulate = color
	l.outline_size = 14
	l.outline_modulate = Color(0, 0, 0, 0.85)
	scene_root.add_child(l)
	l.global_position = pos + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
	var tw := l.create_tween()
	tw.tween_property(l, "global_position", l.global_position + Vector3(0, 1.2, 0), 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.35).set_delay(0.45)
	if big:
		l.scale = Vector3.ONE * 1.6
		tw.parallel().tween_property(l, "scale", Vector3.ONE, 0.18)
	tw.tween_callback(l.queue_free)

func shake(strength: float, duration := 0.25) -> void:
	if camera_rig:
		camera_rig.add_shake(strength, duration)

func hit_stop(duration := 0.06, scale := 0.05) -> void:
	if Engine.time_scale < 0.99 and Engine.time_scale < scale:
		return
	var prev := Engine.time_scale
	Engine.time_scale = scale
	get_tree().create_timer(duration, true, false, true).timeout.connect(func():
		if Engine.time_scale == scale:
			Engine.time_scale = prev if prev < 0.99 else 1.0)

## Dramatic slow motion for `duration` real seconds, then ease back to normal speed.
func slow_mo(duration := 0.4, scale := 0.35) -> void:
	Engine.time_scale = scale
	get_tree().create_timer(duration, true, false, true).timeout.connect(func():
		if Engine.time_scale == scale:
			Engine.time_scale = 1.0)

func ring(pos: Vector3, radius: float, duration: float, color := Color(1, 0.15, 0.1, 0.85)) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(2, 2)
	mi.mesh = q
	var m := ShaderMaterial.new()
	m.shader = _ring_shader
	m.set_shader_parameter("color", color)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scene_root.add_child(mi)
	mi.global_position = pos + Vector3(0, 0.08, 0)
	mi.scale = Vector3(radius, 1, radius)
	var tw := mi.create_tween()
	tw.tween_method(func(v: float): m.set_shader_parameter("fill", v), 0.0, 1.0, duration)
	tw.tween_method(func(v: float): m.set_shader_parameter("alpha_mult", v), 1.0, 0.0, 0.2)
	tw.tween_callback(mi.queue_free)
	return mi

func shockwave(pos: Vector3, radius: float, color: Color) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = _arc_mesh
	var full := _make_arc(1.0, 0.8, 360.0, 40)
	mi.mesh = full
	var m := ShaderMaterial.new()
	m.shader = _slash_shader
	m.set_shader_parameter("color", color)
	m.set_shader_parameter("progress", 1.6)
	mi.material_override = m
	scene_root.add_child(mi)
	mi.global_position = pos + Vector3(0, 0.25, 0)
	mi.scale = Vector3.ONE * 0.3
	var tw := mi.create_tween()
	tw.tween_property(mi, "scale", Vector3(radius, 1, radius), 0.35).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_method(func(v: float): m.set_shader_parameter("fade", v), 1.0, 0.0, 0.4)
	tw.tween_callback(mi.queue_free)

## Lightning bolt from the sky onto `pos`.
func lightning(pos: Vector3) -> void:
	if not scene_root:
		return
	var root := Node3D.new()
	scene_root.add_child(root)
	root.global_position = pos
	var mat := glow_material(Color(0.75, 0.88, 1.0), 8.0)
	var y := 14.0
	var p := Vector3(randf_range(-1, 1), y, randf_range(-1, 1))
	while y > 0.0:
		var ny: float = max(0.0, y - randf_range(1.2, 2.4))
		var np := Vector3(randf_range(-0.7, 0.7), ny, randf_range(-0.7, 0.7)) if ny > 0.0 else Vector3.ZERO
		var seg := MeshInstance3D.new()
		var bm := BoxMesh.new()
		var seg_len := p.distance_to(np)
		bm.size = Vector3(0.12, seg_len, 0.12)
		seg.mesh = bm
		seg.material_override = mat
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(seg)
		seg.position = (p + np) * 0.5
		var up := (p - np).normalized()
		seg.quaternion = Quaternion(Vector3.UP, up)
		p = np
		y = ny
	var light := OmniLight3D.new()
	light.light_color = Color(0.7, 0.85, 1.0)
	light.light_energy = 8.0
	light.omni_range = 14.0
	light.position.y = 3.0
	root.add_child(light)
	sparks(pos + Vector3(0, 0.3, 0), Color(0.7, 0.9, 1.0), 30, 7.0, 0.25)
	shockwave(pos, 2.5, Color(0.6, 0.85, 1.0))
	var tw := root.create_tween()
	tw.tween_property(light, "light_energy", 0.0, 0.3)
	tw.parallel().tween_property(root, "scale", Vector3(0.2, 1, 0.2), 0.3)
	tw.tween_callback(root.queue_free)

## A meteor falls onto `target` after a telegraph ring; `on_impact` runs when it lands.
func meteor(target: Vector3, delay: float, on_impact: Callable) -> void:
	if not scene_root:
		return
	ring(target, 5.5, delay, Color(1.0, 0.45, 0.15, 0.85))
	var m := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.9
	sm.height = 1.8
	m.mesh = sm
	m.material_override = glow_material(Color(1.0, 0.45, 0.15), 6.0)
	scene_root.add_child(m)
	var start := target + Vector3(-6, 22, -4)
	m.global_position = start
	var trail := trail_particles(Color(1.0, 0.5, 0.2))
	m.add_child(trail)
	trail.emitting = true
	var tw := m.create_tween()
	tw.tween_property(m, "global_position", target + Vector3(0, 0.5, 0), delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		sparks(target + Vector3(0, 0.5, 0), Color(1.0, 0.6, 0.25), 60, 10.0, 0.35)
		on_impact.call()
		m.queue_free())

func glow_material(color: Color, energy := 3.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m

func trail_particles(color: Color) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 24
	p.lifetime = 0.35
	p.local_coords = false
	p.direction = Vector3.UP
	p.spread = 180
	p.initial_velocity_min = 0.2
	p.initial_velocity_max = 0.8
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.12
	p.scale_amount_max = 0.25
	var q := QuadMesh.new()
	q.material = _spark_mat
	p.mesh = q
	var g := Gradient.new()
	g.set_color(0, Color(color, 0.9))
	g.set_color(1, Color(color, 0.0))
	p.color_ramp = g
	return p
