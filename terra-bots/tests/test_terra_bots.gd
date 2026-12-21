extends SceneTree

var _failures: PackedStringArray = []


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		push_error("TEST FAIL: " + msg)
	else:
		print("PASS: " + msg)


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	_check(scene != null, "Loaded res://scenes/main.tscn")

	var main := scene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	_check(AudioServer.get_bus_index(&"Master") != -1, "Master bus exists")
	_check(AudioServer.get_bus_index(&"SFX") != -1, "SFX bus exists")
	_check(AudioServer.get_bus_index(&"Music") != -1, "Music bus exists")
	var am := root.get_node_or_null("AudioManager")
	_check(am != null and am._music_player.playing, "AudioManager active and music playing")
	_check(main._cam != null and main._cam.enabled, "Camera2D is enabled for shake & framing")

	_check(main._caverns.size() == 4, "4 underground caverns created")
	_check(main._caverns[0].unlocked and not main._caverns[1].unlocked, "Timber Mine unlocked, Amber Cavern locked")

	# Test active Pulse Laser hitting physical OreVein + Quest 0
	var ore_before: int = main._caverns[0].stored_ore
	for i in 5:
		main._caverns[0].fire_active_laser(Vector2(400, 108))
	_check(main._caverns[0].stored_ore > ore_before, "Active Pulse Laser mined ore (%d)" % main._caverns[0].stored_ore)
	_check(main._caverns[0].vein_flash > 0.0 and main._caverns[0].vein_shake > 0.0, "OreVein flashed and shook on laser hit")
	_check(main._quest_idx >= 1, "Quest 0 completed after 5 laser shots")

	# Test Elevator multi-stop pickup & Surface delivery pipeline
	await physics_frame
	main._on_ore_delivered(50)
	_check(main.coins >= 85, "Elevator delivery awarded coins (%d)" % main.coins)
	_check(main._flying_tokens.size() >= 5, "Flying coin tokens spawned toward HUD")
	_check(main._surface._packets.size() >= 1, "Surface Refinery->Airship packet launched")

	# Test Affordability, Cavern upgrade & Manager hire
	main._on_cavern_upgrade(0)
	_check(main._caverns[0].level == 2, "Timber Mine upgraded to Lv.2")
	_check(main._quest_idx >= 2, "Quest 1 completed on Timber Mine Lv.2")

	main.coins = 500
	main._on_cavern_unlock(1)
	_check(main._caverns[1].unlocked, "Amber Cavern unlocked cleanly")
	main._on_cavern_manager(0)
	_check(main._caverns[0].has_manager, "Auto-Bot Manager hired on Timber Mine")

	# Test Gem Overdrive & Relic Museum
	main.crystals = 5
	main._on_overdrive_pressed()
	_check(main._overdrive_timer > 15.0, "Gem Overdrive Turbo activated (%.1fs)" % main._overdrive_timer)
	main._discover_relic(Vector2(300, 420))
	_check(main.unlocked_relics.size() >= 1, "Relic discovered and added to Museum")
	_check(main._relic_toast.visible, "Relic discovery toast visible")

	print("========================================")
	if _failures.is_empty():
		print("ALL TESTS PASSED!")
		quit(0)
	else:
		print("FAILED TESTS: %d" % _failures.size())
		quit(1)
