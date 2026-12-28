extends SceneTree
## Is the jungle remembered after closing the game? Uses its own file, never the player's save.
func _init() -> void:
	Bag.path = OS.get_cmdline_user_args()[0]; Bag.ready = true; Bag.stage = 2; Bag.wild = {"seed": 55, "done": {Vector2i(0, -1): 1}, "seen": {Vector2i(1, -2): 1}, "home": Vector2i(0, -1), "freed": 1}; Bag.coins = 321; Bag.save()
	Bag.stage = 1; Bag.wild = {}; Bag.coins = 0; Bag.ready = false; Bag.open(); print("SAVE stage %d coins %d wild %s" % [Bag.stage, Bag.coins, Bag.wild]); print("SAVE OK" if Bag.stage == 2 and Bag.wild.done.has(Vector2i(0, -1)) and Bag.wild.home == Vector2i(0, -1) and Bag.coins == 321 else "SAVE BROKEN"); quit()
