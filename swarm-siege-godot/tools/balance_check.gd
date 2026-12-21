extends SceneTree
## Headless balance check: `godot --headless --path . --script tools/balance_check.gd`
## Simulates a perfect-foresight player (always takes the better gate side)
## through levels 1-25, with and without maxed meta upgrades.

func _initialize() -> void:
	_run_set("no upgrades", 10, 1.0, 0.0, 1, 12)
	_run_set("maxed upgrades", 10 + 10 * 3, max(0.55, 1.0 - 8 * 0.05), 5 * 0.06, 9, 25)
	quit()

func _run_set(label: String, start_troops: int, loss_factor: float, bias: float, from: int, to: int) -> void:
	print("--- %s ---" % label)
	for lv in range(from, to + 1):
		print(_simulate_level(lv, start_troops, loss_factor, bias))

func _simulate_level(level_num: int, start_troops: int, loss_factor: float, bias: float) -> String:
	var built := LevelGen.build_level(level_num, bias)
	var entities: Array = built["entities"]
	var n := start_troops
	for ent in entities:
		if ent["type"] == "gate":
			var a: int = LevelGen.apply_gate(n, ent["left"])
			var b: int = LevelGen.apply_gate(n, ent["right"])
			n = max(a, b)
		else:
			var enemy_count: int = ent["enemy_count"]
			var losses := int(round(enemy_count * loss_factor))
			if n > enemy_count:
				n = max(0, n - losses)
			else:
				return "level %d: LOSE at %s (enemy=%d, n=%d)" % [level_num, ent["type"], enemy_count, n]
	return "level %d: WIN remaining=%d" % [level_num, n]
