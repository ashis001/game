class_name Places
## The five places of the run. They follow each other for ever; colours flow from one into the next.
static var LONG := 330.0 # metres of one place
const ALL := [
	{"name": "Honey Grove", "say": "Morning in the old forest", "mul": Color(1.0, 1.0, 0.98), "sun": Color(1.08, 1.0, 0.80), "shade": Color(0.56, 0.64, 0.74), "fog": Color(0.74, 0.87, 0.85), "top": Color(0.23, 0.56, 0.78), "mid": Color(0.60, 0.83, 0.88), "low": Color(0.98, 0.93, 0.76), "orb": Color(1.0, 0.96, 0.78), "mist": 0.8, "night": 0.0, "glow": 0.0, "rain": 0.0, "at": Vector2(0.575, 0.455),
		"trees": ["sal", "mango", "sal", "banyan", "rose", "mango", "palm", "gold"], "low_": ["fern", "bush", "grass0", "bush2", "broad", "grass1", "flowers", "rock0", "fern2", "taro"], "rare": ["combs", "arch"]},
	{"name": "Golden Village", "say": "The lamps are lit at sunset", "mul": Color(1.02, 0.88, 0.80), "sun": Color(1.20, 0.88, 0.58), "shade": Color(0.60, 0.46, 0.60), "fog": Color(0.96, 0.72, 0.55), "top": Color(0.36, 0.33, 0.58), "mid": Color(0.90, 0.55, 0.48), "low": Color(1.0, 0.82, 0.48), "orb": Color(1.0, 0.86, 0.52), "mist": 0.85, "night": 0.0, "glow": 0.8, "rain": 0.0, "at": Vector2(0.585, 0.495),
		"trees": ["hut", "palm", "gold", "hut2", "mango", "palm", "hut", "flame", "gold", "banyan"], "low_": ["lamp", "bush3", "grass2", "flowers", "broad2", "lamp", "grass2", "bush2", "taro", "flowers"], "rare": ["lamp"]},
	{"name": "Moon Lake", "say": "Fireflies wake over the water", "mul": Color(0.40, 0.55, 0.80), "sun": Color(0.72, 0.95, 1.14), "shade": Color(0.34, 0.41, 0.58), "fog": Color(0.20, 0.36, 0.52), "top": Color(0.05, 0.09, 0.24), "mid": Color(0.13, 0.26, 0.45), "low": Color(0.36, 0.55, 0.64), "orb": Color(0.96, 0.97, 0.86), "mist": 0.75, "night": 1.0, "glow": 1.0, "rain": 0.0, "at": Vector2(0.575, 0.452),
		"trees": ["banyan", "sal", "rose", "palm", "mango", "sal"], "low_": ["taro", "grass0", "fern", "lamp", "bush", "flowers", "taro", "rock2", "broad"], "rare": ["pillar", "arch"]},
	{"name": "Bamboo Rain", "say": "Clouds come down to the path", "mul": Color(0.76, 0.86, 0.85), "sun": Color(0.96, 1.0, 0.94), "shade": Color(0.50, 0.59, 0.65), "fog": Color(0.62, 0.75, 0.75), "top": Color(0.40, 0.52, 0.58), "mid": Color(0.60, 0.71, 0.73), "low": Color(0.81, 0.88, 0.83), "orb": Color(0.93, 0.96, 0.90), "mist": 1.5, "night": 0.0, "glow": 0.35, "rain": 1.0, "at": Vector2(0.60, 0.45),
		"trees": ["bamboo0", "bamboo1", "bamboo0", "arch", "bamboo1", "sal", "bamboo0", "crag", "pillar", "bamboo1"], "low_": ["fern", "rock1", "broad2", "fern", "grass1", "taro", "rock0", "fern2", "broad"], "rare": ["pillar", "arch"]},
	{"name": "Flame Hills", "say": "The whole hill is in flower", "mul": Color(1.03, 0.96, 0.93), "sun": Color(1.13, 0.98, 0.78), "shade": Color(0.60, 0.55, 0.70), "fog": Color(0.95, 0.82, 0.78), "top": Color(0.33, 0.52, 0.76), "mid": Color(0.82, 0.76, 0.84), "low": Color(1.0, 0.87, 0.74), "orb": Color(1.0, 0.95, 0.80), "mist": 0.8, "night": 0.0, "glow": 0.0, "rain": 0.0, "at": Vector2(0.58, 0.47),
		"trees": ["flame", "rose", "flame", "crag", "gold", "flame", "rose", "palm"], "low_": ["bush2", "flowers", "grass2", "rock0", "bush3", "fern2", "flowers", "rock1", "grass1"], "rare": ["pillar", "arch"]}]
static func at(x: float) -> Dictionary: return ALL[posmod(int(floor(x / LONG)), ALL.size())]
static func mix(x: float) -> Dictionary: # the colours at x; the last 45 m of a place flow into the next
	var a := at(x); var b := at(x + LONG); var u := fposmod(x, LONG); var k := smoothstep(LONG - 45.0, LONG, u); var o := {}
	for n in a: o[n] = lerp(a[n], b[n], k) if (a[n] is Color or a[n] is float or a[n] is Vector2) else a[n]
	return o
const HIGH := {"sal": 11.5, "mango": 8.6, "banyan": 10.5, "rose": 7.4, "gold": 9.6, "flame": 7.6, "palm": 9.8, "bamboo0": 11.0, "bamboo1": 10.6, "hut": 5.6, "hut2": 5.4, "arch": 6.4, "crag": 10.0, "pillar": 4.6, "lamp": 3.7, "combs": 2.2,
	"fern": 1.25, "fern2": 1.2, "broad": 2.4, "broad2": 1.9, "bush": 1.7, "bush2": 1.5, "bush3": 1.3, "grass0": 0.9, "grass1": 0.85, "grass2": 0.9, "flowers": 1.35, "taro": 1.4, "rock0": 1.3, "rock1": 1.25, "rock2": 1.0, "lotus": 1.1}
