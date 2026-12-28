extends SceneTree
## Many jungles, 30 camps each: is there always a way to the next camp, and how long is it? godot --headless --path . -s res://tools/check_trails.gd --quit-after 5
func _init() -> void:
	var bad := 0; var longest := 0; var sum := 0.0; var n := 0; var steep := 0.0; var far := 0.0
	for s in 60:
		Wild.setup(s * 131 + 7); var c := Vector2i.ZERO; var done := {}
		for k in 30:
			var w := Wild.route(c, func(q): return Wild.kind(q) == "camp" and not done.has(q))
			if w.is_empty(): bad += 1; print("NO WAY seed ", Wild.seed_, " from ", c, " after ", k); break
			longest = maxi(longest, w.size() - 1); sum += w.size() - 1; n += 1; c = w[-1]; done[c] = 1
			if k < 4 and s < 25:
				for i in w.size() - 1:
					var t := Wild.trail(w[i], w[i + 1]); for j in t.size() - 1: var a := Wild.height(t[j].x, t[j].y); var b := Wild.height(t[j + 1].x, t[j + 1].y); steep = maxf(steep, absf(b - a) / t[j].distance_to(t[j + 1])); far = maxf(far, Wild.at(t[j]).z)
	print("TRAILS missing %d, average %.1f places between camps, longest %d, steepest slope %.2f, trail points off the drawn trail by at most %.2f m" % [bad, sum / n, longest, steep, far]); quit()
