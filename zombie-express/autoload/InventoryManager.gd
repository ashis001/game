extends Node

signal resources_changed()
signal train_stats_changed()

var resources := {
	"fuel": 1,
	"scrap": 15,
	"wood": 8,
	"food": 4,
	"medicine": 2,
	"ammo": 120,
	"parts": 2,
	"rare": 0,
}

var train_health := 100.0
var train_max_health := 100.0
var train_fuel := 40.0
var train_max_fuel := 100.0
var train_engine_lv := 1
var train_armor_lv := 1

var weapon_damage_lv := 1


func reset_defaults() -> void:
	resources = {"fuel": 1, "scrap": 15, "wood": 8, "food": 4, "medicine": 2, "ammo": 120, "parts": 2, "rare": 0}
	train_health = 100.0
	train_max_health = 100.0
	train_fuel = 40.0
	train_max_fuel = 100.0
	train_engine_lv = 1
	train_armor_lv = 1
	weapon_damage_lv = 1
	resources_changed.emit()
	train_stats_changed.emit()


func add_resource(res_id: String, amt: int) -> void:
	if amt <= 0:
		return
	resources[res_id] = int(resources.get(res_id, 0)) + amt
	if res_id == "fuel":
		train_fuel = minf(train_fuel + float(amt) * 25.0, train_max_fuel)
		train_stats_changed.emit()
	resources_changed.emit()


func spend_resource(res_id: String, amt: int) -> bool:
	var cur := int(resources.get(res_id, 0))
	if cur < amt or amt < 0:
		return false
	resources[res_id] = cur - amt
	resources_changed.emit()
	return true


func upgrade_train_engine() -> bool:
	var scrap_cost := 12 * train_engine_lv
	var parts_cost := train_engine_lv
	if int(resources["scrap"]) < scrap_cost or int(resources["parts"]) < parts_cost:
		return false
	resources["scrap"] -= scrap_cost
	resources["parts"] -= parts_cost
	train_engine_lv += 1
	train_max_fuel += 25.0
	train_fuel = minf(train_fuel + 15.0, train_max_fuel)
	resources_changed.emit()
	train_stats_changed.emit()
	return true


func upgrade_train_armor() -> bool:
	var scrap_cost := 15 * train_armor_lv
	var wood_cost := 6 * train_armor_lv
	if int(resources["scrap"]) < scrap_cost or int(resources["wood"]) < wood_cost:
		return false
	resources["scrap"] -= scrap_cost
	resources["wood"] -= wood_cost
	train_armor_lv += 1
	train_max_health += 40.0
	train_health = minf(train_health + 40.0, train_max_health)
	resources_changed.emit()
	train_stats_changed.emit()
	return true


func repair_train() -> bool:
	if train_health >= train_max_health or int(resources["scrap"]) < 8:
		return false
	resources["scrap"] -= 8
	train_health = minf(train_health + 35.0, train_max_health)
	resources_changed.emit()
	train_stats_changed.emit()
	return true


func craft_ammo() -> bool:
	if int(resources["scrap"]) < 6:
		return false
	resources["scrap"] -= 6
	resources["ammo"] += 30
	resources_changed.emit()
	return true
