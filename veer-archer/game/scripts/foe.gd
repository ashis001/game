class_name Foe extends CharacterBody3D
## One raider: comes closer, waits for its turn, shows a red ring, strikes. Beaten raiders turn to smoke (story rule 8).
const KIND := {
	"soldier": {"file": "FootSoldier", "hp": 58.0, "dmg": 9.0, "speed": 3.9, "reach": 1.9, "girth": 0.35, "blow": "Strike", "tall": 2.0, "xp": 10, "coins": 6},
	"hound": {"file": "Hellhound", "hp": 36.0, "dmg": 10.0, "speed": 6.0, "reach": 2.3, "girth": 0.5, "blow": "Pounce", "tall": 1.4, "xp": 8, "coins": 5},
	"lizard": {"file": "LizardWarrior", "hp": 98.0, "dmg": 12.0, "speed": 4.0, "reach": 2.1, "girth": 0.45, "blow": "Strike", "tall": 2.3, "xp": 20, "coins": 12},
	"shaman": {"file": "GoblinShaman", "hp": 44.0, "dmg": 12.0, "speed": 2.6, "reach": 9.0, "girth": 0.35, "blow": "Strike", "tall": 1.8, "xp": 16, "coins": 10},
	"gargoyle": {"file": "Gargoyle", "hp": 54.0, "dmg": 11.0, "speed": 5.4, "reach": 2.3, "girth": 0.5, "blow": "Pounce", "tall": 1.6, "xp": 14, "coins": 9},
	"minotaur": {"file": "Minotaur", "hp": 480.0, "dmg": 18.0, "speed": 3.3, "reach": 2.8, "girth": 0.75, "blow": "Strike", "tall": 2.4, "xp": 90, "coins": 90},
	"troll": {"file": "CaveTroll", "hp": 620.0, "dmg": 20.0, "speed": 3.0, "reach": 3.2, "girth": 0.9, "blow": "Strike", "tall": 3.4, "xp": 80, "coins": 80}}
var big: bool:
	get: return kind == "troll" or kind == "minotaur"
var beast: bool: # runs on four legs and leaps
	get: return kind == "hound" or kind == "gargoyle"
var lift := 0.0; var rush := Vector3.ZERO; var beat := 0.0
var raid; var kind := ""; var k: Dictionary; var hp := 1.0; var girth := 0.4; var model: Node3D; var anim: AnimationPlayer; var sk: Skeleton3D; var state := "enter"; var t := 0.0; var wait := 0.0; var struck := false; var ring: MeshInstance3D; var bar: MeshInstance3D; var side := 1.0; var skin: Array[MeshInstance3D] = []; var flash := StandardMaterial3D.new(); var guts := 0; var stuck := 0.0
static func make(r, n: String, p: Vector3) -> Foe:
	var f := Foe.new(); f.raid = r; f.kind = n; f.k = KIND[n]; f.hp = f.k.hp; f.girth = f.k.girth; f.position = p; return f
func _ready() -> void:
	collision_layer = 2; collision_mask = 3; floor_max_angle = deg_to_rad(55); floor_snap_length = 0.5
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = girth; s.height = maxf(k.tall * 0.85, girth * 2.0); c.shape = s; c.position.y = s.height / 2.0; add_child(c)
	model = load("res://assets/characters/" + k.file + "_game.glb").instantiate(); add_child(model); anim = model.find_children("*", "AnimationPlayer", true, false)[0]; anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_PHYSICS
	for n in ["Idle", "Walk", "Run", "Guard"]: if anim.has_animation(n): anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	for q: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false): # matt skin and cloth, not mirror metal
		if Life.is_face(q): q.set_surface_override_material(0, Life.face(k.file)); q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; skin.append(q); continue
		var o := (q.mesh.surface_get_material(0) as BaseMaterial3D).duplicate() as BaseMaterial3D
		if kind != "soldier": o.albedo_texture = load("res://assets/characters/skins/" + (k.file if kind != "hound" else "Hellhound_fur") + ".png"); o.metallic = 0.0; o.metallic_texture = null; o.roughness_texture = null; o.roughness = 0.82; o.ao_enabled = false
		o.albedo_color = Color(1.35, 1.35, 1.35) if kind == "soldier" else (Color(1.25, 1.25, 1.25) if kind == "troll" else Color(1.1, 1.1, 1.1)); o.rim_enabled = true; o.rim = 0.35; o.rim_tint = 0.6; q.set_surface_override_material(0, o)
		if kind == "hound": o.rim_enabled = false; o.emission_enabled = true; o.emission_texture = load("res://assets/characters/skins/Hellhound_glow.png"); o.emission_energy_multiplier = 3.2
		if kind in ["gargoyle", "minotaur"]: o.emission_enabled = true; o.emission_texture = load("res://assets/characters/skins/" + k.file + "_glow.png"); o.emission_energy_multiplier = 2.4
		skin.append(q)
	flash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; flash.albedo_color = Color(1, 0.90, 0.7, 0.42 if not big else 0.2); flash.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring = MeshInstance3D.new(); var m := TorusMesh.new(); m.inner_radius = girth + 0.28; m.outer_radius = girth + 0.4; var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.albedo_color = Color(1.0, 0.2, 0.08); m.material = mt; ring.mesh = m; ring.position.y = 0.08; ring.visible = false; add_child(ring)
	bar = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.8, 0.08); var b := StandardMaterial3D.new(); b.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; b.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; b.billboard_keep_scale = true; b.albedo_color = Color(0.92, 0.32, 0.18); b.no_depth_test = true; q.material = b; bar.mesh = q; bar.position.y = k.tall + 0.2; bar.visible = false; add_child(bar)
	sk = model.find_children("*", "Skeleton3D", true, false)[0]
	life = Life.born(sk, k.file, model); life.look = 1.0; if kind == "hound": gaze = life; gaze.w = 0.75; gaze.snarl = 0.4; embers(true)
	side = 1.0 if randf() < 0.5 else -1.0; wait = randf_range(0.1, 0.5); model.rotation.y = randf() * TAU; play("Idle")
var life: Life; var gaze: Gaze; var move := ""; var lands := 0.46; var flames := []; var leap_v := 0.0
func embers(on: bool) -> void: # small fires that live on the hound's back, neck and tail
	if flames.is_empty(): for b in [["UpperChest", Vector3(0, 0.20, -0.08), 7, 0.22], ["Spine", Vector3(0, 0.16, 0), 6, 0.18], ["Tail3", Vector3.ZERO, 5, 0.14]]: var a := BoneAttachment3D.new(); a.bone_name = b[0]; sk.add_child(a); var h := Node3D.new(); a.add_child(h); h.global_position = sk.global_transform * (sk.get_bone_global_rest(sk.find_bone(b[0])).origin + b[1]); flames.append(Blaze.fire(h, b[2], b[3], 0.42, 0.55, 0.06))
	for q in flames: q.emitting = on
func form(s: float) -> void: # takes shape out of fire: the burning-away effect, backwards
	for q in skin:
		var o := q.get_surface_override_material(0) as BaseMaterial3D; if o == null: continue
		q.set_meta("own", o); var m := ShaderMaterial.new(); m.shader = load("res://shaders/dissolve.gdshader"); m.set_shader_parameter("tex", o.albedo_texture); m.set_shader_parameter("k", 1.0); m.set_shader_parameter("bright", o.albedo_color); q.set_surface_override_material(0, m); var w := create_tween(); w.tween_property(m, "shader_parameter/k", 0.0, s); w.tween_callback(whole)
func whole() -> void: for q in skin: if q.has_meta("own"): q.set_surface_override_material(0, q.get_meta("own")); q.remove_meta("own")
# FPP: how far the body reaches forward from its middle; with one more metre the enemy stays whole in the picture
const FRONT := {"soldier": 0.6, "hound": 1.05, "lizard": 0.8, "shaman": 0.5, "gargoyle": 1.0, "minotaur": 1.3, "troll": 1.6}
func room() -> float: return FRONT[kind] + 1.0 if raid.d.fpp else 0.0
var seen_fpp := false
func _view() -> void: # seen from the chest: a small life bar inside the picture, and what still comes too near fades out
	var d: Dhira = raid.d; if d.fpp != seen_fpp:
		seen_fpp = d.fpp; for q in skin: var o := q.get_surface_override_material(0) as BaseMaterial3D; if o: o.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER if seen_fpp else BaseMaterial3D.DISTANCE_FADE_DISABLED; o.distance_fade_min_distance = 0.35; o.distance_fade_max_distance = 0.8
		if not seen_fpp: bar.position.y = k.tall + 0.2; bar.scale = Vector3(bar.scale.x, 1, 1); (bar.mesh as QuadMesh).size = Vector2(0.8, 0.08)
	if seen_fpp and bar.visible: var far := away(); var s := clampf(far / 4.5, 0.25, 1.0); (bar.mesh as QuadMesh).size = Vector2(0.8, 0.08) * s; bar.position.y = minf(k.tall + 0.2, d.cam.global_position.y - global_position.y + far * 0.45)
func away() -> float: return global_position.distance_to(raid.d.global_position)
func arrive_at() -> float: return {"soldier": 0.5, "hound": 0.55, "lizard": 0.75, "shaman": 0.7, "troll": 0.6, "gargoyle": 0.7, "minotaur": 0.7}[kind]
func _enter(d: Vector3) -> void: # every kind comes in its own way, then shows its strength
	var at := arrive_at(); var u := clampf(t / at, 0.0, 1.0); var show_ := 1.5 if big else 0.75; var here := global_position; model.rotation.y = atan2(d.x, d.z); var back := -Vector3(sin(model.rotation.y), 0, cos(model.rotation.y)); if sk == null: sk = model.find_children("*", "Skeleton3D", true, false)[0]
	model.visible = t >= 0.0; if t < 0.0: return
	if t < at:
		match kind:
			"soldier": model.position = back * 3.0 * (1.0 - u) + Vector3.UP * (5.5 * (1.0 - u * u)); Pose.base(anim, "Run", 0.2)
			"hound": model.position = back * 2.6 * (1.0 - u) + Vector3.UP * (-1.0 * (1.0 - smoothstep(0.0, 0.4, u)) + sin(u * PI) * 0.6); Pose.base(anim, "Pounce", lerpf(0.46, 0.80, u)); if not struck: struck = true; raid.sound("fwoosh", away()); Blaze.column(raid, here + back * 2.4, 1.0, 2.8); raid.chunks(here + back * 2.0, "earth", 7, 5.0)
			"lizard": model.position = Vector3(sin(t * 60.0) * 0.03, -2.4 * (1.0 - smoothstep(0.0, 1.0, u)), 0); model.rotation.y += (1.0 - u) * 2.5; Pose.base(anim, "Idle", 0.0); if not struck: struck = true; raid.sound("rumble", away()); raid.chunks(here, "earth", 12, 5.0); raid.dust(here); raid.dust(here)
			"gargoyle": model.position = back * 5.0 * (1.0 - u) + Vector3.UP * lerpf(7.0, 1.4, smoothstep(0.0, 1.0, u)); Pose.base(anim, "Fly", fmod(t * 1.6, 1.3)); lift = 1.4; if not struck: struck = true; raid.sound("wings", away())
			"minotaur": model.position = back * 7.0 * (1.0 - u); Pose.base(anim, "Run", fmod(t * 1.3, 0.96)); if not struck: struck = true; raid.sound("rumble"); raid.p_shake(0.4)
			"shaman": Pose.base(anim, "Idle", 0.0); if not struck: struck = true; raid.sound("fwoosh", away()); Blaze.column(raid, here, 1.1, 3.0); form(at)
			"troll": model.position = back * 2.0 * (1.0 - u) + Vector3.UP * 13.0 * (1.0 - u * u); Pose.base(anim, "Run", 0.3)
		return
	if not landed:
		landed = true; model.position = Vector3.ZERO; model.scale = Vector3.ONE; voice("show")
		if kind == "soldier": raid.sound("land", away()); raid.dust(here); raid.p_shake(0.12)
		if kind == "troll": raid.sound("slam"); raid.sound("boom"); raid.p_shake(0.9); raid.dust(here); raid.dust(here); raid.wave_ring(here, 6.0, Color(1.0, 0.6, 0.3)); raid.chunks(here, "stone", 20, 8.0, 0.18)
	var s := t - at; var w := smoothstep(0.0, 0.18, s) * (1.0 - smoothstep(show_ - 0.2, show_, s)); Pose.base(anim, "Idle", fmod(s, 2.0))
	if kind == "hound": Pose.base(anim, "Pounce", minf(0.80 + s * 0.6, 1.3))
	elif kind == "gargoyle": Pose.base(anim, "Fly", fmod(s * 1.4, 1.3)); model.position.y = 1.4
	elif kind == "minotaur": Pose.base(anim, "Strike", minf(s * 0.5, 0.6))
	elif kind == "soldier": play("Cheer", 1.2)
	elif kind == "lizard" or kind == "shaman": play("Strike", 1.3)
	elif kind == "none": Pose.aim(sk, "RightUpperArm", "RightLowerArm", Vector3(-0.45, 0.75, 0.35), w); Pose.aim(sk, "RightLowerArm", "RightHand", Vector3(-0.1, 1.0, 0.15), w); Pose.aim(sk, "LeftUpperArm", "LeftLowerArm", Vector3(0.9, 0.1, 0.2), w); Pose.aim(sk, "LeftLowerArm", "LeftHand", Vector3(0.5, 0.85, 0.2), w)
	else: Pose.roar(sk, w, s, kind == "soldier"); if s < 0.2 and kind != "lizard": model.position.y = -0.06 * k.tall * 0.5 * sin(clampf(s / 0.2, 0.0, 1.0) * PI)
	if s >= show_: state = "chase"; t = 0.0; struck = false; model.position = Vector3.UP * lift; play("Idle")
# ---- the end: every kind falls in its own way (the finishing moves in finish.gd pose the body with limp() too)
var overdue := false; var done := false; var fall := ""; var fall_yaw := 0.0; var down_ := false; static var last_fall := 0
static func limp(f: Foe, at: Vector3, flip: float, lie: float, face: float) -> void: # a helpless body: flip turns it round its middle, lie 0 in the air .. 1 flat on the ground
	if f.beast: # rolls over its back and stays on its side
		var h: float = f.k.tall * 0.40; var flat: float = f.girth * 0.62; Pose.base(f.anim, "Yield", f.anim.get_animation("Yield").length * lerpf(0.45, 0.85, lie)); var r := Basis(Vector3.UP, face + 0.9) * Basis(Vector3.BACK, -flip + lie * PI * 0.47); f.model.global_transform = Transform3D(r, at + Vector3.UP * lerpf(h, flat, lie) - r * (Vector3.UP * h)); return
	var l := f.anim.get_animation("KnockBack").length; Pose.base(f.anim, "KnockBack", l * lerpf(0.22, 0.98, lie)); var c: float = f.k.tall * lerpf(0.5, 0.12, lie); var b := Basis(Vector3.UP, face) * Basis(Vector3.RIGHT, flip); f.model.global_transform = Transform3D(b, at + Vector3.UP * c - b * (Vector3.UP * c))
	if lie < 0.5: # arms and legs fly loosely
		var w := (1.0 - lie * 2.0) * 0.6; var s := sin(f.global_position.x * 7.0 + flip * 2.0) * 0.3; Pose.aim(f.sk, "LeftUpperArm", "LeftLowerArm", Vector3(0.9, 0.35 + s, 0.3), w); Pose.aim(f.sk, "RightUpperArm", "RightLowerArm", Vector3(-0.9, 0.35 - s, 0.3), w); Pose.aim(f.sk, "LeftUpperLeg", "LeftLowerLeg", Vector3(0.2, -0.75, 0.6 + s), w); Pose.aim(f.sk, "RightUpperLeg", "RightLowerLeg", Vector3(-0.2, -0.95, 0.15 - s), w)
func _fall(dt: float) -> void:
	var here := global_position; model.rotation.z = 0.0
	if not down_ and t > 0.2 and is_on_floor() and fall in ["flip", "spin", "roll"]: down_ = true; raid.sound("land", away()); raid.dust(here); raid.chunks(here, "earth", 4, 2.6, 0.05)
	match fall:
		"flip": limp(self, here, -TAU * smoothstep(0.0, 0.62, t), smoothstep(0.42, 0.95, t), fall_yaw)
		"spin": limp(self, here, 0.0, smoothstep(0.40, 0.95, t), fall_yaw + TAU * 1.5 * (1.0 - pow(1.0 - clampf(t / 0.6, 0.0, 1.0), 2.0)))
		"roll": var u := 1.0 - pow(1.0 - clampf(t / 0.9, 0.0, 1.0), 2.0); limp(self, here, -TAU * 2.0 * u, smoothstep(0.55, 0.9, t), fall_yaw)
		"drop": # the knees give way, then it tips over to the side
			var u := clampf((t - 0.50) / 0.42, 0.0, 1.0); u *= u; Pose.base(anim, "Yield", anim.get_animation("Yield").length * 0.75 * smoothstep(0.0, 0.50, t)); model.global_transform = Transform3D(Basis(Vector3.UP, fall_yaw) * Basis(Vector3.BACK, side * u * 1.45), here + Vector3.UP * u * girth * 0.45)
			if u >= 1.0 and not down_: down_ = true; raid.sound("land", away()); raid.dust(here)
		"rise": # its own fire turns against the shaman
			if not down_: down_ = true; raid.sound("fwoosh", away()); Blaze.column(raid, here, 0.6, 3.0)
			var u := smoothstep(0.0, 0.9, t); model.global_transform = Transform3D(Basis(Vector3.UP, fall_yaw + u * 5.0), here + Vector3.UP * u * 0.9); Pose.base(anim, "Idle", 0.0); Pose.roar(sk, smoothstep(0.0, 0.3, t), t)
		"stone": # turns to stone while it falls
			lift = 0.0; model.position.y = maxf(model.position.y - dt * (3.0 + t * 14.0), 0.0); Pose.base(anim, "Yield", anim.get_animation("Yield").length * 0.5 * smoothstep(0.0, 0.4, t))
			if model.position.y <= 0.0 and not down_: down_ = true; raid.sound("slam", away()); raid.dust(here); raid.p_shake(0.2)
func petrify() -> void: # grey stone runs over the whole body
	for q in skin:
		var o := (q.get_surface_override_material(0) as BaseMaterial3D); if o == null: continue
		o = o.duplicate(); q.set_surface_override_material(0, o); var w := create_tween().set_parallel(); w.tween_property(o, "albedo_color", Color(0.78, 0.76, 0.72), 0.3); w.tween_property(o, "emission_energy_multiplier", 0.0, 0.3)
func _shatter() -> void:
	model.visible = false; var c := global_position + Vector3.UP * 0.4; raid.sound("slam", away()); raid.sound("dissolve", away()); raid.chunks(c, "slate", 26, 5.0, 0.15); raid.dust(global_position); raid.embers(global_position, k.tall); raid.flash_light(c, Color(1.0, 0.7, 0.35), 3.0, 0.5)
var landed := false
var ease_out := 0.0 # just after a blow the body takes longer to stand up again
func play(n: String, sp := 1.0, again := false) -> void:
	if not anim.has_animation(n): n = "Idle"
	if again: anim.stop(true)
	if anim.current_animation != n: anim.play(n, 0.18 if ease_out <= 0.0 else 0.34)
	anim.speed_scale = sp
func _turn(d: Vector3, dt: float, sp := 8.0) -> void: model.rotation.y = lerp_angle(model.rotation.y, atan2(d.x, d.z), 1.0 - exp(-dt * sp))
func _physics_process(dt: float) -> void:
	_view(); velocity.y -= 14.0 * dt; t += dt; wait -= dt; var p: Dhira = raid.lv.dhira; var d := p.global_position - global_position; d.y = 0; var far := d.length(); d = d.normalized(); var go := Vector3.ZERO
	if state != "gone": life.goal = p.global_position + Vector3.UP * (0.9 if kind == "hound" else 1.15); life.mood = 1.0 if state in ["blow", "rush"] else 0.4; life.grip = 1.0 if state in ["blow", "rush"] else 0.0
	life.steps = false; ease_out -= dt; if arc and state != "blow": arc.on = false
	match state:
		"enter": _enter(d)
		"film": velocity = Vector3.ZERO; return
		"chase" when raid.cut or raid.finish.on: play("Idle" if not anim.has_animation("Guard") else "Guard"); _turn(d, dt, 5.0)
		"chase":
			_turn(d if not beast or velocity.length() < 0.6 else Vector3(velocity.x, 0, velocity.z).normalized(), dt, 8.0 if not beast else 7.0); var near: float = k.reach * 0.8 + (0.0 if kind == "shaman" else girth * 0.4)
			if p.hurt > 0.5: wait = maxf(wait, 0.3) # nobody strikes someone who lies on the ground
			if p.down: play("Idle")
			elif beast: go = _hunt(p, d, far, dt)
			elif kind == "minotaur" and force == "" and far > 4.6 and far < 13.0 and wait <= 0.0 and raid.my_turn(self): state = "rush"; t = 0.0; struck = false; rush = d; play("Run", 0.6); voice("attack")
			elif wait <= 0.0 and far > near + 1.0 and far < 5.4 and ART[kind].has("Dash") and not p.fpp and randf() < dt * 0.9 and raid.my_turn(self): _start_blow(true)
			elif far > near and (raid.my_turn(self) or far > 4.5): go = d * k.speed * (1.0 + 0.40 * smoothstep(4.0, 8.0, far)) # they run through the arrows
			elif raid.my_turn(self) and wait <= 0.0 and far <= near + 0.3: _start_blow()
			else: go = (d.cross(Vector3.UP) * side + d * clampf(far - 3.6, -1.0, 1.0)) * 0.9
			if stuck > 0.5: go = go.rotated(Vector3.UP, side * 1.2); if stuck > 1.3: stuck = 0.0
			var v := go.length(); if not p.down and state == "chase": _gait(v, far); if kind == "gargoyle": play("Fly", 1.35)
		"blow":
			if move == "Pounce": # crouch, then one long leap that ends where Dhira stands
				ring.visible = t < lead; ring.scale = Vector3.ONE * (1.0 + 0.25 * sin(t * 18.0)); arc.on = t > span * 0.42 and t < lead + 0.05
				if t < lead * 0.8: _turn(d, dt, 5.0)
				if t < span * 0.30: leap_v = clampf((far - maxf(0.75, room())) / (span * 0.27), 2.0 if not p.fpp else 0.0, 15.0)
				elif t < span * 0.57: velocity.x = sin(model.rotation.y) * leap_v; velocity.z = cos(model.rotation.y) * leap_v; go = Vector3(velocity.x, 0, velocity.z)
				if not struck and t >= lead: struck = true; _strike(p, far, d)
				if t >= span: guts = 0; side = -side; _calm(randf_range(1.0, 1.9))
			else: go = _swing(p, d, far, dt)
		"rush": # paws the ground, then runs in a straight line; a tree in the way stuns it
			ring.visible = t < 0.85; ring.scale = Vector3.ONE * (1.0 + 0.3 * sin(t * 22.0)); beat -= dt
			if t < 0.85:
				if t < 0.65: _turn(d, dt, 7.0); rush = d
				if beat <= 0.0: beat = 0.22; raid.burst(global_position - rush * 0.5 + Vector3.UP * 0.1, 8, 0.6, 0.45, 2.0, Color(0.42, 0.36, 0.26, 0.5))
			else:
				go = rush * (11.0 if not (p.fpp and struck) else 0.0); velocity.x = go.x; velocity.z = go.z; play("Run", 1.9)
				if beat <= 0.0: beat = 0.16; raid.sound("step"); raid.p_shake(0.12); raid.burst(global_position + Vector3.UP * 0.1, 10, 0.6, 0.6, 2.4, Color(0.42, 0.36, 0.26, 0.5))
				if not struck and far < maxf(girth + 0.95, room() + 0.25): struck = true; p.take_hit(k.dmg * 1.2, global_position, true)
				if stuck > 0.10 and t > 1.0: # ran into a trunk
					state = "dazed"; t = -1.4; ring.visible = false; raid.free_turn(self); raid.sound("slam"); raid.p_shake(0.5); raid.dust(global_position + rush); raid.chunks(global_position + rush, "earth", 10, 4.0); Wind.leaves(raid, global_position + rush, 40, 2.2); raid.word(global_position + Vector3.UP * 2.8, "DAZED!", Color(1.0, 0.9, 0.4), 60, 1.2); voice("hurt")
				elif t > 2.3 or (struck and t > 1.5): guts = 0; _calm(1.6)
		"hit": if t > 0.32: _calm(0.0)
		"spent":
			life.look = 0.0; play("Hit", 0.35)
			if raid.finish.can_end(self): raid.finish.start(self); return
			if t > 4.0: overdue = true; hurt(0.0, p.global_position, true); return
		"dazed": life.look = 0.0; play("Hit", 0.35); if t > 1.4: life.look = 1.0; _calm(0.4)
		"gone": # falls in its own way, lies a moment, then burns away into golden light
			var on := {"flip": 1.15, "drop": 1.25, "spin": 1.1, "rise": 0.75, "roll": 1.05, "stone": 0.55}.get(fall, 1.9) as float if not done else 0.0
			if not done: _fall(dt)
			if kind == "gargoyle" and t > on and model.visible: _shatter()
			elif t > on and burnt.is_empty() and model.visible: _burn_away()
			if t > on + 0.95: queue_free(); return
	if fire > 0.0 and state != "gone":
		fire -= dt; tick -= dt
		if tick <= 0.0: tick = 0.5; raid.burst(global_position + Vector3.UP * k.tall * 0.5, 10, 0.5, 0.22, 1.6, Color(1.0, 0.5, 0.1), 3.0, true); hp -= 2.0 + 1.5 * Bag.boon("ember"); if hp <= 0.0: hurt(0.0, p.global_position, true)
	if kind == "gargoyle" and state != "enter" and state != "gone": var up := 1.4 if state == "chase" else (0.7 if state == "hit" else 0.0); lift = move_toward(lift, up, dt * (6.0 if up < lift else 2.2)); model.position.y = lift; beat -= dt; if state == "chase" and beat <= 0.0 and away() < 9.0: beat = 1.0; raid.sound("wings", away())
	var kk := 1.0 - exp(-dt * (8.0 if state != "gone" else 3.0)); velocity.x = lerpf(velocity.x, go.x, kk); velocity.z = lerpf(velocity.z, go.z, kk); var was := global_position; move_and_slide()
	stuck = stuck + dt if go.length() > 1.0 and was.distance_to(global_position) < go.length() * dt * 0.3 else maxf(stuck - dt * 0.5, 0.0)
func _hunt(p: Dhira, d: Vector3, far: float, _dt: float) -> Vector3: # runs in arcs around Dhira with its eyes on them, then comes straight in
	if gaze: gaze.goal = p.global_position + Vector3.UP * 0.9; gaze.w = 0.75
	if wait <= 0.0 and raid.my_turn(self):
		if plan == "": plan = "near" if randf() < 0.55 else "leap"
		if far < (4.4 if plan == "leap" else 1.9 + room() * 0.4) and Vector3(sin(model.rotation.y), 0, cos(model.rotation.y)).dot(d) > 0.75: _start_blow(); return Vector3.ZERO
		return d * (k.speed if far > 3.0 else (2.4 if far > room() + 0.1 else 0.0))
	return (d.cross(Vector3.UP) * side * 0.9 + d * clampf((far - 5.0) * 0.6, -1.0, 1.0)).normalized() * 4.4
var throat: AudioStreamPlayer
func voice(what: String) -> void: # every demon has its own voice, and only one throat: a new call ends the old one
	life.say(1.0 if what != "hurt" else 0.6, {"attack": 0.55, "hurt": 0.28, "die": 0.9, "show": 1.25}.get(what, 0.6))
	var busy := is_instance_valid(throat) and throat.playing
	if busy and what == "hurt": return
	var a: AudioStreamPlayer = raid.sound(kind + "_" + what, away())
	if a == null: return
	if busy: var old := throat; var w: Tween = raid.create_tween(); w.tween_property(old, "volume_db", -50.0, 0.12); w.tween_callback(old.queue_free)
	throat = a
# ---- attacks. The movements are real sword cuts (art/demon_army/src/moves_pro.py, "school"); here they get their timing:
# slow wind-up that hangs for a moment (the red ring, always long enough to dodge), the cut itself at the recorded speed, the weight that follows through, then the body stands up again.
# [clip time where the weapon is drawn back, [clip times where it lands], extra seconds of warning, how it lands]   Times measured with tools/hits.gd
const ART := {
	"soldier": {"Cut1": [0.17, [0.24], 0.0, "cut"], "Cut2": [0.19, [0.26], 0.0, "cut"], "Cross": [0.34, [0.42], 0.05, "cut"], "Strike": [0.52, [0.63], 0.05, "over"], "Smash": [0.58, [0.665], 0.28, "over"], "Combo": [0.17, [0.24, 0.73, 1.57], 0.05, "cut"], "Dash": [0.27, [0.325], 0.05, "dash"]},
	"lizard": {"Cut1": [0.17, [0.24], 0.0, "cut"], "Strike": [0.38, [0.55], 0.0, "cut"], "Smash": [0.55, [0.64], 0.26, "over"], "Combo": [0.17, [0.24, 0.73, 1.55], 0.05, "cut"], "Dash": [0.27, [0.35], 0.05, "dash"]},
	"shaman": {"Cast": [0.33, [0.46], 0.1, "orb"], "Strike": [0.38, [0.55], 0.0, "orb"], "Smash": [0.58, [0.68], 0.25, "orb"], "Cut2": [0.19, [0.26], 0.0, "near"], "Cut1": [0.17, [0.27], 0.0, "near"]},
	"minotaur": {"Cut1": [0.17, [0.24], 0.0, "cut"], "Slash1": [0.34, [0.43], 0.0, "cut"], "Strike": [0.42, [0.62], 0.0, "over"], "Smash": [0.58, [0.67], 0.25, "over"], "Combo": [0.17, [0.24, 0.73, 1.57], 0.05, "cut"], "Gore": [0.55, [0.77], 0.0, "horn"], "Dash": [0.27, [0.33], 0.1, "dash"]},
	"troll": {"Cut2": [0.19, [0.26], 0.0, "cut"], "Slash1": [0.34, [0.43], 0.0, "cut"], "Slash3": [0.40, [0.47], 0.0, "cut"], "Strike": [0.47, [0.71], 0.0, "over"], "Slam": [0.98, [1.13], 0.25, "over"], "Smash": [0.58, [0.67], 0.25, "over"], "Combo": [0.17, [0.24, 0.73], 0.05, "cut"]},
	"hound": {"Pounce": [], "Bite": [0.30, [0.49], 0.0, "bite"], "Claw": [0.40, [0.55, 0.78], 0.05, "claw"]},
	"gargoyle": {"Pounce": [], "Bite": [0.39, [0.60], 0.0, "bite"], "Claw": [0.50, [0.70, 0.99], 0.0, "claw"]}}
const LEAD := {"soldier": 0.52, "lizard": 0.53, "shaman": 0.54, "minotaur": 0.68, "troll": 0.80, "hound": 0.52, "gargoyle": 0.60} # warning before every blow
const PACE := {"soldier": 1.0, "lizard": 1.05, "shaman": 1.0, "minotaur": 0.78, "troll": 0.64, "hound": 1.0, "gargoyle": 1.0} # heavy bodies swing slower
const MEET := {"soldier": 0.95, "lizard": 1.05, "shaman": 1.1, "minotaur": 1.75, "troll": 2.3, "hound": 1.3, "gargoyle": 1.3} # how far from Dhira the body stands when the weapon lands
const REST := {"soldier": 0.55, "lizard": 0.6, "shaman": 0.7, "minotaur": 0.8, "troll": 1.0, "hound": 0.45, "gargoyle": 0.6} # catching its balance afterwards: the time to strike back
const EDGE := {"soldier": ["RightHandProp", Vector3(0, 0.46, 0), Vector3(0, 0.12, 0), Color(1.0, 0.72, 0.45)], "lizard": ["LeftHand", Vector3(-0.50, 0.31, 0.154), Vector3(-0.27, 0.17, 0.083), Color(0.75, 1.0, 0.65)], "shaman": ["RightHand", Vector3(0.21, 0.21, 0.81), Vector3(0.06, 0.06, 0.25), Color(1.0, 0.55, 0.2)], "minotaur": ["RightHand", Vector3(0, 0.92, 0.85), Vector3(0, 0.55, 0.45), Color(0.7, 0.85, 1.0)], "troll": ["RightHand", Vector3(0.13, 1.15, 1.03), Vector3(0.07, 0.6, 0.55), Color(1.0, 0.85, 0.62)]}
var span := 1.0; var lead := 0.5; var after := 1.0; var arc: Arc; var land := []; var nth := 0; var how := ""; var hold := 0.0; var got := false; var plan := ""; var last_move := ""; static var force := "" # force: tools/blows.sh shows one move
func _edges() -> void:
	if beast:
		var l := []
		for s in ["Left", "Right"]: for x in [-0.07, 0.0, 0.07]: l.append([s + "Fingers", Vector3(x, 0.10, 0), Vector3(x + 0.012, 0.05, 0)])
		arc = Arc.make(sk, l, Color(1.0, 0.5, 0.2) if kind == "hound" else Color(0.5, 0.95, 1.0))
	else: var e: Array = EDGE[kind]; arc = Arc.make(sk, [[e[0], e[1], e[2]]], e[3])
func _pick(far: float, dash: bool) -> String:
	if force != "": return force
	var all := []
	for m: String in ART[kind]:
		if not anim.has_animation(m): continue
		var w: String = ART[kind][m][3] if m != "Pounce" else "leap"; var ok := true
		if dash: ok = w == "dash"
		elif w == "dash": ok = false
		elif w == "near": ok = far < 2.4
		elif w == "orb": ok = far >= 2.0
		elif beast: ok = (m == "Pounce") == (plan != "near")
		elif m == "Combo": ok = Bag.stage > 1 or raid.fight > 0
		if ok and m != last_move: all.append(m)
	return all.pick_random() if not all.is_empty() else (last_move if last_move != "" else k.blow)
func _start_blow(dash := false) -> void:
	state = "blow"; t = 0.0; struck = false; nth = 0; got = false; hold = 0.0; voice("attack"); if arc == null: _edges()
	move = _pick(away(), dash); last_move = move; plan = ""
	if move == "Pounce": var l := anim.get_animation("Pounce").length / rate(); lead = l * 0.56; span = l; land = [lead]; after = rate(); play("Pounce", rate(), true); return
	var a: Array = ART[kind][move]; how = a[3]; after = PACE[kind]; lead = LEAD[kind] + a[2]; land = []
	for h in a[1]: land.append(lead + (h - a[1][0]) / after)
	span = minf(land[-1] + REST[kind], lead + (anim.get_animation(move).length - a[1][0]) / after - 0.02); anim.speed_scale = 1.0; anim.play(move, 0.14); anim.seek(0.0)
func _clip(s: float) -> float: # which moment of the recorded movement belongs to this moment of the blow
	var a: Array = ART[kind][move]; var w: float = a[0]; var h: float = a[1][0]; var cut := (h - w) / after; if s >= lead: return h + (s - lead) * after
	if s > lead - cut: return w + (s - lead + cut) * after
	return w * (1.0 - pow(1.0 - s / (lead - cut), 2.4))
func _swing(p: Dhira, d: Vector3, far: float, dt: float) -> Vector3:
	if hold > 0.0: hold -= dt; t -= dt; anim.speed_scale = 0.0; return Vector3.ZERO # the weapon stops for a moment in what it has hit
	anim.speed_scale = clampf((_clip(t + dt) - anim.current_animation_position) / dt, 0.0, 6.0); var next: float = land[nth] if nth < land.size() else INF; var left := next - t; var go := Vector3.ZERO
	ring.visible = left < (0.5 if nth > 0 else 9.0); ring.scale = Vector3.ONE * (1.0 + 0.25 * sin(t * 18.0)); arc.on = left < 0.13 or (nth > 0 and t - land[nth - 1] < 0.07)
	if left > lead * 0.2 and left < 9.0: _turn(d, dt, 6.0 if nth == 0 else 4.0)
	var reach := 0.42 if how == "dash" else 0.30; var to := maxf(MEET[kind], room()) # the step into the blow: it ends exactly where the weapon meets Dhira
	if left < reach and how not in ["orb"] and not got and far > to: var v := minf((far - to) / maxf(left, 0.05), 13.0 if how == "dash" else 5.5); go = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y)) * v; velocity.x = go.x; velocity.z = go.z
	if t >= next: nth += 1; _strike(p, far, d)
	if t >= span and state == "blow": guts = 0; side = -side; ease_out = 0.35; _calm(randf_range(0.25, 0.8) if not beast else randf_range(0.7, 1.5))
	return go
var boast := randf_range(3.0, 9.0)
func _gait(v: float, far: float) -> void: # walking, running, standing ready; now and then one of them shows off
	if anim.current_animation == "Taunt" and anim.is_playing() and v < 1.4 and far > 2.4: return
	boast -= get_physics_process_delta_time()
	if boast < 0.0 and v < 1.4 and far > 3.4 and anim.has_animation("Taunt") and not raid.my_turn(self): boast = randf_range(8.0, 16.0); play("Taunt", 1.15); life.say(0.9, 1.3); return
	var rest := "Guard" if anim.has_animation("Guard") else "Idle"
	if v < 0.2: play(rest); return
	if beast: play("Run" if v > 2.0 else "Walk", clampf(v / 5.0, 0.7, 1.35)); return
	var s: Array = STRIDE[kind]; life.steps = true; var run: bool = v > s[0] * 2.1; var real := Vector2(velocity.x, velocity.z).length() # the feet keep pace with the ground
	play("Run" if run else "Walk", clampf(real / s[1 if run else 0], 0.55, 1.7) * (-1.0 if life.backward else 1.0))
const STRIDE := {"soldier": [1.08, 4.9], "lizard": [0.86, 4.27], "shaman": [0.62, 2.86], "minotaur": [0.79, 3.8], "troll": [0.91, 4.6]} # metres per second at which Walk and Run do not slide (tools/hits.gd)
func _calm(w: float) -> void:
	state = "chase"; t = 0.0; wait = w * raid.bold; ring.visible = false; raid.free_turn(self)
	if arc: arc.on = false
func _strike(p: Dhira, far: float, d: Vector3) -> void:
	if how == "orb" and kind == "shaman": raid.orb(arc.tip() if arc.tip().distance_to(global_position) < 3.0 else global_position + Vector3.UP * 1.2, p, k.dmg); raid.flash_light(arc.tip(), Color(1.0, 0.5, 0.15), 3.0, 0.25); return
	raid.sound("swing", away()); var face := Vector3(sin(model.rotation.y), 0, cos(model.rotation.y)); var at := arc.tip(); at.y = global_position.y
	if big and how == "over": raid.sound("slam", away()); p.shake = 0.4; raid.chunks(at, "stone", 10, 5.5, 0.13); raid.dust(at); raid.wave_ring(at, 2.6, Color(1.0, 0.75, 0.45, 0.5))
	elif how == "over": raid.sound("land", away()); raid.dust(at); raid.chunks(at, "earth", 4, 3.0, 0.05)
	if far <= maxf(MEET[kind], room()) + (0.45 if not big else 0.6) and face.dot(d) > 0.35 and absf(p.global_position.y - global_position.y) < 1.2:
		var r := p.take_hit(k.dmg * (1.0 if land.size() < 2 else 0.65), global_position, big and how in ["over", "horn"])
		if r == "miss": return
		var c: Vector3 = p.global_position + Vector3.UP * 0.95 - d * 0.22; got = true; hold = 0.09 if big else 0.06; raid._stop(0.07 if big else 0.045)
		if r == "hit": raid.star(c, 1.7 if big else 1.15, Color(1.0, 0.62, 0.35)); raid.sparks(c, Color(1.0, 0.6, 0.3)); p.shake = 0.42 if big else 0.28; if big: raid.sound("heavy")
		else: life.blow(-d, 0.9 if r == "block" else 1.4) # it bounces off the staff
		if r == "parry": state = "dazed"; t = 0.0; arc.on = false; ring.visible = false; if raid.said("parry"): raid.tip("Perfect block! The raider is dazed. Shoot now!")
func hurt(amount: float, from: Vector3, heavy: bool) -> void:
	if state in ["gone", "enter", "film", "spent"] and not overdue: return
	var by_hand: bool = amount > 0.0 and raid.striking
	hp -= amount * (1.5 if state == "dazed" else 1.0); var d := global_position - from; d.y = 0; d = d.normalized(); bar.visible = not big; bar.scale.x = maxf(hp / k.hp, 0.02); raid.impact(global_position + Vector3.UP * minf(k.tall * 0.55, 1.3) - d * girth, heavy, int(amount)); raid.sound("heavy" if heavy else "hit"); flash.albedo_color.a = (0.42 if not big else 0.2) * (0.45 if raid.d.fpp else 1.0); _flash(); if randf() < 0.4: voice("hurt")
	life.blow(d, 1.25 if heavy else 0.8)
	if Bag.boon("ember") > 0: fire = 2.5
	if hp <= 0.0 and by_hand and raid.finish.wants(self): raid.finish.start(self); return # the last blow becomes a move of its own
	if hp <= 0.0 and big and not overdue: hp = 0.0; state = "spent"; t = 0.0; velocity = Vector3.ZERO; ring.visible = false; raid.free_turn(self); voice("hurt"); return # beaten by the leap, lightning or fire: it staggers until Dhira can finish it
	if hp <= 0.0 and gaze: gaze.w = 0.0; embers(false)
	if hp <= 0.0: life.look = 0.0; life.sleep(0.9)
	if hp <= 0.0: state = "gone"; t = 0.0; last_fall += 1; fall = "roll" if kind == "hound" else ("stone" if kind == "gargoyle" else ("rise" if kind == "shaman" else ("" if big else ("flip" if heavy else ["drop", "spin"][last_fall % 2])))); fall_yaw = atan2(-d.x, -d.z)
	if hp <= 0.0 and kind == "gargoyle": petrify()
	if hp <= 0.0:
		ring.visible = false; bar.visible = false; collision_layer = 0; velocity = (d * (9.0 if heavy else 6.5) + Vector3.UP * (4.5 if not big else 0.0)) if fall not in ["drop", "rise", "stone"] else d * 2.0; raid.free_turn(self); voice("die"); raid.killed(self, d)
		if big: play("KnockBack", 1.15, true)
		return
	if (state == "blow" and not heavy) or (guts >= raid.tough and not heavy): velocity = d * 1.0; return # an attacking raider is hard to stop: dodge or block!
	guts += 1
	if not big: velocity = d * (5.0 if heavy else 2.4) * (1.5 if Bag.weapon in ["iron", "ibow"] else 1.0); state = "hit"; t = 0.0; ring.visible = false; raid.free_turn(self); play("Hit" if randf() < 0.5 or not anim.has_animation("Hit2") else "Hit2", 1.5, true)
var burnt: Array[ShaderMaterial] = []; var fire := 0.0; var tick := 0.0
func _burn_away() -> void:
	raid.sound("dissolve", away()); raid.embers(global_position + Vector3.UP * 0.3, k.tall)
	for q in skin:
		var o := q.get_surface_override_material(0) as BaseMaterial3D; var s := ShaderMaterial.new(); s.shader = load("res://shaders/dissolve.gdshader"); s.set_shader_parameter("tex", o.albedo_texture); s.set_shader_parameter("k", 0.0); s.set_shader_parameter("bright", o.albedo_color); q.set_surface_override_material(0, s); q.material_overlay = null; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; burnt.append(s); create_tween().tween_property(s, "shader_parameter/k", 1.0, 0.9)
func daze(s: float) -> void: if state != "gone" and not big: state = "dazed"; t = 1.4 - s; ring.visible = false; raid.free_turn(self)
func rate() -> float: return {"soldier": 1.35, "hound": 1.25, "lizard": 1.25, "shaman": 1.2, "troll": 1.15, "gargoyle": 1.3, "minotaur": 1.2}[kind]
func _flash() -> void:
	for q in skin: q.material_overlay = flash
	await get_tree().create_timer(0.07, true, false, true).timeout
	for q in skin: if is_instance_valid(q): q.material_overlay = null
