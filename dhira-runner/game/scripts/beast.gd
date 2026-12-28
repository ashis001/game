class_name Beast extends Node3D
## The solid animals. Every move here is made by turning bones with waves, so no recorded animation is needed.
var kind := ""; var sk: Skeleton3D; var t := randf() * 9.0; var act := "go"; var at := 0.0; var pace := 1.0; var body: Node3D; var rest := {}
static func make(k: String) -> Beast: var b := Beast.new(); b.kind = k; return b
func _ready() -> void:
	body = load("res://assets/animals/%s.glb" % kind).instantiate(); add_child(body); sk = body.find_children("*", "Skeleton3D", true, false)[0]; for m in body.find_children("*", "MeshInstance3D", true, false): Art.toon(m, 0.012 if kind != "elephant" else 0.017, 1.12); m.extra_cull_margin = 2.0
	var sp := Art.shade({"boar": 2.6, "porcupine": 1.7, "elephant": 3.6}.get(kind, 1.2)); sp.position.y = 0.04 if kind != "hornbill" else -1.38; add_child(sp)
	body.rotation.y = -PI / 2; body.scale = Vector3.ONE * {"boar": 1.12, "porcupine": 1.45, "elephant": 1.35, "hornbill": 1.5}.get(kind, 1.0)
func turn(b: String, axis: Vector3, a: float) -> void: # around an axis of the animal: X sideways, Y up, Z forward
	var i := sk.find_bone(b); if i < 0: return
	if not rest.has(i): rest[i] = [sk.get_bone_global_rest(i).basis.orthonormalized().inverse(), sk.get_bone_rest(i).basis.get_rotation_quaternion(), sk.get_bone_rest(i).origin]
	sk.set_bone_pose_rotation(i, rest[i][1] * Quaternion((rest[i][0] * axis).normalized(), a))
func lift(b: String, v: Vector3) -> void: turn(b, Vector3.UP, 0.0); var i := sk.find_bone(b); sk.set_bone_pose_position(i, rest[i][2] + v)
func legs(p: float, w: float, trot := true) -> void:
	for n in [["FL", 0.0], ["BR", 0.0 if trot else 1.4], ["FR", PI], ["BL", PI if trot else PI + 1.4]]: var a := sin(p + n[1]); turn(n[0] + "1", Vector3.RIGHT, -a * w); turn(n[0] + "2", Vector3.RIGHT, maxf(0.0, cos(p + n[1])) * w * 1.5)
func _process(dt: float) -> void:
	t += dt * pace; at += dt
	match kind:
		"boar":
			var p := t * 17.0; for n in [["FL", 0.0], ["FR", 0.5], ["BL", PI], ["BR", PI + 0.5]]: var a := sin(p + n[1]); turn(n[0] + "1", Vector3.RIGHT, -a * 0.75); turn(n[0] + "2", Vector3.RIGHT, maxf(0.0, cos(p + n[1])) * 1.1)
			body.rotation.x = 0.0; body.position.y = absf(sin(p * 0.5)) * 0.12; body.rotation.z = sin(p) * 0.06; turn("Head", Vector3.RIGHT, 0.22 + sin(p + 0.6) * 0.12); turn("Tail", Vector3.UP, sin(t * 21.0) * 0.6); turn("EarL", Vector3.FORWARD, sin(p) * 0.25); turn("EarR", Vector3.FORWARD, -sin(p) * 0.25)
		"porcupine":
			legs(t * 9.0, 0.5); body.position.y = absf(sin(t * 9.0)) * 0.015; body.rotation.z = sin(t * 9.0) * 0.05; turn("Head", Vector3.UP, sin(t * 2.1) * 0.35); if act == "roll": body.rotation.z += at * 14.0
		"hornbill":
			var f := sin(t * 11.0); var g := sin(t * 11.0 - 0.9); turn("WingL1", Vector3(0, 0, 1), f * 0.65 + 0.12); turn("WingL2", Vector3(0, 0, 1), g * 0.55); turn("WingR1", Vector3(0, 0, 1), -f * 0.65 - 0.12); turn("WingR2", Vector3(0, 0, 1), -g * 0.55); turn("Head", Vector3.RIGHT, sin(t * 11.0) * 0.08); turn("Tail", Vector3.RIGHT, sin(t * 3.0) * 0.15); body.position.y = -f * 0.10
		"elephant":
			var up := smoothstep(0.0, 0.16, at) * (1.0 - smoothstep(0.6, 1.3, at)) if act == "throw" else 0.0; legs(0.0, 0.0); body.position.y = absf(sin(t * 2.2)) * 0.02; body.rotation.z = sin(t * 2.2) * 0.02; for i in 5: turn("Trunk%d" % (i + 1), Vector3.RIGHT, lerpf(sin(t * 1.7 - i * 0.6) * 0.10 + (0.10 if i > 2 else 0.0), -[1.0, 0.45, 0.3, 0.2, 0.1][i], up))
			turn("Head", Vector3.RIGHT, -0.35 * up + sin(t * 1.3) * 0.04); var e := 0.18 + sin(t * 2.6) * 0.22 + up * 0.5; turn("EarL", Vector3.UP, -e); turn("EarR", Vector3.UP, e); turn("Tail", Vector3.FORWARD, sin(t * 3.0) * 0.4)
