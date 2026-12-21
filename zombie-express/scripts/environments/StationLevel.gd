class_name StationLevel
extends Node3D

const MatLib = preload("res://scripts/core/MaterialLib.gd")
const CrateScript = preload("res://scripts/interactables/SupplyCrate.gd")

var crates: Array = []


func _ready() -> void:
	_build_ground_and_tracks()
	_build_abandoned_station()
	_build_cover_and_nature()
	spawn_crates_for_station(0)


func spawn_crates_for_station(dest_idx: int) -> void:
	for c in crates:
		if is_instance_valid(c):
			c.queue_free()
	crates.clear()

	var crate_defs := [
		[Vector3(-8.5, 0.0, -3.5), {"fuel": 1, "scrap": 12, "ammo": 30}, true],
		[Vector3(6.5, 0.0, -2.5), {"scrap": 15, "wood": 6, "medicine": 1}, false],
		[Vector3(12.0, 0.0, 3.2), {"fuel": 1, "parts": 2, "ammo": 35}, true],
		[Vector3(-10.5, 0.0, 3.2), {"food": 3, "scrap": 14, "parts": 1}, false],
	]
	for i in mini(crate_defs.size(), 3 + mini(dest_idx, 1)):
		var cd: Array = crate_defs[i]
		var cr := CrateScript.new()
		cr.setup(cd[0], cd[1], cd[2])
		add_child(cr)
		crates.append(cr)


func _build_ground_and_tracks() -> void:
	var earth_mat := MatLib.get_pbr_tex("asphalt", 0.18, 0.94, 0.02, Color(0.46, 0.44, 0.38))
	var ballast_mat := MatLib.get_pbr_tex("concrete", 0.42, 0.95, 0.02, Color(0.48, 0.44, 0.40))
	var asphalt_mat := MatLib.get_pbr_tex("asphalt", 0.24, 0.80, 0.04, Color(0.68, 0.70, 0.74))
	var concrete := MatLib.get_pbr_tex("concrete", 0.28, 0.86, 0.02, Color(0.80, 0.80, 0.78))
	var rail_m := MatLib.get_pbr_tex("rust", 0.5, 0.32, 0.85, Color(0.84, 0.86, 0.90))
	var wood_m := MatLib.get_pbr_tex("wood", 0.45, 0.88, 0.02, Color(0.68, 0.60, 0.52))

	# Base Continuous Blended Concrete/Asphalt/Dirt Terrain (zero grid lines!)
	var ground_blend := MatLib.make_ground_blend_mat()
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	add_child(sb)
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(72.0, 1.0, 58.0)
	col.shape = bs
	col.position = Vector3(0, -0.5, 0)
	sb.add_child(col)

	var g_mesh := MeshInstance3D.new()
	var gm := BoxMesh.new()
	gm.size = Vector3(72.0, 1.0, 58.0)
	g_mesh.mesh = gm
	g_mesh.material_override = ground_blend
	g_mesh.position = Vector3(0, -0.5, 0)
	add_child(g_mesh)

	# Double Parallel Railway Tracks (z = -10.5 and z = -17.5)
	for tz in [-10.5, -17.5]:
		_add_box(Vector3(72.0, 0.12, 4.6), Vector3(0, 0.06, tz), ballast_mat)
		_add_box(Vector3(72.0, 0.14, 0.14), Vector3(0, 0.16, tz - 1.1), rail_m)
		_add_box(Vector3(72.0, 0.14, 0.14), Vector3(0, 0.16, tz + 1.1), rail_m)
		for sx in range(-34, 35, 2):
			_add_box(Vector3(0.30, 0.10, 2.9), Vector3(float(sx), 0.11, tz), wood_m)

	var hazard := MatLib.make_pbr(Color(0.84, 0.62, 0.16), 0.55, 0.1)
	_add_box(Vector3(36.0, 0.03, 0.24), Vector3(0, 0.015, -7.25), hazard)
	_add_box(Vector3(72.0, 0.025, 5.2), Vector3(0, 0.012, 5.2), asphalt_mat)


func _build_abandoned_station() -> void:
	var concrete := MatLib.get_pbr_tex("concrete", 0.30, 0.88, 0.02, Color(0.76, 0.76, 0.74))
	var roof_iron := MatLib.get_pbr_tex("corrugated_iron", 0.38, 0.62, 0.45, Color(0.66, 0.54, 0.50))
	var steel := MatLib.get_pbr_tex("rust", 0.5, 0.50, 0.72, Color(0.50, 0.53, 0.56))
	var wood_m := MatLib.get_pbr_tex("wood", 0.45, 0.88, 0.02, Color(0.62, 0.54, 0.46))
	var dark_glass := MatLib.make_pbr(Color(0.07, 0.09, 0.11), 0.18, 0.5)

	# Back Platform + Broken Corrugated Canopy with exposed rafters & missing roof gaps!
	_add_solid_box(Vector3(26.0, 0.4, 3.2), Vector3(-2.0, 0.2, -14.2), concrete)
	for px in [-12.0, -7.5, -3.0, 1.5, 6.0]:
		_add_solid_box(Vector3(0.20, 3.2, 0.20), Vector3(px, 1.9, -13.0), steel)
		_add_box(Vector3(0.16, 0.16, 3.6), Vector3(px, 3.45, -14.2), steel)
	for rx in [-10.5, -7.5, -4.5, 0.5, 3.5, 5.8]:
		var rp := _add_box(Vector3(2.6, 0.08, 3.6), Vector3(rx, 3.56, -14.2), roof_iron)
		rp.rotation_degrees.z = randf_range(-2.5, 2.5)

	# Abandoned Rusted Boxcars on rear track
	_add_solid_box(Vector3(7.5, 2.8, 2.8), Vector3(-18.0, 1.65, -17.5), roof_iron)
	_add_solid_box(Vector3(8.5, 3.0, 2.8), Vector3(14.5, 1.75, -17.5), roof_iron)

	# Real PolyFork Brick Depot Warehouse & Railway Water Tower in background
	_place_gltf("res://assets/polyfork/brick-depot-warehouse-3dd642.glb", Vector3(-4.0, 0.0, -21.5), 0.0, 0.88)
	_place_gltf("res://assets/polyfork/water-tower-7eb7ec.glb", Vector3(13.5, 0.0, -21.0), 15.0, 0.48)
	_place_gltf("res://assets/polyfork/depot-fuel-tank-55a00e.glb", Vector3(-16.5, 0.0, -20.5), 90.0, 0.65)
	_place_gltf("res://assets/polyfork/track-maintenance-trolley-50cb76.glb", Vector3(4.5, 0.16, -17.5), 90.0, 0.85)

	# Ticket Booth + Utility Electrical Box + Tool Chest
	_add_solid_box(Vector3(2.2, 2.6, 2.2), Vector3(13.5, 1.3, -4.0), concrete)
	_add_box(Vector3(2.5, 0.16, 2.5), Vector3(13.5, 2.68, -4.0), roof_iron)
	_add_box(Vector3(1.0, 0.75, 0.12), Vector3(13.5, 1.65, -2.86), dark_glass)
	_place_gltf("res://assets/polyhaven/utility_box_01/utility_box_01_1k.gltf", Vector3(12.1, 0.0, -3.5), -90.0, 1.1)
	_place_gltf("res://assets/polyhaven/metal_tool_chest/metal_tool_chest_1k.gltf", Vector3(11.4, 0.0, -5.0), 15.0, 1.2)

	# Railway Telegraph / Power Poles along tracks
	for tx in [-13.0, 0.0, 13.0]:
		_add_box(Vector3(0.18, 6.2, 0.18), Vector3(tx, 3.1, -13.6), wood_m)
		_add_box(Vector3(0.12, 0.12, 1.6), Vector3(tx, 5.8, -13.6), wood_m)

	# Real Poly Haven Street Lamps
	for lx in [-10.0, 1.5, 10.5]:
		_place_gltf("res://assets/polyhaven/street_lamp_01/street_lamp_01_1k.gltf", Vector3(lx, 0.0, -7.2), 0.0, 1.1)
		var sl := OmniLight3D.new()
		sl.position = Vector3(lx, 3.8, -6.8)
		sl.light_color = Color(1.0, 0.80, 0.48)
		sl.light_energy = 2.2
		sl.omni_range = 8.5
		add_child(sl)

	# Foreground Portable Tripod Searchlight
	_place_gltf("res://assets/polyhaven/portable_searchlight/portable_searchlight_1k.gltf", Vector3(-6.2, 0.0, 2.2), 35.0, 4.5)
	var pspot := SpotLight3D.new()
	pspot.position = Vector3(-6.2, 0.9, 2.2)
	pspot.rotation_degrees = Vector3(-12.0, -130.0, 0.0)
	pspot.light_color = Color(1.0, 0.94, 0.80)
	pspot.light_energy = 7.5
	pspot.spot_range = 20.0
	pspot.spot_angle = 38.0
	add_child(pspot)

	# Flaming Burn Barrels
	for bpos in [Vector3(-1.5, 0.0, 1.4), Vector3(8.5, 0.0, -5.8)]:
		_add_burn_barrel(bpos)

	# Visible Chain-Link Perimeter Fence framing foreground (z = +4.6) & back edge (z = -15.8)
	for fx in [-12.0, -9.0, -6.0, 3.0, 6.0, 9.0, 12.0]:
		_place_gltf("res://assets/polyhaven/modular_chainlink_fence/modular_chainlink_fence_1k.gltf", Vector3(fx, 0.0, 4.6), 0.0, 0.72)
	for fx in range(-14, 15, 3):
		_place_gltf("res://assets/polyhaven/modular_chainlink_fence/modular_chainlink_fence_1k.gltf", Vector3(float(fx), 0.0, -15.8), 0.0, 0.72)

	# Scattered Wooden Planks & Rubble along slab seams
	for pl in [Vector3(-4.0, 0.06, -2.5), Vector3(2.2, 0.06, 0.8), Vector3(-7.5, 0.06, 1.2)]:
		var pm := _add_box(Vector3(1.5, 0.05, 0.22), pl, wood_m)
		pm.rotation_degrees.y = randf_range(-40.0, 40.0)


func _add_burn_barrel(pos: Vector3) -> void:
	_place_gltf("res://assets/polyhaven/Barrel_01/Barrel_01_1k.gltf", pos, randf_range(0.0, 360.0), 1.15)
	var flame := OmniLight3D.new()
	flame.position = pos + Vector3(0, 1.25, 0)
	flame.light_color = Color(1.0, 0.52, 0.16)
	flame.light_energy = 4.6
	flame.omni_range = 9.5
	add_child(flame)

	var fp := GPUParticles3D.new()
	fp.position = pos + Vector3(0, 1.0, 0)
	fp.amount = 18
	fp.lifetime = 0.75
	var pm := ParticleProcessMaterial.new()
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 20.0
	pm.initial_velocity_min = 1.2
	pm.initial_velocity_max = 2.4
	pm.scale_min = 0.12
	pm.scale_max = 0.28
	fp.process_material = pm
	var sm := SphereMesh.new()
	sm.radius = 0.14
	sm.height = 0.28
	sm.material = MatLib.make_pbr(Color(1.0, 0.55, 0.12), 0.2, 0.0, true, 3.4)
	fp.draw_pass_1 = sm
	add_child(fp)


func _build_cover_and_nature() -> void:
	# Concrete Road Barriers & PolyFork Sandbag Walls
	for bx in [-5.5, 4.5]:
		_place_gltf("res://assets/polyhaven/concrete_road_barrier_02/concrete_road_barrier_02_1k.gltf", Vector3(bx, 0.0, 3.0), 0.0, 1.35)
		var sb := StaticBody3D.new()
		sb.collision_layer = 1
		sb.position = Vector3(bx, 0.7, 3.0)
		add_child(sb)
		var col := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(2.2, 1.4, 0.65)
		col.shape = bs
		sb.add_child(col)
	_place_gltf("res://assets/polyfork/sandbag-wall-section-7075ee.glb", Vector3(-1.5, 0.0, 2.8), 10.0, 0.85)
	_place_gltf("res://assets/polyfork/sandbag-wall-section-7075ee.glb", Vector3(8.5, 0.0, 2.4), -18.0, 0.85)

	# Abandoned Police Patrol Car & Station Baggage Cart (PolyFork)
	_place_gltf("res://assets/polyfork/police-patrol-car-1ad7b3.glb", Vector3(-11.5, 0.0, 0.2), 38.0, 0.92)
	_place_gltf("res://assets/polyfork/baggage-cart-b1bb82.glb", Vector3(9.8, 0.0, -4.4), -25.0, 0.70)

	# Foreground & Yard Crate/Barrel Clusters (including tipped-over barrels!)
	_place_gltf("res://assets/polyhaven/wooden_crate_01/wooden_crate_01_1k.gltf", Vector3(-9.2, 0.0, 1.8), 18.0, 1.6)
	_place_gltf("res://assets/polyhaven/wooden_crate_01/wooden_crate_01_1k.gltf", Vector3(-8.4, 0.0, 2.3), -12.0, 1.4)
	_place_gltf("res://assets/polyhaven/wooden_crate_01/wooden_crate_01_1k.gltf", Vector3(1.5, 0.0, 3.6), 8.0, 1.5)
	_place_gltf("res://assets/polyhaven/Barrel_01/Barrel_01_1k.gltf", Vector3(9.5, 0.0, -5.2), 45.0, 1.1)
	var tipped := _place_gltf("res://assets/polyhaven/Barrel_01/Barrel_01_1k.gltf", Vector3(2.8, 0.30, 2.9), 30.0, 1.1)
	if tipped != null:
		tipped.rotation_degrees.z = 90.0

	# Shipping Containers
	var containers := [
		[Vector3(-14.5, 0.0, 1.5), 10.0, 1.2],
		[Vector3(14.5, 0.0, 2.5), -15.0, 1.2],
	]
	var cont_sc: PackedScene = load("res://assets/props/shipping_container.glb")
	for cdef in containers:
		if cont_sc != null:
			var inst := cont_sc.instantiate()
			inst.position = cdef[0]
			inst.rotation_degrees.y = cdef[1]
			inst.scale = Vector3.ONE * float(cdef[2])
			add_child(inst)
			var sb := StaticBody3D.new()
			sb.collision_layer = 1
			sb.position = cdef[0] + Vector3(0, 1.2, 0)
			sb.rotation_degrees.y = cdef[1]
			add_child(sb)
			var col := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(5.2, 2.4, 2.4)
			col.shape = bs
			sb.add_child(col)

	# Dense Grass & Weed Tufts along concrete seams, fence line & rail embankments
	for gx in [-14.0, -11.5, -9.0, -6.5, -3.8, -1.0, 2.0, 5.0, 8.2, 11.5, 14.0]:
		_place_gltf("res://assets/polyhaven/grass_medium_01/grass_medium_01_1k.gltf", Vector3(gx, 0.0, -7.8), randf_range(0, 360), 2.3)
		_place_gltf("res://assets/polyhaven/grass_medium_01/grass_medium_01_1k.gltf", Vector3(gx + 0.5, 0.0, 4.3), randf_range(0, 360), 2.5)
		_place_gltf("res://assets/polyhaven/grass_medium_01/grass_medium_01_1k.gltf", Vector3(gx - 0.3, 0.0, -13.2), randf_range(0, 360), 2.4)

	# Mossy Rocks & User-Provided Rigged Dead Oak Trees (with Calm_Wind animation!)
	_place_gltf("res://assets/polyhaven/rock_moss_set_01/rock_moss_set_01_1k.gltf", Vector3(-11.5, 0.0, 5.8), 25.0, 1.4)
	_place_gltf("res://assets/polyhaven/rock_moss_set_01/rock_moss_set_01_1k.gltf", Vector3(11.5, 0.0, 5.6), -40.0, 1.3)
	for oak in [
		[Vector3(-13.5, 0.0, 5.4), 15.0, 0.62],
		[Vector3(14.5, 0.0, 5.8), -35.0, 0.68],
		[Vector3(8.5, 0.0, -15.4), 70.0, 0.72],
		[Vector3(-16.5, 0.0, -14.0), -60.0, 0.65],
	]:
		var tree := _place_gltf("res://assets/environments/dead_oak.glb", oak[0], oak[1], oak[2])
		if tree != null:
			var ap := _find_anim_player(tree)
			if ap != null and ap.has_animation("Calm_Wind"):
				ap.get_animation("Calm_Wind").loop_mode = Animation.LOOP_LINEAR
				ap.play("Calm_Wind")

	# Visible Trees & Bushes with rich PBR foliage/bark materials
	var bark_m := MatLib.get_pbr_tex("wood", 0.5, 0.92, 0.0, Color(0.42, 0.34, 0.28))
	var leaf_m := MatLib.make_pbr(Color(0.14, 0.24, 0.15), 0.88, 0.0)
	var props := [
		["res://assets/environments/PineTree_1.fbx", Vector3(-16.5, 0.0, -5.5), 12.0, 1.35],
		["res://assets/environments/PineTree_2.fbx", Vector3(-15.0, 0.0, -16.5), 45.0, 1.45],
		["res://assets/environments/PineTree_2.fbx", Vector3(17.0, 0.0, -6.5), 75.0, 1.35],
		["res://assets/environments/PineTree_1.fbx", Vector3(18.0, 0.0, 1.0), 15.0, 1.25],
		["res://assets/environments/Bush.fbx", Vector3(-11.8, 0.0, 4.4), 10.0, 1.3],
		["res://assets/environments/Bush.fbx", Vector3(-5.0, 0.0, 4.7), 65.0, 1.2],
		["res://assets/environments/Bush.fbx", Vector3(6.8, 0.0, 4.5), 120.0, 1.3],
		["res://assets/environments/Bush.fbx", Vector3(10.5, 0.0, -13.8), 40.0, 1.3],
	]
	for p in props:
		var sc: PackedScene = load(p[0])
		if sc != null:
			var inst := sc.instantiate()
			inst.position = p[1]
			inst.rotation_degrees.y = p[2]
			inst.scale = Vector3.ONE * float(p[3])
			if ".fbx" in str(p[0]):
				_color_foliage(inst, bark_m, leaf_m)
			add_child(inst)


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for c in node.get_children():
		var f := _find_anim_player(c)
		if f != null:
			return f
	return null


func _color_foliage(node: Node, bark_m: Material, leaf_m: Material) -> void:
	if node is MeshInstance3D and node.mesh != null:
		for s in node.mesh.get_surface_count():
			var sname: String = str(node.mesh.surface_get_name(s)).to_lower()
			var is_bark: bool = ("trunk" in sname) or ("bark" in sname) or ("wood" in sname) or ("stem" in sname)
			node.set_surface_override_material(s, bark_m if is_bark else leaf_m)
	for c in node.get_children():
		_color_foliage(c, bark_m, leaf_m)


func _place_gltf(path: String, pos: Vector3, rot_y: float, sc: float) -> Node3D:
	var ps: PackedScene = load(path)
	if ps != null:
		var inst := ps.instantiate()
		inst.position = pos
		inst.rotation_degrees.y = rot_y
		inst.scale = Vector3.ONE * sc
		if "polyfork/" in path:
			MatLib.fix_vertex_color_mats(inst, 0.76, 0.12)
		add_child(inst)
		return inst
	return null


func _add_box(sz: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi


func _add_solid_box(sz: Vector3, pos: Vector3, mat: Material) -> void:
	_add_box(sz, pos, mat)
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	add_child(sb)
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = sz
	col.shape = bs
	col.position = pos
	sb.add_child(col)
