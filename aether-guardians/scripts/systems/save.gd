extends Node
## Persistent meta-progression: coins, hero unlocks/XP/levels, permanent stat upgrades, campaign, settings.

const PATH := "user://aether_save.json"
const VERSION := 1

var data := {}

func _ready() -> void:
	load_game()
	if OS.get_environment("AG_FRESH") == "1":
		reset()

func defaults() -> Dictionary:
	var heroes := {}
	for id in HeroData.ORDER:
		var unlocked: bool = HeroData.HEROES[id]["unlock"] == "start"
		heroes[id] = {"unlocked": unlocked, "xp": 0, "level": 1, "stats": {"damage": 0, "range": 0, "speed": 0, "ult": 0, "cooldown": 0, "special": 0}}
	return {
		"version": VERSION, "coins": 250, "heroes": heroes, "cleared": [], "best_endless": 0,
		"settings": {"music": 0.7, "sfx": 0.9, "quality": 1 if OS.has_feature("mobile") else 2, "shake": true, "damage_numbers": true},
		"stats": {"kills": 0, "bosses": 0, "waves": 0},
	}

func reset() -> void:
	data = defaults()
	save_game()

func load_game() -> void:
	data = defaults()
	if not FileAccess.file_exists(PATH):
		return
	var f := FileAccess.open(PATH, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		_merge(data, parsed)

func _merge(into: Dictionary, src: Dictionary) -> void:
	for k in src.keys():
		if into.has(k) and into[k] is Dictionary and src[k] is Dictionary:
			_merge(into[k], src[k])
		else:
			into[k] = src[k]

func save_game() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))

# ---- helpers
func coins() -> int:
	return int(data["coins"])

func add_coins(n: int) -> void:
	data["coins"] = coins() + n

func spend(n: int) -> bool:
	if coins() < n:
		return false
	data["coins"] = coins() - n
	save_game()
	return true

func hero(id: String) -> Dictionary:
	return data["heroes"][id]

func is_unlocked(id: String) -> bool:
	return bool(hero(id)["unlocked"])

func unlocked_heroes() -> Array:
	var out := []
	for id in HeroData.ORDER:
		if is_unlocked(id):
			out.append(id)
	return out

func stat_level(id: String, stat: String) -> int:
	return int(hero(id)["stats"][stat])

func stat_mult(id: String, stat: String) -> float:
	return 1.0 + HeroData.STAT_STEP[stat] * stat_level(id, stat) + (hero_level(id) - 1) * (0.04 if stat == "damage" else 0.0)

func hero_level(id: String) -> int:
	return int(hero(id)["level"])

## Returns number of levels gained.
func add_xp(id: String, amount: int) -> int:
	var h := hero(id)
	h["xp"] = int(h["xp"]) + amount
	var gained := 0
	while int(h["xp"]) >= HeroData.xp_for_level(int(h["level"])) and int(h["level"]) < 30:
		h["xp"] = int(h["xp"]) - HeroData.xp_for_level(int(h["level"]))
		h["level"] = int(h["level"]) + 1
		gained += 1
	return gained

func is_cleared(sector_id: String) -> bool:
	return sector_id in data["cleared"]

func sector_available(i: int) -> bool:
	return i == 0 or is_cleared(WaveData.SECTORS[i - 1]["id"])

func setting(k: String) -> Variant:
	return data["settings"][k]

func set_setting(k: String, v: Variant) -> void:
	data["settings"][k] = v
	save_game()
