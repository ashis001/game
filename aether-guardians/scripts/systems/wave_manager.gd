class_name WaveManager
extends Node
## WaveManager: countdown -> spawning -> clearing for each wave of the sector; boss waves; victory.

signal wave_started(n: int, plan: Dictionary)
signal wave_cleared(n: int)
signal all_cleared

var battle
var first_wave := 1
var count := 6
var endless := false
var index := 0            # 0-based within this run
var state := "countdown"  # countdown, active, done
var countdown := 20.0
var plan := {}
var total_spawned := 0

func current_wave() -> int:
	return first_wave + index

func waves_label() -> String:
	if endless:
		return "WAVE %d" % current_wave()
	return "WAVE %d / %d" % [index + 1, count]

func next_plan() -> Dictionary:
	return WaveData.build(current_wave(), battle.city.portals.size())

func _process(delta: float) -> void:
	if battle.over:
		return
	match state:
		"countdown":
			if battle.intro_active:
				return
			countdown -= delta
			if countdown <= 0.0:
				start_wave()
		"active":
			if battle.spawner.pending() == 0 and battle.living_enemies() == 0:
				_cleared()

func call_early() -> void:
	if state != "countdown":
		return
	var bonus := int(max(0.0, countdown) * 3.0)
	if bonus > 0:
		battle.resources.gain(bonus, 0)
		battle.hud.toast("+%d ENERGY  EARLY CALL" % bonus, Color(0.4, 0.9, 1.0))
	start_wave()

func start_wave() -> void:
	plan = next_plan()
	state = "active"
	total_spawned = battle.spawner.schedule(plan)
	var f: String = plan["faction"]
	for i in battle.city.portals.size():
		var fc: Color
		if f == "mixed":
			fc = EnemyData.FACTIONS[["null", "void", "crimson"][i % 3]]["portal"]
		else:
			fc = EnemyData.FACTIONS[f]["portal"]
		battle.city.set_portal_faction(i, fc)
	battle.city.set_route_color(EnemyData.FACTIONS[f]["color"] if f != "mixed" else Color(1, 0.4, 0.3))
	Audio.play("wave", -2.0)
	wave_started.emit(current_wave(), plan)

func _cleared() -> void:
	var n := current_wave()
	wave_cleared.emit(n)
	index += 1
	if not endless and index >= count:
		state = "done"
		all_cleared.emit()
		return
	state = "countdown"
	countdown = 12.0 if not WaveData.is_boss_wave(current_wave()) else 16.0
