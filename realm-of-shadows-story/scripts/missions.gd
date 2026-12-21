class_name Missions
extends RefCounted
## Daily missions: three fresh goals every day, picked from a pool by the date seed, so
## everyone gets the same set on the same day (good for "come back tomorrow" retention).
## Game code reports events with `Missions.track("kills", 1)`; progress lives in the save.
## Rewards scale with the campaign level; finishing all three pays a gem bonus.

const POOL := [
	{"id": "kills", "text": "Defeat %d skeletons", "goal": [25, 40, 60]},
	{"id": "elites", "text": "Defeat %d elite enemies", "goal": [2, 3, 5]},
	{"id": "camps", "text": "Clear %d enemy camps", "goal": [3, 4, 6]},
	{"id": "boss", "text": "Defeat %d level guardians", "goal": [1, 1, 2]},
	{"id": "parries", "text": "Land %d perfect parries", "goal": [5, 8, 12]},
	{"id": "powers", "text": "Cast your Power %d times", "goal": [5, 8, 12]},
	{"id": "coins", "text": "Earn %d coins", "goal": [400, 800, 1500]},
	{"id": "chests", "text": "Open %d chests", "goal": [3, 5, 7]},
	{"id": "stars", "text": "Finish %d levels with 3 stars", "goal": [1, 1, 2]},
	{"id": "nopotion", "text": "Beat %d guardians without drinking a potion", "goal": [1, 1, 1]},
	{"id": "levels", "text": "Complete %d levels", "goal": [1, 2, 3]},
	{"id": "upgrade", "text": "Buy %d upgrades at the Blacksmith or Shrine", "goal": [2, 3, 4]},
]
const ALL_DONE_GEMS := 15

## Called with the finished mission's text, for a toast.
static var on_complete := Callable()

static func _day() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)

## Today's three missions: [{id, text, goal, reward, progress, claimed}].
static func today() -> Array:
	var day := _day()
	if int(Save.get_value("mis_day", -1)) != day:
		_roll(day)
	return Save.get_value("mis_list", [])

static func _roll(day: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = day * 2654435761
	var ids := range(POOL.size())
	var picked: Array = []
	while picked.size() < 3:
		var i: int = ids[rng.randi() % ids.size()]
		ids.erase(i)
		picked.append(i)
	var lvl := int(Save.get_value("campaign_level", 1))
	var list: Array = []
	for slot in 3:
		var m: Dictionary = POOL[picked[slot]]
		var goal: int = m["goal"][slot]
		if m["id"] == "coins":
			goal = Balance.round_price(goal * Balance.coin_scale(lvl))
		list.append({
			"id": m["id"], "text": (m["text"] % goal).replace("1 levels", "1 level").replace("1 level guardians", "1 level guardian").replace("1 guardians", "1 guardian"), "goal": goal, "progress": 0, "claimed": false,
			"reward": Balance.round_price((150 + 100 * slot) * Balance.coin_scale(lvl)),
		})
	Save.set_value("mis_day", day)
	Save.set_value("mis_list", list)
	Save.set_value("mis_bonus", false)

static func track(id: String, amount := 1) -> void:
	var list := today()
	var changed := false
	for m in list:
		if m["id"] != id or m["progress"] >= m["goal"]:
			continue
		m["progress"] = mini(m["goal"], m["progress"] + amount)
		changed = true
		if m["progress"] >= m["goal"] and on_complete.is_valid():
			on_complete.call(m["text"])
	if changed:
		Save.set_value("mis_list", list)

static func ready_count() -> int:
	var n := 0
	for m in today():
		if m["progress"] >= m["goal"] and not m["claimed"]:
			n += 1
	return n

## Pays mission `i` (mult 2 after a rewarded ad). Returns coins paid.
static func claim(i: int, mult := 1) -> int:
	var list := today()
	var m: Dictionary = list[i]
	if m["claimed"] or m["progress"] < m["goal"]:
		return 0
	m["claimed"] = true
	Save.set_value("mis_list", list)
	var paid: int = m["reward"] * mult
	Shop.grant_coins(paid)
	Sfx.play("buy")
	return paid

static func all_claimed() -> bool:
	for m in today():
		if not m["claimed"]:
			return false
	return true

static func claim_bonus() -> bool:
	if not all_claimed() or Save.get_value("mis_bonus", false):
		return false
	Save.set_value("mis_bonus", true)
	Shop.gems += ALL_DONE_GEMS
	return true

static func hours_left() -> int:
	var now := Time.get_unix_time_from_system()
	return int(ceil(((_day() + 1) * 86400.0 - now) / 3600.0))
