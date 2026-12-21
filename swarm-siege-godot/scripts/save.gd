extends Node
## Autoload "Save": offline persistence via a local ConfigFile under user://.
## No network, no accounts — everything lives on-device.

const PATH := "user://swarm_siege_save.cfg"
const SECTION := "progress"

var _cfg := ConfigFile.new()

func _ready() -> void:
	_cfg.load(PATH) # Fine if it doesn't exist yet; ConfigFile just stays empty.

func _persist() -> void:
	_cfg.save(PATH)

func get_coins() -> int:
	return int(_cfg.get_value(SECTION, "coins", 0))

func set_coins(value: int) -> void:
	_cfg.set_value(SECTION, "coins", max(0, value))
	_persist()

func get_level() -> int:
	return int(_cfg.get_value(SECTION, "level", 1))

func set_level(value: int) -> void:
	_cfg.set_value(SECTION, "level", value)
	_persist()

func get_upgrades() -> Dictionary:
	var fallback := {"recruits": 0, "ferocity": 0, "luck": 0}
	var raw = _cfg.get_value(SECTION, "upgrades", fallback)
	if typeof(raw) != TYPE_DICTIONARY:
		return fallback
	for k in fallback.keys():
		if not raw.has(k):
			raw[k] = fallback[k]
	return raw

func set_upgrades(value: Dictionary) -> void:
	_cfg.set_value(SECTION, "upgrades", value)
	_persist()

func get_muted() -> bool:
	return bool(_cfg.get_value(SECTION, "muted", false))

func set_muted(value: bool) -> void:
	_cfg.set_value(SECTION, "muted", value)
	_persist()
