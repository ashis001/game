extends Node
## Visual-effect helpers: slash arcs, impacts, sparks, dust, debris, damage numbers,
## shake, hit-stop/slow-motion, rings, lightning and meteors.
##
## One-shot particle bursts come from small per-kind pools that are re-armed with
## `restart()` instead of building new nodes, meshes and gradients on every hit
## (the old path allocated five resources per spark burst). Debris uses the pebble
## meshes from the Stylized Nature MegaKit (assets/vfx, CC0).

const POOL_CAP := 10
const PEBBLES := ["Pebble_Round_1", "Pebble_Round_3", "Pebble_Square_2", "Pebble_Square_4"]

var scene_root: Node3D
var camera_rig: Node
var _arc_mesh: ArrayMesh
var _ring_arc: ArrayMesh
var _slash_shader: Shader
var _ring_shader: Shader
var _spark_mat: StandardMaterial3D
var _streak_mat: StandardMaterial3D
var _flash_mat: StandardMaterial3D
var _dust_mat: StandardMaterial3D
var _spark_quad: QuadMesh
var _streak_mesh: ArrayMesh
var _flash_quad: QuadMesh
var _dust_quad: QuadMesh
var _pebble_meshes: Array = []
var _pools := {}
var _pool_root: Node

# time-scale control: hit-stop and slow motion share one owner, so overlapping
# requests can no longer leave the game stuck at a reduced speed
var _stop_until := 0.0
var _stop_scale := 1.0
var _slow_until := 0.0
var _slow_scale := 1.0
var _owns_scale := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_slash_shader = load("res://shaders/slash.gdshader")
	_ring_shader = load("res://shaders/ring.gdshader")
	_arc_mesh = _make_arc(1.0, 0.55, 150.0, 24)
	_ring_arc = _make_arc(1.0, 0.8, 360.0, 40)
	_spark_mat = StandardMaterial3D.new()
	_spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_spark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_spark_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_spark_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_spark_mat.vertex_color_use_as_albedo = true
	_spark_mat.albedo_texture = glow_dot()
	_spark_quad = QuadMesh.new()
	_spark_quad.material = _spark_mat
	# streaks: two crossed thin quads stretched along +Y, aligned to each spark's velocity
	_streak_mat = _spark_mat.duplicate()
	_streak_mat.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
	_streak_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_streak_mat.albedo_texture = _streak_tex()
	_streak_mesh = _make_streak()
	_streak_mesh.surface_set_material(0, _streak_mat)
	_flash_mat = _spark_mat.duplicate()
	_flash_mat.albedo_texture = _star_tex()
	_flash_mat.no_depth_test = true
	_flash_mat.render_priority = 2
	_flash_quad = QuadMesh.new()
	_flash_quad.material = _flash_mat
	_dust_mat = StandardMaterial3D.new()
	_dust_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_dust_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_dust_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_dust_mat.vertex_color_use_as_albedo = true
	_dust_mat.albedo_texture = _puff_tex()
	_dust_quad = QuadMesh.new()
	_dust_quad.material = _dust_mat
	for n in PEBBLES:
		var s: Node = load("res://assets/vfx/%s.gltf" % n).instantiate()
		for mi in s.find_children("*", "MeshInstance3D", true, false):
			_pebble_meshes.append((mi as MeshInstance3D).mesh)
			break
		s.free()

func _process(_d: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var want := 1.0
	if now < _stop_until:
		want = _stop_scale
	elif now < _slow_until:
		want = _slow_scale
	if want < 1.0:
		Engine.time_scale = want
		_owns_scale = true
	elif _owns_scale:
		Engine.time_scale = 1.0
		_owns_scale = false

# ---------------- textures and meshes ----------------

static var _glow: GradientTexture2D

## Soft glow with a small hot core (falls off faster than a linear dot, so it never reads as a ball).
static func glow_dot() -> GradientTexture2D:
	if _glow:
		return _glow
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.12, 0.35, 0.7, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.28), Color(1, 1, 1, 0.06), Color(1, 1, 1, 0)])
	_glow = GradientTexture2D.new()
	_glow.gradient = g
	_glow.fill = GradientTexture2D.FILL_RADIAL
	_glow.fill_from = Vector2(0.5, 0.5)
	_glow.fill_to = Vector2(1.0, 0.5)
	_glow.width = 64
	_glow.height = 64
	return _glow

func _streak_tex() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 16
	t.height = 4
	return t

## Four-point impact star drawn into a small image once.
func _star_tex() -> ImageTexture:
	var s := 64
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	for y in s:
		for x in s:
			var p := Vector2(x + 0.5, y + 0.5) / s * 2.0 - Vector2.ONE
			var r := p.length()
			var core: float = max(0.0, 1.0 - r * 2.2)
			var rays: float = max(0.0, 1.0 - abs(p.x) * 14.0) * max(0.0, 1.0 - abs(p.y)) + max(0.0, 1.0 - abs(p.y) * 14.0) * max(0.0, 1.0 - abs(p.x))
			var halo: float = max(0.0, 1.0 - r) * 0.25
			var a: float = clamp(core * core + rays * 0.9 + halo, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(img)

## Lumpy puff for dust (a few overlapping blobs, so it reads as smoke, not a disc).
## Billowy smoke puff: overlapping blobs eaten away by noise, lit from above so every
## puff has a bright crown and a shaded belly instead of a flat grey disc.
func _puff_tex() -> ImageTexture:
	var s := 128
	var img := Image.create(s, s, false, Image.FORMAT_RGBA8)
	var n := FastNoiseLite.new()
	n.seed = 3
	n.frequency = 0.05
	n.fractal_octaves = 4
	var blobs := [[Vector2(0.0, 0.08), 0.58], [Vector2(-0.33, -0.1), 0.4], [Vector2(0.34, -0.06), 0.38], [Vector2(0.04, -0.36), 0.36], [Vector2(-0.12, 0.38), 0.3]]
	for y in s:
		for x in s:
			var p := Vector2(x + 0.5, y + 0.5) / s * 2.0 - Vector2.ONE
			var a := 0.0
			for b in blobs:
				var d: float = (p - b[0]).length() / b[1]
				a = max(a, clamp(1.0 - d, 0.0, 1.0))
			var nz := n.get_noise_2d(x, y) * 0.5 + 0.5
			var dens: float = clamp(a * 1.35 - (1.0 - nz) * 0.5, 0.0, 1.0)
			var shade: float = lerp(0.58, 1.0, clamp(0.55 - p.y * 0.6 - p.x * 0.12 + (nz - 0.5) * 0.7, 0.0, 1.0))
			img.set_pixel(x, y, Color(shade, shade, shade * 0.97, smoothstep(0.0, 1.0, dens) * 0.82))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

var _plus_mat: StandardMaterial3D
var _plus_quad: QuadMesh
## Healing: chunky green plus signs that pop up around the hero and float away.
func heal_plus(pos: Vector3, count := 8, spread := 0.9) -> void:
	if not scene_root:
		return
	if _plus_mat == null:
		var S := 64
		var img := Image.create(S, S, false, Image.FORMAT_RGBA8)
		for y in S:
			for x in S:
				var ax := absf(x - S * 0.5 + 0.5)
				var ay := absf(y - S * 0.5 + 0.5)
				var inner := (ax < 7.0 and ay < 24.0) or (ay < 7.0 and ax < 24.0)
				var outer := (ax < 12.0 and ay < 29.0) or (ay < 12.0 and ax < 29.0)
				if inner:
					var hl := 1.0 if (x + y) < S * 0.9 else 0.85
					img.set_pixel(x, y, Color(0.55 * hl + 0.3, 1.0 * hl, 0.5 * hl + 0.25, 1))
				elif outer:
					img.set_pixel(x, y, Color(0.05, 0.35, 0.1, 1))
				else:
					img.set_pixel(x, y, Color(0, 0, 0, 0))
		img.generate_mipmaps()
		_plus_mat = StandardMaterial3D.new()
		_plus_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_plus_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_plus_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		_plus_mat.billboard_keep_scale = true
		_plus_mat.vertex_color_use_as_albedo = true
		_plus_mat.albedo_texture = ImageTexture.create_from_image(img)
		_plus_quad = QuadMesh.new()
		_plus_quad.material = _plus_mat
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.55
	p.amount = count
	p.lifetime = 1.3
	p.mesh = _plus_quad
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = spread
	p.direction = Vector3.UP
	p.spread = 15.0
	p.initial_velocity_min = 1.0
	p.initial_velocity_max = 1.9
	p.gravity = Vector3(0, 0.3, 0)
	p.damping_min = 0.6
	p.damping_max = 1.0
	p.scale_amount_min = 0.42
	p.scale_amount_max = 0.62
	var sc := Curve.new()
	sc.add_point(Vector2(0, 0.2))
	sc.add_point(Vector2(0.15, 1.15))
	sc.add_point(Vector2(0.3, 1.0))
	sc.add_point(Vector2(1, 0.7))
	p.scale_amount_curve = sc
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.7, 1.0])
	ramp.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	p.color_ramp = ramp
	scene_root.add_child(p)
	p.global_position = pos
	p.emitting = true
	get_tree().create_timer(2.0).timeout.connect(p.queue_free)
	# a soft green ring at the feet
	ring(Vector3(pos.x, pos.y - 0.9, pos.z), 1.4, 0.5, Color(0.35, 1.0, 0.5, 0.6))

## The game's chunky star, for UI (results screen).
func kstar_texture() -> Texture2D:
	if _kstar_mat == null:
		_init_kstar()
	return _kstar_mat.albedo_texture

var _kstar_mat: StandardMaterial3D
var _kstar_quad: QuadMesh
## Chunky five-point star with a darker rim, drawn once and tinted per particle.
func _init_kstar() -> void:
	var S := 96
	var img := Image.create(S, S, false, Image.FORMAT_RGBA8)
	var c := Vector2(S, S) * 0.5
	var outer := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 10:
		var ang := -PI * 0.5 + i * PI / 5.0
		outer.append(c + Vector2(cos(ang), sin(ang)) * S * (0.47 if i % 2 == 0 else 0.23))
		inner.append(c + Vector2(cos(ang), sin(ang)) * S * (0.37 if i % 2 == 0 else 0.17))
	for y in S:
		for x in S:
			var hit_o := 0
			var hit_i := 0
			for sy in 2:
				for sx in 2:
					var q := Vector2(x + 0.25 + sx * 0.5, y + 0.25 + sy * 0.5)
					hit_o += 1 if Geometry2D.is_point_in_polygon(q, outer) else 0
					hit_i += 1 if Geometry2D.is_point_in_polygon(q, inner) else 0
			if hit_o == 0:
				img.set_pixel(x, y, Color(1, 1, 1, 0))
				continue
			var v := 0.5 + 0.5 * float(hit_i) / 4.0
			# soft highlight toward the upper left of the face
			var hl: float = clamp(1.0 - (Vector2(x, y) - c + Vector2(S * 0.1, S * 0.12)).length() / (S * 0.2), 0.0, 1.0)
			v = min(1.0, v + hl * 0.25 * float(hit_i) / 4.0)
			img.set_pixel(x, y, Color(v, v, v, float(hit_o) / 4.0))
	img.generate_mipmaps()
	_kstar_mat = StandardMaterial3D.new()
	_kstar_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_kstar_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_kstar_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	_kstar_mat.vertex_color_use_as_albedo = true
	_kstar_mat.albedo_texture = ImageTexture.create_from_image(img)
	_kstar_quad = QuadMesh.new()
	_kstar_quad.material = _kstar_mat

const STAR_COLORS := [Color(1.8, 1.55, 0.35), Color(1.7, 0.75, 1.25), Color(0.6, 1.45, 1.8), Color(1.8, 1.7, 1.1)]
## A burst of spinning candy-coloured stars that pop out big, tumble and shrink away.
func stars(pos: Vector3, count := 10, speed := 6.0, size := 0.45) -> void:
	if not scene_root:
		return
	if _kstar_quad == null:
		_init_kstar()
	if Settings.is_lite():
		count = max(3, count / 2)
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = count
	p.lifetime = 0.8
	p.local_coords = false
	p.mesh = _kstar_quad
	p.direction = Vector3.UP
	p.spread = 80.0
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -9.0, 0)
	p.damping_min = 1.0
	p.damping_max = 2.5
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.angular_velocity_min = -600.0
	p.angular_velocity_max = 600.0
	p.scale_amount_min = size * 0.6
	p.scale_amount_max = size
	var sc := Curve.new()
	sc.max_value = 2.0
	sc.add_point(Vector2(0, 0.2))
	sc.add_point(Vector2(0.1, 1.3))
	sc.add_point(Vector2(0.3, 1.0))
	sc.add_point(Vector2(1, 0.0))
	p.scale_amount_curve = sc
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.34, 0.67, 1.0])
	g.colors = PackedColorArray(STAR_COLORS)
	p.color_initial_ramp = g
	scene_root.add_child(p)
	p.global_position = pos
	p.emitting = true
	get_tree().create_timer(1.3).timeout.connect(p.queue_free)

## One big star that pops out at the point of a huge hit and fades.
func star_pop(pos: Vector3, color := Color(1.8, 1.6, 0.5), size := 1.6) -> void:
	if not scene_root:
		return
	if _kstar_quad == null:
		_init_kstar()
	var m := _kstar_mat.duplicate() as StandardMaterial3D
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.vertex_color_use_as_albedo = false
	m.albedo_color = color
	m.render_priority = 3
	# never let a pop right in front of the lens fill the screen
	var vcam := scene_root.get_viewport().get_camera_3d()
	if vcam and vcam.global_position.distance_to(pos) < size * 2.5:
		return
	var q := QuadMesh.new()
	q.material = m
	var mi := MeshInstance3D.new()
	mi.mesh = q
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scene_root.add_child(mi)
	mi.global_position = pos
	mi.scale = Vector3.ONE * 0.1
	var tw := mi.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * size, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(m, "albedo_color:a", 0.0, 0.3).set_delay(0.18)
	tw.chain().tween_callback(mi.queue_free)

func _make_streak() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := 0.06
	for plane in [Vector3.RIGHT, Vector3.BACK]:
		var q := [Vector3(0, -0.5, 0) - plane * w, Vector3(0, -0.5, 0) + plane * w, Vector3(0, 0.5, 0) + plane * w, Vector3(0, 0.5, 0) - plane * w]
		var uv := [Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]
		for idx in [0, 1, 2, 0, 2, 3]:
			st.set_uv(uv[idx])
			st.add_vertex(q[idx])
	return st.commit()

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

# ---------------- pooled one-shot emitters ----------------

func _take(kind: String, make: Callable) -> CPUParticles3D:
	if _pool_root != scene_root:
		_pools.clear()
		_pool_root = scene_root
	var list: Array = (_pools.get(kind, []) as Array).filter(func(p): return is_instance_valid(p))
	_pools[kind] = list
	for p in list:
		if not p.emitting:
			return p
	if list.size() >= POOL_CAP:
		var oldest: CPUParticles3D = list.pop_front()
		list.append(oldest)
		return oldest
	var n: CPUParticles3D = make.call()
	n.one_shot = true
	n.explosiveness = 1.0
	n.emitting = false
	n.local_coords = false
	n.color_ramp = Gradient.new()
	scene_root.add_child(n)
	list.append(n)
	return n

func _fire(p: CPUParticles3D, pos: Vector3, count: int, color: Color, end_alpha := 0.0) -> void:
	var lite := Settings.is_lite()
	p.amount = maxi(1, count / 2 if lite else count)
	var g := p.color_ramp
	g.set_color(0, Color(color, color.a))
	g.set_color(g.get_point_count() - 1, Color(color, end_alpha))
	p.global_position = pos
	p.restart()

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
	m.set_shader_parameter("seed", randf() * 10.0)
	tw.tween_method(func(v: float): m.set_shader_parameter("progress", v), 0.0, 1.6, 0.13).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_method(func(v: float): m.set_shader_parameter("fade", v), 1.0, 0.0, 0.2).set_delay(0.07)
	tw.tween_callback(mi.queue_free)

func sparks(pos: Vector3, color: Color, count := 16, speed := 5.0, size := 0.12) -> void:
	if not scene_root:
		return
	var p := _take("spark", func():
		var e := CPUParticles3D.new()
		e.lifetime = 0.45
		e.direction = Vector3.UP
		e.spread = 180.0
		e.gravity = Vector3(0, -9, 0)
		e.mesh = _spark_quad
		return e)
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.scale_amount_min = size * 0.5
	p.scale_amount_max = size
	_fire(p, pos, count, Color(color, 1.0))

## Hot, fast streaks stretched along their flight (metal-on-bone hits, parries, lightning).
func streaks(pos: Vector3, color: Color, count := 12, speed := 9.0, length := 0.5) -> void:
	if not scene_root:
		return
	var p := _take("streak", func():
		var e := CPUParticles3D.new()
		e.lifetime = 0.28
		e.direction = Vector3.UP
		e.spread = 180.0
		e.gravity = Vector3(0, -14, 0)
		e.damping_min = 6.0
		e.damping_max = 12.0
		e.particle_flag_align_y = true
		e.mesh = _streak_mesh
		return e)
	p.initial_velocity_min = speed * 0.5
	p.initial_velocity_max = speed
	p.scale_amount_min = length * 0.6
	p.scale_amount_max = length
	_fire(p, pos, count, Color(color.r * 1.6, color.g * 1.6, color.b * 1.6, 1.0))

## Short-lived star flash at the point of contact.
func flash(pos: Vector3, color: Color, size := 1.1, time := 0.11) -> void:
	if not scene_root:
		return
	var mi := MeshInstance3D.new()
	mi.mesh = _flash_quad
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	scene_root.add_child(mi)
	mi.global_position = pos
	mi.scale = Vector3.ONE * size * 0.4
	mi.rotation.z = randf() * TAU
	var c := Color(color.r * 1.25, color.g * 1.15, color.b * 1.05, 0.9)
	var m: StandardMaterial3D = _flash_mat.duplicate()
	m.albedo_color = c
	mi.material_override = m
	var tw := mi.create_tween()
	tw.tween_property(mi, "scale", Vector3.ONE * size, time * 0.4).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(m, "albedo_color:a", 0.0, time).set_delay(time * 0.3)
	tw.tween_callback(mi.queue_free)

## Soft ground dust (footfalls, rolls, landings, slams).
func dust(pos: Vector3, count := 6, size := 0.5, spread := 1.2, color := Color(0.62, 0.58, 0.52, 0.32)) -> void:
	if not scene_root or Settings.is_lite() and count < 6:
		return
	var p := _take("dust", func():
		var e := CPUParticles3D.new()
		e.lifetime = 0.7
		e.direction = Vector3.UP
		e.spread = 80.0
		e.gravity = Vector3(0, 0.6, 0)
		e.damping_min = 2.5
		e.damping_max = 4.0
		e.angle_min = -180.0
		e.angle_max = 180.0
		e.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		e.emission_sphere_radius = 0.2
		var curve := Curve.new()
		curve.add_point(Vector2(0, 0.45))
		curve.add_point(Vector2(1, 1.0))
		e.scale_amount_curve = curve
		e.mesh = _dust_quad
		return e)
	p.initial_velocity_min = spread * 0.4
	p.initial_velocity_max = spread
	p.scale_amount_min = size * 0.6
	p.scale_amount_max = size
	# dust takes the colour of the biome's dirt, lifted a little so it reads against the ground
	var tint := color
	if Terrain.biome.has("dirt_b"):
		var d: Color = Terrain.biome["dirt_b"]
		tint = Color(min(1.0, d.r * 1.45 + 0.05), min(1.0, d.g * 1.45 + 0.05), min(1.0, d.b * 1.45 + 0.05), color.a)
	_fire(p, pos + Vector3(0, 0.15, 0), count, tint)
	# puffs swell in quickly and thin out slowly
	var g := p.color_ramp
	if g.get_point_count() < 3:
		g.add_point(0.18, tint)
	g.set_color(0, Color(tint, 0.0))
	g.set_offset(1, 0.18)
	g.set_color(1, tint)

## Pebbles kicked out of the ground (heavy blows, slams, lightning, meteors).
func debris(pos: Vector3, count := 8, force := 6.0) -> void:
	if not scene_root or _pebble_meshes.is_empty():
		return
	var kind := "debris%d" % (randi() % _pebble_meshes.size())
	var mesh: Mesh = _pebble_meshes[int(kind.substr(6))]
	var p := _take(kind, func():
		var e := CPUParticles3D.new()
		e.lifetime = 0.9
		e.direction = Vector3.UP
		e.spread = 55.0
		e.gravity = Vector3(0, -16, 0)
		e.particle_flag_rotate_y = true
		e.angle_min = -180.0
		e.angle_max = 180.0
		e.angular_velocity_min = -540.0
		e.angular_velocity_max = 540.0
		e.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		e.emission_sphere_radius = 0.35
		var curve := Curve.new()
		curve.add_point(Vector2(0, 1))
		curve.add_point(Vector2(0.75, 1))
		curve.add_point(Vector2(1, 0))
		e.scale_amount_curve = curve
		e.mesh = mesh
		return e)
	p.initial_velocity_min = force * 0.5
	p.initial_velocity_max = force
	p.scale_amount_min = 0.18
	p.scale_amount_max = 0.42
	_fire(p, pos + Vector3(0, 0.1, 0), count, Color(1, 1, 1, 1), 1.0)

## A foot or body breaking the water surface: droplets plus a spreading ripple ring.
func splash(pos: Vector3, strength := 1.0) -> void:
	if not scene_root:
		return
	var w := Vector3(pos.x, Terrain.WATER_LEVEL + 0.04, pos.z)
	ring(w, 0.9 * strength, 0.5, Color(0.9, 0.97, 1.0, 0.55))
	var p := _take("splash", func():
		var e := CPUParticles3D.new()
		e.direction = Vector3.UP
		e.spread = 35.0
		e.gravity = Vector3(0, -12.0, 0)
		e.scale_amount_min = 0.05
		e.scale_amount_max = 0.1
		e.mesh = _spark_quad
		return e)
	p.lifetime = 0.5
	p.initial_velocity_min = 1.5 * strength
	p.initial_velocity_max = 3.2 * strength
	_fire(p, w, int(10 * strength), Color(0.85, 0.95, 1.0, 0.8))

## Power gathering: sparks drawn in from a ring around `pos` and rising (weapon arts, spells).
func charge(pos: Vector3, color: Color, count := 28, radius := 1.5, time := 0.45) -> void:
	if not scene_root:
		return
	var p := _take("charge", func():
		var e := CPUParticles3D.new()
		e.explosiveness = 0.0
		e.direction = Vector3.UP
		e.spread = 10.0
		e.gravity = Vector3(0, 2.5, 0)
		e.radial_accel_min = -9.0
		e.radial_accel_max = -6.0
		e.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
		e.emission_ring_axis = Vector3.UP
		e.emission_ring_inner_radius = 0.0
		e.emission_ring_height = 0.2
		e.initial_velocity_min = 0.5
		e.initial_velocity_max = 1.5
		e.scale_amount_min = 0.08
		e.scale_amount_max = 0.16
		e.mesh = _spark_quad
		return e)
	p.lifetime = time
	p.emission_ring_radius = radius
	p.explosiveness = 0.0
	_fire(p, pos, count, Color(color.r * 1.5, color.g * 1.5, color.b * 1.5, 1.0))

## A burst of real light that lights up the surroundings for a moment.
func light_flash(pos: Vector3, color: Color, energy := 6.0, time := 0.25, reach := 9.0) -> void:
	if not scene_root:
		return
	var l := OmniLight3D.new()
	l.light_color = color
	l.light_energy = energy
	l.omni_range = reach
	l.shadow_enabled = false
	scene_root.add_child(l)
	l.global_position = pos
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, time).set_ease(Tween.EASE_OUT)
	tw.tween_callback(l.queue_free)

## Big radial blast: star flash, ring, shockwave, streaks, stones, dust and light.
func blast(pos: Vector3, color: Color, radius := 5.0) -> void:
	var g := Terrain.ground(Vector2(pos.x, pos.z))
	flash(pos + Vector3(0, 1.0, 0), color, radius * 0.7, 0.18)
	shockwave(g, radius, color)
	ring(g, radius * 0.6, 0.12, Color(color, 0.9))
	streaks(pos + Vector3(0, 0.8, 0), color, 22, 13.0, 0.8)
	sparks(pos + Vector3(0, 0.8, 0), color, 24, 7.0, 0.22)
	debris(g, 10, 7.5)
	dust(g, 12, 1.3, radius * 0.6)
	light_flash(pos + Vector3(0, 1.5, 0), color, 7.0, 0.3, radius * 2.0)

## A blade or blunt blow connecting: a thin cut-line across the hit, a small hot flash
## in the hit colour, hot streaks and embers (heavy: a second cross cut, dust and stones).
func impact(pos: Vector3, color: Color, heavy := false) -> void:
	var hot := color.lerp(Color(1.0, 0.55, 0.2), 0.35)
	flash(pos, hot, 0.95 if heavy else 0.6, 0.12 if heavy else 0.08)
	cut(pos, color, 1.9 if heavy else 1.3)
	if heavy:
		cut(pos, hot, 1.5, PI * 0.5)
	streaks(pos, hot, 16 if heavy else 9, 12.0 if heavy else 9.0, 0.55 if heavy else 0.38)
	sparks(pos, hot, 12 if heavy else 6, 3.5, 0.1)
	if heavy:
		var g := Terrain.ground(Vector2(pos.x, pos.z))
		dust(g, 8, 0.9, 1.8)
		debris(g, 6, 5.0)
		stars(pos, 5, 5.0, 0.35)

var _cut_shader: Shader
## Anime-style hit line: a razor-thin lens of light across the point of contact, facing
## the camera, that stretches out and collapses in about a tenth of a second.
func cut(pos: Vector3, color: Color, length := 1.3, roll := 0.0) -> void:
	if not scene_root:
		return
	var cam := scene_root.get_viewport().get_camera_3d()
	if cam == null:
		return
	if _cut_shader == null:
		_cut_shader = Shader.new()
		_cut_shader.code = """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, depth_test_disabled;
uniform vec4 color : source_color = vec4(1.0);
uniform float fade = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float w = 1.0 - abs(p.x);
	float lens = 1.0 - smoothstep(0.0, max(w * w, 0.001), abs(p.y));
	float core = 1.0 - smoothstep(0.0, max(w * w * 0.35, 0.001), abs(p.y));
	ALBEDO = mix(color.rgb * 2.0, vec3(3.0), core);
	ALPHA = clamp(lens * fade * color.a, 0.0, 1.0);
}"""
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	mi.mesh = q
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = _cut_shader
	m.set_shader_parameter("color", Color(color, 1.0))
	mi.material_override = m
	scene_root.add_child(mi)
	mi.global_position = pos
	mi.look_at(cam.global_position, Vector3.UP)
	mi.rotate_object_local(Vector3.FORWARD, roll + randf_range(-0.9, 0.9))
	mi.scale = Vector3(length * 0.5, length * 0.14, 1)
	var tw := mi.create_tween()
	tw.tween_property(mi, "scale", Vector3(length * 1.25, length * 0.1, 1), 0.06).set_ease(Tween.EASE_OUT)
	tw.tween_property(mi, "scale", Vector3(length * 1.45, 0.005, 1), 0.08)
	tw.parallel().tween_method(func(v: float): m.set_shader_parameter("fade", v), 1.0, 0.0, 0.08)
	tw.tween_callback(mi.queue_free)

var _crack_tex: ImageTexture
## Radial ground cracks (drawn once): jagged fissures from the centre with side branches.
func _make_crack_tex() -> ImageTexture:
	var S := 256
	var img := Image.create(S, S, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var c := Vector2(S, S) * 0.5
	var lines: Array = []
	for i in 11:
		var a := TAU * float(i) / 11.0 + rng.randf_range(-0.2, 0.2)
		lines.append([c, a, S * rng.randf_range(0.32, 0.48), 3.2])
	while not lines.is_empty():
		var l: Array = lines.pop_back()
		var p: Vector2 = l[0]
		var a: float = l[1]
		var length: float = l[2]
		var w: float = l[3]
		var travelled := 0.0
		while travelled < length:
			a += rng.randf_range(-0.35, 0.35)
			var step := Vector2(cos(a), sin(a)) * 2.0
			var t := travelled / length
			var r: float = max(0.6, w * (1.0 - t))
			for dy in range(-3, 4):
				for dx in range(-3, 4):
					var q := p + Vector2(dx, dy)
					var d := Vector2(dx, dy).length()
					if d <= r and q.x >= 0 and q.y >= 0 and q.x < S and q.y < S:
						var al: float = clamp(1.0 - d / (r + 0.5), 0.0, 1.0) * (1.0 - t * 0.5)
						var old := img.get_pixel(int(q.x), int(q.y))
						img.set_pixel(int(q.x), int(q.y), Color(0.05, 0.035, 0.03, max(old.a, al)))
			p += step
			travelled += 2.0
			if w > 1.2 and rng.randf() < 0.025:
				lines.append([p, a + rng.randf_range(0.5, 1.1) * (1 if rng.randf() < 0.5 else -1), (length - travelled) * 0.5, w * 0.55])
	# scorched centre
	for y in S:
		for x in S:
			var d := Vector2(x, y).distance_to(c) / (S * 0.5)
			var s: float = clamp(1.0 - d * 3.2, 0.0, 1.0) * 0.55
			if s > 0.0:
				var old := img.get_pixel(x, y)
				img.set_pixel(x, y, Color(0.06, 0.045, 0.035, max(old.a, s)))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)

## A heavy blow that hits the ground like an earthquake: fissures crack open under it,
## a ring of dust rolls outward, rocks fly, the camera rattles and the ground rumbles.
func quake(pos: Vector3, radius := 3.5, color := Color(1.0, 0.6, 0.3), strength := 1.0) -> void:
	if not scene_root:
		return
	var g := Terrain.ground(Vector2(pos.x, pos.z))
	shake(0.4 + strength * 1.1, 0.4 + strength * 0.3)
	if strength >= 0.8:
		hit_stop(0.07, 0.08)
	# fissures
	if _crack_tex == null:
		_crack_tex = _make_crack_tex()
	var dec := Decal.new()
	dec.texture_albedo = _crack_tex
	dec.size = Vector3(radius * 2.2, 3.0, radius * 2.2)
	dec.upper_fade = 0.3
	dec.lower_fade = 0.3
	dec.cull_mask = 1
	scene_root.add_child(dec)
	dec.global_position = g + Vector3(0, 0.5, 0)
	dec.rotation.y = randf() * TAU
	dec.modulate = Color(1, 1, 1, 1)
	dec.scale = Vector3(0.4, 1, 0.4)
	var tw := dec.create_tween()
	tw.tween_property(dec, "scale", Vector3.ONE, 0.12).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
	tw.tween_interval(2.2)
	tw.tween_property(dec, "modulate:a", 0.0, 1.4)
	tw.tween_callback(dec.queue_free)
	# glowing seams for a moment
	var hot := Decal.new()
	hot.texture_albedo = _crack_tex
	hot.texture_emission = _crack_tex
	hot.emission_energy = 6.0
	hot.modulate = Color(color.r * 2.0, color.g * 1.4, color.b, 1.0)
	hot.size = dec.size
	scene_root.add_child(hot)
	hot.global_position = dec.global_position
	hot.rotation.y = dec.rotation.y
	var tw2 := hot.create_tween()
	tw2.tween_property(hot, "modulate:a", 0.0, 0.7).set_delay(0.15)
	tw2.tween_callback(hot.queue_free)
	# rolling dust ring
	var ring_dust := CPUParticles3D.new()
	ring_dust.one_shot = true
	ring_dust.explosiveness = 0.95
	ring_dust.amount = 14 if Settings.is_lite() else 28
	ring_dust.lifetime = 1.4
	ring_dust.local_coords = false
	ring_dust.mesh = _dust_quad
	ring_dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	ring_dust.emission_ring_axis = Vector3.UP
	ring_dust.emission_ring_radius = radius * 0.35
	ring_dust.emission_ring_inner_radius = radius * 0.2
	ring_dust.emission_ring_height = 0.1
	ring_dust.direction = Vector3.UP
	ring_dust.spread = 20.0
	ring_dust.initial_velocity_min = 0.4
	ring_dust.initial_velocity_max = 1.2
	ring_dust.radial_accel_min = radius * 2.2
	ring_dust.radial_accel_max = radius * 3.2
	ring_dust.damping_min = 2.5
	ring_dust.damping_max = 4.0
	ring_dust.gravity = Vector3(0, 0.3, 0)
	ring_dust.angle_min = -180.0
	ring_dust.angle_max = 180.0
	ring_dust.angular_velocity_min = -40.0
	ring_dust.angular_velocity_max = 40.0
	ring_dust.scale_amount_min = radius * 0.35
	ring_dust.scale_amount_max = radius * 0.6
	var sc := Curve.new()
	sc.add_point(Vector2(0, 0.4))
	sc.add_point(Vector2(0.3, 1.0))
	sc.add_point(Vector2(1, 1.4))
	ring_dust.scale_amount_curve = sc
	var dg := Gradient.new()
	var dcol := Color(0.66, 0.6, 0.52)
	dg.set_color(0, Color(dcol, 0.55))
	dg.set_color(1, Color(dcol, 0.0))
	ring_dust.color_ramp = dg
	scene_root.add_child(ring_dust)
	ring_dust.global_position = g + Vector3(0, 0.3, 0)
	ring_dust.emitting = true
	get_tree().create_timer(2.0).timeout.connect(ring_dust.queue_free)
	shockwave(g, radius * 1.2, color)
	flash(g + Vector3(0, 0.6, 0), color, radius * 0.5, 0.14)
	debris(g, 10 if strength >= 0.8 else 6, 6.0 + strength * 3.0)
	streaks(g + Vector3(0, 0.4, 0), color, 14, 10.0, 0.6)
	if strength >= 0.8:
		stars(g + Vector3(0, 0.5, 0), int(8 + strength * 8), 6.0 + strength * 2.0, 0.5)
	light_flash(g + Vector3(0, 1.0, 0), color, 5.0 * strength, 0.25, radius * 2.5)
	Sfx.play("quake")

func number(pos: Vector3, text: String, color: Color, big := false) -> void:
	if not scene_root:
		return
	# words (GUARD BREAK, BLOCKED, +XP...) are noise: only plain damage numbers are shown
	if not text.trim_suffix("!").is_valid_int():
		return
	var g = scene_root
	if "finisher_busy" in g and g.finisher_busy:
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

## Freeze-frame on impact for `duration` real seconds. A deeper (smaller) scale wins
## while both are running; when it ends, any slow motion still in progress resumes.
func hit_stop(duration := 0.06, scale := 0.05) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now < _stop_until and _stop_scale <= scale:
		_stop_until = max(_stop_until, now + duration)
		return
	_stop_scale = scale
	_stop_until = now + duration
	_process(0.0)

## Dramatic slow motion for `duration` real seconds, then back to normal speed.
func slow_mo(duration := 0.4, scale := 0.35) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	_slow_scale = scale if now >= _slow_until else min(scale, _slow_scale)
	_slow_until = max(_slow_until, now + duration)
	_process(0.0)

## Drop any hit-stop or slow motion at once (scene reloads, menus).
func reset_time() -> void:
	_stop_until = 0.0
	_slow_until = 0.0
	_owns_scale = false
	Engine.time_scale = 1.0

func ring(pos: Vector3, radius: float, duration: float, color := Color(1, 0.15, 0.1, 0.85)) -> MeshInstance3D:
	if not scene_root:
		return null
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
	if not scene_root:
		return
	var mi := MeshInstance3D.new()
	mi.mesh = _ring_arc
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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

## Lightning bolt from the sky onto `pos`: a white-hot core inside a wide blue glow,
## a flash of light, a scorch ring, and stones and dust thrown up where it lands.
var _bolt_shader: Shader
## Jagged camera-facing ribbon from `pts` (glow falls off across its width).
func _bolt_mesh(pts: Array, width: float, cam_pos: Vector3) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var dir := (b - a).normalized()
		var side := dir.cross((cam_pos - (a + b) * 0.5).normalized()).normalized() * width
		var t0 := float(i) / (pts.size() - 1)
		var t1 := float(i + 1) / (pts.size() - 1)
		var q := [[a - side, Vector2(0, t0)], [a + side, Vector2(1, t0)], [b + side, Vector2(1, t1)], [b - side, Vector2(0, t1)]]
		for idx in [0, 1, 2, 0, 2, 3]:
			st.set_uv(q[idx][1])
			st.add_vertex(q[idx][0])
	return st.commit()

func _bolt_points(top: Vector3, bottom: Vector3, steps: int, jitter: float) -> Array:
	var pts: Array = []
	for i in steps + 1:
		var t := float(i) / steps
		var p := top.lerp(bottom, t)
		if i > 0 and i < steps:
			p += Vector3(randf_range(-jitter, jitter), randf_range(-0.2, 0.2), randf_range(-jitter, jitter))
		pts.append(p)
	return pts

var _flash_rect: ColorRect
## Severe thunder: a double bolt from the sky, the whole screen and world blink white-blue
## twice, the ground cracks with glowing seams, arcs of electricity skitter outward,
## the crack of the strike hits at once and the thunder rolls in a moment later.
func thunder_strike(pos: Vector3, strength := 1.0) -> void:
	if not scene_root:
		return
	lightning(pos)
	get_tree().create_timer(0.07).timeout.connect(func(): lightning(pos + Vector3(randf_range(-0.6, 0.6), 0, randf_range(-0.6, 0.6))))
	quake(pos, 3.2 + strength, Color(0.55, 0.75, 1.0), 0.9 * strength)
	streaks(pos + Vector3(0, 0.3, 0), Color(0.6, 0.8, 1.0), 18, 12.0, 0.9)
	sparks(pos + Vector3(0, 0.4, 0), Color(0.7, 0.85, 1.0), 30, 6.0, 0.25)
	_sky_blink(strength)
	Sfx.play("thunder_strike")
	get_tree().create_timer(0.55).timeout.connect(func(): Sfx.play("thunder_roll"))

func _sky_blink(strength: float) -> void:
	if _flash_rect == null:
		var layer := CanvasLayer.new()
		layer.layer = 50
		add_child(layer)
		_flash_rect = ColorRect.new()
		_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_flash_rect.color = Color(0.82, 0.88, 1.0, 0.0)
		layer.add_child(_flash_rect)
	var a := 0.2 * strength
	var tw := _flash_rect.create_tween()
	tw.tween_property(_flash_rect, "color:a", a, 0.02)
	tw.tween_property(_flash_rect, "color:a", 0.0, 0.07)
	tw.tween_property(_flash_rect, "color:a", a * 0.7, 0.03)
	tw.tween_property(_flash_rect, "color:a", 0.0, 0.25)
	# the sun flares too, so the whole world lights up for an instant
	var sun: DirectionalLight3D = null
	for n in scene_root.find_children("*", "DirectionalLight3D", true, false):
		sun = n
		break
	if sun:
		var base := sun.light_energy
		var col := sun.light_color
		var ts := sun.create_tween()
		ts.tween_property(sun, "light_energy", base * 1.8, 0.02)
		ts.parallel().tween_property(sun, "light_color", Color(0.75, 0.82, 1.0), 0.02)
		ts.tween_property(sun, "light_energy", base, 0.3)
		ts.parallel().tween_property(sun, "light_color", col, 0.3)

var portal_count := 0
var last_portal_pos := Vector3.ZERO
const PORTAL_SHADER := preload("res://shaders/portal.gdshader")
const PORTAL_2D := preload("res://shaders/portal_2d.gdshader")
const PORTAL_WALL := preload("res://shaders/portal_wall.gdshader")
## A swirling rift in the ground at `pos`. It snaps open, holds for `hold` seconds, then
## collapses with a flash. Returns the node so callers can sync to it.
func ground_portal(pos: Vector3, radius := 1.2, color := Color(0.65, 0.25, 1.0), hold := 1.0, rim := Color(1.0, 0.75, 1.0)) -> Node3D:
	if not scene_root:
		return null
	portal_count += 1
	last_portal_pos = pos
	var root := Node3D.new()
	scene_root.add_child(root)
	root.global_position = pos
	# the rift is drawn into a small texture and painted onto the ground with a decal
	var m := ShaderMaterial.new()
	m.shader = PORTAL_2D
	m.set_shader_parameter("color", color)
	m.set_shader_parameter("rim_color", rim)
	m.set_shader_parameter("spin", 1.0 + 1.0 / max(radius, 0.5))
	var vp := SubViewport.new()
	vp.size = Vector2i(256, 256)
	vp.transparent_bg = true
	vp.disable_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var rect := ColorRect.new()
	rect.size = Vector2(256, 256)
	rect.material = m
	vp.add_child(rect)
	root.add_child(vp)
	var dec := Decal.new()
	dec.size = Vector3(radius * 2.4, 2.4, radius * 2.4)
	dec.emission_energy = 1.6
	dec.albedo_mix = 1.0
	dec.upper_fade = 0.15
	dec.lower_fade = 0.15
	root.add_child(dec)
	# the viewport's texture can only be read once both are in the scene
	dec.texture_albedo = vp.get_texture()
	dec.texture_emission = vp.get_texture()
	# a swirling wall of energy rising from the rim, so the rift has volume from any angle
	var wall := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius * 1.05
	cm.bottom_radius = radius * 0.95
	cm.height = radius * 1.3 + 0.6
	cm.cap_top = false
	cm.cap_bottom = false
	cm.radial_segments = 40
	var wm := ShaderMaterial.new()
	wm.shader = PORTAL_WALL
	wm.set_shader_parameter("color", color)
	cm.material = wm
	wall.mesh = cm
	wall.position.y = cm.height * 0.5
	wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(wall)
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 0.0
	light.omni_range = radius * 3.5
	light.position.y = 0.6
	root.add_child(light)
	# motes sucked up out of the rift
	var motes := CPUParticles3D.new()
	motes.amount = int(10 + radius * 8)
	motes.lifetime = 0.9
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	motes.emission_ring_axis = Vector3.UP
	motes.emission_ring_radius = radius * 0.85
	motes.emission_ring_inner_radius = radius * 0.3
	motes.emission_ring_height = 0.05
	motes.direction = Vector3.UP
	motes.spread = 8.0
	motes.initial_velocity_min = 1.0 + radius * 0.4
	motes.initial_velocity_max = 2.0 + radius * 0.8
	motes.gravity = Vector3.ZERO
	motes.tangential_accel_min = 6.0
	motes.tangential_accel_max = 9.0
	motes.radial_accel_min = -2.0
	motes.radial_accel_max = -1.0
	motes.scale_amount_min = 0.05
	motes.scale_amount_max = 0.12
	motes.mesh = _spark_quad
	motes.color = Color(color.r * 1.6, color.g * 1.6, color.b * 1.6, 1.0)
	root.add_child(motes)
	var tw := root.create_tween()
	tw.tween_method(func(v: float):
		m.set_shader_parameter("open", v)
		wm.set_shader_parameter("open", clampf(v, 0.0, 1.0)), 0.0, 1.0, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(light, "light_energy", 2.5 + radius, 0.3)
	tw.tween_interval(hold)
	tw.tween_callback(func(): motes.emitting = false)
	tw.tween_method(func(v: float):
		m.set_shader_parameter("open", v)
		wm.set_shader_parameter("open", clampf(v, 0.0, 1.0)), 1.0, 0.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(light, "light_energy", 0.0, 0.35)
	tw.tween_callback(func():
		star_pop(root.global_position + Vector3(0, 0.3, 0), Color(color.r * 2.0, color.g * 2.0, color.b * 2.0), 0.8 + radius * 0.4)
		sparks(root.global_position + Vector3(0, 0.2, 0), color, int(8 + radius * 4), 4.0, 0.25))
	tw.tween_interval(1.0)
	tw.tween_callback(root.queue_free)
	return root

func lightning(pos: Vector3) -> void:
	if not scene_root:
		return
	var cam := scene_root.get_viewport().get_camera_3d()
	var cam_pos: Vector3 = cam.global_position if cam else pos + Vector3(0, 3, 6)
	if _bolt_shader == null:
		_bolt_shader = Shader.new()
		_bolt_shader.code = """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform vec4 core_color : source_color = vec4(0.9, 0.95, 1.0, 1.0);
uniform vec4 glow_color : source_color = vec4(0.35, 0.55, 1.0, 1.0);
uniform float fade = 1.0;
void fragment() {
	float x = abs(UV.x * 2.0 - 1.0);
	float core = exp(-x * x * 90.0);
	float glow = exp(-x * x * 5.0) * 0.55;
	ALBEDO = core_color.rgb * core * 4.0 + glow_color.rgb * glow * 2.0;
	ALPHA = clamp((core + glow) * fade, 0.0, 1.0);
}"""
	var root := Node3D.new()
	scene_root.add_child(root)
	var mat := ShaderMaterial.new()
	mat.shader = _bolt_shader
	var light := OmniLight3D.new()
	light.light_color = Color(0.62, 0.78, 1.0)
	light.light_energy = 14.0
	light.omni_range = 16.0
	light.position = pos + Vector3(0, 3.0, 0)
	root.add_child(light)
	var bolt := MeshInstance3D.new()
	bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bolt.material_override = mat
	root.add_child(bolt)
	# three flickers, each a fresh jagged path with forks
	var make := func():
		var top := pos + Vector3(randf_range(-2.0, 2.0), 16.0, randf_range(-2.0, 2.0))
		var main := _bolt_points(top, pos, 14, 0.9)
		var all := ArrayMesh.new()
		var m1 := _bolt_mesh(main, 0.55, cam_pos)
		all.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m1.surface_get_arrays(0))
		for f in 3:
			var from: Vector3 = main[randi_range(3, 10)]
			var to := from + Vector3(randf_range(-3.0, 3.0), randf_range(-4.0, -2.0), randf_range(-3.0, 3.0))
			var fm := _bolt_mesh(_bolt_points(from, to, 5, 0.5), 0.3, cam_pos)
			all.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, fm.surface_get_arrays(0))
		bolt.mesh = all
	make.call()
	var tw := root.create_tween()
	tw.tween_method(func(v: float): mat.set_shader_parameter("fade", v), 1.0, 0.25, 0.06)
	tw.tween_callback(make)
	tw.tween_method(func(v: float): mat.set_shader_parameter("fade", v), 1.0, 0.3, 0.06)
	tw.tween_callback(make)
	tw.tween_method(func(v: float): mat.set_shader_parameter("fade", v), 1.0, 0.0, 0.16)
	tw.parallel().tween_property(light, "light_energy", 0.0, 0.3)
	tw.tween_callback(root.queue_free)
	flash(pos + Vector3(0, 0.6, 0), Color(0.7, 0.85, 1.0), 2.2, 0.16)
	cut(pos + Vector3(0, 0.8, 0), Color(0.6, 0.85, 1.0), 2.6, PI * 0.5)
	streaks(pos + Vector3(0, 0.3, 0), Color(0.7, 0.9, 1.0), 20, 12.0, 0.7)
	sparks(pos + Vector3(0, 0.3, 0), Color(0.6, 0.8, 1.0), 16, 5.0, 0.18)
	debris(pos, 7, 6.5)
	dust(pos, 8, 1.0, 2.2)
	ring(pos, 2.2, 0.12, Color(0.6, 0.85, 1.0, 0.9))
	shockwave(pos, 2.5, Color(0.6, 0.85, 1.0))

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
		flash(target + Vector3(0, 0.8, 0), Color(1.0, 0.6, 0.25), 4.0, 0.2)
		streaks(target + Vector3(0, 0.5, 0), Color(1.0, 0.6, 0.25), 24, 13.0, 0.8)
		sparks(target + Vector3(0, 0.5, 0), Color(1.0, 0.6, 0.25), 30, 10.0, 0.35)
		debris(target, 12, 9.0)
		dust(target, 12, 1.6, 3.5)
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
	p.mesh = _spark_quad
	var g := Gradient.new()
	g.set_color(0, Color(color, 0.9))
	g.set_color(1, Color(color, 0.0))
	p.color_ramp = g
	return p
