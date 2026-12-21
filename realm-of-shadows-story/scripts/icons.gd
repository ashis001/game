class_name Icons
extends Control
## Picture icons for shop cards, stalls and missions. Vector icons are drawn here; weapon
## icons are real 3D renders of the weapon models (see `weapon()`), tinted by tier rarity.
## Usage: `Icons.make("heart", 64)` or `Icons.weapon("sword", tier, 72)`.

var kind := "coin"
var tint := Color(1, 0.86, 0.45)
var plate := true

static func make(k: String, size := 64.0, col := Color(0, 0, 0, 0)) -> Control:
	var c := Icons.new()
	c.kind = k
	c.custom_minimum_size = Vector2(size, size)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if col.a > 0.0:
		c.tint = col
	else:
		c.tint = default_tint(k)
	return c

static func default_tint(k: String) -> Color:
	match k:
		"heart", "vitality", "potion", "revive":
			return Color(1.0, 0.36, 0.38)
		"might":
			return Color(1.0, 0.62, 0.3)
		"endurance":
			return Color(0.5, 1.0, 0.5)
		"focus", "pw_lightning":
			return Color(0.6, 0.82, 1.0)
		"satchel":
			return Color(0.85, 0.65, 0.4)
		"gem", "gems":
			return Color(0.45, 0.9, 1.0)
		"pw_frost":
			return Color(0.6, 0.95, 1.0)
		"pw_heal":
			return Color(0.5, 1.0, 0.6)
		"pw_meteor":
			return Color(1.0, 0.5, 0.2)
		"pw_titan":
			return Color(1.0, 0.85, 0.4)
		"skin":
			return Color(0.8, 0.75, 1.0)
		"mission", "map":
			return Color(0.95, 0.85, 0.6)
	return Color(1, 0.86, 0.45)

func _draw() -> void:
	var s := size
	var c := s * 0.5
	var r: float = min(s.x, s.y) * 0.5
	if plate:
		draw_circle(c, r, Color(0.06, 0.05, 0.05, 0.9))
		draw_circle(c, r * 0.92, Color(tint.r * 0.22, tint.g * 0.22, tint.b * 0.22, 0.95))
		draw_arc(c, r * 0.96, 0, TAU, 40, Color(tint, 0.85), max(2.0, r * 0.06), true)
	var u := r * 0.55
	var col := tint
	var dark := Color(0, 0, 0, 0.45)
	match kind:
		"heart", "vitality":
			_heart(c, u, col)
		"revive":
			_heart(c, u * 0.9, col)
			draw_arc(c, u * 1.15, -2.4, 1.2, 20, Color(1, 1, 1, 0.9), u * 0.14, true)
		"might":
			for sgn in [-1.0, 1.0]:
				var d := Vector2(sgn, -1).normalized()
				draw_line(c - d * u * 0.95, c + d * u * 0.95, Color(0.92, 0.92, 0.95), u * 0.22, true)
				var g := c - d * u * 0.55
				draw_line(g + d.orthogonal() * u * 0.35, g - d.orthogonal() * u * 0.35, col, u * 0.2, true)
		"endurance":
			_bolt(c, u, col)
		"focus":
			_star(c, u, col)
		"satchel":
			draw_rect(Rect2(c + Vector2(-u * 0.8, -u * 0.3), Vector2(u * 1.6, u * 1.2)), col)
			draw_arc(c + Vector2(0, -u * 0.3), u * 0.5, PI, TAU, 16, col, u * 0.18, true)
			draw_rect(Rect2(c + Vector2(-u * 0.25, u * 0.0), Vector2(u * 0.5, u * 0.35)), dark)
		"coin", "fortune", "coins":
			for i in (3 if kind == "coins" else 1):
				var o := Vector2(0, (1 - i) * u * 0.35) if kind == "coins" else Vector2.ZERO
				draw_circle(c + o, u * 0.75, col)
				draw_circle(c + o, u * 0.55, col.darkened(0.25))
				draw_circle(c + o + Vector2(-u * 0.2, -u * 0.2), u * 0.14, Color(1, 1, 1, 0.6))
		"gem", "gems":
			var pts := PackedVector2Array([c + Vector2(0, -u), c + Vector2(u * 0.85, -u * 0.25), c + Vector2(0, u), c + Vector2(-u * 0.85, -u * 0.25)])
			draw_colored_polygon(pts, col)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -u), c + Vector2(u * 0.85, -u * 0.25), c + Vector2(0, -u * 0.1)]), Color(1, 1, 1, 0.35))
		"potion":
			draw_circle(c + Vector2(0, u * 0.25), u * 0.7, col)
			draw_rect(Rect2(c + Vector2(-u * 0.22, -u * 0.95), Vector2(u * 0.44, u * 0.6)), Color(0.85, 0.85, 0.9))
			draw_rect(Rect2(c + Vector2(-u * 0.3, -u * 1.05), Vector2(u * 0.6, u * 0.18)), Color(0.6, 0.4, 0.25))
			draw_circle(c + Vector2(-u * 0.25, u * 0.05), u * 0.16, Color(1, 1, 1, 0.55))
		"pw_lightning":
			_bolt(c, u, col)
		"pw_titan":
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -u * 1.05), c + Vector2(u * 0.22, -u * 0.75), c + Vector2(u * 0.22, u * 0.35), c + Vector2(-u * 0.22, u * 0.35), c + Vector2(-u * 0.22, -u * 0.75)]), col)
			draw_rect(Rect2(c + Vector2(-u * 0.6, u * 0.35), Vector2(u * 1.2, u * 0.18)), col.darkened(0.25))
			draw_rect(Rect2(c + Vector2(-u * 0.1, u * 0.53), Vector2(u * 0.2, u * 0.45)), col.darkened(0.45))
		"pw_frost":
			for i in 3:
				var d := Vector2.from_angle(i * PI / 3.0)
				draw_line(c - d * u, c + d * u, col, u * 0.16, true)
				for sgn in [-1.0, 1.0]:
					var tip: Vector2 = c + d * u * 0.65 * sgn
					draw_line(tip, tip + d.rotated(0.7) * u * 0.3 * sgn, col, u * 0.12, true)
					draw_line(tip, tip + d.rotated(-0.7) * u * 0.3 * sgn, col, u * 0.12, true)
		"pw_heal":
			draw_rect(Rect2(c + Vector2(-u * 0.28, -u * 0.85), Vector2(u * 0.56, u * 1.7)), col)
			draw_rect(Rect2(c + Vector2(-u * 0.85, -u * 0.28), Vector2(u * 1.7, u * 0.56)), col)
		"pw_meteor":
			draw_circle(c + Vector2(u * 0.25, u * 0.25), u * 0.5, col)
			for i in 3:
				var o := Vector2(-u * 0.15 * i, -u * 0.15 * (2 - i))
				draw_line(c + Vector2(u * 0.05, u * 0.05) + o, c + Vector2(-u * 0.8, -u * 0.8) + o, Color(col, 0.6), u * 0.14, true)
		"chest":
			draw_rect(Rect2(c + Vector2(-u, -u * 0.2), Vector2(u * 2, u * 1.0)), Color(0.55, 0.33, 0.15))
			draw_rect(Rect2(c + Vector2(-u, -u * 0.7), Vector2(u * 2, u * 0.5)), Color(0.65, 0.4, 0.18))
			draw_rect(Rect2(c + Vector2(-u * 0.15, -u * 0.35), Vector2(u * 0.3, u * 0.4)), col)
		"skin":
			draw_circle(c + Vector2(0, -u * 0.05), u * 0.75, Color(0.75, 0.75, 0.82))
			draw_rect(Rect2(c + Vector2(-u * 0.6, -u * 0.1), Vector2(u * 1.2, u * 0.18)), Color(0.15, 0.15, 0.2))
			draw_colored_polygon(PackedVector2Array([c + Vector2(-u * 0.15, -u * 0.8), c + Vector2(0, -u * 1.15), c + Vector2(u * 0.15, -u * 0.8)]), col)
		"mission":
			draw_rect(Rect2(c + Vector2(-u * 0.7, -u * 0.9), Vector2(u * 1.4, u * 1.8)), Color(0.9, 0.82, 0.62))
			for i in 3:
				draw_line(c + Vector2(-u * 0.45, -u * 0.45 + i * u * 0.45), c + Vector2(u * 0.45, -u * 0.45 + i * u * 0.45), Color(0.35, 0.25, 0.15), u * 0.1)
			draw_circle(c + Vector2(u * 0.55, u * 0.7), u * 0.3, Color(0.85, 0.2, 0.15))
		"map":
			draw_colored_polygon(PackedVector2Array([c + Vector2(-u, -u * 0.7), c + Vector2(-u * 0.3, -u * 0.9), c + Vector2(u * 0.3, -u * 0.7), c + Vector2(u, -u * 0.9), c + Vector2(u, u * 0.7), c + Vector2(u * 0.3, u * 0.9), c + Vector2(-u * 0.3, u * 0.7), c + Vector2(-u, u * 0.9)]), Color(0.88, 0.8, 0.6))
			draw_polyline(PackedVector2Array([c + Vector2(-u * 0.7, u * 0.5), c + Vector2(-u * 0.1, 0), c + Vector2(u * 0.2, u * 0.3), c + Vector2(u * 0.6, -u * 0.5)]), Color(0.7, 0.2, 0.15), u * 0.1, true)
		_:
			draw_circle(c, u * 0.6, col)

func _heart(c: Vector2, u: float, col: Color) -> void:
	draw_circle(c + Vector2(-u * 0.4, -u * 0.2), u * 0.48, col)
	draw_circle(c + Vector2(u * 0.4, -u * 0.2), u * 0.48, col)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-u * 0.86, -u * 0.05), c + Vector2(u * 0.86, -u * 0.05), c + Vector2(0, u * 0.9)]), col)
	draw_circle(c + Vector2(-u * 0.45, -u * 0.35), u * 0.13, Color(1, 1, 1, 0.5))

func _bolt(c: Vector2, u: float, col: Color) -> void:
	draw_colored_polygon(PackedVector2Array([c + Vector2(u * 0.2, -u), c + Vector2(-u * 0.5, u * 0.1), c + Vector2(-u * 0.02, u * 0.1), c + Vector2(-u * 0.2, u), c + Vector2(u * 0.5, -u * 0.1), c + Vector2(u * 0.02, -u * 0.1)]), col)

func _star(c: Vector2, u: float, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 10:
		var rr := u if i % 2 == 0 else u * 0.42
		pts.append(c + Vector2.from_angle(-PI * 0.5 + i * PI / 5.0) * rr)
	draw_colored_polygon(pts, col)

# ---------------- 3D weapon icons ----------------

## Mesh nodes inside the Knight model that make up each weapon family's look.
const WEAPON_PARTS := {
	"sword": ["1H_Sword"], "greatsword": ["2H_Sword"], "dual": ["1H_Sword", "1H_Sword_Offhand"], "staff": [],
}

## A small 3D render of the weapon (rendered once, then a static texture), tinted by tier.
static func weapon(id: String, tier: int, size := 72.0) -> Control:
	# item-card tile: dark plate washed with the tier's rarity colour, rarity border
	var col: Color = Balance.rarity(max(tier, 1))[1]
	var frame := PanelContainer.new()
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col.r * 0.18, col.g * 0.18, col.b * 0.18, 0.95)
	sb.border_color = Color(col, 0.9)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.shadow_color = Color(col, 0.25)
	sb.shadow_size = 6
	frame.add_theme_stylebox_override("panel", sb)
	frame.custom_minimum_size = Vector2(size, size)
	var holder := TextureRect.new()
	holder.custom_minimum_size = Vector2(size, size) - Vector2(4, 4)
	holder.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	holder.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(holder)
	var vp := SubViewport.new()
	vp.size = Vector2i(256, 256)
	vp.msaa_3d = Viewport.MSAA_4X
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	holder.add_child(vp)
	var root := Node3D.new()
	vp.add_child(root)
	var parts: Array[Node3D] = []
	if id == "staff":
		parts.append(load("res://assets/weapons/staff.gltf").instantiate())
	else:
		var knight: Node3D = load("res://assets/characters/Knight.glb").instantiate()
		for n in WEAPON_PARTS[id]:
			var m := knight.find_child(n, true, false) as Node3D
			if m:
				var copy := m.duplicate() as Node3D
				for ch in copy.get_children():
					if not (ch is MeshInstance3D):
						ch.queue_free()
				parts.append(copy)
		knight.queue_free()
	for i in parts.size():
		var p := parts[i]
		root.add_child(p)
		p.transform = Transform3D.IDENTITY
		p.rotation.y = PI * 0.5
		p.position.x = (i - (parts.size() - 1) * 0.5) * 0.3
		apply_tier_look(p, tier)
	# lay the weapon on a diagonal like an item card, then frame it
	root.rotation.z = deg_to_rad(-42.0)
	var aabb := AABB()
	var first := true
	for mi in root.find_children("*", "MeshInstance3D", true, false):
		var g := mi as MeshInstance3D
		var xf := g.transform
		var n: Node = g.get_parent()
		while n and n != root:
			if n is Node3D:
				xf = (n as Node3D).transform * xf
			n = n.get_parent()
		var bb: AABB = root.transform * xf * g.get_aabb()
		aabb = bb if first else aabb.merge(bb)
		first = false
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = max(max(aabb.size.x, aabb.size.y) * 1.05, 0.4) if not first else 1.4
	cam.position = aabb.get_center() + Vector3(0, 0, 3) if not first else Vector3(0, 0.5, 3)
	vp.add_child(cam)
	var key := DirectionalLight3D.new()
	key.rotation = Vector3(deg_to_rad(-35), deg_to_rad(30), 0)
	key.light_energy = 1.6
	vp.add_child(key)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.7, 0.7, 0.75)
	env.environment.ambient_light_energy = 0.8
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	vp.add_child(env)
	holder.texture = vp.get_texture()
	return frame

## Tier look shared by the shop icon and the weapon in the Warden's hand:
## tier 1 plain, higher tiers take the rarity colour, rare and above glow.
static func apply_tier_look(node: Node, tier: int) -> void:
	if tier <= 1:
		return
	var col: Color = Balance.rarity(tier)[1]
	for mi in node.find_children("*", "MeshInstance3D", true, false) + ([node] if node is MeshInstance3D else []):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		for i in m.mesh.get_surface_count():
			var base := m.mesh.surface_get_material(i)
			var mat: StandardMaterial3D = base.duplicate() if base is StandardMaterial3D else StandardMaterial3D.new()
			mat.albedo_color = mat.albedo_color.lerp(col, 0.45)
			if tier >= 5:
				mat.emission_enabled = true
				mat.emission = col
				mat.emission_energy_multiplier = 0.35 + 0.1 * (tier - 5)
			mat.metallic = 0.6
			mat.roughness = 0.35
			m.set_surface_override_material(i, mat)
