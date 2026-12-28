class_name Story extends Node3D
## The beats of First Watch: lessons on the path, then the chariot, the silent conch and Kalanakha.
var lv; var on := true; var air: AudioStreamPlayer; var state := ""; var chariot: Node3D; var kala: Node3D; var skip := false; var finished := false; var from_tower := false
var d: Dhira:
	get: return lv.dhira
var hud: Hud:
	get: return lv.hud
func stop() -> void: on = false
func sound(n: String, db := -6.0, loop := false) -> AudioStreamPlayer:
	var a := AudioStreamPlayer.new(); var s: AudioStreamWAV = load("res://assets/sound/" + n + ".wav"); a.stream = s; a.volume_db = db
	if loop: s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(s.get_length() * s.mix_rate)
	add_child(a); a.play(); return a
func wait(t: float) -> void: await get_tree().create_timer(t).timeout
func line(who: String, text: String, t: float) -> void: hud.say(who, text); await wait(t); hud.say("", "")
func z_reach(z: float) -> void:
	while on and d.global_position.z > z: await get_tree().physics_frame
func _ready() -> void: _run()
func _run() -> void:
	await get_tree().process_frame
	if from_tower: on = true; hud.fade.color.a = 0.0; air = sound("morning", -12, true); _chariot_scene(); return
	if not on: return
	air = sound("morning", -12, true); d.frozen = true; hud.controls(false); create_tween().tween_property(hud.fade, "color:a", 0.0, 2.0)
	await wait(1.2); await line("Ajji's voice", "A lookout has only one job, Dhira. When you see something wrong, make a sound. Even if your hand shakes.", 5.5)
	d.frozen = false; hud.controls(true); hud.task.text = "Walk to Gilu   ·   left thumb moves, right thumb looks around"; state = "walk"
	await z_reach(60.5); if not on: return
	_gilu("Talk"); hud.task.text = "Follow the path to the watch tower"; line("Gilu", "First watch! First watch! Come, the tower is at the end of the ridge!", 4.0); await wait(3.0); _gilu("Run"); _hop(26.5)
	await z_reach(31.0); if not on: return
	_gilu("Point"); hud.task.text = "Jump over the fallen trunk"; line("Gilu", "A tree fell in the night. Jump!", 3.0)
	await z_reach(22.0); if not on: return
	_gilu("Run"); _hop(-70.0); hud.task.text = "Go to the watch tower"
	await z_reach(-14.0); line("Dhira", "Ajji's conch feels heavy today.", 3.5)
	await z_reach(-66.0); if not on: return
	_gilu("Cheer"); hud.task.text = "Climb the ladder: walk into it and keep going up"
	while on and d.global_position.y < lv.tower.y + 7.0 or d.climbing: await get_tree().physics_frame
	if on: await _chariot_scene()
func _gilu(n: String) -> void: var a: AnimationPlayer = lv.gilu.find_children("*", "AnimationPlayer", true, false)[0]; a.get_animation(n).loop_mode = Animation.LOOP_LINEAR; a.play(n, 0.2)
func _hop(z: float) -> void: # Gilu runs ahead along the edge of the path
	var g: Node3D = lv.gilu
	while on and g.position.z > z: var nz := g.position.z - get_physics_process_delta_time() * 5.0; g.position = Ridge.at(Ridge.path_x(nz) + 1.0, nz); g.rotation.y = PI; await get_tree().physics_frame
	g.rotation.y = 0.0; _gilu("Idle")
func shot(from: Vector3, to: Vector3, t := 0.0, from2 := Vector3.ZERO, to2 := Vector3.ZERO, fov := 50.0) -> void:
	d.cam.fov = fov; d.cam.global_position = from; d.cam.look_at(to)
	if t > 0.0: var w := create_tween().set_trans(Tween.TRANS_SINE); w.tween_method(func(k: float): d.cam.global_position = from.lerp(from2, k); d.cam.look_at(to.lerp(to2, k)), 0.0, 1.0, t)
func dark(v: float, t: float) -> void:
	create_tween().tween_method(lv.set_gloom, lv.gloom, v, t)
func _chariot_scene() -> void:
	state = "scene"; d.frozen = true; d.cam_free = false; d.first_person(false); hud.controls(false); hud.task.text = ""; var o: Vector3 = lv.tower + Vector3(0, 7.25, 0)
	d.velocity = Vector3.ZERO; d.global_position = o + Vector3(0, 0, -1.1); d.model.rotation.y = PI; d.play("Idle"); if d.staff: d.staff.visible = false
	shot(o + Vector3(0.9, 1.75, 2.2), o + Vector3(-0.2, 1.5, -3.0), 5.0, o + Vector3(0.7, 1.7, 1.5), o + Vector3(-0.4, 1.7, -5.0)); await line("Dhira", "I can see everything from here...", 3.0)
	var r := sound("chariot", -3); create_tween().tween_property(air, "volume_db", -40.0, 2.0); dark(1.0, 3.5); state = "dark"; await wait(2.5)
	# far across the valley: only a dark shape and a cry (story rule 5)
	chariot = _make_chariot(); add_child(chariot); var a := o + Vector3(-120, 12, -165); var b := o + Vector3(170, 24, -185); chariot.position = a; chariot.look_at(b); create_tween().tween_property(chariot, "position", b, 13.0)
	var w := create_tween(); w.tween_method(func(_k: float): d.cam.global_position = o + Vector3(1.0, 1.55, 0.9); d.cam.fov = 32.0; d.cam.look_at(chariot.global_position + Vector3(6, -4, 0)), 0.0, 1.0, 6.0); state = "chariot"; await wait(3.0); await line("", "Far away, someone calls for help.", 3.2); w.kill()
	shot(o + Vector3(0.55, 1.45, -2.3), o + Vector3(0, 1.32, -0.9), 3.0, o + Vector3(0.4, 1.42, -2.0), o + Vector3(0, 1.32, -0.9), 38.0); d.look_face("EyesWide", 1.0); d.look_face("BrowUp", 0.8); d.look_face("Sad", 0.75); state = "face"; await line("Dhira", "Something is wrong. I have to make a sound!", 3.0)
	hud.controls(true); hud.one("blow", "Blow the conch"); hud.pressed["blow"] = false; state = "ask"; var left := 9.0
	while not hud.take("blow") and left > 0.0: left -= get_process_delta_time(); await get_tree().process_frame
	hud.one("", ""); hud.controls(false); d.play("BlowConch", 0.25); state = "conch"; shot(o + Vector3(1.5, 1.45, -2.6), o + Vector3(0, 1.2, -0.9), 6.0, o + Vector3(0.75, 1.4, -2.2), o + Vector3(0, 1.28, -0.9), 42.0); await wait(1.9)
	d.anim.pause(); sound("breath", -8); d.look_face("Sad", 0.9); var hold := d.anim.current_animation_position # the hands shake, no sound comes
	for i in 60: d.anim.seek(hold + sin(i * 1.9) * 0.035, true); await wait(0.045)
	await line("", "Only breath. The conch stays silent.", 2.6); d.play("Idle", 0.6); d.look_face("EyesWide", 1.0); d.look_face("Sad", 0.7)
	kala = _make_kala(); add_child(kala); var k0 := o + Vector3(-16, 1.5, -40); var k1 := o + Vector3(-0.7, 0.0, -7.2); kala.position = k0; kala.scale = Vector3.ONE * 1.35; var kt := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT); kt.tween_property(kala, "position", k1, 2.6); state = "kala"
	shot(o + Vector3(1.05, 1.75, 1.35), o + Vector3(-0.7, 1.75, -6.0), 7.0, o + Vector3(0.85, 1.7, 0.8), o + Vector3(-0.8, 2.0, -6.0), 46.0); await wait(2.6); await line("Kalanakha", "A watchman with no voice! Ha ha ha!", 3.4)
	shot(o + Vector3(0.7, 1.0, -4.6), k1 + Vector3(0.2, 1.85, 0), 3.4, o + Vector3(0.45, 1.2, -4.9), k1 + Vector3(0.2, 1.95, 0), 40.0); state = "kala_close"; await line("Kalanakha", "Stay quiet, little one. It suits you.", 3.4)
	create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN).tween_property(kala, "position", o + Vector3(120, 70, -190), 4.0); shot(o + Vector3(-1.4, 1.7, 1.9), o + Vector3(0.6, 1.8, -5.0), 4.5, o + Vector3(-1.2, 1.8, 2.3), o + Vector3(2.0, 3.0, -5.0)); state = "leave"; await wait(4.0)
	chariot.queue_free(); kala.queue_free(); dark(0.35, 3.0); create_tween().tween_property(air, "volume_db", -16.0, 3.0); await line("Dhira", "I saw it... and I said nothing.", 3.6)
	state = "end"; create_tween().tween_property(hud.fade, "color:a", 0.78, 1.5); await wait(1.4); _card(); state = "card"; finished = true
func _card() -> void:
	var b := VBoxContainer.new(); b.set_anchors_and_offsets_preset(Control.PRESET_CENTER); b.grow_horizontal = Control.GROW_DIRECTION_BOTH; b.grow_vertical = Control.GROW_DIRECTION_BOTH; b.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_theme_constant_override("separation", 16); hud.add_child(b)
	for l in [["LEVEL 1", 22, Color(0.98, 0.78, 0.4)], ["First Watch", 58, Color(1, 0.96, 0.86)], ["The conch stayed silent. Nobody knows, except Dhira.", 24, Color(0.9, 0.9, 0.85)]]: var t := hud._label(l[1], l[2]); t.text = l[0]; t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; b.add_child(t)
	var p := Button.new(); p.text = "Play again"; p.add_theme_font_size_override("font_size", 26); p.custom_minimum_size = Vector2(240, 64); p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; p.pressed.connect(func(): get_tree().reload_current_scene()); b.add_child(p)
func _make_chariot() -> Node3D: # a far silhouette: car, canopy, wheels, long smoke behind
	var n := Node3D.new(); var m := StandardMaterial3D.new(); m.albedo_color = Color(0.03, 0.02, 0.03); m.roughness = 0.7; m.disable_fog = true
	for p in [[Vector3(5, 1.2, 11), Vector3(0, 0, 0)], [Vector3(5.4, 2.4, 0.6), Vector3(0, 1.6, -5.2)], [Vector3(0.5, 2.2, 10), Vector3(2.5, 1.5, 0)], [Vector3(0.5, 2.2, 10), Vector3(-2.5, 1.5, 0)], [Vector3(1.0, 0.7, 9), Vector3(0, 0.2, -9)]]: var b := BoxMesh.new(); b.size = p[0]; b.material = m; var i := MeshInstance3D.new(); i.mesh = b; i.position = p[1]; n.add_child(i)
	for q in [[-2.0, -3.0], [2.0, -3.0], [-2.0, 3.5], [2.0, 3.5]]: var c := CylinderMesh.new(); c.top_radius = 0.18; c.bottom_radius = 0.18; c.height = 6.0; c.material = m; var i := MeshInstance3D.new(); i.mesh = c; i.position = Vector3(q[0], 3.6, q[1]); n.add_child(i)
	for r in 3: var c := CylinderMesh.new(); c.radial_segments = 8; c.bottom_radius = 4.6 - r * 1.5; c.top_radius = 2.6 - r * 1.2 if r < 2 else 0.05; c.height = 1.7; c.material = m; var i := MeshInstance3D.new(); i.mesh = c; i.position = Vector3(0, 7.2 + r * 1.6, 0); n.add_child(i)
	for x in [-3.2, 3.2]: var t := TorusMesh.new(); t.inner_radius = 2.3; t.outer_radius = 2.9; t.material = m; var i := MeshInstance3D.new(); i.mesh = t; i.rotation.z = PI / 2; i.position = Vector3(x, -0.4, 1.5); n.add_child(i)
	n.add_child(smoke(160, 5.0, 9.0, Vector3(0, 0.6, 1), Color(0.05, 0.03, 0.05, 0.75), Color(0.75, 0.2, 0.05, 0.9))); return n
func _make_kala() -> Node3D:
	var n := Node3D.new(); var s: Node3D = load("res://assets/characters/Kalanakha_static.glb").instantiate(); s.position.y = 0.95; n.add_child(s)
	for m: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		var o := m.mesh.surface_get_material(0) as BaseMaterial3D; var q := ShaderMaterial.new(); q.shader = load("res://shaders/wings.gdshader"); q.set_shader_parameter("tex", o.albedo_texture); m.material_override = q
	var l := OmniLight3D.new(); l.light_color = Color(0.75, 0.82, 1.0); l.light_energy = 1.6; l.omni_range = 7.0; l.position = Vector3(0.6, 1.6, 2.0); n.add_child(l); n.add_child(smoke(50, 1.6, 1.3, Vector3(0, -0.6, 0), Color(0.05, 0.03, 0.05, 0.6), Color(0.4, 0.12, 0.05, 0.6))); return n
func smoke(count: int, life: float, size: float, dir: Vector3, c: Color, hot: Color) -> CPUParticles3D:
	var p := CPUParticles3D.new(); p.amount = count; p.lifetime = life; p.local_coords = false; p.direction = dir; p.spread = 25; p.gravity = Vector3.ZERO; p.initial_velocity_min = size * 0.2; p.initial_velocity_max = size * 0.5; p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE; p.emission_sphere_radius = size * 0.3; p.scale_amount_min = 0.6; p.scale_amount_max = 1.3
	var cu := Curve.new(); cu.add_point(Vector2(0, 0.4)); cu.add_point(Vector2(1, 1)); p.scale_amount_curve = cu; var g := Gradient.new(); g.offsets = PackedFloat32Array([0.0, 0.12, 1.0]); g.colors = PackedColorArray([hot, c, Color(c, 0.0)]); p.color_ramp = g
	var q := QuadMesh.new(); q.size = Vector2.ONE * size; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; m.vertex_color_use_as_albedo = true; m.disable_fog = true; var t := GradientTexture2D.new(); t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(0.5, 0.0); var tg := Gradient.new(); tg.colors = PackedColorArray([Color(1, 1, 1, 0.8), Color(1, 1, 1, 0)]); t.gradient = tg; m.albedo_texture = t; q.material = m; p.mesh = q; return p
