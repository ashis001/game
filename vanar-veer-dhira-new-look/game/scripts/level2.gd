extends "res://scripts/level1.gd"
## The whole land in one piece: the ridge of level 1 (home glade to watch tower) and, straight on, level 2, The Deep Jungle without an end. Squares grow round Dhira and vanish far behind.
## level1.tscn begins on the ridge (or in the jungle when level 1 is won), level2.tscn always in the jungle.
var chunks := {}; var jobs: Array[Grow] = []; var seeds: Array; var meshes := {}; var ground: ShaderMaterial; var shaft: QuadMesh; var rooms := {}; var sea: MeshInstance3D; var grid: PackedInt32Array; var here := Vector2i(9999, 9999); var hunt: Hunt
const NEAR := 3 # squares to every side
const EDGE := -3 # the jungle squares begin at z = -96, a little behind the watch tower; before that is the ridge of level1.gd. Row -3 has only plants, thin along the edge of the hilltop
var first := false # level 1: the fight on the ridge comes first
func _ready() -> void:
	var args := OS.get_cmdline_user_args(); var one := scene_file_path.ends_with("level1.tscn"); var fight_ := "fight=1" in args or "fight=2" in args
	for a in args: if a.begins_with("play=") or a.begins_with("shots="):
		Bag.path = ""
		if not Bag.ready and one and (fight_ or "strong" in args): Bag.level = 4; Bag.owned = {"bamboo": 1, "iron": 1}; Bag.weapon = "iron"; Bag.boons = {"might": 1, "heart": 1, "ember": 1}; Bag.coins = 500
		elif not Bag.ready and not one: Bag.level = 5; Bag.owned = {"bamboo": 1, "iron": 2}; Bag.weapon = "iron"; Bag.boons = {"might": 2, "heart": 1, "ember": 1}; Bag.coins = 200
	if "storm" in args: Bag.owned["storm"] = 1; Bag.weapon = "storm"
	if "fpp" in args: Dhira.liked_fpp = true
	Bag.open(); first = one and (Bag.stage < 2 or Raid.stay); if not first: Bag.stage = 2
	if Bag.wild.is_empty(): Bag.wild = {"seed": randi() % 90000 + 1 if Bag.path != "" else 7, "done": {}, "seen": {}, "home": Vector2i.ZERO, "freed": 0}
	if Bag.wild.home.y > 0: Bag.wild.home = Vector2i.ZERO # older saves knew places where the ridge is now
	for k: Vector2i in Bag.wild.seen.keys(): if k.y > 0: Bag.wild.seen.erase(k)
	for a in args:
		if a.begins_with("freed="): Bag.wild.freed = int(a.trim_prefix("freed=")); Bag.level = 5 + Bag.wild.freed; Bag.boons = {"might": 3, "heart": 2, "ember": 2}
		if a.begins_with("seed="): Bag.wild.seed = int(a.trim_prefix("seed="))
	var t00 := Time.get_ticks_msec()
	Bag.save(); Ridge.wild = not first; Wild.setup(Bag.wild.seed); rng.seed = 11; hud = Hud.new(); add_child(hud); _light(); seeds = _seeds(); _ground(); Ridge.before = true; _plants(); Ridge.before = false; _hills(); _tower(); _glade(); _log(24.0); painted = false; _air(); ground = _earth(); shaft = QuadMesh.new(); shaft.size = Vector2(2, 2); var sm := ShaderMaterial.new(); sm.shader = load("res://shaders/shaft.gdshader"); shaft.material = sm; _sea(); for m in hills: tones.append(m.get_shader_parameter("tone"))
	print("LAND in %d ms" % (Time.get_ticks_msec() - t00))
	for j in Grow.N: for i in Grow.N: var k := j * (Grow.N + 1) + i; grid.append_array([k, k + 1, k + Grow.N + 1, k + 1, k + Grow.N + 2, k + Grow.N + 1])
	var o := Wild.spot(Vector2i.ZERO)
	var home := Wild.spot(Bag.wild.home); var p := Ridge.at(home.x, home.y) if Bag.wild.home != Vector2i.ZERO else Ridge.at(o.x + 1.0, o.y - 4.5)
	if first: p = Ridge.at(Ridge.path_x(66.0), 66.0)
	if first and (Raid.from_fight > 0 or fight_): var z: float = ARENAS[Raid.from_fight if Raid.from_fight > 0 else (2 if "fight=2" in args else 1)] + 13.0; p = Ridge.at(Ridge.path_x(z), z)
	dhira = Dhira.new(); dhira.hud = hud; dhira.ladders = ladders; add_child(dhira); dhira.position = p + Vector3.UP * 0.15; dhira.model.rotation.y = PI; dhira.set_physics_process(false)
	gilu = load("res://assets/characters/Gilu_game.glb").instantiate(); add_child(gilu); var ga: AnimationPlayer = gilu.find_children("*", "AnimationPlayer", true, false)[0]; for n in ["Idle", "Run"]: ga.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	ga.play("Idle"); gilu.position = p + Vector3(1.2, 0, -1.5); _look_after()
	var wait_ := hud._label(30, Color(0.85, 1.0, 0.75)); wait_.text = "The ridge wakes up..." if first else "Into the deep jungle..."; wait_.set_anchors_and_offsets_preset(Control.PRESET_CENTER); wait_.grow_horizontal = Control.GROW_DIRECTION_BOTH; hud.add_child(wait_); var t0 := Time.get_ticks_msec(); var need := 0
	while need < 60: # first the land round Dhira, then the curtain opens
		_stream(4); need = 0; for x in range(-NEAR, NEAR + 1): for z in range(-NEAR, NEAR + 1): if chunks.has(here + Vector2i(x, z)) or here.y + z > EDGE or Vector2(x, z).length() > NEAR + 0.6: need += 1
		if need >= 49: break
		await get_tree().process_frame
	print("GROWN %d squares in %d ms" % [chunks.size(), Time.get_ticks_msec() - t0]); wait_.queue_free(); dhira.set_physics_process(true); breeze = Breeze.make(self); add_child(breeze)
	if first:
		if "at=tower" in args: story = Story.new(); story.lv = self; add_child(story); story.on = false; story.from_tower = true # the chariot scene, kept for the story
		else: raid = Raid.new(); raid.lv = self; dhira.raid = raid; add_child(raid)
	else: _hunt(false)
	for a in args:
		if a.begins_with("shots=") and not "cost" in args and a != "shots=none":
			if first: _shots(a.trim_prefix("shots="))
			else: _tour(a.trim_prefix("shots="))
		if a.begins_with("poses="): _poses(a.trim_prefix("poses="))
		if a == "windshow": _windshow()
		if a == "cost": _cost()
		if a.begins_with("play="): add_child(AutoPlay.make(self, a.trim_prefix("play=")) if raid == null else (FightBot.make(self, a.trim_prefix("play=")) if first else HuntBot.make2(self, a.trim_prefix("play="))))
func _hunt(carried: bool) -> void: Ridge.wild = true; hunt = Hunt.new(); hunt.carried = carried; raid = hunt; hunt.lv = self; dhira.raid = hunt; add_child(hunt)
func go_on() -> void: # level 1 is won: the same land, the same Dhira, only the task changes
	var old := raid; old.set_physics_process(false); for a: AudioStreamPlayer in [old.air, old.drums, old.music]: create_tween().tween_property(a, "volume_db", -60.0, 2.5)
	first = false; _hunt(true)
func _exit_tree() -> void: for g in jobs: WorkerThreadPool.wait_for_task_completion(g.task)
# ------------------------------------------------ light, air, far things
func _air() -> void: # warm sun through the roof, cool dim shade, deep green distance
	env.glow_bloom = 0.0; RenderingServer.directional_shadow_atlas_set_size(2048, true)
	pollen = CPUParticles3D.new(); pollen.amount = 70; pollen.lifetime = 9.0; pollen.preprocess = 9.0; pollen.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; pollen.emission_box_extents = Vector3(9, 3.2, 9); pollen.gravity = Vector3.ZERO; pollen.direction = Vector3(1, 0.3, 0.4); pollen.spread = 60.0; pollen.initial_velocity_min = 0.08; pollen.initial_velocity_max = 0.30; pollen.scale_amount_min = 0.5; pollen.scale_amount_max = 1.3
	var q := QuadMesh.new(); q.size = Vector2(0.022, 0.022); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.albedo_color = Color(1.0, 0.90, 0.55, 0.75); var gt := GradientTexture2D.new(); gt.width = 32; gt.height = 32; gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1.0, 0.5); gt.gradient = Gradient.new(); gt.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)]); m.albedo_texture = gt; m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; m.distance_fade_min_distance = 0.4; m.distance_fade_max_distance = 1.4; q.material = m; pollen.mesh = q; add_child(pollen)
const HAZE := Color(0.155, 0.275, 0.250)
var pollen: CPUParticles3D
var tones: Array[Color] = []; var airy := -1.0
func set_gloom(v: float) -> void: gloom = v; skym.set_shader_parameter("dark", v); airy = -1.0
func _breath(z: float) -> void: # the bright hilltop of level 1 as far as the tower; down the slope it slowly turns into the dimmer green light of the jungle
	var a := smoothstep(-80.0, -128.0, z); if absf(a - airy) < 0.002: return
	airy = a; var v := gloom; env.fog_density = lerpf(0.0042, 0.0085, a); env.fog_light_color = MIST.lerp(Color(0.17, 0.19, 0.23), v).lerp(HAZE.lerp(Color(0.05, 0.08, 0.11), v), a); env.fog_height_density = 0.05 * (1.0 - a); env.fog_sky_affect = 0.15 * a
	env.ambient_light_sky_contribution = 0.25 * (1.0 - a); env.ambient_light_color = SHADE.lerp(Color(0.64, 0.76, 0.66), a); env.ambient_light_energy = lerpf(lerpf(0.92, 1.5, v), lerpf(0.94, 0.75, v), a); env.tonemap_exposure = lerpf(0.66, 1.0, a); env.glow_intensity = lerpf(0.24, 0.32, a); env.glow_bloom = 0.03 * a; env.adjustment_saturation = lerpf(1.0, 0.98, a)
	sun.light_energy = lerpf(lerpf(SUN_E, 0.35, v), lerpf(2.75, 0.7, v), a); sun.light_color = SUN.lerp(Color(0.70, 0.76, 0.92), v).lerp(Color(1.0, 0.94, 0.80).lerp(Color(0.62, 0.74, 0.95), v), a); sun.directional_shadow_max_distance = lerpf(62.0, 27.0, a); sun.directional_shadow_split_1 = lerpf(0.1, 0.28, a); sun.shadow_blur = lerpf(1.0, 2.4, a)
	for m in vale.gloomy: m.set_shader_parameter("gloom", v)
	leaf_light = Vector3(0.64, 0.76, 0.66) * lerpf(0.62, env.ambient_light_energy, a) # seen from the bright hill the forest below is deep and dim
	for i in tones.size(): var m := hills[i]; m.set_shader_parameter("dark", v); m.set_shader_parameter("tone", tones[i].lerp(Color(0.16, 0.27, 0.22).lerp(tones[i], 0.30), a)); m.set_shader_parameter("mist", Color(0.66, 0.72, 0.73).lerp(Color(0.50, 0.64, 0.66), a))
var leaf_light := Vector3.ONE
func _sea() -> void:
	var v := PackedVector3Array(); var c := PackedColorArray(); var x := PackedInt32Array(); var R := [88.0, 88.0, 96.0, 108.0, 124.0, 145.0, 172.0, 205.0, 245.0, 300.0, 370.0, 460.0, 580.0, 760.0]; var M := 128
	for i in R.size(): for k in M + 1: var a := TAU * k / M; v.append(Vector3(cos(a) * R[i], -8.0 if i == 0 else 0.0, sin(a) * R[i])); c.append(Color(0.0 if i == 0 else 1.0, 0, 0))
	for i in R.size() - 1: for k in M: var a := i * (M + 1) + k; x.append_array([a, a + M + 1, a + 1, a + 1, a + M + 1, a + M + 2])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_COLOR] = c; a[Mesh.ARRAY_INDEX] = x; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var s := ShaderMaterial.new(); s.shader = load("res://shaders/canopy_sea.gdshader"); var nt := NoiseTexture2D.new(); nt.seamless = true; nt.width = 256; nt.height = 256; var n := FastNoiseLite.new(); n.frequency = 0.02; n.fractal_octaves = 4; nt.noise = n; nt.generate_mipmaps = true; s.set_shader_parameter("noise", nt); var ct := NoiseTexture2D.new(); ct.seamless = true; ct.width = 256; ct.height = 256; var cn := FastNoiseLite.new(); cn.noise_type = FastNoiseLite.TYPE_CELLULAR; cn.frequency = 0.05; cn.fractal_type = FastNoiseLite.FRACTAL_NONE; ct.noise = cn; ct.generate_mipmaps = true; s.set_shader_parameter("crowns", ct); m.surface_set_material(0, s)
	sea = MeshInstance3D.new(); sea.mesh = m; sea.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sea.extra_cull_margin = 60.0; add_child(sea)
func _earth() -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/jungle_ground.gdshader")
	for p in [["soil", "forest_ground_04_diff"], ["soil_n", "forest_ground_04_nor_gl"], ["rock", "mossy_rock_diff"]]: m.set_shader_parameter(p[0], tex(p[1]))
	m.set_shader_parameter("soft", load("res://assets/jungle/soft_noise.png")); return m
# ------------------------------------------------ what grows
func _seeds() -> Array:
	var r := []; meshes = {"giant": [], "palm": [], "banana": [], "treefern": [], "bamboo": [], "bloom": [], "bush": [], "fern": [], "posy": [], "turf": []}
	for i in Flora.TREES.size(): meshes.giant.append(Flora.make("giant", 40 + i * 7, Flora.TREES[i]))
	meshes["small"] = []; for i in Flora.SMALL.size(): meshes.small.append(Flora.make("small", 40 + i * 7, Flora.SMALL[i]))
	for i in Flora.BUSHES.size(): meshes.bush.append(Flora.make("bush", 40 + i * 7, Flora.BUSHES[i]))
	for i in 3: meshes.fern.append(Flora.make("fern", 40 + i * 7, [{"tint": Color(0.78, 0.86, 0.72)}, {"tint": Color(1.0, 0.9, 0.62)}, {"dye": Color(0.56, 0.40, 0.20), "dyed": 0.7}][i]))
	for k in [["palm", 2], ["banana", 2], ["treefern", 2], ["bamboo", 1], ["bloom", 2], ["posy", 4], ["turf", 2]]: for i in k[1]: meshes[k[0]].append(Flora.make(k[0], 40 + i * 7))
	for i in Flora.TREES.size(): ghosts.append(Flora.shadow_of(40 + i * 7, Flora.TREES[i]))
	r.append({"name": "giant", "count": 52, "open": 3.7, "size": Vector2(0.72, 1.25), "far": 118.0, "shadow": false, "sink": 0.1, "tilt": 0.05, "apart": 3.3, "trunk": 0.75, "stem": range(Flora.TREES.size()).map(Flora.trunk_of), "dark": 3.4, "pick": [0, 0, 0, 0, 1, 1, 1, 2, 3, 3, 4, 5, 6, 6, 7, 7, 7, 8, 8, 8]})
	r.append({"name": "small", "count": 24, "open": 2.9, "size": Vector2(0.75, 1.35), "far": 72.0, "shadow": true, "sink": 0.04, "tilt": 0.1, "apart": 2.6, "trunk": 0.20, "dark": 2.0, "pick": [0, 0, 1, 2, 3, 4, 5, 5, 5, 6, 6, 6]})
	r.append({"name": "palm", "count": 11, "open": 3.4, "size": Vector2(0.7, 1.15), "far": 95.0, "shadow": true, "sink": 0.05, "tilt": 0.1, "apart": 2.4, "trunk": 0.24})
	r.append({"name": "bamboo", "count": 16, "open": 3.6, "size": Vector2(0.75, 1.1), "far": 90.0, "shadow": false, "sink": 0.05, "tilt": 0.1, "apart": 2.6, "trunk": 0.75, "patch": 1.0, "rare": 0.12, "dark": 2.2})
	r.append({"name": "banana", "count": 27, "open": 2.9, "size": Vector2(0.75, 1.25), "far": 80.0, "shadow": true, "sink": 0.04, "tilt": 0.2, "patch": 2.0, "rare": -0.10, "thin": 0.3, "dark": 1.7})
	r.append({"name": "treefern", "count": 40, "open": 2.5, "size": Vector2(0.7, 1.2), "far": 60.0, "shadow": false, "sink": 0.04, "tilt": 0.2, "patch": 3.0, "rare": -0.2, "thin": 0.4})
	r.append({"name": "bloom", "count": 16, "open": 1.7, "size": Vector2(0.75, 1.2), "far": 55.0, "shadow": false, "sink": 0.02, "tilt": 0.2, "patch": 5.0, "rare": 0.05})
	r.append({"name": "bush", "count": 46, "open": 2.9, "size": Vector2(0.75, 1.4), "far": 62.0, "shadow": true, "sink": 0.05, "tilt": 0.4, "apart": 1.5, "thin": 0.25, "dark": 1.0, "pick": [0, 0, 0, 1, 1, 2, 3, 4]})
	r.append({"name": "fern", "count": 170, "open": 1.6, "size": Vector2(0.7, 1.35), "far": 42.0, "shadow": false, "sink": 0.02, "tilt": 0.6, "thin": 0.25, "pick": [0, 0, 0, 1, 1, 2]})
	r.append({"name": "posy", "count": 90, "open": 1.0, "size": Vector2(0.8, 1.3), "far": 26.0, "shadow": false, "sink": 0.02, "tilt": 0.8, "patch": 4.0, "rare": 0.02, "thin": 0.6})
	for d in [["calathea_orbifolia_01", 44, 1.6, 1.4, 2.8, 36.0, 1.25, 0.4], ["anthurium_botany_01", 32, 1.7, 1.3, 2.4, 38.0, 1.25, 0.4]]:
		var l := _parts(d[0]); if l.size() > 4: l = l.slice(0, 3)
		l = l.map(func(m): return m.duplicate()) # level 1 has the same plants with its own leaves
		for m: Mesh in l: for i in m.get_surface_count(): var o := m.surface_get_material(i) as BaseMaterial3D; m.surface_set_material(i, Flora.leaf(o.albedo_texture, {"bump": o.normal_texture, "tall": d[7], "far_": d[5], "sway": 0.05, "bright": d[6], "wax": 0.4, "calm": 0.35}))
		meshes[d[0]] = l; r.append({"name": d[0], "count": d[1], "open": d[2], "size": Vector2(d[3], d[4]), "far": d[5], "shadow": false, "sink": 0.04, "tilt": 0.6, "thin": 0.25})
	var fall := PlaneMesh.new(); fall.size = Vector2(1.7, 1.7); fall.material = Flora.leaf(load("res://assets/jungle/soft_fallen.png"), {"bump": load("res://assets/jungle/soft_fallen_bump.png"), "shade": 1.0, "sway": 0.0, "far_": 24.0, "wax": 0.05, "tall": 0.001}); meshes["fallen"] = [fall]
	r.append({"name": "fallen", "count": 85, "open": 0.0, "size": Vector2(0.6, 1.2), "far": 24.0, "shadow": false, "sink": -0.035, "tilt": 1.0})
	for d in [["root_cluster_01", 3, 3.0, 0.45, 0.8, 0.25, 0.7], ["dead_tree_trunk", 4, 2.9, 1.5, 2.6, -0.03, 0.35]]: # big roots and fallen trunks
		var l := _parts(d[0]); for m: Mesh in l: for i in m.get_surface_count(): var o := m.surface_get_material(i) as BaseMaterial3D; o.albedo_color = Color(1.25, 1.15, 0.95); o.metallic = 0.0
		meshes[d[0]] = l; r.append({"name": d[0], "count": d[1], "open": d[2], "size": Vector2(d[3], d[4]), "far": 60.0, "shadow": true, "sink": d[5], "tilt": 0.9, "trunk": d[6], "dark": 1.6})
	for n in ["rock_moss_set_01", "rock_moss_set_02"]: meshes[n] = _parts(n); r.append({"name": n, "count": 5, "open": 2.8, "size": Vector2(0.45, 1.25), "far": 90.0, "shadow": true, "sink": 0.14, "tilt": 0.6, "stone": true})
	meshes["tree_stump_01"] = _parts("tree_stump_01"); r.append({"name": "tree_stump_01", "count": 2, "open": 2.4, "size": Vector2(0.8, 1.3), "far": 60.0, "shadow": true, "sink": 0.08, "tilt": 0.7, "trunk": 0.6})
	r.append({"name": "turf", "count": 3400, "open": 0.75, "size": Vector2(0.65, 1.30), "far": 34.0, "shadow": false, "sink": 0.02, "tilt": 0.9, "thin": 0.35, "shy": 1.5, "rare": -0.42, "patch": 7.0})
	for q in r: q["parts"] = meshes[q.name].size()
	for n in ["rock_moss_set_01", "rock_moss_set_02"]: hulls[n] = meshes[n].map(func(m: Mesh): return m.create_convex_shape(true, true))
	return r
var breeze: Breeze; var rustled := 0.0
func rustle(at: Vector3) -> void: # the soft sound of leaves, not at every tree
	var now := Time.get_ticks_msec() / 1000.0; if now - rustled < 2.6 or raid == null or raid.finish == null or raid.finish.on: return
	rustled = now; raid.sound("leaves", at.distance_to(dhira.global_position) + 6.0)
var hulls := {}; var ghosts: Array[ArrayMesh] = []
# ------------------------------------------------ squares come and go
func _stream(most := 1) -> void:
	var p := dhira.global_position; var c := Vector2i(floori(p.x / Grow.S), floori(p.z / Grow.S))
	if c != here:
		here = c; var want := []
		for x in range(-NEAR, NEAR + 1): for z in range(-NEAR, NEAR + 1): if Vector2(x, z).length() <= NEAR + 0.6: var k := c + Vector2i(x, z); if k.y <= EDGE and not chunks.has(k) and not jobs.any(func(g): return g.key == k): want.append(k)
		want.sort_custom(func(a, b): return (a - c).length_squared() < (b - c).length_squared())
		for k in want: var g := Grow.new(); g.key = k; g.kinds = seeds; g.task = WorkerThreadPool.add_task(g.run, false, "jungle"); jobs.append(g)
		for k in chunks.keys(): if Vector2(k - c).length() > NEAR + 1.8: chunks[k].queue_free(); chunks.erase(k)
	var n := 0
	for g in jobs.duplicate():
		if n >= most: break
		if g.done and WorkerThreadPool.is_task_completed(g.task): WorkerThreadPool.wait_for_task_completion(g.task); jobs.erase(g); if Vector2(g.key - here).length() <= NEAR + 1.8: _plant(g); n += 1
func _plant(g: Grow) -> void:
	var r := Node3D.new(); r.position = Vector3(g.key.x * Grow.S, 0, g.key.y * Grow.S); var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = g.verts; a[Mesh.ARRAY_NORMAL] = g.norms; a[Mesh.ARRAY_COLOR] = g.cols; a[Mesh.ARRAY_INDEX] = grid
	var b := StaticBody3D.new(); b.collision_layer = 1; r.add_child(b)
	if g.key.y < EDGE:
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); m.surface_set_material(0, ground); var e := MeshInstance3D.new(); e.mesh = m; e.layers = 3; e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; r.add_child(e)
		var hs := HeightMapShape3D.new(); hs.map_width = Grow.N + 1; hs.map_depth = Grow.N + 1; hs.map_data = g.hmap; var cs := CollisionShape3D.new(); cs.shape = hs; cs.position = Vector3(16, 0, 16); b.add_child(cs)
	for t in g.trunks: var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = t[1]; s.height = t[2]; c.shape = s; c.position = t[0] + Vector3.UP * t[2] / 2.0; b.add_child(c)
	if not g.stones.is_empty():
		var l := StaticBody3D.new(); l.collision_layer = 17; r.add_child(l)
		for t in g.stones: var c := CollisionShape3D.new(); c.shape = hulls[t[3]][t[0]]; c.transform = Transform3D((t[1] as Transform3D).basis.orthonormalized(), t[1].origin); c.scale = Vector3.ONE * t[2]; l.add_child(c)
	for q: Dictionary in seeds:
		var lists: Dictionary = g.plants[q.name]
		for k: int in lists:
			_bunch(r, meshes[q.name][k % 100], lists[k], q.far + 12.0, q.shadow)
			if q.name == "giant": _bunch(r, ghosts[k % 100], lists[k], 56.0, true); (r.get_child(-1) as MultiMeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	if not g.shafts.is_empty(): _bunch(r, shaft, g.shafts, 50.0, false)
	r.set_meta("crowns", g.crowns); add_child(r); chunks[g.key] = r
func _bunch(r: Node3D, mesh: Mesh, buf: PackedFloat32Array, far: float, shadow: bool) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = buf.size() / 12; mm.buffer = buf; var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.visibility_range_end = far; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.set_meta("m", mesh); r.add_child(n)
func _look_after() -> void: # what the shaders must know about the camera, and the far ring
	var c := get_viewport().get_camera_3d(); if c == null: return
	_breath(c.global_position.z); RenderingServer.global_shader_parameter_set("amb", leaf_light)
	RenderingServer.global_shader_parameter_set("lens", c.global_position); RenderingServer.global_shader_parameter_set("feet", dhira.global_position); RenderingServer.global_shader_parameter_set("hero", dhira.global_position if dhira.cam_free or (raid and raid.finish.on) else Vector3(0, -1000, 0)); if pollen: pollen.global_position = c.global_position - c.global_basis.z * 5.0
	var p := c.global_position; var g := Wild.plain(Vector2(p.x, p.z)); sea.position = Vector3(snappedf(p.x, 4.0), g, snappedf(p.z, 4.0))
	for h in find_children("Hill*", "MeshInstance3D", false, false): h.position = Vector3(p.x, 0, p.z) * smoothstep(-90.0, -240.0, p.z)
var tick := 0.0; var slow := 0.0
func _process(dt: float) -> void:
	if dhira == null: return
	_look_after(); if breeze == null: return
	slow = clampf(slow + (dt if Engine.get_frames_per_second() < 38 else -dt * 0.5), 0.0, 4.0) # a weak phone: draw the 3D picture a little smaller, buttons stay sharp
	if slow >= 4.0 and not Phone.on and not OS.has_feature("movie") and get_viewport().scaling_3d_scale > 0.62: slow = 0.0; get_viewport().scaling_3d_scale -= 0.12; print("PICTURE SCALE ", get_viewport().scaling_3d_scale)
	_stream(1); tick -= dt
	if tick <= 0.0 and hunt: # places are built when Dhira comes near and put away far behind
		tick = 0.4; var p := Vector2(dhira.global_position.x, dhira.global_position.z); var c := Wild.cell(p)
		for i in range(-1, 2): for j in range(-1, 2): var k := c + Vector2i(i, j); if not rooms.has(k) and Wild.spot(k).distance_to(p) < 85.0: rooms[k] = Room.build(self, k)
		for k in rooms.keys(): if Wild.spot(k).distance_to(p) > 115.0: rooms[k].queue_free(); rooms.erase(k)
# ------------------------------------------------ pictures for checking: godot res://level2.tscn -- shots=<folder>
func _windshow() -> void: # films the wind with a still camera: godot res://level2.tscn -- shots=none windshow
	hud.visible = false; hunt.quiet = true; dhira.cam_free = true; await get_tree().create_timer(0.3).timeout; var t := Wild.trail(Vector2i.ZERO, Vector2i(0, -1)); var i := int(0.12 * t.size()); var d := (t[i + 1] - t[i]).normalized(); dhira.position = Ridge.at(t[i].x, t[i].y) + Vector3.UP * 0.2; dhira.yaw = atan2(-d.x, -d.y); dhira.pitch = 0.06; dhira.model.rotation.y = dhira.yaw + PI; dhira.frozen = true
	breeze.calm = 2.5; await get_tree().create_timer(14.0).timeout; get_tree().quit()
func _tour(dir: String) -> void:
	hud.fade.visible = false; hunt.quiet = true; dhira.cam_free = true; await get_tree().create_timer(0.6).timeout; var way := Wild.route(Vector2i.ZERO, func(c): return Wild.kind(c) == "pool"); print("WAY ", way.map(func(c): return Wild.kind(c)))
	var list := [["start", Vector2i.ZERO, Vector2i(0, -1), 0.05], ["trail", Vector2i.ZERO, Vector2i(0, -1), 0.45], ["camp", Vector2i.ZERO, Vector2i(0, -1), 0.86], ["trail2", Vector2i(0, -1), Vector2i(0, -2), 0.5], ["treasure", Vector2i(0, -1), Vector2i(0, -2), 0.88]]; if way.size() > 1: list.append(["pool", way[-2], way[-1], 0.85])
	for s in list:
		var t := Wild.trail(s[1], s[2]); var f: float = s[3] * (t.size() - 1); var i := mini(int(f), t.size() - 2); var p := t[i].lerp(t[i + 1], f - i); var d := (t[i + 1] - t[i]).normalized(); dhira.position = Ridge.at(p.x, p.y) + Vector3.UP * 0.2; dhira.yaw = atan2(-d.x, -d.y); dhira.pitch = -0.10; dhira.model.rotation.y = dhira.yaw + PI; dhira.frozen = true
		for k in 200: await get_tree().process_frame; if jobs.is_empty() and k > 50: break
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(dir + "/" + s[0] + ".png"); print("SHOT ", s[0], " fps ", Engine.get_frames_per_second(), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	dhira.cam_free = false; var o := Wild.spot(Vector2i.ZERO); dhira.cam.global_position = Ridge.at(o.x, o.y) + Vector3(0, 27, 20); dhira.cam.look_at(Ridge.at(o.x, o.y - 40) + Vector3.UP * 12.0); dhira.position = Ridge.at(o.x, o.y - 4.5); for k in 120: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(dir + "/above.png"); get_tree().quit()
func _cost() -> void: # how long the graphics chip needs for each part: godot res://level2.tscn -- shots=x cost
	hud.fade.visible = false; hunt.quiet = true; dhira.cam_free = true; await get_tree().create_timer(0.5).timeout; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var t := Wild.trail(Vector2i.ZERO, Vector2i(0, -1)); var p := t[5]; var d := (t[6] - t[5]).normalized(); dhira.position = Ridge.at(p.x, p.y) + Vector3.UP * 0.2; dhira.yaw = atan2(-d.x, -d.y); dhira.frozen = true; var v := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(v, true); await get_tree().create_timer(2.0).timeout
	var see := func(what: String) -> void:
		await get_tree().create_timer(0.25).timeout; var g := 0.0; var c := 0.0; var t0 := Time.get_ticks_usec(); for i in 40: await get_tree().process_frame; g += RenderingServer.viewport_get_measured_render_time_gpu(v); c += RenderingServer.viewport_get_measured_render_time_cpu(v)
		print("COST %-24s frame %.1f ms, gpu %.1f, cpu %.1f, tris %dk" % [what, (Time.get_ticks_usec() - t0) / 40000.0, g / 40.0, c / 40.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME) / 1000])
	await see.call("everything"); sun.shadow_enabled = false; await see.call("no shadow"); sun.shadow_enabled = true; env.glow_enabled = false; await see.call("no glow"); env.glow_enabled = true; get_viewport().scaling_3d_scale = 0.7; await see.call("scale 0.7"); get_viewport().scaling_3d_scale = 1.0; get_viewport().msaa_3d = Viewport.MSAA_DISABLED; await see.call("no msaa")
	for q in seeds.filter(func(q): return q.name in ["giant", "bush", "turf", "fern"]):
		for n in find_children("*", "MultiMeshInstance3D", true, false): n.visible = not n.get_meta("m") in meshes[q.name]
		await see.call("no " + q.name)
	for n in find_children("*", "MultiMeshInstance3D", true, false): n.visible = n.get_meta("m") != shaft
	await see.call("no sunbeams"); for n in find_children("*", "MultiMeshInstance3D", true, false): n.visible = false
	await see.call("no plants"); get_tree().quit()
