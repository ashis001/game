class_name Pickup extends Node3D
## Loot dropped by the infected: pops out, then flies to the player.
static var box_: BoxMesh
var power := ""
static func reward(k: String, pos: Vector3) -> void:
	var p := Pickup.new(); p.power = k; p.position = pos + Vector3.UP * 0.6; p.vel = Vector3(0, 5, 0); G.run.add_child(p); G.hud.toast(Defs.POWER[k].name + "  GRAB IT!", Defs.POWER[k].c, Defs.POWER[k].icon); Sfx.ui("objective", 0.6)
var res := "scrap"; var amount := 1; var age := 0.0; var vel := Vector3.ZERO; var core: MeshInstance3D
static func drop(r: String, n: int, pos: Vector3) -> void:
	var p := Pickup.new(); p.res = r; p.amount = n; p.position = pos + Vector3.UP * 0.6; p.vel = Vector3(randf_range(-2, 2), 4, randf_range(-2, 2)); G.run.add_child(p)
func _col() -> Color: return Defs.COLOR.get(res, Color(1, 0.45, 0.2) if res == "bomb" else Color(0.4, 1, 0.45))
func _ready() -> void:
	if power != "":
		var pc: Color = Defs.POWER[power].c; core = MeshInstance3D.new(); add_child(core)
		for e in [[2.6, Fx.dot_tex(2.2), Color(pc.r, pc.g, pc.b, 0.5), true], [1.15, G.hud.icon(Defs.POWER[power].icon), Color(1, 1, 1, 1), false]]:
			var qm := QuadMesh.new(); qm.size = Vector2(e[0], e[0]); qm.material = Mats.card(e[1], e[2], e[3]); qm.material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; qm.material.no_depth_test = not e[3]; var mi := MeshInstance3D.new(); mi.mesh = qm; add_child(mi)
		var li := OmniLight3D.new(); li.light_color = pc; li.light_energy = 2.5; li.omni_range = 5; add_child(li); var up := Node3D.new(); up.rotation.x = PI / 2; add_child(up); Fx.beam(up, 7.0, 0.7, Color(pc.r, pc.g, pc.b, 0.45)); return
	core = MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.2, 0.12, 0.14); b.material = Mats.solid(_col() * 0.55, 0.45, 0.5, 0.25); core.mesh = b; add_child(core)
	var g := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.8, 0.8); var c: Color = _col(); q.material = Mats.card(Fx.dot_tex(2.2), Color(c.r, c.g, c.b, 0.22), true); q.material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; g.mesh = q; add_child(g)
func _process(dt: float) -> void:
	age += dt; core.rotation = Vector3(age * 1.5, age * 2.4, 0); var p := G.player
	if age < 0.6:
		vel.y -= 14 * dt; position += vel * dt
		if position.y < 0.45: position.y = 0.45; vel *= 0.4; vel.y = absf(vel.y)
	elif p and p.alive() and not p.hidden_:
		var to := p.global_position + Vector3.UP - position; var d := to.length()
		if d < (5.5 if power == "" else 2.0): position += to / d * lerpf(14, 4, d / 5.5) * dt
		else: position.y = 0.5 + sin(age * 4) * 0.08
		if d < 0.8 and power != "": G.mission.power(power); queue_free(); return
		if d < 0.8 and res == "bomb": Save.d.bombs += 1; G.hud.toast("+1 PIPE BOMB", Hud.ORANGE, "w_PipeBomb"); Sfx.play("pickup", position, 0.7); queue_free(); return
		if d < 0.8 and res == "medkit": Save.d.medkits += 1; G.hud.toast("+1 MEDICAL KIT", Hud.GREEN, "first-aid-kit"); Sfx.play("pickup", position, 0.7); queue_free(); return
		if d < 0.8: G.mission.gain(res, amount); G.hud.toast("+%d %s" % [amount, res.to_upper()], Defs.COLOR[res], Defs.ICON[res]); Sfx.play("pickup", position, 0.5, 0.15); queue_free()
	if power != "" and age > 15: visible = fmod(age, 0.4) < 0.26
	if age > (45 if power == "" else 20): queue_free()
