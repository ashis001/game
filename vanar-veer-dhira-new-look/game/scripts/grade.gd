class_name Grade extends RefCounted
## The film colours: calm olive greens, cool deep shadows, golden light parts. One small colour cube, laid over the 3D picture only (buttons stay clean). Change the numbers here.
const N := 24
static func cube() -> ImageTexture3D:
	var l: Array[Image] = []
	for b in N:
		var im := Image.create(N, N, false, Image.FORMAT_RGB8)
		for g in N: for r in N: im.set_pixel(r, g, look(Color(r / (N - 1.0), g / (N - 1.0), b / (N - 1.0))))
		l.append(im)
	var t := ImageTexture3D.new(); t.create(Image.FORMAT_RGB8, N, N, N, false, l); return t
static func look(c: Color) -> Color:
	var y := c.r * 0.30 + c.g * 0.59 + c.b * 0.11; var green := clampf((c.g - c.b) * 2.4, 0.0, 1.0) * smoothstep(-0.13, 0.0, c.g - c.r)
	c = c.lerp(Color(y * 0.96, y * 0.97, y * 0.70), green * 0.50) * lerpf(1.0, 0.90, green) # bright leaf green goes to a deep, calm olive
	var warm := clampf((c.r - maxf(c.g, c.b)) * 2.6, 0.0, 1.0) * (1.0 - smoothstep(0.30, 0.55, c.r - c.g)); c = c.lerp(Color(y * 1.06, y * 1.0, y * 0.90), warm * 0.38) # orange earth goes to brown; the red scarf stays red
	var blue := clampf((c.b - maxf(c.r, c.g)) * 3.0, 0.0, 1.0); c = c.lerp(Color(y * 0.90, y * 1.02, y * 1.10), blue * 0.38) # sky blue goes to soft teal
	var s := func(v: float) -> float: return lerpf(v, v * v * (3.0 - 2.0 * v), 0.30) # film curve
	c = Color(s.call(c.r), s.call(c.g), s.call(c.b)); y = c.r * 0.30 + c.g * 0.59 + c.b * 0.11
	var low := 1.0 - smoothstep(0.0, 0.45, y); var high := smoothstep(0.35, 0.95, y)
	c += Color(-0.008, 0.012, 0.028) * low + Color(0.026, 0.008, -0.026) * high
	return Color(clampf(c.r, 0, 1), clampf(c.g, 0, 1), clampf(c.b, 0, 1))
