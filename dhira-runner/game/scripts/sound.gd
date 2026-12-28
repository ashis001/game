class_name Sound
static var root: Node; static var cache := {}
static func get_it(n: String) -> AudioStreamWAV:
	if not cache.has(n): cache[n] = load("res://assets/sound/%s.wav" % n)
	return cache[n]
static func loop(n: String) -> AudioStreamWAV: var s := get_it(n); s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(s.get_length() * s.mix_rate); return s
static func play(n: String, db := 0.0, pitch := 1.0) -> void:
	if root == null or not is_instance_valid(root): return
	var p := AudioStreamPlayer.new(); p.stream = get_it(n); p.volume_db = db; p.pitch_scale = pitch * randf_range(0.97, 1.03); root.add_child(p); p.play(); p.finished.connect(p.queue_free)
