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
	var main_scene: PackedScene = load("res://scenes/main.tscn")
	_check(main_scene != null, "Loaded res://scenes/main.tscn")

	var main := main_scene.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame

	# 1. Input actions (WASD + Dash)
	_check(InputMap.has_action("move_left") and InputMap.has_action("move_right"), "WASD/Arrow move_left & move_right actions exist")
	_check(InputMap.has_action("move_up") and InputMap.has_action("move_down"), "WASD/Arrow move_up & move_down actions exist")
	_check(InputMap.has_action("dash"), "Dash action exists")

	# 2. Audio Bus & AudioManager checks
	_check(AudioServer.get_bus_index(&"Master") != -1, "Master audio bus exists")
	_check(AudioServer.get_bus_index(&"SFX") != -1, "SFX audio bus exists")
	_check(AudioServer.get_bus_index(&"Music") != -1, "Music audio bus exists")

	var am := root.get_node_or_null("AudioManager")
	_check(am != null, "AudioManager autoload is active")
	if am != null:
		_check(am._music_player.playing, "Background music loop is playing")
		am.set_music_muted(true)
		_check(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Music")), "Separate Music mute works")
		am.set_music_muted(false)
		am.set_sfx_muted(true)
		_check(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"SFX")), "Separate SFX mute works")
		am.set_sfx_muted(false)
		am.play_bonk()
		am.play_dash()
		am.play_eliminated()

	# 3. 3D Scene, Camera, Light & Environment checks
	var cam := main.get_node_or_null("CameraRig") as Camera3D
	_check(cam != null and cam.current, "CameraRig is present and current")

	var has_light := false
	var has_env := false
	for c in main.get_children():
		if c is DirectionalLight3D:
			has_light = true
		elif c is WorldEnvironment and c.environment != null:
			has_env = true
			_check(c.environment.glow_enabled, "WorldEnvironment bloom/glow is enabled")
	_check(has_light, "DirectionalLight3D exists in arena")
	_check(has_env, "WorldEnvironment with Environment exists in arena")

	# 4. Start Round, Holes, Props & AnimationPlayer checks
	var ui := main.get_node("GameUI")
	_check(ui._start_panel.visible, "Start panel visible before play")
	ui._on_play_pressed()
	await process_frame

	_check(not ui._start_panel.visible, "Start panel hides on Play")
	_check(main.player != null and main.rivals.size() == 3, "Player and 3 AI rivals spawned")
	_check(main.props.size() >= 70, "Toy-Town arena populated with >= 70 props (%d)" % main.props.size())
	_check(main.player._anim != null and main.player._anim.is_playing(), "Player Hole AnimationPlayer idle_pulse is playing")

	# 5. Dash check
	_check(main.player.trigger_dash(), "Player Dash triggers")
	_check(main.player.dash_timer > 0.0 and main.player.dash_cooldown > 0.0, "Dash timer and cooldown active")

	# 6. Eat & Grow + Real Combo Multiplier + Bonk check
	var EdiblePropScript = preload("res://scripts/edible_prop.gd")
	var test_cone = EdiblePropScript.new()
	test_cone.setup(EdiblePropScript.Kind.CONE, main.player.global_position + Vector3(0.2, 0, 0))
	test_cone.swallowed.connect(main._on_prop_swallowed)
	main._props_root.add_child(test_cone)
	main.props.append(test_cone)

	var test_boost = EdiblePropScript.new()
	test_boost.setup(EdiblePropScript.Kind.MAGNET_BOOST, main.player.global_position + Vector3(-0.2, 0, 0))
	test_boost.swallowed.connect(main._on_prop_swallowed)
	main._props_root.add_child(test_boost)
	main.props.append(test_boost)

	var big_house = EdiblePropScript.new()
	big_house.setup(EdiblePropScript.Kind.HOUSE, main.player.global_position + Vector3(0, 0, 0.5))
	big_house.swallowed.connect(main._on_prop_swallowed)
	main._props_root.add_child(big_house)
	main.props.append(big_house)

	for i in 5:
		await physics_frame

	_check(main.player.props_eaten >= 2, "Player swallowed nearby props (%d)" % main.player.props_eaten)
	_check(main.player.score > 0, "Player score increased (%d)" % main.player.score)
	_check(main.player.radius > 1.0, "Player radius grew (%.2f)" % main.player.radius)
	_check(main.player.boost_timer > 0.0, "Mega Magnet boost activated (%.2fs)" % main.player.boost_timer)
	_check(is_instance_valid(big_house) and not big_house.is_being_swallowed, "Oversized house was NOT swallowed at Lv.1")

	# 7. Tier Up, Fever & Rival Swallow check
	main.player.add_growth(1.8, 100, false, 1.0)
	_check(main.player.tier >= 3, "Player leveled up to tier %d" % main.player.tier)

	var victim = main.rivals[0]
	var score_before: int = main.player.score
	victim.global_position = main.player.global_position + Vector3(0.3, 0, 0)
	await physics_frame
	_check(victim.is_respawning, "Larger player swallowed smaller rival")
	_check(main.player.score >= score_before + 350, "Rival takedown awarded >= 350 points")

	# 8. Frenzy trigger & Round Finish & Skin Shop check
	main._trigger_frenzy()
	_check(main._frenzy_triggered, "Final 15s Frenzy triggers cleanly")

	main._finish_round()
	await process_frame
	_check(ui._end_panel.visible, "End-of-round panel is visible")
	_check(main._coins > 0, "Coins earned and persisted in session (%d)" % main._coins)

	ui._on_play_pressed()
	await process_frame
	_check(not ui._end_panel.visible, "Play Again hides end panel")
	_check(main.player.score == 0 and main.player.tier == 1, "Play Again resets player score & tier")

	# 9. Hit-stop restoration sanity check
	cam.trigger_hit_stop(0.05, 0.1)
	await create_timer(0.12, true, false, true).timeout
	_check(is_equal_approx(Engine.time_scale, 1.0), "Engine.time_scale restored to 1.0 after hit-stop")

	print("========================================")
	if _failures.is_empty():
		print("ALL TESTS PASSED!")
		quit(0)
	else:
		print("FAILED TESTS: %d" % _failures.size())
		quit(1)
