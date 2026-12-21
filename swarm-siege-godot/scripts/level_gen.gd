class_name LevelGen
extends RefCounted
## Deterministic, offline level generation for Swarm Siege.
## Pure data generator — no nodes, no rendering — so it can be balance-tested
## in isolation (see tools/balance_check.gd).

const GATE_POOL := [
	{"kind": "add", "val": 5}, {"kind": "add", "val": 10}, {"kind": "add", "val": 15},
	{"kind": "add", "val": 20}, {"kind": "add", "val": 25},
	{"kind": "mul", "val": 1.25}, {"kind": "mul", "val": 1.5},
	{"kind": "sub", "val": 5}, {"kind": "sub", "val": 10},
]

static func _gate_weight(g: Dictionary, bias: float) -> float:
	match g["kind"]:
		"sub":
			return max(0.04, 0.11 - bias)
		"mul":
			return 0.12 + bias * 0.25
		_:
			return 0.16 + bias * 0.08

static func roll_gate(rng: RandomNumberGenerator, bias: float) -> Dictionary:
	var weights: Array[float] = []
	var total := 0.0
	for g in GATE_POOL:
		var w: float = _gate_weight(g, bias)
		weights.append(w)
		total += w
	var r := rng.randf() * total
	for i in GATE_POOL.size():
		r -= weights[i]
		if r <= 0.0:
			return GATE_POOL[i]
	return GATE_POOL[0]

static func apply_gate(n: int, gate: Dictionary) -> int:
	match gate["kind"]:
		"add":
			return n + int(gate["val"])
		"mul":
			return int(round(n * float(gate["val"])))
		_:
			# Gates are a growth risk, never an instant wipe.
			return max(1, n - int(gate["val"]))

static func gate_label(gate: Dictionary) -> String:
	match gate["kind"]:
		"add":
			return "+%d" % int(gate["val"])
		"mul":
			return "x%s" % String.num(gate["val"], 2).rstrip("0").rstrip(".")
		_:
			return "-%d" % int(gate["val"])

## Returns {"entities": Array[Dictionary], "length": float}
static func build_level(level_num: int, luck_bias: float) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("swarm-siege-level-%d" % level_num)

	var entities: Array[Dictionary] = []
	var y := 260.0

	var num_gate_waves: int = min(24, 10 + int(floor(level_num * 0.6)))
	var num_turrets: int = min(6, 2 + int(floor(level_num / 5.0)))
	var segments := num_turrets + 1
	var per_segment := num_gate_waves / segments
	var remainder := num_gate_waves - per_segment * segments

	var level_factor: float = pow(1.13, level_num)

	for seg in segments:
		var count := per_segment
		if remainder > 0:
			count += 1
			remainder -= 1
		for i in count:
			var left := roll_gate(rng, luck_bias)
			var right := roll_gate(rng, luck_bias)
			var guard := 0
			while ((right["kind"] == left["kind"] and right["val"] == left["val"]) or (left["kind"] == "sub" and right["kind"] == "sub")) and guard < 8:
				right = roll_gate(rng, luck_bias)
				guard += 1
			entities.append({"type": "gate", "world_y": y, "left": left, "right": right, "resolved": false})
			y += 95.0 + rng.randf() * 35.0
		if seg < num_turrets:
			var enemy_count := int(round(16.0 * level_factor * (1.0 + seg * 0.3) * (0.9 + rng.randf() * 0.2)))
			entities.append({"type": "turret", "world_y": y, "enemy_count": enemy_count, "max_count": enemy_count, "resolved": false})
			y += 150.0 + rng.randf() * 40.0

	var boss_count := int(round(16.0 * level_factor * 2.1 * (0.9 + rng.randf() * 0.2)))
	entities.append({"type": "boss", "world_y": y, "enemy_count": boss_count, "max_count": boss_count, "resolved": false})
	var length: float = y + 220.0

	return {"entities": entities, "length": length}
