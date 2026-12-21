class_name LootDrop
extends Node3D

signal picked_up(text: String, pos: Vector3)

var resource_type := "scrap"
var amount := 8
var _player: Node3D
var _mesh: MeshInstance3D
var _t := 0.0
var _collected := false


func setup(p_pos: Vector3, p_type: String, p_amt: int, p_player: Node3D) -> void:
	position = p_pos + Vector3(0, 0.35, 0)
	resource_type = p_type
	amount = p_amt
	_player = p_player

	_mesh = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.36, 0.28, 0.36)
	_mesh.mesh = bm
	var col := Color(0.95, 0.72, 0.22)
	match resource_type:
		"ammo": col = Color(0.95, 0.80, 0.25)
		"medicine": col = Color(0.28, 0.90, 0.40)
		"fuel": col = Color(0.95, 0.32, 0.20)
		"scrap": col = Color(0.45, 0.78, 0.95)
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 2.2
	_mesh.material_override = m
	add_child(_mesh)

	# Pop bounce tween
	var tw := create_tween()
	tw.tween_property(self, "position:y", 0.95, 0.18).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position:y", 0.32, 0.22).set_ease(Tween.EASE_IN)


func _process(delta: float) -> void:
	if _collected:
		return
	_t += delta
	if is_instance_valid(_mesh):
		_mesh.rotation.y += delta * 2.8
		_mesh.position.y = sin(_t * 4.5) * 0.08
	if not is_instance_valid(_player) or _player.is_dead:
		return
	var d := global_position.distance_to(_player.global_position + Vector3(0, 0.7, 0))
	if d < 3.6:
		global_position = global_position.lerp(_player.global_position + Vector3(0, 0.7, 0), 1.0 - exp(-12.0 * delta))
	if d < 0.95:
		_collected = true
		InventoryManager.add_resource(resource_type, amount)
		AudioManager.play_loot()
		picked_up.emit("+%d %s" % [amount, resource_type.to_upper()], global_position)
		queue_free()
