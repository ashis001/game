extends Node3D
## Island runner prototype: shows the hero on a beach and cycles her moves.
## Run:  godot --path . res://island/hero_showcase.tscn
## RS_SHOTS=/abs/dir saves frames of each move and quits.

const MOVES := [["Idle", 60], ["Sprint", 60], ["Jump", 50], ["Roll", 50]]

var hero: Node3D
var ap: AnimationPlayer
var cam: Camera3D
var frame := 0
var shots := OS.get_environment("RS_SHOTS")

func _ready() -> void:
	_build_beach()
	hero = load("res://island/hero/hero.glb").instantiate()
	add_child(hero)
	Toon.setup_level(Vector3(0.45, 0.75, 0.5), Color(0.75, 0.9, 1.0), 0.002, Color(1.0, 0.95, 0.82), Color(0.74, 0.72, 0.86), Color(0.6, 0.85, 1.0), Color(0.93, 0.82, 0.6))
	Toon.apply(hero, "hero")
	Toon.add_blob(hero, 0.5)
	ap = hero.find_child("AnimationPlayer", true, false)
	if ResourceLoader.exists("res://island/enemies/crab.glb"):
		var crab: Node3D = load("res://island/enemies/crab.glb").instantiate()
		add_child(crab)
		crab.position = Vector3(-1.3, 0, 0.5)
		crab.rotation.y = deg_to_rad(25)
		crab.scale = Vector3.ONE * 0.75
		Toon.apply(crab, "enemy")
		Toon.add_blob(crab, 0.6)
	cam = Camera3D.new()
	cam.fov = 38.0
	add_child(cam)
	cam.position = Vector3(1.4, 1.5, 5.0)
	cam.look_at(Vector3(-0.4, 0.95, 0))

func _build_beach() -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.12, 0.45, 0.95)
	sm.sky_horizon_color = Color(0.68, 0.88, 1.0)
	sm.ground_horizon_color = Color(0.68, 0.88, 1.0)
	sm.ground_bottom_color = Color(0.2, 0.6, 0.7)
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.1
	env.glow_enabled = true
	env.glow_intensity = 0.5
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(1.0, 0.95, 0.85)
	sun.light_energy = 2.4
	sun.shadow_enabled = true
	sun.rotation_degrees = Vector3(-42, 35, 0)
	add_child(sun)
	var sand := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 60)
	sand.mesh = pm
	var sandm := StandardMaterial3D.new()
	sandm.albedo_color = Color(0.95, 0.84, 0.6)
	sandm.roughness = 1.0
	sand.material_override = sandm
	add_child(sand)
	var sea := MeshInstance3D.new()
	var sp := PlaneMesh.new()
	sp.size = Vector2(400, 200)
	sea.mesh = sp
	var seam := StandardMaterial3D.new()
	seam.albedo_color = Color(0.1, 0.7, 0.78)
	seam.roughness = 0.1
	seam.metallic = 0.2
	sea.material_override = seam
	sea.position = Vector3(0, 0.02, -118)
	add_child(sea)

func _process(_delta: float) -> void:
	frame += 1
	var t := 0
	for m in MOVES:
		var start := 20 + t
		if frame == start:
			ap.play(m[0], 0.15)
		if shots != "" and frame == start + int(m[1] * 0.5):
			get_viewport().get_texture().get_image().save_png("%s/%s.png" % [shots, m[0]])
		t += int(m[1])
	if frame > 20 + t:
		if shots != "":
			get_tree().quit()
		frame = 0
