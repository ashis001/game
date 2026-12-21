class_name City
extends Node3D
## Battlefield builder: city blocks, roads, the Aether Spire, portals, props, lighting and the road graph used for
## enemy pathfinding. Geometry that never moves is merged into a few big meshes so a phone draws it cheaply.

const SPACING := 16.0
const LINES := [-32.0, -16.0, 0.0, 16.0, 32.0]
const ROAD_W := 6.0
const HALF := 40.0
const PLAZA_R := 10.5

## Map layouts: portal = [grid i, grid j, outward dir]; blocked = road segments closed by energy barriers.
const MAPS := [
	{"portals": [[4, 2, Vector2(1, 0)], [2, 0, Vector2(0, -1)]], "blocked": [[[3, 2], [2, 2]], [[2, 1], [2, 2]], [[4, 2], [4, 3]], [[1, 0], [1, 1]]], "seed": 11},
	{"portals": [[0, 2, Vector2(-1, 0)], [2, 4, Vector2(0, 1)], [2, 0, Vector2(0, -1)]], "blocked": [[[1, 2], [2, 2]], [[2, 3], [2, 2]], [[0, 2], [0, 1]], [[2, 4], [3, 4]]], "seed": 23},
	{"portals": [[4, 2, Vector2(1, 0)], [0, 2, Vector2(-1, 0)], [2, 0, Vector2(0, -1)]], "blocked": [[[2, 1], [2, 2]], [[1, 2], [1, 3]], [[3, 2], [3, 1]], [[0, 2], [0, 3]]], "seed": 37},
	{"portals": [[4, 2, Vector2(1, 0)], [0, 2, Vector2(-1, 0)], [2, 0, Vector2(0, -1)], [2, 4, Vector2(0, 1)]], "blocked": [[[3, 2], [2, 2]], [[1, 2], [1, 1]], [[2, 3], [3, 3]]], "seed": 51},
]

const TIMES := {
	"dusk": {"sun": Color(1.0, 0.62, 0.42), "sun_e": 1.5, "sun_rot": Vector3(-28, -38, 0), "sky_top": Color(0.16, 0.14, 0.32), "sky_hor": Color(0.95, 0.5, 0.36),
			 "amb": Color(0.5, 0.5, 0.65), "amb_e": 0.55, "fog": Color(0.2, 0.15, 0.24), "lit": 0.4, "exposure": 1.0},
	"night": {"sun": Color(0.55, 0.68, 1.0), "sun_e": 0.85, "sun_rot": Vector3(-50, 30, 0), "sky_top": Color(0.02, 0.03, 0.08), "sky_hor": Color(0.12, 0.1, 0.24),
			  "amb": Color(0.35, 0.42, 0.7), "amb_e": 0.6, "fog": Color(0.07, 0.08, 0.16), "lit": 0.62, "exposure": 1.25},
	"day": {"sun": Color(1.0, 0.96, 0.9), "sun_e": 1.6, "sun_rot": Vector3(-55, -30, 0), "sky_top": Color(0.25, 0.45, 0.8), "sky_hor": Color(0.72, 0.82, 0.92),
			"amb": Color(0.75, 0.8, 0.9), "amb_e": 0.6, "fog": Color(0.65, 0.74, 0.85), "lit": 0.08, "exposure": 0.95},
	"storm": {"sun": Color(0.6, 0.75, 0.85), "sun_e": 0.8, "sun_rot": Vector3(-60, 20, 0), "sky_top": Color(0.05, 0.07, 0.09), "sky_hor": Color(0.2, 0.26, 0.3),
			  "amb": Color(0.4, 0.5, 0.6), "amb_e": 0.6, "fog": Color(0.13, 0.17, 0.2), "lit": 0.5, "exposure": 1.2},
}

var map_index := 0
var time_name := "dusk"
var rng := RandomNumberGenerator.new()
var astar := AStar2D.new()
var portals: Array = []          # [{pos: Vector3 (spawn), node: int, dir: Vector2, gate: Node3D}]
var blocked: Array = []
var block_kind := {}             # Vector2i(block) -> "building"|"park"|"plaza"|"lot"
var building_rects: Array[Rect2] = []
var props: Array = []            # destructible props: {node, pos, alive}
var sun: DirectionalLight3D
var env: Environment
var world_env: WorldEnvironment
var spire: Node3D
var shield: MeshInstance3D
var _storm_t := 3.0
var _blink: Array = []
var quality := 1

func build(index: int, time: String, q: int) -> void:
	map_index = index
	time_name = time
	quality = q
	var M: Dictionary = MAPS[index]
	rng.seed = int(M["seed"])
	blocked = M["blocked"]
	_build_graph(M)
	_build_environment()
	_build_ground_and_roads()
	_build_blocks()
	_build_skyline()
	_build_barriers()
	_build_portals(M)
	_build_props()
	_build_route_markers()

# ------------------------------------------------------------------ graph / pathfinding

func node_id(i: int, j: int) -> int:
	return i * 5 + j

func node_pos(i: int, j: int) -> Vector2:
	return Vector2(LINES[i], LINES[j])

func _is_blocked(a: Array, b: Array) -> bool:
	for e in blocked:
		if (e[0] == a and e[1] == b) or (e[0] == b and e[1] == a):
			return true
	return false

func _build_graph(M: Dictionary) -> void:
	astar.clear()
	for i in 5:
		for j in 5:
			astar.add_point(node_id(i, j), node_pos(i, j))
	for i in 5:
		for j in 5:
			if i < 4 and not _is_blocked([i, j], [i + 1, j]):
				astar.connect_points(node_id(i, j), node_id(i + 1, j))
			if j < 4 and not _is_blocked([i, j], [i, j + 1]):
				astar.connect_points(node_id(i, j), node_id(i, j + 1))
	portals.clear()
	for p in M["portals"]:
		var n := node_pos(p[0], p[1])
		var d: Vector2 = p[2]
		var spawn := n + d * 12.0
		portals.append({"pos": Vector3(spawn.x, 0, spawn.y), "node": node_id(p[0], p[1]), "dir": d, "edge": Vector3(n.x, 0, n.y)})

## Road path from a portal to the Spire plaza (EnemyPathfinding).
func ground_path(portal_i: int) -> PackedVector3Array:
	var P: Dictionary = portals[portal_i % portals.size()]
	var ids := astar.get_id_path(P["node"], node_id(2, 2))
	var pts := PackedVector3Array()
	pts.append(P["pos"])
	for id in ids:
		var v := astar.get_point_position(id)
		pts.append(Vector3(v.x, 0, v.y))
	# stop at the plaza edge instead of the centre
	if pts.size() >= 2:
		var last := pts[pts.size() - 1]
		var prev := pts[pts.size() - 2]
		pts[pts.size() - 1] = last + (prev - last).normalized() * (PLAZA_R - 1.0)
	return pts

func air_path(portal_i: int, height: float) -> PackedVector3Array:
	var P: Dictionary = portals[portal_i % portals.size()]
	var s: Vector3 = P["pos"] + Vector3(0, height, 0)
	var dir := (Vector3.ZERO - s)
	dir.y = 0
	var e := -dir.normalized() * (PLAZA_R + 2.0) + Vector3(0, height, 0)
	return PackedVector3Array([s, s.lerp(e, 0.5) + Vector3(rng.randf_range(-6, 6), 0, rng.randf_range(-6, 6)), e])

# ------------------------------------------------------------------ placement rules

func on_road(p: Vector3) -> bool:
	for l in LINES:
		if abs(p.x - l) < ROAD_W * 0.5 + 0.6 and abs(p.z) < HALF:
			return true
		if abs(p.z - l) < ROAD_W * 0.5 + 0.6 and abs(p.x) < HALF:
			return true
	return false

func can_place(p: Vector3) -> String:
	if abs(p.x) > HALF - 3.0 or abs(p.z) > HALF - 3.0:
		return "Out of bounds"
	if Vector2(p.x, p.z).length() < PLAZA_R - 2.0:
		return "Too close to the Spire"
	if on_road(p):
		return "Can't stand on the road"
	for r in building_rects:
		if r.grow(0.6).has_point(Vector2(p.x, p.z)):
			return "Blocked by a building"
	return ""

# ------------------------------------------------------------------ environment & lighting

func _build_environment() -> void:
	var T: Dictionary = TIMES[time_name]
	env = Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = T["sky_top"]
	sm.sky_horizon_color = T["sky_hor"]
	sm.ground_horizon_color = T["sky_hor"].darkened(0.3)
	sm.ground_bottom_color = Color(0.05, 0.05, 0.07)
	sm.sun_angle_max = 20.0
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = T["amb"]
	env.ambient_light_energy = T["amb_e"]
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = T["exposure"]
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.05
	env.glow_hdr_threshold = 1.1
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.set_glow_level(0, 0.0); env.set_glow_level(1, 1.0); env.set_glow_level(2, 0.8); env.set_glow_level(3, 0.5); env.set_glow_level(4, 0.2)
	env.fog_enabled = true
	env.fog_light_color = T["fog"]
	env.fog_density = 0.0035
	env.fog_sky_affect = 0.4
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.06
	if quality >= 2:
		env.ssao_enabled = true
		env.ssao_radius = 1.5
		env.ssao_intensity = 1.6
	world_env = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	sun = DirectionalLight3D.new()
	sun.light_color = T["sun"]
	sun.light_energy = T["sun_e"]
	sun.rotation_degrees = T["sun_rot"]
	sun.shadow_enabled = quality >= 1
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if quality < 2 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 110.0
	sun.shadow_bias = 0.06
	sun.shadow_blur = 1.5
	add_child(sun)

func _process(delta: float) -> void:
	if time_name == "storm":
		_storm_t -= delta
		if _storm_t <= 0.0:
			_storm_t = rng.randf_range(4.0, 11.0)
			_flash_sky()
	var t := Time.get_ticks_msec() / 1000.0
	for b in _blink:
		b.visible = fmod(t + b.get_meta("ph"), 1.6) < 0.25

func _flash_sky() -> void:
	var base: float = TIMES["storm"]["sun_e"]
	var tw := create_tween()
	tw.tween_property(sun, "light_energy", 3.2, 0.05)
	tw.tween_property(sun, "light_energy", base, 0.12)
	tw.tween_property(sun, "light_energy", 2.4, 0.05)
	tw.tween_property(sun, "light_energy", base, 0.4)
	Audio.play("thunder", -8.0, randf_range(0.8, 1.1), 1.0)

# ------------------------------------------------------------------ ground & roads

func _build_ground_and_roads() -> void:
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(260, 260)
	ground.mesh = pm
	ground.material_override = Mats.std(Color(0.16, 0.165, 0.18), 0.95)
	ground.position.y = -0.02
	add_child(ground)
	# roads as one mesh: each line is a long strip, UV.x across, UV.y in metres along
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for l in LINES:
		_road_strip(st, Vector3(l, 0.01, -HALF - 2), Vector3(l, 0.01, HALF + 2), ROAD_W)
		_road_strip(st, Vector3(-HALF - 2, 0.012, l), Vector3(HALF + 2, 0.012, l), ROAD_W)
	for P in portals:
		var e: Vector3 = P["edge"]
		var d := Vector3(P["dir"].x, 0, P["dir"].y)
		_road_strip(st, e + d * HALF * 0.0 + Vector3(0, 0.014, 0), e + d * 30.0 + Vector3(0, 0.014, 0), ROAD_W)
	st.generate_normals()
	var road := MeshInstance3D.new()
	road.mesh = st.commit()
	road.material_override = Mats.shader("res://shaders/road.gdshader")
	road.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(road)
	# intersections: plain dark squares on top so lane markings don't cross
	var st2 := SurfaceTool.new()
	st2.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in LINES:
		for z in LINES:
			_quad(st2, Vector3(x, 0.02, z), ROAD_W * 0.5, Color(1, 1, 1))
	st2.generate_normals()
	var inter := MeshInstance3D.new()
	inter.mesh = st2.commit()
	inter.material_override = Mats.std(Color(0.12, 0.125, 0.14), 0.85)
	inter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(inter)
	# spire plaza disc with glowing rings
	var plaza := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = PLAZA_R; cm.bottom_radius = PLAZA_R + 0.3; cm.height = 0.3; cm.radial_segments = 48
	plaza.mesh = cm
	plaza.position.y = 0.12
	plaza.material_override = Mats.std(Color(0.22, 0.24, 0.28), 0.5, 0.3)
	add_child(plaza)
	for r in [PLAZA_R - 0.4, PLAZA_R - 2.2]:
		var ring := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = r - 0.12; tm.outer_radius = r; tm.rings = 48; tm.ring_segments = 4
		ring.mesh = tm
		ring.scale.y = 0.2
		ring.position.y = 0.28
		ring.material_override = Mats.unshaded(Color(0.35, 0.8, 1.6))
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ring)

func _road_strip(st: SurfaceTool, a: Vector3, b: Vector3, w: float) -> void:
	var d := (b - a)
	var L := d.length()
	var side := Vector3(-d.z, 0, d.x).normalized() * w * 0.5
	var v := [a - side, a + side, b + side, b - side]
	var uv := [Vector2(0, 0), Vector2(1, 0), Vector2(1, L), Vector2(0, L)]
	for k in [0, 1, 2, 0, 2, 3]:
		st.set_uv(uv[k])
		st.add_vertex(v[k])

func _quad(st: SurfaceTool, c: Vector3, h: float, col: Color) -> void:
	var v := [c + Vector3(-h, 0, -h), c + Vector3(h, 0, -h), c + Vector3(h, 0, h), c + Vector3(-h, 0, h)]
	for k in [0, 1, 2, 0, 2, 3]:
		st.set_color(col)
		st.set_uv(Vector2(v[k].x, v[k].z))
		st.add_vertex(v[k])

# ------------------------------------------------------------------ blocks: buildings, parks, plazas

func _build_blocks() -> void:
	var bst := SurfaceTool.new()
	bst.begin(Mesh.PRIMITIVE_TRIANGLES)
	var curb := SurfaceTool.new()
	curb.begin(Mesh.PRIMITIVE_TRIANGLES)
	var green := SurfaceTool.new()
	green.begin(Mesh.PRIMITIVE_TRIANGLES)
	var trees := SurfaceTool.new()
	trees.begin(Mesh.PRIMITIVE_TRIANGLES)
	var trim := SurfaceTool.new()
	trim.begin(Mesh.PRIMITIVE_TRIANGLES)
	var centres := [-24.0, -8.0, 8.0, 24.0]
	var edge_c := [-37.0, 37.0]
	building_rects.clear()
	for cx in centres + edge_c:
		for cz in centres + edge_c:
			var edge: bool = (cx in edge_c) or (cz in edge_c)
			var hw := 5.0 if not (cx in edge_c) else 2.2
			var hd := 5.0 if not (cz in edge_c) else 2.2
			if edge and (cx in edge_c) and (cz in edge_c):
				hw = 2.2; hd = 2.2
			var kind := "building"
			if abs(cx) == 8.0 and abs(cz) == 8.0:
				kind = "plaza"
			elif not edge:
				var r := rng.randf()
				kind = "building" if r < 0.42 else ("park" if r < 0.72 else "lot")
			else:
				kind = "edge"
			block_kind[Vector2(cx, cz)] = kind
			# raised sidewalk slab
			_box(curb, Vector3(cx, 0.09, cz), Vector3(hw, 0.09, hd), Color(1, 1, 1), false)
			match kind:
				"building":
					var w := hw - rng.randf_range(0.6, 1.4)
					var d := hd - rng.randf_range(0.6, 1.4)
					var h := rng.randf_range(7.0, 16.0)
					_tower(bst, trim, Vector3(cx, 0.18, cz), w, d, h)
					building_rects.append(Rect2(cx - w, cz - d, w * 2, d * 2))
				"edge":
					if _near_portal(cx, cz):
						continue
					var h2 := rng.randf_range(10.0, 26.0)
					_tower(bst, trim, Vector3(cx, 0.18, cz), hw - 0.3, hd - 0.3, h2)
					building_rects.append(Rect2(cx - hw, cz - hd, hw * 2, hd * 2))
				"park":
					_box(green, Vector3(cx, 0.2, cz), Vector3(hw - 0.6, 0.03, hd - 0.6), Color(1, 1, 1), false)
					for k in 4:
						var tp := Vector3(cx + rng.randf_range(-3.5, 3.5), 0.2, cz + rng.randf_range(-3.5, 3.5))
						_tree(trees, tp, rng.randf_range(0.8, 1.2))
				"plaza", "lot":
					_box(trim, Vector3(cx, 0.19, cz), Vector3(hw - 0.4, 0.012, 0.06), Color(0, 0, 0), false)
					_box(trim, Vector3(cx, 0.19, cz), Vector3(0.06, 0.012, hd - 0.4), Color(0, 0, 0), false)
	_commit(bst, _building_mat(), true)
	_commit(curb, Mats.std(Color(0.3, 0.31, 0.34), 0.85), false)
	_commit(green, Mats.std(Color(0.12, 0.26, 0.14), 0.95), false)
	_commit(trees, Mats.std(Color(0.16, 0.36, 0.2), 0.9), true, true)
	_commit(trim, Mats.unshaded(Color(0.35, 0.85, 1.5)), false)
	_build_skybridge()

func _near_portal(cx: float, cz: float) -> bool:
	for P in portals:
		var e: Vector3 = P["edge"]
		if Vector2(cx - e.x, cz - e.z).length() < 9.0:
			return true
	return false

func _building_mat() -> ShaderMaterial:
	var T: Dictionary = TIMES[time_name]
	return Mats.shader("res://shaders/building.gdshader", {"lit_amount": T["lit"], "seed": float(map_index) * 3.1,
		"wall": Color(0.17, 0.19, 0.24) if time_name != "day" else Color(0.42, 0.45, 0.5),
		"window_lit": Color(0.55, 0.8, 1.0) if time_name != "dusk" else Color(1.0, 0.75, 0.45)})

## A stepped tower: base, optional setback tiers, rooftop kit. Roof/trim faces get vertex colour r=1 (no windows).
func _tower(st: SurfaceTool, trim: SurfaceTool, base: Vector3, w: float, d: float, h: float) -> void:
	var tiers := 1 + (1 if h > 11.0 else 0) + (1 if h > 20.0 else 0)
	var y := base.y
	var cw := w
	var cd := d
	for t in tiers:
		var th := h / tiers * (1.15 if t == 0 else 0.9)
		_walls(st, Vector3(base.x, y, base.z), cw, cd, th)
		y += th
		# glowing trim band at each setback
		# setback roof surface, then a thin neon outline on its edge
		_box(st, Vector3(base.x, y + 0.02, base.z), Vector3(cw, 0.04, cd), Color(1, 0, 0), true)
		_box(trim, Vector3(base.x, y + 0.08, base.z - cd), Vector3(cw + 0.06, 0.05, 0.06), Color(0, 0, 0), true)
		_box(trim, Vector3(base.x, y + 0.08, base.z + cd), Vector3(cw + 0.06, 0.05, 0.06), Color(0, 0, 0), true)
		_box(trim, Vector3(base.x - cw, y + 0.08, base.z), Vector3(0.06, 0.05, cd + 0.06), Color(0, 0, 0), true)
		_box(trim, Vector3(base.x + cw, y + 0.08, base.z), Vector3(0.06, 0.05, cd + 0.06), Color(0, 0, 0), true)
		cw *= 0.78
		cd *= 0.78
	_box(st, Vector3(base.x, y + 0.15, base.z), Vector3(cw / 0.78 * 0.98, 0.15, cd / 0.78 * 0.98), Color(1, 0, 0), true)
	# rooftop kit: AC units, antenna with blinking light
	for k in 2:
		_box(st, Vector3(base.x + rng.randf_range(-cw, cw) * 0.5, y + 0.6, base.z + rng.randf_range(-cd, cd) * 0.5), Vector3(0.6, 0.4, 0.5), Color(1, 0, 0), true)
	if h > 12.0:
		_box(st, Vector3(base.x, y + 2.3, base.z), Vector3(0.08, 2.0, 0.08), Color(1, 0, 0), true)
		var bl := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 0.22; sm.height = 0.44; sm.radial_segments = 8; sm.rings = 4
		bl.mesh = sm
		bl.material_override = Mats.unshaded(Color(3.0, 0.3, 0.25))
		bl.position = Vector3(base.x, y + 4.4, base.z)
		bl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bl.set_meta("ph", rng.randf() * 1.6)
		add_child(bl)
		_blink.append(bl)

func _walls(st: SurfaceTool, b: Vector3, w: float, d: float, h: float) -> void:
	var c := [Vector3(-w, 0, -d), Vector3(w, 0, -d), Vector3(w, 0, d), Vector3(-w, 0, d)]
	for i in 4:
		var p0: Vector3 = b + c[i]
		var p1: Vector3 = b + c[(i + 1) % 4]
		var L := p0.distance_to(p1)
		var v := [p0, p1, p1 + Vector3(0, h, 0), p0 + Vector3(0, h, 0)]
		var uv := [Vector2(0, b.y), Vector2(L, b.y), Vector2(L, b.y + h), Vector2(0, b.y + h)]
		var off := Vector2(rng.randf() * 7.0, 0)
		for k in [0, 2, 1, 0, 3, 2]:
			st.set_color(Color(0, 0, 0))
			st.set_uv(uv[k] + off)
			st.add_vertex(v[k])

func _box(st: SurfaceTool, c: Vector3, h: Vector3, col: Color, top_and_sides := true) -> void:
	var x := h.x; var y := h.y; var z := h.z
	var faces := [
		[Vector3(-x, y, -z), Vector3(x, y, -z), Vector3(x, y, z), Vector3(-x, y, z)],
		[Vector3(-x, -y, z), Vector3(x, -y, z), Vector3(x, y, z), Vector3(-x, y, z)],
		[Vector3(x, -y, -z), Vector3(-x, -y, -z), Vector3(-x, y, -z), Vector3(x, y, -z)],
		[Vector3(x, -y, z), Vector3(x, -y, -z), Vector3(x, y, -z), Vector3(x, y, z)],
		[Vector3(-x, -y, -z), Vector3(-x, -y, z), Vector3(-x, y, z), Vector3(-x, y, -z)],
	]
	for f in faces:
		for k in [0, 2, 1, 0, 3, 2]:
			st.set_color(col)
			st.set_uv(Vector2(f[k].x + f[k].z, f[k].y + c.y))
			st.add_vertex(c + f[k])

func _tree(st: SurfaceTool, p: Vector3, s: float) -> void:
	# trunk + three stacked crowns (low poly but reads well from above)
	_box(st, p + Vector3(0, 0.9 * s, 0), Vector3(0.15, 0.9, 0.15) * s, Color(0.3, 0.2, 0.12))
	var levels := [[1.6, 1.4], [2.5, 1.1], [3.3, 0.7]]
	for l in levels:
		var c := p + Vector3(0, l[0] * s, 0)
		var r: float = l[1] * s
		var seg := 7
		for i in seg:
			var a0 := TAU * i / seg
			var a1 := TAU * (i + 1) / seg
			var v0 := c + Vector3(cos(a0) * r, 0, sin(a0) * r)
			var v1 := c + Vector3(cos(a1) * r, 0, sin(a1) * r)
			var top := c + Vector3(0, r * 1.3, 0)
			for v in [v0, top, v1]:
				st.set_color(Color(1, 1, 1))
				st.add_vertex(v)
			for v in [v0, v1, c - Vector3(0, 0.2, 0)]:
				st.add_vertex(v)

func _commit(st: SurfaceTool, mat: Material, shadows: bool, gen_normals := true) -> MeshInstance3D:
	if gen_normals:
		st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi

func _build_skybridge() -> void:
	# a glass skybridge across a road between two building blocks
	var pairs := []
	for k in block_kind.keys():
		if block_kind[k] == "building":
			var other: Vector2 = k + Vector2(SPACING, 0)
			if block_kind.get(other, "") == "building":
				pairs.append([k, other])
	if pairs.is_empty():
		return
	var pr: Array = pairs[rng.randi() % pairs.size()]
	var a: Vector2 = pr[0]
	var mid = (a + pr[1]) * 0.5
	var b := MeshInstance3D.new()
	var bm := BoxMesh.new(); bm.size = Vector3(SPACING - 6.0, 1.6, 2.4)
	b.mesh = bm
	b.position = Vector3(mid.x, 6.5, mid.y)
	b.material_override = Mats.std(Color(0.25, 0.45, 0.6), 0.1, 0.6, Color(0.3, 0.7, 1.0), 0.6)
	add_child(b)
	for s in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		var rm := BoxMesh.new(); rm.size = Vector3(SPACING - 5.6, 0.15, 0.15)
		rail.mesh = rm
		rail.position = Vector3(mid.x, 5.7, mid.y + s * 1.25)
		rail.material_override = Mats.unshaded(Color(0.4, 0.9, 1.8))
		add_child(rail)

func _build_skyline() -> void:
	# tall background towers outside the battlefield frame the scene
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var trim := SurfaceTool.new()
	trim.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 34:
		var a := TAU * i / 34.0 + rng.randf_range(-0.05, 0.05)
		var r := rng.randf_range(54.0, 70.0)
		var p := Vector3(cos(a) * r, 0, sin(a) * r)
		if p.z > 40.0 and abs(p.x) < 40.0:
			continue  # keep the camera side open
		_tower(st, trim, p, rng.randf_range(3.0, 5.5), rng.randf_range(3.0, 5.5), rng.randf_range(22.0, 48.0))
	_commit(st, _building_mat(), false)
	_commit(trim, Mats.unshaded(Color(0.35, 0.85, 1.5)), false)

# ------------------------------------------------------------------ energy barriers on closed roads

func _build_barriers() -> void:
	var bar_scene: PackedScene = load("res://assets/props/barrier.glb")
	for e in blocked:
		var a := node_pos(e[0][0], e[0][1])
		var b := node_pos(e[1][0], e[1][1])
		var mid := (a + b) * 0.5
		var along := (b - a).normalized()
		var across := Vector2(-along.y, along.x)
		var root := Node3D.new()
		root.position = Vector3(mid.x, 0, mid.y)
		root.rotation.y = atan2(across.x, across.y)
		add_child(root)
		# shimmering energy wall
		var wall := MeshInstance3D.new()
		var qm := QuadMesh.new(); qm.size = Vector2(ROAD_W + 0.6, 2.6)
		wall.mesh = qm
		wall.position.y = 1.3
		wall.rotation.y = PI * 0.5
		wall.material_override = Mats.shader("res://shaders/shield.gdshader", {"color": Color(0.3, 0.75, 1.0), "strength": 1.2})
		root.add_child(wall)
		for s in [-1.0, 1.0]:
			var post := MeshInstance3D.new()
			var cm := CylinderMesh.new(); cm.top_radius = 0.18; cm.bottom_radius = 0.25; cm.height = 3.0; cm.radial_segments = 8
			post.mesh = cm
			post.position = Vector3(0, 1.5, s * (ROAD_W * 0.5 + 0.3))
			post.material_override = Mats.std(Color(0.2, 0.22, 0.26), 0.4, 0.7, Color(0.3, 0.8, 1.0), 0.4)
			root.add_child(post)
		for s in [-1.0, 1.0]:
			var bar: Node3D = bar_scene.instantiate()
			Mats.reskin(bar, Color(0.3, 0.3, 0.3))
			bar.position = Vector3(s * 1.2, 0, s * 1.4)
			bar.rotation.y = PI * 0.5 + s * 0.15
			root.add_child(bar)

# ------------------------------------------------------------------ portals

func _build_portals(M: Dictionary) -> void:
	var frame_scene: PackedScene = load("res://assets/props/portal.glb")
	for P in portals:
		var g := Node3D.new()
		g.position = P["pos"]
		var d: Vector2 = P["dir"]
		g.rotation.y = atan2(d.x, d.y)
		add_child(g)
		var fr: Node3D = frame_scene.instantiate()
		Mats.reskin(fr, Color(0.4, 0.4, 0.5), Color(1, 1, 1))
		fr.scale = Vector3.ONE * 0.9
		g.add_child(fr)
		var vort := MeshInstance3D.new()
		var qm := QuadMesh.new(); qm.size = Vector2(7.6, 7.6)
		vort.mesh = qm
		vort.position = Vector3(0, 4.15, 0)
		var pm := Mats.shader("res://shaders/portal.gdshader")
		vort.material_override = pm
		g.add_child(vort)
		var light := OmniLight3D.new()
		light.position = Vector3(0, 3.5, -2.0)
		light.omni_range = 14.0
		light.light_energy = 2.0
		light.shadow_enabled = false
		g.add_child(light)
		P["gate"] = g
		P["mat"] = pm
		P["light"] = light

func set_portal_faction(i: int, fcol: Color) -> void:
	var P: Dictionary = portals[i % portals.size()]
	(P["mat"] as ShaderMaterial).set_shader_parameter("color", fcol)
	(P["mat"] as ShaderMaterial).set_shader_parameter("color2", fcol.lightened(0.5))
	(P["light"] as OmniLight3D).light_color = fcol

# ------------------------------------------------------------------ props (destructible)

func _build_props() -> void:
	var car_s: PackedScene = load("res://assets/props/car.glb")
	var lamp_s: PackedScene = load("res://assets/props/lamp.glb")
	var cols := [Color(0.55, 0.12, 0.1), Color(0.15, 0.25, 0.5), Color(0.75, 0.7, 0.6), Color(0.1, 0.1, 0.12)]
	# wrecked cars along roads (on the kerb side)
	for i in 14:
		var horiz := rng.randf() < 0.5
		var l: float = LINES[rng.randi() % 5]
		var t := rng.randf_range(-34.0, 34.0)
		if abs(t) < 12.0 and abs(l) < 1.0:
			continue
		var side := 1.6 if rng.randf() < 0.5 else -1.6
		var p := Vector3(t, 0, l + side) if horiz else Vector3(l + side, 0, t)
		if Vector2(p.x, p.z).length() < PLAZA_R + 2.0:
			continue
		var car: Node3D = car_s.instantiate()
		Mats.reskin(car, Color(0.3, 0.3, 0.3))
		car.position = p
		car.rotation.y = (0.0 if horiz else PI * 0.5) + rng.randf_range(-0.5, 0.5) + (PI if rng.randf() < 0.5 else 0.0)
		car.scale = Vector3.ONE * 0.85
		add_child(car)
		props.append({"node": car, "pos": p, "alive": true})
	# street lamps at intersections' corners
	for x in LINES:
		for z in LINES:
			if rng.randf() < 0.45:
				continue
			var lp: Node3D = lamp_s.instantiate()
			Mats.reskin(lp, Color(0.2, 0.2, 0.2), Color(1, 1, 1), false)
			lp.position = Vector3(x + 3.6, 0.18, z + 3.6)
			lp.rotation.y = PI * 0.25 + PI
			add_child(lp)
	# the Spire
	spire = preload("res://scripts/entities/spire.gd").new()
	spire.name = "Spire"
	add_child(spire)
	# shield dome over the city
	shield = MeshInstance3D.new()
	var sm := SphereMesh.new(); sm.radius = 62.0; sm.height = 62.0; sm.is_hemisphere = true; sm.radial_segments = 48; sm.rings = 16
	shield.mesh = sm
	shield.material_override = Mats.shader("res://shaders/shield.gdshader", {"color": Color(0.25, 0.65, 1.0), "strength": 0.12})
	shield.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shield)

## Area damage knocks nearby decorative props about (destructible decoration).
func blast_props(pos: Vector3, radius: float) -> void:
	for p in props:
		if not p["alive"]:
			continue
		var n: Node3D = p["node"]
		if n.global_position.distance_to(pos) < radius + 1.5:
			p["alive"] = false
			var away := (n.global_position - pos)
			away.y = 0
			away = away.normalized() * 2.5
			var tw := create_tween().set_parallel(true)
			tw.tween_property(n, "position", n.position + away + Vector3(0, 0.0, 0), 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(n, "rotation", n.rotation + Vector3(randf_range(-0.6, 0.6), randf_range(-1.5, 1.5), PI * (1 if randf() < 0.5 else -1)), 0.45)
			n.set_meta("burning", true)

# ------------------------------------------------------------------ route markers (ground markings)

var route_root: Node3D

func _build_route_markers() -> void:
	route_root = Node3D.new()
	add_child(route_root)
	for i in portals.size():
		var pts := ground_path(i)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in pts.size() - 1:
			var a: Vector3 = pts[k]; var b: Vector3 = pts[k + 1]
			var L := a.distance_to(b)
			var dir := (b - a).normalized()
			var n := int(L / 3.0)
			for s in n:
				var c := a + dir * (s * 3.0 + 1.5) + Vector3(0, 0.05, 0)
				_chevron(st, c, dir)
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = Mats.unshaded(Color(1.0, 0.35, 0.25, 0.55), true)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		route_root.add_child(mi)

func _chevron(st: SurfaceTool, c: Vector3, dir: Vector3) -> void:
	var side := Vector3(-dir.z, 0, dir.x)
	var tip := c + dir * 0.6
	var l1 := c - dir * 0.3 + side * 0.8
	var r1 := c - dir * 0.3 - side * 0.8
	var l2 := l1 + dir * 0.35
	var r2 := r1 + dir * 0.35
	var tip2 := tip + dir * 0.35
	for v in [l1, tip, l2, l2, tip, tip2, tip, r1, tip2, tip2, r1, r2]:
		st.add_vertex(v)

func set_route_color(col: Color) -> void:
	for mi in route_root.get_children():
		(mi as MeshInstance3D).material_override = Mats.unshaded(Color(col.r, col.g, col.b, 0.5), true)
