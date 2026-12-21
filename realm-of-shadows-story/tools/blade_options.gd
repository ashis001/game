extends SceneTree
## Renders the Titan Blade design options side by side (RS_OUT=png path).

func slab(poly: PackedVector2Array, depth: float, mat: Material) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tri := Geometry2D.triangulate_polygon(poly)
	for side in [1.0, -1.0]:
		for i in range(0, tri.size(), 3):
			var idx := [tri[i], tri[i + 1], tri[i + 2]] if side > 0 else [tri[i + 2], tri[i + 1], tri[i]]
			for j in idx:
				st.set_normal(Vector3(0, 0, side))
				st.add_vertex(Vector3(poly[j].x, poly[j].y, depth * 0.5 * side))
	var n := poly.size()
	for i in n:
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var nrm := Vector3(b.y - a.y, -(b.x - a.x), 0).normalized()
		var q := [Vector3(a.x, a.y, depth * 0.5), Vector3(b.x, b.y, depth * 0.5), Vector3(b.x, b.y, -depth * 0.5), Vector3(a.x, a.y, -depth * 0.5)]
		for k in [0, 2, 1, 0, 3, 2]:
			st.set_normal(nrm)
			st.add_vertex(q[k])
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	return mi

func glow(core: Color, edge: Color, energy := 2.4) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec4 core : source_color; uniform vec4 edge : source_color; uniform float e = 2.4;
void fragment() { float f = pow(1.0 - abs(dot(NORMAL, VIEW)), 2.0); ALBEDO = mix(core.rgb * 0.75, edge.rgb * 1.3, f) * e * 0.48; }"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("core", core)
	m.set_shader_parameter("edge", edge)
	m.set_shader_parameter("e", energy)
	return m

func metal(c: Color, em := Color.BLACK, rough := 0.3) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.metallic = 0.85
	m.roughness = rough
	if em != Color.BLACK:
		m.emission_enabled = true
		m.emission = em
		m.emission_energy_multiplier = 2.0
	return m

func star(r: float, inner: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 10:
		var a := PI * 0.5 + i * PI / 5.0
		p.append(Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else inner))
	return p

func add(root: Node3D, n: Node3D, pos := Vector3.ZERO, rotz := 0.0) -> Node3D:
	root.add_child(n)
	n.position = pos
	n.rotation.z = rotz
	return n

func grip(root: Node3D, col: Color) -> void:
	var g := CylinderMesh.new()
	g.top_radius = 0.1
	g.bottom_radius = 0.1
	g.height = 1.0
	var mi := MeshInstance3D.new()
	mi.mesh = g
	mi.material_override = metal(col, Color.BLACK, 0.6)
	add(root, mi, Vector3(0, -0.1, 0))
	var pm := SphereMesh.new()
	pm.radius = 0.18
	pm.height = 0.36
	var p := MeshInstance3D.new()
	p.mesh = pm
	p.material_override = metal(Color(0.85, 0.65, 0.25))
	add(root, p, Vector3(0, -0.65, 0))

# A: Dawn Greatsword - broad straight blade of white-gold light, winged gold guard, red gem
func blade_a() -> Node3D:
	var r := Node3D.new()
	var outer := PackedVector2Array([Vector2(-0.5, 0.6), Vector2(0.5, 0.6), Vector2(0.5, 6.6), Vector2(0, 7.8), Vector2(-0.5, 6.6)])
	add(r, slab(outer, 0.16, glow(Color(1, 0.97, 0.88), Color(1.0, 0.8, 0.35))))
	add(r, slab(PackedVector2Array([Vector2(-0.09, 1.0), Vector2(0.09, 1.0), Vector2(0.09, 6.3), Vector2(0, 6.8), Vector2(-0.09, 6.3)]), 0.2, glow(Color(1.0, 0.75, 0.3), Color(1, 0.6, 0.2), 2.0)))
	var gd := metal(Color(0.85, 0.62, 0.2))
	add(r, slab(PackedVector2Array([Vector2(-0.75, 0.4), Vector2(0.75, 0.4), Vector2(1.45, 1.1), Vector2(0.6, 0.75), Vector2(-0.6, 0.75), Vector2(-1.45, 1.1)]), 0.4, gd))
	add(r, slab(star(0.28, 0.13), 0.5, metal(Color(0.9, 0.12, 0.22), Color(1, 0.2, 0.3))), Vector3(0, 0.6, 0))
	grip(r, Color(0.35, 0.18, 0.1))
	return r

# B: Starforged Cleaver - wide swept blade with a hooked spine, pale cyan edge, violet guard ring, gold star medallion
func blade_b() -> Node3D:
	var r := Node3D.new()
	var outer := PackedVector2Array()
	for i in 13:
		var t := i / 12.0
		outer.append(Vector2(0.45 + sin(t * PI) * 0.35 + t * 0.6, 0.6 + t * 6.4))
	outer.append(Vector2(0.55, 7.7))
	for i in range(12, -1, -1):
		var t := i / 12.0
		outer.append(Vector2(-0.55 + t * 0.4 - sin(t * PI) * 0.1, 0.6 + t * 6.2))
	add(r, slab(outer, 0.16, glow(Color(0.9, 0.97, 1.0), Color(0.45, 0.85, 1.0), 2.2)))
	var fuller := PackedVector2Array([Vector2(-0.15, 1.3), Vector2(0.2, 1.3), Vector2(0.55, 5.6), Vector2(0.25, 6.2), Vector2(0.0, 5.6)])
	add(r, slab(fuller, 0.2, glow(Color(0.2, 0.45, 0.8), Color(0.3, 0.6, 1.0), 1.3)))
	var tor := TorusMesh.new()
	tor.inner_radius = 0.42
	tor.outer_radius = 0.7
	var ring := MeshInstance3D.new()
	ring.mesh = tor
	ring.material_override = metal(Color(0.35, 0.25, 0.85), Color(0.3, 0.2, 0.9) * 0.3)
	add(r, ring, Vector3(0, 0.55, 0)).rotation.x = PI * 0.5
	add(r, slab(PackedVector2Array([Vector2(-0.4, 0.35), Vector2(-1.3, 1.3), Vector2(-0.6, 0.6)]), 0.3, metal(Color(0.35, 0.25, 0.85))))
	add(r, slab(PackedVector2Array([Vector2(0.4, 0.35), Vector2(0.6, 0.6), Vector2(1.3, 1.3)]), 0.3, metal(Color(0.35, 0.25, 0.85))))
	add(r, slab(star(0.36, 0.16), 0.3, metal(Color(1.0, 0.8, 0.2), Color(1.0, 0.75, 0.2))), Vector3(0, 0.55, 0.05))
	grip(r, Color(0.2, 0.2, 0.45))
	return r

# C: Crystal Fang - a faceted ice-crystal blade grown from a silver crossguard, shard spurs
func blade_c() -> Node3D:
	var r := Node3D.new()
	var ice := glow(Color(0.75, 0.95, 1.0), Color(0.3, 0.75, 1.0), 2.0)
	add(r, slab(PackedVector2Array([Vector2(-0.4, 0.6), Vector2(0.4, 0.6), Vector2(0.55, 3.2), Vector2(0.3, 6.0), Vector2(0, 8.0), Vector2(-0.3, 6.0), Vector2(-0.55, 3.2)]), 0.3, ice))
	add(r, slab(PackedVector2Array([Vector2(0.4, 2.0), Vector2(1.1, 3.4), Vector2(0.5, 3.0)]), 0.2, ice))
	add(r, slab(PackedVector2Array([Vector2(-0.4, 3.6), Vector2(-0.5, 4.2), Vector2(-1.0, 5.0)]), 0.2, ice))
	add(r, slab(PackedVector2Array([Vector2(0.3, 4.8), Vector2(0.75, 6.1), Vector2(0.25, 5.6)]), 0.2, ice))
	add(r, slab(PackedVector2Array([Vector2(-1.3, 0.45), Vector2(1.3, 0.45), Vector2(1.0, 0.75), Vector2(-1.0, 0.75)]), 0.35, metal(Color(0.8, 0.85, 0.92), Color.BLACK, 0.2)))
	add(r, slab(star(0.22, 0.1), 0.45, metal(Color(0.3, 0.8, 1.0), Color(0.3, 0.8, 1.0))), Vector3(0, 0.6, 0))
	grip(r, Color(0.25, 0.3, 0.4))
	return r

# D: Ember Colossus - a slab of black obsidian with molten orange edges and cracks, horned guard
func blade_d() -> Node3D:
	var r := Node3D.new()
	var outer := PackedVector2Array([Vector2(-0.62, 0.6), Vector2(0.62, 0.6), Vector2(0.7, 5.8), Vector2(0.2, 7.6), Vector2(-0.7, 6.6)])
	add(r, slab(outer, 0.18, glow(Color(1.0, 0.45, 0.1), Color(1.0, 0.8, 0.3), 2.6)))
	var inner := Geometry2D.offset_polygon(outer, -0.14)[0]
	var obs := StandardMaterial3D.new()
	obs.albedo_color = Color(0.06, 0.05, 0.07)
	obs.metallic = 0.6
	obs.roughness = 0.25
	add(r, slab(inner, 0.24, obs))
	var lava := glow(Color(1.0, 0.4, 0.05), Color(1.0, 0.7, 0.2), 2.4)
	for c in [[Vector2(-0.2, 1.5), Vector2(0.15, 2.6), Vector2(-0.1, 3.6)], [Vector2(0.25, 3.0), Vector2(-0.05, 4.4), Vector2(0.2, 5.6)]]:
		for i in 2:
			var a: Vector2 = c[i]
			var b: Vector2 = c[i + 1]
			var d := (b - a).orthogonal().normalized() * 0.035
			add(r, slab(PackedVector2Array([a - d, a + d, b + d, b - d]), 0.28, lava))
	var dk := metal(Color(0.2, 0.12, 0.1), Color(0.6, 0.2, 0.05) * 0.3, 0.4)
	add(r, slab(PackedVector2Array([Vector2(-0.8, 0.35), Vector2(0.8, 0.35), Vector2(0.8, 0.7), Vector2(-0.8, 0.7)]), 0.45, dk))
	add(r, slab(PackedVector2Array([Vector2(0.7, 0.4), Vector2(1.5, 1.7), Vector2(0.75, 0.75)]), 0.3, dk))
	add(r, slab(PackedVector2Array([Vector2(-0.7, 0.4), Vector2(-0.75, 0.75), Vector2(-1.5, 1.7)]), 0.3, dk))
	add(r, slab(star(0.24, 0.11), 0.5, metal(Color(1.0, 0.45, 0.1), Color(1.0, 0.4, 0.05))), Vector3(0, 0.52, 0))
	grip(r, Color(0.15, 0.1, 0.08))
	return r

func _initialize() -> void:
	var root := Node3D.new()
	get_root().add_child(root)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.03, 0.1)
	env.ambient_light_color = Color(0.5, 0.45, 0.6)
	env.ambient_light_energy = 0.6
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.15
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.6, 0.5, 0)
	sun.light_energy = 1.4
	root.add_child(sun)
	var names := ["A  Dawn Greatsword", "B  Starforged Cleaver", "C  Crystal Fang", "D  Ember Colossus"]
	var blades := [blade_a(), blade_b(), blade_c(), blade_d()]
	for i in 4:
		var b: Node3D = blades[i]
		root.add_child(b)
		b.position = Vector3(-7.5 + i * 5.0, -3.2, 0)
		b.rotation = Vector3(0, 0.35, -0.12)
		var l := Label3D.new()
		l.text = names[i]
		l.font_size = 64
		l.outline_size = 12
		l.modulate = Color(1, 0.92, 0.7)
		l.position = Vector3(-7.5 + i * 5.0, -4.6, 0)
		l.pixel_size = 0.006
		root.add_child(l)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 0.2, 13.5)
	cam.fov = 50
	root.add_child(cam)
	cam.current = true
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	get_root().get_texture().get_image().save_png(OS.get_environment("RS_OUT"))
	quit()
