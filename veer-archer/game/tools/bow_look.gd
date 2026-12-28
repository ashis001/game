extends Node3D
## Godot --path . --resolution 1500x1000 res://tools/bow_look.tscn : the archer in his bow poses, three sides, one picture (shots/bow.png)
func _ready() -> void:
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0.32, 0.38, 0.38); e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(0.8, 0.85, 0.9); e.environment.ambient_light_energy = 0.6; add_child(e)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-40, 30, 0); l.light_energy = 1.4; add_child(l); var c := Camera3D.new(); add_child(c); c.position = Vector3(0, 1.0, 13.0); c.fov = 27; c.position.y = 2.0; c.current = true
	var hud := Hud.new(); add_child(hud); hud.visible = false; Bag.path = ""
	for row in 2:
		for i in 6:
			var d := Dhira.new(); d.hud = hud; add_child(d); d.set_physics_process(false); d.set_process(false); d.position = Vector3((i - 2.5) * 1.55, 2.15 - row * 2.2, 0); d.cam.current = false
			var k: Array = [[0.0, 0.0, 0.0], [1.0, 0.0, 0.0], [1.0, 1.0, 0.0], [1.0, 1.0, 0.0], [1.0, 1.0, 0.6], [1.0, 1.0, -0.8]][i]; var turn: float = [0.0, 0.0, 0.0, PI, PI / 2, -PI / 2][i] if row == 0 else [PI / 2, PI / 2, -PI / 2, PI * 0.75, 0.6, PI][i]
			d.model.rotation.y = turn; var f := Vector3(sin(turn), 0, cos(turn)); if k[1] + k[0] > 0.0: d.archer.force((f + Vector3.UP * k[2]).normalized(), k[1], k[0]); d.archer.nocked = true
	await get_tree().create_timer(0.6).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("res://shots/bow.png"); get_tree().quit()
