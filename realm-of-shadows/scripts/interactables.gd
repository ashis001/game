extends Node3D
## Chests, the rune stone, the waystone shrine and the arena gate. One script, `kind` selects behaviour.

var game: Node
var kind := "chest"          # chest, rune, waystone, stall
var stall := ""              # blacksmith, alchemist, shrine, board (kind == "stall")
const STALLS := {
	"blacksmith": {"title": "BLACKSMITH", "sub": "Weapons & forging", "cloth": Color(0.75, 0.22, 0.15), "tab": "Weapons", "prompt": "Visit the Blacksmith"},
	"alchemist": {"title": "ALCHEMIST", "sub": "Potions", "cloth": Color(0.25, 0.6, 0.3), "tab": "Items", "prompt": "Visit the Alchemist"},
	"shrine": {"title": "POWER SHRINE", "sub": "Powers & training", "cloth": Color(0.45, 0.3, 0.8), "tab": "Powers", "prompt": "Pray at the Power Shrine"},
	"board": {"title": "MISSIONS", "sub": "Daily quests", "cloth": Color(0.8, 0.62, 0.25), "tab": "", "prompt": "Read the Mission Board"},
}
var id := ""
var prompt := "Open"
var radius := 2.4
var used := false
var reward := {}             # {"weapon": "staff", "coins": 30, "potions": 1, "shards": 2}
var golden := false
var guarded_by: Array = []   # enemies that must be dead first
var _lid: Node3D
var _glow: OmniLight3D
var _sparkle: CPUParticles3D

func build() -> void:
	match kind:
		"stall":
			_build_stall()
		"chest":
			var file := "chest_premium_gold.glb" if golden else "chest_premium.glb"
			var n: Node3D = game.world.spawn_prop(file, Vector3.ZERO, 0.0, 1.0 if golden else 0.8)
			n.get_parent().remove_child(n)
			add_child(n)
			n.position = Vector3.ZERO
			n.rotation = Vector3.ZERO
			for c in n.find_children("*", "Node3D", true, false):
				if c.name.to_lower().contains("lid"):
					_lid = c
					break
			_add_hoard(n)
			_glow = OmniLight3D.new()
			_glow.light_color = Color(1.0, 0.8, 0.35) if golden else Color(0.9, 0.75, 0.5)
			_glow.light_energy = 1.2 if golden else 0.6
			_glow.omni_range = 3.5
			_glow.position.y = 1.0
			add_child(_glow)
			_sparkle = Fx.trail_particles(Color(1.0, 0.85, 0.4))
			_sparkle.amount = 10
			_sparkle.lifetime = 1.2
			_sparkle.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			_sparkle.emission_box_extents = Vector3(0.5, 0.3, 0.4)
			_sparkle.gravity = Vector3(0, 0.6, 0)
			_sparkle.position.y = 0.7
			add_child(_sparkle)
			_sparkle.emitting = true
			prompt = "Open Chest"
			var b := StaticBody3D.new()
			var cs := CollisionShape3D.new()
			var box := BoxShape3D.new()
			box.size = Vector3(1.2, 0.9, 0.8)
			cs.shape = box
			cs.position.y = 0.45
			b.add_child(cs)
			add_child(b)
			if used:
				_set_open(true)
		"rune":
			var pillar: Node3D = game.world.spawn_prop("pillar_decorated.glb", Vector3.ZERO, 0.0, 2.6, Vector3(0.9, 2.6, 0.9))
			pillar.get_parent().remove_child(pillar)
			add_child(pillar)
			pillar.position = Vector3.ZERO
			var rune := MeshInstance3D.new()
			var tm := TorusMesh.new()
			tm.inner_radius = 0.28
			tm.outer_radius = 0.36
			rune.mesh = tm
			rune.material_override = Fx.glow_material(Color(0.4, 0.9, 1.0), 4.0)
			rune.position = Vector3(0, 2.0, 0.55)
			rune.rotation.x = PI * 0.5
			rune.name = "Rune"
			add_child(rune)
			_glow = OmniLight3D.new()
			_glow.light_color = Color(0.4, 0.85, 1.0)
			_glow.light_energy = 1.4
			_glow.omni_range = 5.0
			_glow.position = Vector3(0, 2.0, 0.8)
			add_child(_glow)
			prompt = "Touch Ancient Rune"
			if used:
				rune.material_override = Fx.glow_material(Color(0.3, 1.0, 0.5), 2.0)
		"waystone":
			var stone := MeshInstance3D.new()
			var pm := PrismMesh.new()
			pm.size = Vector3(0.9, 2.4, 0.7)
			stone.mesh = pm
			var sm := StandardMaterial3D.new()
			sm.albedo_color = Color(0.42, 0.44, 0.48)
			sm.roughness = 0.9
			stone.material_override = sm
			stone.position.y = 1.1
			add_child(stone)
			var crystal := MeshInstance3D.new()
			var cm := SphereMesh.new()
			cm.radius = 0.22
			cm.height = 0.5
			cm.radial_segments = 6
			cm.rings = 3
			crystal.mesh = cm
			crystal.material_override = Fx.glow_material(Color(0.5, 0.9, 1.0), 5.0)
			crystal.position.y = 2.75
			crystal.name = "Crystal"
			add_child(crystal)
			_glow = OmniLight3D.new()
			_glow.light_color = Color(0.5, 0.85, 1.0)
			_glow.light_energy = 1.5
			_glow.omni_range = 6.0
			_glow.position.y = 2.6
			add_child(_glow)
			var ring := Fx.trail_particles(Color(0.5, 0.9, 1.0))
			ring.amount = 16
			ring.lifetime = 1.6
			ring.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
			ring.emission_ring_axis = Vector3.UP
			ring.emission_ring_radius = 1.3
			ring.emission_ring_inner_radius = 1.1
			ring.emission_ring_height = 0.1
			ring.gravity = Vector3(0, 0.8, 0)
			ring.position.y = 0.2
			add_child(ring)
			ring.emitting = true
			prompt = "Rest at Waystone"
			var b := StaticBody3D.new()
			var cs := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = 0.5
			cyl.height = 2.4
			cs.shape = cyl
			cs.position.y = 1.2
			b.add_child(cs)
			add_child(b)

## A market stall: wooden posts, a coloured cloth roof, a sign and a floating, spinning
## 3D sign-object (sword / potion / crystal / scroll) so players spot each shop at a glance.
func _build_stall() -> void:
	var cfg: Dictionary = STALLS[stall]
	radius = 3.2
	prompt = cfg["prompt"]
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.36, 0.24, 0.14)
	wood.roughness = 0.9
	for px in [-1.3, 1.3]:
		for pz in [-0.8, 0.8]:
			var post := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.14, 2.4, 0.14)
			post.mesh = bm
			post.material_override = wood
			post.position = Vector3(px, 1.2, pz)
			add_child(post)
	var counter := MeshInstance3D.new()
	var cbm := BoxMesh.new()
	cbm.size = Vector3(2.5, 0.9, 0.7)
	counter.mesh = cbm
	counter.material_override = wood
	counter.position = Vector3(0, 0.45, 0.55)
	add_child(counter)
	var roof := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(3.2, 0.8, 2.2)
	roof.mesh = pm
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = cfg["cloth"]
	cloth.roughness = 0.85
	roof.material_override = cloth
	roof.position.y = 2.8
	add_child(roof)
	_build_stall_house()
	var b := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(2.7, 2.0, 1.8)
	cs.shape = box
	cs.position.y = 1.0
	b.add_child(cs)
	add_child(b)
	# sign
	var sign := Label3D.new()
	sign.text = cfg["title"]
	sign.font_size = 72
	sign.pixel_size = 0.006
	sign.outline_size = 14
	sign.modulate = Color(1, 0.9, 0.6)
	sign.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sign.position = Vector3(0, 3.65, 0)
	sign.no_depth_test = false
	add_child(sign)
	var sub := Label3D.new()
	sub.text = cfg["sub"]
	sub.font_size = 44
	sub.pixel_size = 0.006
	sub.outline_size = 10
	sub.modulate = Color(0.9, 0.88, 0.82)
	sub.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	sub.position = Vector3(0, 3.3, 0)
	add_child(sub)
	# floating sign-object
	var icon := Node3D.new()
	icon.name = "Icon"
	icon.position = Vector3(0, 1.75, 0.55)
	add_child(icon)
	var glow_col: Color = cfg["cloth"].lightened(0.35)
	match stall:
		"blacksmith":
			var sw: Node3D = load("res://assets/weapons/sword_1handed.gltf").instantiate()
			sw.rotation.z = PI
			sw.scale = Vector3.ONE * 1.3
			sw.position.y = 0.45
			icon.add_child(sw)
			var anvil := MeshInstance3D.new()
			var am := BoxMesh.new()
			am.size = Vector3(0.6, 0.3, 0.3)
			anvil.mesh = am
			var iron := StandardMaterial3D.new()
			iron.albedo_color = Color(0.22, 0.22, 0.25)
			iron.metallic = 0.8
			iron.roughness = 0.4
			anvil.material_override = iron
			anvil.position = Vector3(0.7, 1.05, 0.55)
			add_child(anvil)
			glow_col = Color(1.0, 0.55, 0.2)
		"alchemist":
			var bottle := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.24
			sm.height = 0.48
			bottle.mesh = sm
			bottle.material_override = Fx.glow_material(Color(1.0, 0.25, 0.3), 2.5)
			icon.add_child(bottle)
			var neck := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.07
			cm.bottom_radius = 0.09
			cm.height = 0.22
			neck.mesh = cm
			var glass := StandardMaterial3D.new()
			glass.albedo_color = Color(0.85, 0.9, 0.95)
			neck.material_override = glass
			neck.position.y = 0.3
			icon.add_child(neck)
			glow_col = Color(1.0, 0.35, 0.35)
			var barrel: Node3D = game.world.spawn_prop("barrel_large.glb", Vector3.ZERO, 0.0, 1.0)
			barrel.get_parent().remove_child(barrel)
			add_child(barrel)
			barrel.position = Vector3(1.8, 0, 0.2)
		"shrine":
			var crystal := MeshInstance3D.new()
			var cm := SphereMesh.new()
			cm.radius = 0.25
			cm.height = 0.7
			cm.radial_segments = 6
			cm.rings = 2
			crystal.mesh = cm
			crystal.material_override = Fx.glow_material(Color(0.7, 0.5, 1.0), 4.0)
			icon.add_child(crystal)
			glow_col = Color(0.7, 0.5, 1.0)
		"board":
			var paper := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.75, 0.55, 0.04)
			paper.mesh = bm
			var pmat := StandardMaterial3D.new()
			pmat.albedo_color = Color(0.92, 0.84, 0.64)
			paper.material_override = pmat
			icon.add_child(paper)
			var seal := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.07
			sm.height = 0.04
			seal.mesh = sm
			seal.material_override = Fx.glow_material(Color(0.9, 0.2, 0.15), 1.5)
			seal.position = Vector3(0.25, -0.18, 0.03)
			paper.add_child(seal)
	_glow = OmniLight3D.new()
	_glow.light_color = glow_col
	_glow.light_energy = 1.3
	_glow.omni_range = 4.5
	_glow.position = Vector3(0, 2.0, 1.0)
	add_child(_glow)
	# cheap: only the roof casts a shadow, and the whole stall is culled away from camp
	for g in find_children("*", "GeometryInstance3D", true, false):
		var gi := g as GeometryInstance3D
		if gi != roof:
			gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gi.visibility_range_end = 38.0 if gi is Label3D else 55.0

## The shop's house (KayKit Medieval Hexagon Pack) stands behind the stall, with a few
## props around it so each shop reads at a glance from across the camp.
const STALL_HOUSES := {
	"blacksmith": "building_blacksmith_red",
	"alchemist": "building_tavern_red",
	"shrine": "building_church_blue",
	"board": "building_barracks_blue",
}
func _build_stall_house() -> void:
	var w: Node = game.world
	var house: Node3D = w.spawn_kk(STALL_HOUSES[stall], self, Vector3(0, -0.05, -4.6), PI)
	house.name = "House"
	match stall:
		"blacksmith":
			w.spawn_kk("weaponrack", self, Vector3(-2.3, 0, 0.6), 0.4, false)
			_breakable(w.spawn_kk("barrel", self, Vector3(2.2, 0, -0.6), 0.0, false))
			_breakable(w.spawn_kk("crate_A_big", self, Vector3(-2.4, 0, -1.4), 0.3, false))
		"alchemist":
			_breakable(w.spawn_kk("crate_open", self, Vector3(-2.2, 0, 0.4), 0.2, false))
			_breakable(w.spawn_kk("sack", self, Vector3(-2.5, 0, -0.8), 0.9, false))
			_breakable(w.spawn_kk("bucket_water", self, Vector3(2.4, 0, 1.0), 0.0, false))
		"shrine":
			w.spawn_kk("flag_blue", self, Vector3(-2.3, 0, 0.2), 0.0, false)
			w.spawn_kk("flag_blue", self, Vector3(2.3, 0, 0.2), 0.0, false)
		"board":
			_breakable(w.spawn_kk("target", self, Vector3(-2.6, 0, 0.4), 0.5, false))
			_breakable(w.spawn_kk("bucket_arrows", self, Vector3(2.3, 0, 0.6), 0.0, false))
			w.spawn_kk("tent", self, Vector3(3.6, 0, -1.6), -0.6, true, 0.8)

## Camp clutter the hero can smash with the sword (registered once it is in the world).
func _breakable(n: Node3D) -> void:
	var reg := func() -> void:
		if is_instance_valid(n) and game.world.destruct:
			game.world.destruct.register_node("wood", n, 0.55)
	reg.call_deferred()

func available() -> bool:
	if kind == "chest" and used:
		return false
	if kind == "rune" and used:
		return false
	return true

func locked_reason() -> String:
	for e in guarded_by:
		if is_instance_valid(e) and e.alive:
			return "Defeat the guardians first"
	return ""

func _process(delta: float) -> void:
	if kind == "waystone":
		var c := get_node_or_null("Crystal")
		if c:
			c.rotation.y += delta * 1.5
			c.position.y = 2.75 + sin(Time.get_ticks_msec() * 0.002) * 0.08
	elif kind == "stall":
		var ic := get_node_or_null("Icon")
		if ic:
			ic.rotation.y += delta * 1.2
			ic.position.y = 1.75 + sin(Time.get_ticks_msec() * 0.0025) * 0.08
	elif kind == "rune" and not used:
		var r := get_node_or_null("Rune")
		if r:
			r.rotation.z += delta * 0.8

func interact(player: Node) -> void:
	var lock := locked_reason()
	if lock != "":
		game.show_toast(lock)
		return
	match kind:
		"chest":
			if used:
				return
			used = true
			game.on_chest_opened(self)
			_set_open(false)
			Sfx.play("chest")
			Fx.sparks(global_position + Vector3(0, 1.0, 0), Color(1.0, 0.85, 0.35), 40, 5.0, 0.25)
			Fx.flash(global_position + Vector3(0, 1.0, 0), Color(1.0, 0.8, 0.35), 3.0, 0.35)
			Fx.stars(global_position + Vector3(0, 1.2, 0), 8, 5.0, 0.3)
			if _sparkle:
				_sparkle.emitting = false
		"rune":
			used = true
			game.on_rune_activated(self)
			var r: MeshInstance3D = get_node_or_null("Rune")
			if r:
				r.material_override = Fx.glow_material(Color(0.3, 1.0, 0.5), 3.0)
			Fx.shockwave(global_position, 5.0, Color(0.4, 1.0, 0.6))
			Sfx.play("level")
		"waystone":
			game.on_waystone(self, player)
		"stall":
			game.on_stall(stall)

## A heap of gold coins (and a few jewels in the royal chest) filling the box, seen once the lid lifts.
func _add_hoard(model: Node3D) -> void:
	var hoard := Node3D.new()
	hoard.name = "Hoard"
	model.add_child(hoard)
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(1.0, 0.74, 0.25)
	gold.metallic = 1.0
	gold.roughness = 0.3
	gold.emission_enabled = true
	gold.emission = Color(1.0, 0.66, 0.2)
	gold.emission_energy_multiplier = 0.35
	var mound := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.62
	sm.height = 0.5
	sm.is_hemisphere = true
	mound.mesh = sm
	mound.scale = Vector3(1.15, 0.55, 0.82)
	mound.position.y = 0.52
	mound.material_override = gold
	hoard.add_child(mound)
	var coin: PackedScene = load("res://assets/props/coin_premium.glb")
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id)
	for i in 22:
		var c: Node3D = coin.instantiate()
		var u := rng.randf_range(-1.0, 1.0)
		var v := rng.randf_range(-1.0, 1.0)
		var top := 1.0 - (u * u * 0.55 + v * v * 0.55)
		c.position = Vector3(u * 0.62, 0.55 + top * 0.2, v * 0.44)
		c.rotation = Vector3(rng.randf_range(-0.6, 0.6), rng.randf() * TAU, rng.randf_range(-0.6, 0.6))
		c.scale = Vector3.ONE * 0.85
		hoard.add_child(c)
	if golden:
		var gem: PackedScene = load("res://assets/props/gem_premium.glb")
		for col in [Color(0.9, 0.1, 0.2), Color(0.1, 0.8, 0.35), Color(0.55, 0.2, 1.0)]:
			var g: Node3D = gem.instantiate()
			var gm := StandardMaterial3D.new()
			gm.albedo_color = col
			gm.metallic = 0.3
			gm.roughness = 0.05
			gm.emission_enabled = true
			gm.emission = col
			gm.emission_energy_multiplier = 1.0
			for m in g.find_children("*", "MeshInstance3D", true, false):
				(m as MeshInstance3D).material_override = gm
			g.position = Vector3(rng.randf_range(-0.4, 0.4), 0.78, rng.randf_range(-0.25, 0.25))
			g.rotation = Vector3(rng.randf_range(-0.5, 0.5), rng.randf() * TAU, 0.3)
			g.scale = Vector3.ONE * 0.6
			hoard.add_child(g)

func _set_open(instant: bool) -> void:
	if not _lid:
		return
	if instant:
		_lid.rotation.x = -1.9
	else:
		var tw := create_tween()
		tw.tween_property(_lid, "rotation:x", -1.9, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _glow:
		var tw2 := create_tween()
		tw2.tween_property(_glow, "light_energy", 0.0, 1.5).set_delay(0.6)
