class_name Dhira extends CharacterBody3D
## The player: Veer, a young archer in gerua cloth. Walks, runs, jumps, climbs ladders, shoots with the bow. (The class keeps its old name, Dhira.)
const WALK := 1.5; const RUN := 4.6; const JUMP := 6.2; const GRAVITY := 14.0
var hud: Hud; var cam: Camera3D; var model: Node3D; var anim: AnimationPlayer; var staff: Node3D
var yaw := 0.0; var pitch := -0.16; var frozen := false; var busy := 0.0
var ladder: Dictionary = {} # {foot, top, face} while climbing
var climbing := false; var ladders: Array[Dictionary] = []
var cam_free := true; var skel: Skeleton3D; var face: MeshInstance3D; var phase := 0.0; var steps: AudioStreamPlayer; var stride := 0.0
func _ready() -> void:
	var c := CollisionShape3D.new(); var s := CapsuleShape3D.new(); s.radius = 0.28; s.height = 1.55; c.shape = s; c.position.y = 0.775; add_child(c); collision_layer = 4; collision_mask = 1
	floor_snap_length = 0.45; floor_max_angle = deg_to_rad(52)
	model = load("res://assets/characters/Veer_game.glb").instantiate(); add_child(model)
	anim = model.find_children("*", "AnimationPlayer", true, false)[0]
	for n in ["Idle", "Walk", "Run"]: anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	skel = model.find_children("*", "Skeleton3D", true, false)[0]; face = model.find_child("Veer_Face*", true, false); steps = AudioStreamPlayer.new(); steps.stream = load("res://assets/sound/step1.wav"); steps.volume_db = -12.5; add_child(steps)
	_weapons(); refresh(); hp = max_hp
	cam = Camera3D.new(); cam.fov = 58; cam.far = 900; cam.top_level = true; add_child(cam); play("Idle", 0.0); first_person(liked_fpp)
func _glow() -> void: # he stays readable in deep shade: brighter paint and a thin warm rim
	for q: MeshInstance3D in model.find_children("Veer_*", "MeshInstance3D", true, false): for i in q.mesh.get_surface_count():
		var m := q.get_active_material(i) as BaseMaterial3D; if m == null: continue
		m = m.duplicate(); m.albedo_color = Color(1.20, 1.27, 1.30); m.rim_enabled = true; m.rim = 0.35; m.rim_tint = 0.6; m.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP; m.roughness = maxf(m.roughness, 0.7); q.set_surface_override_material(i, m)
var fpp := false; static var liked_fpp := false # the player's choice, kept when the level restarts
func first_person(v: bool) -> void: # FPP: the camera is fixed on the chest; forearms, hands, legs and staff stay in view, head, hair and scarf are left out (their shadow stays)
	fpp = v; hud.view_text = "TPP" if v else "FPP"; hud.pad.queue_redraw(); cam.near = 0.1 if v else 0.05; pitch = 0.06 if v else -0.16; cam.fov = 72.0 if v else 58.0
	show_head(not v); thin_staff()
var body: MeshInstance3D; var bare: MeshInstance3D; static var bare_mesh: ArrayMesh; var chest := Vector3.ZERO; var lean := Vector3.ZERO; var chest_rest := Basis.IDENTITY
func cam_home() -> Transform3D: # where the play camera will be, so a film can end exactly there
	if fpp: pitch = 0.06; return Transform3D(Basis.from_euler(Vector3(pitch, yaw, 0)), global_position + Vector3.UP * 1.15 - Vector3(sin(yaw), 0, cos(yaw)) * 0.24)
	pitch = -0.16; var b := Basis.from_euler(Vector3(pitch, yaw, 0)); var h := global_position + Vector3.UP * 1.45; var to := h + b * Vector3(0.35, 0.25, 3.7); var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(h, to, 17, [get_rid()])); if hit: to = h.lerp(hit.position, 0.9)
	to.y = maxf(to.y, Ridge.height(to.x, to.z) + 0.3); return Transform3D(b, to)
func show_head(v: bool) -> void:
	if body == null: body = model.find_child("Veer_Body*", true, false); chest_rest = skel.get_bone_global_rest(skel.find_bone("UpperChest")).basis.orthonormalized()
	if not v and bare == null: bare = MeshInstance3D.new(); bare.mesh = _headless(); bare.skin = body.skin; bare.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; body.get_parent().add_child(bare); bare.transform = body.transform; bare.skeleton = NodePath("..") if body.get_parent() == skel else bare.get_path_to(skel)
	for m in [body, face]: if m: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if v else GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	if bare: bare.visible = not v
func _headless() -> ArrayMesh: # the body without what would swing in front of a chest camera: only forearms, hands, hips and legs stay
	if bare_mesh: return bare_mesh
	var ready := "res://assets/characters/Veer_chest.res"; var m: BaseMaterial3D = body.get_active_material(0).duplicate(); m.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER; m.distance_fade_min_distance = 0.26; m.distance_fade_max_distance = 0.42
	if ResourceLoader.exists(ready) and not "bake" in OS.get_cmdline_user_args(): bare_mesh = load(ready); bare_mesh.surface_set_material(0, m); return bare_mesh # made before with: godot -- bake fpp
	var a := body.mesh.surface_get_arrays(0); var bones: PackedInt32Array = a[Mesh.ARRAY_BONES]; var weights: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]; var idx: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var count: int = a[Mesh.ARRAY_VERTEX].size(); var per := bones.size() / count; var up := {}; var cut := PackedByteArray(); cut.resize(count)
	for i in body.skin.get_bind_count():
		var b := body.skin.get_bind_bone(i); if b < 0: b = skel.find_bone(body.skin.get_bind_name(i))
		while b >= 0:
			var n := skel.get_bone_name(b)
			if n.ends_with("LowerArm") or n.ends_with("UpperLeg"): break
			if n in ["Spine", "LeftShoulder", "RightShoulder"] or n.ends_with("UpperArm") or "Tail" in n or n.begins_with("Up") or n.begins_with("Band"): up[i] = true; break
			b = skel.get_bone_parent(b)
	for v in count:
		var w := 0.0
		for k in per: if up.has(bones[v * per + k]): w += weights[v * per + k]
		cut[v] = 1 if w > 0.4 else 0
	var keep := PackedInt32Array()
	for i in range(0, idx.size(), 3): if cut[idx[i]] + cut[idx[i + 1]] + cut[idx[i + 2]] == 0: keep.append(idx[i]); keep.append(idx[i + 1]); keep.append(idx[i + 2])
	a[Mesh.ARRAY_INDEX] = keep; bare_mesh = ArrayMesh.new(); bare_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if per == 8 else 0); if "bake" in OS.get_cmdline_user_args(): print("BAKED ", ResourceSaver.save(bare_mesh, ready, ResourceSaver.FLAG_COMPRESS)); get_tree().quit()
	bare_mesh.surface_set_material(0, m); print("HEADLESS kept %d of %d triangles" % [keep.size() / 3, idx.size() / 3]); return bare_mesh
func play(n: String, blend := 0.22, speed := 1.0) -> void:
	if anim.current_animation != n: anim.play(n, blend)
	anim.speed_scale = speed
# ---- fighting
var PLANT: float: # seconds before the feet leave the ground: a short crouch, or the staff going into the earth
	get: return 0.09 if bow_on else 0.2
var archer: Bowman; var bow_fix := Transform3D.IDENTITY; var bow_node: Node3D; var bow_place: Node # how the bow lies in the fist, the bow, and what carries it
var vault := -1.0; var tip := Vector3.ZERO; var vault_yaw := 0.0; var push := Vector3.ZERO; var loose := false; var landing := 0.0
func staff_home() -> void:
	archer.rest(); loose = false
	if not bow_on: staff.top_level = false; staff.transform = Transform3D.IDENTITY
func _legs(a: Vector3, b: Vector3, c: Vector3, e: Vector3) -> void: _aim("LeftUpperLeg", "LeftLowerLeg", a); _aim("LeftLowerLeg", "LeftFoot", b); _aim("RightUpperLeg", "RightLowerLeg", c); _aim("RightLowerLeg", "RightFoot", e)
func pose_tuck(k: float) -> void: # knees to the chest, chin down, the back round, the free hand on the shin
	Pose.base(anim, "Idle", 0.0); _legs(Vector3(0.13, lerpf(-1, 0.45, k), 0.9 * k + 0.05), Vector3(0, -1 + 0.25 * k, -0.85 * k), Vector3(-0.13, lerpf(-1, 0.38, k), 0.9 * k + 0.05), Vector3(0, -1 + 0.25 * k, -0.85 * k)); _aim("Spine", "Neck", Vector3(0, 1.0, 0.85 * k)); _aim("Neck", "Head", Vector3(0, 1.0 - 0.3 * k, 0.9 * k + 0.05))
	_aim("RightUpperArm", "RightLowerArm", Vector3(-0.35, -0.9 + 0.3 * k, 0.75 * k)); _aim("RightLowerArm", "RightHand", Vector3(0.25 * k, -0.7, 0.65 * k + 0.1)); _aim("LeftUpperArm", "LeftLowerArm", Vector3(0.55, -0.8 + 0.2 * k, 0.6 * k)); _aim("LeftLowerArm", "LeftHand", Vector3(0.15, -0.45, 0.8 * k + 0.1))
func pose_land(k: float, at: Vector3) -> void: # low, one hand near the ground, the bow held wide
	if not bow_on: pose_land_s(k, at); return
	Pose.base(anim, "Idle", 0.0); model.position.y = -0.17 * k; _legs(Vector3(0.22, -0.75, 0.70 * k), Vector3(0.05, -0.8, -0.60 * k), Vector3(-0.22, -0.8, 0.45 * k), Vector3(-0.05, -0.75, -0.65 * k)); _aim("Spine", "Neck", Vector3(0, 1.0, 0.42 * k)); _aim("RightUpperArm", "RightLowerArm", Vector3(-0.35, -0.8, 0.45 * k)); _aim("RightLowerArm", "RightHand", Vector3(0.1, -1.0, 0.25)); _aim("LeftUpperArm", "LeftLowerArm", Vector3(0.85, -0.35, -0.25)); _aim("LeftLowerArm", "LeftHand", Vector3(0.8, -0.1, 0.2))
func _vault_start(dir: Vector3) -> void:
	vault = 0.0; spin = -1.0; landing = 0.0; combo = -1; blocking = false; vault_yaw = atan2(dir.x, dir.z) if dir.length() > 0.1 and not fpp else model.rotation.y; var f := Vector3(sin(vault_yaw), 0, cos(vault_yaw)); push = dir.normalized() * maxf(Vector2(velocity.x, velocity.z).length(), 2.6) if dir.length() > 0.1 else f * 0.5
	tip = global_position + f * (0.62 + push.length() * 0.12); tip.y = Ridge.height(tip.x, tip.z) - 0.06
	var q := PhysicsRayQueryParameters3D.create(tip + Vector3.UP * 1.2, tip, 1, [get_rid()]); var hit := get_world_3d().direct_space_state.intersect_ray(q); if hit: tip = hit.position - Vector3.UP * 0.03
func _vault_end() -> void:
	if vault < 0.0: return
	vault = -1.0; whirl = 0.0; staff_home(); model.transform = Transform3D(Basis(Vector3.UP, vault_yaw), Vector3.ZERO)
func _vault_pose(a: float, _rise: float) -> void: # a: seconds since the ground was left (negative while crouching): a somersault, the bow held wide
	if not bow_on: _vault_pose_s(a, _rise); return
	var p: float = Pose.key(a, [[0.10, 0.0], [0.66, TAU]]); if fpp: p = 0.0
	var r := Basis(Vector3.UP, vault_yaw) * Basis(Vector3.RIGHT, p); model.transform = Transform3D(r, Vector3.UP * 0.76 - r * (Vector3.UP * 0.76)); Pose.base(anim, "Idle", 0.0); var k: float = Pose.key(a, [[-PLANT, 0.0], [0.0, 0.55], [0.10, 0.15], [0.26, 1.0], [0.52, 1.0], [0.74, 0.15]])
	if k > 0.3 and a > 0.1: pose_tuck(k); return
	var fall := smoothstep(0.55, 0.78, a); var up_ := 1.0 - fall # going up: arms swing up; coming down: open, one knee high, the feet look for the ground
	_legs(Vector3(0.14, lerpf(-0.8, -0.55, fall), 0.55 * k + 0.35), Vector3(0, -1, -0.45), Vector3(-0.14, -1, lerpf(0.4 * k - 0.15, -0.10, fall)), Vector3(0, -1, -0.45)); _aim("Spine", "Neck", Vector3(0, 1.0, 0.32 * k + 0.10 * fall))
	_aim("RightUpperArm", "RightLowerArm", Vector3(-0.85, -0.15 + 0.1 * up_, 0.25)); _aim("RightLowerArm", "RightHand", Vector3(-0.55, 0.25, 0.55)); _aim("LeftUpperArm", "LeftLowerArm", Vector3(0.85, -0.35, 0.15)); _aim("LeftLowerArm", "LeftHand", Vector3(0.55, -0.15, 0.65))
var spin := -1.0; var whirl := 0.0 # whirl > 0: the staff leaves a trail of air
func _vault_step(dt: float) -> void:
	if not bow_on: _vault_step_s(dt); return
	var was := vault; vault += dt; var a := vault - PLANT
	if a < 0.0:
		velocity.x = push.x * 0.35; velocity.z = push.z * 0.35
		if was == 0.0 and raid: raid.sound("swing")
	elif was < PLANT: velocity = push * 0.95 + Vector3.UP * JUMP; if raid: Wind.around(raid, self, 1.0, 0.85, 0.3 if fpp else 0.6); raid.sound("vault"); raid.wave_ring(global_position, 1.3, Color(0.85, 0.95, 0.9, 0.4)); raid.burst(global_position + Vector3.UP * 0.1, 12, 0.5, 0.35, 2.2, Color(0.55, 0.45, 0.33, 0.6));  shake = 0.07
	move_and_slide()
	if a > 0.15 and is_on_floor():
		_vault_end(); landing = 0.16; velocity.y = 0.0; if raid: raid.sound("land"); raid.wave_ring(global_position, 1.7, Color(0.85, 0.95, 0.9, 0.4)); raid.burst(global_position + Vector3.UP * 0.1, 10, 0.5, 0.4, 2.0, Color(0.62, 0.54, 0.42, 0.5))
		return
	_vault_pose(a, 0.0)
const SHOT := [[0.54, 0.70, 14.0], [0.50, 0.66, 14.0], [0.68, 1.00, 27.0]] # seconds until the arrow leaves, end, strength. The third is the strong one
var bamboo: MeshInstance3D; var max_hp := 100.0; var leap := 0.0; var leap_to := Vector3.ZERO; var charge := 0.0
var bow_on := true; var staff_place: BoneAttachment3D; var back_place: BoneAttachment3D; var clips := {}; var swap_t := 0.0; var swapped := false
func _weapons() -> void: # the bow in the left fist, the staff in the right one; the one that is not used hangs on the back
	var old_bow := model.find_child("Veer_Bow*", true, false); bow_place = old_bow.get_parent(); old_bow.visible = false; bamboo = MeshInstance3D.new(); bamboo.mesh = load("res://assets/loot/bamboo_staff.res"); bamboo.visible = false; model.add_child(bamboo)
	staff_place = BoneAttachment3D.new(); skel.add_child(staff_place); staff_place.bone_name = "RightHandProp"; back_place = BoneAttachment3D.new(); skel.add_child(back_place); back_place.bone_name = "UpperChest"
	var lib := anim.get_animation_library(""); var other: AnimationLibrary = load("res://assets/characters/Veer_staff.res"); clips = {true: {}, false: {}}
	for n in ["Idle", "Walk", "Run"]: clips[true][n] = lib.get_animation(n); clips[false][n] = other.get_animation(n)
	for n in ["StaffCombo", "BlowConch"]: lib.add_animation(n, other.get_animation(n))
	archer = Bowman.on_(self); _glow(); equip(); if "charged" in OS.get_cmdline_user_args(): charge = 100.0
func _make(n: String) -> Node3D:
	var w: Dictionary = Bag.WEAPON[n]; if w.has("file"): return load("res://assets/loot/" + w.file + ".glb").instantiate()
	var m := MeshInstance3D.new(); m.mesh = bamboo.mesh; return m
func equip() -> void:
	var seen := not climbing and (bow_node == null or weapon().visible); for q in [bow_node, staff]: if q: q.get_parent().remove_child(q); q.queue_free()
	bow_on = Bag.is_bow(); bow_node = _make(Bag.hands.bow); staff = _make(Bag.hands.staff); archer.on = bow_on; archer.rest(); archer.w = 0.0; loose = false; whirl = 0.0
	(bow_place if bow_on else back_place).add_child(bow_node); (staff_place if not bow_on else back_place).add_child(staff); var rest_ := skel.get_bone_global_rest(skel.find_bone("UpperChest")).affine_inverse()
	if bow_on: staff.transform = rest_ * Transform3D(Basis(Vector3.BACK, -0.52), Vector3(-0.02, 1.13, -0.215))
	else: bow_node.transform = rest_ * Transform3D(Basis(Vector3.BACK, -0.50) * Basis(Vector3.UP, PI / 2), Vector3(0.02, 1.16, -0.225)); var c := MeshInstance3D.new(); var cm := CylinderMesh.new(); cm.top_radius = 0.0024; cm.bottom_radius = 0.0024; cm.height = 1.19; cm.radial_segments = 5; cm.material = (archer.string as MeshInstance3D).material_override; c.mesh = cm; c.position.z = Bowman.TIP.z; bow_node.add_child(c) # its string
	var lib := anim.get_animation_library(""); var now := anim.current_animation; var at := anim.current_animation_position if now != "" else 0.0
	for n in clips[bow_on]: if lib.get_animation(n) != clips[bow_on][n]: lib.remove_animation(n); lib.add_animation(n, clips[bow_on][n]); clips[bow_on][n].loop_mode = Animation.LOOP_LINEAR
	if now in ["Idle", "Walk", "Run", ""]: anim.play("Idle" if now == "" else now, 0.0); anim.seek(minf(at, anim.current_animation_length), true)
	staff.visible = not bow_on; show_weapons(seen); hud.bow = bow_on; hud.pad.queue_redraw(); thin_staff()
func weapon() -> Node3D: return bow_node if bow_on else staff
func show_weapons(v: bool) -> void: weapon().visible = v
func swap() -> void: # the right hand goes over the shoulder; the weapons change places on the way
	if swap_t > 0.0 or combo >= 0 or vault >= 0.0 or leap > 0.0 or dodge > 0.0 or hurt > 0.0 or climbing: return
	swap_t = 0.42; swapped = false; blocking = false; archer.rest()
func _swapping(dt: float) -> void:
	swap_t -= dt; archer.rest(); archer.quiver = sin(clampf(1.0 - swap_t / 0.42, 0.0, 1.0) * PI)
	if not swapped and swap_t < 0.21: swapped = true; Bag.use(Bag.hands.staff if bow_on else Bag.hands.bow); Bag.save(); equip(); raid.sound("twirl"); raid.sparks(global_position + Vector3.UP * 1.2, Bag.WEAPON[Bag.weapon].glow); raid.star(global_position + Vector3.UP * 1.25, 0.7, Bag.WEAPON[Bag.weapon].glow)
	if swap_t <= 0.0: archer.rest()
func thin_staff() -> void: # FPP: the part of the staff that swings right past the camera turns see-through
	var l := weapon().find_children("*", "MeshInstance3D", true, false); if weapon() is MeshInstance3D: l.append(weapon())
	for q: MeshInstance3D in l: for i in q.mesh.get_surface_count():
		var o := q.get_surface_override_material(i) as BaseMaterial3D
		if o == null: o = (q.mesh.surface_get_material(i) as BaseMaterial3D); if o == null: continue
		if q.get_surface_override_material(i) == null: o = o.duplicate(); q.set_surface_override_material(i, o)
		o.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_DITHER if fpp else BaseMaterial3D.DISTANCE_FADE_DISABLED; o.distance_fade_min_distance = 0.12 if bow_on else 0.22; o.distance_fade_max_distance = 0.24 if bow_on else 0.50
func refresh(more := false) -> void: max_hp = Bag.health(); hp = minf(hp + (25.0 if more else 0.0), max_hp)
func heal(n: float) -> void: if not down: hp = minf(hp + n, max_hp)
var raid; var hp := 100.0; var combo := -1; var struck := false; var queued := false; var dodge := 0.0; var dodge_dir := Vector3.ZERO; var hurt := 0.0; var blocking := false; var block_t := 0.0; var down := false; var shake := 0.0; var rest := 0.0
func _swing(n: int) -> void: # one arrow: take aim, draw, let go
	if not bow_on: _swing_s(n); return
	combo = n; struck = false; queued = false; shot_t = 0.28 if archer.nocked and archer.quiver < 0.15 else (0.0 if archer.after < 0.3 or n == 0 else -0.06); linger = 0.0; mark = raid.mark(Bag.WEAPON[Bag.weapon].reach); archer.want_w = 1.0; archer.want_draw = 0.0
	if shot_t > 0.2: raid.sound("bowdraw")
var load_t := 0.0
func _load(dt: float) -> void: # over the shoulder, an arrow out of the quiver, onto the string
	if archer.nocked and load_t <= 0.0: archer.quiver = 0.0; return
	if archer.after > 0.35: return
	load_t += dt; _fetch(load_t); if load_t >= 0.28: load_t = 0.0
func _fetch(t: float) -> void: archer.quiver = Pose.key(t, [[0.0, 0.0], [0.11, 1.0], [0.16, 1.0], [0.28, 0.0]]); if t >= 0.14: archer.nocked = true
var shot_t := 0.0; var linger := 0.0; var mark: Node3D
func aim_at() -> Vector3: # the way the arrow shall go
	var from := global_position + Vector3.UP * 1.25
	if is_instance_valid(mark) and not mark.is_queued_for_deletion(): return (raid.middle(mark) - from).normalized()
	if fpp: return -cam.global_basis.z
	return Vector3(sin(model.rotation.y), 0.02, cos(model.rotation.y)).normalized()
func _shooting(dt: float, dir: Vector3, ok: bool) -> void:
	var was := shot_t; shot_t += dt * (1.0 + 0.06 * Bag.boon("wind")); if not struck and shot_t < 0.30: _fetch(shot_t)
	if was < 0.28 and shot_t >= 0.28: raid.sound("bowdraw")
	var c: Array = SHOT[combo]; var to := aim_at(); archer.goal = to; archer.drop = 0.0 if not fpp else 0.04
	if not fpp: model.rotation.y = lerp_angle(model.rotation.y, atan2(to.x, to.z), 1.0 - exp(-dt * 18.0))
	var air := not is_on_floor(); var want := dir * (2.0 if ok else 0.0); var k := 1.0 - exp(-dt * (9.0 if not air else 1.5)); velocity.x = lerpf(velocity.x, want.x, k); velocity.z = lerpf(velocity.z, want.z, k); move_and_slide(); model.position.y = 0.0
	var v := Vector2(velocity.x, velocity.z); var back := v.dot(Vector2(sin(model.rotation.y), cos(model.rotation.y))) < -0.2; play("Walk" if v.length() > 0.4 else "Idle", 0.15, clampf(v.length() / 0.87, 0.6, 2.2) * (-1.0 if back else 1.0)); if air: anim.speed_scale = 0.0
	archer.want_stance = 1.0 if v.length() < 0.5 and not air and not fpp else 0.0
	if not struck: archer.want_draw = smoothstep(0.27, c[0] - 0.08, shot_t)
	if not struck and shot_t >= c[0]: struck = true; raid.shoot(c[2] * Bag.power(), combo, mark if is_instance_valid(mark) else null, to); archer.loosed()
	if struck and shot_t > c[0] + 0.10: archer.want_draw = 0.0
	if shot_t >= c[1]:
		if queued and combo < 2 and ok: _swing(combo + 1)
		else: combo = -1; linger = 1.1; load_t = 0.0
var sprung := false; var leap_from := Vector3.ZERO
func _leap() -> void: # bow: the storm of arrows (volley.gd). staff: over their heads and down
	if bow_on: raid.volley.go()
	else: _leap_s()
var acting := false # a finishing move (finish.gd) moves the whole body
var flinch: Flinch
func react(away: Vector3, hard: float) -> void: # the body answers a blow
	if flinch == null: flinch = Flinch.on(skel)
	flinch.part = 0.3 if fpp else 1.0; flinch.blow(away, hard, model)
var floored := false; var hurt_t := 0.0 # floored: a giant's blow throws Dhira on the back; the rise is quick and nothing can hit meanwhile
func _pose_hurt() -> void:
	if not anim.has_animation_library("hurt"): anim.add_animation_library("hurt", load("res://assets/characters/Veer_hurt.res"))
	if fpp: play("Idle"); return
	if not floored: # doubled over for a moment, then straight again
		if hurt_t < 0.16: play("hurt/HurtBend", 0.06)
		else: play("Idle", 0.3)
	elif hurt_t < 0.80: play("hurt/HurtDown", 0.05, 1.12)
	else: play("hurt/HurtUp", 0.15, 1.75)
func _thump() -> void: raid.sound("land"); raid.dust(global_position)
func take_hit(amount: float, from: Vector3, throws := false) -> String:
	if acting or down or dodge > 0.0 or hurt > 0.0 or leap > 0.0: return "miss"
	amount *= 0.78 # drawing a bow takes longer than swinging a staff, so blows cost a little less
	var d := from - global_position; d.y = 0; d = d.normalized(); shake = 0.25
	if blocking and Vector3(sin(model.rotation.y), 0, cos(model.rotation.y)).dot(d) > 0.1:
		velocity = -d * 2.5; react(-d, 0.45); raid.sound("clack"); raid.sparks(global_position + d * 0.5 + Vector3.UP, Color(1, 0.9, 0.6))
		if block_t < 0.3: return "parry"
		hp = maxf(hp - amount * 0.2, 1.0); return "block"
	_vault_end(); hp -= amount; floored = throws and not fpp and hp > 0.0; hurt = 1.62 if floored else 0.45; hurt_t = 0.0; combo = -1; blocking = false; velocity = -d * (3.4 if not floored else 6.0); react(-d, clampf(amount / 13.0, 0.7, 1.5) * (0.8 if not fpp else 1.0))
	if not fpp: model.rotation.y = atan2(d.x, d.z)
	if floored: anim.stop(true); get_tree().create_timer(0.30).timeout.connect(_thump)
	raid.sound("thud"); hud.flash = 0.5; hud.pad.queue_redraw(); look_face("Sad", 0.8); get_tree().create_timer(0.6).timeout.connect(func(): look_face("Sad", 0.0))
	if hp <= 0.0: hp = 0.0; down = true
	return "hit"
func _physics_process(dt: float) -> void:
	if acting: return
	hurt = maxf(hurt - dt, 0.0); hurt_t += dt; rest = maxf(rest - dt, 0.0)
	var i := Vector2.ZERO if frozen or down else hud.move
	if climbing: _climb(i, dt); return
	var dir := Vector3(i.x, 0, i.y).rotated(Vector3.UP, yaw); var ok := not frozen and not down and hurt <= 0.0
	if not is_on_floor(): velocity.y -= GRAVITY * dt
	if raid and ok:
		if hud.take("dodge") and dodge <= 0.0 and rest <= 0.0 and is_on_floor():
			dodge = 0.42; rest = 0.6 - 0.06 * Bag.boon("wind"); combo = -1; blocking = false; dodge_dir = dir.normalized() if i.length() > 0.2 else -Vector3(sin(model.rotation.y), 0, cos(model.rotation.y)); archer.rest(); raid.sound("swing"); raid.dust(global_position)
		if hud.take("leap") and dodge <= 0.0 and leap <= 0.0 and charge >= 100.0 and is_on_floor(): _leap()
		if hud.take("attack") and dodge <= 0.0 and leap <= 0.0:
			if combo < 0: _swing(0)
			else: queued = true
	if vault >= 0.0 and leap <= 0.0:
		if hud.take("attack") and vault > PLANT + 0.35: _vault_end(); _swing(2)
		else: _vault_step(dt)
		return
	if leap > 0.0: _leap_step_s(dt); return
	if dodge > 0.0: # a somersault, safe while it lasts
		dodge -= dt; var k := 1.0 - maxf(dodge, 0.0) / 0.42; velocity.x = dodge_dir.x * 7.5; velocity.z = dodge_dir.z * 7.5
		var fwd := Vector3(sin(model.rotation.y), 0, cos(model.rotation.y)); var way := 1.0 if fwd.dot(dodge_dir) > -0.3 else -1.0
		if way > 0.0: model.rotation.y = atan2(dodge_dir.x, dodge_dir.z)
		var r := Basis(Vector3.UP, model.rotation.y) * Basis(Vector3.RIGHT, smoothstep(0.02, 0.94, k) * TAU * way); if fpp: r = Basis(Vector3.UP, model.rotation.y)
		var y := model.rotation.y; model.transform = Transform3D(r, Vector3.UP * (0.7 - (0.30 * Pose.key(k, [[0.0, 0.0], [0.28, 1.0], [0.75, 1.0], [1.0, 0.25]]) if not fpp else 0.0)) - r * (Vector3.UP * 0.7)); pose_tuck(Pose.key(k, [[0.0, 0.25], [0.22, 1.0], [0.74, 1.0], [1.0, 0.45]]) if not fpp else 0.25); move_and_slide()
		if dodge <= 0.0: model.transform = Transform3D(Basis(Vector3.UP, atan2(dodge_dir.x, dodge_dir.z) if way > 0.0 else y), Vector3.ZERO); landing = 0.16; if way < 0.0: raid.face_foe(self)
		return
	if combo >= 0:
		if bow_on: _shooting(dt, dir, ok)
		else: _strike_s(dt, ok)
		return
	if raid and ok and hud.take("swap"): swap()
	linger -= dt; var ready: bool = bow_on and raid != null and ok and not hud.held.get("block", false) and is_on_floor() and (linger > 0.0 or raid.nearest(global_position, 14.0 if fpp else 11.0) != null) and (fpp or Vector2(velocity.x, velocity.z).length() < 2.6) # after a shot, and in FPP near enemies, the bow stays up with the next arrow on it
	if swap_t > 0.0: _swapping(dt)
	elif ready: archer.want_w = 1.0; archer.want_draw = 0.0; archer.want_stance = 1.0 if not fpp and Vector2(velocity.x, velocity.z).length() < 0.3 else 0.0; if not fpp and not is_instance_valid(mark): mark = raid.mark(12.0)
	if swap_t <= 0.0 and ready: archer.goal = aim_at() if not fpp else -cam.global_basis.z; archer.drop = 0.0 if not fpp else 0.06; _load(dt); if not fpp and i.length() < 0.1: var to_ := aim_at(); model.rotation.y = lerp_angle(model.rotation.y, atan2(to_.x, to_.z), 1.0 - exp(-dt * 7.0))
	elif swap_t <= 0.0: archer.rest(); load_t = 0.0
	var b: bool = raid != null and ok and hud.held.get("block", false) and is_on_floor(); block_t = block_t + dt if b else 0.0; blocking = b
	var sp := lerpf(WALK, RUN, smoothstep(0.55, 0.95, i.length())) if i.length() > 0.08 else 0.0
	sp *= 1.0 + 0.08 * Bag.boon("wind")
	if blocking: sp *= 0.25
	if hurt > 0.0: sp = 0.0
	var want := dir.normalized() * sp; var k := 1.0 - exp(-dt * (11.0 if is_on_floor() else 3.0)) if hurt <= 0.0 else dt * 5.0
	velocity.x = lerpf(velocity.x, want.x, k); velocity.z = lerpf(velocity.z, want.z, k)
	if is_on_floor() and ok and hud.take("jump"): _vault_start(dir); return
	move_and_slide()
	if blocking: raid.face_foe(self)
	elif sp > 0.0 and not fpp: model.rotation.y = lerp_angle(model.rotation.y, atan2(dir.x, dir.z), 1.0 - exp(-dt * 12.0))
	var v := Vector2(velocity.x, velocity.z).length()
	if is_on_floor() and v > 0.5:
		stride += v * dt
		if stride > (0.55 if v < 2.4 else 1.1): stride = 0.0; if raid: raid.sound("step")
	if down: _kneel(); return
	if landing > 0.0: landing -= dt; var c := sin(clampf(landing / 0.16, 0.0, 1.0) * PI); Pose.base(anim, "Run" if v > 2.4 else "Idle", 0.1); model.position.y = -0.11 * c; _legs(Vector3(0.12, -0.85, 0.5 * c + 0.1), Vector3(0, -0.85, -0.5 * c), Vector3(-0.12, -0.9, 0.35 * c), Vector3(0, -0.8, -0.55 * c)); return
	if model.position.y != 0.0: model.position.y = 0.0
	if blocking: _pose_block(); return
	if cam_free and is_on_floor() and velocity.y <= 0.1:
		if hurt > 0.0: _pose_hurt()
		elif v < 0.15: play("Idle")
		elif v < 2.4: play("Walk", 0.2, clampf(v / 0.87, 0.6, 2.0))
		else: play("Run", 0.18, v / 4.02)
	for l in ladders:
		var f: Vector3 = l.foot
		if not frozen and i.length() > 0.3 and Vector2(f.x - global_position.x, f.z - global_position.z).length() < 0.85 and absf(f.y - global_position.y) < 0.8 and dir.normalized().dot(l.face) > 0.4:
			ladder = l; climbing = true; velocity = Vector3.ZERO; show_weapons(false)
func _pose_block() -> void: # the bow held across, in front of the chest
	if not bow_on: _pose_block_s(); return
	archer.rest(); anim.play("Idle", 0.0); anim.seek(0.0, true); anim.pause()
	_aim("RightUpperArm", "RightLowerArm", Vector3(-0.35, -0.45, 0.75)); _aim("RightLowerArm", "RightHand", Vector3(0.55, 0.55, 0.6)); _aim("LeftUpperArm", "LeftLowerArm", Vector3(0.35, -0.15, 0.9)); _aim("LeftLowerArm", "LeftHand", Vector3(-0.45, 0.35, 0.8)); _legs(Vector3(0.16, -0.9, 0.42), Vector3(0, -1, -0.25), Vector3(-0.18, -0.92, -0.2), Vector3(0, -0.95, -0.45)); model.position.y = -0.05
func _kneel() -> void:
	anim.play("Idle", 0.0); anim.seek(0.0, true); anim.pause(); model.position.y = lerpf(model.position.y, -0.24, 0.12)
	_aim("LeftUpperLeg", "LeftLowerLeg", Vector3(0.15, -0.25, 1.0)); _aim("LeftLowerLeg", "LeftFoot", Vector3(0, -1, -0.05)); _aim("RightUpperLeg", "RightLowerLeg", Vector3(-0.1, -1, 0.15)); _aim("RightLowerLeg", "RightFoot", Vector3(0, -0.2, -1.0)); _aim("Spine", "Head", Vector3(0, 1, 0.35))
func _climb(i: Vector2, dt: float) -> void:
	var f: Vector3 = ladder.foot; var t: Vector3 = ladder.top; var face: Vector3 = ladder.face
	var up := -i.y; var p := global_position; p.x = lerpf(p.x, f.x - face.x * 0.16, dt * 8.0); p.z = lerpf(p.z, f.z - face.z * 0.16, dt * 8.0); p.y += up * 1.35 * dt
	model.rotation.y = lerp_angle(model.rotation.y, atan2(face.x, face.z), dt * 10.0)
	phase += up * dt * 5.2; _pose_climb()
	if p.y >= t.y: p = t + face * 0.7; _leave()
	elif p.y < f.y - 0.05: p.y = f.y; p -= face * 0.5; _leave()
	global_position = p
func _aim(bone: String, child: String, dir: Vector3) -> void: # turn a bone so its child lies towards dir (skeleton space)
	var b := skel.find_bone(bone); var g := skel.get_bone_global_pose(b); var c := skel.get_bone_global_pose(skel.find_bone(child)); g.basis = Basis(Quaternion((c.origin - g.origin).normalized(), dir.normalized())) * g.basis; skel.set_bone_global_pose(b, g)
func _pose_climb() -> void: # hands and feet take the rungs in turn; the skeleton faces +Z
	anim.play("Idle", 0.0); anim.seek(0.0, true); anim.pause()
	for s in [["Left", 1.0, 0.0], ["Right", -1.0, PI]]:
		var k := 0.5 + 0.5 * sin(phase + s[2]); var l := 0.5 - 0.5 * sin(phase + s[2])
		_aim(s[0] + "UpperArm", s[0] + "LowerArm", Vector3(0.32 * s[1], lerpf(-0.45, 0.75, k), 0.62)); _aim(s[0] + "LowerArm", s[0] + "Hand", Vector3(-0.12 * s[1], 0.95, lerpf(0.55, 0.3, k)))
		_aim(s[0] + "UpperLeg", s[0] + "LowerLeg", Vector3(0.28 * s[1], lerpf(-0.95, -0.2, l), lerpf(0.25, 0.85, l))); _aim(s[0] + "LowerLeg", s[0] + "Foot", Vector3(0.0, -1.0, lerpf(-0.12, -0.3, l)))
func look_face(n: String, v: float) -> void:
	var i := face.find_blend_shape_by_name(n)
	if i >= 0: face.set_blend_shape_value(i, v)
func _leave() -> void:
	climbing = false; show_weapons(true)
	play("Idle", 0.15)
var calm_look := 0.0; var tilted := false
func _process(dt: float) -> void:
	if not cam_free: return
	var hud_look: Vector2 = hud.look
	if not acting and hud.take("view"): liked_fpp = not fpp; first_person(liked_fpp)
	yaw -= hud.look.x * 0.0042; pitch = clampf(pitch - hud.look.y * 0.0032, -1.15 if fpp else -0.9, 1.1 if fpp else 0.35); hud.look = Vector2.ZERO
	if hud.move.length() > 0.3 and not frozen: yaw -= hud.move.x * dt * 0.75
	calm_look = 0.0 if hud_look != Vector2.ZERO else calm_look + dt
	if fpp and raid and not climbing and calm_look > 0.6: # nobody turns the view by finger: it tilts so that a near enemy's head stays in the picture
		var f = raid.nearest(global_position, 4.5); var tilt := 0.06
		if f and absf(angle_difference(yaw, atan2(global_position.x - f.global_position.x, global_position.z - f.global_position.z))) > 1.2: f = null
		if f: var flat_ := maxf(Vector2(f.global_position.x - global_position.x, f.global_position.z - global_position.z).length(), 1.0); tilt = clampf(atan2(f.k.tall * 1.08 + f.lift - 1.15, flat_) - 0.40, 0.0, 0.34); tilted = true
		if tilted: pitch = lerpf(pitch, tilt, 1.0 - exp(-dt * 4.0)); if f == null and absf(pitch - 0.06) < 0.01: tilted = false
	elif fpp: tilted = false
	if fpp and combo >= 0 and raid and hud_look == Vector2.ZERO: # while striking, the view turns gently to the enemy in front
		var f = (mark if is_instance_valid(mark) else null) if bow_on else raid.nearest(global_position, 4.2)
		if f: var to_ := atan2(global_position.x - f.global_position.x, global_position.z - f.global_position.z); if absf(angle_difference(yaw, to_)) < 0.9: yaw = lerp_angle(yaw, to_, 1.0 - exp(-dt * 7.0))
	if fpp:
		if climbing: yaw = lerp_angle(yaw, atan2(-ladder.face.x, -ladder.face.z), dt * 5.0)
		elif not acting: model.rotation.y = lerp_angle(model.rotation.y, yaw + PI, 1.0 - exp(-dt * 16.0))
		var g := skel.get_bone_global_pose(skel.find_bone("UpperChest")); var o := skel.global_transform * g.origin - global_position; var flat := Vector2(o.x, o.z).limit_length(0.35); var k := 1.0 - exp(-dt * 20.0); chest = chest.lerp(Vector3(flat.x, clampf(o.y, 0.45, 1.6), flat.y), k)
		var e := (g.basis.orthonormalized() * chest_rest.inverse()).get_euler(); lean = lean.lerp(e.clamp(Vector3.ONE * -0.5, Vector3.ONE * 0.5), 1.0 - exp(-dt * 12.0)); shake = maxf(shake - dt, 0.0) # the camera moves and leans a little with the chest
		var f := -Vector3(sin(yaw), 0, cos(yaw)); cam.global_position = global_position + chest + f * (0.10 if climbing else 0.24) + Vector3.UP * 0.2 + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * 0.08; cam.global_basis = Basis.from_euler(Vector3(pitch - lean.x * 0.25, yaw + lean.y * 0.25, -lean.z * 0.3)); return
	var b := Basis.from_euler(Vector3(pitch, yaw, 0)); var head := global_position + Vector3.UP * 1.45; var to := head + b * Vector3(0.35, 0.25, 3.7)
	shake = maxf(shake - dt, 0.0); to += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * shake * 0.4
	var q := PhysicsRayQueryParameters3D.create(head, to, 17, [get_rid()]); var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit: to = head.lerp(hit.position, 0.9)
	to.y = maxf(to.y, Ridge.height(to.x, to.z) + 0.3)
	cam.global_position = cam.global_position.lerp(to, 1.0 - exp(-dt * 14.0)) if cam.global_position.distance_to(to) < 12.0 else to
	cam.global_basis = cam.global_basis.slerp(b, 1.0 - exp(-dt * 18.0)).orthonormalized()
# ---- the staff
func _hold(p: Vector3, to: Vector3) -> void: # the staff stands at p and leans to the hands
	if not loose: loose = true; staff.top_level = true
	var y := (to - p).normalized(); var x := y.cross(Vector3(sin(vault_yaw), 0, cos(vault_yaw))).normalized(); if x.length() < 0.5: x = Vector3.RIGHT
	staff.global_transform = Transform3D(Basis(x, y, x.cross(y)), p + y * 0.74)
func _grip(far: float) -> void: # both hands on the standing staff
	var y := staff.global_basis.y.normalized(); var o := staff.global_position - y * 0.74; Pose.reach(skel, "Right", o + y * minf(far, 1.52), Vector3(-0.8, -0.5, -0.2)); Pose.reach(skel, "Left", o + y * minf(far - 0.24, 1.28), Vector3(0.8, -0.5, -0.2))
func pose_land_s(k: float, at: Vector3) -> void: # low on the staff after a long fall
	Pose.base(anim, "Idle", 0.0); model.position.y = -0.17 * k; _legs(Vector3(0.22, -0.75, 0.70 * k), Vector3(0.05, -0.8, -0.60 * k), Vector3(-0.22, -0.8, 0.45 * k), Vector3(-0.05, -0.75, -0.65 * k)); _aim("Spine", "Neck", Vector3(0, 1.0, 0.42 * k)); at.y = Ridge.height(at.x, at.z) - 0.05; vault_yaw = model.rotation.y; _hold(at, model.global_transform * Vector3(-0.05, 1.05, 0.42)); _grip(1.15)
func _vault_pose_s(a: float, rise: float) -> void: # a: seconds since the ground was left (negative while planting); rise: height above the ground
	var p: float = Pose.key(a, [[-PLANT, 0.0], [-0.03, 0.38], [0.08, 0.10], [0.20, -0.65], [0.30, -1.30], [0.52, -4.2], [0.72, -TAU]]); var tw: float = Pose.key(a, [[0.26, 0.0], [0.74, TAU]]) # legs up along the staff, then over backwards with one turn
	if fpp: p = 0.0; tw = 0.0
	var r := Basis(Vector3.UP, vault_yaw + tw) * Basis(Vector3.RIGHT, p); model.transform = Transform3D(r, Vector3.UP * 0.72 - r * (Vector3.UP * 0.72)); Pose.base(anim, "Idle", 0.0)
	_legs(Pose.key(a, [[-PLANT, Vector3(0.1, -1, 0.1)], [-0.03, Vector3(0.1, -0.8, 0.65)], [0.14, Vector3(0.1, -0.2, 1.0)], [0.40, Vector3(0.12, -0.45, 0.95)], [0.62, Vector3(0.12, -0.6, 0.75)], [0.85, Vector3(0.12, -0.95, 0.25)]]), Pose.key(a, [[-PLANT, Vector3(0, -1, -0.1)], [-0.03, Vector3(0, -0.9, -0.5)], [0.14, Vector3(0, -0.9, -0.5)], [0.36, Vector3(0, -0.35, 0.95)], [0.62, Vector3(0, -1, -0.4)], [0.85, Vector3(0, -1, -0.1)]]),
		Pose.key(a, [[-PLANT, Vector3(-0.1, -1, -0.1)], [-0.03, Vector3(-0.1, -0.95, -0.3)], [0.16, Vector3(-0.1, -0.7, 0.6)], [0.40, Vector3(-0.12, -0.3, 1.0)], [0.62, Vector3(-0.12, -0.8, 0.45)], [0.85, Vector3(-0.12, -1, 0.05)]]), Pose.key(a, [[-PLANT, Vector3(0, -1, -0.1)], [-0.03, Vector3(0, -0.8, -0.6)], [0.16, Vector3(0, -0.8, -0.75)], [0.40, Vector3(0, -0.3, 0.95)], [0.62, Vector3(0, -0.9, -0.6)], [0.85, Vector3(0, -1, -0.15)]]))
	var h: Vector3 = model.global_transform * (Vector3(0, 0.95, 0.58) if fpp else Vector3(0, 1.02, 0.22)); var far := h.distance_to(tip) # the staff stands in the ground and points to the shoulders; the hands push down on its top
	if a < 0.32 and far < 1.95 and spin < 0.0: _hold(tip, h); _grip(minf(far - 0.12, 1.5))
	else: # out of the ground: one turn of the staff in the right hand, the left arm out for balance
		if loose: staff_home(); spin = 0.0; if raid: Wind.around(raid, self, 1.3 if leap > 0.0 else 1.0, 0.85, 0.3 if fpp else 0.6); raid.sound("twirl"); raid.chunks(tip, "earth", 2, 1.8, 0.03)
		spin = minf(maxf(spin, 0.0) + get_physics_process_delta_time() / 0.46, 1.0); whirl = 0.0 if spin >= 1.0 else 0.08; staff.transform = Transform3D(Basis(Vector3.RIGHT, smoothstep(0.0, 1.0, spin) * TAU * 2.0), Vector3.ZERO); _aim("RightUpperArm", "RightLowerArm", Vector3(-0.8, 0.25, 0.45)); _aim("RightLowerArm", "RightHand", Vector3(-0.45, 0.6, 0.6)); _aim("LeftUpperArm", "LeftLowerArm", Vector3(0.95, 0.15, 0.1)); _aim("LeftLowerArm", "LeftHand", Vector3(0.8, 0.45, 0.3))
func _vault_step_s(dt: float) -> void:
	var was := vault; vault += dt; var a := vault - PLANT
	if a < 0.0:
		velocity.x = push.x * 0.35; velocity.z = push.z * 0.35
		if was == 0.0 and raid: raid.sound("swing")
	elif was < PLANT: velocity = push * 0.95 + Vector3.UP * JUMP; if raid: raid.sound("plant"); raid.sound("vault"); raid.wave_ring(tip, 1.3, Color(0.85, 0.95, 0.9, 0.4)); raid.burst(tip + Vector3.UP * 0.1, 12, 0.5, 0.35, 2.2, Color(0.55, 0.45, 0.33, 0.6)); raid.chunks(tip, "earth", 3, 2.2, 0.035); shake = 0.07
	move_and_slide()
	if a > 0.15 and is_on_floor():
		_vault_end(); landing = 0.16; velocity.y = 0.0; if raid: raid.sound("land"); raid.wave_ring(global_position, 1.7, Color(0.85, 0.95, 0.9, 0.4)); raid.burst(global_position + Vector3.UP * 0.1, 10, 0.5, 0.4, 2.0, Color(0.62, 0.54, 0.42, 0.5))
		return
	_vault_pose(a, 0.0)
func _swing_s(n: int) -> void:
	combo = n; struck = false; queued = false; anim.play("StaffCombo", 0.07); anim.seek(SEG[n][0], true); anim.speed_scale = 1.55; raid.sound("swing")
	var f = raid.nearest(global_position, 4.2)
	if f: var d: Vector3 = f.global_position - global_position; model.rotation.y = atan2(d.x, d.z); var gap: float = Vector2(d.x, d.z).length() - maxf(f.girth + 1.0, f.room()); velocity = Vector3(d.x, 0, d.z).normalized() * clampf(gap * 5.0, 0.0, 7.0)
	else: velocity = Vector3(sin(model.rotation.y), 0, cos(model.rotation.y)) * 1.5
func _leap_s() -> void:
	charge = 0.0; leap = 0.01; sprung = false; vault = -1.0; spin = -1.0; combo = -1; struck = false; blocking = false; leap_from = global_position; var f = raid.nearest(global_position, 9.0); var v: Vector3 = f.global_position - global_position if f else Vector3(sin(model.rotation.y), 0, cos(model.rotation.y)) * 3.5; v.y = 0; if f: v = v.normalized() * maxf(v.length() - maxf(f.girth + 0.7, f.room()), 0.0)
	leap_to = Ridge.at(global_position.x + v.x, global_position.z + v.z) + Vector3.UP * 0.05; var w := leap_to - leap_from; vault_yaw = atan2(w.x, w.z) if w.length() > 0.3 else model.rotation.y; tip = global_position + Vector3(sin(vault_yaw), 0, cos(vault_yaw)) * 0.75; tip.y = Ridge.height(tip.x, tip.z) - 0.06
func _pose_block_s() -> void: # the staff held across, in front of the chest
	anim.play("Idle", 0.0); anim.seek(0.0, true); anim.pause()
	_aim("RightUpperArm", "RightLowerArm", Vector3(-0.45, -0.35, 0.75)); _aim("RightLowerArm", "RightHand", Vector3(0.35, 0.55, 0.7)); _aim("LeftUpperArm", "LeftLowerArm", Vector3(0.45, -0.2, 0.75)); _aim("LeftLowerArm", "LeftHand", Vector3(-0.35, 0.6, 0.7))
const SEG := [[0.2, 0.55, 0.95, 16.0], [0.98, 1.33, 1.72, 19.0], [1.78, 2.1, 2.6, 29.0]] # start, blow, end, strength
func _leap_step_s(dt: float) -> void:
	if true: # up over their heads, then down with the staff
		leap += dt; velocity.y = 0.0; if leap < PLANT + 0.01: _vault_pose(leap - PLANT - 0.01, 0.0); return
		if not sprung: sprung = true; raid.sound("plant"); raid.sound("vault"); raid.chunks(tip, "earth", 5, 3.0, 0.045); shake = 0.1
		var u := minf((leap - PLANT - 0.01) / 0.72, 1.0); var g := leap_from.lerp(leap_to, smoothstep(0.0, 1.0, u)); g.y += sin(u * PI) * 3.0; global_position = g; model.rotation.y = atan2(leap_to.x - leap_from.x, leap_to.z - leap_from.z) if leap_to.distance_to(leap_from) > 0.3 else model.rotation.y
		if u <= 0.55: _vault_pose(u / 0.55 * 0.74, 0.0)
		if u > 0.55 and not struck: struck = true; whirl = 0.0; staff_home(); model.transform = Transform3D(Basis(Vector3.UP, vault_yaw), Vector3.ZERO); raid.sound("swing"); anim.play("StaffCombo", 0.1); anim.seek(SEG[2][0], true); anim.speed_scale = 1.25
		if u >= 1.0: leap = 0.0; global_position = leap_to; combo = 2; raid.slam_blow(global_position)
		return
func _strike_s(dt: float, ok: bool) -> void:
	if true:
		velocity.x = lerpf(velocity.x, 0.0, dt * 7.0); velocity.z = lerpf(velocity.z, 0.0, dt * 7.0); move_and_slide(); var at := anim.current_animation_position if anim.current_animation == "StaffCombo" else 9.0
		if not struck and at >= SEG[combo][1]: struck = true; raid.player_blow(SEG[combo][3] * Bag.power(), Bag.WEAPON[Bag.weapon].reach, combo)
		if at >= SEG[combo][2]:
			if queued and combo < 2 and ok: _swing(combo + 1)
			else: combo = -1
		return
