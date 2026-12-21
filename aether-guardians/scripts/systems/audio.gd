extends Node
## AudioManager: pooled one-shot players (2D and positional), music with cross-fade, per-sound rate limiting.

const SOUNDS := ["bolt", "bolt_small", "missile", "explosion", "explosion_big", "lightning", "thunder", "disc", "disc_hit", "web", "beam",
	"charge", "hit_metal", "hit_flesh", "die_robot", "die_alien", "spire_hit", "deploy", "ult", "grenade", "enemy_shot", "roar",
	"click", "confirm", "deny", "coin", "wave", "warning", "victory", "defeat"]

var _streams := {}
var _pool: Array[AudioStreamPlayer] = []
var _pool3d: Array[AudioStreamPlayer3D] = []
var _last := {}
var _music: AudioStreamPlayer
var _music_name := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for s in SOUNDS:
		_streams[s] = load("res://assets/audio/%s.wav" % s)
	for i in 12:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	for i in 16:
		var p3 := AudioStreamPlayer3D.new()
		p3.unit_size = 22.0
		p3.max_distance = 140.0
		p3.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(p3)
		_pool3d.append(p3)
	_music = AudioStreamPlayer.new()
	add_child(_music)

func _sfx_db() -> float:
	return linear_to_db(max(0.001, float(Save.setting("sfx"))))

func play(name: String, vol_db := 0.0, pitch := 1.0, min_gap := 0.04) -> void:
	if not _streams.has(name):
		return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(name, -10000)) < int(min_gap * 1000.0):
		return
	_last[name] = now
	for p in _pool:
		if not p.playing:
			p.stream = _streams[name]
			p.volume_db = vol_db + _sfx_db()
			p.pitch_scale = pitch * randf_range(0.95, 1.05)
			p.play()
			return

func play_at(name: String, pos: Vector3, vol_db := 0.0, pitch := 1.0, min_gap := 0.05) -> void:
	if not _streams.has(name):
		return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(name, -10000)) < int(min_gap * 1000.0):
		return
	_last[name] = now
	for p in _pool3d:
		if not p.playing:
			p.stream = _streams[name]
			p.global_position = pos
			p.volume_db = vol_db + _sfx_db() + 6.0
			p.pitch_scale = pitch * randf_range(0.93, 1.07)
			p.play()
			return

func music(name: String) -> void:
	if name == _music_name:
		return
	_music_name = name
	var s: AudioStreamWAV = load("res://assets/audio/%s.wav" % name)
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_begin = 0
	s.loop_end = int(s.get_length() * s.mix_rate)
	var target := linear_to_db(max(0.001, float(Save.setting("music")) * 0.8))
	var tw := create_tween()
	tw.tween_property(_music, "volume_db", -40.0, 0.4)
	tw.tween_callback(func():
		_music.stream = s
		_music.play())
	tw.tween_property(_music, "volume_db", target, 0.8)

func refresh_volume() -> void:
	_music.volume_db = linear_to_db(max(0.001, float(Save.setting("music")) * 0.8))
