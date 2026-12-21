extends Node
## Background music. Watches the game and crossfades between tracks in res://assets/music/:
##   menu, explore_1..4 (one per biome, falls back to explore), combat, boss.
## Missing files are simply skipped, so the game stays playable without them.
## Music and sound effects play on their own buses ("Music", "SFX") with saved volumes.

const DIR := "res://assets/music/"
const FADE := 1.6
const COMBAT_HOLD := 5.0      # seconds of calm before combat music lets go

var volume := 0.8             # 0..1, Settings › Sound
var sfx_volume := 1.0
var _a: AudioStreamPlayer
var _b: AudioStreamPlayer
var _current := ""
var _streams := {}
var _combat_t := 0.0
var _next_check := 0
var hold := false            # a cutscene is steering the music itself

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus("Music")
	_ensure_bus("SFX")
	volume = float(Save.get_value("music_volume", 0.8))
	sfx_volume = float(Save.get_value("sfx_volume", 1.0))
	_apply_volumes()
	_a = _player()
	_b = _player()

func _player() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = "Music"
	p.volume_db = -80.0
	add_child(p)
	return p

func _ensure_bus(n: String) -> void:
	if AudioServer.get_bus_index(n) >= 0:
		return
	AudioServer.add_bus()
	var i := AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, n)
	AudioServer.set_bus_send(i, "Master")

func set_volumes(music: float, sfx: float) -> void:
	volume = music
	sfx_volume = sfx
	Save.set_value("music_volume", music)
	Save.set_value("sfx_volume", sfx)
	_apply_volumes()

func _apply_volumes() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(max(volume, 0.0001)) - 4.0)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(max(sfx_volume, 0.0001)))

func _stream(name: String) -> AudioStream:
	if _streams.has(name):
		return _streams[name]
	var s: AudioStream = null
	for ext in ["ogg", "mp3", "wav"]:
		if ResourceLoader.exists(DIR + name + "." + ext):
			s = load(DIR + name + "." + ext)
			break
	if s is AudioStreamMP3:
		(s as AudioStreamMP3).loop = true
	elif s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	_streams[name] = s
	return s

## Switch to `name` with a crossfade ("" fades to silence).
func play(name: String) -> void:
	if name == _current:
		return
	var s: AudioStream = _stream(name) if name != "" else null
	if name != "" and s == null:
		return
	_current = name
	if OS.get_environment("RS_SMOKE") != "":
		print("MUSIC -> ", name if name != "" else "(silence)")
	var out := _a if _a.playing and _a.volume_db > -40.0 else _b
	var inn := _b if out == _a else _a
	var tw := create_tween()
	tw.set_parallel(true)
	if out.playing:
		tw.tween_property(out, "volume_db", -80.0, FADE)
	if s:
		inn.stream = s
		inn.volume_db = -40.0
		inn.play()
		tw.tween_property(inn, "volume_db", 0.0, FADE * 0.8)
	tw.chain().tween_callback(func():
		if out.volume_db <= -79.0:
			out.stop())

func _process(_delta: float) -> void:
	# real time, not game time: hit-stop and slow motion must not stall the music logic
	var now := Time.get_ticks_msec()
	if now < _next_check:
		return
	_next_check = now + 400
	var game := get_tree().current_scene
	if game == null or not ("mode" in game) or hold:
		return
	if Sfx.muted:
		play("")
		return
	if game.mode == "menu":
		play("menu")
		return
	var p = game.player
	if p == null or not p.alive:
		play("")
		return
	if game.boss_fight:
		_pick(["boss", "combat"])
		return
	var fighting := false
	for e in game.enemies:
		if is_instance_valid(e) and e.alive and e.aggro and e.global_position.distance_to(p.global_position) < 22.0:
			fighting = true
			break
	if fighting:
		_combat_t = COMBAT_HOLD
	else:
		_combat_t -= 0.4
	if _combat_t > 0.0:
		_pick(["combat"])
	else:
		var idx: int = Terrain.biome.get("music", Terrain.BIOMES.find(Terrain.biome) + 1)
		_pick(["explore_%d" % idx, "explore"])

func _pick(names: Array) -> void:
	for n in names:
		if _stream(n) != null:
			play(n)
			return
