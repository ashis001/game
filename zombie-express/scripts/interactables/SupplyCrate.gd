class_name SupplyCrate
extends StaticBody3D

signal looted(crate: SupplyCrate, summary: String)

var searched := false
var loot_table := {"fuel": 1, "scrap": 10, "ammo": 25}
var _ring: MeshInstance3D


func setup(p_pos: Vector3, p_loot: Dictionary, use_fuel_can: bool = false) -> void:
	add_to_group("supply_crates")
	position = p_pos
	loot_table = p_loot
	collision_layer = 1 | (1 << 3)
	collision_mask = 0

	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.0, 0.9, 1.0)
	col.shape = bs
	col.position.y = 0.45
	add_child(col)

	var path := "res://assets/polyhaven/metal_jerrycan/metal_jerrycan_1k.gltf" if use_fuel_can else "res://assets/polyhaven/old_military_crate/old_military_crate_1k.gltf"
	var packed: PackedScene = load(path)
	if packed != null:
		var inst := packed.instantiate()
		inst.scale = Vector3.ONE * (1.7 if use_fuel_can else 1.35)
		add_child(inst)

	_ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.56
	tm.outer_radius = 0.66
	_ring.mesh = tm
	var rm := StandardMaterial3D.new()
	rm.albedo_color = Color(0.95, 0.72, 0.22)
	rm.emission_enabled = true
	rm.emission = Color(0.95, 0.72, 0.22)
	rm.emission_energy_multiplier = 1.8
	_ring.material_override = rm
	_ring.position.y = 0.04
	add_child(_ring)


func search() -> String:
	if searched:
		return ""
	searched = true
	if is_instance_valid(_ring):
		_ring.visible = false
	var parts := PackedStringArray()
	for k in loot_table.keys():
		var amt := int(loot_table[k])
		if amt > 0:
			InventoryManager.add_resource(k, amt)
			parts.append("+%d %s" % [amt, k.capitalize()])
	MissionManager.record_crate_searched()
	AudioManager.play_loot()
	var summary := ", ".join(parts)
	looted.emit(self, summary)
	return summary
