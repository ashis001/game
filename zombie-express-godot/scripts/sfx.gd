extends Node
## Positional one-shots from a small pool, interface sounds, the engine and wind loops, and music that swells in combat.
var intensity := 0.0
var _s := {}; var _pool: Array[AudioStreamPlayer3D] = []; var _i := 0; var _ui: Array[AudioStreamPlayer] = []; var _u := 0
var _eng: AudioStreamPlayer; var _wind: AudioStreamPlayer; var _fire: AudioStreamPlayer3D; var _m := {}; var _mode := "menu"; var _last := {}
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for f in ResourceLoader.list_directory("res://audio"):
		if f.get_extension() in ["wav", "ogg"]: _s[f.get_basename()] = load("res://audio/" + f)
	for n in ["Sfx", "Music"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, n)
	var lim := AudioEffectHardLimiter.new(); AudioServer.add_bus_effect(0, lim)
	for i in 28:
		var p := AudioStreamPlayer3D.new(); p.bus = "Sfx"; p.unit_size = 20; p.max_distance = 110; p.attenuation_filter_cutoff_hz = 9000; p.panning_strength = 0.7; add_child(p); _pool.append(p)
	for i in 6: var p := AudioStreamPlayer.new(); p.bus = "Sfx"; add_child(p); _ui.append(p)
	_eng = _loop("engine", "Sfx"); _wind = _loop("wind", "Sfx");
	for n in ["menu", "calm", "combat", "finale", "end"]: _m[n] = _loop("music_" + n, "Music")
	_fire = AudioStreamPlayer3D.new(); _fire.bus = "Sfx"; _s.fire.loop = true; _fire.stream = _s.fire; _fire.unit_size = 5; _fire.max_distance = 26; _fire.volume_db = 2; add_child(_fire)
	_wind.volume_db = -17; _wind.play(); _eng.play(); volumes()
func _loop(n: String, bus: String) -> AudioStreamPlayer:
	var w: AudioStream = _s[n]
	if w is AudioStreamWAV: w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_end = int(w.get_length() * w.mix_rate)
	else: w.loop = n != "music_end"
	var p := AudioStreamPlayer.new(); p.stream = w; p.bus = bus; p.volume_db = -80; add_child(p); return p
func volumes() -> void:
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Sfx"), linear_to_db(maxf(Save.d.set.sfx, 0.0001))); AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(maxf(Save.d.set.music, 0.0001)))
func play(n: String, pos: Vector3, vol := 1.0, vary := 0.07, pitch := 1.0) -> void:
	var now := Time.get_ticks_msec()
	if not _s.has(n) or now - _last.get(n, -999) < 35: return
	_last[n] = now; var p := _pool[_i]; _i = (_i + 1) % _pool.size()
	p.stream = _s[n]; p.global_position = pos; p.volume_db = linear_to_db(vol); p.pitch_scale = pitch * randf_range(1 - vary, 1 + vary); p.play()
func ui(n: String, vol := 0.8) -> void:
	if not _s.has(n): return
	var p := _ui[_u]; _u = (_u + 1) % _ui.size(); p.stream = _s[n]; p.volume_db = linear_to_db(vol); p.play()
func engine(v: float, on: bool) -> void: _eng.pitch_scale = lerpf(0.55, 1.7, v); _eng.volume_db = move_toward(_eng.volume_db, -9.0 if on else -60.0, 1.2)
## One of several recordings, e.g. any("growl", 8): never the same voice twice in a row.
func any(n: String, count: int, pos: Vector3, vol := 1.0, vary := 0.07, from := 1) -> void:
	var k := randi() % count
	if _last.get("#" + n, -1) == k: k = (k + 1) % count
	_last["#" + n] = k; play(n + str(k + from), pos, vol, vary)
## Music: "menu", "stage" (calm, crossing into combat with the fighting), "finale" for the last stand, "end" for the ending.
func music(mode: String) -> void:
	_mode = mode
	if mode in ["end", "finale"] and _m.has(mode): _m[mode].play()
func finale() -> void: music("end")
func calm() -> void: pass
var _ft := 0.0
func _process(dt: float) -> void:
	var f := clampf(intensity, 0, 1); var want := {"menu": 0.0, "calm": 0.0, "combat": 0.0, "finale": 0.0, "end": 0.0}
	match _mode:
		"stage": want.calm = 0.6 * (1 - f); want.combat = 0.42 * f
		"finale": want.finale = 0.2 + 0.28 * f
		_: want[_mode] = 0.6
	for k in want:
		var p: AudioStreamPlayer = _m[k]; var t := linear_to_db(want[k] + 0.0001)
		if want[k] > 0 and not p.playing and k != "end": p.play()
		p.volume_db = move_toward(p.volume_db, t, (60.0 if t > p.volume_db else 16.0) * dt)
		if want[k] == 0 and p.volume_db < -70 and p.playing: p.stop()
	_ft -= dt
	if _ft > 0 or not G.station or not G.cam: return
	_ft = 0.4; var best := 30.0; var at := Vector3.ZERO
	for q in G.station.fires: var d: float = q.distance_to(G.cam.focus); if d < best: best = d; at = q
	if best < 30.0: _fire.global_position = at; if not _fire.playing: _fire.play()
	elif _fire.playing: _fire.stop()
