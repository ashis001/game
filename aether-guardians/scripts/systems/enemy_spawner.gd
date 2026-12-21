class_name EnemySpawner
extends Node
## EnemySpawner: turns a wave plan into timed spawns at the portals.

var battle
var queue: Array = []    # [{t, type, portal, boss}]
var clock := 0.0

func schedule(plan: Dictionary) -> int:
	queue.clear()
	clock = 0.0
	var total := 0
	for g in plan["groups"]:
		for i in int(g["count"]):
			queue.append({"t": float(g["delay"]) + i * float(g["gap"]), "type": g["type"], "portal": int(g["portal"]), "boss": g.get("boss", false)})
			total += 1
	queue.sort_custom(func(a, b): return a["t"] < b["t"])
	return total

func pending() -> int:
	return queue.size()

func _process(delta: float) -> void:
	if queue.is_empty() or battle.intro_active or battle.over:
		return
	clock += delta
	while not queue.is_empty() and queue[0]["t"] <= clock:
		var s: Dictionary = queue.pop_front()
		var e = battle.spawn_enemy(s["type"], s["portal"])
		if s["boss"] and e:
			battle.boss_intro(e)
			break
