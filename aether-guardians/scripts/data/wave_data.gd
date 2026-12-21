class_name WaveData
## Campaign: four sectors of the city. Global wave numbers follow the design doc:
## 1-5 Null, 6 Overlord Prime | 7-11 Void, 12 Devourer | 13-17 Marauders, 18 Warlord | 19+ mixed.

const SECTORS := [
	{"id": "sector1", "name": "NEON DISTRICT", "first_wave": 1, "waves": 6, "faction": "null", "map": 0, "time": "dusk",
	 "desc": "The Null Legion's first strike on the city's east blocks.", "reward": 400, "unlock": "tempest"},
	{"id": "sector2", "name": "HARBOR RIFT", "first_wave": 7, "waves": 6, "faction": "void", "map": 1, "time": "night",
	 "desc": "A rift has torn open over the harbour. Something is crawling through.", "reward": 600, "unlock": "nexus"},
	{"id": "sector3", "name": "SKYLINE HEIGHTS", "first_wave": 13, "waves": 6, "faction": "crimson", "map": 2, "time": "day",
	 "desc": "Marauder gunships are raiding the towers. Watch the sky.", "reward": 800, "unlock": "skyblade"},
	{"id": "sector4", "name": "SPIRE CORE", "first_wave": 19, "waves": 7, "faction": "mixed", "map": 3, "time": "storm",
	 "desc": "All three factions converge on the Spire. Hold the line.", "reward": 1200, "unlock": ""},
]

const ROSTER := {
	"null": ["null_scout", "null_infantry", "null_drone", "null_mech", "null_commander"],
	"void": ["void_crawler", "void_soldier", "void_berserker", "void_heavy", "void_elite"],
	"crimson": ["marauder_infantry", "marauder_grenadier", "glider_raider", "explosive_raider", "heavy_raider"],
}
const BOSS := {"null": "overlord_prime", "void": "devourer", "crimson": "crimson_warlord"}

static func faction_for_wave(w: int) -> String:
	if w <= 6:
		return "null"
	if w <= 12:
		return "void"
	if w <= 18:
		return "crimson"
	return "mixed"

static func is_boss_wave(w: int) -> bool:
	return w == 6 or w == 12 or w == 18 or w == 25 or (w > 25 and w % 5 == 0)

## Returns {"faction", "boss", "groups": [{"type", "count", "gap", "delay", "portal"}]}
static func build(w: int, portals: int) -> Dictionary:
	var f := faction_for_wave(w)
	var rng := RandomNumberGenerator.new()
	rng.seed = w * 7919 + 13
	var groups: Array = []
	var boss := ""
	var local := 0  # 0..4 index inside the faction block
	if w <= 18:
		local = (w - 1) % 6
	var tier = 1.0 + max(0, w - 1) * 0.06
	if f != "mixed":
		var r: Array = ROSTER[f]
		if is_boss_wave(w):
			boss = BOSS[f]
			groups.append({"type": r[1], "count": 8, "gap": 0.7, "delay": 0.0, "portal": -1})
			groups.append({"type": r[0], "count": 10, "gap": 0.5, "delay": 6.0, "portal": -1})
			groups.append({"type": boss, "count": 1, "gap": 0.0, "delay": 3.0, "portal": 0, "boss": true})
			groups.append({"type": r[3], "count": 2, "gap": 3.0, "delay": 12.0, "portal": -1})
		else:
			# introduce one new unit per wave of the block
			var avail: Array = r.slice(0, mini(local + 2, r.size()))
			var newest: String = avail[avail.size() - 1]
			var base_n := int(round(7 + local * 2.2))
			groups.append({"type": r[0], "count": base_n, "gap": 0.55, "delay": 0.0, "portal": -1})
			groups.append({"type": newest, "count": maxi(2, 3 + local - (2 if newest == r[3] or newest == r[4] else 0)), "gap": 1.1, "delay": 5.0, "portal": -1})
			if local >= 2:
				groups.append({"type": r[1], "count": base_n - 2, "gap": 0.7, "delay": 9.0, "portal": -1})
			if local >= 3:
				groups.append({"type": avail[rng.randi_range(1, avail.size() - 1)], "count": 3 + local, "gap": 0.9, "delay": 14.0, "portal": -1})
	else:
		var fs := ["null", "void", "crimson"]
		var n := 3 + mini(int((w - 19) / 2), 4)
		for i in n:
			var ff: String = fs[(w + i) % 3]
			var r: Array = ROSTER[ff]
			var t: String = r[rng.randi_range(0, r.size() - 1)]
			var cnt := 4 + rng.randi_range(0, 4) + int((w - 19) * 0.6)
			if t in ["null_mech", "null_commander", "void_heavy", "void_elite", "heavy_raider"]:
				cnt = maxi(2, cnt / 3)
			groups.append({"type": t, "count": cnt, "gap": 0.7, "delay": i * 4.5, "portal": -1})
		if is_boss_wave(w):
			var bs := ["overlord_prime", "devourer", "crimson_warlord"]
			boss = bs[(w / 5) % 3]
			groups.append({"type": boss, "count": 1, "gap": 0.0, "delay": 4.0, "portal": 0, "boss": true})
			if w >= 25:
				var b2: String = bs[((w / 5) + 1) % 3]
				groups.append({"type": b2, "count": 1, "gap": 0.0, "delay": 26.0, "portal": 1, "boss": true})
	# spread groups over the available portals
	for i in groups.size():
		if int(groups[i]["portal"]) < 0:
			groups[i]["portal"] = i % maxi(1, portals)
	return {"faction": f, "boss": boss, "groups": groups, "tier": tier}

static func hp_scale(w: int) -> float:
	return 1.0 + max(0, w - 1) * 0.11 + max(0, w - 18) * 0.06
