extends Node3D
## Magic bolt used by the player's staff and skeleton mages.

var velocity := Vector3.ZERO
var damage := 10.0
var from_player := true
var homing: Node3D
var life := 2.5
var game: Node
var color := Color(0.4, 0.8, 1.0)
var radius := 0.8
var big := false

func setup(c: Color, size: float) -> void:
	color = c
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = size
	s.height = size * 2.0
	s.radial_segments = 12
	s.rings = 6
	mi.mesh = s
	mi.material_override = Fx.glow_material(c, 4.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var t := Fx.trail_particles(c)
	add_child(t)
	t.emitting = true

func _physics_process(delta: float) -> void:
	life -= delta
	if life <= 0.0:
		queue_free()
		return
	if is_instance_valid(homing) and homing.get("alive") != false:
		var want: Vector3 = (homing.global_position + Vector3(0, 1.0, 0) - global_position).normalized() * velocity.length()
		velocity = velocity.lerp(want, min(1.0, delta * 3.0))
	global_position += velocity * delta
	if global_position.y < Terrain.height(global_position.x, global_position.z):
		_explode()
		return
	if from_player:
		for e in game.enemies:
			if e.alive and e.global_position.distance_to(global_position - Vector3(0, 0.9 * e.scale_factor, 0)) < radius + e.body_radius:
				e.take_damage(damage, global_position - velocity.normalized(), big, damage)
				game.player.on_hit_landed(e, damage)
				_explode()
				return
	else:
		var p: Node3D = game.player
		if p.alive and p.global_position.distance_to(global_position - Vector3(0, 0.9, 0)) < radius:
			p.take_damage(damage, global_position - velocity, null)
			_explode()

func _explode() -> void:
	Fx.sparks(global_position, color, 20, 4.0, 0.25)
	queue_free()
