class_name Arc extends MeshInstance3D
## The track a weapon, a claw or a horn cuts through the air: a thin bright blade of light, only while the blow is fast. One for each demon.
var sk: Skeleton3D; var bones := []; var out := []; var past := []; var on := false; var tone := Color(1.0, 0.86, 0.66); var im := ImmediateMesh.new(); var wide := 0.45
# bones: [[bone, far end, near end], ...] in the bone's own space
static func make(s: Skeleton3D, list: Array, c: Color) -> Arc:
	var a := Arc.new(); a.sk = s; a.tone = c; a.top_level = true; a.mesh = a.im; a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; a.extra_cull_margin = 8.0
	for l in list: a.bones.append([s.find_bone(l[0]), l[1], l[2]]); a.past.append([])
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.vertex_color_use_as_albedo = true; a.material_override = m; s.add_child(a); return a
func tip(i := 0) -> Vector3: return sk.global_transform * sk.get_bone_global_pose(bones[i][0]) * (bones[i][1] as Vector3)
func _physics_process(_dt: float) -> void:
	im.clear_surfaces(); global_transform = Transform3D.IDENTITY
	for i in bones.size():
		var p: Array = past[i]
		if on: var g := sk.global_transform * sk.get_bone_global_pose(bones[i][0]); p.push_front([g * (bones[i][1] as Vector3), g * (bones[i][2] as Vector3)])
		elif p.size() > 0: p.pop_back(); if p.size() > 0: p.pop_back()
		while p.size() > 9: p.pop_back()
		if p.size() < 3: continue
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := p.size() - 1
		for j in n:
			for q in 5: # smooth curve between the measured places
				var u := q / 5.0; var a: Vector3 = p[j][0].cubic_interpolate(p[j + 1][0], p[maxi(j - 1, 0)][0], p[mini(j + 2, n)][0], u); var b: Vector3 = p[j][1].cubic_interpolate(p[j + 1][1], p[maxi(j - 1, 0)][1], p[mini(j + 2, n)][1], u); var k := pow(1.0 - (j + u) / n, 1.5)
				im.surface_set_color(Color(tone * (0.75 * k), 1.0)); im.surface_add_vertex(a); im.surface_set_color(Color(0, 0, 0, 1)); im.surface_add_vertex(a.lerp(b, k))
		im.surface_end()
