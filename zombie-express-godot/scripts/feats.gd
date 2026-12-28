class_name Feats
## Medals. Each watches one running total (or best) kept in the save, pays scrap once, and never leaves the device.
const LIST := [
	{"id": "k1", "name": "CLEARING THE LINE", "desc": "Put down 100 infected", "icon": "crosshair", "key": "kills", "n": 100, "pay": 20}, {"id": "k2", "name": "PEST CONTROL", "desc": "Put down 1,000 infected", "icon": "crosshair", "key": "kills", "n": 1000, "pay": 80}, {"id": "k3", "name": "THE VALLEY IS QUIET", "desc": "Put down 5,000 infected", "icon": "crosshair", "key": "kills", "n": 5000, "pay": 250},
	{"id": "h1", "name": "STEADY HANDS", "desc": "Land 50 killing headshots", "icon": "bullets", "key": "heads", "n": 50, "pay": 25}, {"id": "h2", "name": "ONE EACH", "desc": "Land 500 killing headshots", "icon": "bullets", "key": "heads", "n": 500, "pay": 120}, {"id": "t1", "name": "NOBODY HEARD", "desc": "Take down 15 from behind", "icon": "bowie-knife", "key": "quiet", "n": 15, "pay": 40},
	{"id": "b1", "name": "SHORT FUSE", "desc": "Kill 25 with pipe bombs", "icon": "w_PipeBomb", "key": "bombed", "n": 25, "pay": 30}, {"id": "b2", "name": "FULL HOUSE", "desc": "Kill 8 with one pipe bomb", "icon": "w_PipeBomb", "key": "blast", "n": 8, "pay": 60}, {"id": "o1", "name": "MIND THE DRUMS", "desc": "Set off 10 fuel drums", "icon": "jerrycan", "key": "drums", "n": 10, "pay": 30},
	{"id": "w1", "name": "CARPENTER", "desc": "Build 20 barricades", "icon": "barricade", "key": "built", "n": 20, "pay": 40}, {"id": "r1", "name": "NEXT OF KIN", "desc": "Lead 9 groups to the train", "icon": "person", "key": "saved", "n": 9, "pay": 60}, {"id": "x1", "name": "PUT OUT THE FIRE", "desc": "Defeat a Stoker", "icon": "shield", "key": "boss", "n": 1, "pay": 60},
	{"id": "x2", "name": "FURNACE BREAKER", "desc": "Defeat 5 Stokers", "icon": "shield", "key": "boss", "n": 5, "pay": 200}, {"id": "s1", "name": "ON THE TIMETABLE", "desc": "Clear 10 stops", "icon": "steam-locomotive", "key": "stops", "n": 10, "pay": 40}, {"id": "s2", "name": "SEASON TICKET", "desc": "Clear 50 stops", "icon": "steam-locomotive", "key": "stops", "n": 50, "pay": 200},
	{"id": "e1", "name": "FIVE DOWN THE LINE", "desc": "Clear 5 stops in one run", "icon": "sprint", "key": "far", "n": 5, "pay": 50}, {"id": "e2", "name": "NO RETURN TICKET", "desc": "Clear 10 stops in one run", "icon": "sprint", "key": "far", "n": 10, "pay": 150}, {"id": "e3", "name": "THE END OF THE MAP", "desc": "Clear 20 stops in one run", "icon": "sprint", "key": "far", "n": 20, "pay": 400},
	{"id": "d1", "name": "REGULAR SERVICE", "desc": "Play the daily run on 7 days", "icon": "cog", "key": "days", "n": 7, "pay": 100}, {"id": "l1", "name": "ENGINE DRIVER", "desc": "Reach level 15", "icon": "heart-plus", "key": "level", "n": 15, "pay": 80}, {"id": "g1", "name": "FULLY STOCKED", "desc": "Own every gun", "icon": "heavy-bullets", "key": "guns", "n": 7, "pay": 100}]
static func val(key: String) -> int: return int(Save.d.stat.get(key, 0))
static func add(key: String, n := 1) -> void:
	if n > 0: Save.d.stat[key] = val(key) + n; _check(key)
static func top(key: String, n: int) -> void:
	if n > val(key): Save.d.stat[key] = n; _check(key)
static func has(id: String) -> bool: return Save.d.feats.has(id)
static func _check(key: String) -> void:
	for f in LIST:
		if f.key != key or has(f.id) or val(key) < f.n: continue
		Save.d.feats.append(f.id); Save.add("scrap", f.pay); G.hud.medal(f)
