extends MeshInstance3D
## Ribbon swept by a blade. While `active`, samples the blade's base and tip every frame
## (sub-dividing fast swings along an arc so the ribbon stays smooth), and fades each
## sample out by age and by how fast the tip was moving, so wind-ups stay invisible and
## only real cuts leave a streak. One ImmediateMesh, one draw call, nothing allocated per hit.

const LIFE := 0.2
const MAX_POINTS := 48
const FULL_SPEED := 7.0   # tip speed (m/s) at which the ribbon reaches full brightness

var hilt: Node3D           # node that carries the blade (follows the hand bone)
var a_local := Vector3.ZERO  # blade base, in hilt space
var b_local := Vector3.UP    # blade tip, in hilt space
var color := Color(1.0, 0.85, 0.55)
var active := false

var _pts: Array = []   # [time, base, tip, strength]
var _im := ImmediateMesh.new()
var _t := 0.0
var _last_a := Vector3.ZERO
var _last_b := Vector3.ZERO
var _has_last := false

static var _tex: GradientTexture2D

func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	mesh = _im
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	# alpha blend, not additive: an additive streak vanishes against bright daytime fog
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = _edge_texture()
	m.disable_receive_shadows = true
	material_override = m

## Bright, thin edge along the blade tip, fading toward the hilt.
static func _edge_texture() -> GradientTexture2D:
	if _tex:
		return _tex
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.45, 0.85, 0.96, 1.0])
	g.colors = PackedColorArray([Color(1, 1, 1, 0.0), Color(1, 1, 1, 0.22), Color(1, 1, 1, 0.75), Color(1, 1, 1, 1.0), Color(1, 1, 1, 0.0)])
	_tex = GradientTexture2D.new()
	_tex.gradient = g
	_tex.fill_from = Vector2(0, 0)
	_tex.fill_to = Vector2(0, 1)
	_tex.width = 4
	_tex.height = 64
	return _tex

## Point the trail at a blade: the longest axis of `mesh_node`'s mesh is the blade,
## its far end the tip; the first `base_frac` of it (the grip and guard) leaves no trail.
func bind(mesh_node: Node3D, c: Color, base_frac := 0.3) -> void:
	hilt = mesh_node
	color = c
	_pts.clear()
	_has_last = false
	if mesh_node == null:
		return
	var aabb := AABB()
	var mi := mesh_node as MeshInstance3D
	if mi == null:
		for n in mesh_node.find_children("*", "MeshInstance3D", true, false):
			mi = n
			break
	if mi == null or mi.mesh == null:
		return
	aabb = mi.mesh.get_aabb()
	var rel := mesh_node.global_transform.affine_inverse() * mi.global_transform
	var axis := 1
	if aabb.size.x > aabb.size[axis]: axis = 0
	if aabb.size.z > aabb.size[axis]: axis = 2
	var lo := aabb.position[axis]
	var hi := aabb.end[axis]
	var tip_v := hi if abs(hi) >= abs(lo) else lo
	var dir := Vector3.ZERO
	dir[axis] = 1.0
	var centre := aabb.get_center()
	centre[axis] = 0.0
	b_local = rel * (centre + dir * tip_v)
	a_local = rel * (centre + dir * tip_v * base_frac)

func _process(delta: float) -> void:
	_t += delta
	if active and is_instance_valid(hilt) and hilt.is_visible_in_tree():
		var x := hilt.global_transform
		var a := x * a_local
		var b := x * b_local
		if _has_last and delta > 0.0:
			var speed := (b - _last_b).length() / delta
			var s: float = clamp(speed / FULL_SPEED, 0.0, 1.0)
			# fast swings jump far between frames: fill the gap along the arc
			var len0 := (_last_b - _last_a).length()
			var steps: int = clamp(int((b - _last_b).length() / 0.12), 1, 6)
			for i in range(1, steps + 1):
				var f := float(i) / steps
				var ai := _last_a.lerp(a, f)
				var d0 := (_last_b - _last_a)
				var d1 := (b - a)
				var di := d0.slerp(d1, f) if d0.length() > 0.001 and d1.length() > 0.001 else d1
				di = di.normalized() * lerp(len0, d1.length(), f)
				_pts.append([_t - delta * (1.0 - f), ai, ai + di, s])
		_last_a = a
		_last_b = b
		_has_last = true
	else:
		_has_last = false
	while _pts.size() > 0 and (_t - _pts[0][0] > LIFE or _pts.size() > MAX_POINTS):
		_pts.pop_front()
	_im.clear_surfaces()
	if _pts.size() < 2:
		return
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for p in _pts:
		var k: float = clamp(1.0 - (_t - p[0]) / LIFE, 0.0, 1.0)
		# hot near-white core along the newest part, the weapon's colour as it fades
		var c := Color(color.lerp(Color.WHITE, 0.55 * k), k * k * p[3] * 0.9)
		_im.surface_set_color(c)
		_im.surface_set_uv(Vector2(k, 0.0))
		_im.surface_add_vertex(p[1])
		_im.surface_set_color(c)
		_im.surface_set_uv(Vector2(k, 1.0))
		_im.surface_add_vertex(p[2])
	_im.surface_end()
