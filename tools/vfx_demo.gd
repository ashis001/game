extends Node
## Combat VFX / motion capture (RS_SMOKE=vfx RS_SHOTS=/abs/dir): from a fixed side-on
## camera, records walk, run and sprint cycles, then stages a fight and saves frame
## bursts of the combo, heavy, dodge, power and art for frame-by-frame review.
## Never shipped behaviour.
var frame := 0
var game
var dir := OS.get_environment("RS_SHOTS")
var yaw0 := 0.0
var bursts := {}

var _save_backup := PackedByteArray()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# the demo grants and equips weapons: keep the player's real save untouched
	if FileAccess.file_exists(Save.PATH):
		_save_backup = FileAccess.get_file_as_bytes(Save.PATH)

func _restore_save() -> void:
	if _save_backup.is_empty():
		return
	var f := FileAccess.open(Save.PATH, FileAccess.WRITE)
	if f:
		f.store_buffer(_save_backup)
		f.close()

func shot(n: String) -> void:
	if dir == "": return
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])

func burst(name: String, from: int, to: int, every: int) -> void:
	if frame >= from and frame <= to and (frame - from) % every == 0:
		var i: int = bursts.get(name, 0)
		bursts[name] = i + 1
		shot("%s_%02d" % [name, i])

func _process(_d):
	frame += 1
	if frame == 5: game = get_parent()
	if not game or game.mode != "adventure": return
	var p = game.player
	p.hp = p.max_hp
	p.stamina = p.max_stamina
	Controls.auto_camera = false
	if frame >= 40: game.cam.yaw = yaw0
	if frame == 40:
		game.hud.visible = false
		for e in game.enemies:
			e.process_mode = Node.PROCESS_MODE_DISABLED
			e.visible = false
		var f: Vector3 = p.forward()
		yaw0 = atan2(-f.x, -f.z) + 1.25
		Shop.buy_power("lightning")
		Shop.equip_power("lightning")
	# close-up of the hero (front three-quarter) to judge materials and colour
	if frame >= 41 and frame < 58:
		game.cam.yaw = yaw0 + PI - 1.25 - 0.5
		game.cam.distance = 2.4
		game.cam.pitch = -0.12
	if frame == 56:
		shot("portrait")
		if OS.get_environment("RS_PORTRAIT_ONLY") == "1":
			_restore_save()
			get_tree().quit()
	if frame == 58:
		game.cam.distance = 5.6
		game.cam.pitch = -0.32
	# locomotion across the screen: walk, run, sprint
	if frame == 60: Controls.touch_move = Vector2(0.42, 0)
	burst("walk", 80, 140, 2)
	if frame == 142: Controls.touch_move = Vector2(1, 0)
	burst("run", 160, 220, 2)
	if frame == 222: Controls.touch_sprint = true
	burst("sprint", 240, 300, 2)
	if frame == 302:
		Controls.touch_sprint = false
		Controls.touch_move = Vector2.ZERO
	if frame == 320:
		var r: Vector3 = game.cam.right_flat()
		var fw: Vector3 = game.cam.forward_flat()
		for i in 3:
			var at: Vector3 = p.global_position + r * (4.2 + i * 0.5) + fw * (i - 1) * 1.3
			game.spawn_enemy(["minion", "warrior", "rogue"][i], at)
	if frame == 340: shot("idle")
	for t in [360, 376, 392]:
		if frame == t: Controls.press("attack")
	burst("combo", 360, 435, 3)
	if frame == 465: Controls.press("heavy")
	burst("heavy", 465, 520, 3)
	if frame == 540:
		Controls.touch_move = Vector2(0, 1)
		Controls.press("dodge")
	burst("dodge", 540, 576, 3)
	if frame == 578: Controls.touch_move = Vector2.ZERO
	if frame == 595:
		p.power_cd = 0.0
		Controls.press("power")
	burst("power", 595, 655, 4)
	if frame == 680:
		p.focus = 100.0
		Controls.press("special")
	burst("art", 680, 760, 4)
	# the other three weapon arts, each against a fresh trio of skeletons
	var arts := [["greatsword", 800], ["staff", 950], ["dual", 1100]]
	for a in arts:
		var at: int = a[1]
		if frame == at:
			Shop.grant_weapon(a[0])
			p.equip(a[0])
			_spawn_trio(p)
		if frame == at + 30:
			p.focus = 100.0
			Controls.press("special")
		burst("art_" + a[0], at + 30, at + 130, 4)
	if frame == 1260:
		print("VFX DEMO DONE ", bursts)
		_restore_save()
		get_tree().quit()

func _spawn_trio(p) -> void:
	var r: Vector3 = game.cam.right_flat()
	var fw: Vector3 = game.cam.forward_flat()
	for i in 3:
		var at: Vector3 = p.global_position + r * (2.6 + i * 0.4) + fw * (i - 1) * 1.2
		game.spawn_enemy(["minion", "warrior", "rogue"][i], at)
