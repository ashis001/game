class_name EnemyData

const FACTIONS := {
	"null": {"name": "NULL LEGION", "desc": "Rogue AI war machines", "color": Color(1.0, 0.25, 0.2), "portal": Color(1.0, 0.25, 0.15)},
	"void": {"name": "VOID DOMINION", "desc": "Interdimensional invaders", "color": Color(0.8, 0.35, 1.0), "portal": Color(0.7, 0.2, 1.0)},
	"crimson": {"name": "CRIMSON MARAUDERS", "desc": "Sky raiders with explosives", "color": Color(1.0, 0.55, 0.15), "portal": Color(1.0, 0.45, 0.1)},
}

## hp, speed (m/s), dmg (to Spire per hit), rate (s), range (m, for ranged), reward (energy), coins
## kind: "ground" | "air". ranged units may stop to shoot heroes in range.
const ENEMIES := {
	# ---- Null Legion
	"null_scout":     {"name": "Null Scout", "faction": "null", "hp": 70, "speed": 4.6, "dmg": 6, "rate": 0.8, "reward": 8, "scale": 1.35, "kind": "ground", "attack": "melee"},
	"null_infantry":  {"name": "Null Infantry", "faction": "null", "hp": 150, "speed": 2.6, "dmg": 10, "rate": 1.2, "reward": 12, "scale": 1.4, "kind": "ground", "attack": "ranged", "hero_range": 8.0, "hero_dmg": 14},
	"null_mech":      {"name": "Heavy Null Mech", "faction": "null", "hp": 620, "speed": 1.5, "dmg": 30, "rate": 1.8, "reward": 30, "scale": 1.45, "kind": "ground", "attack": "ranged", "armor": 0.25, "hero_range": 10.0, "hero_dmg": 36},
	"null_drone":     {"name": "Flying Null Drone", "faction": "null", "hp": 110, "speed": 3.6, "dmg": 8, "rate": 1.0, "reward": 12, "scale": 1.5, "kind": "air", "attack": "ranged", "hover": 5.5},
	"null_commander": {"name": "Null Commander", "faction": "null", "hp": 900, "speed": 2.0, "dmg": 34, "rate": 1.5, "reward": 45, "scale": 1.55, "kind": "ground", "attack": "ranged", "armor": 0.15, "hero_range": 10.0, "hero_dmg": 30, "aura": "shield"},
	"overlord_prime": {"name": "OVERLORD PRIME", "faction": "null", "hp": 9000, "speed": 1.05, "dmg": 120, "rate": 2.2, "reward": 300, "scale": 2.9, "kind": "ground", "attack": "slam", "armor": 0.3, "boss": true,
						"title": "The Machine That Rewrote Itself"},
	# ---- Void Dominion
	"void_soldier":   {"name": "Void Soldier", "faction": "void", "hp": 190, "speed": 2.7, "dmg": 12, "rate": 1.2, "reward": 13, "scale": 1.4, "kind": "ground", "attack": "ranged", "hero_range": 8.0, "hero_dmg": 16},
	"void_berserker": {"name": "Void Berserker", "faction": "void", "hp": 300, "speed": 4.2, "dmg": 24, "rate": 0.9, "reward": 18, "scale": 1.45, "kind": "ground", "attack": "melee", "enrage": true},
	"void_heavy":     {"name": "Void Heavy", "faction": "void", "hp": 900, "speed": 1.4, "dmg": 38, "rate": 1.9, "reward": 34, "scale": 1.45, "kind": "ground", "attack": "ranged", "armor": 0.3, "hero_range": 9.0, "hero_dmg": 40},
	"void_crawler":   {"name": "Void Crawler", "faction": "void", "hp": 95, "speed": 5.2, "dmg": 10, "rate": 0.7, "reward": 7, "scale": 1.7, "kind": "ground", "attack": "melee", "swarm": true},
	"void_elite":     {"name": "Void Elite", "faction": "void", "hp": 1250, "speed": 2.1, "dmg": 40, "rate": 1.5, "reward": 50, "scale": 1.55, "kind": "ground", "attack": "ranged", "armor": 0.2, "hero_range": 11.0, "hero_dmg": 44, "regen": 18.0},
	"devourer":       {"name": "THE DEVOURER", "faction": "void", "hp": 14000, "speed": 1.15, "dmg": 160, "rate": 2.5, "reward": 380, "scale": 2.3, "kind": "ground", "attack": "slam", "armor": 0.25, "boss": true,
						"title": "Hunger Between Worlds"},
	# ---- Crimson Marauders
	"marauder_infantry":  {"name": "Marauder Infantry", "faction": "crimson", "hp": 210, "speed": 3.3, "dmg": 13, "rate": 1.0, "reward": 14, "scale": 1.4, "kind": "ground", "attack": "ranged", "hero_range": 8.5, "hero_dmg": 16},
	"marauder_grenadier": {"name": "Marauder Grenadier", "faction": "crimson", "hp": 320, "speed": 2.6, "dmg": 26, "rate": 2.2, "reward": 20, "scale": 1.4, "kind": "ground", "attack": "ranged", "hero_range": 11.0, "hero_dmg": 34, "splash": 2.5},
	"glider_raider":      {"name": "Glider Raider", "faction": "crimson", "hp": 260, "speed": 4.8, "dmg": 14, "rate": 1.0, "reward": 18, "scale": 1.45, "kind": "air", "attack": "ranged", "hover": 4.5},
	"heavy_raider":       {"name": "Heavy Raider", "faction": "crimson", "hp": 1150, "speed": 1.6, "dmg": 40, "rate": 0.5, "reward": 38, "scale": 1.45, "kind": "ground", "attack": "ranged", "armor": 0.3, "hero_range": 9.5, "hero_dmg": 10},
	"explosive_raider":   {"name": "Explosive Raider", "faction": "crimson", "hp": 240, "speed": 4.4, "dmg": 140, "rate": 1.0, "reward": 16, "scale": 1.4, "kind": "ground", "attack": "suicide", "blast": 4.0},
	"crimson_warlord":    {"name": "CRIMSON WARLORD", "faction": "crimson", "hp": 16000, "speed": 1.5, "dmg": 140, "rate": 1.4, "reward": 420, "scale": 1.8, "kind": "air", "attack": "ranged", "armor": 0.25, "boss": true, "hover": 7.0,
							"title": "Queen of the Burning Sky", "hero_range": 14.0, "hero_dmg": 60, "splash": 3.5},
}

static func info(id: String) -> Dictionary:
	return ENEMIES[id]
