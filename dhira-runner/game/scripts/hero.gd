class_name Hero extends Node3D
## Dhira on the run: feet on the path at z = 0, always towards +x. main.gd moves it; this file only shows it.
var model: Node3D; var anim: AnimationPlayer; var sk: Skeleton3D; var staff: Node3D; var skins := []; var comb: Node3D; var t := 0.0; var hand := Vector3.ZERO
var act := "idle"; var at := 0.0; var strike := -1.0; var flip := -1.0; var speed := 7.0; var land := 0.0; var trail: MeshInstance3D; var tilt := 0.0; var vy := 0.0; var face := PI / 2; var hurt := 0.0
func _ready() -> void:
	model = load("res://assets/hero/Dhira_game.glb").instantiate(); add_child(model); anim = model.find_children("*", "AnimationPlayer", true, false)[0]; sk = model.find_children("*", "Skeleton3D", true, false)[0]; staff = model.find_child("Dhira_Staff*", true, false)
	for n in ["Idle", "Run"]: anim.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL; for m in model.find_children("*", "MeshInstance3D", true, false): skins.append(Art.toon(m, 0.0085 if m != staff else 0.006, 1.42)); m.extra_cull_margin = 3.0; m.lod_bias = 0.45 if Web.light() else 1.0
	var b := BoneAttachment3D.new(); b.bone_name = "UpperChest"; sk.add_child(b); comb = Node3D.new(); b.add_child(comb); var inv := sk.get_bone_global_rest(sk.find_bone("UpperChest")).affine_inverse() # honeycomb tied on the back: three cut-outs, a little apart
	for i in 3: var c := Art.piece("comb", 0.62 - absf(i - 1) * 0.07); c.position = Vector3(-0.045 + 0.045 * i, -0.36, 0); c.rotation.y = PI / 2; comb.add_child(c)
	comb.transform = inv * Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(0, 1.10, -0.235)); comb.visible = false
	spot = Art.shade(1.5); add_child(spot)
	trail = MeshInstance3D.new(); trail.mesh = ImmediateMesh.new(); var tm := StandardMaterial3D.new(); tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; tm.vertex_color_use_as_albedo = true; tm.cull_mode = BaseMaterial3D.CULL_DISABLED; trail.material_override = tm; trail.top_level = true; add_child(trail)
func set_act(n: String) -> void: if act != n: act = n; at = 0.0
func aim(a: String, b: String, d: Vector3, w := 1.0) -> void: # turn bone a until its child b lies in direction d
	var i := sk.find_bone(a); var g := sk.get_bone_global_pose(i); var from := (sk.get_bone_global_pose(sk.find_bone(b)).origin - g.origin).normalized(); var to := d.normalized(); var ax := from.cross(to); var ang := from.angle_to(to)
	if ang < 0.002 or w < 0.002: return
	ax = Vector3.RIGHT if ax.length() < 0.001 else ax.normalized(); g.basis = (Basis(ax, ang * w) * g.basis).orthonormalized(); sk.set_bone_global_pose(i, g)
func legs(a: Vector3, b: Vector3, c: Vector3, d: Vector3, w := 1.0) -> void: aim("LeftUpperLeg", "LeftLowerLeg", a, w); aim("LeftLowerLeg", "LeftFoot", b, w); aim("RightUpperLeg", "RightLowerLeg", c, w); aim("RightLowerLeg", "RightFoot", d, w)
func arms(a: Vector3, b: Vector3, c: Vector3, d: Vector3, w := 1.0) -> void: aim("LeftUpperArm", "LeftLowerArm", a, w); aim("LeftLowerArm", "LeftHand", b, w); aim("RightUpperArm", "RightLowerArm", c, w); aim("RightLowerArm", "RightHand", d, w)
func clip(n: String, blend := 0.12) -> void: if anim.current_animation != n: anim.play(n, blend)
var pts := []; var spot: MeshInstance3D
func show_it(dt: float) -> void:
	t += dt; at += dt; land = maxf(land - dt, 0.0); hurt = maxf(hurt - dt, 0.0); if strike >= 0.0: strike += dt; if strike > 0.42: strike = -1.0
	if flip >= 0.0: flip += dt; if flip > 0.46: flip = -1.0
	var up := Vector3.ZERO; var pitch := 0.0; var fwd := 0.0; staff.transform = Transform3D.IDENTITY
	match act:
		"idle": clip("Idle", 0.25); anim.advance(dt)
		"run": clip("Run"); anim.advance(dt * clampf(speed / 5.2, 1.0, 2.3)); aim("Spine", "Neck", Vector3(0, 1.0, 0.24 + hurt * 0.6), 0.55); fwd = 0.05
		"air": # a wide stride in the air; the second jump turns over
			clip("Run", 0.05); anim.seek(0.17, true); var k := smoothstep(0.0, 0.12, at); var fall := smoothstep(2.0, -7.0, vy)
			legs(Vector3(0.10, lerpf(-0.15, -0.8, fall), 1.0), Vector3(0.0, lerpf(-0.75, -1.0, fall), lerpf(-0.45, 0.35, fall)), Vector3(-0.10, lerpf(-0.75, -0.95, fall), lerpf(-0.8, 0.15, fall)), Vector3(0.0, lerpf(-0.30, -0.9, fall), lerpf(-1.0, -0.6, fall)), k)
			arms(Vector3(0.8, lerpf(0.15, 0.7, fall), 0.5), Vector3(0.4, 0.8, 0.5), Vector3(-0.8, lerpf(-0.1, 0.6, fall), -0.35), Vector3(-0.5, 0.7, 0.3), k); aim("Spine", "Neck", Vector3(0, 1, 0.2), 0.8)
			if flip >= 0.0: var u := flip / 0.46; pitch = TAU * smoothstep(0.0, 1.0, u); legs(Vector3(0.12, 0.05, 1), Vector3(0, -0.9, -0.6), Vector3(-0.12, -0.05, 1), Vector3(0, -0.9, -0.6), sin(u * PI)); staff.transform = Transform3D(Basis(Vector3.RIGHT, u * TAU * 2.0), Vector3.ZERO)
		"slide": # feet first, leaning far back, one hand near the ground
			clip("Idle", 0.05); anim.advance(dt); var k := smoothstep(0.0, 0.10, at); legs(Vector3(0.10, 0.10, 1.0), Vector3(0.05, 0.02, 1.0), Vector3(-0.12, 0.42, 0.9), Vector3(-0.05, -0.75, 0.75), k); arms(Vector3(0.7, -0.5, -0.6), Vector3(0.3, -0.7, -0.6), Vector3(-0.8, 0.3, -0.3), Vector3(-0.3, 0.3, 0.9), k); pitch = -0.78 * k; aim("Neck", "Head", Vector3(0, 0.9, 0.75), k); up.y = -0.50 * k
		"swing": # one hand on the vine, the body trails behind
			clip("Idle", 0.05); anim.seek(0.0, true); var s := clampf(tilt * 1.3, -1, 1); legs(Vector3(0.12, -0.65, 0.55 + s * 0.5), Vector3(0, -0.8, -0.6), Vector3(-0.12, -0.8, 0.2 + s * 0.6), Vector3(0, -0.7, -0.7)); arms(Vector3(0.12, 1, 0.12), Vector3(-0.04, 1, 0.05), Vector3(-0.9, 0.2, -0.3 - s * 0.4), Vector3(-0.5, 0.5, 0.2)); aim("Neck", "Head", Vector3(0, 0.9, 0.35)); pitch = -tilt
		"thrown": clip("Run", 0.05); anim.seek(0.17, true); var u := at * 1.6; pitch = -TAU * smoothstep(0.0, 1.0, clampf(u, 0, 1)); legs(Vector3(0.4, -0.5, 0.7), Vector3(0.2, -0.8, -0.4), Vector3(-0.4, -0.7, 0.3), Vector3(-0.2, -0.8, -0.5)); arms(Vector3(0.9, 0.7, 0), Vector3(0.5, 1, 0.2), Vector3(-0.9, 0.7, 0), Vector3(-0.5, 1, 0.2))
		"reach": clip("Idle", 0.2); anim.advance(dt); var k := smoothstep(0.0, 0.3, at); arms(Vector3(0.25, 1, 0.45), Vector3(0.0, 1, 0.35), Vector3(-0.5, -0.8, 0), Vector3(-0.2, -0.8, 0.3), k); aim("Neck", "Head", Vector3(0, 1, -0.25), k); aim("Spine", "Neck", Vector3(0, 1, 0.05), k); up.y = 0.04 * k
		"scared": clip("Idle", 0.05); anim.advance(dt * 3.0); var s := sin(t * 42.0) * 0.05; arms(Vector3(0.9, 0.25 + s, 0.35), Vector3(0.2, 1, 0.1), Vector3(-0.9, 0.25 - s, 0.35), Vector3(-0.2, 1, 0.1)); legs(Vector3(0.3, -1, 0.15), Vector3(0.1, -1, -0.2), Vector3(-0.3, -1, 0.15), Vector3(-0.1, -1, -0.2)); up.y = maxf(0.0, sin(minf(at / 0.35, 1.0) * PI)) * 0.35; aim("Spine", "Neck", Vector3(s, 1, -0.22))
		"dive": clip("Run", 0.05); anim.seek(0.17, true); pitch = lerpf(-0.3, 1.9, smoothstep(0.1, 0.8, at)); legs(Vector3(0.1, -1, -0.1), Vector3(0.05, -1, -0.25), Vector3(-0.1, -1, 0.05), Vector3(-0.05, -1, -0.15)); arms(Vector3(0.2, 1, 0.3), Vector3(0, 1, 0.1), Vector3(-0.2, 1, 0.3), Vector3(0, 1, 0.1))
	if strike >= 0.0 and act != "swing": # the staff comes round from behind and down in front
		var u := strike / 0.42; var k := sin(minf(u * 1.15, 1.0) * PI); var a := lerpf(2.5, -0.55, smoothstep(0.05, 0.62, u)); var d := Vector3(0.0, sin(a), cos(a)); aim("Spine", "Neck", Vector3(0, 1, lerpf(-0.2, 0.5, u)), 0.8); aim("RightUpperArm", "RightLowerArm", Vector3(-0.35, d.y, d.z), k); aim("RightLowerArm", "RightHand", Vector3(-0.1, d.y, d.z), k); aim("LeftUpperArm", "LeftLowerArm", Vector3(0.1, d.y - 0.2, d.z + 0.3), k); staff.transform = Transform3D(Basis(Vector3.RIGHT, -u * TAU * 1.5), Vector3.ZERO)
	if land > 0.0: up.y -= sin(land / 0.16 * PI) * 0.10
	var r := Basis(Vector3.UP, face) * Basis(Vector3.RIGHT, pitch); model.transform = Transform3D(r, Vector3(0, 0.72, 0) - r * Vector3(0, 0.72, 0) + up + Vector3(fwd, 0, 0))
	var gy := World.h(position.x); spot.position = Vector3(0, gy - position.y + 0.03, 0); spot.rotation.z = atan(World.h(position.x + 0.5) - World.h(position.x - 0.5)); spot.scale = Vector3.ONE * clampf(1.0 - (position.y - gy) * 0.16, 0.3, 1.0); spot.visible = act != "dive" and position.y > gy - 0.3
	_trail(dt)
func glow(c: Color) -> void: for s in skins: s.set_shader_parameter("flash", c)
func _trail(dt: float) -> void: # the painted arc behind the staff
	var on := strike >= 0.0 or flip >= 0.0; var y := staff.global_basis.y.normalized(); if on: pts.push_front([staff.global_position + y * 0.72, staff.global_position + y * 0.25, 0.0])
	for p in pts: p[2] += dt
	while pts.size() > 0 and pts[-1][2] > 0.13: pts.pop_back()
	var m: ImmediateMesh = trail.mesh; m.clear_surfaces(); if pts.size() < 3: return
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); for p in pts: var a: float = 1.0 - p[2] / 0.13; m.surface_set_color(Color(1.0, 0.97, 0.85, 0.85 * a)); m.surface_add_vertex(p[0]); m.surface_set_color(Color(1.0, 0.85, 0.5, 0.0)); m.surface_add_vertex(p[1])
	m.surface_end()
