class_name Arrow extends Node3D
## One arrow in the air: a thin line of light behind it, it bends a little towards its mark, stays stuck in what it hits.
const SPEED := 34.0
var raid; var to: Node3D; var dir := Vector3.ZERO; var dmg := 0.0; var step := 0; var first := false; var life := 0.0; var line: MeshInstance3D; var from := Vector3.ZERO; var tone := Color.WHITE; var stuck := false
static func make(r, p: Vector3, way: Vector3, glow: float) -> Arrow:
	var a := Arrow.new(); a.raid = r; a.dir = way; a.from = p; a.tone = Bag.WEAPON[Bag.weapon].glow; r.add_child(a); var g: Node3D = load("res://assets/loot/arrow.glb").instantiate(); g.position.z = -0.72; a.add_child(g); a.global_position = p; a.face()
	a.line = MeshInstance3D.new(); var m := CylinderMesh.new(); m.top_radius = 0.018; m.bottom_radius = 0.0; m.height = 1.0; m.radial_segments = 6; m.rings = 1; m.cap_top = false; m.cap_bottom = false; var s := StandardMaterial3D.new(); s.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; s.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; s.albedo_color = Color(a.tone, 0.55 * glow); m.material = s; a.line.mesh = m; a.line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; a.line.rotation.x = PI / 2; a.add_child(a.line); a.tail(0.01); return a
static func fly(r, p: Vector3, mark: Node3D, way: Vector3, hit: float, n: int, one: bool) -> void: var a := make(r, p, way, 1.5 if n == 2 else 0.9); a.to = mark; a.dmg = hit; a.step = n; a.first = one
func face() -> void: global_basis = Basis.looking_at(-dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT)
func tail(l: float) -> void: line.scale.y = maxf(l, 0.01); line.position.z = -0.6 - l * 0.5
func _physics_process(dt: float) -> void:
	life += dt
	if stuck: return
	if life > 1.4: queue_free(); return
	var alive: bool = to != null and is_instance_valid(to) and not to.is_queued_for_deletion() and not (to is Foe and to.state in ["gone", "film"]); var go := SPEED * dt
	if alive:
		var v: Vector3 = raid.middle(to) - global_position; dir = dir.slerp(v.normalized(), clampf(dt * 16.0, 0.0, 1.0)) if dir.dot(v.normalized()) > -0.9 else v.normalized(); var thick: float = 0.15 + (to.girth * 0.7 if to is Foe else 0.2)
		if v.length() < go + thick:
			if to is Foe:
				global_position = raid.middle(to) - dir * thick * 0.8; raid.struck(to, dmg, step, first)
				if is_instance_valid(to) and to.state not in ["gone", "film"]: stick(to)
				else: queue_free()
			else: to.smash(); queue_free()
			return
	else: dir = (dir + Vector3.DOWN * dt * 0.35).normalized()
	var hit := get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(global_position, global_position + dir * (go + 0.1), 17))
	for l in get_tree().get_nodes_in_group("loot_pot"): if not l.is_queued_for_deletion() and l.global_position.distance_to(global_position) < 0.75: l.smash(); queue_free(); return
	if hit: global_position = hit.position + dir * 0.10; face(); raid.sound("thud", 6.0) if first else null; raid.burst(hit.position, 5, 0.3, 0.2, 1.6, Color(0.55, 0.46, 0.34, 0.6)); stick(null); return
	global_position += dir * go; face(); tail(minf(global_position.distance_to(from) * 0.6, 2.6 if step == 2 else 1.7))
func stick(in_: Node3D) -> void:
	stuck = true; line.visible = false; if in_: reparent(in_.model if in_ is Foe else in_)
	var w := create_tween(); w.tween_interval(1.6 if in_ else 3.0); w.tween_property(self, "scale", Vector3.ONE * 0.01, 0.25); w.tween_callback(queue_free)
