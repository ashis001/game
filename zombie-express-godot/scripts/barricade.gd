class_name Barricade extends Node3D
## Spiked timber the player can put up beside the train. The horde tears at whatever stands in its way, so this buys time;
## every blow against it costs the attacker blood.
static var all: Array[Barricade] = []
static var COST: int:
	get: return 2 if Run.n("barbed") > 0 else 4
const HP := 260.0
var hp := 0.0; var max_hp := HP; var hurt := 0.0; var _m: Node3D; var _body: StaticBody3D; var _pt: Point; var _shake := 0.0; var half := Vector2(1.7, 0.45)
func _enter_tree() -> void: all.append(self)
func _exit_tree() -> void: all.erase(self)
func _ready() -> void:
	_pt = Point.make(self, Vector3(-1.9, 0, 0), "BUILD BARRICADE", "barricade", 1.3, 2.2, build, func(): return hp < max_hp * 0.95 and Save.has("wood", COST))
	_pt.ring(Color(0.95, 0.75, 0.4, 0.28), 2.2)
func up() -> bool: return hp > 0
func build() -> void:
	Save.spend({"wood": COST}); Feats.add("built"); max_hp = HP * Run.k("barbed", 0.5); hp = max_hp; G.hud.toast("-%d WOOD   BARRICADE UP" % COST, Hud.GREEN, "barricade"); Sfx.play("repair", global_position, 0.9); Fx.dust_puff(global_position + Vector3.UP * 0.3, 1.2, 8)
	if _m == null:
		_m = Models.place("SpikeBarricade", self, Vector3.ZERO, 0.0, 3.4); _body = Models.box_body(self, Vector3(half.y * 2, 1.1, half.x * 2), Vector3(0, 0.55, 0), Vector3.ZERO, G.OBSTACLE)
func closest(p: Vector3) -> Vector3: var l := to_local(p); return to_global(Vector3(clampf(l.x, -half.y, half.y), 0, clampf(l.z, -half.x, half.x)))
func damage(a: float, at := Vector3.INF) -> void:
	if not up(): return
	hp -= a; hurt = 0.3; _shake = 1.0; Sfx.play("thud", global_position, 0.7, 0.15); Fx.chunk((at if at != Vector3.INF else global_position) + Vector3.UP * 0.7, Vector3.UP, 4, Color(0.24, 0.15, 0.08))
	if hp <= 0:
		hp = 0; _m.queue_free(); _m = null; _body.queue_free(); _body = null; Sfx.play("woodbreak", global_position, 1.0); Fx.chunk(global_position + Vector3.UP * 0.6, Vector3.UP, 26, Color(0.24, 0.15, 0.08)); Fx.dust_puff(global_position + Vector3.UP * 0.4, 1.6, 12); G.hud.toast("A BARRICADE FELL", Hud.RED, "barricade")
func _process(dt: float) -> void:
	hurt = maxf(0, hurt - dt); _shake = maxf(0, _shake - dt * 4)
	if _m: _m.rotation.z = sin(Time.get_ticks_msec() * 0.05) * 0.05 * _shake
