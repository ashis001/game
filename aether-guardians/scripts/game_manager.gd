extends Node3D
## GameManager: top-level flow. Menu (3D hero showcase) -> Sector select / Heroes / Settings -> Battle -> results.

var battle: Battle
var stage: Node3D
var ui: CanvasLayer
var screen := ""
var showcase_id := "aether"
var showcase: CharModel
var _pedestal_ring: MeshInstance3D
var _last_sector := 0
var _last_endless := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.get_environment("AG_AUTO") == "1":
		var s := int(OS.get_environment("AG_SECTOR")) if OS.get_environment("AG_SECTOR") != "" else 0
		start_battle(s, false)
		return
	show_menu()
	if OS.get_environment("AG_SCREEN") == "heroes":
		show_heroes()

# ------------------------------------------------------------------ 3D showcase stage

func _build_stage() -> void:
	if stage:
		return
	stage = Node3D.new()
	add_child(stage)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.02, 0.03, 0.07)
	sm.sky_horizon_color = Color(0.08, 0.12, 0.2)
	sm.ground_bottom_color = Color(0.01, 0.01, 0.02)
	sm.ground_horizon_color = Color(0.08, 0.12, 0.2)
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.42, 0.55)
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.08
	env.fog_enabled = true
	env.fog_light_color = Color(0.05, 0.08, 0.14)
	env.fog_density = 0.02
	we.environment = env
	stage.add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35, 30, 0)
	key.light_energy = 1.4
	key.light_color = Color(1.0, 0.92, 0.85)
	key.shadow_enabled = true
	stage.add_child(key)
	var rim := OmniLight3D.new()
	rim.position = Vector3(-2.5, 3.5, -2.5)
	rim.light_color = Color(0.3, 0.8, 1.0)
	rim.light_energy = 4.0
	rim.omni_range = 9.0
	stage.add_child(rim)
	var rim2 := OmniLight3D.new()
	rim2.position = Vector3(2.8, 1.5, -1.5)
	rim2.light_color = Color(1.0, 0.45, 0.25)
	rim2.light_energy = 2.0
	rim2.omni_range = 7.0
	stage.add_child(rim2)
	# pedestal
	var ped := MeshInstance3D.new()
	var cy := CylinderMesh.new()
	cy.top_radius = 1.6; cy.bottom_radius = 1.8; cy.height = 0.4; cy.radial_segments = 48
	ped.mesh = cy
	ped.position.y = -0.2
	ped.material_override = Mats.std(Color(0.12, 0.14, 0.18), 0.85, 0.3)
	stage.add_child(ped)
	_pedestal_ring = MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(4, 4); q.orientation = PlaneMesh.FACE_Y
	_pedestal_ring.mesh = q
	_pedestal_ring.material_override = Mats.shader("res://shaders/ring.gdshader", {"color": UIKit.CYAN, "width": 0.06, "fade": 1.0})
	_pedestal_ring.position.y = 0.02
	stage.add_child(_pedestal_ring)
	var floor_mi := MeshInstance3D.new()
	var pm := PlaneMesh.new(); pm.size = Vector2(60, 60)
	floor_mi.mesh = pm
	floor_mi.position.y = -0.4
	floor_mi.material_override = Mats.std(Color(0.03, 0.04, 0.06), 0.5, 0.4)
	stage.add_child(floor_mi)
	# distant skyline silhouettes
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 26:
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		var h := rng.randf_range(4, 16)
		bm.size = Vector3(rng.randf_range(1.5, 3.5), h, rng.randf_range(1.5, 3))
		b.mesh = bm
		var a := rng.randf_range(-1.2, 1.2) + PI
		var r := rng.randf_range(14, 24)
		b.position = Vector3(sin(a) * r, h * 0.5 - 0.4, cos(a) * r)
		b.material_override = Mats.std(Color(0.05, 0.07, 0.11), 0.2, 0.6)
		stage.add_child(b)
	var cam := Camera3D.new()
	cam.name = "cam"
	cam.fov = 34
	stage.add_child(cam)
	cam.position = Vector3(-1.2, 1.75, 5.6)
	cam.look_at(Vector3(-1.35, 1.25, 0))
	cam.make_current()
	_set_showcase(showcase_id)

func _set_showcase(id: String) -> void:
	showcase_id = id
	if showcase:
		showcase.queue_free()
	showcase = CharModel.new()
	stage.add_child(showcase)
	var D: Dictionary = HeroData.HEROES[id]
	showcase.setup(id, D["color"].lightened(0.3), D["glow"], true)
	showcase.scale = Vector3.ONE * 1.0
	showcase.position.y = D.get("hover", 0.0) * 0.3
	showcase.rotation.y = 0.35
	showcase.play("victory" if showcase.has("victory") else "idle", 1.0, 0.0, true)
	(_pedestal_ring.material_override as ShaderMaterial).set_shader_parameter("color", D["glow"])
	get_tree().create_timer(max(0.1, showcase.length("victory"))).timeout.connect(func():
		if is_instance_valid(showcase) and showcase_id == id:
			showcase.play("idle"))

var _shot_i := 0
var _shot_clock := 0.0

## AG_SHOTS="5,12,30" + AG_SHOT_DIR: save screenshots at those (real) seconds, then quit after the last.
func _shots(delta: float) -> void:
	var spec := OS.get_environment("AG_SHOTS")
	if spec == "":
		return
	_shot_clock += delta / max(Engine.time_scale, 0.001)
	var times := spec.split(",")
	if _shot_i < times.size() and _shot_clock >= float(times[_shot_i]):
		var img := get_viewport().get_texture().get_image()
		img.save_png("%s/shot_%02d.png" % [OS.get_environment("AG_SHOT_DIR"), _shot_i])
		_shot_i += 1
		if _shot_i >= times.size():
			get_tree().quit()

func _process(delta: float) -> void:
	_shots(delta)
	if showcase and is_instance_valid(showcase) and screen != "battle":
		showcase.rotation.y += delta * (0.25 if screen == "heroes" else 0.12)
	if _pedestal_ring and is_instance_valid(_pedestal_ring):
		_pedestal_ring.rotation.y += delta * 0.5

func _clear_ui() -> void:
	if ui:
		ui.queue_free()
	ui = CanvasLayer.new()
	ui.layer = 10
	add_child(ui)

# ------------------------------------------------------------------ main menu

func show_menu() -> void:
	screen = "menu"
	_build_stage()
	stage.visible = true
	(stage.get_node("cam") as Camera3D).make_current()
	Audio.music("music_menu")
	_clear_ui()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	_vignette(root)
	var v := VBoxContainer.new()
	v.position = Vector2(110, 50)
	v.add_theme_constant_override("separation", 12)
	root.add_child(v)
	var t1 := UIKit.label("AETHER", 84, Color(0.95, 0.97, 1.0), true)
	t1.add_theme_constant_override("outline_size", 12)
	v.add_child(t1)
	var t2 := UIKit.label("GUARDIANS", 46, UIKit.CYAN, true)
	t2.add_theme_constant_override("outline_size", 8)
	v.add_child(t2)
	v.add_child(UIKit.label("TOWER UNDER SIEGE", 18, UIKit.MUTED, true))
	var gap := Control.new(); gap.custom_minimum_size = Vector2(0, 26)
	v.add_child(gap)
	var b1 := UIKit.button("CAMPAIGN", 26, UIKit.CYAN, 340, 64)
	b1.pressed.connect(show_sectors)
	v.add_child(b1)
	var b2 := UIKit.button("HEROES", 22, UIKit.CYAN, 340, 56)
	b2.pressed.connect(show_heroes)
	v.add_child(b2)
	var endless_ok := Save.is_cleared("sector4")
	var b3 := UIKit.button("ENDLESS SIEGE" + ("" if endless_ok else "  🔒"), 20, UIKit.GOLD, 340, 52)
	b3.disabled = not endless_ok
	b3.pressed.connect(func(): start_battle(3, true))
	v.add_child(b3)
	var b4 := UIKit.button("SETTINGS", 20, UIKit.CYAN, 340, 52)
	b4.pressed.connect(show_settings)
	v.add_child(b4)
	_coin_badge(root)
	var info := UIKit.label("%s — %s" % [HeroData.HEROES[showcase_id]["name"], HeroData.HEROES[showcase_id]["title"]], 18, UIKit.MUTED, true, HORIZONTAL_ALIGNMENT_RIGHT)
	info.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	info.position = Vector2(-420, -50)
	info.custom_minimum_size = Vector2(400, 0)
	root.add_child(info)

func _vignette(root: Control) -> void:
	var g := Gradient.new()
	g.set_color(0, Color(0.0, 0.01, 0.03, 0.92))
	g.set_color(1, Color(0.0, 0.01, 0.03, 0.0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0, 0.5)
	gt.fill_to = Vector2(0.6, 0.5)
	var tr := TextureRect.new()
	tr.texture = gt
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tr)

func _coin_badge(root: Control) -> void:
	var p := UIKit.panel(UIKit.GOLD.darkened(0.3), -0.12)
	p.anchor_left = 1.0
	p.anchor_right = 1.0
	p.offset_left = -214
	p.offset_right = -24
	p.offset_top = 24
	root.add_child(p)
	var h := HBoxContainer.new()
	p.add_child(h)
	var ci := Control.new(); ci.custom_minimum_size = Vector2(28, 32)
	ci.draw.connect(func(): UIKit.draw_icon(ci, "coin", Vector2(14, 16), 12, UIKit.GOLD))
	h.add_child(ci)
	var l := UIKit.label(str(Save.coins()), 26, UIKit.GOLD, true)
	l.name = "coins"
	h.add_child(l)
	p.name = "coinbadge"

func _back_button(root: Control, cb: Callable) -> void:
	var b := UIKit.button("◀  BACK", 18, UIKit.CYAN, 150, 48)
	b.position = Vector2(24, 20)
	b.pressed.connect(cb)
	root.add_child(b)

# ------------------------------------------------------------------ sector select

func show_sectors() -> void:
	screen = "sectors"
	_clear_ui()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.01, 0.03, 0.78)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	_back_button(root, show_menu)
	_coin_badge(root)
	var title := UIKit.label("SELECT SECTOR", 40, UIKit.TEXT, true, HORIZONTAL_ALIGNMENT_CENTER)
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.position = Vector2(-300, 26)
	title.custom_minimum_size = Vector2(600, 0)
	root.add_child(title)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(cc)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	cc.add_child(row)
	for i in WaveData.SECTORS.size():
		row.add_child(_sector_card(i))

func _sector_card(i: int) -> Control:
	var S: Dictionary = WaveData.SECTORS[i]
	var avail := Save.sector_available(i)
	var cleared := Save.is_cleared(S["id"])
	var f: String = S["faction"]
	var fcol: Color = EnemyData.FACTIONS[f]["color"] if f != "mixed" else Color(1, 0.4, 0.3)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UIKit.panel_style(fcol if avail else Color(0.2, 0.22, 0.25), UIKit.PANEL, 0.0, 4, 2))
	p.custom_minimum_size = Vector2(250, 380)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	v.add_child(UIKit.label("SECTOR %d" % (i + 1), 16, UIKit.MUTED, true))
	var nm := UIKit.label(S["name"], 28, UIKit.TEXT if avail else UIKit.MUTED, true)
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD
	v.add_child(nm)
	var fn: String = "ALL FACTIONS" if f == "mixed" else EnemyData.FACTIONS[f]["name"]
	v.add_child(UIKit.label(fn, 16, fcol.lightened(0.2), true))
	v.add_child(UIKit.label("Waves %d – %d" % [S["first_wave"], S["first_wave"] + S["waves"] - 1], 15, UIKit.MUTED))
	var d := UIKit.label(S["desc"], 15, UIKit.TEXT)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD
	d.custom_minimum_size = Vector2(220, 0)
	v.add_child(d)
	var sp := Control.new(); sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sp)
	var rw := UIKit.label("Reward  %d coins" % S["reward"], 15, UIKit.GOLD, true)
	v.add_child(rw)
	if S["unlock"] != "":
		var u: String = S["unlock"]
		v.add_child(UIKit.label("Unlocks %s" % HeroData.HEROES[u]["name"], 15, HeroData.HEROES[u]["glow"], true))
	var b := UIKit.button("REPLAY" if cleared else ("DEPLOY" if avail else "LOCKED"), 20, fcol if avail else UIKit.MUTED, 220, 52)
	b.disabled = not avail
	b.pressed.connect(func(): start_battle(i, false))
	v.add_child(b)
	if cleared:
		v.add_child(UIKit.label("✓ SECURED", 15, UIKit.GREEN, true))
	return p

# ------------------------------------------------------------------ hero collection / upgrades

func show_heroes() -> void:
	screen = "heroes"
	_clear_ui()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	_vignette(root)
	_back_button(root, show_menu)
	_coin_badge(root)
	var D: Dictionary = HeroData.HEROES[showcase_id]
	var unlocked := Save.is_unlocked(showcase_id)
	# left column: name, lore, upgrade tracks
	var p := UIKit.panel(D["glow"].darkened(0.4))
	p.position = Vector2(24, 84)
	p.custom_minimum_size = Vector2(470, 0)
	root.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	var nm := UIKit.label(D["name"], 46, D["glow"].lightened(0.25), true)
	nm.add_theme_constant_override("outline_size", 8)
	v.add_child(nm)
	v.add_child(UIKit.label("%s  ·  %s" % [D["title"], D["role"]], 17, UIKit.MUTED, true))
	var lore := UIKit.label(D["lore"], 15, UIKit.TEXT)
	lore.autowrap_mode = TextServer.AUTOWRAP_WORD
	lore.custom_minimum_size = Vector2(440, 0)
	v.add_child(lore)
	if unlocked:
		var h := Save.hero(showcase_id)
		var lv := HBoxContainer.new()
		lv.add_child(UIKit.label("LEVEL %d" % int(h["level"]), 18, UIKit.GOLD, true))
		var xb := UIKit.bar(UIKit.GOLD, 200, 10)
		xb.value = float(h["xp"]) / HeroData.xp_for_level(int(h["level"]))
		xb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		lv.add_child(xb)
		v.add_child(lv)
		v.add_child(UIKit.label("ULTIMATE: %s" % D["ult"]["name"], 16, D["glow"], true))
		for st in HeroData.STATS:
			v.add_child(_stat_row(st))
	else:
		var how := ""
		for S in WaveData.SECTORS:
			if S["unlock"] == showcase_id:
				how = "Secure %s to unlock." % S["name"]
		v.add_child(UIKit.label("LOCKED — " + how, 18, UIKit.RED, true))
	# bottom: roster strip
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	row.position = Vector2(-330, -108)
	row.add_theme_constant_override("separation", 10)
	root.add_child(row)
	for id in HeroData.ORDER:
		var tb := TextureButton.new()
		tb.texture_normal = UIKit.portrait(id)
		tb.ignore_texture_size = true
		tb.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		tb.custom_minimum_size = Vector2(100, 96)
		tb.modulate = Color(1, 1, 1) if Save.is_unlocked(id) else Color(0.3, 0.3, 0.35)
		var frame := Panel.new()
		frame.set_anchors_preset(Control.PRESET_FULL_RECT)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var sb := UIKit.panel_style(HeroData.HEROES[id]["glow"] if id == showcase_id else Color(0.2, 0.25, 0.3), Color(0, 0, 0, 0), 0.0, 4, 3 if id == showcase_id else 1)
		frame.add_theme_stylebox_override("panel", sb)
		tb.add_child(frame)
		tb.pressed.connect(func():
			Audio.play("click")
			_set_showcase(id)
			show_heroes())
		row.add_child(tb)

func _stat_row(st: String) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	var l := UIKit.label(HeroData.STAT_LABEL[st], 15, UIKit.TEXT)
	l.custom_minimum_size = Vector2(140, 0)
	h.add_child(l)
	var lvl := Save.stat_level(showcase_id, st)
	var pips := Control.new()
	pips.custom_minimum_size = Vector2(110, 30)
	pips.draw.connect(func():
		for k in HeroData.STAT_MAX:
			var c := UIKit.CYAN if k < lvl else Color(0.15, 0.2, 0.25)
			pips.draw_rect(Rect2(k * 21, 9, 17, 12), c))
	h.add_child(pips)
	if lvl >= HeroData.STAT_MAX:
		h.add_child(UIKit.label("MAX", 15, UIKit.GOLD, true))
	else:
		var cost := HeroData.stat_cost(lvl)
		var b := UIKit.button("%d" % cost, 15, UIKit.GOLD, 110, 36)
		b.disabled = Save.coins() < cost
		b.pressed.connect(func():
			if Save.spend(cost):
				Save.hero(showcase_id)["stats"][st] = lvl + 1
				Save.save_game()
				Audio.play("confirm")
				show_heroes())
		h.add_child(b)
	return h

# ------------------------------------------------------------------ settings

func show_settings() -> void:
	screen = "settings"
	_clear_ui()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.01, 0.03, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	_back_button(root, show_menu)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(cc)
	var p := UIKit.panel(UIKit.CYAN)
	cc.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	p.add_child(v)
	v.add_child(UIKit.label("SETTINGS", 36, UIKit.TEXT, true))
	v.add_child(SettingsPanel.build())
	var r := UIKit.button("RESET PROGRESS", 15, UIKit.RED, 220, 42)
	r.pressed.connect(func():
		if r.text == "TAP AGAIN TO CONFIRM":
			Save.reset()
			show_menu()
		else:
			r.text = "TAP AGAIN TO CONFIRM")
	v.add_child(r)

# ------------------------------------------------------------------ battle flow

func start_battle(sector_i: int, endless: bool) -> void:
	_last_sector = sector_i
	_last_endless = endless
	screen = "battle"
	if ui:
		ui.queue_free()
		ui = null
	if stage:
		stage.visible = false
		# WorldEnvironment must not compete with the battle's
		stage.queue_free()
		stage = null
		showcase = null
	if battle:
		battle.queue_free()
	get_tree().paused = false
	battle = Battle.new()
	add_child(battle)
	var S: Dictionary = WaveData.SECTORS[sector_i].duplicate()
	if endless:
		S = {"id": "", "name": "ENDLESS SIEGE", "first_wave": 19, "waves": 999, "faction": "mixed", "map": 3, "time": "storm", "reward": 0, "unlock": ""}
	battle.start(S, endless)

func restart_battle() -> void:
	start_battle(_last_sector, _last_endless)

func return_to_menu() -> void:
	get_tree().paused = false
	if battle:
		battle.queue_free()
		battle = null
	show_menu()
