extends Node

signal objective_updated()
signal station_ready_to_depart()

var crates_searched := 0
var crates_target := 2
var zombies_killed := 0
var zombies_target := 12
var current_wave := 1
var max_waves := 3
var station_cleared := false


func reset_station_mission(dest_idx: int) -> void:
	crates_searched = 0
	crates_target = 2 + mini(dest_idx, 2)
	zombies_killed = 0
	zombies_target = 12 + dest_idx * 4
	current_wave = 1
	max_waves = 3
	station_cleared = false
	objective_updated.emit()


func set_wave(w: int) -> void:
	current_wave = clampi(w, 1, max_waves)
	objective_updated.emit()


func record_crate_searched() -> void:
	crates_searched += 1
	_check_complete()
	objective_updated.emit()


func record_zombie_killed() -> void:
	zombies_killed += 1
	_check_complete()
	objective_updated.emit()


func _check_complete() -> void:
	if not station_cleared and crates_searched >= crates_target and zombies_killed >= zombies_target:
		station_cleared = true
		station_ready_to_depart.emit()


func get_objective_text() -> String:
	if station_cleared:
		return "AREA SECURED: BOARD LOCOMOTIVE TO DEPART [E]"
	return "WAVE %d/%d  •  CRATES (%d/%d)  •  KILLS (%d/%d)" % [
		current_wave, max_waves,
		mini(crates_searched, crates_target), crates_target,
		mini(zombies_killed, zombies_target), zombies_target,
	]
