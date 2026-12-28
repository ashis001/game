class_name Station extends Node3D
## One place on the line (Kestrel Station, the sawmill, Harrow Bridge, the ironworks, the coast), built from data/<id>_layout.json:
## painted ground and hills, water, tracks, buildings, plants, wires, lamps, fires, mist, light shafts, sky, sun, fog and navigation.
var fires: PackedVector3Array; var _splat: Image
## Gravel, concrete and rail bed ring under a boot; grass and earth do not.
func hard(p: Vector3) -> bool:
	var r: Array = L.terrain.rect; var c := _splat.get_pixel(clampi(int((-p.x - r[0]) / r[2] * _splat.get_width()), 0, _splat.get_width() - 1), clampi(int((p.z - r[1]) / r[3] * _splat.get_height()), 0, _splat.get_height() - 1)); return c.r + c.g < 0.5
var id := "station"; var spots: PackedVector3Array; var yard := Vector3(-8, 0, 0)
var L: Dictionary
var env_def: Dictionary
var night := false
var sun: DirectionalLight3D; var rim: DirectionalLight3D
const CAST := 1 << 4      ## render layer of everyone the back light touches
var we: WorldEnvironment
var lamps: Array[OmniLight3D] = []
var canopies: Array[MeshInstance3D] = []
var spawns: PackedVector3Array; var fuel: PackedVector3Array; var crates: PackedVector3Array
var mechanic: Vector3; var start: Vector3
var bounds := Rect2(-27, -50, 54, 100)
var nav: NavigationRegion3D
var sun_dir := Vector3.DOWN
var wind := Vector3(0.55, 0, 0.83)
var _travel := 0.0
var _mist: Array[MeshInstance3D] = []; var _mist_mat: StandardMaterial3D
var _shafts: Array[MeshInstance3D] = []; var _shaft_mat: StandardMaterial3D
var dust: GPUParticles3D; var leaves: GPUParticles3D
const LOW := ["Kerb", "PH_dead_tree_trunk", "PH2_AmmoBox", "PH2_Branches", "PH2_WheelRim", "PH_old_military_crate", "ConcreteSlab", "Litter0"]
const POST := {"TelegraphPole": 0.35, "PH_street_lamp_01": 0.35, "Searchlight": 0.6}

func _ready() -> void:
	L = JSON.parse_string(FileAccess.get_file_as_string("res://data/%s_layout.json" % id))
	var g: Dictionary = L.game
	spawns = G.points(g.spawns); fuel = G.points(g.fuel); crates = G.points(g.crates)
	spots = G.points(g.spots); yard = G.v3(g.yard); var bo: Array = g.bounds; bounds = Rect2(-(bo[0] + bo[2]), bo[1], bo[2], bo[3])
	mechanic = G.v3(g.mechanic); start = G.v3(g.player)
	wind = Vector3(-L.wind.dir[0], 0, L.wind.dir[1]).normalized()
	_ground(); _tracks(); _props(); _wires(); _scatter(); _air(); _lights()
	set_time(false)

func track_points() -> PackedVector3Array: return G.points(L.track.ctrl)

func _ground() -> void:
	var t: Dictionary = L.terrain; var r: Array = t.rect
	var img := Image.new(); img.load_png_from_buffer(FileAccess.get_file_as_bytes("res://data/%s_splat.bin" % id)); _splat = img.duplicate()
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/terrain.gdshader")
	m.set_shader_parameter("splat", ImageTexture.create_from_image(img))
	var tiles := Vector4()
	for i in 4:
		var l: Dictionary = t.layers[i]
		m.set_shader_parameter("alb%d" % i, Mats.tex(l.tex, "albedo")); m.set_shader_parameter("nrm%d" % i, Mats.tex(l.tex, "normal"))
		m.set_shader_parameter("tint%d" % i, Vector3(l.tint[0], l.tint[1], l.tint[2])); tiles[i] = l.tile
		if i == 2: m.set_shader_parameter("tint2", Vector3(l.tint[0], l.tint[1], l.tint[2]) * 0.66)      # oily, weathered ballast
	m.set_shader_parameter("tiles", tiles); m.set_shader_parameter("rect", Vector4(r[0], r[1], r[2], r[3]))
	var p := PlaneMesh.new(); p.size = Vector2(r[2], r[3]); p.material = m
	if L.has("height"):
		var hw: int = L.height[0]; var hh: int = L.height[1]; var hi := Image.create_from_data(hw, hh, false, Image.FORMAT_RF, FileAccess.get_file_as_bytes("res://data/%s_height.bin" % id))
		p.subdivide_width = hw - 2; p.subdivide_depth = hh - 2; p.custom_aabb = AABB(Vector3(-90, -8, -150), Vector3(180, 50, 300)); m.set_shader_parameter("hmap", ImageTexture.create_from_image(hi)); m.set_shader_parameter("hilly", true)
	if L.has("water"): _water(L.water)
	var mi := MeshInstance3D.new(); mi.mesh = p; mi.name = "Ground"
	mi.position = Vector3(-(r[0] + r[2] / 2), 0, r[1] + r[3] / 2); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	Models.box_body(self, Vector3(180, 1, 300), Vector3(0, -0.5, 0), Vector3.ZERO, G.GROUND)
	for w in L.walls:
		var s: Array = w.s
		Models.box_body(self, Vector3(s[0], s[1], s[2]), G.v3(w.p), Vector3.ZERO, G.GROUND if w.walk else G.OBSTACLE)
	for q in L.ramps:
		var b := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(3.4, 0.3, 3.7); bm.material = Mats.ze("Concrete"); b.mesh = bm
		add_child(b)
		# a ramp climbs toward its local +Z
		b.transform = Transform3D(Basis(Vector3.UP, G.yaw(q.yaw)) * Basis(Vector3.RIGHT, deg_to_rad(-14)), G.v3(q.p) + Vector3(0, 0.36, 0))
		Models.box_body(self, bm.size, b.position, b.rotation, G.GROUND)

func _water(w: Dictionary) -> void:
	var r: Array = w.rect; var sea: bool = w.get("sea", false); var q := PlaneMesh.new(); q.size = Vector2(r[2], r[3]); q.subdivide_width = 150 if sea else 1; q.subdivide_depth = 200 if sea else 1; var m := ShaderMaterial.new(); m.shader = preload("res://shaders/water.gdshader")
	m.set_shader_parameter("deep", Vector3(w.deep[0], w.deep[1], w.deep[2])); m.set_shader_parameter("shallow", Vector3(w.shallow[0], w.shallow[1], w.shallow[2])); m.set_shader_parameter("flow", Vector2(-w.flow[0], w.flow[1])); m.set_shader_parameter("waves", 1.0 if sea else 0.0); q.material = m
	var mi := MeshInstance3D.new(); mi.mesh = q; mi.name = "Water"; mi.position = Vector3(-(r[0] + r[2] / 2), w.y, r[1] + r[3] / 2); mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)

func _tracks() -> void:
	var path := TrackPath.new(track_points(), 8); var s := 0.0
	while s < path.length:
		var e := path.at(s + 4.0)
		if absf(e[0].z) < 160 and e[0].z > L.track.end: Models.place("Track", self, G.flat(e[0]), atan2(e[1].x, e[1].z), 8.0)
		s += 8.0

func _props() -> void:
	for p in L.props:
		var pos := G.v3(p.p); var rot := G.yaw(p.yaw)
		var tint = Vector3(p.tint[0], p.tint[1], p.tint[2]) if p.tint.size() >= 3 else null
		var mi := Models.place(p.m, self, pos, rot, -p.s if p.fit == "1" else p.s, p.fit == "H", tint)
		if p.m == "Ship": ship = mi; _home = pos
		var sz: Vector3 = mi.mesh.get_aabb().size * mi.basis.get_scale().x
		if sz.y < 0.45: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if maxf(sz.x, sz.z) < 2.0: mi.visibility_range_end = 75
		if p.m in ["Canopy", "SawShed"]:
			canopies.append(mi); mi.set_meta("z", pos.z); mi.set_meta("x", pos.x)
			continue
		if not p.col: continue
		if p.m == "Platform":
			Models.box_body(self, Vector3(sz.x, 0.9, sz.z), pos + Vector3.UP * 0.45, Vector3(0, rot, 0), G.GROUND)
			Models.box_body(self, Vector3(sz.x, 0.55, sz.z), pos + Vector3.UP * 0.27, Vector3(0, rot, 0), G.OBSTACLE)
		elif p.m in LOW: Models.box_body(self, Vector3(sz.x, sz.y * 0.8, sz.z), pos + Vector3.UP * sz.y * 0.4, Vector3(0, rot, 0), G.GROUND)
		elif POST.has(p.m): Models.box_body(self, Vector3(POST[p.m], minf(sz.y, 3.0), POST[p.m]), pos + Vector3.UP * 1.0, Vector3.ZERO, G.OBSTACLE)
		elif p.m == "PH_modular_chainlink_fence": Models.box_body(self, Vector3(sz.x, sz.y, 0.3), pos + Vector3.UP * sz.y / 2, Vector3(0, rot, 0), G.OBSTACLE)
		else: Models.box_body(self, Vector3(sz.x * 0.94, sz.y, sz.z * 0.94), pos + Vector3.UP * sz.y / 2, Vector3(0, rot, 0), G.OBSTACLE)

func _wires() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for w in L.wires:
		var p := G.points(w.pts); var prev := p[0]
		for i in p.size() - 1:
			for k in range(1, 11):
				var t := k / 10.0; var q: Vector3 = p[i].lerp(p[i + 1], t) + Vector3.DOWN * (w.sag * 4.0 * t * (1.0 - t))
				for side in [Vector3(0.014, 0, 0), Vector3(0, 0.014, 0)]:
					for v in [prev - side, prev + side, q + side, prev - side, q + side, q - side]: st.set_normal(Vector3.UP); st.add_vertex(v)
				prev = q
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = Mats.solid(Color(0.05, 0.05, 0.05)); mi.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)

func _scatter() -> void:
	# one MultiMesh per plant type and 30 m cell, so whole patches outside the view are skipped
	for sc in L.scatter:
		var d: Array = sc.d; var mesh_ := Models.mesh(sc.m); var cells := {}
		for i in range(0, d.size(), 5):
			var pos := G.v3(d, i); var c := Vector2i(floori(pos.x / 30.0), floori(pos.z / 30.0))
			if not cells.has(c): cells[c] = []
			cells[c].append(Transform3D(Basis(Vector3.UP, G.yaw(d[i + 3])).scaled(Vector3.ONE * d[i + 4]), pos))
		for c in cells:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh_; mm.instance_count = cells[c].size()
			for i in cells[c].size(): mm.set_instance_transform(i, cells[c][i])
			var n := MultiMeshInstance3D.new(); n.multimesh = mm; add_child(n)
			if sc.get("only", false): n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			elif not sc.shadow or not (sc.m.begins_with("TREE") or sc.m.begins_with("FOL")): n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if not sc.m.begins_with("TREE"): n.visibility_range_end = 95.0; n.visibility_range_end_margin = 8.0

func _lights() -> void:
	sun = DirectionalLight3D.new(); sun.shadow_enabled = true; sun.directional_shadow_max_distance = 95.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS; sun.directional_shadow_split_1 = 0.5
	sun.directional_shadow_blend_splits = true; sun.shadow_bias = 0.04; sun.shadow_normal_bias = 1.2; sun.light_angular_distance = 0.5
	add_child(sun); rim = DirectionalLight3D.new(); rim.light_cull_mask = CAST; rim.shadow_enabled = false; rim.light_specular = 0.6; rim.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY; add_child(rim)
	for l in L.lights:
		var o := OmniLight3D.new(); o.position = G.v3(l.p); o.omni_range = l.range; o.light_color = G.col(l.c); o.omni_attenuation = 1.3; add_child(o); o.set_meta("i", l.i); lamps.append(o)
	for f in L.fires: Fx.fire(self, G.v3(f.p), f.s); fires.append(G.v3(f.p))
	we = WorldEnvironment.new(); add_child(we)

func set_time(is_night: bool) -> void:
	night = is_night
	env_def = L.env.night if night else L.env.day
	var e := env_def
	var p := deg_to_rad(e.sun[0]); var y := deg_to_rad(e.sun[1])
	sun_dir = Vector3(-sin(y) * cos(p), -sin(p), cos(y) * cos(p)).normalized()
	sun.look_at_from_position(Vector3.ZERO, sun_dir)
	sun.light_color = G.col(e.sunColor); sun.light_energy = e.sunI; sun.shadow_opacity = e.shadow
	rim.look_at_from_position(Vector3.ZERO, Vector3(-0.80, -0.52, -0.30)); rim.light_color = Color(0.62, 0.76, 1.0) if night else Color(1.0, 0.93, 0.82); rim.light_energy = 0.6 if night else 1.3
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY; env.sky = Sky.new()
	var sm := ShaderMaterial.new(); sm.shader = preload("res://shaders/sky.gdshader"); env.sky.sky_material = sm
	for k in [["sky_c", e.sky], ["equator", e.equator], ["ground", e.ground]]: sm.set_shader_parameter(k[0], Vector3(k[1][0], k[1][1], k[1][2]))
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_energy = 0.9 if night else 0.62
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.fog_enabled = true; env.fog_mode = Environment.FOG_MODE_DEPTH; env.fog_light_color = G.col(e.fog); env.fog_density = 1.0
	env.fog_depth_begin = e.fogStart; env.fog_depth_end = e.fogEnd; env.fog_depth_curve = 1.0; env.fog_sky_affect = 1.0; env.fog_sun_scatter = 0.12
	env.tonemap_mode = Environment.TONE_MAPPER_ACES; env.tonemap_exposure = pow(2.0, e.exposure) * (1.15 if night else 1.0); env.tonemap_white = 5.0
	env.ssao_enabled = RenderingServer.get_current_rendering_method() != "mobile"; env.ssao_radius = 1.4; env.ssao_intensity = 2.2; env.ssao_power = 1.5
	env.glow_enabled = true; env.glow_intensity = e.bloom * 0.7; env.glow_bloom = 0.04; env.glow_hdr_threshold = 1.1; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT if false else Environment.GLOW_BLEND_MODE_ADDITIVE
	env.adjustment_enabled = true; env.adjustment_contrast = 1.0 + e.contrast * 0.008; env.adjustment_saturation = 1.0 + e.saturation / 100.0
	we.environment = env
	for l in lamps: l.light_energy = l.get_meta("i")[1 if night else 0] * 1.3
	var sc := Vector3(e.sunColor[0], e.sunColor[1], e.sunColor[2]); var sk := Vector3(e.sky[0], e.sky[1], e.sky[2]); var fg := Vector3(e.fog[0], e.fog[1], e.fog[2])
	var amb: Vector3 = sk * 0.75 + sc * (e.sunI * 0.17)
	Fx.air = Color(amb.x, amb.y, amb.z)
	var mist := fg * 0.6 + amb * 0.4
	_mist_mat.albedo_color = Color(mist.x, mist.y, mist.z).linear_to_srgb()
	var sh := sc * (0.25 if night else 0.9); _shaft_mat.albedo_color = Color(sh.x, sh.y, sh.z).linear_to_srgb()
	for pair in [[dust, sc * (0.5 if night else 1.8)], [leaves, amb * 1.1]]:
		var c: Vector3 = pair[1]; pair[0].draw_pass_1.material.albedo_color = Color(c.x, c.y, c.z).linear_to_srgb()
	for s in _shafts: _aim_shaft(s)

func _air() -> void:
	_mist_mat = Mats.card(load("res://fx/mist.png"), Color.WHITE, false, false, 2.5); _mist_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; _mist_mat.billboard_keep_scale = true; _mist_mat.disable_fog = true
	var q := QuadMesh.new(); q.material = _mist_mat
	for m in L.mist:
		var mi := MeshInstance3D.new(); mi.mesh = q; mi.position = G.v3(m.p); mi.scale = Vector3(m.s * 1.7, m.s * 0.55, 1); mi.transparency = 1.0 - m.a
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.set_meta("p", mi.position); add_child(mi); _mist.append(mi)
	_shaft_mat = Mats.card(load("res://fx/shaft.png"), Color.WHITE, true, false, 1.5)
	var sq := QuadMesh.new(); sq.material = _shaft_mat
	for s in L.shafts:
		var mi := MeshInstance3D.new(); mi.mesh = sq; mi.set_meta("d", s); mi.transparency = 1.0 - s.a; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi); _shafts.append(mi)
	dust = _blow(load("res://fx/mist.png"), true, 260, 0.04, 0.09, 0.7, 0.2); leaves = _blow(load("res://fx/leaf.png"), false, 46, 0.16, 0.28, 2.6, 3.0)

func _blow(t: Texture2D, additive: bool, n: int, smin: float, smax: float, speed: float, spin: float) -> GPUParticles3D:
	var p := GPUParticles3D.new(); p.amount = n; p.lifetime = 9.0; p.preprocess = 9.0; p.visibility_aabb = AABB(Vector3(-40, -8, -40), Vector3(80, 20, 80))
	var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents = Vector3(18, 2.4, 18)
	m.direction = wind; m.spread = 12; m.initial_velocity_min = speed * 0.6; m.initial_velocity_max = speed * 1.3; m.gravity = Vector3(0, -0.03 * speed, 0)
	m.scale_min = smin; m.scale_max = smax; m.angle_max = 360; m.angular_velocity_min = -60 * spin; m.angular_velocity_max = 60 * spin
	m.turbulence_enabled = true; m.turbulence_noise_strength = 0.6; m.turbulence_noise_scale = 3.0; m.turbulence_influence_min = 0.03; m.turbulence_influence_max = 0.08
	m.color_ramp = Fx.ramp([[0.0, Color(1, 1, 1, 0)], [0.15, Color(1, 1, 1, 0.85)], [0.8, Color(1, 1, 1, 0.85)], [1.0, Color(1, 1, 1, 0)]])
	var q := QuadMesh.new(); q.material = Mats.card(t, Color.WHITE, additive); p.process_material = m; p.draw_pass_1 = q; add_child(p); q.material.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; q.material.distance_fade_min_distance = 3.5; q.material.distance_fade_max_distance = 6.5
	return p

## The ship at the coast: far out at 0, alongside the pier at 1.
var ship: Node3D; var _home := Vector3.ZERO; var _dock := 0.0; var _at := 0.0; var _sail := false
func dock(k: float) -> void:
	if ship: _dock = k; _sail = false; if k == 0: _at = 0
func sail() -> void: _sail = true
func _ship_move(dt: float, t: float) -> void:
	if _sail: ship.position += Vector3(0.45, 0, 1.5) * dt * 1.5
	else: _at = lerpf(_at, _dock, 1 - exp(-0.35 * dt)); ship.position = _home + Vector3(80, 0, -14) * (1 - _at)
	ship.position.y = _home.y + sin(t * 0.7) * 0.12; ship.rotation.z = sin(t * 0.5) * 0.012
func _aim_shaft(mi: MeshInstance3D) -> void:
	var d: Dictionary = mi.get_meta("d"); var top := G.v3(d.p); var view := G.cam.camera.global_basis.z if G.cam else Vector3(-0.78, 0.47, -0.41)
	var y := -sun_dir; var x := y.cross(view).normalized(); var z := x.cross(y)
	mi.transform = Transform3D(Basis(x * d.w, y * d.len, z), top + sun_dir * d.len * 0.5)

func _process(dt: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	_travel += dt * 5.0
	RenderingServer.global_shader_parameter_set("ze_wind", Vector4(wind.x, wind.z, 1.0 + 0.45 * sin(t * 0.31) * sin(t * 0.13 + 2.0), _travel))
	for i in _mist.size(): _mist[i].position = _mist[i].get_meta("p") + wind * sin(t * 0.12 + i * 1.7) * 2.5
	if ship: _ship_move(dt, t)
	if G.cam:
		var f := G.cam.focus
		dust.global_position = Vector3(f.x, 2.6, f.z) - wind * 3.0; leaves.global_position = Vector3(f.x, 2.2, f.z) - wind * 11.0
	if G.player:      # see through the canopy roof while standing under it
		var pp := G.player.global_position
		for c in canopies:
			var under: bool = G.player.visible and absf(pp.x - c.get_meta("x")) < 6.5 and absf(pp.z - c.get_meta("z")) < (9.0 if c.name.begins_with("Can") else 11.0)
			c.transparency = move_toward(c.transparency, 0.8 if under else 0.0, dt * 3.0)

## Navigation is baked once with the train standing at the platform.
func bake() -> void:
	var nm := NavigationMesh.new(); nm.cell_size = 0.2; nm.cell_height = 0.1; nm.agent_radius = 0.4; nm.agent_height = 1.8; nm.agent_max_climb = 0.4; nm.agent_max_slope = 40.0
	nm.region_min_size = 24.0; nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS; nm.geometry_collision_mask = G.GROUND | G.OBSTACLE | G.TRAIN
	nm.geometry_source_geometry_mode = NavigationMesh.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN; nm.filter_baking_aabb = AABB(Vector3(bounds.position.x - 3, -1, bounds.position.y - 3), Vector3(bounds.size.x + 6, 5, bounds.size.y + 6))
	var map := get_world_3d().navigation_map; NavigationServer3D.map_set_cell_size(map, 0.2); NavigationServer3D.map_set_cell_height(map, 0.1)
	var src := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nm, src, get_parent())
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	if nav: nav.queue_free()
	nav = NavigationRegion3D.new(); nav.navigation_mesh = nm; add_child(nav)

## Walkable spot near p that really connects to the yard (not the strip outside the fence).
func reachable(p: Vector3) -> Vector3:
	var map := get_world_3d().navigation_map; var yard := snap(yard)
	for i in 8:
		var q := snap(p); var path := NavigationServer3D.map_get_path(map, q, yard, false)
		if path.size() > 1 and G.flat_dist(path[-1], yard) < 1.0: return q
		p = p.move_toward(yard, 3.0)
	return yard
func snap(p: Vector3) -> Vector3: return NavigationServer3D.map_get_closest_point(get_world_3d().navigation_map, p)
func quality(q: int) -> void:
	we.environment.ssao_enabled = q > 0 and RenderingServer.get_current_rendering_method() != "mobile"; sun.directional_shadow_max_distance = [42.0, 55.0, 70.0][q]; dust.amount_ratio = [0.3, 0.7, 1.0][q]
	RenderingServer.environment_set_ssao_quality([0, 0, 1][q], true, 0.5, 1, 45, 90)
