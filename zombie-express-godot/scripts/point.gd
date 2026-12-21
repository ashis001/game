class_name Point extends Node3D
## Anything the player can use by holding the action key.
static var all: Array[Point] = []
var prompt := "USE"; var icon := "hand"; var hold := 1.0; var radius := 2.4
var cond := Callable(); var on_use := Callable(); var rate := Callable(); var on_start := Callable()
func _enter_tree() -> void: all.append(self)
func _exit_tree() -> void: all.erase(self)
func ok() -> bool: return not cond.is_valid() or cond.call()
static func make(parent: Node3D, pos: Vector3, p: String, ic: String, h: float, r: float, use: Callable, c := Callable()) -> Point:
	var n := Point.new(); n.prompt = p; n.icon = ic; n.hold = h; n.radius = r; n.on_use = use; n.cond = c; n.position = pos; parent.add_child(n)
	return n
func ring(c: Color, size: float) -> MeshInstance3D:
	var m := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(size, size); q.material = Mats.card(Fx.dot_tex(1, true), c, true, false); m.mesh = q; m.position.y = 0.06; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m)
	return m
