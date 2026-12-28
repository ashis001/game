class_name Bomb extends Node3D
## A pipe bomb: flies in an arc, then beeps. Everything that is not huge runs to the noise until it goes off.
static var live: Bomb
var from := Vector3.ZERO; var to := Vector3.ZERO; var k := 0.0; var dur := 0.7; var fuse := 2.6; var _beep := 0.0; var _l: OmniLight3D; var _m: Node3D
const LURE := 15.0; const REACH := 6.5
static func throw(a: Vector3, b: Vector3) -> void: var n := Bomb.new(); n.from = a; n.to = b; n.dur = clampf(a.distance_to(b) / 14.0, 0.35, 0.95); G.run.add_child(n)
func _ready() -> void:
	_m = Models.place("PipeBomb", self, Vector3.ZERO, 0.0, 0.42, true); global_position = from; _l = OmniLight3D.new(); _l.light_color = Color(1, 0.12, 0.05); _l.omni_range = 5; _l.light_energy = 0; _l.position.y = 0.5; add_child(_l)
func _exit_tree() -> void:
	if live == self: live = null
func _physics_process(dt: float) -> void:
	if not G.playing(): return
	if k < 1:
		k = minf(1, k + dt / dur); global_position = from.lerp(to, k) + Vector3.UP * sin(k * PI) * (1.2 + dur * 1.6); _m.rotation = Vector3(k * 13.0, 0, k * 5.0)
		if k >= 1: live = self; _m.rotation = Vector3(0, 0, PI / 2 - 0.1); _m.position.y = 0.06; Sfx.play("land", to, 0.7, 0.05, 1.5); Fx.dust_puff(to + Vector3.UP * 0.1, 0.4, 4); Fx.telegraph(to, REACH * 0.75, fuse, Color(1, 0.25, 0.1, 0.55)); Zombie.noise(to, 22.0)
		return
	fuse -= dt; _beep -= dt; _l.light_energy = move_toward(_l.light_energy, 0, dt * 30.0)
	if _beep <= 0: _beep = clampf(fuse * 0.16, 0.07, 0.4); _l.light_energy = 5.0; Sfx.play("click", global_position, 1.0, 0.0, 2.1); Fx.flare(global_position + Vector3.UP * 0.3, Color(3, 0.3, 0.1), 0.5)
	if fuse <= 0: _boom()
func _boom() -> void:
	var c := global_position; Fx.explosion(c + Vector3.UP * 0.4, 5.0); Sfx.play("explode", c, 1.0, 0.03, 0.9); G.cam.shake(0.9); G.main.hit_stop(0.06); Zombie.noise(c, 40.0); live = null; var before := G.mission.kills
	for z in Zombie.all.duplicate():
		var d := G.flat_dist(z.global_position, c)
		if d < REACH: z.hit((420.0 if z.big else 700.0) * (1.0 - d / (REACH * 1.5)), z.aim_point(), z.global_position - c, false, 3.5, true, true)
	var pd := G.flat_dist(G.player.global_position, c)
	if pd < 4.5: G.player.hurt(34.0 * (1.0 - pd / 6.0), G.flat(G.player.global_position - c), 9.0)
	var q := PhysicsShapeQueryParameters3D.new(); var s := SphereShape3D.new(); s.radius = REACH * 0.8; q.shape = s; q.collision_mask = G.OBSTACLE; q.transform.origin = c
	for h in get_world_3d().direct_space_state.intersect_shape(q, 32): Run.blow(h.collider)
	var n := G.mission.kills - before; Feats.add("bombed", n); Feats.top("blast", n)
	if n >= 5: G.hud.banner("%d IN ONE BLAST" % n, Hud.ORANGE, 1.6)
	queue_free()
