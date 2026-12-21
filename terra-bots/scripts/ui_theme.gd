extends Node


static func style_arcade_button(btn: Button, bg: Color, radius: int = 12) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = bg
	normal.border_color = bg.darkened(0.42)
	normal.border_width_bottom = 5
	normal.border_width_top = 3
	normal.border_width_left = 2
	normal.border_width_right = 2
	normal.shadow_color = Color(0, 0, 0, 0.28)
	normal.shadow_size = 3
	normal.shadow_offset = Vector2(0, 2)
	normal.set_corner_radius_all(radius)
	normal.content_margin_left = 10
	normal.content_margin_right = 10
	normal.content_margin_top = 6
	normal.content_margin_bottom = 8

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = bg.lightened(0.14)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = bg.darkened(0.12)
	pressed.border_width_bottom = 2
	pressed.content_margin_top = 9

	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color(0.28, 0.32, 0.38, 0.85)
	disabled.border_color = Color(0.18, 0.20, 0.24, 0.9)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_outline_color", Color(0.08, 0.06, 0.04, 0.9))
	btn.add_theme_constant_override("outline_size", 4)


static func style_pill_panel(panel: PanelContainer, bg: Color, border: Color, radius: int = 16) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.border_width_top = 3
	sb.border_width_bottom = 4
	sb.border_width_left = 3
	sb.border_width_right = 3
	sb.shadow_color = Color(0, 0, 0, 0.30)
	sb.shadow_size = 4
	sb.shadow_offset = Vector2(0, 2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", sb)


static func make_label(txt: String, font_sz: int, col: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", font_sz)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.03, 0.9))
	l.add_theme_constant_override("outline_size", 4)
	return l
