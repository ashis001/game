extends Node

const SAMPLE_RATE := 22050

var _players: Array[AudioStreamPlayer] = []
var _idx := 0
var _amb_player: AudioStreamPlayer
var _muted := false

var _snd_rifle: AudioStreamWAV
var _snd_pistol: AudioStreamWAV
var _snd_shotgun: AudioStreamWAV
var _snd_reload: AudioStreamWAV
var _snd_hit: AudioStreamWAV
var _snd_loot: AudioStreamWAV
var _snd_horn: AudioStreamWAV
var _snd_ui: AudioStreamWAV
var _snd_amb: AudioStreamWAV
var _snd_growl: AudioStreamWAV
var _snd_explosion: AudioStreamWAV
var _snd_stinger: AudioStreamWAV


func _ready() -> void:
	_setup_buses()
	for i in 12:
		var p := AudioStreamPlayer.new()
		p.max_polyphony = 4
		p.bus = &"SFX"
		add_child(p)
		_players.append(p)

	_snd_rifle = _gunshot(0.09, 260.0, 75.0, 0.45)
	_snd_pistol = _gunshot(0.07, 340.0, 110.0, 0.38)
	_snd_shotgun = _gunshot(0.16, 180.0, 45.0, 0.55)
	_snd_reload = _chirp(0.08, 720.0, 1080.0, 0.32)
	_snd_hit = _gunshot(0.06, 190.0, 60.0, 0.32)
	_snd_loot = _arpeggio([523.25, 659.25, 783.99], 0.045, 0.38)
	_snd_horn = _arpeggio([146.83, 185.00, 220.00], 0.04, 0.45)
	_snd_ui = _chirp(0.045, 580.0, 820.0, 0.25)
	_snd_growl = _chirp(0.28, 130.0, 75.0, 0.36)
	_snd_explosion = _gunshot(0.35, 95.0, 32.0, 0.65)
	_snd_stinger = _arpeggio([220.0, 261.63, 329.63, 440.0], 0.085, 0.42)
	_snd_amb = _make_ambient()

	_amb_player = AudioStreamPlayer.new()
	_amb_player.bus = &"Ambience"
	_amb_player.stream = _snd_amb
	_amb_player.volume_db = -14.0
	add_child(_amb_player)
	_amb_player.play()


func _setup_buses() -> void:
	for bus_name in [&"SFX", &"Ambience", &"UI"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, &"Master")


func set_bus_volume(bus_name: StringName, slider01: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	var gain := clampf(slider01, 0.0, 1.0)
	AudioServer.set_bus_mute(idx, gain <= 0.0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(gain * gain, 0.0001)))


func set_muted(m: bool) -> void:
	_muted = m
	_amb_player.stream_paused = m


func is_muted() -> bool:
	return _muted


func play_weapon(weapon_idx: int) -> void:
	match weapon_idx:
		0: _play(_snd_rifle, randf_range(0.95, 1.05), -4.0)
		1: _play(_snd_pistol, randf_range(0.95, 1.05), -5.0)
		_: _play(_snd_shotgun, randf_range(0.94, 1.04), -2.5)


func play_reload() -> void:
	_play(_snd_reload, 1.0, -5.0)


func play_hit() -> void:
	_play(_snd_hit, randf_range(0.9, 1.1), -6.0)


func play_loot() -> void:
	_play(_snd_loot, 1.0, -3.0)


func play_train_horn() -> void:
	_play(_snd_horn, 1.0, -2.0)


func play_ui() -> void:
	_play(_snd_ui, 1.0, -7.0)


func play_zombie_growl() -> void:
	_play(_snd_growl, randf_range(0.85, 1.15), -7.0)


func play_explosion() -> void:
	_play(_snd_explosion, randf_range(0.92, 1.08), -1.5)


func play_wave_stinger() -> void:
	_play(_snd_stinger, 1.0, -3.5)


func play_boss_horn() -> void:
	_play(_snd_horn, 0.68, -1.0)


func _play(s: AudioStreamWAV, pitch: float, db: float) -> void:
	if _muted or s == null:
		return
	var p := _players[_idx]
	_idx = (_idx + 1) % _players.size()
	p.stream = s
	p.pitch_scale = pitch
	p.volume_db = db
	p.play()


func _gunshot(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	var ph := 0.0
	for i in n:
		var t := float(i) / float(n)
		ph += TAU * lerpf(f0, f1, sqrt(t)) / float(SAMPLE_RATE)
		var env := pow(1.0 - t, 2.2)
		var s := sin(ph) * 0.55 + rng.randf_range(-1.0, 1.0) * 0.45
		data.encode_s16(i * 2, int(clampf(s * env * amp, -1.0, 1.0) * 32767.0))
	return _pack(data, false)


func _chirp(dur: float, f0: float, f1: float, amp: float) -> AudioStreamWAV:
	var n := int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var ph := 0.0
	for i in n:
		var t := float(i) / float(n)
		ph += TAU * lerpf(f0, f1, t) / float(SAMPLE_RATE)
		var env := sin(t * PI)
		data.encode_s16(i * 2, int(clampf(sin(ph) * env * amp, -1.0, 1.0) * 32767.0))
	return _pack(data, false)


func _arpeggio(notes: Array, step_sec: float, amp: float) -> AudioStreamWAV:
	var step := int(SAMPLE_RATE * step_sec)
	var tail := int(SAMPLE_RATE * 0.18)
	var total := step * notes.size() + tail
	var data := PackedByteArray()
	data.resize(total * 2)
	for ni in notes.size():
		var start := ni * step
		var f := float(notes[ni])
		for i in (step + tail):
			var idx := start + i
			if idx >= total:
				break
			var t := float(i) / float(step + tail)
			var env := pow(1.0 - t, 1.5) * minf(t * 25.0, 1.0)
			var v := sin(TAU * f * float(i) / float(SAMPLE_RATE)) * env * amp
			var cur := data.decode_s16(idx * 2)
			data.encode_s16(idx * 2, clampi(cur + int(v * 32767.0), -32767, 32767))
	return _pack(data, false)


func _make_ambient() -> AudioStreamWAV:
	var dur := 6.0
	var n := int(SAMPLE_RATE * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / float(SAMPLE_RATE)
		var s := sin(TAU * 65.4 * t) * 0.12 + sin(TAU * 98.0 * t) * 0.08
		data.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 32767.0))
	return _pack(data, true)


func _pack(data: PackedByteArray, looping: bool) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = SAMPLE_RATE
	w.data = data
	if looping:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = data.size() / 2
	return w
