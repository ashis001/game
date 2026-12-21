class_name G
## Shared references and small helpers. The level data was authored for a left-handed engine: v3() and yaw() convert it.
const GROUND := 1
const OBSTACLE := 2
const TRAIN := 4
static var main: Node
static var station: Station
static var train: Train
static var director: Director
static var mission: Mission
static var player: Player
static var cam: CamRig
static var hud: Hud
static var run: Node3D          ## everything that belongs to the current mission

static func v3(a, i := 0) -> Vector3: return Vector3(-a[i], a[i + 1], a[i + 2])
static func yaw(deg: float) -> float: return deg_to_rad(-deg)
static func col(a) -> Color: return Color(a[0], a[1], a[2]).linear_to_srgb()
static func points(a: Array) -> PackedVector3Array:
	var o := PackedVector3Array()
	for i in range(0, a.size(), 3): o.append(v3(a, i))
	return o
static func flat(v: Vector3) -> Vector3: return Vector3(v.x, 0, v.z)
static func flat_dist(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
static func playing() -> bool: return main != null and main.state == main.PLAYING
## Height of the walkable surface under a point (tracks, platform, ramps).
static func ground_y(w: World3D, p: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.75, p + Vector3.DOWN * 2.0, GROUND)
	var h := w.direct_space_state.intersect_ray(q)
	return h.position.y if h else 0.0
