extends Node

signal destination_changed(dest_idx: int)

var destination_index := 0
var is_departing := false


func get_save_dict(player_hp: float) -> Dictionary:
	return {
		"destination_index": destination_index,
		"player_hp": player_hp,
		"resources": InventoryManager.resources.duplicate(),
		"train_health": InventoryManager.train_health,
		"train_max_health": InventoryManager.train_max_health,
		"train_fuel": InventoryManager.train_fuel,
		"train_max_fuel": InventoryManager.train_max_fuel,
		"train_engine_lv": InventoryManager.train_engine_lv,
		"train_armor_lv": InventoryManager.train_armor_lv,
		"weapon_damage_lv": InventoryManager.weapon_damage_lv,
	}


func apply_save_dict(d: Dictionary) -> float:
	destination_index = int(d.get("destination_index", 0))
	var res: Variant = d.get("resources", {})
	if res is Dictionary:
		for k in res.keys():
			InventoryManager.resources[k] = int(res[k])
	InventoryManager.train_health = float(d.get("train_health", 100.0))
	InventoryManager.train_max_health = float(d.get("train_max_health", 100.0))
	InventoryManager.train_fuel = float(d.get("train_fuel", 40.0))
	InventoryManager.train_max_fuel = float(d.get("train_max_fuel", 100.0))
	InventoryManager.train_engine_lv = int(d.get("train_engine_lv", 1))
	InventoryManager.train_armor_lv = int(d.get("train_armor_lv", 1))
	InventoryManager.weapon_damage_lv = int(d.get("weapon_damage_lv", 1))
	InventoryManager.resources_changed.emit()
	InventoryManager.train_stats_changed.emit()
	return float(d.get("player_hp", 100.0))
