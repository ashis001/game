extends Node3D
## Loot that pops out of enemies and chests and flies to the player: coins, shadow shards, potions.

var game: Node
var kind := "coin"     # coin, shard, potion
var amount := 1
var vel := Vector3.ZERO
var age := 0.0
var hold := 0.6      # seconds before it starts flying to the hero
var big := false     # chest loot: drawn larger so the burst reads
var _mesh: Node3D
static var _glint: ShaderMaterial

func _ready() -> void:
	match kind:
		"coin":
			_mesh = load("res://assets/props/coin_premium.glb").instantiate()
			_mesh.scale = Vector3.ONE * 0.9
			if _glint == null:
				_glint = ShaderMaterial.new()
				_glint.shader = load("res://shaders/coin_glint.gdshader")
			for m in _mesh.find_children("*", "MeshInstance3D", true, false):
				(m as MeshInstance3D).material_overlay = _glint
			var tw := Fx.trail_particles(Color(1.0, 0.82, 0.35))
			tw.amount = 4
			tw.lifetime = 0.5
			tw.scale_amount_min = 0.06
			tw.scale_amount_max = 0.14
			add_child(tw)
			tw.position.y = 0.35
			tw.emitting = true
		"shard":
			# a cut amethyst: glossy, lit from inside, with a soft glow around it
			_mesh = load("res://assets/props/gem_premium.glb").instantiate()
			_mesh.scale = Vector3.ONE * 0.85
			var gm := StandardMaterial3D.new()
			gm.albedo_color = Color(0.62, 0.25, 1.0)
			gm.metallic = 0.35
			gm.roughness = 0.06
			gm.clearcoat_enabled = true
			gm.clearcoat = 1.0
			gm.emission_enabled = true
			gm.emission = Color(0.55, 0.2, 1.0)
			gm.emission_energy_multiplier = 1.2
			gm.rim_enabled = true
			gm.rim = 0.8
			for m in _mesh.find_children("*", "MeshInstance3D", true, false):
				(m as MeshInstance3D).material_override = gm
			var gl := OmniLight3D.new()
			gl.light_color = Color(0.65, 0.3, 1.0)
			gl.light_energy = 0.8
			gl.omni_range = 1.6
			add_child(gl)
			gl.position.y = 0.4
		"potion":
			var mi := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 0.16
			sm.height = 0.34
			mi.mesh = sm
			mi.material_override = Fx.glow_material(Color(1.0, 0.25, 0.3), 2.5)
			_mesh = mi
	add_child(_mesh)
	_mesh.position.y = 0.35
	if big:
		_mesh.scale *= 1.6
	if vel == Vector3.ZERO:
		vel = Vector3(randf_range(-2.5, 2.5), randf_range(4.0, 6.0), randf_range(-2.5, 2.5))

func _physics_process(delta: float) -> void:
	age += delta
	_mesh.rotation.y += delta * 4.0
	if vel == Vector3.ZERO:
		_mesh.position.y = 0.35 + sin(age * 3.0 + amount) * 0.08
	var p: Node3D = game.player
	var to := p.global_position + Vector3(0, 0.8, 0) - global_position
	var d := to.length()
	if age > hold and p.alive and d < (9.0 if big else 5.0):
		vel = vel.lerp(to.normalized() * 14.0, min(1.0, delta * 8.0))
		global_position += vel * delta
		if d < 0.7:
			var c := Color(1.0, 0.8, 0.3) if kind == "coin" else (Color(0.75, 0.45, 1.0) if kind == "shard" else Color(1.0, 0.35, 0.35))
			Fx.flash(global_position, c, 0.5, 0.1)
			Fx.sparks(global_position, c, 6, 2.5, 0.08)
			if kind == "coin" and randf() < 0.5:
				Fx.stars(global_position, 2, 3.0, 0.22)
			game.collect(kind, amount, global_position)
			queue_free()
		return
	vel.y -= 16.0 * delta
	global_position += vel * delta
	var g := Terrain.height(global_position.x, global_position.z)
	if global_position.y < g:
		global_position.y = g
		vel = Vector3(vel.x * 0.4, abs(vel.y) * 0.3, vel.z * 0.4)
		if abs(vel.y) < 0.5:
			vel = Vector3.ZERO
	if age > 40.0:
		queue_free()
