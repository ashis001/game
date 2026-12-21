extends SceneTree

var _passed := 0
var _failed := 0


func _check(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("PASS [%02d]: %s" % [_passed, msg])
	else:
		_failed += 1
		push_error("FAIL: %s" % msg)


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var inv = root.get_node("InventoryManager")
	var mis = root.get_node("MissionManager")
	var sav = root.get_node("SaveManager")
	var gm = root.get_node("GameManager")

	var scene: PackedScene = load("res://scenes/main/Main.tscn")
	_check(scene != null, "1. Main.tscn loaded")
	var main := scene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	_check(main.cam != null and main.cam.camera.current, "2. Angled TopDownCamera is current")
	_check(main.locomotive != null, "3. 3D Locomotive instantiated")
	_check(main.player != null and main.player._anim_player != null, "4. Rigged 3D Survivor (survivor.glb) loaded with AnimationPlayer")

	main.start_new_game()
	await process_frame
	_check(main.zombies.size() == 6, "5. Spawned 6 zombies (Walkers, Runners, Brute)")
	_check(main.station.crates.size() >= 3, "6. Spawned searchable supply crates (%d)" % main.station.crates.size())

	# Weapon switch & fire & reload
	main.player.switch_weapon()
	_check(main.player.current_weapon == 1, "7. Switched weapon to Pistol")
	main.player.switch_weapon()
	_check(main.player.current_weapon == 2, "8. Switched weapon to Shotgun")
	main.player.switch_weapon()
	main.player._fire_weapon()
	_check(main.player.mags[0] == 29, "9. Assault Rifle fired and consumed mag ammo")

	# Zombie sound alert + damage + death
	var z = main.zombies[0]
	main.player.gunshot_fired.emit(z.global_position)
	_check(z.state == z.State.CHASE, "10. Zombie reacted to nearby gunfire and entered CHASE")
	z.take_damage(200.0)
	_check(z.state == z.State.DEAD, "11. Zombie died cleanly on lethal damage")
	_check(mis.zombies_killed >= 1, "12. MissionManager tracked zombie kill")

	# Search Supply Crate
	var cr = main.station.crates[0]
	var fuel_before: float = inv.train_fuel
	var loot_msg: String = cr.search()
	_check(cr.searched and loot_msg != "", "13. Supply crate searched (%s)" % loot_msg)
	_check(inv.train_fuel > fuel_before, "14. Fuel loot increased Locomotive fuel")
	_check(mis.crates_searched >= 1, "15. MissionManager tracked crate search")

	# Train Upgrade (Armor Lv.2 shows armor plates!)
	inv.add_resource("scrap", 30)
	inv.add_resource("wood", 20)
	_check(inv.upgrade_train_armor(), "16. Train Armor upgraded to Lv.2")
	_check(main.locomotive._armor_plates[0].visible, "17. Train Armor plates visually appeared")

	# Save & Load + Backup recovery
	var test_save := "/tmp/ze_test_save.json"
	for suf in ["", ".tmp", ".bak"]:
		if FileAccess.file_exists(test_save + suf):
			DirAccess.remove_absolute(test_save + suf)
	_check(main.save_game_state(test_save), "18. Saved game atomically")
	inv.resources["scrap"] = 0
	var loaded: Dictionary = sav.load_game(test_save)
	gm.apply_save_dict(loaded)
	_check(inv.resources["scrap"] > 0, "19. Loaded scrap & train state persisted")

	var cf := FileAccess.open(test_save, FileAccess.WRITE)
	cf.store_string("{CORRUPT")
	cf.close()
	var rec: Dictionary = sav.load_game(test_save)
	_check(not rec.is_empty(), "20. Corrupt primary save recovered from .bak")

	print("========================================")
	print("PASSED: %d  |  FAILED: %d" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
