class_name Sfx
## One place for all sounds. LEVEL says how loud a sound shall be heard (dB, measured), whatever the file is like;
## a limiter on the main output stops crackling, and the music steps back when the fight is loud.
const SET := {"bowshot": 3, "bowdraw": 2, "arrowhit": 3, "leaves": 3, "hit": 4, "heavy": 2, "swing": 5, "step": 4, "coin": 3, "pot": 2, "fwoosh": 2, "slam": 1, "boom": 1, "dissolve": 1, "hound_bark": 3, "hound_attack": 3, "hound_hurt": 2, "hound_die": 1, "soldier_attack": 4, "soldier_hurt": 3, "soldier_die": 2, "lizard_attack": 2, "lizard_hurt": 2, "lizard_die": 1, "shaman_attack": 2, "shaman_hurt": 2, "shaman_die": 1, "troll_attack": 3, "troll_hurt": 2, "troll_die": 1, "gargoyle_attack": 2, "gargoyle_hurt": 2, "gargoyle_die": 1, "minotaur_attack": 2, "minotaur_hurt": 2, "minotaur_die": 1} # how many versions: hit1.wav, hit2.wav ...
const VOICE := {"show": -16, "attack": -20, "bark": -15, "hurt": -22, "die": -18} # demon voices: <kind>_<what>, see tools/cut_sounds.py
const LEVEL := {"bowshot": -19, "bowdraw": -29, "arrowhit": -18, "leaves": -30, "hit": -17, "heavy": -14, "swing": -26, "slam": -17, "boom": -18, "blast": -16, "thunder": -15, "crit": -17, "breath": -32, "chariot": -24, "thud": -18, "clack": -18, "step": -33, "coin": -27, "choose": -23, "levelup": -19, "treasure": -21, "chest": -20, "pot": -21, "dissolve": -26, "poof": -26, "plant": -18, "vault": -23, "twirl": -25, "land": -21, "arrive": -16, "rumble": -18, "fwoosh": -20, "music": -27, "theme": -26, "drums": -30, "morning": -35, "jungle": -34, "wings": -24}
const GAP := {"coin": 45, "hurt": 350, "attack": 220, "step": 90}
static var last := {}
static func setup() -> void:
	if AudioServer.get_bus_index("Sfx") >= 0: return
	for n in ["Sfx", "Music"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, n); AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	var duck := AudioEffectCompressor.new(); duck.sidechain = "Sfx"; duck.threshold = -24.0; duck.ratio = 3.0; duck.attack_us = 8000.0; duck.release_ms = 380.0; AudioServer.add_bus_effect(AudioServer.get_bus_index("Music"), duck)
	var glue := AudioEffectCompressor.new(); glue.threshold = -14.0; glue.ratio = 3.0; glue.attack_us = 2500.0; glue.release_ms = 160.0; AudioServer.add_bus_effect(AudioServer.get_bus_index("Sfx"), glue)
	var top := AudioEffectHardLimiter.new(); top.ceiling_db = -1.5; top.pre_gain_db = 4.0; AudioServer.add_bus_effect(0, top)
static func db(n: String, file: String) -> float: return LEVEL.get(n, VOICE.get(n.get_slice("_", 1), -22) + (1.5 if n.begins_with("troll") or n.begins_with("minotaur") else 0.0)) - Loud.DB.get(file, -15.0)
static func play(host: Node, n: String, far := 0.0, loop := false) -> AudioStreamPlayer: # far: metres from Dhira, farther is softer
	var now := Time.get_ticks_msec() * (1 if not loop else 0); if not loop and now - last.get(n, -9999) < GAP.get(n.get_slice("_", 1) if "_" in n else n, 60): return null
	last[n] = now; var file: String = n + (str(randi_range(1, SET[n])) if SET.has(n) else "") + ".wav"; var a := AudioStreamPlayer.new(); a.stream = load("res://assets/sound/" + file); a.bus = "Music" if loop else "Sfx"; a.volume_db = db(n, file) - clampf(far - 3.0, 0.0, 14.0) * 0.9
	if loop:
		if a.stream is AudioStreamOggVorbis: a.stream.loop = true
		else: a.stream.loop_mode = AudioStreamWAV.LOOP_FORWARD; a.stream.loop_end = int(a.stream.get_length() * a.stream.mix_rate)
	else: a.pitch_scale = randf_range(0.93, 1.07); a.finished.connect(a.queue_free)
	host.add_child(a); a.play(); return a
