extends Node
## Progress and settings. Written to a temporary file first and swapped in, with the previous save kept as a backup.
var PATH := "user://save.json"
var d := {}
static func fresh() -> Dictionary:
	return {"v": 1, "res": {"fuel": 0, "scrap": 25, "wood": 6, "food": 3, "medicine": 1, "ammo": 150, "parts": 2, "rare": 0}, "medkits": 2, "repair_kits": 1, "bombs": 2, "loadout": ["ar", "shotgun", "pistol"], "guns": ["ar", "shotgun", "pistol"], "stat": {}, "feats": [], "tips": [], "daily": {}, "keys": {}, "level": 1, "xp": 0, "kills": 0,
		"armor": 0, "turret": 1, "engine": 0, "storage": 0, "wdmg": 0, "wreload": 0, "wmag": 0, "wrecoil": 0, "mechanic": false, "completed": [], "next": 0, "rank": 1.0, "best": {"score": 0, "stop": 0, "kills": 0}, "runs": 0, "run": {}, "stars": {}, "ended": false,
		"skill": {"tough": 0, "swift": 0, "medic": 0, "deadeye": 0, "rapid": 0, "bruiser": 0, "fixer": 0, "gunnery": 0, "scrapper": 0},
		"set": {"music": 0.7, "sfx": 0.9, "shake": 1.0, "quality": 0 if OS.has_feature("mobile") else 1, "fullscreen": true, "level": 1, "vibrate": true, "numbers": true, "assist": true, "tips": true, "flash": true, "hud": 1.12 if OS.has_feature("mobile") else 1.0, "sticks": 1.0, "fps": 60 if OS.has_feature("mobile") else 0, "adapt": true}}
func _ready() -> void:
	d = _read(PATH, _read(PATH + ".bak", fresh()))
	for i in 3: if d.loadout.size() != 3 or not d.guns.has(d.loadout[i]) or Defs.gun(d.loadout[i]).slot != i: d.loadout = ["ar", "shotgun", "pistol"]; break
	if d.stat.is_empty() and d.kills > 0: d.stat = {"kills": d.kills, "stops": d.completed.size(), "far": d.best.stop, "level": d.level}
	advance()
## How hard the player asked for it: story, normal, hard.
func ease(a: Array) -> float: return a[clampi(int(d.set.level), 0, 2)]
## The next stop is the first one not finished yet, so saves from before the line was extended keep working.
func advance() -> void:
	d.next = Defs.M.size() - 1
	for i in Defs.M.size(): if not d.completed.has(Defs.M[i].id): d.next = i; break
func open(i: int) -> bool: return i <= d.next or d.completed.has(Defs.M[i].id)
func sk(id: String) -> int: return d.skill.get(id, 0)
func points() -> int:
	var n: int = d.level - 1
	for k in d.skill: n -= d.skill[k]
	return maxi(n, 0)
func max_hp() -> int: return 100 + (d.level - 1) * 5 + 20 * sk("tough")
func _read(p: String, fallback: Dictionary) -> Dictionary:
	if not FileAccess.file_exists(p): return fallback
	var v = JSON.parse_string(FileAccess.get_file_as_string(p))
	if typeof(v) != TYPE_DICTIONARY or not v.has("res"): return fallback
	return _merge(fresh(), v)
func _merge(base: Dictionary, over: Dictionary) -> Dictionary:
	for k in base:
		if not over.has(k): continue
		if k in ["stars", "run", "stat", "daily", "keys"] and over[k] is Dictionary: base[k] = over[k]
		elif base[k] is Dictionary and over[k] is Dictionary: _merge(base[k], over[k])
		elif base[k] is int and over[k] is float: base[k] = int(over[k])
		elif typeof(base[k]) == typeof(over[k]): base[k] = over[k]
	return base
func store() -> void:
	var f := FileAccess.open(PATH + ".tmp", FileAccess.WRITE)
	if f == null: push_warning("could not save"); return
	f.store_string(JSON.stringify(d)); f.close()
	if FileAccess.file_exists(PATH): DirAccess.copy_absolute(PATH, PATH + ".bak")
	DirAccess.rename_absolute(PATH + ".tmp", PATH)
func reset() -> void: var s: Dictionary = d.set; d = fresh(); d.set = s; store()
func has(k: String, n: int) -> bool: return d.res.get(k, 0) >= n
func can(c: Dictionary) -> bool:
	for k in c: if not has(k, c[k]): return false
	return true
func spend(c: Dictionary) -> bool:
	if not can(c): return false
	for k in c: d.res[k] -= c[k]
	return true
func add(k: String, n: int) -> void: d.res[k] = d.res.get(k, 0) + n
func need() -> int: return 80 + (d.level - 1) * 60
func xp(n: int) -> bool:
	d.xp += n; var up := false
	while d.xp >= need(): d.xp -= need(); d.level += 1; up = true
	return up
func up_cost(u: Dictionary) -> Dictionary:
	var o := {}
	for k in u.cost: o[k] = u.cost[k] * (d[u.id] + 1)
	return o
