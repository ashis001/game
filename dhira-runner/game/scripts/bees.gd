class_name Bees extends Node3D
## The swarm. It wants the honeycomb back. near: 0 = far behind, 1 = at Dhira's shoulder.
const N := 46
var bodies := MultiMesh.new(); var wings := MultiMesh.new(); var p := []; var v := []; var s := []; var near := 0.0; var t := 0.0; var goal := Vector3.ZERO; var spread := 1.0; var ring := false; var hum: AudioStreamPlayer
func _ready() -> void:
	var g: Node = load("res://assets/animals/bee.glb").instantiate(); var src: MeshInstance3D = g.find_children("*", "MeshInstance3D", true, false)[0]; var a := src.mesh.surface_get_arrays(0); a[Mesh.ARRAY_BONES] = null; a[Mesh.ARRAY_WEIGHTS] = null; a[Mesh.ARRAY_INDEX] = Art.light(a, 1100); var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); m.surface_set_material(0, Art.paint(Color(1.1, 1.1, 1.1), 0.006)); g.free()
	var w := ArrayMesh.new(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [1.0, -1.0]: for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]: st.set_uv(Vector2(q[0], q[1])); st.add_vertex(Vector3(side * (0.01 + q[0] * 0.17), 0.055, 0.03 - q[1] * 0.10))
	w = st.commit(); var wm := ShaderMaterial.new(); wm.shader = load("res://shaders/bee.gdshader"); w.surface_set_material(0, wm)
	for k in [[bodies, m], [wings, w]]: k[0].transform_format = MultiMesh.TRANSFORM_3D; k[0].mesh = k[1]; k[0].instance_count = N; var i := MultiMeshInstance3D.new(); i.multimesh = k[0]; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.extra_cull_margin = 999.0; add_child(i)
	for i in N: p.append(Vector3(-20 + randf(), 3, 0)); v.append(Vector3.ZERO); s.append(randf())
	hum = AudioStreamPlayer.new(); hum.stream = Sound.loop("bees"); hum.volume_db = -60; add_child(hum); hum.play()
func jump_to(c: Vector3) -> void: for i in N: p[i] = c + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * spread; v[i] = Vector3.ZERO
func fly(dt: float, run: Vector3) -> void: # run: how fast the whole world of the swarm moves
	t += dt; for i in N:
		var k: float = s[i]; var a := t * (1.6 + k * 2.2) + k * 40.0; var o := Vector3(sin(a) * 1.5 - k * 1.8, sin(a * 1.31 + k * 9.0) * 0.75, cos(a * 0.83 + k * 5.0) * 1.0) * spread
		if ring: var b := t * 3.2 + i * TAU / N; o = Vector3(cos(b) * (0.75 + k * 0.5), sin(t * 5.0 + k * 20.0) * 0.15 + k * 0.3, sin(b) * (0.75 + k * 0.5))
		var want: Vector3 = goal + o - p[i]; v[i] = v[i].lerp(want * 5.0, minf(1.0, dt * 6.0)); p[i] += (v[i] + run) * dt
		var d: Vector3 = v[i] * 0.4 + run + Vector3(cos(a), 0, 0.01) * 0.6; if d.length() < 0.05: d = Vector3.RIGHT
		var bs := Basis.looking_at(-d.normalized(), Vector3.UP) if absf(d.normalized().y) < 0.98 else Basis.IDENTITY; bs = bs * Basis(Vector3.FORWARD, sin(a * 2.0) * 0.4); var sc := 1.05 + k * 0.45; var x := Transform3D(bs.scaled(Vector3.ONE * sc), p[i]); bodies.set_instance_transform(i, x); wings.set_instance_transform(i, x)
	hum.volume_db = lerpf(hum.volume_db, lerpf(-30.0, -9.0, near), minf(1.0, dt * 4.0)); hum.pitch_scale = 1.0 + near * 0.22 + sin(t * 1.7) * 0.03
