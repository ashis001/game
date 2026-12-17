extends Node
## Sound effects.
## 1) If real recordings exist in res://assets/sfx/ (e.g. hit.ogg, hit_2.ogg, swing.wav)
##    they are used, picking a random variant each time.
## 2) Otherwise each sound is synthesised ONCE into an AudioStreamWAV (layered noise,
##    filtered transients, metallic partials, bell tones) and cached, so playing a
##    sound costs nothing at run time. Every play gets a small random pitch so
##    repeated hits never sound identical.

const RATE := 22050
const POOL := 14
const SFX_DIR := "res://assets/sfx/"

var players: Array[AudioStreamPlayer] = []
var muted := false
var _rng := RandomNumberGenerator.new()    # main thread only (voice and pitch picks)
var _srng := RandomNumberGenerator.new()   # synthesis only; guarded by _synth_lock
var _synth_lock := Mutex.new()
var _warm_task := -1
var _stop_warm := false
var _cache := {}          # kind -> Array[AudioStream]
var _last_play := {}      # kind -> msec, to stop machine-gun stacking

## loudness per sound (dB)
const VOL := {
	"wood_chop": -4.0, "tree_fall": -2.0, "rock_break": -3.0, "crystal_break": -4.0, "bush_cut": -8.0, "wood_break": -4.0,
	"swing": -9.0, "swing_heavy": -6.0, "hit": -3.0, "hit_heavy": -1.0, "block": -5.0, "parry": -4.0,
	"hurt": -4.0, "magic": -7.0, "nova": -4.0, "pickup": -10.0, "coin": -9.0, "chest": -5.0, "level": -5.0,
	"roar": -2.0, "slam": -1.0, "death": -6.0, "dodge": -9.0, "ui": -12.0, "buy": -6.0, "victory": -5.0,
	"defeat": -5.0, "power": -4.0, "lightning": -3.0, "frost": -5.0, "heal": -7.0, "portal": -6.0, "step": -18.0, "quake": -2.0, "boss_rumble": -2.0, "boss_roar": -1.0,
}

## Loudness for recorded files (assets/sfx, made by tools/gen_audio.py, already levelled):
## small trims only, so a sword hit stays on top and swings and steps sit under it.
const REC_VOL := {
	"wood_chop": -1.0, "tree_fall": 0.0, "rock_break": -1.0, "crystal_break": -2.0, "bush_cut": -5.0, "wood_break": -2.0,
	"thunder_strike": 1.0, "thunder_roll": -2.0,
	"swing": -5.0, "swing_heavy": -3.0, "hit": 0.0, "hit_heavy": 0.0, "block": -2.0, "parry": -1.0,
	"hurt": -5.0, "magic": -3.0, "nova": -2.0, "pickup": -3.0, "coin": -4.0, "chest": -2.0, "level": -2.0,
	"roar": 0.0, "slam": 0.0, "death": -4.0, "dodge": -6.0, "ui": -3.0, "buy": -3.0, "victory": -2.0,
	"defeat": -2.0, "power": -2.0, "lightning": -1.0, "frost": -3.0, "heal": -3.0, "portal": -3.0, "step": -6.0,
	"quake": 0.0, "boss_rumble": -1.0, "boss_roar": 0.0,
}
var _recorded := {}       # kind -> true when real files were found

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	for i in POOL:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)
	# render every sound on a worker thread so the first sword hit never stutters
	_warm_task = WorkerThreadPool.add_task(_warm_bg)

## Quitting while sounds are still being rendered used to free this node under the
## worker thread and crash on exit: stop after the current sound and wait for it.
func _exit_tree() -> void:
	_stop_warm = true
	if _warm_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_warm_task)
		_warm_task = -1

func _warm_bg() -> void:
	var local_rng := RandomNumberGenerator.new()
	local_rng.randomize()
	for k in VOL:
		if _stop_warm:
			return
		var arr: Array = []
		for name in [k] + range(1, 7).map(func(i): return "%s_%d" % [k, i]):
			for ext in ["ogg", "wav", "mp3"]:
				if ResourceLoader.exists(SFX_DIR + name + "." + ext):
					arr.append(null)
		if not arr.is_empty():
			continue   # real files exist; loaded lazily on the main thread
		var buf := _synth_with(k, local_rng)
		if buf.size() > 0:
			_store.call_deferred(k, _to_wav(buf))

func _store(k: String, w: AudioStream) -> void:
	if not _cache.has(k):
		_cache[k] = [w]

## Synthesis runs on the warm-up worker and, on a cache miss, on the main thread; the
## lock keeps the two from sharing the synth generator at once (that race crashed on quit).
func _synth_with(kind: String, r: RandomNumberGenerator) -> PackedFloat32Array:
	_synth_lock.lock()
	_srng.seed = r.randi()
	var b := _synth(kind)
	_synth_lock.unlock()
	return b

func _free_player() -> AudioStreamPlayer:
	for p in players:
		if not p.playing:
			return p
	return players[_rng.randi() % players.size()]

var _coin_chain := 0
var _coin_last := 0
## Coins picked up in quick succession chime higher and higher (arcade "chain" feel).
func play_coin() -> void:
	var now := Time.get_ticks_msec()
	_coin_chain = mini(_coin_chain + 1, 10) if now - _coin_last < 450 else 0
	_coin_last = now
	play("coin", 1.0 + _coin_chain * 0.05)

func play(kind: String, pitch := 0.0) -> void:
	if muted:
		return
	var now := Time.get_ticks_msec()
	if now - int(_last_play.get(kind, -1000)) < (20 if kind == "coin" else 35):
		return
	_last_play[kind] = now
	var streams: Array = _streams(kind)
	if streams.is_empty():
		return
	var p := _free_player()
	p.stream = streams[_rng.randi() % streams.size()]
	p.volume_db = REC_VOL.get(kind, -3.0) if _recorded.has(kind) else VOL.get(kind, -6.0)
	var spread := 0.02 if kind in ["ui", "level", "victory", "defeat", "coin", "buy"] else 0.08
	p.pitch_scale = pitch if pitch > 0.0 else 1.0 + _rng.randf_range(-spread, spread)
	p.bus = "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
	p.play()

## Builds every sound up front (call from a loading screen to avoid first-play hitches).
func warm_up() -> void:
	for k in VOL:
		_streams(k)

func _streams(kind: String) -> Array:
	if _cache.has(kind):
		return _cache[kind]
	var out: Array = []
	for name in [kind] + range(1, 7).map(func(i): return "%s_%d" % [kind, i]):
		for ext in ["ogg", "wav", "mp3"]:
			var path: String = SFX_DIR + name + "." + ext
			if ResourceLoader.exists(path):
				out.append(load(path))
	if not out.is_empty():
		_recorded[kind] = true
	if out.is_empty():
		var buf := _synth_with(kind, _rng)
		if buf.size() > 0:
			out.append(_to_wav(buf))
	_cache[kind] = out
	return out

# ------------------------------------------------------------------ synthesis

func _to_wav(buf: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(buf.size() * 2)
	var peak := 0.001
	for v in buf:
		peak = max(peak, abs(v))
	var norm: float = min(1.0, 0.92 / peak)
	for i in buf.size():
		bytes.encode_s16(i * 2, int(clamp(buf[i] * norm, -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = bytes
	return w

func _buf(sec: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(sec * RATE))
	return b

## Adds filtered noise. `lo`/`hi` are band edges (Hz) that may sweep from *_0 to *_1.
## env: attack seconds, decay rate (bigger = shorter).
func _noise(b: PackedFloat32Array, start: float, dur: float, vol: float, lo0: float, hi0: float, lo1: float, hi1: float, attack: float, decay: float, shape := "exp") -> void:
	var n := int(dur * RATE)
	var s0 := int(start * RATE)
	var lp1 := 0.0
	var lp2 := 0.0
	for i in n:
		var idx := s0 + i
		if idx >= b.size():
			break
		var t := float(i) / RATE
		var k := float(i) / n
		var lo: float = lerp(lo0, lo1, k)
		var hi: float = lerp(hi0, hi1, k)
		var a_hi: float = 1.0 - exp(-TAU * hi / RATE)
		var a_lo: float = 1.0 - exp(-TAU * lo / RATE)
		var x := _srng.randf_range(-1.0, 1.0)
		lp1 += (x - lp1) * a_hi        # lowpass at hi
		lp2 += (lp1 - lp2) * a_lo      # lowpass at lo; subtract => band
		var y := lp1 - lp2
		var env := _env(t, dur, attack, decay, shape)
		b[idx] += y * env * vol * 2.2

func _env(t: float, dur: float, attack: float, decay: float, shape: String) -> float:
	var a: float = 1.0 if attack <= 0.0 else min(1.0, t / attack)
	match shape:
		"bell":
			# smooth rise and fall over the whole duration (whooshes)
			var k := t / dur
			return sin(PI * clamp(k, 0.0, 1.0)) * sin(PI * clamp(k, 0.0, 1.0))
		"flat":
			return a * clamp((dur - t) / 0.05, 0.0, 1.0)
		_:
			return a * exp(-t * decay)

## Adds a tone. wave: sine | tri | saw. Pitch glides exponentially f0->f1.
func _tone(b: PackedFloat32Array, start: float, dur: float, vol: float, f0: float, f1: float, attack: float, decay: float, wave := "sine", vib := 0.0) -> void:
	var n := int(dur * RATE)
	var s0 := int(start * RATE)
	var ph := 0.0
	for i in n:
		var idx := s0 + i
		if idx >= b.size():
			break
		var t := float(i) / RATE
		var k := float(i) / n
		var f := f0 * pow(f1 / f0, k) * (1.0 + vib * sin(t * TAU * 6.0))
		ph += f / RATE
		var x := 0.0
		match wave:
			"saw":
				x = fmod(ph, 1.0) * 2.0 - 1.0
			"tri":
				x = abs(fmod(ph, 1.0) * 4.0 - 2.0) - 1.0
			_:
				x = sin(ph * TAU)
		b[idx] += x * _env(t, dur, attack, decay, "exp") * vol * clamp((dur - t) / 0.01, 0.0, 1.0)

## Metallic clang: inharmonic partials with individual decays.
func _metal(b: PackedFloat32Array, start: float, base: float, vol: float, decay: float) -> void:
	var ratios := [1.0, 2.76, 5.40, 8.93, 13.34]
	for i in ratios.size():
		_tone(b, start, 1.2, vol / (1.0 + i * 0.6), base * ratios[i], base * ratios[i] * 0.995, 0.0005, decay * (1.0 + i * 0.7))

## Bell / chime (coins, UI, level up).
func _bell(b: PackedFloat32Array, start: float, f: float, vol: float, decay := 6.0) -> void:
	_tone(b, start, 0.9, vol, f, f, 0.002, decay)
	_tone(b, start, 0.6, vol * 0.45, f * 2.0, f * 2.0, 0.002, decay * 1.6)
	_tone(b, start, 0.4, vol * 0.25, f * 3.01, f * 3.01, 0.002, decay * 2.5)

func _thump(b: PackedFloat32Array, start: float, f0: float, f1: float, dur: float, vol: float) -> void:
	_tone(b, start, dur, vol, f0, f1, 0.002, 4.0 / dur)

## Simple feedback echo for space/tails.
func _reverb(b: PackedFloat32Array, wet: float) -> void:
	var taps := [int(0.031 * RATE), int(0.047 * RATE), int(0.071 * RATE), int(0.097 * RATE)]
	for i in b.size():
		var acc := 0.0
		for tp in taps:
			if i - tp >= 0:
				acc += b[i - tp]
		b[i] += acc * wet * 0.25

func _synth(kind: String) -> PackedFloat32Array:
	var b: PackedFloat32Array
	match kind:
		"swing":
			b = _buf(0.26)
			_noise(b, 0.0, 0.24, 0.9, 300, 900, 900, 3200, 0.0, 0.0, "bell")
			_noise(b, 0.04, 0.16, 0.35, 2500, 6000, 3000, 8000, 0.0, 0.0, "bell")
		"swing_heavy":
			b = _buf(0.42)
			_noise(b, 0.0, 0.4, 1.0, 120, 500, 400, 1800, 0.0, 0.0, "bell")
			_noise(b, 0.08, 0.28, 0.3, 1500, 4000, 2000, 6000, 0.0, 0.0, "bell")
		"hit":
			b = _buf(0.3)
			_thump(b, 0.0, 150, 55, 0.16, 0.9)
			_noise(b, 0.0, 0.05, 1.0, 900, 5000, 600, 3000, 0.0005, 70.0)
			_noise(b, 0.0, 0.18, 0.5, 150, 900, 100, 500, 0.001, 22.0)
			_tone(b, 0.004, 0.05, 0.25, 2100, 1500, 0.0, 80.0, "tri")
		"hit_heavy":
			b = _buf(0.5)
			_thump(b, 0.0, 110, 38, 0.32, 1.0)
			_noise(b, 0.0, 0.08, 1.0, 600, 4500, 400, 2500, 0.0005, 45.0)
			_noise(b, 0.01, 0.35, 0.7, 80, 700, 60, 400, 0.002, 10.0)
			for i in 4:
				_tone(b, 0.02 + i * 0.022, 0.04, 0.15, 1800 - i * 200, 1200, 0.0, 90.0, "tri")
			_reverb(b, 0.35)
		"block":
			b = _buf(0.7)
			_noise(b, 0.0, 0.03, 0.8, 2000, 9000, 2000, 9000, 0.0, 120.0)
			_metal(b, 0.0, 420, 0.55, 9.0)
			_thump(b, 0.0, 180, 90, 0.08, 0.4)
			_reverb(b, 0.3)
		"parry":
			b = _buf(1.1)
			_noise(b, 0.0, 0.03, 0.9, 3000, 10000, 3000, 10000, 0.0, 120.0)
			_metal(b, 0.0, 780, 0.6, 3.5)
			_tone(b, 0.0, 1.0, 0.25, 1560, 1600, 0.002, 3.0)
			_reverb(b, 0.45)
		"hurt":
			b = _buf(0.32)
			_thump(b, 0.0, 120, 50, 0.14, 0.8)
			_noise(b, 0.0, 0.06, 0.7, 500, 3000, 300, 2000, 0.0, 50.0)
			_tone(b, 0.01, 0.22, 0.35, 210, 140, 0.01, 9.0, "saw", 0.02)
			_noise(b, 0.01, 0.22, 0.35, 400, 1100, 300, 800, 0.01, 10.0)
		"magic":
			b = _buf(0.6)
			_tone(b, 0.0, 0.5, 0.3, 520, 1250, 0.01, 4.0, "sine", 0.01)
			_tone(b, 0.0, 0.5, 0.2, 780, 1880, 0.01, 5.0, "tri")
			_noise(b, 0.0, 0.45, 0.35, 3500, 9000, 4000, 10000, 0.02, 6.0)
			_reverb(b, 0.5)
		"nova", "power":
			b = _buf(1.2)
			_thump(b, 0.0, 90, 35, 0.6, 0.9)
			_noise(b, 0.0, 0.9, 0.8, 80, 400, 600, 3000, 0.08, 3.0)
			for i in 5:
				_bell(b, 0.05 + i * 0.05, 523.25 * pow(1.122, i * 2), 0.12, 4.0)
			_reverb(b, 0.5)
		"lightning":
			b = _buf(1.2)
			_noise(b, 0.0, 0.06, 1.0, 1500, 10000, 1500, 10000, 0.0, 60.0)
			_noise(b, 0.0, 1.1, 0.9, 40, 600, 30, 200, 0.005, 3.0)
			_thump(b, 0.02, 70, 30, 0.7, 0.8)
			for i in 6:
				_noise(b, 0.04 + _srng.randf() * 0.2, 0.03, 0.6, 1000, 8000, 1000, 8000, 0.0, 90.0)
			_reverb(b, 0.4)
		"frost":
			b = _buf(1.0)
			_noise(b, 0.0, 0.8, 0.6, 3000, 9000, 5000, 11000, 0.02, 4.0)
			for i in 8:
				_tone(b, i * 0.04, 0.3, 0.12, 2400 + _srng.randf() * 2400, 3000 + _srng.randf() * 2400, 0.0, 14.0, "tri")
			_thump(b, 0.0, 200, 90, 0.2, 0.4)
			_reverb(b, 0.5)
		"heal":
			b = _buf(1.1)
			for i in 4:
				_bell(b, i * 0.09, [523.25, 659.25, 783.99, 1046.5][i], 0.25, 3.0)
			_noise(b, 0.0, 0.9, 0.2, 4000, 10000, 4000, 10000, 0.1, 3.0)
			_reverb(b, 0.5)
		"pickup":
			b = _buf(0.35)
			_bell(b, 0.0, 1318.5, 0.4, 14.0)
		"coin":
			b = _buf(0.5)
			_bell(b, 0.0, 1975.5, 0.4, 12.0)
			_bell(b, 0.07, 2637.0, 0.45, 8.0)
		"buy":
			b = _buf(0.8)
			_noise(b, 0.0, 0.05, 0.5, 1500, 7000, 1500, 7000, 0.0, 60.0)
			for i in 5:
				_bell(b, 0.03 + i * 0.045, 1900 + _srng.randf() * 900, 0.22, 10.0)
			_bell(b, 0.28, 2093.0, 0.35, 5.0)
		"chest":
			b = _buf(1.2)
			_tone(b, 0.0, 0.35, 0.3, 95, 70, 0.02, 4.0, "saw", 0.08)
			_noise(b, 0.0, 0.35, 0.3, 200, 1200, 200, 900, 0.03, 5.0)
			_thump(b, 0.33, 140, 60, 0.12, 0.6)
			for i in 5:
				_bell(b, 0.4 + i * 0.07, [783.99, 987.77, 1174.66, 1567.98, 1975.53][i], 0.2, 5.0)
			_reverb(b, 0.4)
		"level":
			b = _buf(1.6)
			var notes := [523.25, 659.25, 783.99, 1046.5]
			for i in notes.size():
				_bell(b, i * 0.1, notes[i], 0.3, 3.0)
				_tone(b, i * 0.1, 0.8, 0.1, notes[i] * 0.5, notes[i] * 0.5, 0.01, 3.0, "tri")
			_reverb(b, 0.55)
		"portal":
			b = _buf(1.4)
			_tone(b, 0.0, 1.3, 0.35, 110, 330, 0.2, 1.5, "saw", 0.03)
			_noise(b, 0.0, 1.3, 0.5, 200, 1500, 800, 5000, 0.3, 1.5)
			_reverb(b, 0.6)
		"roar":
			b = _buf(1.5)
			_tone(b, 0.0, 1.3, 0.55, 95, 60, 0.08, 1.6, "saw", 0.06)
			_tone(b, 0.0, 1.3, 0.4, 142, 88, 0.08, 1.6, "saw", 0.08)
			_noise(b, 0.0, 1.3, 0.8, 60, 900, 40, 500, 0.1, 1.8)
			_reverb(b, 0.45)
		"slam":
			b = _buf(1.2)
			_thump(b, 0.0, 75, 28, 0.7, 1.0)
			_noise(b, 0.0, 0.12, 0.9, 300, 4000, 200, 2000, 0.0, 30.0)
			_noise(b, 0.02, 1.0, 0.8, 40, 500, 30, 250, 0.005, 3.5)
			for i in 10:
				_noise(b, 0.08 + _srng.randf() * 0.6, 0.025, 0.25, 1200, 5000, 1200, 5000, 0.0, 120.0)
			_reverb(b, 0.4)
		"death":
			b = _buf(0.8)
			_thump(b, 0.0, 120, 45, 0.25, 0.6)
			for i in 12:
				var t := 0.05 + i * 0.045 + _srng.randf() * 0.02
				_tone(b, t, 0.04, 0.25, 1400 + _srng.randf() * 1400, 900, 0.0, 70.0, "tri")
				_noise(b, t, 0.03, 0.25, 1500, 6000, 1500, 6000, 0.0, 100.0)
		"dodge":
			b = _buf(0.36)
			_noise(b, 0.0, 0.3, 0.7, 150, 700, 300, 1400, 0.0, 0.0, "bell")
			_noise(b, 0.26, 0.08, 0.5, 80, 600, 80, 600, 0.0, 40.0)
		"step":
			b = _buf(0.12)
			_noise(b, 0.0, 0.1, 0.7, 80, 1200, 80, 800, 0.0, 45.0)
		"ui":
			b = _buf(0.12)
			_noise(b, 0.0, 0.012, 0.5, 2000, 8000, 2000, 8000, 0.0, 300.0)
			_tone(b, 0.0, 0.08, 0.35, 1500, 1350, 0.0, 55.0, "tri")
		"victory":
			b = _buf(2.2)
			var chord := [[523.25, 659.25, 783.99], [587.33, 739.99, 880.0], [783.99, 987.77, 1174.66, 1567.98]]
			for c in chord.size():
				for f in chord[c]:
					_bell(b, c * 0.28, f, 0.18, 1.8 if c == 2 else 4.0)
					_tone(b, c * 0.28, 1.2, 0.06, f * 0.5, f * 0.5, 0.02, 1.8, "saw")
			_reverb(b, 0.6)
		"defeat":
			b = _buf(2.0)
			var notes := [392.0, 369.99, 349.23, 293.66]
			for i in notes.size():
				_tone(b, i * 0.32, 0.9, 0.25, notes[i], notes[i] * 0.99, 0.02, 2.5, "tri", 0.01)
				_tone(b, i * 0.32, 0.9, 0.1, notes[i] * 0.5, notes[i] * 0.5, 0.02, 2.5, "saw")
			_reverb(b, 0.6)
		_:
			return PackedFloat32Array()
	return b
