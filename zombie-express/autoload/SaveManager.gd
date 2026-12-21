extends Node

const SAVE_VERSION := 1
const SAVE_PATH := "user://zombie_express_save.json"


func save_game(data: Dictionary, path: String = SAVE_PATH) -> bool:
	data["version"] = SAVE_VERSION
	data["timestamp"] = Time.get_unix_time_from_system()
	var txt := JSON.stringify(data, "\t")
	if txt.is_empty():
		return false

	var tmp := path + ".tmp"
	var bak := path + ".bak"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(txt)
	f.close()

	if FileAccess.file_exists(path):
		var old := FileAccess.get_file_as_bytes(path)
		if not old.is_empty():
			var bf := FileAccess.open(bak, FileAccess.WRITE)
			if bf != null:
				bf.store_buffer(old)
				bf.close()
	else:
		var bf := FileAccess.open(bak, FileAccess.WRITE)
		if bf != null:
			bf.store_string(txt)
			bf.close()

	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(path))
	if err != OK:
		var df := FileAccess.open(path, FileAccess.WRITE)
		if df == null:
			return false
		df.store_string(txt)
		df.close()
	return true


func load_game(path: String = SAVE_PATH) -> Dictionary:
	var d := _try_load(path)
	if not d.is_empty():
		return d
	return _try_load(path + ".bak")


func _try_load(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var txt := FileAccess.get_file_as_string(path)
	if txt.is_empty():
		return {}
	var parsed: Variant = JSON.parse_string(txt)
	if parsed is Dictionary and parsed.has("version"):
		return parsed
	return {}
