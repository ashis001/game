extends Node3D
## Breakable scenery. Every tree, rock, bush, flower, crystal and small prop the world scatters
## is registered here; the hero's sword strikes call `strike()`:
##   trees  - chips fly and the trunk shudders; on the last chop it creaks and topples away from
##            the hero, crashes down in a burst of leaves, and leaves a cut stump behind
##   rocks  - crack, then burst into tumbling chunks and dust (sometimes coins inside)
##   crystals / coral - shatter into glowing shards (sometimes a gem)
##   bushes, flowers, kelp, shells - cut away in a puff of leaves
##   crates, barrels, sacks - smash into planks
## Scattered scenery is drawn with MultiMesh, so a broken one is hidden by collapsing its
## instance, and a real copy takes its place for the animation.

const CELL := 6.0
const CHUNK_LAYER := 128   # debris collides with the ground and walls, never with people

var world: Node3D
var _grid := {}            # Vector2i -> Array of entries
var _rng := RandomNumberGenerator.new()
var broken := 0            # counted for tests
static var _leaf_mat: StandardMaterial3D
static var _stump_mats := {}

const HP := {"tree": 3, "rock_big": 3, "rock_small": 1, "bush": 1, "flower": 1, "crystal": 2, "small": 1, "wood": 1}

func _ready() -> void:
	_rng.randomize()

## A scattered instance. `xf` is its global transform, `mmi`/`idx` where it is drawn.
func register_instance(kind: String, mesh: Mesh, mmi: MultiMeshInstance3D, idx: int, xf: Transform3D, cs: Node, look := {}) -> void:
	var aabb := mesh.get_aabb()
	var s := xf.basis.get_scale().x
	var e := {"kind": kind, "mesh": mesh, "mmi": mmi, "idx": idx, "xf": xf, "cs": cs, "hp": HP.get(kind, 1),
		"h": aabb.size.y * s, "r": _radius(kind, aabb, s), "pos": xf.origin, "look": look, "node": null}
	_add(e)

## A whole node (camp crates, barrels...).
func register_node(kind: String, node: Node3D, radius: float, look := {}) -> void:
	var e := {"kind": kind, "mesh": null, "mmi": null, "idx": -1, "xf": node.global_transform, "cs": null, "hp": HP.get(kind, 1),
		"h": 1.0, "r": radius, "pos": node.global_position, "look": look, "node": node}
	_add(e)

func _radius(kind: String, aabb: AABB, s: float) -> float:
	var wide: float = max(aabb.size.x, aabb.size.z) * s
	match kind:
		"tree":
			return clamp(wide * 0.12, 0.35, 0.8)
		"rock_big", "rock_small", "crystal":
			return wide * 0.45
	return clamp(wide * 0.4, 0.2, 1.0)

func _add(e: Dictionary) -> void:
	var k := Vector2i(floori(e["pos"].x / CELL), floori(e["pos"].z / CELL))
	if not _grid.has(k):
		_grid[k] = []
	_grid[k].append(e)

## A sword swing from `origin` facing `fwd`. `power`: 1 light, 2 heavy, 6 Titan Blade.
## Returns how many things it struck.
func strike(origin: Vector3, fwd: Vector3, reach: float, arc: float, power: int) -> int:
	var hit := 0
	var c := Vector2i(floori(origin.x / CELL), floori(origin.z / CELL))
	var span := int(ceil((reach + 1.0) / CELL))
	var found: Array = []
	for x in range(c.x - span, c.x + span + 1):
		for z in range(c.y - span, c.y + span + 1):
			for e in _grid.get(Vector2i(x, z), []):
				if e["hp"] <= 0:
					continue
				var to: Vector3 = e["pos"] - origin
				to.y = 0.0
				var d := to.length()
				if d - e["r"] > reach:
					continue
				if arc < 360.0 and d > e["r"] + 0.4 and rad_to_deg(fwd.angle_to(to.normalized())) > arc * 0.5:
					continue
				found.append([d, e])
	found.sort_custom(func(a, b): return a[0] < b[0])
	for f in found.slice(0, 6 if power >= 6 else 4):
		var e: Dictionary = f[1]
		e["hp"] -= power
		hit += 1
		if e["hp"] <= 0:
			_break(e, origin)
		else:
			_chip(e, origin)
	return hit

# ---------------------------------------------------------------- hit, not broken yet

func _chip(e: Dictionary, from: Vector3) -> void:
	var at := _face_point(e, from)
	match e["kind"]:
		"tree":
			Sfx.play("wood_chop")
			Fx.sparks(at, Color(0.72, 0.52, 0.3), 14, 4.5, 0.09)
			_leaves(e["pos"] + Vector3(0, e["h"] * 0.75, 0), 8, e["h"] * 0.25, _leaf_color(e))
			_shudder(e, from, 0.07)
		"rock_big", "crystal":
			Sfx.play("rock_break" if e["kind"] != "crystal" else "crystal_break", 1.25)
			Fx.sparks(at, _glow(e) if e["kind"] == "crystal" else Color(1.0, 0.9, 0.7), 16, 5.0, 0.1)
			Fx.dust(at, 3, 0.4, 0.5)
			_shudder(e, from, 0.025)
	Fx.shake(0.12, 0.1)

## Where the blade meets it: the side facing the hero, about waist height.
func _face_point(e: Dictionary, from: Vector3) -> Vector3:
	var to: Vector3 = from - e["pos"]
	to.y = 0.0
	return e["pos"] + to.normalized() * e["r"] + Vector3(0, min(1.0, e["h"] * 0.5), 0)

func _shudder(e: Dictionary, from: Vector3, amount: float) -> void:
	var mmi: MultiMeshInstance3D = e["mmi"]
	if mmi == null:
		return
	var local: Transform3D = e["xf"]
	local.origin -= mmi.position
	var dir: Vector3 = (e["pos"] - from)
	dir.y = 0.0
	var axis := Vector3.UP.cross(dir.normalized()).normalized()
	if axis == Vector3.ZERO:
		axis = Vector3.RIGHT
	var idx: int = e["idx"]
	var wob := func(a: float) -> void:
		if e["hp"] > 0:
			mmi.multimesh.set_instance_transform(idx, Transform3D(Basis(axis, sin(a * PI * 4.0) * amount * (1.0 - a)) * local.basis, local.origin))
	var tw := create_tween()
	tw.tween_method(wob, 0.0, 1.0, 0.5)

# ---------------------------------------------------------------- broken

func _break(e: Dictionary, from: Vector3) -> void:
	broken += 1
	_hide(e)
	match e["kind"]:
		"tree":
			_fell(e, from)
		"rock_big", "rock_small":
			_shatter(e, false)
		"crystal":
			_shatter(e, true)
		"bush", "flower", "small":
			Sfx.play("bush_cut")
			_leaves(e["pos"] + Vector3(0, max(0.3, e["h"] * 0.5), 0), 22 if e["kind"] == "bush" else 10, max(0.4, e["r"]), _leaf_color(e))
			if _rng.randf() < 0.12:
				world.game_drop("coin", 1, e["pos"] + Vector3(0, 0.5, 0))
		"wood":
			_smash_wood(e)

func _hide(e: Dictionary) -> void:
	if e["mmi"]:
		(e["mmi"] as MultiMeshInstance3D).multimesh.set_instance_transform(e["idx"], Transform3D(Basis.from_scale(Vector3.ONE * 0.0001), Vector3(0, -500, 0)))
	if e["node"] and is_instance_valid(e["node"]):
		(e["node"] as Node3D).visible = false
		for b in (e["node"] as Node).find_children("*", "CollisionObject3D", true, false):
			b.queue_free()
	if e["cs"] and is_instance_valid(e["cs"]):
		e["cs"].queue_free()

## Timber! The trunk creaks, topples away from the hero and crashes down; a stump stays.
func _fell(e: Dictionary, from: Vector3) -> void:
	var xf: Transform3D = e["xf"]
	var dir: Vector3 = e["pos"] - from
	dir.y = 0.0
	dir = dir.normalized() if dir.length() > 0.01 else Vector3.FORWARD
	dir = dir.rotated(Vector3.UP, _rng.randf_range(-0.25, 0.25))
	var axis := Vector3.UP.cross(dir).normalized()
	var pivot := Node3D.new()
	add_child(pivot)
	pivot.global_position = xf.origin + Vector3(0, 0.25, 0)
	var mi := MeshInstance3D.new()
	mi.mesh = e["mesh"]
	mi.transform = Transform3D(xf.basis, Vector3(0, -0.25, 0))
	pivot.add_child(mi)
	Sfx.play("wood_chop", 0.85)
	Sfx.play("tree_fall")
	Fx.sparks(_face_point(e, from), Color(0.75, 0.55, 0.3), 26, 5.5, 0.1)
	_stump(e)
	var h: float = e["h"]
	var fall := 1.45
	var tw := create_tween()
	# a slow lean, then it gives way and drops fast, with a small bounce on landing
	var rot := func(a: float) -> void:
		pivot.basis = Basis(axis, a)
	tw.tween_method(rot, 0.0, 0.12, 0.35).set_trans(Tween.TRANS_SINE)
	tw.tween_method(rot, 0.12, fall, 0.95).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var land := func() -> void:
		var tip: Vector3 = xf.origin + dir * h * 0.7
		Fx.dust(tip, 10, 1.2, h * 0.3)
		Fx.dust(xf.origin + dir * h * 0.35, 6, 0.9, h * 0.2)
		_leaves(tip + Vector3(0, 0.8, 0), 40, h * 0.22, _leaf_color(e))
		Fx.shake(0.45, 0.3)
		if OS.has_feature("mobile"):
			Input.vibrate_handheld(60)
		if _rng.randf() < 0.3:
			world.game_drop("coin", 1 + _rng.randi() % 3, xf.origin + dir * 1.5 + Vector3(0, 0.8, 0))
	tw.tween_callback(land)
	tw.tween_method(rot, fall, fall - 0.07, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_method(rot, fall - 0.07, fall, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	# it lies there a while, then settles into the ground and is gone
	tw.tween_interval(7.0)
	tw.tween_property(pivot, "position:y", pivot.position.y - 1.6, 2.0).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(pivot.queue_free)

func _stump(e: Dictionary) -> void:
	var s: float = clamp(e["r"] / 0.55, 0.6, 1.6)
	var col: Color = e["look"].get("stump", Color(0.45, 0.3, 0.17))
	var key := col.to_html()
	if not _stump_mats.has(key):
		var bark := StandardMaterial3D.new()
		bark.albedo_color = col
		bark.roughness = 0.9
		var cut := StandardMaterial3D.new()
		cut.albedo_color = col.lightened(0.45)
		cut.roughness = 0.8
		_stump_mats[key] = [bark, cut]
	var m: Array = _stump_mats[key]
	var st := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 0.2 * s
	cy.bottom_radius = 0.3 * s
	cy.height = 0.5 * s
	cy.radial_segments = 10
	st.mesh = cy
	st.material_override = m[0]
	add_child(st)
	st.global_position = e["pos"] + Vector3(0, 0.15 * s, 0)
	var top := MeshInstance3D.new()
	var tc := CylinderMesh.new()
	tc.top_radius = 0.19 * s
	tc.bottom_radius = 0.19 * s
	tc.height = 0.02
	tc.radial_segments = 10
	top.mesh = tc
	top.material_override = m[1]
	top.rotation.x = _rng.randf_range(-0.12, 0.12)
	st.add_child(top)
	top.position.y = 0.25 * s

## Rocks and crystals burst into chunks that tumble, bounce and fade.
func _shatter(e: Dictionary, glowing: bool) -> void:
	var xf: Transform3D = e["xf"]
	var big: bool = e["kind"] != "rock_small"
	var center: Vector3 = e["pos"] + Vector3(0, e["h"] * 0.45, 0)
	var glow := _glow(e)
	Sfx.play("crystal_break" if glowing else "rock_break")
	Fx.dust(center, 8 if big else 4, e["r"] * 1.2, e["r"] * 1.5)
	Fx.sparks(center, glow if glowing else Color(1.0, 0.85, 0.6), 30 if big else 14, 7.0, 0.12)
	if glowing:
		Fx.flash(center, glow, e["r"] * 3.0, 0.2)
		Fx.light_flash(center, glow, 4.0, 0.3, 8.0)
	if big:
		Fx.quake(e["pos"], e["r"] * 2.2, Color(0.9, 0.75, 0.55), 0.35)
		Fx.shake(0.35, 0.2)
	var n := (7 if big else 4) if not Settings.is_lite() else (4 if big else 3)
	for i in n:
		var body := RigidBody3D.new()
		body.collision_layer = CHUNK_LAYER
		body.collision_mask = 1
		body.mass = 2.0
		var mi := MeshInstance3D.new()
		mi.mesh = e["mesh"]
		var k := _rng.randf_range(0.28, 0.42)
		var rot := Basis.from_euler(Vector3(_rng.randf() * TAU, _rng.randf() * TAU, _rng.randf() * TAU))
		var cb: Basis = rot * xf.basis.scaled(Vector3.ONE * k)
		mi.transform = Transform3D(cb, -(cb * (e["mesh"] as Mesh).get_aabb().get_center()))
		body.add_child(mi)
		var cs := CollisionShape3D.new()
		var sp := SphereShape3D.new()
		sp.radius = max(0.08, e["r"] * k * 0.8)
		cs.shape = sp
		body.add_child(cs)
		add_child(body)
		var out := Vector3(_rng.randf_range(-1, 1), 0, _rng.randf_range(-1, 1)).normalized()
		body.global_position = center + out * e["r"] * 0.4 + Vector3(0, _rng.randf_range(-0.2, 0.3) * e["h"], 0)
		body.linear_velocity = out * _rng.randf_range(2.5, 5.0) + Vector3(0, _rng.randf_range(3.0, 6.0), 0)
		body.angular_velocity = Vector3(_rng.randf_range(-8, 8), _rng.randf_range(-8, 8), _rng.randf_range(-8, 8))
		var tw := body.create_tween()
		tw.tween_interval(_rng.randf_range(3.0, 4.5))
		tw.tween_property(mi, "scale", Vector3.ONE * 0.01, 0.6)
		tw.tween_callback(body.queue_free)
	# treasure hidden inside
	if big and not glowing and _rng.randf() < 0.35:
		for i in 2 + _rng.randi() % 3:
			world.game_drop("coin", 1, center)
	if glowing and _rng.randf() < 0.4:
		world.game_drop("shard", 1, center)

func _smash_wood(e: Dictionary) -> void:
	var c: Vector3 = e["pos"] + Vector3(0, 0.5, 0)
	Sfx.play("wood_break")
	Fx.dust(c, 5, 0.6, 0.8)
	Fx.sparks(c, Color(0.8, 0.6, 0.35), 18, 5.0, 0.1)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.38, 0.22)
	for i in 6:
		var body := RigidBody3D.new()
		body.collision_layer = CHUNK_LAYER
		body.collision_mask = 1
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(_rng.randf_range(0.5, 0.8), 0.06, 0.14)
		mi.mesh = bm
		mi.material_override = mat
		body.add_child(mi)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = bm.size
		cs.shape = bs
		body.add_child(cs)
		add_child(body)
		var out := Vector3(_rng.randf_range(-1, 1), 0, _rng.randf_range(-1, 1)).normalized()
		body.global_position = c + out * 0.2
		body.linear_velocity = out * _rng.randf_range(2.0, 4.5) + Vector3(0, _rng.randf_range(3.0, 5.0), 0)
		body.angular_velocity = Vector3(_rng.randf_range(-10, 10), _rng.randf_range(-10, 10), _rng.randf_range(-10, 10))
		var tw := body.create_tween()
		tw.tween_interval(_rng.randf_range(3.0, 4.0))
		tw.tween_property(mi, "scale", Vector3.ONE * 0.01, 0.5)
		tw.tween_callback(body.queue_free)
	if _rng.randf() < 0.5:
		world.game_drop("coin", 1 + _rng.randi() % 3, c)
	if _rng.randf() < 0.1:
		world.game_drop("potion", 1, c)

# ---------------------------------------------------------------- leaves

func _leaf_color(e: Dictionary) -> Color:
	return e["look"].get("leaf", Terrain.biome.get("leaf", Color(0.4, 0.75, 0.3)))

func _glow(e: Dictionary) -> Color:
	return e["look"].get("glow", Color(0.6, 0.85, 1.0))

## A puff of leaves that flutter down and fade.
func _leaves(pos: Vector3, count: int, spread: float, col: Color) -> void:
	if _leaf_mat == null:
		_leaf_mat = StandardMaterial3D.new()
		_leaf_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_leaf_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_leaf_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		_leaf_mat.billboard_keep_scale = true
		_leaf_mat.vertex_color_use_as_albedo = true
		_leaf_mat.albedo_texture = _leaf_tex()
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = count if not Settings.is_lite() else max(4, count / 2)
	p.lifetime = 1.8
	var q := QuadMesh.new()
	q.material = _leaf_mat
	p.mesh = q
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = max(0.2, spread)
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 1.5
	p.initial_velocity_max = 4.0
	p.gravity = Vector3(0.4, -3.2, 0.2)
	p.damping_min = 1.5
	p.damping_max = 3.0
	p.angle_min = -180
	p.angle_max = 180
	p.angular_velocity_min = -300
	p.angular_velocity_max = 300
	p.scale_amount_min = 0.09
	p.scale_amount_max = 0.18
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.75, 1.0])
	ramp.colors = PackedColorArray([col, col.darkened(0.15), Color(col.darkened(0.2), 0.0)])
	p.color_ramp = ramp
	add_child(p)
	p.global_position = pos
	p.emitting = true
	get_tree().create_timer(2.2).timeout.connect(p.queue_free)

static var _leaf_t: ImageTexture
static func _leaf_tex() -> ImageTexture:
	if _leaf_t:
		return _leaf_t
	var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			# an almond leaf shape with a darker midrib
			var u := (x - 15.5) / 15.5
			var v := (y - 15.5) / 15.5
			var w := 0.55 * (1.0 - v * v)
			var inside: bool = absf(u) < w and absf(v) < 0.95
			var a := 1.0 if inside else 0.0
			var shade: float = 0.82 if absf(u) < 0.06 else 1.0 - absf(u) * 0.25
			img.set_pixel(x, y, Color(shade, shade, shade, a))
	_leaf_t = ImageTexture.create_from_image(img)
	return _leaf_t
