class_name TrackPath
## Railway centre line: Catmull-Rom through the control points, looked up by distance.
var pts := PackedVector3Array(); var lens := PackedFloat32Array(); var length := 0.0
func _init(c: PackedVector3Array, seg := 12) -> void:
	for i in c.size() - 1:
		var a := c[maxi(0, i - 1)]; var b := c[i]; var d := c[i + 1]; var e := c[mini(c.size() - 1, i + 2)]
		for s in seg:
			var t := s / float(seg)
			pts.append(0.5 * (2.0 * b + (d - a) * t + (2.0 * a - 5.0 * b + 4.0 * d - e) * t * t + (-a + 3.0 * b - 3.0 * d + e) * t * t * t))
	pts.append(c[-1]); lens.append(0.0)
	for i in range(1, pts.size()): lens.append(lens[-1] + pts[i - 1].distance_to(pts[i]))
	length = lens[-1]
## [position, direction]
func at(s: float) -> Array:
	s = clampf(s, 0, length)
	var hi := clampi(lens.bsearch(s), 1, lens.size() - 1)
	return [pts[hi - 1].lerp(pts[hi], (s - lens[hi - 1]) / maxf(1e-5, lens[hi] - lens[hi - 1])), (pts[hi] - pts[hi - 1]).normalized()]
