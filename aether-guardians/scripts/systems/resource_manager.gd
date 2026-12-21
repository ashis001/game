class_name ResourceManager
extends Node
## In-battle economy: Energy (deploy/upgrade heroes) + Coins earned this run (banked to Save at the end).

signal changed

var energy := 300.0
var coins_earned := 0
var kills := 0
var passive := 4.0   # energy per second

func _process(delta: float) -> void:
	if get_tree().paused:
		return
	energy += passive * delta
	if Engine.get_process_frames() % 10 == 0:
		changed.emit()

func can_afford(n: float) -> bool:
	return energy >= n

func spend(n: float) -> bool:
	if energy < n:
		return false
	energy -= n
	changed.emit()
	return true

func gain(n: float, coins := 0) -> void:
	energy += n
	coins_earned += coins
	changed.emit()
