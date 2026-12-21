extends Node
## Autoload "Sfx": procedural WebAudio-style tones synthesized on-device with
## AudioStreamGenerator. No audio files, fully offline.

const MIX_RATE := 44100.0
const POOL_SIZE := 6

var _pool: Array[AudioStreamPlayer] = []
var _pool_index := 0
var muted := false

func _ready() -> void:
	muted = Save.get_muted()
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		var gen := AudioStreamGenerator.new()
		gen.mix_rate = MIX_RATE
		gen.buffer_length = 0.6
		player.stream = gen
		player.bus = "Master"
		add_child(player)
		_pool.append(player)

func toggle_muted() -> bool:
	muted = not muted
	Save.set_muted(muted)
	return muted

func play(kind: String) -> void:
	if muted:
		return
	match kind:
		"gate_add":
			_tone(520.0, 880.0, 0.08, "triangle", 0.5)
		"gate_sub":
			_tone(420.0, 180.0, 0.12, "sawtooth", 0.5)
		"clash":
			_tone(140.0, 60.0, 0.1, "square", 0.45)
		"win":
			_tone(523.0, 523.0, 0.1, "triangle", 0.55, 0.0)
			_tone(659.0, 659.0, 0.1, "triangle", 0.55, 0.09)
			_tone(784.0, 784.0, 0.12, "triangle", 0.58, 0.18)
			_tone(1047.0, 1047.0, 0.26, "triangle", 0.6, 0.28)
		"lose":
			_tone(392.0, 349.0, 0.14, "sawtooth", 0.5, 0.0)
			_tone(300.0, 220.0, 0.18, "sawtooth", 0.5, 0.13)
			_tone(220.0, 110.0, 0.3, "sawtooth", 0.52, 0.27)
		_:
			_tone(640.0, 420.0, 0.045, "sine", 0.4)

func _tone(f0: float, f1: float, dur: float, waveform: String, peak: float, delay: float = 0.0) -> void:
	if delay <= 0.0:
		_emit_tone(f0, f1, dur, waveform, peak)
	else:
		get_tree().create_timer(delay).timeout.connect(
			func(): _emit_tone(f0, f1, dur, waveform, peak)
		)

func _emit_tone(f0: float, f1: float, dur: float, waveform: String, peak: float) -> void:
	var player: AudioStreamPlayer = _pool[_pool_index]
	_pool_index = (_pool_index + 1) % POOL_SIZE
	if player.playing:
		player.stop()
	player.play()
	var playback: AudioStreamGeneratorPlayback = player.get_stream_playback()
	if playback == null:
		return

	var frame_count := int(MIX_RATE * dur)
	var attack := int(MIX_RATE * 0.01)
	var phase := 0.0
	for i in frame_count:
		var t: float = float(i) / MIX_RATE
		var freq: float = lerp(f0, f1, t / max(dur, 0.0001))
		phase += freq / MIX_RATE
		var w := 0.0
		match waveform:
			"sine":
				w = sin(TAU * phase)
			"square":
				w = sign(sin(TAU * phase))
			"sawtooth":
				w = 2.0 * (phase - floor(phase + 0.5))
			"triangle":
				w = 2.0 * abs(2.0 * (phase - floor(phase + 0.5))) - 1.0
			_:
				w = sin(TAU * phase)

		var env: float
		if i < attack:
			env = float(i) / float(max(attack, 1))
		else:
			var decay_t: float = float(i - attack) / float(max(frame_count - attack, 1))
			env = exp(-decay_t * 5.0)

		var sample: float = w * env * peak
		playback.push_frame(Vector2(sample, sample))
