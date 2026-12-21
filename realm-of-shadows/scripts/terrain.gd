class_name Terrain
extends RefCounted
## Shared height/layout functions. The layout (path, clearings, secret trail) is generated
## per level from a seed by `generate(level)`, so every level is a new map.

const HALF := 90
const PLAY_HALF := 72.0

## Biomes cycle with the level number. Everything visual that changes per level lives here.
const BIOMES := [
	# Bright, saturated open-world daylight: high clear skies, light haze, vivid greens.
	{
		"name": "Emerald Hollow", "boss": "colossus", "music": 1, "sub": "Sunlight dies where the skeletons walk",
		"sky_top": Color(0.16, 0.45, 0.92), "sky_horizon": Color(0.74, 0.88, 0.98), "ground": Color(0.26, 0.36, 0.16),
		"sun_color": Color(1.0, 0.95, 0.84), "sun_energy": 2.7, "sun_pitch": -44.0, "sun_yaw": -38.0,
		"ambient": 1.0, "fog_color": Color(0.70, 0.83, 0.96), "fog_density": 0.0055, "vol_fog": 0.004,
		"leaf": Color(0.42, 0.80, 0.28), "pine": Color(0.30, 0.62, 0.32), "bush": Color(0.40, 0.74, 0.26),
		"grass_base": Color(0.08, 0.24, 0.04), "grass_mid": Color(0.24, 0.55, 0.10), "grass_tip": Color(0.66, 0.88, 0.30),
		"ground_a": Color(0.16, 0.34, 0.07), "ground_b": Color(0.28, 0.48, 0.12), "dirt_a": Color(0.52, 0.42, 0.27), "dirt_b": Color(0.68, 0.56, 0.36),
		"grade": "vivid", "clouds": 0.45, "night": 0.0, "dead_trees": 0.05, "pines": 0.4,
		"motes": Color(1.0, 0.95, 0.65), "particle": "pollen",
	},
	{
		# WATER world: turquoise lagoons, white sand, palms, coral and shells
		"name": "Coral Shores", "boss": "varkhul", "music": 1, "sub": "The tide brings the dead ashore",
		"theme": "water", "land": "marsh", "grass": 0.45, "forest": 0.12,
		"sky_top": Color(0.10, 0.48, 0.95), "sky_horizon": Color(0.70, 0.92, 1.0), "ground": Color(0.86, 0.76, 0.52),
		"sun_color": Color(1.0, 0.96, 0.86), "sun_energy": 2.8, "sun_pitch": -50.0, "sun_yaw": -30.0,
		"ambient": 0.95, "fog_color": Color(0.60, 0.84, 0.98), "fog_density": 0.0035, "vol_fog": 0.003,
		"leaf": Color(0.30, 0.78, 0.30), "pine": Color(0.30, 0.70, 0.36), "bush": Color(0.36, 0.78, 0.34),
		"grass_base": Color(0.30, 0.34, 0.10), "grass_mid": Color(0.52, 0.66, 0.22), "grass_tip": Color(0.86, 0.90, 0.52),
		"ground_a": Color(0.70, 0.58, 0.36), "ground_b": Color(0.80, 0.68, 0.46), "dirt_a": Color(0.82, 0.70, 0.48), "dirt_b": Color(0.90, 0.80, 0.60),
		"water_shallow": Color(0.0, 0.80, 0.78), "water_deep": Color(0.0, 0.24, 0.55),
		"grade": "vivid", "clouds": 0.4, "night": 0.0, "dead_trees": 0.0, "pines": 0.0,
		"motes": Color(0.85, 0.97, 1.0), "particle": "pollen",
	},
	{
		"name": "Ember Wood", "boss": "lich", "music": 2, "sub": "The autumn leaves burn without fire",
		"sky_top": Color(0.22, 0.48, 0.90), "sky_horizon": Color(0.98, 0.86, 0.68), "ground": Color(0.36, 0.26, 0.14),
		"sun_color": Color(1.0, 0.86, 0.64), "sun_energy": 2.7, "sun_pitch": -34.0, "sun_yaw": -60.0,
		"ambient": 0.95, "fog_color": Color(0.96, 0.84, 0.68), "fog_density": 0.0065, "vol_fog": 0.006,
		"leaf": Color(1.0, 0.55, 0.16), "pine": Color(0.40, 0.56, 0.26), "bush": Color(0.95, 0.48, 0.14),
		"grass_base": Color(0.16, 0.14, 0.04), "grass_mid": Color(0.48, 0.42, 0.10), "grass_tip": Color(0.95, 0.74, 0.26),
		"ground_a": Color(0.30, 0.24, 0.08), "ground_b": Color(0.44, 0.34, 0.13), "dirt_a": Color(0.54, 0.38, 0.22), "dirt_b": Color(0.70, 0.52, 0.32),
		"grade": "golden", "clouds": 0.55, "night": 0.0, "dead_trees": 0.1, "pines": 0.2,
		"motes": Color(1.0, 0.6, 0.25), "particle": "leaves",
	},
	{
		# LAVA world: black rock, rivers of magma, charred trees, ash falling from a red sky
		"name": "Cinder Caldera", "boss": "colossus", "music": 2, "sub": "The mountain bleeds fire",
		"theme": "lava", "land": "marsh", "grass": 0.25, "forest": 0.06,
		"sky_top": Color(0.16, 0.10, 0.16), "sky_horizon": Color(0.86, 0.36, 0.20), "ground": Color(0.18, 0.14, 0.13),
		"sun_color": Color(1.0, 0.66, 0.46), "sun_energy": 1.7, "sun_pitch": -30.0, "sun_yaw": -70.0,
		"ambient": 0.75, "fog_color": Color(0.36, 0.20, 0.17), "fog_density": 0.008, "vol_fog": 0.007,
		"leaf": Color(0.30, 0.22, 0.18), "pine": Color(0.24, 0.20, 0.18), "bush": Color(0.36, 0.22, 0.14),
		"grass_base": Color(0.08, 0.06, 0.05), "grass_mid": Color(0.22, 0.16, 0.12), "grass_tip": Color(0.62, 0.34, 0.14),
		"ground_a": Color(0.14, 0.12, 0.12), "ground_b": Color(0.24, 0.19, 0.17), "dirt_a": Color(0.36, 0.24, 0.18), "dirt_b": Color(0.48, 0.32, 0.22),
		"grade": "inferno", "clouds": 0.7, "night": 0.0, "dead_trees": 1.0, "pines": 0.0,
		"motes": Color(1.0, 0.5, 0.15), "particle": "ash",
	},
	{
		# a bright, glowing dusk instead of a pitch-black night: still moonlit, never murky
		"name": "Gloomveil", "boss": "stalker", "music": 3, "sub": "Moonlight reveals what hides between the trees",
		"sky_top": Color(0.18, 0.26, 0.62), "sky_horizon": Color(0.86, 0.62, 0.78), "ground": Color(0.16, 0.22, 0.24),
		"sun_color": Color(0.80, 0.84, 1.0), "sun_energy": 2.0, "sun_pitch": -36.0, "sun_yaw": 20.0,
		"ambient": 1.05, "fog_color": Color(0.42, 0.46, 0.66), "fog_density": 0.0065, "vol_fog": 0.008,
		"leaf": Color(0.22, 0.52, 0.42), "pine": Color(0.16, 0.40, 0.38), "bush": Color(0.26, 0.54, 0.40),
		"grass_base": Color(0.05, 0.14, 0.14), "grass_mid": Color(0.14, 0.36, 0.34), "grass_tip": Color(0.46, 0.74, 0.66),
		"ground_a": Color(0.10, 0.20, 0.20), "ground_b": Color(0.18, 0.30, 0.28), "dirt_a": Color(0.30, 0.28, 0.26), "dirt_b": Color(0.44, 0.40, 0.36),
		"grade": "dusk", "clouds": 0.4, "night": 1.0, "sky_night": 0.4, "dead_trees": 0.3, "pines": 0.5,
		"motes": Color(0.55, 1.0, 0.8), "particle": "fireflies",
	},
	{
		# CRYSTAL world: a violet twilight cavern-forest of glowing crystals and giant mushrooms
		"name": "Crystal Hollow", "boss": "varkhul", "music": 3, "sub": "The stones remember every spell",
		"theme": "crystal", "grass": 0.7, "forest": 0.45,
		"sky_top": Color(0.14, 0.16, 0.48), "sky_horizon": Color(0.70, 0.52, 0.92), "ground": Color(0.20, 0.18, 0.32),
		"sun_color": Color(0.82, 0.78, 1.0), "sun_energy": 2.0, "sun_pitch": -40.0, "sun_yaw": 30.0,
		"ambient": 1.1, "fog_color": Color(0.44, 0.40, 0.72), "fog_density": 0.007, "vol_fog": 0.008,
		"leaf": Color(0.34, 0.62, 0.86), "pine": Color(0.24, 0.42, 0.62), "bush": Color(0.46, 0.40, 0.84),
		"grass_base": Color(0.08, 0.08, 0.20), "grass_mid": Color(0.22, 0.30, 0.56), "grass_tip": Color(0.56, 0.78, 0.98),
		"ground_a": Color(0.16, 0.16, 0.30), "ground_b": Color(0.24, 0.24, 0.42), "dirt_a": Color(0.36, 0.32, 0.46), "dirt_b": Color(0.50, 0.46, 0.62),
		"grade": "dusk", "clouds": 0.35, "night": 1.0, "sky_night": 0.35, "dead_trees": 0.0, "pines": 0.4,
		"motes": Color(0.55, 0.9, 1.0), "particle": "fireflies",
	},
	{
		"name": "Frostpine Reach", "boss": "tyrant", "music": 4, "sub": "Cold mist rolls down from the mountains",
		"sky_top": Color(0.22, 0.50, 0.92), "sky_horizon": Color(0.86, 0.93, 1.0), "ground": Color(0.66, 0.70, 0.76),
		"sun_color": Color(1.0, 0.98, 0.94), "sun_energy": 2.5, "sun_pitch": -38.0, "sun_yaw": -15.0,
		"ambient": 1.0, "fog_color": Color(0.84, 0.90, 0.98), "fog_density": 0.008, "vol_fog": 0.005,
		"leaf": Color(0.50, 0.70, 0.58), "pine": Color(0.24, 0.48, 0.42), "bush": Color(0.56, 0.70, 0.62),
		"grass_base": Color(0.14, 0.20, 0.16), "grass_mid": Color(0.40, 0.50, 0.40), "grass_tip": Color(0.88, 0.92, 0.90),
		"ground_a": Color(0.70, 0.74, 0.80), "ground_b": Color(0.86, 0.90, 0.95), "dirt_a": Color(0.44, 0.40, 0.38), "dirt_b": Color(0.58, 0.55, 0.52),
		"grade": "crisp", "clouds": 0.6, "night": 0.0, "dead_trees": 0.08, "pines": 0.85,
		"motes": Color(1.0, 1.0, 1.0), "particle": "snow",
	},
]

static var level := 1
static var seed_value := 1337
static var biome: Dictionary = BIOMES[0]
static var PATH: Array[Vector2] = []
## name -> [center, radius]; always has "start" and "arena", plus "camp1".. and maybe "secret"
static var CLEARINGS := {}
static var CAMPS: Array[String] = []
static var SECRET_FROM := Vector2.ZERO
static var SECRET_TO := Vector2.ZERO
static var has_secret := false
## Per-level map structure (picked from the seed): how the path bends and what the land is like.
static var path_style := "winding"
static var land_style := "rolling"
static var layout_name := "Rolling Wilds"
const WATER_LEVEL := -1.6
const LAND_NAMES := {"rolling": "Rolling Wilds", "highlands": "Highland Ridge", "canyon": "Canyon Pass", "marsh": "Drowned Marsh"}

static var _noise: FastNoiseLite
static var _detail: FastNoiseLite

## Lays out a level. Same level number -> same map (seeded), so a save resumes the same world.
static func generate(lvl: int) -> void:
	level = max(1, lvl)
	seed_value = 7919 * level + 1337
	biome = BIOMES[(level - 1) % BIOMES.size()]
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	# map structure: level 1 is always a gentle rolling map; after that the seed picks
	# a path shape and a land type, so every level plays differently, not just looks different
	var styles := ["winding", "zigzag", "serpent", "arc"]
	var lands := ["rolling", "highlands", "canyon", "marsh"]
	path_style = "winding" if level == 1 else styles[rng.randi() % styles.size()]
	land_style = "rolling" if level == 1 else lands[(level + rng.randi() % 3) % lands.size()]
	if biome.has("land"):
		land_style = biome["land"]   # water and lava worlds always have their lakes
	layout_name = LAND_NAMES[land_style]
	var mirror := -1.0 if rng.randf() < 0.5 else 1.0
	PATH.clear()
	var n := 8
	var x := rng.randf_range(-14, 14)
	var amp := rng.randf_range(20, 32)
	var phase := rng.randf() * TAU
	for i in n:
		var t := float(i) / float(n - 1)
		var z: float = lerp(64.0, -56.0, t)
		if i > 0 and i < n - 1:
			match path_style:
				"zigzag":
					x = (amp if i % 2 == 0 else -amp) * mirror + rng.randf_range(-5, 5)
				"serpent":
					x = sin(t * TAU * 1.25 + phase) * amp
				"arc":
					x = sin(t * PI) * (amp + 6.0) * mirror + rng.randf_range(-4, 4)
				_:
					x = x + rng.randf_range(-24, 24)
			x = clamp(x, -36.0, 36.0)
		elif i == n - 1:
			x = clamp(x * 0.5, -18.0, 18.0)
		PATH.append(Vector2(x, z))
	CLEARINGS.clear()
	CAMPS.clear()
	CLEARINGS["start"] = [Vector2(PATH[0].x, 62.0), 11.0]
	CLEARINGS["arena"] = [Vector2(PATH[n - 1].x, -64.0), 18.0]
	# more camps as the campaign goes on (2 → 3 → 4), spread evenly along the path
	var camp_count := 2 if level < 3 else (3 if level < 7 else 4)
	for i in camp_count:
		var idx := clampi(roundi(1.0 + float(i + 1) * float(n - 2) / float(camp_count + 1)), 1, n - 2)
		var p: Vector2 = PATH[idx]
		var nm := "camp%d" % (i + 1)
		CLEARINGS[nm] = [p, rng.randf_range(8.5, 10.5)]
		CAMPS.append(nm)
	# secret grove off the side of a camp, reached by a narrow trail
	has_secret = true
	var from: Vector2 = CLEARINGS[CAMPS[rng.randi() % CAMPS.size()]][0]
	var side := -1.0 if from.x > 0.0 else 1.0
	SECRET_FROM = from
	SECRET_TO = Vector2(clamp(from.x + side * rng.randf_range(26, 34), -58, 58), from.y + rng.randf_range(-14, 14))
	CLEARINGS["secret"] = [SECRET_TO, 8.0]
	_noise = null
	_ensure()

static func _ensure() -> void:
	if _noise:
		return
	if PATH.is_empty():
		generate(level)
		return
	_noise = FastNoiseLite.new()
	_noise.seed = seed_value
	_noise.frequency = 0.018
	_noise.fractal_octaves = 3
	_detail = FastNoiseLite.new()
	_detail.seed = seed_value + 77
	_detail.frequency = 0.09

static func path_distance(p: Vector2) -> float:
	var best := 1e9
	for i in PATH.size() - 1:
		var a: Vector2 = PATH[i]
		var b: Vector2 = PATH[i + 1]
		var ab := b - a
		var t: float = clamp((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		best = min(best, p.distance_to(a + ab * t))
	if has_secret:
		var sab := SECRET_TO - SECRET_FROM
		var st: float = clamp((p - SECRET_FROM).dot(sab) / sab.length_squared(), 0.0, 1.0)
		best = min(best, p.distance_to(SECRET_FROM + sab * st) + 1.6)
	return best

static func clearing_blend(p: Vector2) -> float:
	var b := 0.0
	for k in CLEARINGS:
		var c: Vector2 = CLEARINGS[k][0]
		var r: float = CLEARINGS[k][1]
		b = max(b, 1.0 - smoothstep(r * 0.7, r + 4.0, p.distance_to(c)))
	return b

static func height(x: float, z: float) -> float:
	_ensure()
	var p := Vector2(x, z)
	var nz: float = _noise.get_noise_2d(x, z)
	var h: float = nz * 4.5 + _detail.get_noise_2d(x, z) * 0.35
	var pd := path_distance(p)
	match land_style:
		"highlands":
			# tall ridged hills; the path threads the valleys between them
			h = (1.0 - abs(nz)) * 11.0 - 4.0 + nz * 3.0
		"canyon":
			# sheer walls flank the route, so fights happen in a corridor
			h += smoothstep(8.0, 15.0, pd) * (9.0 + nz * 4.0)
		"marsh":
			# lakes sink into the land away from the route; the path stays dry
			h -= smoothstep(9.0, 18.0, pd) * clamp(0.6 - nz * 1.6, 0.0, 1.0) * 5.0
			h = max(h, WATER_LEVEL - 0.9)   # wading depth, never deep enough to drown
	var edge: float = max(abs(x), abs(z))
	h += smoothstep(58.0, 88.0, edge) * 18.0
	var low: float = _noise.get_noise_2d(x * 0.5, z * 0.5) * 1.6
	if land_style == "marsh":
		low = max(low, WATER_LEVEL + 0.5)
	var pb: float = 1.0 - smoothstep(2.5, 7.0, pd)
	h = lerp(h, low, pb * 0.85)
	var cb := clearing_blend(p)
	h = lerp(h, low, cb)
	return h

## Under water (marsh maps only): nothing is placed there.
static func wet(p: Vector2) -> bool:
	return land_style == "marsh" and height(p.x, p.y) < WATER_LEVEL + 0.2

static func path_mask(x: float, z: float) -> float:
	return 1.0 - smoothstep(1.4, 3.0, path_distance(Vector2(x, z)))

static func arena_mask(x: float, z: float) -> float:
	var c: Vector2 = CLEARINGS["arena"][0]
	return 1.0 - smoothstep(11.0, 13.0, Vector2(x, z).distance_to(c))

static func normal_at(x: float, z: float) -> Vector3:
	var e := 0.5
	var hx := height(x + e, z) - height(x - e, z)
	var hz := height(x, z + e) - height(x, z - e)
	return Vector3(-hx, 2.0 * e, -hz).normalized()

static func ground(p: Vector2) -> Vector3:
	return Vector3(p.x, height(p.x, p.y), p.y)
