extends Node

const SAMPLE_RATE := 22050
const PENTATONIC_RATIOS := [1.0, 1.122, 1.26, 1.498, 1.682, 2.0, 2.245, 2.52]

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index := 0
var _music_player: AudioStreamPlayer
var _duck_tween: Tween
var _sfx_muted := false
var _music_muted := false

var _snd_laser: AudioStreamWAV
var _snd_laser_crit: AudioStreamWAV
var _snd_clink: AudioStreamWAV
var _snd_ding: AudioStreamWAV
var _snd_lift_stop: AudioStreamWAV
var _snd_horn: AudioStreamWAV
var _snd_upgrade: AudioStreamWAV
var _snd_denied: AudioStreamWAV
var _snd_relic: AudioStreamWAV
var _snd_quest: AudioStreamWAV
var _snd_coin_tick: AudioStreamWAV
var _snd_click: AudioStreamWAV
var _snd_music: AudioStreamWAV


func _ready() -> void:
	for i in 12:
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


func play_laser(combo: int, is_crit: bool = false) -> void:
	var idx := clampi(combo - 1, 0, PENTATONIC_RATIOS.size() - 1)
	var pitch: float = PENTATONIC_RATIOS[idx] * randf_range(0.98, 1.02)
	_play_sfx(_snd_laser, pitch, -3.5)
	if is_crit:
		_play_sfx(_snd_laser_crit, clampf(pitch * 0.85, 0.85, 1.25), -1.0)


func play_clink() -> void:
	_play_sfx(_snd_clink, randf_range(0.92, 1.08), -9.0)


func play_ding() -> void:
	_play_sfx(_snd_ding, 1.0, -7.0)


func play_lift_stop() -> void:
	_play_sfx(_snd_lift_stop, randf_range(0.95, 1.05), -8.0)


func play_airship_horn() -> void:
	_play_sfx(_snd_horn, 1.0, -6.0)


func play_coin_tick(step: int) -> void:
	_play_sfx(_snd_coin_tick, 1.0 + float(step) * 0.05, -7.0)


func play_upgrade() -> void:
	_play_sfx(_snd_upgrade, 1.0, -2.0)


func play_denied() -> void:
	_play_sfx(_snd_denied, 1.0, -4.0)


func play_relic() -> void:
	_duck_music()
	_play_sfx(_snd_relic, 1.0, -0.5)


func play_quest() -> void:
	_duck_music()
	_play_sfx(_snd_quest, 1.0, -1.0)


func play_click() -> void:
	_play_sfx(_snd_click, randf_range(0.96, 1.04), -6.0)


func _duck_music() -> void:
	if not is_instance_valid(_music_player):
		return
	if _duck_tween and _duck_tween.is_valid():
		_duck_tween.kill()
	_duck_tween = create_tween()
	_duck_tween.tween_property(_music_player, "volume_db", -15.0, 0.08)
	_duck_tween.tween_interval(0.4)
	_duck_tween.tween_property(_music_player, "volume_db", -9.0, 0.35)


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
	_snd_laser = _make_chirp(0.11, 780.0, 440.0, 0.42, false)
	_snd_laser_crit = _make_arpeggio([220.0, 440.0, 880.0], 0.025, 0.45)
	_snd_clink = _make_chirp(0.06, 1220.0, 960.0, 0.32, true)
	_snd_ding = _make_chirp(0.16, 987.77, 1046.5, 0.32, true)
	_snd_lift_stop = _make_chirp(0.09, 160.0, 75.0, 0.38, true)
	_snd_horn = _make_arpeggio([261.63, 329.63], 0.08, 0.35)
	_snd_upgrade = _make_arpeggio([440.0, 554.37, 659.25, 880.0], 0.05, 0.45)
	_snd_denied = _make_arpeggio([190.0, 130.0], 0.07, 0.40)
	_snd_relic = _make_arpeggio([523.25, 659.25, 783.99, 1046.5, 1318.5], 0.065, 0.52)
	_snd_quest = _make_arpeggio([392.0, 493.88, 587.33, 783.99], 0.07, 0.48)
	_snd_coin_tick = _make_chirp(0.05, 1046.5, 1318.5, 0.28, true)
	_snd_click = _make_chirp(0.045, 620.0, 920.0, 0.28, true)
	_snd_music = _make_cozy_music_loop()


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
	var bpm := 94.0
	var eighth := 60.0 / bpm * 0.5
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
