class_name Projectiles
extends Node3D
## ProjectileManager: every projectile is a pooled node with real movement and a per-frame collision test.

var battle
var _pool := {}            # kind -> Array[Node3D]
var live: Array = []       # Array[Dictionary]
var _sphere: SphereMesh
var _disc_mesh: Mesh

func _ready() -> void:
	_sphere = SphereMesh.new()
	_sphere.radius = 0.5; _sphere.height = 1.0; _sphere.radial_segments = 12; _sphere.rings = 6
	_disc_mesh = _make_disc()

func _make_disc() -> Mesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 24
	for i in n:
		var a0 := TAU * i / n; var a1 := TAU * (i + 1) / n
		var o0 := Vector3(cos(a0), 0, sin(a0)); var o1 := Vector3(cos(a1), 0, sin(a1))
		var c := Color(0.25, 1.0, 1.0) if i % 4 < 2 else Color(0.85, 0.9, 1.0)
		for v in [Vector3.ZERO, o0 * 0.55, o1 * 0.55]:
			st.set_color(Color(0.3, 1.2, 1.3)); st.add_vertex(v + Vector3(0, 0.02, 0))
		for v in [o0 * 0.55, o0, o1, o0 * 0.55, o1, o1 * 0.55]:
			st.set_color(c); st.add_vertex(v)
	return st.commit()

func _node(kind: String, col: Color) -> Node3D:
	var arr: Array = _pool.get(kind, [])
	_pool[kind] = arr
	var n: Node3D = null
	for x in arr:
		if not x.visible:
			n = x
			break
	if n == null:
		n = Node3D.new()
		add_child(n)
		arr.append(n)
		var core := MeshInstance3D.new()
		core.name = "core"
		core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(core)
		var trail := MeshInstance3D.new()
		trail.name = "trail"
		trail.mesh = battle.vfx.cross_mesh
		trail.material_override = Mats.shader("res://shaders/beam.gdshader")
		trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(trail)
		if kind == "disc":
			core.mesh = _disc_mesh
			var dm := StandardMaterial3D.new()
			dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			dm.vertex_color_use_as_albedo = true
			dm.cull_mode = BaseMaterial3D.CULL_DISABLED
			core.material_override = dm
		else:
			core.mesh = _sphere
			var m := StandardMaterial3D.new()
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			core.material_override = m
		if kind == "missile":
			var smoke := GPUParticles3D.new()
			smoke.name = "smoke"
			smoke.amount = 26
			smoke.lifetime = 0.8
			smoke.local_coords = false
			var pm := ParticleProcessMaterial.new()
			pm.spread = 10.0
			pm.initial_velocity_min = 0.2; pm.initial_velocity_max = 0.6
			pm.gravity = Vector3(0, 0.8, 0)
			pm.scale_min = 0.35; pm.scale_max = 0.6
			var c := Curve.new(); c.add_point(Vector2(0, 0.5)); c.add_point(Vector2(1, 1.8))
			var ct := CurveTexture.new(); ct.curve = c
			pm.scale_curve = ct
			var g := Gradient.new()
			g.set_color(0, Color(0.85, 0.85, 0.88, 0.75)); g.set_color(1, Color(0.4, 0.4, 0.42, 0.0))
			var gt := GradientTexture1D.new(); gt.gradient = g
			pm.color_ramp = gt
			smoke.process_material = pm
			var q := QuadMesh.new()
			var sm := StandardMaterial3D.new()
			sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
			sm.vertex_color_use_as_albedo = true
			sm.albedo_texture = preload("res://scripts/entities/spire.gd").soft_texture()
			sm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
			q.material = sm
			smoke.draw_pass_1 = q
			smoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.add_child(smoke)
	n.visible = true
	var core2: MeshInstance3D = n.get_node("core")
	if kind != "disc":
		(core2.material_override as StandardMaterial3D).albedo_color = Color(col.r * 2.5, col.g * 2.5, col.b * 2.5)
	var tm: ShaderMaterial = (n.get_node("trail") as MeshInstance3D).material_override
	tm.set_shader_parameter("color", col)
	tm.set_shader_parameter("fade", 1.0)
	tm.set_shader_parameter("intensity", 2.2)
	if n.has_node("smoke"):
		(n.get_node("smoke") as GPUParticles3D).emitting = true
	return n

## spec: {kind, from, target(Enemy/Hero/null), to(Vector3), speed, damage, color, size, team("hero"/"enemy"), source, ...extras}
func fire(spec: Dictionary) -> void:
	var kind: String = spec["kind"]
	var col: Color = spec.get("color", Color(0.5, 0.8, 1.0))
	var n := _node(kind, col)
	n.global_position = spec["from"]
	var size: float = spec.get("size", 0.35)
	(n.get_node("core") as Node3D).scale = Vector3.ONE * (size if kind != "disc" else 0.9)
	var p := spec.duplicate()
	p["node"] = n
	p["pos"] = spec["from"]
	p["t"] = 0.0
	p["hit"] = []
	p["bounces"] = spec.get("bounces", 0)
	p["returning"] = false
	if kind == "missile":
		var d: Vector3 = (spec.get("to", spec["from"]) - spec["from"])
		p["vel"] = (d.normalized() * 0.4 + Vector3(randf_range(-0.6, 0.6), 1.0, randf_range(-0.6, 0.6))).normalized() * spec["speed"] * 0.6
	if kind in ["grenade", "bomb"]:
		p["start"] = spec["from"]
		var dist: float = Vector2(spec["from"].x, spec["from"].z).distance_to(Vector2(spec["to"].x, spec["to"].z))
		p["dur"] = clamp(dist / spec["speed"], 0.5, 1.6) if kind == "grenade" else 0.6
	live.append(p)

func _target_point(p: Dictionary) -> Vector3:
	var t = p.get("target")
	if t != null and is_instance_valid(t) and t.alive:
		p["to"] = t.center()
	return p.get("to", p["pos"])

func _physics_process(delta: float) -> void:
	var i := 0
	while i < live.size():
		var p: Dictionary = live[i]
		p["t"] += delta
		var done := false
		match p["kind"]:
			"grenade", "bomb":
				done = _ballistic(p)
			"missile":
				done = _homing(p, delta)
			"disc":
				done = _disc(p, delta)
			_:
				done = _straight(p, delta)
		if p["t"] > 6.0:
			done = true
		var n: Node3D = p["node"]
		if done:
			n.visible = false
			if n.has_node("smoke"):
				(n.get_node("smoke") as GPUParticles3D).emitting = false
			live.remove_at(i)
		else:
			n.global_position = p["pos"]
			_update_trail(p)
			i += 1

func _update_trail(p: Dictionary) -> void:
	var n: Node3D = p["node"]
	var tr: MeshInstance3D = n.get_node("trail")
	var back: Vector3 = p.get("last_dir", Vector3.FORWARD)
	var L: float = 1.8 if p["kind"] != "bolt_small" else 1.2
	if p["kind"] == "disc":
		L = 0.9
		(n.get_node("core") as Node3D).rotate_y(0.6)
	if p["kind"] in ["grenade", "bomb"]:
		L = 0.6
	var a: Vector3 = p["pos"]
	var b: Vector3 = a - back * L
	tr.global_position = a
	if a.distance_to(b) > 0.01:
		var up := Vector3.UP if abs(back.y) < 0.95 else Vector3.RIGHT
		tr.look_at(b, up)
		var w: float = p.get("size", 0.35) * 1.6
		tr.scale = Vector3(w, w, L)

func _step_towards(p: Dictionary, target: Vector3, delta: float) -> bool:
	var pos: Vector3 = p["pos"]
	var d := target - pos
	var step: float = p["speed"] * delta
	if d.length() > 0.001:
		p["last_dir"] = d.normalized()
	if d.length() <= step + 0.35:
		p["pos"] = target
		return true
	p["pos"] = pos + d.normalized() * step
	return false

func _straight(p: Dictionary, delta: float) -> bool:
	var tgt := _target_point(p)
	if _step_towards(p, tgt, delta):
		_on_hit(p, p.get("target"))
		return true
	# hits anything it passes close to (real collision, not just the chosen target)
	if p["team"] == "hero" and p["kind"] != "web":
		var e = battle.enemy_near(p["pos"], 0.9, p.get("air_ok", true))
		if e != null and e != p.get("target"):
			_on_hit(p, e)
			return true
	return false

func _homing(p: Dictionary, delta: float) -> bool:
	var tgt := _target_point(p)
	var vel: Vector3 = p["vel"]
	var want = (tgt - p["pos"]).normalized() * p["speed"]
	vel = vel.lerp(want, clamp(delta * (2.5 + p["t"] * 4.0), 0.0, 1.0))
	p["vel"] = vel
	p["last_dir"] = vel.normalized()
	p["pos"] += vel * delta
	if p["pos"].distance_to(tgt) < 0.8 or (p["pos"].y < 0.2 and p["t"] > 0.3):
		_on_hit(p, p.get("target"))
		return true
	return false

func _ballistic(p: Dictionary) -> bool:
	var k: float = clamp(p["t"] / p["dur"], 0.0, 1.0)
	var a: Vector3 = p["start"]
	var b: Vector3 = p["to"]
	var prev: Vector3 = p["pos"]
	if p["kind"] == "bomb":
		p["pos"] = a.lerp(b, k * k)
	else:
		p["pos"] = a.lerp(b, k) + Vector3(0, sin(k * PI) * 5.0, 0)
	if (p["pos"] - prev).length() > 0.001:
		p["last_dir"] = (p["pos"] - prev).normalized()
	if k >= 1.0:
		_on_hit(p, null)
		return true
	return false

func _disc(p: Dictionary, delta: float) -> bool:
	var src = p.get("source")
	if p["returning"]:
		if src == null or not is_instance_valid(src) or not src.alive:
			return true
		var home: Vector3 = src.model.socket_pos("forearm.L", 1.5)
		return _step_towards(p, home, delta * 1.25)
	var tgt := _target_point(p)
	if _step_towards(p, tgt, delta):
		var e = p.get("target")
		if e != null and is_instance_valid(e) and e.alive:
			_on_hit(p, e, false)
			p["hit"].append(e)
		Audio.play_at("disc_hit", p["pos"], -6.0)
		if p["bounces"] > 0:
			p["bounces"] -= 1
			var nxt = battle.enemy_nearest_excluding(p["pos"], 8.0, p["hit"])
			if nxt != null:
				p["target"] = nxt
				p["damage"] = p["damage"] * 0.85
				return false
		p["returning"] = true
		p["target"] = null
	return false

func _on_hit(p: Dictionary, target, finish := true) -> void:
	var col: Color = p.get("color", Color(0.5, 0.8, 1.0))
	var pos: Vector3 = p["pos"]
	if p["team"] == "enemy":
		battle.enemy_projectile_hit(p, target, pos)
		return
	var src = p.get("source")
	var dmg: float = p["damage"]
	match p["kind"]:
		"missile":
			battle.vfx.explosion(pos, p.get("radius", 2.5), Color(1.0, 0.55, 0.2))
			Audio.play_at("explosion", pos, -6.0)
			battle.area_damage(pos, p.get("radius", 2.5), dmg, src, "missile")
		"web":
			battle.vfx.burst("web", pos, col)
			if target != null and is_instance_valid(target) and target.alive:
				target.apply_slow(1.0 - p.get("slow", 0.5), p.get("slow_time", 2.5))
				target.apply_web(p.get("slow_time", 2.5))
				battle.damage(target, dmg, src, "web")
		_:
			battle.vfx.impact(pos, col, 1.0 if p["kind"] != "bolt_small" else 0.6)
			if target != null and is_instance_valid(target) and target.alive:
				battle.damage(target, dmg, src, p["kind"])
			if p.get("splash", 0.0) > 0.0:
				battle.area_damage(pos, p["splash"], dmg * 0.5, src, "splash", target)
	if p["kind"] == "disc" and target != null and is_instance_valid(target):
		target.knockback(p["pos"] - p.get("last_dir", Vector3.ZERO), 0.6)
