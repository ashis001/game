extends Node

const SAMPLE_RATE := 22050
const PENTATONIC_RATIOS := [1.0, 1.122, 1.26, 1.498, 1.682, 2.0, 2.245, 2.52]

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index := 0
var _music_player: AudioStreamPlayer
var _sfx_muted := false
var _music_muted := false

var _snd_pop: AudioStreamWAV
var _snd_big: AudioStreamWAV
var _snd_tier_up: AudioStreamWAV
var _snd_takedown: AudioStreamWAV
var _snd_boost: AudioStreamWAV
var _snd_tick: AudioStreamWAV
var _snd_finish: AudioStreamWAV
var _snd_click: AudioStreamWAV
var _snd_bonk: AudioStreamWAV
var _snd_dash: AudioStreamWAV
var _snd_eliminated: AudioStreamWAV
var _snd_music: AudioStreamWAV


func _ready() -> void:
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.bus = &"SFX"
		p.max_polyphony = 4
		add_child(p)
		_sfx_players.append(p)

	_music_player = AudioStreamPlayer.new()
	_music_player.bus = &"Music"
	_music_player.volume_db = -9.0
	add_child(_music_player)

	_build_sounds()
	_music_player.stream = _snd_music
	_music_player.play()


func ensure_music_started() -> void:
	if is_instance_valid(_music_player) and not _music_player.playing and not _music_muted:
		_music_player.play()


func set_muted(muted: bool) -> void:
	_sfx_muted = muted
	_music_muted = muted
	var master_idx := AudioServer.get_bus_index(&"Master")
	if master_idx != -1:
		AudioServer.set_bus_mute(master_idx, muted)


func set_sfx_muted(muted: bool) -> void:
	_sfx_muted = muted
	var idx := AudioServer.get_bus_index(&"SFX")
	if idx != -1:
		AudioServer.set_bus_mute(idx, muted)


func set_music_muted(muted: bool) -> void:
	_music_muted = muted
	var idx := AudioServer.get_bus_index(&"Music")
	if idx != -1:
		AudioServer.set_bus_mute(idx, muted)


func is_sfx_muted() -> bool:
	return _sfx_muted


func is_music_muted() -> bool:
	return _music_muted


func is_muted() -> bool:
	return _sfx_muted and _music_muted


func set_music_intensity(intense: bool) -> void:
	if not is_instance_valid(_music_player):
		return
	var target_pitch := 1.08 if intense else 1.0
	var tw := create_tween()
	tw.tween_property(_music_player, "pitch_scale", target_pitch, 0.4)


func play_swallow(combo: int, is_big: bool = false) -> void:
	var idx := clampi(combo - 1, 0, PENTATONIC_RATIOS.size() - 1)
	var pitch: float = PENTATONIC_RATIOS[idx] * randf_range(0.98, 1.02)
	if is_big:
		_play_sfx(_snd_big, clampf(pitch * 0.9, 0.85, 1.15), -1.5)
	else:
		_play_sfx(_snd_pop, pitch, -4.0)


func play_tier_up() -> void:
	_duck_music()
	_play_sfx(_snd_tier_up, 1.0, -1.0)


func play_takedown() -> void:
	_duck_music()
	_play_sfx(_snd_takedown, 1.0, 0.0)


func play_boost() -> void:
	_play_sfx(_snd_boost, 1.0, -2.0)


func play_bonk() -> void:
	_play_sfx(_snd_bonk, randf_range(0.95, 1.05), -6.0)


func play_dash() -> void:
	_play_sfx(_snd_dash, randf_range(0.96, 1.04), -3.5)


func play_eliminated() -> void:
	_play_sfx(_snd_eliminated, 1.0, -1.5)


func play_tick(urgent: bool = false) -> void:
	_play_sfx(_snd_tick, 1.15 if urgent else 1.0, -6.5)


func play_finish() -> void:
	_duck_music()
	_play_sfx(_snd_finish, 1.0, -1.0)


func play_click() -> void:
	_play_sfx(_snd_click, randf_range(0.96, 1.04), -6.0)


func _duck_music() -> void:
	if not is_instance_valid(_music_player):
		return
	var tw := create_tween()
	tw.tween_property(_music_player, "volume_db", -15.0, 0.08)
	tw.tween_interval(0.35)
	tw.tween_property(_music_player, "volume_db", -9.0, 0.35)


func _play_sfx(stream: AudioStreamWAV, pitch: float = 1.0, vol_db: float = 0.0) -> void:
	if stream == null or _sfx_muted:
		return
	var p := _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	p.stream = stream
	p.pitch_scale = pitch
	p.volume_db = vol_db
	p.play()


func _build_sounds() -> void:
	_snd_pop = _make_pop_with_thump(0.11, 340.0, 780.0, 0.45)
	_snd_big = _make_big_crunch(0.26, 0.55)
	_snd_tier_up = _make_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.07, 0.45)
	_snd_takedown = _make_arpeggio([261.63, 392.0, 523.25, 783.99, 1046.5], 0.055, 0.55)
	_snd_boost = _make_arpeggio([440.0, 587.33, 880.0, 1174.66], 0.05, 0.45)
	_snd_tick = _make_chirp(0.06, 780.0, 920.0, 0.25, true)
	_snd_finish = _make_arpeggio([523.25, 659.25, 783.99, 1046.5, 1318.5], 0.09, 0.5)
	_snd_click = _make_chirp(0.045, 620.0, 920.0, 0.28, true)
	_snd_bonk = _make_chirp(0.12, 220.0, 110.0, 0.4, false)
	_snd_dash = _make_dash_whoosh(0.18, 0.42)
	_snd_eliminated = _make_arpeggio([440.0, 349.23, 261.63, 196.0], 0.075, 0.45)
	_snd_music = _make_cozy_music_loop()


func _make_pop_with_thump(duration: float, f_start: float, f_end: float, amp: float) -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	var sub_phase := 0.0
	for i in count:
		var t := float(i) / float(count)
		var freq := lerpf(f_start, f_end, sqrt(t))
		var sub_f := lerpf(140.0, 55.0, minf(t * 2.5, 1.0))
		phase += TAU * freq / float(SAMPLE_RATE)
		sub_phase += TAU * sub_f / float(SAMPLE_RATE)
		var env := sin(t * PI) * (1.0 - t * 0.35)
		var sub_env := pow(1.0 - minf(t * 2.2, 1.0), 1.5)
		var s := sin(phase) * 0.72 + sin(sub_phase) * sub_env * 0.45
		var sample := int(clampf(s * env * amp, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	return _pack_wav(data, false)


func _make_big_crunch(duration: float, amp: float) -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var sub_phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in count:
		var t := float(i) / float(count)
		var time_sec := float(i) / float(SAMPLE_RATE)
		var sub_f := lerpf(150.0, 42.0, minf(t * 2.0, 1.0))
		sub_phase += TAU * sub_f / float(SAMPLE_RATE)
		var env := pow(1.0 - t, 1.5) * minf(t * 30.0, 1.0)
		var chord := (sin(TAU * 220.0 * time_sec) + sin(TAU * 330.0 * time_sec) + sin(TAU * 523.25 * time_sec)) * 0.25
		var noise := rng.randf_range(-1.0, 1.0) * pow(1.0 - minf(t * 4.0, 1.0), 2.0) * 0.22
		var s := sin(sub_phase) * 0.55 + chord + noise
		var sample := int(clampf(s * env * amp, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	return _pack_wav(data, false)


func _make_dash_whoosh(duration: float, amp: float) -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	for i in count:
		var t := float(i) / float(count)
		var freq := lerpf(280.0, 680.0, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var env := sin(t * PI) * (1.0 - t * 0.2)
		var s := sin(phase) * 0.5 + rng.randf_range(-1.0, 1.0) * 0.3
		var sample := int(clampf(s * env * amp, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	return _pack_wav(data, false)


func _make_chirp(duration: float, f_start: float, f_end: float, amp: float, sine_only: bool) -> AudioStreamWAV:
	var count := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in count:
		var t := float(i) / float(count)
		var freq := lerpf(f_start, f_end, t)
		phase += TAU * freq / float(SAMPLE_RATE)
		var env := sin(t * PI) * (1.0 - t * 0.4)
		var s := sin(phase)
		if not sine_only:
			s = s * 0.7 + sin(phase * 2.0) * 0.3
		var sample := int(clampf(s * env * amp, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	return _pack_wav(data, false)


func _make_arpeggio(notes: Array, step_sec: float, amp: float) -> AudioStreamWAV:
	var step_samples := int(SAMPLE_RATE * step_sec)
	var tail_samples := int(SAMPLE_RATE * 0.16)
	var total := step_samples * notes.size() + tail_samples
	var data := PackedByteArray()
	data.resize(total * 2)
	for n_idx in notes.size():
		var start := n_idx * step_samples
		var note_len := step_samples + tail_samples
		var freq := float(notes[n_idx])
		for i in note_len:
			var idx := start + i
			if idx >= total:
				break
			var t := float(i) / float(note_len)
			var time_sec := float(i) / float(SAMPLE_RATE)
			var env := pow(1.0 - t, 1.5) * minf(t * 30.0, 1.0)
			var val := (sin(TAU * freq * time_sec) * 0.75 + sin(TAU * freq * 2.0 * time_sec) * 0.25) * env * amp
			var existing := data.decode_s16(idx * 2)
			var combined := clampi(existing + int(val * 32767.0), -32767, 32767)
			data.encode_s16(idx * 2, combined)
	return _pack_wav(data, false)


func _make_cozy_music_loop() -> AudioStreamWAV:
	# Calmer 16-second (~96 BPM) marimba + warm pad groove with breathing rests
	var bpm := 96.0
	var quarter := 60.0 / bpm
	var eighth := quarter * 0.5
	# 0.0 = rest for breathing room
	var melody := [
		261.63, 0.0, 329.63, 392.00, 523.25, 0.0, 392.00, 329.63,
		293.66, 0.0, 349.23, 440.00, 587.33, 0.0, 440.00, 0.0,
		220.00, 0.0, 261.63, 329.63, 440.00, 0.0, 329.63, 261.63,
		196.00, 0.0, 246.94, 293.66, 392.00, 0.0, 293.66, 0.0,
		261.63, 329.63, 392.00, 0.0, 659.25, 0.0, 523.25, 392.00,
		349.23, 0.0, 440.00, 523.25, 587.33, 0.0, 440.00, 0.0,
		329.63, 0.0, 392.00, 493.88, 523.25, 0.0, 392.00, 0.0,
		196.00, 246.94, 293.66, 392.00, 493.88, 0.0, 392.00, 0.0,
	]
	var total_sec := eighth * float(melody.size())
	var total := int(SAMPLE_RATE * total_sec)
	var data := PackedByteArray()
	data.resize(total * 2)
	var note_samples := int(SAMPLE_RATE * eighth * 1.15)
	for step_idx in melody.size():
		var freq := float(melody[step_idx])
		if freq <= 0.0:
			continue
		var start := int(float(step_idx) * eighth * float(SAMPLE_RATE))
		var bass := freq * 0.5
		for i in note_samples:
			var idx := (start + i) % total
			var t := float(i) / float(note_samples)
			var time_sec := float(i) / float(SAMPLE_RATE)
			var env := pow(1.0 - t, 2.1) * minf(t * 35.0, 1.0)
			var s := sin(TAU * freq * time_sec) * 0.11
			if step_idx % 8 == 0:
				s += sin(TAU * bass * time_sec) * 0.10
			var existing := data.decode_s16(idx * 2)
			var combined := clampi(existing + int(s * env * 32767.0), -32767, 32767)
			data.encode_s16(idx * 2, combined)
	return _pack_wav(data, true)


func _pack_wav(data: PackedByteArray, looping: bool) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	if looping:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = data.size() / 2
	return wav
