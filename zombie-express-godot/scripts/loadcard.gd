class_name LoadCard extends ColorRect
## Shown while a place is being built: its name, the line so far and a tip.
const TIPS := ["Crouch and stay behind them: a quiet strike from the back kills at once.", "They forget you if you break their line of sight. Then they search where they last saw you.", "Short bursts hit heads. Spraying does not.", "Every shot is heard. Every sprint is heard too.", "Spend wood on barricades beside the train. The horde tears at whatever stands in its way.", "Between waves the workshop car has ammunition and kits.", "A shotgun takes the legs off a walker. It will still crawl.", "A screamer calls everything within earshot. Shoot it first.", "Shove with the rifle to break out of a crowd.", "Exploders hurt the infected as much as they hurt you.", "Repair a car before it burns: a destroyed car stays destroyed.", "Standing still and aiming tightens your shots.", "Brutes raise the club before they strike. Roll sideways, not back.", "Skill points come with every level. Spend them in the Skills page.", "The pistol never runs out. Switch to it instead of standing empty."]
var _n: Label; var _t: Label; var _bar: ColorRect; var _a := 1.0; var _on := true
func _ready() -> void:
	color = Color(0.03, 0.035, 0.035); set_anchors_and_offsets_preset(PRESET_FULL_RECT); process_mode = PROCESS_MODE_ALWAYS
	var v := VBoxContainer.new(); v.set_anchors_and_offsets_preset(PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_theme_constant_override("separation", 14); add_child(v)
	_n = _lab(v, 92, Hud.INK, preload("res://fonts/BebasNeue-Regular.ttf")); _t = _lab(v, 26, Color(0.72, 0.72, 0.68), preload("res://fonts/Oswald.ttf")); _n.text = "ZOMBIE EXPRESS"
	_bar = ColorRect.new(); _bar.color = Hud.ORANGE; _bar.custom_minimum_size = Vector2(120, 4); _bar.size_flags_horizontal = SIZE_SHRINK_CENTER; v.add_child(_bar)
func _lab(p: Node, s: int, c: Color, f: Font) -> Label: var l := Label.new(); l.add_theme_font_override("font", f); l.add_theme_font_size_override("font_size", s); l.add_theme_color_override("font_color", c); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; p.add_child(l); return l
func open(id: String) -> void:
	for m in Defs.M: if m.level == id: _n.text = m.place.to_upper(); break
	_t.text = TIPS.pick_random(); _on = true; _a = 1.0; modulate.a = 1.0; visible = true
func shut() -> void: _on = false
func _process(dt: float) -> void:
	if not visible: return
	if not _on: _a = move_toward(_a, 0, minf(dt, 0.05) * 2.2); modulate.a = _a; visible = _a > 0
