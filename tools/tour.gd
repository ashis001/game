extends Node
## Visual tour (RS_SMOKE=tour / menu): captures menu, chest opening, inventory, arena.
var frame := 0
var game
var dir := OS.get_environment("RS_SHOTS")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func shot(n: String) -> void:
	RenderingServer.force_draw(false)
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [dir, n])

func _process(_d):
	frame += 1
	game = get_parent()
	if OS.get_environment("RS_SMOKE") == "menu":
		if frame == 20:
			Shop.coins = 2600
			Shop.gems = 140
			Save.set_value("campaign_level", 6)
			Shop.buy_power("lightning")
			Shop.grant_weapon("staff")
		if frame == 120: game.hud.show_main_menu()
		if frame == 125: shot("menu")
		var tabs := ["Weapons", "Upgrades", "Powers", "Items", "Gems"]
		for i in tabs.size():
			if frame == 140 + i * 30: game.hud.show_shop(tabs[i], "menu")
			if frame == 160 + i * 30: shot("shop_" + tabs[i].to_lower())
		if frame == 300: game.hud.show_daily()
		if frame == 320: shot("daily")
		if frame == 330: game.hud.show_settings(true)
		if frame == 350: shot("settings_graphics")
		if frame == 360: get_tree().quit()
		return
	var p = game.player
	if OS.get_environment("RS_TOUR") == "hub":
		if frame == 20:
			Save.set_value("campaign_level", 5)
		if frame == 90:
			var st: Vector2 = Terrain.CLEARINGS["start"][0]
			var fwd: Vector2 = (Terrain.PATH[1] - st).normalized()
			var back := st + fwd * 7.0
			p.global_position = Terrain.ground(back) + Vector3(0, 0.3, 0)
			p._face_instant(Vector3(-fwd.x, 0, -fwd.y))
			game.cam.yaw = atan2(fwd.x, fwd.y)
		if frame == 200: shot("hub")
		if frame == 210: game.hud.show_map("pause")
		if frame == 230: shot("map")
		if frame == 240: game.hud.show_missions("pause")
		if frame == 260: shot("missions")
		if frame == 270:
			game.hud.show_hud()
			get_tree().paused = false
			p.potions = 0
			p.hp = p.max_hp * 0.3
			Shop.coins = 0
			game.quick_potion()
		if frame == 290: shot("potion_offer")
		# wide look at the camp buildings from the path side, then from behind the waystone
		if frame == 300 or frame == 360:
			game.hud.show_hud()
			get_tree().paused = false
			p.hp = p.max_hp
			var st: Vector2 = Terrain.CLEARINGS["start"][0]
			var fwd: Vector2 = (Terrain.PATH[1] - st).normalized()
			var d := 9.0 if frame == 300 else -2.0
			p.global_position = Terrain.ground(st + fwd * d) + Vector3(0, 0.3, 0)
			p._face_instant(Vector3(-fwd.x, 0, -fwd.y))
			game.cam.yaw = atan2(fwd.x, fwd.y) + (0.0 if frame == 300 else 0.9)
			game.cam.pitch = -0.42
			game.cam.distance = 9.0
		if frame == 350: shot("hub_wide")
		if frame == 410: shot("hub_side")
		if frame == 420: get_tree().quit()
		return
	if frame == 20:
		var camp: Vector2 = Terrain.CLEARINGS["camp1"][0]
		for e in game.enemies.duplicate():
			if e.get_meta("group", "") == "camp1": e.take_damage(9999, e.global_position, true, 0)
		p.global_position = Terrain.ground(camp + Vector2(-4.5, -1.2)) + Vector3(0, 0.3, 0)
		p._face_instant(Vector3(0, 0, -1))
		game.cam.yaw = PI * 0.15
	if frame == 160: shot("chest_before")
	if frame == 170: Controls.press("interact")
	if frame == 215: shot("chest_open")
	if frame == 300:
		var camp: Vector2 = Terrain.CLEARINGS["camp1"][0]
		p.global_position = Terrain.ground(camp + Vector2(-7.0, 4.5)) + Vector3(0, 0.3, 0)
		game.cam.yaw = PI
	if frame == 380: shot("rune")
	if frame == 390:
		get_tree().paused = true
		game.hud.show_inventory()
	if frame == 420: shot("inventory")
	if frame == 430:
		game.toggle_pause()
		p.equip("staff")
		var glade: Vector2 = Terrain.CLEARINGS["camp2"][0]
		p.global_position = Terrain.ground(glade + Vector2(0, 9)) + Vector3(0, 0.3, 0)
		game.cam.yaw = 0.0
	if frame > 440 and frame < 560 and frame % 15 == 0: Controls.press("attack")
	if frame == 520: shot("staff")
	if frame == 600: get_tree().quit()
