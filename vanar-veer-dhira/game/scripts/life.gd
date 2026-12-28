class_name Life extends Gaze
## What makes a demon live, on top of any clip: it breathes, blinks, looks at Dhira with eyes and head, opens its mouth when it shouts, clenches its free hand,
## leans into its run, is thrown back by a blow, and its tail, ears, wings and cloth swing by themselves. The hound's neck stays with Gaze.
const PAL := { # pupil, iris, dark ring, white of the eye, lid
	"CaveTroll": ["080504", "ffd23a", "c95c08", "d9c894", "2f3f39"], "Minotaur": ["04060a", "bfe6ff", "3f8fe0", "39404e", "10121a"], "LizardWarrior": ["060804", "ffd93a", "d8800e", "a89a52", "4b6129"],
	"GoblinShaman": ["0a0604", "ffc846", "b8600e", "d8cfae", "535c45"], "Gargoyle": ["0a0202", "ffb070", "ff4a1c", "4a1410", "3a373d"], "Hellhound": ["0a0301", "ffd060", "ff7a18", "5a1a08", "332926"]}
const JAW := {"CaveTroll": 21.0, "Minotaur": 17.0, "LizardWarrior": 27.0, "GoblinShaman": 19.0, "Gargoyle": 9.0, "Hellhound": 7.0}
const HEAVY := {"CaveTroll": 0.62, "Minotaur": 0.72, "LizardWarrior": 1.0, "GoblinShaman": 1.25, "Gargoyle": 0.9, "Hellhound": 1.5, "FootSoldier": 1.0}
static var mats := {}
static func skin_of(n: String) -> Texture2D: return load("res://assets/characters/skins/" + (n if n != "Hellhound" else "Hellhound_fur") + ".png")
static func is_face(q: MeshInstance3D) -> bool: return str(q.name).ends_with("_Face") and not str(q.name).begins_with("Foot") or str(q.name).ends_with("_Features")
static func face(n: String) -> StandardMaterial3D: # eyes, lids, teeth and tongue: sixteen colours in a row, the mesh points at them
	if mats.has(n): return mats[n].duplicate()
	var c := Image.create(16, 1, false, Image.FORMAT_RGB8); var g := c.duplicate() as Image; var r := c.duplicate() as Image; var l: Array = PAL[n] + ["5e161c", "e2d6b4", "8c3038", "160406"]; var ro := [0.12, 0.12, 0.12, 0.2, 0.85, 0.45, 0.35, 0.4, 1.0]
	for i in l.size(): c.set_pixel(i, 0, Color(l[i])); r.set_pixel(i, 0, Color(ro[i], ro[i], ro[i])); g.set_pixel(i, 0, Color(l[i]) * (0.55 if i == 1 else (0.35 if i == 2 else 0.0)))
	var m := StandardMaterial3D.new(); m.albedo_texture = ImageTexture.create_from_image(c); m.roughness_texture = ImageTexture.create_from_image(r); m.emission_enabled = true; m.emission_texture = ImageTexture.create_from_image(g); m.emission_energy_multiplier = 1.0; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST; mats[n] = m; return m.duplicate()

var who := ""; var body: Node3D; var heavy := 1.0; var look := 0.0; var mood := 0.0; var awake := 1.0; var grip := 0.0
var ix := {}; var chains := []; var shapes: MeshInstance3D; var hand := []
var jaw := 0.0; var jaw_to := 0.0; var jaw_t := 0.0; var blink := 0.0; var next_blink := 1.0; var dart := Vector2.ZERO; var next_dart := 0.5; var hx := Vector2.ZERO; var ex := Vector2.ZERO
var bend := Vector3.ZERO; var bend_v := Vector3.ZERO; var lean := Vector2.ZERO; var was := Vector3.ZERO; var vel := Vector3.ZERO; var yaw_was := 0.0; var tight := 0.0; var started := false
var steps := false; var hips := 0.0; var backward := false # steps: the legs walk where the body really goes, while chest and head keep facing Dhira
static func born(sk: Skeleton3D, n: String, moving: Node3D) -> Life:
	var l := Life.new(); l.who = n; l.body = moving; l.heavy = HEAVY.get(n, 1.0); l.t = randf() * 9.0; l.next_blink = randf() * 3.0; sk.add_child(l); l._find(sk); return l
func _find(sk: Skeleton3D) -> void:
	for b in ["Hips", "Spine", "Chest", "UpperChest", "Neck", "Head", "Jaw", "LeftEye", "RightEye", "LeftLid", "RightLid", "LeftShoulder", "RightShoulder"]: ix[b] = sk.find_bone(b)
	for f in ["Thumb", "Index", "Middle", "Ring"]: for p in ["A", "B"]: var b := sk.find_bone("Left" + f + p); if b >= 0: hand.append([b, 1.0 if f != "Thumb" else 0.55])
	for c: Array in [["Tail1", 60.0, 5.0], ["Tail2", 46.0, 4.4], ["Tail3", 36.0, 3.8], ["Tail4", 28.0, 3.2], ["Tail5", 24.0, 3.0], ["LeftEar", 170.0, 9.0], ["RightEar", 170.0, 9.0], ["LeftWing2", 130.0, 9.0], ["RightWing2", 130.0, 9.0], ["LeftWing3", 80.0, 7.0], ["RightWing3", 80.0, 7.0], ["BackCloth1", 90.0, 6.0], ["BackCloth2", 60.0, 5.0], ["FrontCloth2", 70.0, 6.0], ["FrontCloth3", 55.0, 5.0]]:
		var b := sk.find_bone(c[0]); if b < 0: continue
		var kids := sk.get_bone_children(b); var tip := sk.get_bone_rest(kids[0]).origin if kids.size() > 0 else Vector3(0, sk.get_bone_rest(b).origin.length() * 0.9, 0); chains.append({"b": b, "tip": tip, "k": c[1], "d": c[2], "p": Vector3.ZERO, "v": Vector3.ZERO, "ear": str(c[0]).ends_with("Ear")})
	if who == "FootSoldier": for q in sk.find_children("*", "MeshInstance3D", true, false): if str(q.name).ends_with("_Face"): shapes = q
func say(open: float, s: float) -> void: jaw_to = open; jaw_t = s
func sleep(s: float) -> void: var w := create_tween(); w.tween_property(self, "awake", 0.0, s) # the eyes close, the breath stops
func blow(world_dir: Vector3, hard: float) -> void: # a blow throws the upper body away from it, then it swings back
	var d := body.global_basis.orthonormalized().inverse() * world_dir; bend_v += Vector3(d.z, 0, -d.x) * hard * (5.2 if heavy > 0.8 else 2.4); blink = 1.0; say(0.7, 0.22)
func turn(sk: Skeleton3D, b: int, r: Basis) -> void:
	if b < 0: return
	var g := sk.get_bone_global_pose(b); g.basis = r * g.basis; sk.set_bone_global_pose(b, g)
func rot(a: Vector3) -> Basis: var l := a.length(); return Basis(a / l, l) if l > 0.0001 else Basis.IDENTITY
func _process_modification_with_delta(dt: float) -> void:
	if who == "Hellhound": super(dt)
	else: t += dt
	var sk := get_skeleton(); if sk == null or ix.is_empty() or body == null: return
	dt = minf(dt, 0.05); var here := sk.global_position; var world := sk.global_basis.orthonormalized(); var inv := world.inverse()
	if not started or here.distance_to(was) > 2.0: started = true; was = here; vel = Vector3.ZERO; yaw_was = world.get_euler().y; for c in chains: c.p = Vector3.ZERO
	var v := (here - was) / maxf(dt, 0.001); was = here; var old := vel; vel = vel.lerp(v, 1.0 - exp(-dt * 10.0)); var acc := inv * ((vel - old) / maxf(dt, 0.001)); var loc := inv * vel; var y := world.get_euler().y; var spin := angle_difference(yaw_was, y) / maxf(dt, 0.001); yaw_was = y
	var cam := get_viewport().get_camera_3d(); var far := cam.global_position.distance_to(here) if cam else 0.0; if far > 45.0: return
	# sidesteps and steps back
	var way := 0.0; if steps and loc.length() > 0.25: way = atan2(loc.x, loc.z); backward = absf(way) > (1.9 if not backward else 1.4); if backward: way = wrapf(way + PI, -PI, PI)
	hips = lerpf(hips, clampf(way, -1.15, 1.15), 1.0 - exp(-dt * 7.0)); if absf(hips) > 0.01: var hp := Vector3(0, hips, 0); turn(sk, ix.Hips, rot(hp)); turn(sk, ix.Spine, rot(-hp * 0.42)); turn(sk, ix.Chest, rot(-hp * 0.36)); turn(sk, ix.UpperChest, rot(-hp * 0.22))
	# leaning and being thrown back
	lean = lean.lerp(Vector2(clampf(acc.z * 0.012, -0.16, 0.16), clampf(-spin * 0.035 * clampf(loc.length() * 0.4, 0.2, 1.0), -0.16, 0.16)), 1.0 - exp(-dt * 6.0)) * awake
	bend_v += (-bend * 150.0 * heavy - bend_v * 11.0) * dt; bend += bend_v * dt; bend = bend.limit_length(0.62)
	var breath := sin(t * 2.1 * heavy) * 0.5 + 0.5; var br := (breath - 0.5) * 0.045 * awake; var a := Vector3(lean.x, 0, lean.y) + bend
	turn(sk, ix.Spine, rot(a * 0.45)); turn(sk, ix.Chest, rot(a * 0.35 + Vector3(-br, 0, 0))); turn(sk, ix.UpperChest, rot(a * 0.2 + Vector3(-br, sin(t * 0.63) * 0.02 * awake, 0))); turn(sk, ix.Neck, rot(-a * 0.25 + Vector3(br * 1.4, 0, 0) + bend * 0.35))
	for s in ["LeftShoulder", "RightShoulder"]: turn(sk, ix[s], rot(Vector3(0, 0, (0.05 if s == "LeftShoulder" else -0.05) * breath * awake)))
	# where it looks: the eyes go first, the head follows
	var hb: int = ix.Head; if hb < 0: return
	var hg := sk.get_bone_global_pose(hb); var hr := (hg.basis * sk.get_bone_global_rest(hb).basis.inverse()).orthonormalized(); var to := Vector2.ZERO
	if look > 0.0: var e := hr.inverse() * (inv * (goal - sk.global_transform * hg.origin)).normalized(); to = Vector2(atan2(e.x, e.z), -asin(clampf(e.y, -1.0, 1.0))); if absf(to.x) > 2.2: to = Vector2.ZERO
	next_dart -= dt; if next_dart <= 0.0: next_dart = randf_range(0.4, 1.9); dart = Vector2(randf_range(-1, 1), randf_range(-0.6, 0.6)) * (0.09 if look > 0.0 else 0.32)
	var limit := Vector2(clampf(to.x, -0.75, 0.75), clampf(to.y, -0.45, 0.45)); hx = hx.lerp(limit * look * 0.85 if look > 0.0 else dart * 0.5, 1.0 - exp(-dt * 7.0 * heavy)) if who != "Hellhound" else Vector2.ZERO
	if who != "Hellhound": turn(sk, ix.Neck, hr * rot(Vector3(hx.y * 0.35, hx.x * 0.4, 0)) * hr.inverse()); turn(sk, hb, hr * rot(Vector3(hx.y * 0.65, hx.x * 0.6, 0)) * hr.inverse())
	hg = sk.get_bone_global_pose(hb); hr = (hg.basis * sk.get_bone_global_rest(hb).basis.inverse()).orthonormalized(); var hi := hr.inverse()
	if look > 0.0: var e2 := hi * (inv * (goal - sk.global_transform * hg.origin)).normalized(); to = Vector2(atan2(e2.x, e2.z), -asin(clampf(e2.y, -1.0, 1.0)))
	var et := Vector2(clampf(to.x * look + dart.x, -0.5, 0.5), clampf(to.y * look + dart.y, -0.32, 0.32)); ex = ex.lerp(et, 1.0 - exp(-dt * 26.0)); var er := hr * rot(Vector3(ex.y, ex.x, 0)) * hi; turn(sk, ix.LeftEye, er); turn(sk, ix.RightEye, er)
	# lids and mouth
	next_blink -= dt; if next_blink <= 0.0: next_blink = randf_range(1.6, 5.0) if randf() > 0.2 else 0.22; blink = 1.0
	blink = maxf(blink - dt * 6.5, 0.0); jaw_t -= dt; if jaw_t <= 0.0: jaw_to = 0.0
	jaw = lerpf(jaw, jaw_to, 1.0 - exp(-dt * (26.0 if jaw_to > jaw else 9.0))); var shut := maxf(sin(minf(blink, 1.0) * PI), 1.0 - awake); var lid := lerpf(0.09 * mood + ex.y * 0.25 - 0.16 * jaw, 0.86, shut); var lr := hr * rot(Vector3(lid, 0, 0)) * hi; turn(sk, ix.LeftLid, lr); turn(sk, ix.RightLid, lr)
	var open := clampf(jaw * (0.92 + 0.08 * sin(t * 34.0)) + breath * 0.07 * awake, 0.0, 1.1); if ix.Jaw >= 0: turn(sk, ix.Jaw, hr * rot(Vector3(deg_to_rad(JAW.get(who, 15.0)) * open, 0, 0)) * hi)
	if shapes: for q in [["BlinkLeft", shut], ["BlinkRight", shut], ["MouthOpen", open * 0.9], ["Angry", clampf(0.35 + mood * 0.5, 0, 1)], ["EyesWide", jaw * 0.5]]: var i := shapes.find_blend_shape_by_name(q[0]); if i >= 0: shapes.set_blend_shape_value(i, q[1])
	if far > 28.0: return
	# the free hand
	tight = lerpf(tight, maxf(grip, jaw * 0.8), 1.0 - exp(-dt * 9.0)); if not hand.is_empty():
		var hn := sk.find_bone("LeftHand"); var hq := sk.get_bone_global_pose(hn).basis.orthonormalized() * sk.get_bone_global_rest(hn).basis.orthonormalized().inverse(); for i in hand.size(): var h: Array = hand[i]; turn(sk, h[0], hq * rot(Vector3(0, 0, -(0.06 + 0.07 * sin(t * 1.3 + i * 0.8) + tight * 0.75) * h[1])) * hq.inverse())
	# what hangs loose
	for c in chains:
		var g := sk.global_transform * sk.get_bone_global_pose(c.b); var want: Vector3 = g * (c.tip as Vector3); if c.p == Vector3.ZERO: c.p = want; c.v = Vector3.ZERO
		var wind := Vector3(sin(t * 1.7 + c.b) * 0.5, 0, cos(t * 1.3 + c.b) * 0.3) if not c.ear else Vector3(0, -7.0 * maxf(sin(t * 0.9 + c.b * 2.0) - 0.96, 0.0) * 25.0, 0); c.v += ((want - c.p) * c.k + wind - c.v * c.d) * dt; c.p += c.v * dt
		var r: Vector3 = want - g.origin; var p: Vector3 = c.p - g.origin; var l := r.length(); if l < 0.01: continue
		var ang := r.angle_to(p); if p.length() < 0.01: continue
		if ang > 0.75: p = r.slerp(p.normalized() * l, 0.75 / ang)
		c.p = g.origin + p.normalized() * l; if ang > 0.002: var ax := inv * r.cross(p); if ax.length() > 1e-6: turn(sk, c.b, Basis(ax.normalized(), r.angle_to(p)))
