extends Node

const PATH := "user://realm_save.cfg"
var cfg := ConfigFile.new()

func _ready() -> void:
	cfg.load(PATH)

func get_value(key: String, default: Variant) -> Variant:
	return cfg.get_value("save", key, default)

func set_value(key: String, value: Variant) -> void:
	cfg.set_value("save", key, value)
	cfg.save(PATH)

## Erases progress but keeps the player's settings (graphics, controls, sound).
func reset() -> void:
	var keep := {}
	if cfg.has_section("save"):
		for k in cfg.get_section_keys("save"):
			if k.begins_with("opt_") or k == "muted":
				keep[k] = cfg.get_value("save", k)
	cfg = ConfigFile.new()
	for k in keep:
		cfg.set_value("save", k, keep[k])
	cfg.save(PATH)
