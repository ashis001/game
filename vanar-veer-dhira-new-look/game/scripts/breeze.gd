class_name Breeze extends Node3D
## Leaves and petals fall from the real treetops and the wind carries them down through the jungle. Gusts roll through every few seconds and bring more;
## a tree Dhira walks by gives a few extra. The way of each leaf is worked out by the graphics chip (shaders/falling.gdshader), so it costs almost nothing.
const WINDWARD := Vector2(0.87, 0.49); const N := 900; const FAR := 30.0
var lv; var mm: MultiMesh; var mat: ShaderMaterial; var next := 0; var clock := 0.0; var trees := []; var look := 0.0; var gust := 0.0; var owed := 0.0; var wave := 0.0; var calm := 3.0; var brushed := 0.0; var rested := {}; var count := 0; var talk := false
static func make(l) -> Breeze: var b := Breeze.new(); b.lv = l; return b
static var petal_: ImageTexture
static func petal() -> ImageTexture: # a soft bent leaf with a middle vein, a little shade on one half
	if petal_: return petal_
	var im := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64: for x in 64:
		var u := (x + 0.5) / 64.0; var v := (y + 0.5) / 32.0 - 1.0 - 0.18 * sin(u * PI); var w := 0.52 * pow(sin(u * PI), 0.75); var a := clampf((w - absf(v)) * 14.0, 0.0, 1.0); var l := 0.80 + 0.20 * u + (0.0 if v > 0.0 else -0.13) + 0.12 * exp(-absf(v) * 40.0); im.set_pixel(x, y, Color(l, l, l, a))
	im.generate_mipmaps(); petal_ = ImageTexture.create_from_image(im); return petal_
func _ready() -> void:
	talk = "breeze" in OS.get_cmdline_user_args(); var q := PlaneMesh.new(); q.size = Vector2(1.0, 0.72); q.subdivide_width = 1; mat = ShaderMaterial.new(); mat.shader = load("res://shaders/falling.gdshader"); mat.set_shader_parameter("tex", petal()); q.material = mat
	mm = MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = q; mm.instance_count = N; for i in N: mm.set_instance_transform(i, Transform3D(Basis(Vector3(0, -999, 0), Vector3(1, 1, 0), Vector3.ZERO), Vector3.ZERO))
	var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.custom_aabb = AABB(Vector3(-1e5, -1e3, -1e5), Vector3(2e5, 2e3, 2e5)); add_child(m)
func _colour(what: String, k: int) -> Color:
	var d: Dictionary = {"giant": Flora.TREES, "small": Flora.SMALL}[what][k]; var c := Color(0.42, 0.50, 0.17).lerp(Color(0.72, 0.56, 0.22), randf()) # green to dry yellow
	if d.has("dye") and randf() < 0.8: c = d.dye
	return c.lightened(randf() * 0.18).darkened(randf() * 0.15).srgb_to_linear()
func _around() -> void: # the trees whose leaves the player can see
	trees.clear(); var c := get_viewport().get_camera_3d(); if c == null: return
	var o := c.global_position; var ahead := -c.global_basis.z; ahead.y = 0.0; ahead = ahead.normalized()
	for ch in lv.chunks.values():
		if not ch.has_meta("crowns") or absf(ch.position.x + 16.0 - o.x) > FAR + 16.0 or absf(ch.position.z + 16.0 - o.z) > FAR + 16.0: continue
		for t: Array in ch.get_meta("crowns"):
			var at: Vector3 = ch.position + t[1]; var d := Vector3(at.x - o.x, 0, at.z - o.z); var l := d.length(); if l < 7.0 or (l < FAR and d.dot(ahead) > l * 0.72): trees.append([t, at, l])
func _process(dt: float) -> void:
	clock += dt; mat.set_shader_parameter("clock", clock); var d: Dhira = lv.dhira; var v := Vector2(d.velocity.x, d.velocity.z).length()
	calm -= dt; if calm < 0.0: calm = randf_range(10.0, 15.0); wave = 1.0; lv.rustle(d.global_position)
	wave = maxf(wave - dt / 8.0, 0.0); gust = pow(sin(wave * PI), 1.4); RenderingServer.global_shader_parameter_set("wind", gust); RenderingServer.global_shader_parameter_set("gust", clampf(maxf(gust, v / 6.0), 0.0, 1.0))
	look -= dt; if look < 0.0: look = 0.5; _around()
	if trees.is_empty(): return
	owed = minf(owed + dt * (38.0 + 75.0 * gust), 14.0)
	while owed > 1.0: owed -= 1.0; var t: Array = trees.pick_random(); _shed(t, -randf() * 3.5 if t[2] > 17.0 else 0.0) # far ones are already on their way down
	brushed -= dt
	if v > 1.2 and brushed < 0.0:
		brushed = 0.5; var now := clock
		for t: Array in trees:
			if Vector2(t[1].x - d.global_position.x, t[1].z - d.global_position.z).length() < 5.5 and now > rested.get(t[1], 0.0): rested[t[1]] = now + 9.0; for i in 9: _shed(t, randf() * 1.6)
			if rested.size() > 300: rested.clear()
func _shed(t: Array, later := 0.0) -> void: # one leaf lets go
	var tops: Array = lv.meshes[t[0][0]][t[0][2]].get_meta("tops", []); if tops.is_empty(): return
	var top: Vector4 = tops.pick_random(); var a := randf() * TAU; var r := top.w * sqrt(randf()) * 0.95; var from: Vector3 = t[1] + (t[0][4] as Basis) * (Vector3(top.x, top.y, top.z) + Vector3(cos(a) * r, -top.w * 0.35, sin(a) * r))
	var wind := WINDWARD.rotated(randf_range(-0.45, 0.45)) * (0.35 + 1.5 * gust + randf() * 0.35); var fall := randf_range(0.75, 1.35); var land: float = (from.y - t[1].y) / fall + 0.5
	for i in 2: land = maxf((from.y - Ridge.height(from.x + wind.x * land, from.z + wind.y * land) - 0.05) / fall + 0.5, 0.6)
	var petal_kind: bool = t[0][0] == "small"; var size := randf_range(0.13, 0.19) if petal_kind else randf_range(0.18, 0.29)
	mm.set_instance_transform(next, Transform3D(Basis(Vector3(wind.x, clock + later, wind.y), Vector3(fall, land, randf()), Vector3(size, randf_range(0.25, 0.60), 1.0 if randf() < 0.3 else 0.0)), from)); mm.set_instance_color(next, _colour(t[0][0], t[0][2])); next = (next + 1) % N; count += 1
	if talk and count % 100 == 0: print("BREEZE ", count, " fallen, from ", t[0][0], " %.1f m high, lands after %.1f s, trees %d" % [from.y - t[1].y, land, trees.size()])
