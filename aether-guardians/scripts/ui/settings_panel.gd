class_name SettingsPanel
## Settings rows (music, sfx, graphics quality, screen shake, damage numbers), reused by menu and pause.

static func build() -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.add_child(_slider("MUSIC", "music"))
	v.add_child(_slider("SOUND FX", "sfx"))
	var q := HBoxContainer.new()
	q.add_child(_name("GRAPHICS"))
	var names := ["LOW", "MEDIUM", "HIGH"]
	for i in 3:
		var b := UIKit.button(names[i], 15, UIKit.CYAN, 84, 38)
		b.toggle_mode = true
		b.button_pressed = int(Save.setting("quality")) == i
		b.pressed.connect(func():
			Save.set_setting("quality", i)
			for c in q.get_children():
				if c is Button:
					c.button_pressed = c == b)
		q.add_child(b)
	v.add_child(q)
	v.add_child(_toggle("SCREEN SHAKE", "shake"))
	v.add_child(_toggle("DAMAGE NUMBERS", "damage_numbers"))
	return v

static func _name(t: String) -> Label:
	var l := UIKit.label(t, 16, UIKit.MUTED, true)
	l.custom_minimum_size = Vector2(150, 0)
	return l

static func _slider(t: String, key: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_child(_name(t))
	var s := HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = float(Save.setting(key))
	s.custom_minimum_size = Vector2(240, 36)
	s.value_changed.connect(func(v):
		Save.data["settings"][key] = v
		Audio.refresh_volume())
	s.drag_ended.connect(func(_c): Save.save_game())
	h.add_child(s)
	return h

static func _toggle(t: String, key: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_child(_name(t))
	var b := UIKit.button("ON" if bool(Save.setting(key)) else "OFF", 15, UIKit.CYAN, 90, 38)
	b.pressed.connect(func():
		Save.set_setting(key, not bool(Save.setting(key)))
		b.text = "ON" if bool(Save.setting(key)) else "OFF")
	h.add_child(b)
	return h
