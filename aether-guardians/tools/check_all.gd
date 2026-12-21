extends SceneTree
func _init() -> void:
	var files := []
	_scan("res://scripts", files)
	for f in files:
		var s = load(f)
		if s == null:
			print("FAILED ", f)
	print("CHECKED ", files.size())
	quit()
func _scan(d: String, out: Array) -> void:
	for f in DirAccess.get_files_at(d):
		if f.ends_with(".gd"):
			out.append(d + "/" + f)
	for sub in DirAccess.get_directories_at(d):
		_scan(d + "/" + sub, out)
