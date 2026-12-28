class_name Bag
## What the player keeps between games: coins, weapons, level and learned powers. Change prices and strength here only.
const WEAPON := {
	"bamboo": {"name": "Bamboo Staff", "text": "Light and quick", "power": 1.0, "reach": 2.1, "price": 0, "glow": Color(1.0, 0.80, 0.42)},
	"iron": {"name": "Iron Staff", "text": "Heavy blows push raiders far", "power": 1.35, "reach": 2.1, "price": 90, "glow": Color(1.0, 0.55, 0.25), "file": "iron_staff"},
	"spear": {"name": "Leaf Spear", "text": "Strikes from far away", "power": 1.5, "reach": 2.8, "price": 180, "glow": Color(0.55, 1.0, 0.55), "file": "leaf_spear"},
	"storm": {"name": "Storm Staff", "text": "The third blow calls lightning", "power": 1.65, "reach": 2.2, "price": 420, "glow": Color(0.45, 0.75, 1.0), "file": "storm_staff"}}
const BOON := {
	"might": ["Strong Arms", "+15% damage", Color(1.0, 0.5, 0.25)], "heart": ["Banyan Heart", "+25 health", Color(0.45, 0.9, 0.35)],
	"ember": ["Ember Staff", "Blows set raiders on fire", Color(1.0, 0.65, 0.15)], "wind": ["Wind Feet", "Run faster, dodge more often", Color(0.5, 0.9, 1.0)],
	"dew": ["Morning Dew", "Every blow heals you a little", Color(0.6, 1.0, 0.8)], "leap": ["Great Leap", "Leap power fills 35% faster", Color(1.0, 0.85, 0.35)]}
const MAX := 5
static var stage := 1; static var wild := {} # the level reached; the jungle: seed, freed camps, seen places, last camp
static var path := "user://dhira_save.cfg"; static var ready := false
static var coins := 0; static var level := 1; static var xp := 0; static var points := 0; static var weapon := "bamboo"; static var owned := {"bamboo": 1}; static var boons := {}
static func open() -> void:
	if ready: return
	ready = true; var c := ConfigFile.new(); if path == "" or c.load(path) != OK: return
	coins = c.get_value("d", "coins", 0); level = c.get_value("d", "level", 1); xp = c.get_value("d", "xp", 0); points = c.get_value("d", "points", 0); owned = c.get_value("d", "owned", {"bamboo": 1}); boons = c.get_value("d", "boons", {}); weapon = c.get_value("d", "weapon", "bamboo"); stage = c.get_value("d", "stage", 1); wild = c.get_value("d", "wild", {})
	if not WEAPON.has(weapon) or not owned.has(weapon): weapon = "bamboo"
static func save() -> void:
	if path == "": return
	var c := ConfigFile.new(); for n in ["coins", "level", "xp", "points", "owned", "boons", "weapon", "stage", "wild"]: c.set_value("d", n, {"coins": coins, "level": level, "xp": xp, "points": points, "owned": owned, "boons": boons, "weapon": weapon, "stage": stage, "wild": wild}[n])
	c.save(path)
static func need() -> int: return 25 + 15 * (level - 1)
static func boon(n: String) -> int: return boons.get(n, 0)
static func power() -> float: return WEAPON[weapon].power * (1.0 + 0.12 * (owned[weapon] - 1)) * (1.0 + 0.15 * boon("might")) * (1.0 + 0.04 * (level - 1))
static func health() -> float: return 100.0 + 25.0 * boon("heart") + 5.0 * (level - 1)
static func price(n: String) -> int: return WEAPON[n].price if not owned.has(n) else int(round(45.0 * pow(1.45, owned[n] - 1) * (1.0 + WEAPON[n].price / 300.0) / 5.0) * 5)
static func buy(n: String) -> bool:
	if owned.get(n, 0) >= MAX or coins < price(n): return false
	coins -= price(n); owned[n] = owned.get(n, 0) + 1; weapon = n; save(); return true
