class_name HoleActor
extends Node3D

const EdiblePropScript = preload("res://scripts/edible_prop.gd")
const VisualFX = preload("res://scripts/visual_fx.gd")

signal tier_up(hole: Node3D, new_tier: int)
signal swallowed_prop(hole: Node3D, prop: Node3D)
signal eliminated(victim: Node3D, killer: Node3D)

@export var display_name := "YOU"
@export var is_player := false
@export var ring_color := Color(0.18, 0.88, 1.0)
@export var base_speed := 9.5

var radius := 1.0
var mass := 0.0
var tier := 1
var score := 0
var props_eaten := 0
var boost_timer := 0.0
var fever_timer := 0.0
var dash_timer := 0.0
var dash_cooldown := 0.0
var spawn_shield := 0.0
var is_respawning := false

var velocity := Vector3.ZERO
var _visual_root: Node3D
var _ring_mesh: MeshInstance3D
var _ring_mat: StandardMaterial3D
var _aura_mesh: MeshInstance3D
var _magnet_ring: MeshInstance3D
var _crown_mesh: MeshInstance3D
var _label: Label3D
var _particles: GPUParticles3D
var _p_draw_mat: StandardMaterial3D
var _shockwave: MeshInstance3D
var _shockwave_mat: StandardMaterial3D
var _anim: AnimationPlayer
var _scale_tween: Tween
var _gulp_tween: Tween

const TIER_THRESHOLDS := [0.0, 0.55, 1.45, 2.9, 5.0, 7.8]
const TIER_UNLOCK_NAMES := ["", "DONUTS & BENCHES!", "CARS!", "TREES!", "HOUSES!", "MEGA TOWERS!"]


func _ready() -> void:
	_build_visuals()
	_build_animations()
	_apply_scale(false)


func set_skin_color(col: Color) -> void:
	ring_color = col
	if is_instance_valid(_ring_mat):
		_ring_mat.albedo_color = col
		_ring_mat.emission = col


func reset_stats() -> void:
	radius = 1.0
	mass = 0.0
	tier = 1
	score = 0
	props_eaten = 0
	boost_timer = 0.0
	fever_timer = 0.0
	dash_timer = 0.0
	dash_cooldown = 0.0
	spawn_shield = 0.0
	velocity = Vector3.ZERO
	is_respawning = false
	visible = true
	_apply_scale(false)
	_update_label()


func add_growth(p_mass: float, p_points: int, is_boost_orb: bool, combo_mult: float = 1.0) -> int:
	var boost_mult := 2.0 if (boost_timer > 0.0 or fever_timer > 0.0) else 1.0
	var gained := int(round(float(p_points) * boost_mult * combo_mult))
	score += gained
	props_eaten += 1
	mass += p_mass

	if is_boost_orb:
		boost_timer = 6.0

	var target_radius := 1.0 + mass * 0.34
	radius = minf(target_radius, 4.6)

	var new_tier := 1
	for i in TIER_THRESHOLDS.size():
		if mass >= TIER_THRESHOLDS[i]:
			new_tier = i + 1

	if new_tier > tier:
		tier = new_tier
		_apply_scale(true)
		_emit_burst(22, ring_color)
		_play_shockwave(ring_color)
		tier_up.emit(self, tier)
	else:
		_apply_scale(false)

	_update_label()
	return gained


func get_tier_progress() -> float:
	if tier >= TIER_THRESHOLDS.size():
		return 1.0
	var cur_min: float = TIER_THRESHOLDS[tier - 1]
	var next_min: float = TIER_THRESHOLDS[tier]
	return clampf((mass - cur_min) / maxf(next_min - cur_min, 0.01), 0.0, 1.0)


func play_swallow_gulp(debris_color: Color, is_big: bool) -> void:
	_emit_burst(14 if is_big else 6, debris_color)
	if not is_instance_valid(_ring_mesh):
		return
	if _gulp_tween and _gulp_tween.is_valid():
		_gulp_tween.kill()
	_gulp_tween = create_tween()
	_gulp_tween.tween_property(_ring_mesh, "scale", Vector3(1.14, 1.0, 1.14), 0.06) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_gulp_tween.tween_property(_ring_mesh, "scale", Vector3.ONE, 0.12) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func trigger_dash() -> bool:
	if dash_cooldown > 0.0 or is_respawning:
		return false
	dash_timer = 0.28
	dash_cooldown = 2.0
	_emit_burst(12, ring_color)
	return true


func get_effective_speed() -> float:
	# Gentle inverse size scaling so smaller holes stay nimble
	var size_factor := clampf(1.06 - 0.055 * (radius - 1.0), 0.78, 1.06)
	var mult := 1.0
	if boost_timer > 0.0 or fever_timer > 0.0:
		mult *= 1.24
	if dash_timer > 0.0:
		mult *= 1.85
	return base_speed * size_factor * mult


func activate_fever() -> void:
	fever_timer = 5.0
	_emit_burst(24, Color(1.0, 0.85, 0.2))
	_play_shockwave(Color(1.0, 0.85, 0.2))


func get_magnet_radius() -> float:
	var mult := 2.45 if (boost_timer > 0.0 or fever_timer > 0.0) else 1.55
	return radius * mult


func set_is_leader(is_lead: bool) -> void:
	if is_instance_valid(_crown_mesh):
		_crown_mesh.visible = is_lead and not is_respawning


func set_relation_to_player(relation: int) -> void:
	if is_player or not is_instance_valid(_ring_mat):
		return
	# -1 = predator (red danger), 1 = prey (green eat!), 0 = neutral
	if relation == -1:
		_ring_mat.albedo_color = Color(1.0, 0.22, 0.25)
		_ring_mat.emission = Color(1.0, 0.22, 0.25)
		_label.modulate = Color(1.0, 0.35, 0.35)
		_label.text = "DANGER! %s Lv.%d" % [display_name, tier]
	elif relation == 1:
		_ring_mat.albedo_color = Color(0.28, 0.96, 0.45)
		_ring_mat.emission = Color(0.28, 0.96, 0.45)
		_label.modulate = Color(0.45, 1.0, 0.55)
		_label.text = "EAT! %s Lv.%d" % [display_name, tier]
	else:
		_ring_mat.albedo_color = ring_color
		_ring_mat.emission = ring_color
		_label.modulate = ring_color.lightened(0.35)
		_label.text = "%s  Lv.%d" % [display_name, tier]


func swallow_rival(victim: Node3D) -> void:
	score += 350 + victim.score / 4
	mass += maxf(0.45, victim.mass * 0.35)
	radius = minf(1.0 + mass * 0.34, 4.6)

	var new_tier := 1
	for i in TIER_THRESHOLDS.size():
		if mass >= TIER_THRESHOLDS[i]:
			new_tier = i + 1
	if new_tier > tier:
		tier = new_tier
		tier_up.emit(self, tier)

	_apply_scale(true)
	_emit_burst(30, victim.ring_color)
	_play_shockwave(victim.ring_color)
	_update_label()
	victim.on_eliminated(self)


func on_eliminated(killer: Node3D) -> void:
	if is_respawning:
		return
	is_respawning = true
	visible = false
	eliminated.emit(self, killer)


func respawn_at(pos: Vector3) -> void:
	global_position = pos
	mass = maxf(0.0, mass * 0.5)
	radius = 1.0 + mass * 0.34
	tier = 1
	for i in TIER_THRESHOLDS.size():
		if mass >= TIER_THRESHOLDS[i]:
			tier = i + 1
	spawn_shield = 2.0
	velocity = Vector3.ZERO
	is_respawning = false
	visible = true
	_apply_scale(true)
	_update_label()


func _process(delta: float) -> void:
	if boost_timer > 0.0:
		boost_timer = maxf(boost_timer - delta, 0.0)
	if fever_timer > 0.0:
		fever_timer = maxf(fever_timer - delta, 0.0)
	if dash_timer > 0.0:
		dash_timer = maxf(dash_timer - delta, 0.0)
	if dash_cooldown > 0.0:
		dash_cooldown = maxf(dash_cooldown - delta, 0.0)
	if spawn_shield > 0.0:
		spawn_shield = maxf(spawn_shield - delta, 0.0)
		if is_instance_valid(_visual_root):
			_visual_root.visible = int(Time.get_ticks_msec() / 90) % 2 == 0
	elif is_instance_valid(_visual_root) and not _visual_root.visible:
		_visual_root.visible = true

	var is_super := boost_timer > 0.0 or fever_timer > 0.0
	if is_instance_valid(_aura_mesh):
		_aura_mesh.visible = is_super
		if _aura_mesh.visible:
			_aura_mesh.rotation.y -= delta * 4.2
			var pulse := 1.0 + sin(Time.get_ticks_msec() * 0.014) * 0.1
			_aura_mesh.scale = Vector3(pulse, 1.0, pulse)

	if is_instance_valid(_magnet_ring):
		var mag_scale := 2.45 if is_super else 1.55
		_magnet_ring.scale = _magnet_ring.scale.lerp(Vector3(mag_scale, 1.0, mag_scale), 1.0 - exp(-8.0 * delta))

	if is_instance_valid(_crown_mesh) and _crown_mesh.visible:
		_crown_mesh.rotation.y += delta * 2.2
		_crown_mesh.position.y = 1.8 + radius * 0.25 + sin(Time.get_ticks_msec() * 0.006) * 0.12

	# Subtle dynamic lean into movement direction for lively feel
	if is_instance_valid(_visual_root):
		var speed_xz := Vector2(velocity.x, velocity.z)
		var tilt_x := clampf(speed_xz.y * 0.015, -0.14, 0.14)
		var tilt_z := clampf(-speed_xz.x * 0.015, -0.14, 0.14)
		_visual_root.rotation.x = lerpf(_visual_root.rotation.x, tilt_x, 1.0 - exp(-10.0 * delta))
		_visual_root.rotation.z = lerpf(_visual_root.rotation.z, tilt_z, 1.0 - exp(-10.0 * delta))


func _build_visuals() -> void:
	_visual_root = Node3D.new()
	_visual_root.name = "VisualRoot"
	add_child(_visual_root)

	# Swirling energy vortex pit core
	var pit := MeshInstance3D.new()
	pit.name = "VortexPit"
	var pit_mesh := CylinderMesh.new()
	pit_mesh.top_radius = 0.90
	pit_mesh.bottom_radius = 0.80
	pit_mesh.height = 0.08
	pit.mesh = pit_mesh
	var pit_mat := StandardMaterial3D.new()
	pit_mat.albedo_texture = VisualFX.make_vortex_texture()
	pit_mat.emission_enabled = true
	pit_mat.emission_texture = pit_mat.albedo_texture
	pit_mat.emission_energy_multiplier = 0.9
	pit_mat.roughness = 0.95
	pit.material_override = pit_mat
	pit.position.y = 0.025
	_visual_root.add_child(pit)

	# Glowing outer rim
	_ring_mesh = MeshInstance3D.new()
	_ring_mesh.name = "_ring_mesh"
	var torus := TorusMesh.new()
	torus.inner_radius = 0.85
	torus.outer_radius = 1.07
	_ring_mesh.mesh = torus
	_ring_mat = StandardMaterial3D.new()
	_ring_mat.albedo_color = ring_color
	_ring_mat.emission_enabled = true
	_ring_mat.emission = ring_color
	_ring_mat.emission_energy_multiplier = 1.45
	_ring_mesh.material_override = _ring_mat
	_ring_mesh.position.y = 0.06
	_visual_root.add_child(_ring_mesh)

	# Ground magnet suction telegraph ring
	_magnet_ring = MeshInstance3D.new()
	var mag_torus := TorusMesh.new()
	mag_torus.inner_radius = 0.96
	mag_torus.outer_radius = 1.0
	_magnet_ring.mesh = mag_torus
	var mag_mat := StandardMaterial3D.new()
	mag_mat.albedo_color = Color(1.0, 1.0, 1.0, 0.22)
	mag_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_magnet_ring.material_override = mag_mat
	_magnet_ring.position.y = 0.025
	_visual_root.add_child(_magnet_ring)

	# Magnet/Fever boost outer aura
	_aura_mesh = MeshInstance3D.new()
	var aura_torus := TorusMesh.new()
	aura_torus.inner_radius = 1.38
	aura_torus.outer_radius = 1.50
	_aura_mesh.mesh = aura_torus
	var aura_mat := StandardMaterial3D.new()
	aura_mat.albedo_color = Color(1.0, 0.86, 0.2)
	aura_mat.emission_enabled = true
	aura_mat.emission = Color(1.0, 0.86, 0.2)
	aura_mat.emission_energy_multiplier = 1.8
	_aura_mesh.material_override = aura_mat
	_aura_mesh.position.y = 0.08
	_aura_mesh.visible = false
	_visual_root.add_child(_aura_mesh)

	# #1 Leader Golden Crown
	_crown_mesh = MeshInstance3D.new()
	var crown_cyl := CylinderMesh.new()
	crown_cyl.top_radius = 0.42
	crown_cyl.bottom_radius = 0.28
	crown_cyl.height = 0.32
	crown_cyl.radial_segments = 6
	_crown_mesh.mesh = crown_cyl
	var crown_mat := StandardMaterial3D.new()
	crown_mat.albedo_color = Color(1.0, 0.84, 0.15)
	crown_mat.emission_enabled = true
	crown_mat.emission = Color(1.0, 0.84, 0.15)
	crown_mat.emission_energy_multiplier = 1.2
	_crown_mesh.material_override = crown_mat
	_crown_mesh.position = Vector3(0, 2.0, 0)
	_crown_mesh.visible = false
	add_child(_crown_mesh)

	# Floating 3D label (constant readable size even at max zoom)
	_label = Label3D.new()
	_label.position = Vector3(0, 1.35, 0)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.fixed_size = true
	_label.pixel_size = 0.0022
	_label.font_size = 32
	_label.outline_size = 8
	_label.modulate = Color.WHITE if is_player else ring_color.lightened(0.35)
	add_child(_label)
	_update_label()

	# Expanding ground shockwave ring for Tier-Up / Takedown / Fever
	_shockwave = MeshInstance3D.new()
	var sw_torus := TorusMesh.new()
	sw_torus.inner_radius = 0.85
	sw_torus.outer_radius = 1.05
	_shockwave.mesh = sw_torus
	_shockwave_mat = StandardMaterial3D.new()
	_shockwave_mat.albedo_color = ring_color
	_shockwave_mat.emission_enabled = true
	_shockwave_mat.emission = ring_color
	_shockwave_mat.emission_energy_multiplier = 1.6
	_shockwave_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_shockwave.material_override = _shockwave_mat
	_shockwave.position.y = 0.05
	_shockwave.visible = false
	add_child(_shockwave)

	# Color-matched debris burst particles with scale curve
	_particles = GPUParticles3D.new()
	_particles.emitting = false
	_particles.one_shot = true
	_particles.explosiveness = 0.92
	_particles.amount = 20
	_particles.lifetime = 0.48
	var p_mat := ParticleProcessMaterial.new()
	p_mat.direction = Vector3(0, 1, 0)
	p_mat.spread = 70.0
	p_mat.initial_velocity_min = 4.5
	p_mat.initial_velocity_max = 9.0
	p_mat.gravity = Vector3(0, -16.0, 0)
	p_mat.angular_velocity_min = -360.0
	p_mat.angular_velocity_max = 360.0
	p_mat.scale_min = 0.18
	p_mat.scale_max = 0.36
	var sc_curve := CurveTexture.new()
	var c := Curve.new()
	c.add_point(Vector2(0.0, 1.0))
	c.add_point(Vector2(1.0, 0.0))
	sc_curve.curve = c
	p_mat.scale_curve = sc_curve
	_particles.process_material = p_mat

	var p_mesh := BoxMesh.new()
	p_mesh.size = Vector3(0.45, 0.45, 0.45)
	_p_draw_mat = StandardMaterial3D.new()
	_p_draw_mat.albedo_color = ring_color
	_p_draw_mat.emission_enabled = true
	_p_draw_mat.emission = ring_color
	_p_draw_mat.emission_energy_multiplier = 1.2
	p_mesh.material = _p_draw_mat
	_particles.draw_pass_1 = p_mesh
	add_child(_particles)


func _build_animations() -> void:
	_anim = AnimationPlayer.new()
	add_child(_anim)

	var lib := AnimationLibrary.new()
	var clip := Animation.new()
	clip.length = 2.0
	clip.loop_mode = Animation.LOOP_LINEAR

	var rot_track := clip.add_track(Animation.TYPE_VALUE)
	clip.track_set_path(rot_track, NodePath("VisualRoot/_ring_mesh:rotation:y"))
	clip.track_insert_key(rot_track, 0.0, 0.0)
	clip.track_insert_key(rot_track, 2.0, TAU)

	var pit_track := clip.add_track(Animation.TYPE_VALUE)
	clip.track_set_path(pit_track, NodePath("VisualRoot/VortexPit:rotation:y"))
	clip.track_insert_key(pit_track, 0.0, 0.0)
	clip.track_insert_key(pit_track, 2.0, -TAU)

	lib.add_animation(&"idle_pulse", clip)
	_anim.add_animation_library(&"", lib)
	_anim.play(&"idle_pulse")


func _apply_scale(overshoot: bool) -> void:
	var target := Vector3(radius, 1.0, radius)
	if not is_instance_valid(_visual_root):
		return
	if _scale_tween and _scale_tween.is_valid():
		_scale_tween.kill()
	_scale_tween = create_tween()
	var trans := Tween.TRANS_BACK if overshoot else Tween.TRANS_QUAD
	var dur := 0.35 if overshoot else 0.14
	_scale_tween.tween_property(_visual_root, "scale", target, dur) \
		.set_trans(trans).set_ease(Tween.EASE_OUT)

	if is_instance_valid(_label):
		_label.position.y = 1.15 + radius * 0.25


func _emit_burst(count: int, col: Color) -> void:
	if is_instance_valid(_p_draw_mat):
		_p_draw_mat.albedo_color = col
		_p_draw_mat.emission = col
	if is_instance_valid(_particles):
		_particles.amount = count
		_particles.restart()
		_particles.emitting = true


func _play_shockwave(col: Color) -> void:
	if not is_instance_valid(_shockwave) or not is_instance_valid(_shockwave_mat):
		return
	_shockwave_mat.albedo_color = Color(col.r, col.g, col.b, 0.9)
	_shockwave_mat.emission = col
	_shockwave.visible = true
	_shockwave.scale = Vector3(radius, 1.0, radius)
	var tw := create_tween().set_parallel(true)
	tw.tween_property(_shockwave, "scale", Vector3(radius * 2.8, 1.0, radius * 2.8), 0.38) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_shockwave_mat, "albedo_color:a", 0.0, 0.38)
	tw.chain().tween_callback(func(): _shockwave.visible = false)


func _update_label() -> void:
	if is_instance_valid(_label):
		_label.text = "%s  Lv.%d" % [display_name, tier]
