extends Node

# Generates crisp procedural textures & custom UI styles so the game has zero flat "programmer art"


static func make_checker_texture(col_a: Color, col_b: Color, cells: int = 8, px_size: int = 256) -> ImageTexture:
	var img := Image.create(px_size, px_size, false, Image.FORMAT_RGBA8)
	var cell_px := maxi(1, px_size / cells)
	for y in px_size:
		for x in px_size:
			var cx := (x / cell_px) % 2
			var cy := (y / cell_px) % 2
			img.set_pixel(x, y, col_a if (cx ^ cy) == 0 else col_b)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func make_asphalt_texture(px_size: int = 256) -> ImageTexture:
	var img := Image.create(px_size, px_size, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	for y in px_size:
		for x in px_size:
			var n := rng.randf_range(-0.03, 0.03)
			img.set_pixel(x, y, Color(0.20 + n, 0.23 + n, 0.29 + n, 1.0))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func make_vortex_texture(px_size: int = 256) -> ImageTexture:
	var img := Image.create(px_size, px_size, false, Image.FORMAT_RGBA8)
	var half := float(px_size) * 0.5
	for y in px_size:
		for x in px_size:
			var dx := (float(x) - half) / half
			var dy := (float(y) - half) / half
			var r := sqrt(dx * dx + dy * dy)
			if r > 1.0:
				img.set_pixel(x, y, Color(0.01, 0.01, 0.03, 1.0))
				continue
			var ang := atan2(dy, dx)
			var spiral := sin(ang * 4.0 + r * 14.0) * 0.5 + 0.5
			var depth := clampf(r, 0.0, 1.0)
			var shade := spiral * depth * 0.22
			img.set_pixel(x, y, Color(0.03 + shade * 0.4, 0.05 + shade * 0.8, 0.12 + shade * 1.4, 1.0))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func make_window_grid_texture(wall_col: Color, win_col: Color, px_size: int = 128) -> ImageTexture:
	var img := Image.create(px_size, px_size, false, Image.FORMAT_RGBA8)
	img.fill(wall_col)
	var cols := 4
	var rows := 4
	var cw := px_size / cols
	var ch := px_size / rows
	for r in rows:
		for c in cols:
			var x0 := c * cw + 6
			var y0 := r * ch + 6
			var x1 := (c + 1) * cw - 6
			var y1 := (r + 1) * ch - 6
			for y in range(y0, y1):
				for x in range(x0, x1):
					img.set_pixel(x, y, win_col)
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


static func make_shadow_disc_texture(px_size: int = 128) -> ImageTexture:
	var img := Image.create(px_size, px_size, false, Image.FORMAT_RGBA8)
	var half := float(px_size) * 0.5
	for y in px_size:
		for x in px_size:
			var dx := (float(x) - half) / half
			var dy := (float(y) - half) / half
			var r := clampf(sqrt(dx * dx + dy * dy), 0.0, 1.0)
			var alpha := pow(1.0 - r, 2.0) * 0.35
			img.set_pixel(x, y, Color(0.02, 0.04, 0.1, alpha))
	return ImageTexture.create_from_image(img)


static func style_arcade_button(btn: Button, bg: Color, radius: int = 14) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = bg
	normal.border_color = bg.darkened(0.35)
	normal.border_width_bottom = 5
	normal.border_width_top = 1
	normal.border_width_left = 1
	normal.border_width_right = 1
	normal.set_corner_radius_all(radius)
	normal.content_margin_left = 16
	normal.content_margin_right = 16
	normal.content_margin_top = 8
	normal.content_margin_bottom = 10

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = bg.lightened(0.12)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = bg.darkened(0.12)
	pressed.border_width_bottom = 2
	pressed.content_margin_top = 11

	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = bg.darkened(0.45)
	disabled.bg_color.a = 0.65

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_stylebox_override("disabled", disabled)
	btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	btn.add_theme_color_override("font_color", Color.WHITE)
	btn.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.65))
	btn.add_theme_constant_override("outline_size", 3)


static func style_progress_bar(bar: ProgressBar, fill_col: Color, radius: int = 6) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.04, 0.06, 0.12, 0.85)
	bg.set_corner_radius_all(radius)

	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_col
	fill.set_corner_radius_all(radius)

	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
