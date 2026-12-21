extends Node
## Story test driver. RS_STORY_SHOTS=<folder> saves a picture every half second from launch
## on, across scenes. RS_STORY_DO="3:Skip,12:Begin" presses the button whose text contains
## the word at that many seconds after launch.
var _t := 0.0
var _n := 0
var _todo: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for s in OS.get_environment("RS_STORY_DO").split(",", false):
		_todo.append([float(s.get_slice(":", 0)), s.get_slice(":", 1)])

func _process(d: float) -> void:
	_t += d / maxf(Engine.time_scale, 0.01)
	if not _todo.is_empty() and _t >= _todo[0][0]:
		var want: String = _todo.pop_front()[1]
		var hit := false
		for b in get_tree().root.find_children("*", "Button", true, false):
			if want in b.text and b.is_visible_in_tree():
				b.pressed.emit()
				hit = true
				break
		print("STORYTEST %.1f press %s -> %s" % [_t, want, hit])
	if _t > _n * 0.5:
		get_viewport().get_texture().get_image().save_jpg("%s/%03d.jpg" % [OS.get_environment("RS_STORY_SHOTS"), _n])
		_n += 1
