class_name HeroData
## Static hero definitions. Gameplay numbers live here, not in the combat code.

const ORDER := ["aether", "aegis", "tempest", "nexus", "silkstrike", "skyblade"]

const HEROES := {
	"aether": {
		"name": "AETHER", "title": "Energy Knight", "role": "Long-range damage",
		"color": Color(1.0, 0.45, 0.25), "glow": Color(0.35, 0.78, 1.0),
		"cost": 150, "hp": 900, "damage": 46.0, "range": 15.0, "interval": 1.25,
		"release": 0.42, "attack_anim": "attack", "projectile": "bolt", "proj_speed": 30.0,
		"skill": {"anim": "skill", "release": 0.45, "cooldown": 7.0, "count": 4, "damage": 34.0, "radius": 2.6},
		"ult": {"name": "CORE OVERDRIVE", "anim": "ultimate", "charge": 900.0, "release": 1.05, "duration": 1.5, "dps": 260.0, "width": 1.6, "length": 24.0},
		"scale": 2.25, "unlock": "start",
		"lore": "A knight-engineer sealed in a reactor-forged suit. Burns hot, hits from far away.",
	},
	"aegis": {
		"name": "AEGIS", "title": "Shield Guardian", "role": "Ricochet damage + knockback",
		"color": Color(0.35, 0.55, 1.0), "glow": Color(0.2, 1.0, 0.95),
		"cost": 125, "hp": 1400, "damage": 30.0, "range": 11.0, "interval": 1.5,
		"release": 0.37, "attack_anim": "attack", "projectile": "disc", "proj_speed": 22.0, "bounces": 3,
		"ult": {"name": "DISC STORM", "anim": "ultimate", "charge": 700.0, "release": 0.64, "hits": 12, "damage": 55.0, "radius": 4.5, "knockback": 3.5},
		"scale": 2.25, "unlock": "start",
		"lore": "Wields a magnetic hard-light disc that rebounds between targets and always returns.",
	},
	"tempest": {
		"name": "TEMPEST", "title": "Storm Wielder", "role": "Chain lightning, area damage",
		"color": Color(0.5, 0.75, 0.9), "glow": Color(0.2, 1.0, 0.95),
		"cost": 175, "hp": 1600, "damage": 52.0, "range": 12.0, "interval": 1.8,
		"release": 0.52, "attack_anim": "attack", "projectile": "lightning", "chain": 3, "chain_range": 5.5,
		"ult": {"name": "SKYFALL STORM", "anim": "ultimate", "charge": 1000.0, "release": 1.5, "strikes": 14, "damage": 110.0, "radius": 3.2, "area": 11.0},
		"scale": 2.32, "unlock": "sector1",
		"lore": "Bound to a crystal maul that drinks the storm. Where it falls, the street lights up.",
	},
	"nexus": {
		"name": "NEXUS", "title": "Energy Synth", "role": "Precision beam",
		"color": Color(0.35, 1.0, 0.55), "glow": Color(0.25, 1.0, 0.45),
		"cost": 160, "hp": 1000, "damage": 70.0, "range": 13.5, "interval": 1.4,
		"release": 0.32, "attack_anim": "attack", "projectile": "beam", "beam_time": 0.55,
		"ult": {"name": "PRISMATIC PULSE", "anim": "ultimate", "charge": 850.0, "release": 0.98, "damage": 300.0, "width": 2.2, "length": 30.0, "blast": 5.0},
		"scale": 2.25, "unlock": "sector2",
		"lore": "A synthetic mind grown inside the Spire's core. Focuses light into a cutting edge.",
	},
	"silkstrike": {
		"name": "SILKSTRIKE", "title": "Web Hunter", "role": "Slows and roots",
		"color": Color(1.0, 0.25, 0.35), "glow": Color(1.0, 0.2, 0.3),
		"cost": 100, "hp": 800, "damage": 14.0, "range": 10.5, "interval": 0.9,
		"release": 0.22, "attack_anim": "attack", "projectile": "web", "proj_speed": 26.0, "slow": 0.5, "slow_time": 2.6,
		"ult": {"name": "WEB DOMINION", "anim": "ultimate", "charge": 500.0, "release": 0.52, "radius": 6.0, "duration": 6.0, "slow": 0.65, "root_chance": 0.35, "damage": 10.0},
		"scale": 2.17, "unlock": "start",
		"lore": "A rooftop acrobat with twin tether launchers. Nothing gets past a street she has strung.",
	},
	"skyblade": {
		"name": "SKYBLADE", "title": "Aerial Striker", "role": "Air superiority",
		"color": Color(0.6, 0.8, 1.0), "glow": Color(0.2, 1.0, 0.95),
		"cost": 165, "hp": 950, "damage": 22.0, "range": 13.0, "interval": 0.55,
		"release": 0.26, "attack_anim": "attack", "projectile": "bolt_small", "proj_speed": 34.0, "air_bonus": 1.8, "hover": 2.2,
		"ult": {"name": "SKYFALL BARRAGE", "anim": "ultimate", "charge": 750.0, "release": 1.0, "bombs": 8, "damage": 120.0, "radius": 3.0},
		"scale": 2.17, "unlock": "sector3",
		"lore": "Test pilot of the blade-wing rig. Never touches the ground in a fight.",
	},
}

const TARGET_MODES := ["first", "nearest", "strongest", "boss"]
const TARGET_LABEL := {"first": "CLOSEST TO SPIRE", "nearest": "NEAREST", "strongest": "HIGHEST HEALTH", "boss": "BOSS PRIORITY"}

## Permanent (coin) upgrade tracks.
const STATS := ["damage", "range", "speed", "ult", "cooldown", "special"]
const STAT_LABEL := {"damage": "Damage", "range": "Range", "speed": "Attack speed", "ult": "Ultimate damage", "cooldown": "Ultimate charge", "special": "Special effect"}
const STAT_STEP := {"damage": 0.12, "range": 0.05, "speed": 0.07, "ult": 0.15, "cooldown": 0.08, "special": 0.12}
const STAT_MAX := 5

static func stat_cost(level: int) -> int:
	return [120, 260, 480, 800, 1300][clampi(level, 0, 4)]

## In-battle upgrade (energy): levels 1..3
const FIELD_COST := [0, 120, 220]
const FIELD_DMG := [1.0, 1.35, 1.8]
const FIELD_RANGE := [1.0, 1.08, 1.16]

static func xp_for_level(lv: int) -> int:
	return 100 + lv * 80

static func info(id: String) -> Dictionary:
	return HEROES[id]
