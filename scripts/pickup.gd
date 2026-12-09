extends Node3D
## Loot that pops out of enemies and chests and flies to the player: coins, shadow shards, potions.

var game: Node
var kind := "coin"     # coin, shard, potion
var amount := 1
var vel := Vector3.ZERO
var age := 0.0
var _mesh: Node3D

func _ready() -> void:
	match kind:
		"coin":
			_mesh = load("res://assets/props/coin.glb").instantiate()
			_mesh.scale = Vector3.ONE * 0.9
		"shard":
			var mi := MeshInstance3D.new()
			var pm := PrismMesh.new()
			pm.size = Vector3(0.22, 0.45, 0.22)
			mi.mesh = pm
			mi.material_override = Fx.glow_material(Color(0.7, 0.35, 1.0), 4.0)
			_mesh = mi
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
	if vel == Vector3.ZERO:
		vel = Vector3(randf_range(-2.5, 2.5), randf_range(4.0, 6.0), randf_range(-2.5, 2.5))

func _physics_process(delta: float) -> void:
	age += delta
	_mesh.rotation.y += delta * 4.0
	var p: Node3D = game.player
	var to := p.global_position + Vector3(0, 0.8, 0) - global_position
	var d := to.length()
	if age > 0.6 and p.alive and d < 5.0:
		vel = vel.lerp(to.normalized() * 14.0, min(1.0, delta * 8.0))
		global_position += vel * delta
		if d < 0.7:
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
