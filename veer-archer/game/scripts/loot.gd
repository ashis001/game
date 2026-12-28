class_name Loot extends Node3D
## Mangoes (the money of the vanaras, called "coin" inside the code) and healing lotus flowers that pop out, bounce, and fly to Dhira; treasure chests; clay pots to break.
var raid; var kind := "coin"; var amount := 1; var vel := Vector3.ZERO; var age := 0.0; var hold := 0.55; var body: Node3D; var lid: Node3D; var beam: MeshInstance3D; var gift := {}; var opened := false; var rest := false
static func drop(r, k: String, n: int, p: Vector3, fountain := false) -> void:
	var l := Loot.new(); l.raid = r; l.kind = k; l.amount = n; var a := randf() * TAU; var o := randf_range(1.0, 2.6); l.vel = Vector3(cos(a) * o, randf_range(6.0, 8.5) if fountain else randf_range(4.0, 6.0), sin(a) * o); l.hold = randf_range(1.0, 1.6) if fountain else 0.55; l.position = p; r.add_child(l)
static func place(r, k: String, p: Vector3, g := {}) -> Loot:
	var l := Loot.new(); l.raid = r; l.kind = k; l.gift = g; l.position = p; l.rest = true; r.add_child(l); return l
func _ready() -> void:
	body = load({"coin": "res://assets/loot/mango.glb", "lotus": "res://assets/vale/lotus_bloom.glb"}.get(kind, "res://assets/loot/" + kind + ".glb")).instantiate(); add_child(body); add_to_group("loot_" + kind)
	if kind == "coin": body.scale = Vector3.ONE * 1.25; body.position.y = 0.16; body.rotation.y = randf() * TAU
	if kind == "lotus": body.scale = Vector3.ONE * 1.3; body.position.y = 0.2; body.find_children("*", "MeshInstance3D", true, false)[0].material_override = raid.lv.vale.paint("plant", {"far_": 200.0, "still": 1.0, "petal": Color(0.93, 0.36, 0.58), "petal2": Color(1.0, 0.84, 0.88)})
	if kind == "pot": body.scale = Vector3.ONE * 1.35; rotation.y = randf() * TAU
	if kind == "chest":
		lid = body.find_child("ChestLid*", true, false); body.scale = Vector3.ONE * 0.01; create_tween().tween_property(body, "scale", Vector3.ONE * 1.35, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); beam = raid.pillar(global_position, Color(1.0, 0.7, 0.25), 0.7, 7.0, 0.0); raid.dust(global_position); raid.sound("blast")
func _physics_process(dt: float) -> void:
	age += dt; var p: Dhira = raid.lv.dhira; if p == null: return
	var to := p.global_position + Vector3.UP * 0.8 - global_position; var far := to.length()
	match kind:
		"pot": return
		"chest": if not opened and age > 0.6 and far < 2.1: _open()
		_:
			body.rotation.y += dt * 2.2; body.scale = Vector3.ONE * (1.25 if kind == "coin" else 1.3) * (clampf(global_position.distance_to(p.cam.global_position) / 2.6, 0.15, 1.0) if p.fpp or p.acting else 1.0)
			if (age > hold or rest) and not p.down and far < (2.2 if rest and vel == Vector3.ZERO else 14.0):
				rest = false; hold = 0.0; vel = vel.lerp(to.normalized() * 15.0, minf(1.0, dt * 9.0)); global_position += vel * dt
				if far < 0.75: raid.collect(kind, amount, global_position); queue_free()
				return
			if rest: return
			vel.y -= 16.0 * dt; global_position += vel * dt; var g := Ridge.height(global_position.x, global_position.z)
			if global_position.y < g: global_position.y = g; vel = Vector3(vel.x * 0.4, absf(vel.y) * 0.35, vel.z * 0.4)
func _open() -> void:
	opened = true; raid.sound("chest"); raid.sound("treasure"); create_tween().tween_property(lid, "rotation:x", -1.9, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); var top := global_position + Vector3.UP * 0.9; raid.star(top, 2.2, Color(1.0, 0.85, 0.4)); raid.burst(top, 40, 1.1, 0.10, 4.5, Color(1.0, 0.8, 0.3), -3.0, true); raid.flash_light(top, Color(1.0, 0.8, 0.4), 5.0, 0.8)
	var n: int = gift.get("coins", 40); for i in 14: Loot.drop(raid, "coin", n / 14 + (n % 14 if i == 0 else 0), top, true)
	for i in int(gift.get("lotus", 0)): Loot.drop(raid, "lotus", 35, top, true)
	if beam: create_tween().tween_property(beam.mesh.material, "shader_parameter/power", 0.0, 1.0).from(0.6)
	raid.chest_opened(self)
func smash() -> void:
	raid.sound("pot"); var c := global_position + Vector3.UP * 0.35; raid.chunks(global_position, "clay", 9, 3.6); raid.dust(global_position)
	for i in randi_range(2, 4): Loot.drop(raid, "coin", 1, c)
	if randf() < 0.18: Loot.drop(raid, "lotus", 20, c)
	queue_free()
