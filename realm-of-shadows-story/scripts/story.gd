extends Node3D
## The opening film. This is the first scene the app loads: it plays once on a new install,
## then every later launch goes straight to the menu. The menu's "Story" button replays it.
## It ends by dropping the prince through the rift into the real game.
##
## The world is scripts/story_stage.gd (meshes baked from scripts/story_set.gd), the actors
## are scripts/story_cast.gd, the voices are assets/voice/story/. Scenes are timed by the
## length of the voice lines, so a re-recorded line never falls out of step.
##
## Test hook: RS_STORY_SHOTS=<folder>, see tools/story_test.gd.

const MAIN := "res://scenes/Main.tscn"
const VOICE := "res://assets/voice/story/"
const RIFT := Vector3(0, 0, 13.5)
const VIOLET := Color(0.65, 0.25, 1.0)
const GameScript := preload("res://scripts/game.gd")

static var replay := false

var cam: Camera3D
var stage: StoryStage
var ui: CanvasLayer
var fade: ColorRect
var post: ColorRect
var caption: Label
var skip_btn: Button
var loading: Label
var bars: Array[ColorRect] = []
var prince: Node3D
var sister: Node3D
var king: Node3D
var queen: Node3D
var varkhul: Node3D
var gem: Node3D                   # the pendant she wears
var gem_light: OmniLight3D
var carried: BoneAttachment3D     # Varkhul's free hand, while he holds her
var _shake := 0.0
var _hand := 1.0                  # handheld sway
var _t := 0.0
var _cam_tw: Tween
var _cap_tw: Tween
var _duck_tw: Tween
var _from := Vector3.ZERO
var _look := Vector3.ZERO
var _roll := 0.0
var _speaker: AudioStreamPlayer
var _music_db := 0.0
var _done := false

func _ready() -> void:
	if OS.get_environment("RS_STORY_SHOTS") != "" and not get_tree().root.has_node("StoryTest"):
		var t: Node = load("res://tools/story_test.gd").new()
		t.name = "StoryTest"
		get_tree().root.add_child.call_deferred(t)
	var skip_story := OS.get_environment("RS_SMOKE") != "" or (bool(Save.get_value("story_seen", false)) and not replay)
	if skip_story:
		set_process(false)
		set_process_unhandled_input(false)
		get_tree().change_scene_to_file.call_deferred(MAIN)
		return
	replay = false
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF   # tweens move everything per frame
	Fx.scene_root = self
	Settings.apply()
	Sfx.muted = bool(Save.get_value("muted", false))
	stage = StoryStage.new()
	add_child(stage)
	_build_cast()
	_build_ui()
	stage.mood(0.0)      # again, now that the cast has materials
	_music_db = AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))
	# thunder, music and a voice at once must not distort
	var lim := AudioEffectHardLimiter.new()
	lim.ceiling_db = -1.0
	lim.pre_gain_db = -1.5
	AudioServer.add_bus_effect(0, lim)
	_speaker = AudioStreamPlayer.new()
	_speaker.bus = "SFX"
	add_child(_speaker)
	cam = Camera3D.new()
	cam.near = 0.08
	cam.far = 620.0
	if not Settings.mobile and not Settings.is_lite():
		cam.attributes = CameraAttributesPractical.new()
	add_child(cam)
	cam.make_current()
	_play()

func _exit_tree() -> void:
	if _speaker:
		for i in range(AudioServer.get_bus_effect_count(0) - 1, -1, -1):
			if AudioServer.get_bus_effect(0, i) is AudioEffectHardLimiter:
				AudioServer.remove_bus_effect(0, i)
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), _music_db)

func _process(delta: float) -> void:
	_t += delta
	if cam:
		# a camera operator is never perfectly still
		var far := clampf(_from.distance_to(_look) * 0.10, 0.10, 1.0)
		var sway := Vector3(sin(_t * 0.83) + 0.5 * sin(_t * 1.9 + 1.0), sin(_t * 0.67 + 2.0) + 0.4 * sin(_t * 2.3), 0) * 0.035 * _hand * far
		cam.position = _from
		if _from.distance_squared_to(_look) > 0.01:
			cam.look_at(_look + sway)
			cam.rotate_object_local(Vector3.BACK, _roll + sin(_t * 0.5) * 0.004 * _hand)
		_shake = move_toward(_shake, 0.0, delta * 0.9)
		cam.h_offset = sin(_t * 71.0) * _shake * 0.10
		cam.v_offset = sin(_t * 83.0 + 1.0) * _shake * 0.10
	if carried and is_instance_valid(sister):
		sister.global_position = carried.global_position + Vector3(0.50, -0.62, -0.25)
	if bars.size() == 2:     # 2.39:1 film frame on any screen
		var vs := get_viewport().get_visible_rect().size
		var h := maxf(46.0, (vs.y - vs.x / 2.39) * 0.5)
		bars[0].offset_bottom = h
		bars[1].offset_top = -h
		caption.offset_bottom = -h - 14.0
		caption.offset_top = -h - 120.0

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("ui_cancel") or e.is_action_pressed("ui_accept"):
		_leave(false)

# ---------------- the film ----------------

func _play() -> void:
	for scene in [_kingdom, _heirloom, _omen, _the_dead, _siege, _last_stand, _taken, _ashes, _leap, _fall]:
		await scene.call()
		if _done:
			return
	_leave(true)

## 1. Golden evening. Over the valley to the castle, then the family.
func _kingdom() -> void:
	_music("explore_1")
	stage.shadow_reach(170.0)
	_place(sister, Vector3(3.0, 0, 0))
	_shot(Vector3(92, 20, 140), Vector3(4, 24, -20), Vector3(50, 13, 98), Vector3(0, 29, -24), 10.5, 46)
	_fade_to(0.0, 2.2)
	if await _hold(1.3): return
	if await _line("n01", "Long ago, beyond the silver mountains, there stood a kingdom that had never known fear.", 0.5): return
	# the king and queen under the towers of their house
	stage.shadow_reach(60.0)
	_place(prince, Vector3(-30, 0, 0))
	_place(sister, Vector3(-30, 0, 3))
	_place(king, Vector3(-0.75, 0, 0.2), 0.25)
	_place(queen, Vector3(0.75, 0, 0.1), -0.25)
	StoryCast.play(king, "Idle", 0.0)
	StoryCast.play(queen, "Unarmed_Idle", 0.0)
	_shot(Vector3(1.9, 0.75, 5.0), Vector3(0.1, 2.5, -1.5), Vector3(0.9, 0.85, 4.3), Vector3(0.0, 2.4, -1.5), 5.0, 52)
	if await _line("n02", "Its king was just. Its queen was kind.", 0.1): return
	# the children chase each other round the plaza
	_shot(Vector3(2.6, 5.2, 12.5), Vector3(0, 2.2, -2), Vector3(1.6, 1.9, 9.6), Vector3(0, 2.4, -2), 4.6, 50)
	_place(king, Vector3(-0.9, 0, -3.0), 0.2)
	_place(queen, Vector3(0.9, 0, -3.0), -0.2)
	StoryCast.play(queen, "Cheer", 0.2, 0.8)
	_chase(4.3)
	if await _line("n03", "And their halls were always filled with laughter.", 0.2): return

## 2. A prince, his sister, and what she wears.
func _heirloom() -> void:
	_place(king, Vector3(-1.6, 0, -4.6), 0.2)
	_place(queen, Vector3(0.4, 0, -4.8), -0.1)
	StoryCast.play(queen, "Unarmed_Idle")
	_place(sister, Vector3(1.7, 0, -0.9), -0.5)
	_place(prince, Vector3(0, 0, 1.6), 0.55)
	_shot(Vector3(2.9, 0.95, 5.0), Vector3(0.0, 1.35, 1.2), Vector3(1.9, 1.05, 5.1), Vector3(0.0, 1.35, 1.2), 4.9, 44)
	_focus(3.8)
	StoryCast.play(prince, "1H_Melee_Attack_Slice_Horizontal", 0.1, 0.9)
	Sfx.play("swing")
	get_tree().create_timer(1.25).timeout.connect(func():
		if not _done:
			StoryCast.play(prince, "1H_Melee_Attack_Chop", 0.15, 0.9)
			Sfx.play("swing"))
	get_tree().create_timer(2.7).timeout.connect(func():
		if not _done:
			StoryCast.play(prince, "Cheer", 0.25))
	if await _line("n04", "They had a son, a young prince, who dreamed of becoming a hero.", 0.1): return
	_place(sister, Vector3(0.0, 0, 1.4), 0.15)
	_place(prince, Vector3(-30, 0, 0))
	StoryCast.play(sister, "Cheer", 0.0, 0.9)
	_shot(Vector3(-1.5, 1.2, 4.6), Vector3(0.0, 1.15, 1.4), Vector3(-1.0, 1.2, 4.2), Vector3(0.0, 1.15, 1.4), 4.2, 40)
	_focus(3.1)
	if await _line("n05", "And a daughter, who believed he already was one.", 0.0): return
	# closer and closer to the light at her throat
	StoryCast.play(sister, "Idle", 0.3, 0.6)
	_shot(Vector3(0.55, 0.95, 3.6), Vector3(0.05, 0.95, 1.6), Vector3(0.22, 0.86, 2.75), Vector3(0.05, 0.82, 1.65), 8.0, 34)
	_focus(1.2)
	create_tween().tween_property(gem_light, "light_energy", 0.28, 6.0)
	if await _line("n06", "Around her neck she wore a small pendant. Inside it burned the last light of the old kings.", 0.2): return
	_place(prince, Vector3(-0.75, 0, 1.3), 0.9)
	_place(sister, Vector3(0.6, 0, 1.4), -0.7)
	StoryCast.play(prince, "Idle", 0.0)
	StoryCast.play(sister, "Interact", 0.1, 0.7)
	_shot(Vector3(0.8, 1.2, 5.3), Vector3(-0.05, 1.2, 1.3), Vector3(0.2, 1.25, 4.6), Vector3(-0.05, 1.2, 1.3), 5.2, 44)
	_focus(3.6)
	_cue(1.0, func(): StoryCast.play(sister, "Cheer", 0.3))
	if await _line("s_look", "“Brother, look! It's glowing!”", 0.1): return

## 3. The light goes out of the sky, and something looks back.
func _omen() -> void:
	_face(prince, 0.0)
	_face(sister, 0.0)
	StoryCast.play(prince, "Idle")
	StoryCast.play(sister, "Idle")
	_shot(Vector3(0.5, 1.1, -3.6), Vector3(0, 3.0, 16), Vector3(0.1, 1.5, -2.4), Vector3(0, 10.5, 24), 4.6, 54)
	_focus(0.0)
	if await _line("n07", "No one remembered what it was for.", 0.1): return
	_music("")
	stage.night_falls(2.6)
	Sfx.play("thunder_roll")
	_speak("n08", "But in the dark between worlds… something did.")
	if await _hold(2.55): return
	# nothing but black, and his eyes
	varkhul = StoryCast.varkhul()
	add_child(varkhul)
	varkhul.position = Vector3(0, 300, 0)
	StoryCast.play(varkhul, "Idle_Combat", 0.0, 0.5)
	stage.land.visible = false
	stage.env.background_mode = Environment.BG_COLOR
	stage.env.background_color = Color.BLACK
	stage.env.fog_enabled = false
	var amb := stage.env.ambient_light_energy
	stage.env.ambient_light_energy = 0.04
	stage.sun.visible = false
	_shot(Vector3(0.5, 301.9, 5.6), Vector3(0.0, 302.75, 0), Vector3(0.2, 302.1, 4.3), Vector3(0.0, 302.75, 0), 2.2, 40)
	Sfx.play("boss_rumble")
	if await _hold(2.15): return
	_fade_to(1.0, 0.0)
	stage.land.visible = true
	stage.env.background_mode = Environment.BG_SKY
	stage.env.fog_enabled = true
	stage.env.ambient_light_energy = amb
	stage.sun.visible = true
	varkhul.visible = false
	stage.mood(1.0)

## 4. The sky tears open and the dead march out.
func _the_dead() -> void:
	_place(king, Vector3(-1.5, 0, -0.9), 0.0)
	_place(queen, Vector3(1.5, 0, -0.9), 0.0)
	_place(prince, Vector3(-0.6, 0, 0.8), 0.0)
	_place(sister, Vector3(0.6, 0, 0.6), 0.0)
	for p in [king, queen, prince, sister]:
		StoryCast.play(p, "Idle", 0.0)
	stage.shadow_reach(110.0)
	_shot(Vector3(2.5, 5.2, -15.5), Vector3(0, 13.5, 24), Vector3(0.8, 3.6, -9.5), Vector3(0, 14.0, 24), 4.6, 64)
	_fade_to(0.0, 0.5)
	_speak("n09", "It came on a night without stars. The sky tore open, and through the wound marched the dead.")
	if await _hold(2.9): return
	_music("boss")
	stage.tear_sky(RIFT, 3.4)
	stage.lightning(Vector3(20, 10, 60), cam.position)
	Sfx.play("thunder_strike")
	Sfx.play("portal")
	_shake = 1.6
	if await _hold(1.5): return
	stage.lightning(Vector3(-30, 8, 50), cam.position)
	_shake = 1.0
	stage.shadow_reach(50.0)
	var ends := [Vector3(-1.7, 0, 5.6), Vector3(1.9, 0, 5.4), Vector3(-3.8, 0, 6.6), Vector3(4.0, 0, 6.4), Vector3(-5.7, 0, 8.2), Vector3(5.9, 0, 8.0), Vector3(-3.0, 0, 9.0), Vector3(3.2, 0, 9.0)]
	var kinds := [["Minion", "Skeleton_Blade"], ["Rogue", "Skeleton_Blade"], ["Warrior", "Skeleton_Axe"], ["Minion", "Skeleton_Blade"], ["Mage", "Skeleton_Staff"], ["Rogue", "Skeleton_Blade"], ["Warrior", "Skeleton_Axe"], ["Minion", "Skeleton_Blade"]]
	_shot(Vector3(1.6, 0.45, 4.2), Vector3(0, 2.2, 13), Vector3(0.9, 0.55, 2.6), Vector3(0, 2.0, 12), 4.2, 52)
	for i in kinds.size():
		var s := StoryCast.skeleton(kinds[i][0], kinds[i][1])
		add_child(s)
		s.add_to_group("dead")
		_march(s, RIFT + Vector3(randf_range(-0.9, 0.9), 0, -0.3), ends[i], 2.9 - i * 0.12, "Walking_D_Skeletons", 1.1)
		if await _hold(0.40): return
	if await _hold(0.3): return
	# she takes his hand
	_place(king, Vector3(-2.3, 0, -2.4), 0.2)
	_place(queen, Vector3(2.4, 0, -2.6), -0.2)
	_place(prince, Vector3(-0.45, 0, 0.6), 0.1)
	_place(sister, Vector3(0.5, 0, 0.35), -0.35)
	_shot(Vector3(0.9, 1.25, 3.4), Vector3(0.05, 1.2, 0.5), Vector3(0.6, 1.25, 3.0), Vector3(0.05, 1.2, 0.5), 2.4, 42)
	_focus(2.7)
	if await _line("s_nervous", "“Brother?”", 0.0): return
	# and at their head
	_focus(0.0)
	varkhul.visible = true
	_march(varkhul, RIFT + Vector3(0, 0, -0.6), Vector3(0, 0, 6.6), 4.2, "Walking_A", 0.62)
	for p in [king, queen, prince, sister]:
		p.visible = false
	_shot(Vector3(1.5, 0.5, 3.6), Vector3(0, 2.6, 12.5), Vector3(0.9, 0.4, 2.2), Vector3(0, 3.3, 7.0), 4.7, 54)
	for i in 5:
		_cue(0.3 + i * 0.82, func():
			Sfx.play("slam")
			_shake = 0.9
			Fx.dust(varkhul.position, 8, 1.0, 2.0))
	if await _line("n10", "And at their head walked Varkhul, the Hollow King.", 0.2): return
	for p in [king, queen, prince, sister]:
		p.visible = true

## 5. The castle falls.
func _siege() -> void:
	stage.burn()
	stage.shadow_reach(90.0)
	_shot(Vector3(-5.5, 1.5, 15.5), Vector3(-24, 11, 3), Vector3(-7.0, 1.3, 14.0), Vector3(-23, 7, 3), 3.2, 58)
	Sfx.play("boss_rumble")
	stage.topple()
	_cue(0.9, func():
		_shake = 1.8
		Sfx.play("quake"))
	_cue(1.9, func():
		_shake = 2.2
		Sfx.play("slam"))
	if await _line("n11", "The walls fell.", 1.2): return
	_shot(Vector3(13, 3.0, 19.5), Vector3(-1, 17, -20), Vector3(9.5, 2.0, 16.5), Vector3(0, 20, -24), 3.0, 60)
	stage.lightning(Vector3(0, 70, -60), cam.position)
	Sfx.play("thunder_strike")
	if await _line("n12", "The bells fell silent.", 0.7): return
	# the prince cuts one down, but there are too many
	var foe := StoryCast.skeleton("Minion", "Skeleton_Blade")
	add_child(foe)
	foe.add_to_group("dead")
	_place(foe, Vector3(-2.2, 0, 4.2), PI)
	StoryCast.play(foe, "1H_Melee_Attack_Chop", 0.0, 0.7)
	_place(prince, Vector3(-2.2, 0, 2.5), 0.0)
	StoryCast.play(prince, "1H_Melee_Attack_Slice_Horizontal", 0.05, 1.15)
	_shot(Vector3(1.0, 1.1, 4.2), Vector3(-2.2, 1.15, 3.4), Vector3(0.5, 0.9, 4.5), Vector3(-2.2, 1.0, 3.6), 1.9, 46)
	_focus(3.2)
	Sfx.play("swing")
	if await _hold(0.42): return
	Sfx.play("hit_heavy")
	_shake = 0.9
	Fx.sparks(foe.position + Vector3(0, 1.1, 0), Color(1.0, 0.8, 0.45), 18, 5.0, 0.14)
	Fx.slow_mo(0.35, 0.35)
	StoryCast.play(foe, "Death_A", 0.05, 1.2)
	if await _hold(1.35): return

## 6. The king and queen. What happens to them is never shown.
func _last_stand() -> void:
	var flank := 0
	for s in get_tree().get_nodes_in_group("dead"):
		if flank >= 8:
			s.visible = false
			continue
		var side := -1.0 if flank % 2 == 0 else 1.0
		_place(s, Vector3((2.7 + (flank / 2) * 1.25) * side, 0, 5.4 + (flank / 2) * 0.9), PI + 0.35 * side)
		StoryCast.play(s, "Idle_Combat", 0.0)
		flank += 1
	_place(varkhul, Vector3(0, 0, 7.2), PI)
	StoryCast.play(varkhul, "Idle_Combat", 0.0, 0.6)
	_place(king, Vector3(-0.9, 0, 1.2), 0.0)
	_place(queen, Vector3(0.9, 0, 1.0), 0.0)
	_place(prince, Vector3(-0.75, 0, -2.2), 0.05)
	_place(sister, Vector3(0.7, 0, -2.3), -0.05)
	StoryCast.play(king, "Idle", 0.0)
	StoryCast.play(queen, "Unarmed_Idle", 0.0)
	StoryCast.play(prince, "Idle", 0.0)
	StoryCast.play(sister, "Idle", 0.0)
	_focus(0.0)
	_shot(Vector3(0.5, 2.9, -8.6), Vector3(0, 2.1, 6), Vector3(0.1, 1.9, -5.6), Vector3(0, 2.3, 6), 6.2, 48)
	if await _line("n13", "And the king and queen stood alone, between the darkness and their children.", 0.2): return
	_shot(Vector3(0.7, 0.7, 2.6), Vector3(0, 3.2, 7.2), Vector3(0.5, 0.7, 3.3), Vector3(0, 3.5, 7.2), 3.6, 50)
	if await _line("v_kneel", "“Kneel… or be broken.”", 0.2): return
	# they raise their blades
	StoryCast.play(king, "2H_Melee_Idle", 0.35)
	StoryCast.play(queen, "Blocking", 0.35)
	_shot(Vector3(1.8, 0.9, 4.3), Vector3(-0.05, 1.45, 0.8), Vector3(1.2, 0.95, 3.8), Vector3(-0.05, 1.5, 0.8), 2.6, 44)
	_focus(3.2)
	if await _line("n14", "They did not run.", 0.7): return
	StoryCast.play(varkhul, "1H_Melee_Attack_Chop", 0.15, 0.55)
	Sfx.play("boss_roar")
	king.visible = false
	queen.visible = false
	_focus(0.0)
	_shot(Vector3(0.5, 0.7, 2.0), Vector3(0, 3.0, 7.2), Vector3(0.4, 0.6, 2.9), Vector3(0, 3.6, 7.2), 1.1, 62)
	if await _hold(0.95): return
	# black, on the swing
	_fade_to(1.0, 0.0)
	Sfx.play("swing_heavy")
	if await _hold(0.22): return
	Sfx.play("hit_heavy")
	_music("")
	for n in [prince, sister, varkhul]:
		n.visible = false
	for s in get_tree().get_nodes_in_group("dead"):
		s.visible = false
	if await _hold(1.1): return
	# the king's crown, alone on the stones
	var fallen := Node3D.new()
	fallen.name = "FallenCrown"
	add_child(fallen)
	fallen.position = Vector3(-0.4, 0.17, 1.6)
	var c := StoryCast.crown(fallen, 0.40, 0.22, 0.0)
	Toon.apply(c, "hero")
	fallen.rotation = Vector3(0.42, 0.2, 0.0)
	_shot(Vector3(0.9, 0.55, 4.1), Vector3(-0.35, 0.22, 1.6), Vector3(0.45, 0.45, 3.4), Vector3(-0.35, 0.2, 1.6), 5.2, 34)
	_focus(2.0)
	_fade_to(0.0, 1.4)
	create_tween().tween_property(fallen, "rotation:y", 1.3, 2.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if await _line("n15", "They gave their lives, so that their children might live.", 0.8): return
	fallen.queue_free()

## 7. What he came for.
func _taken() -> void:
	_music("combat")
	for n in [prince, sister, varkhul]:
		n.visible = true
	_place(sister, Vector3(0.4, 0, -1.4), 0.0)
	StoryCast.play(sister, "Walking_Backwards", 0.1, 0.5)
	create_tween().tween_property(sister, "position:z", -2.6, 4.0)
	_place(varkhul, Vector3(0.3, 0, 4.6), PI)
	_march(varkhul, Vector3(0.3, 0, 4.6), Vector3(0.3, 0, 1.2), 3.4, "Walking_A", 0.5)
	_place(prince, Vector3(-2.7, 0, -2.0), 0.35)
	StoryCast.play(prince, "2H_Melee_Idle", 0.0)
	_focus(0.0)
	_shot(Vector3(-0.7, 1.0, -5.6), Vector3(0.3, 2.6, 3.0), Vector3(-0.5, 1.0, -4.8), Vector3(0.3, 2.9, 1.6), 3.4, 50)
	_speak("n16", "But Varkhul had not come for a throne. He had come for the light.")
	if await _hold(3.1): return
	StoryCast.play(sister, "Idle", 0.2, 0.5)
	gem_light.light_energy = 0.14
	_shot(Vector3(0.75, 0.95, -0.6), Vector3(0.42, 0.88, -2.3), Vector3(0.62, 0.9, -1.2), Vector3(0.42, 0.84, -2.3), 2.5, 36)
	_focus(1.2)
	if await _hold(2.45): return
	# he carries her to the rift; the prince runs
	_focus(0.0)
	carried = StoryCast.bone_of(varkhul, "handslot.l")
	StoryCast.play(sister, "Jump_Idle", 0.1, 1.8)
	_face(sister, PI)
	_march(varkhul, Vector3(0.4, 0, 3.4), Vector3(0.2, 0, 11.2), 6.6, "Walking_A", 0.75)
	_place(prince, Vector3(-1.4, 0, -6.0), 0.0)
	_march(prince, prince.position, Vector3(0.9, 0, 8.2), 6.4, "Running_A", 1.1)
	_shot(Vector3(-3.2, 1.3, -7.6), Vector3(0.5, 2.0, 5.0), Vector3(-2.4, 1.6, 0.4), Vector3(0.7, 2.0, 9.0), 4.3, 52)
	if await _line("s_help", "“Brother! Help me!”", 0.1): return
	if await _line("p_no", "“No! Let her go!”", 0.0): return
	# hands reach, and slip
	_shot(Vector3(5.3, 1.1, 6.3), Vector3(0.5, 1.7, 9.8), Vector3(4.5, 1.0, 6.7), Vector3(0.5, 1.5, 10.2), 2.6, 58)
	_speak("s_brother", "“BROTHER!”")
	if await _hold(1.2): return
	StoryCast.play(prince, "1H_Melee_Attack_Stab", 0.1, 0.6)
	Fx.slow_mo(0.6, 0.4)
	var p := StoryCast.pendant(1.15)
	add_child(p)
	p.name = "Pendant"
	p.global_position = sister.global_position + Vector3(0, 0.9, -0.5)
	gem.visible = false
	gem_light.visible = false
	var rest := Vector3(0.7, 0.10, 9.3)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(p, "position:x", rest.x, 0.9)
	tw.tween_property(p, "position:z", rest.z, 0.9)
	tw.tween_property(p, "position:y", rest.y, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "rotation", Vector3(1.4, 5.0, 0), 0.9)
	_march(varkhul, varkhul.position, RIFT + Vector3(0, 0, 0.8), 0.9, "Walking_A", 1.0)
	if await _hold(1.2): return
	_flash()
	_shake = 1.4
	Sfx.play("portal")
	Sfx.play("thunder_strike")
	carried = null
	varkhul.visible = false
	sister.visible = false
	_music("")
	prince.visible = false
	_shot(Vector3(0.0, 1.5, 4.8), Vector3(0, 3.2, 13.5), Vector3(0.0, 1.5, 5.6), Vector3(0, 3.2, 13.5), 2.4, 50)
	if await _line("n17", "And he took her.", 0.8): return

## 8. One small light in the ashes.
func _ashes() -> void:
	_shot(Vector3(1.9, 0.75, 7.2), Vector3(0.68, 0.12, 9.3), Vector3(1.25, 0.42, 8.0), Vector3(0.69, 0.11, 9.3), 5.6, 38)
	_focus(1.8)
	var l := OmniLight3D.new()
	l.light_color = Color(0.45, 0.85, 1.0)
	l.light_energy = 0.45
	l.omni_range = 1.6
	l.position.y = 0.25
	var p := get_node_or_null("Pendant") as Node3D
	if p:
		p.add_child(l)
	if await _line("n18", "All that remained was a pendant, still warm, lying in the ashes.", 0.3): return
	# the prince alone, his home burning behind him
	prince.visible = true
	StoryCast._show(prince, "1H_Sword", false)
	_place(prince, Vector3(0.6, 0, 8.4), 0.0)
	StoryCast.play(prince, "Unarmed_Idle", 0.0, 0.5)
	_focus(0.0)
	stage.shadow_reach(110.0)
	_music("explore_3")
	_shot(Vector3(2.6, 0.55, 12.9), Vector3(0.2, 6.0, -6), Vector3(1.9, 0.75, 12.0), Vector3(0.3, 4.6, -6), 5.2, 60)
	if await _line("n19", "The prince could have turned away. No one would have blamed him.", 0.5): return
	stage.shadow_reach(50.0)
	StoryCast.play(prince, "PickUp", 0.15, 0.85)
	_shot(Vector3(-1.9, 0.7, 10.9), Vector3(0.6, 0.85, 8.7), Vector3(-1.3, 1.1, 10.5), Vector3(0.6, 1.25, 8.6), 4.2, 40)
	_focus(2.9)
	if await _hold(0.7): return
	if p:
		p.reparent(StoryCast.bone_of(prince, "handslot.l"), false)
		p.transform = Transform3D(Basis().scaled(Vector3.ONE * 1.3), Vector3(0, 0.1, 0.15))
		Sfx.play("pickup")
	if await _hold(0.8): return
	StoryCast.play(prince, "Unarmed_Idle", 0.3, 0.6)
	if await _line("p_holdon", "“Hold on, little sister.”", 0.15): return
	# helmet on: from here he is the hero the player controls
	StoryCast._show(prince, "Knight_Helmet")
	_shot(Vector3(0.75, 1.25, 11.1), Vector3(0.6, 1.5, 8.4), Vector3(0.68, 1.35, 10.5), Vector3(0.6, 1.55, 8.4), 2.2, 38)
	_focus(2.4)
	if await _line("p_coming", "“I am coming for you.”", 0.7): return

## 9. Instead, he picked up his sword.
func _leap() -> void:
	_music("boss")
	_focus(0.0)
	_speak("n20", "Instead, he picked up his sword… and he ran into the dark.")
	StoryCast._show(prince, "1H_Sword")
	_place(prince, Vector3(0, 0, 2.0), 0.0)
	StoryCast.play(prince, "2H_Melee_Idle", 0.3)
	Sfx.play("parry")
	_shot(Vector3(1.5, 0.5, 4.6), Vector3(0.0, 1.5, 1.8), Vector3(0.9, 0.6, 4.2), Vector3(0.0, 1.65, 1.8), 2.9, 46)
	if await _hold(2.7): return
	stage.close_rift(0.6, 2.4)
	Sfx.play("boss_rumble")
	_place(prince, Vector3(0, 0, -2.5), 0.0)
	_march(prince, prince.position, Vector3(0, 0, 10.2), 2.2, "Running_A", 1.35)
	_shot(Vector3(-2.2, 0.8, -5.0), Vector3(0, 1.9, 9.0), Vector3(-1.2, 1.1, 5.6), Vector3(0, 2.3, 13.5), 2.5, 62)
	stage.lightning(Vector3(16, 10, 60), cam.position)
	if await _hold(2.2): return
	StoryCast.play(prince, "Jump_Start", 0.05, 1.6)
	Sfx.play("dodge")
	Fx.slow_mo(0.8, 0.3)
	var tw := create_tween().set_parallel(true)
	prince.set_meta("walk", tw)
	tw.tween_property(prince, "position:z", RIFT.z + 0.2, 0.6)
	tw.tween_property(prince, "position:y", 1.6, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if await _hold(1.1): return
	_flash(0.5)
	Sfx.play("portal")
	Sfx.play("thunder_strike")

## 10. Falling between worlds, toward a light.
func _fall() -> void:
	(prince.get_meta("walk") as Tween).kill()
	stage.land.visible = false
	stage.rift.visible = false
	varkhul.visible = false
	var tunnel := Node3D.new()
	add_child(tunnel)
	tunnel.position = Vector3(0, 200, 0)
	for i in 2:
		var cm := CylinderMesh.new()
		cm.top_radius = 5.0 + i * 1.6
		cm.bottom_radius = 2.2 + i
		cm.height = 60.0
		cm.cap_top = false
		cm.cap_bottom = false
		var mi := MeshInstance3D.new()
		var m := ShaderMaterial.new()
		m.shader = load("res://shaders/story_fall.gdshader")
		m.set_shader_parameter("color", [VIOLET, Color(0.35, 0.55, 1.0)][i])
		m.set_shader_parameter("speed", 1.0 + i * 0.6)
		mi.mesh = cm
		mi.material_override = m
		tunnel.add_child(mi)
	stage.env.background_mode = Environment.BG_COLOR
	stage.env.background_color = Color(0.05, 0.02, 0.12)
	stage.env.fog_enabled = false
	stage.env.ambient_light_energy = 0.7
	stage.sun.light_energy = 1.6
	prince.position = tunnel.position
	prince.rotation = Vector3(-0.35, 0.4, 0.0)
	StoryCast.play(prince, "Jump_Idle", 0.0, 1.4)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(prince, "rotation", Vector3(0.3, TAU + 0.2, 0.25), 2.6)
	tw.tween_property(prince, "position:y", 198.6, 2.6)
	_shot(Vector3(0.4, 205.2, 2.4), Vector3(0, 200.6, 0), Vector3(-0.3, 206.4, 1.4), Vector3(0, 198.0, 0), 2.6, 62)
	if await _hold(1.9): return
	fade.color = Color(1, 0.97, 0.9, fade.color.a)
	_fade_to(1.0, 0.7)
	Sfx.play("power")
	if await _hold(0.75): return

## On to the menu. After a full viewing the prince drops out of a rift into it.
func _leave(finished: bool) -> void:
	if _done:
		return
	_done = true
	carried = null
	Save.set_value("story_seen", true)
	GameScript.arrive_from_story = finished
	Fx.reset_time()
	_say("", 0.0)
	_speaker.stop()
	skip_btn.visible = false
	var tw := create_tween()
	if not finished:
		_music("")
		tw.tween_property(fade, "color", Color(0, 0, 0, 1), 0.3)
	else:
		tw.tween_property(fade, "color", Color(0.03, 0.02, 0.06, 1), 0.45)
	tw.tween_property(loading, "modulate:a", 1.0, 0.15)
	await tw.finished
	# let the loading text reach the screen before the level build holds the frame
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().change_scene_to_file(MAIN)

# ---------------- direction helpers ----------------

## Waits; true means the viewer skipped and the scene must stop.
func _hold(s: float) -> bool:
	await get_tree().create_timer(s, true, false, true).timeout
	return _done

func _cue(after: float, what: Callable) -> void:
	get_tree().create_timer(after, true, false, true).timeout.connect(func():
		if not _done:
			what.call())

## Starts a voice line with its caption and dips the music under it. Returns its length.
func _speak(id: String, text: String) -> float:
	var len := 2.5
	var path := VOICE + id + ".mp3"
	if ResourceLoader.exists(path):
		var st: AudioStream = load(path)
		len = st.get_length()
		if not Sfx.muted:
			_speaker.stream = st
			_speaker.volume_db = 0.5
			_speaker.play()
			var bus := AudioServer.get_bus_index("Music")
			if _duck_tw:
				_duck_tw.kill()
			_duck_tw = create_tween()
			var set_db := func(v: float): AudioServer.set_bus_volume_db(bus, v)
			_duck_tw.tween_method(set_db, AudioServer.get_bus_volume_db(bus), _music_db - 12.0, 0.3)
			_duck_tw.tween_interval(maxf(0.1, len - 0.2))
			_duck_tw.tween_method(set_db, _music_db - 12.0, _music_db, 0.9)
	_say(text, len + 0.2)
	return len

func _line(id: String, text: String, tail := 0.2) -> bool:
	return await _hold(_speak(id, text) + tail)

func _music(track: String) -> void:
	if not Sfx.muted:
		Music.play(track)

## Camera move from a to b, starting with a hard cut. Films drift at a steady pace, so the
## move is linear and the next cut comes before it would stop.
func _shot(a: Vector3, la: Vector3, b: Vector3, lb: Vector3, time: float, fov := 50.0) -> void:
	if _cam_tw:
		_cam_tw.kill()
	_from = a
	_look = la
	cam.fov = fov
	# cut on this very frame, or the actors would move before the camera does
	cam.position = a
	cam.look_at(la)
	_cam_tw = create_tween().set_parallel(true)
	_cam_tw.tween_property(self, "_from", b, time)
	_cam_tw.tween_property(self, "_look", lb, time)

## Pull focus to `dist` metres with a soft background; 0 = everything sharp.
func _focus(dist: float) -> void:
	var at := cam.attributes as CameraAttributesPractical
	if at == null:
		return
	at.dof_blur_far_enabled = dist > 0.0
	at.dof_blur_far_distance = dist + 1.4
	at.dof_blur_far_transition = 5.0
	at.dof_blur_amount = 0.09

func _stop(n: Node3D) -> void:
	if n.has_meta("walk"):
		var old: Tween = n.get_meta("walk")
		if old and old.is_valid():
			old.kill()

func _place(n: Node3D, pos: Vector3, yaw := 0.0) -> void:
	_stop(n)
	n.position = pos
	n.rotation = Vector3(0, yaw, 0)

func _face(n: Node3D, yaw: float) -> void:
	n.rotation.y = yaw

## Walk or run a character from a to b, facing the way it travels.
func _march(n: Node3D, a: Vector3, b: Vector3, time: float, clip: String, rate := 1.0) -> void:
	_stop(n)
	n.position = a
	n.rotation.y = atan2(b.x - a.x, b.z - a.z)
	StoryCast.play(n, clip, 0.1, rate)
	var tw := create_tween()
	n.set_meta("walk", tw)
	tw.tween_property(n, "position", b, time)
	tw.tween_callback(func(): StoryCast.play(n, "Idle_Combat" if n.is_in_group("dead") else "Idle", 0.25))

## He lets her win.
func _chase(time: float) -> void:
	StoryCast.play(sister, "Running_A", 0.0, 1.1)
	StoryCast.play(prince, "Running_A", 0.0, 1.0)
	for pair in [[sister, 0.0], [prince, -0.75]]:
		var n: Node3D = pair[0]
		_stop(n)
		var tw := create_tween()
		n.set_meta("walk", tw)
		tw.tween_method(func(a: float):
			n.position = Vector3(sin(a) * 3.4, 0, cos(a) * 3.4 + 1.6)
			n.rotation.y = a + PI * 0.5, 4.2 + pair[1], 4.2 + pair[1] + 5.4, time)

func _say(text: String, hold: float) -> void:
	if _cap_tw:
		_cap_tw.kill()
	caption.text = _balance(text)
	caption.modulate.a = 0.0
	if text == "":
		return
	_cap_tw = create_tween()
	_cap_tw.tween_property(caption, "modulate:a", 1.0, 0.35)
	_cap_tw.tween_interval(maxf(0.1, hold - 0.7))
	_cap_tw.tween_property(caption, "modulate:a", 0.0, 0.35)

## Two even lines instead of one long line and an orphan.
func _balance(text: String) -> String:
	if text.length() < 66:
		return text
	var mid := text.length() / 2
	var best := -1
	for i in text.length():
		if text[i] == " " and (best < 0 or absi(i - mid) < absi(best - mid)):
			best = i
	return text.substr(0, best) + "\n" + text.substr(best + 1)

func _fade_to(a: float, time: float) -> void:
	if time <= 0.0:
		fade.color = Color(0, 0, 0, a)
		return
	create_tween().tween_property(fade, "color:a", a, time)

func _flash(time := 0.35) -> void:
	fade.color = Color(0.9, 0.82, 1.0, 0.85)
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 0.0, time)
	tw.tween_callback(func(): fade.color = Color(0, 0, 0, 0))

# ---------------- the cast and the frame ----------------

var _kept: Array = []
func _build_cast() -> void:
	# held in memory so the army's entrance never waits on the disk
	for k in ["Minion", "Rogue", "Warrior", "Mage"]:
		_kept.append(load("res://assets/characters/Skeleton_%s.glb" % k))
	for w in ["Skeleton_Blade", "Skeleton_Axe", "Skeleton_Staff"]:
		_kept.append(load("res://assets/weapons/%s.gltf" % w))
	prince = StoryCast.prince()
	sister = StoryCast.princess()
	king = StoryCast.king()
	queen = StoryCast.queen()
	var spots := {prince: Vector3(-0.8, 0, 1.2), sister: Vector3(0.8, 0, 1.2), king: Vector3(-1.2, 0, -0.7), queen: Vector3(1.1, 0, -0.7)}
	for n in spots:
		add_child(n)
		n.position = spots[n]
		StoryCast.play(n, "Idle", 0.0, randf_range(0.9, 1.1))
	var p := StoryCast.pendant(1.5)
	StoryCast.bone_of(sister, "chest").add_child(p)
	p.position = Vector3(0, 0.10, 0.36)
	gem = p
	gem_light = OmniLight3D.new()
	gem_light.light_color = Color(0.45, 0.85, 1.0)
	gem_light.omni_range = 1.6
	gem_light.light_energy = 0.10
	gem_light.position = Vector3(0, 0.14, 0.62)
	p.get_parent().add_child(gem_light)

func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Cinzel", "Trajan Pro", "Georgia", "Noto Serif", "serif"])
	serif.font_weight = 700
	# film finish: vignette, fine grain, a trace of lens fringe
	post = ColorRect.new()
	post.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var pm := ShaderMaterial.new()
	pm.shader = load("res://shaders/post_lite.gdshader" if Settings.mobile or Settings.is_lite() else "res://shaders/post.gdshader")
	pm.set_shader_parameter("vignette", 0.34)
	pm.set_shader_parameter("grain", 0.03)
	pm.set_shader_parameter("aberration", 0.0011)
	pm.set_shader_parameter("sharpen", 0.12)
	post.material = pm
	ui.add_child(post)
	post.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade = ColorRect.new()
	fade.color = Color(0, 0, 0, 1)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(fade)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for top in [true, false]:
		var bar := ColorRect.new()
		bar.color = Color.BLACK
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.anchor_right = 1.0
		bar.anchor_top = 0.0 if top else 1.0
		bar.anchor_bottom = bar.anchor_top
		ui.add_child(bar)
		bars.append(bar)
	caption = _text(serif, 28, Color(1.0, 0.95, 0.84))
	caption.anchor_left = 0.05
	caption.anchor_right = 0.95
	caption.anchor_top = 1.0
	caption.anchor_bottom = 1.0
	caption.offset_top = -190.0
	caption.offset_bottom = -98.0
	caption.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	loading = _text(serif, 26, Color(1.0, 0.86, 0.55))
	loading.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	loading.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	loading.text = "Entering the realm…"
	skip_btn = Button.new()
	skip_btn.text = "Skip  »"
	skip_btn.flat = true
	skip_btn.focus_mode = Control.FOCUS_NONE
	skip_btn.add_theme_font_size_override("font_size", 24)
	skip_btn.anchor_left = 1.0
	skip_btn.anchor_right = 1.0
	skip_btn.offset_left = -190.0
	skip_btn.offset_right = -40.0
	skip_btn.offset_top = 8.0
	skip_btn.offset_bottom = 76.0
	skip_btn.pressed.connect(func(): _leave(false))
	ui.add_child(skip_btn)

func _text(f: Font, size: int, c: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75))
	l.add_theme_constant_override("outline_size", 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.modulate.a = 0.0
	ui.add_child(l)
	return l
