class_name UIKit
## Premium futuristic UI building blocks: dark metal panels, cyan edges, angled buttons, condensed type.

const CYAN := Color(0.3, 0.85, 1.0)
const CYAN_DIM := Color(0.18, 0.45, 0.6)
const GOLD := Color(1.0, 0.8, 0.35)
const RED := Color(1.0, 0.3, 0.28)
const GREEN := Color(0.35, 1.0, 0.6)
const PANEL := Color(0.045, 0.06, 0.085, 0.92)
const TEXT := Color(0.88, 0.94, 1.0)
const MUTED := Color(0.55, 0.65, 0.75)

static var _font: Font
static var _font_bold: Font

static func font(bold := false) -> Font:
	if bold and _font_bold:
		return _font_bold
	if not bold and _font:
		return _font
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Avenir Next Condensed", "DIN Condensed", "Roboto Condensed", "sans-serif-condensed", "Arial Narrow", "Helvetica Neue", "sans-serif"])
	f.font_weight = 700 if bold else 500
	f.antialiasing = TextServer.FONT_ANTIALIASING_GRAY
	f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
	if bold:
		_font_bold = f
	else:
		_font = f
	return f

static func panel_style(border := CYAN_DIM, bg := PANEL, skew := 0.0, radius := 3, bw := 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.border_width_top = bw + 1
	s.set_corner_radius_all(radius)
	s.skew = Vector2(skew, 0)
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 6
	s.content_margin_left = 14; s.content_margin_right = 14
	s.content_margin_top = 8; s.content_margin_bottom = 8
	s.anti_aliasing = true
	return s

static func panel(border := CYAN_DIM, skew := 0.0) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", panel_style(border, PANEL, skew))
	return p

static func label(text: String, size := 18, col := TEXT, bold := false, align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font(bold))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 4 if size >= 20 else 3)
	l.horizontal_alignment = align
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func button(text: String, size := 20, accent := CYAN, min_w := 180.0, min_h := 52.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_w, min_h)
	b.add_theme_font_override("font", font(true))
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_pressed_color", accent)
	b.add_theme_color_override("font_disabled_color", Color(0.4, 0.45, 0.5))
	var n := panel_style(accent.darkened(0.35), Color(0.06, 0.09, 0.13, 0.95), -0.18)
	var h := panel_style(accent, Color(0.08, 0.14, 0.2, 0.98), -0.18)
	var p := panel_style(accent, Color(accent.r * 0.25, accent.g * 0.25, accent.b * 0.3, 1.0), -0.18)
	var d := panel_style(Color(0.2, 0.22, 0.25), Color(0.05, 0.06, 0.07, 0.9), -0.18)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", h)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("disabled", d)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(func(): Audio.play("click"))
	return b

static func bar_style(col: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(2)
	return s

static func bar(col: Color, w := 200.0, h := 14.0) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.custom_minimum_size = Vector2(w, h)
	pb.show_percentage = false
	pb.max_value = 1.0
	pb.step = 0.0
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.02, 0.03, 0.04, 0.85)
	bg.border_color = Color(col.r, col.g, col.b, 0.5)
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(2)
	pb.add_theme_stylebox_override("background", bg)
	pb.add_theme_stylebox_override("fill", bar_style(col))
	pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return pb

static func portrait(id: String) -> Texture2D:
	return load("res://assets/portraits/%s.png" % id)

## Small vector icons drawn into a Control (energy bolt, coin, skull, wave, shield).
static func draw_icon(ci: CanvasItem, kind: String, c: Vector2, r: float, col: Color) -> void:
	match kind:
		"energy":
			var pts := PackedVector2Array([c + Vector2(0.15, -1.0) * r, c + Vector2(-0.55, 0.15) * r, c + Vector2(-0.05, 0.15) * r,
				c + Vector2(-0.2, 1.0) * r, c + Vector2(0.55, -0.2) * r, c + Vector2(0.05, -0.2) * r])
			ci.draw_colored_polygon(pts, col)
		"coin":
			ci.draw_circle(c, r, col.darkened(0.3))
			ci.draw_circle(c, r * 0.75, col)
			ci.draw_rect(Rect2(c - Vector2(r * 0.15, r * 0.45), Vector2(r * 0.3, r * 0.9)), col.darkened(0.35))
		"skull":
			ci.draw_circle(c - Vector2(0, r * 0.15), r * 0.75, col)
			ci.draw_rect(Rect2(c + Vector2(-r * 0.45, r * 0.2), Vector2(r * 0.9, r * 0.55)), col)
			ci.draw_circle(c + Vector2(-r * 0.3, -r * 0.15), r * 0.2, Color(0, 0, 0, 0.9))
			ci.draw_circle(c + Vector2(r * 0.3, -r * 0.15), r * 0.2, Color(0, 0, 0, 0.9))
		"spire":
			var p2 := PackedVector2Array([c + Vector2(0, -1.0) * r, c + Vector2(0.35, 0.2) * r, c + Vector2(0.6, 1.0) * r,
				c + Vector2(-0.6, 1.0) * r, c + Vector2(-0.35, 0.2) * r])
			ci.draw_colored_polygon(p2, col)
			ci.draw_circle(c + Vector2(0, -0.1) * r, r * 0.22, Color(1, 1, 1))
		"pause":
			ci.draw_rect(Rect2(c + Vector2(-0.5, -0.6) * r, Vector2(0.32, 1.2) * r), col)
			ci.draw_rect(Rect2(c + Vector2(0.18, -0.6) * r, Vector2(0.32, 1.2) * r), col)
		"star":
			var p3 := PackedVector2Array()
			for i in 10:
				var a := -PI / 2 + i * PI / 5
				p3.append(c + Vector2(cos(a), sin(a)) * (r if i % 2 == 0 else r * 0.45))
			ci.draw_colored_polygon(p3, col)
