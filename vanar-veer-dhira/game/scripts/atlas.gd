class_name Atlas extends Control
## The big map: opened with a tap on the small one. Drag to look around; the game waits.
var hunt: Hunt; var land: ColorRect; var ways: Control; var world := Vector2.ZERO; const PX := 1.15
static func open_(h: Hunt) -> void: var a := Atlas.new(); a.hunt = h; a.process_mode = Node.PROCESS_MODE_ALWAYS; h.menu_open = a; h.hud.release(); h.hud.controls(false); h.get_tree().paused = true; h.hud.add_child(a)
func _ready() -> void:
	world = hunt._pos(); size = get_viewport_rect().size; land = Chart.back(size); add_child(land); ways = Control.new(); ways.size = size; ways.mouse_filter = MOUSE_FILTER_IGNORE; add_child(ways); ways.draw.connect(_draw_all); _lay(); modulate.a = 0.0; create_tween().tween_property(self, "modulate:a", 1.0, 0.2)
	var t: Label = hunt.hud._label(34, Color(1.0, 0.92, 0.7)); t.text = "The Deep Jungle"; t.position = Vector2(34, 20); add_child(t); var s: Label = hunt.hud._label(20, Color(0.9, 1.0, 0.85)); s.text = "Camps freed: %d      Places found: %d" % [Bag.wild.freed, Bag.wild.seen.size()]; s.position = Vector2(34, 66); add_child(s)
	var b := Button.new(); b.name = "Back"; b.text = "Back to the jungle"; b.add_theme_font_size_override("font_size", 24); b.custom_minimum_size = Vector2(270, 60); b.focus_mode = Control.FOCUS_NONE; add_child(b); b.position = Vector2(size.x - 300, 22); b.pressed.connect(close)
	var x := 40.0; for k in [["camp", false, "Raider camp"], ["camp", true, "Freed camp"], ["treasure", false, "Treasure"], ["fruit", false, "Mangoes"], ["pool", false, "Pool"], ["stones", false, "Old stones"]]: var l: Label = hunt.hud._label(19, Color.WHITE); l.text = k[2]; l.position = Vector2(x + 24, size.y - 48); add_child(l); key.append([k[0], k[1], Vector2(x + 4, size.y - 34)]); x += 44 + l.get_minimum_size().x + 24
var key := []
func close() -> void: get_tree().paused = false; hunt.menu_open = null; hunt.hud.controls(true); queue_free()
func _lay() -> void: Chart.lay(land.material, world, 0.0, size / PX); ways.queue_redraw()
func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenDrag: world -= e.relative / PX; _lay()
	elif e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT: world -= e.relative / PX; _lay()
func _draw_all() -> void:
	Chart.paint(ways, hunt, size / 2.0, world, 0.0, PX, size.x / 2.0 + 60.0, 1.0); Chart.arrow(ways, Chart.spot_(hunt._pos(), size / 2.0, world, 0.0, PX), PI - hunt.d.model.rotation.y, 1.2); ways.draw_rect(Rect2(0, size.y - 66, size.x, 66), Color(0.02, 0.05, 0.03, 0.75)); ways.draw_rect(Rect2(0, 0, size.x, 100), Color(0.02, 0.05, 0.03, 0.6)); for k in key: Chart.mark(ways, k[0], k[1], k[2], 0.95)
