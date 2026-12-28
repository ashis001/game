extends Node
## Things only a phone needs (autoload "Phone"): a picture size that fits the graphics chip, and the Back button.
var on := OS.has_feature("mobile") or "phone" in OS.get_cmdline_user_args(); var slow := 0.0; var fast := 0.0; var warm := 0.0; var asked := -9.0; var size := 1.0; var best := 1.0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not on: set_process(false); return
	get_tree().quit_on_go_back = false
	best = clampf(900.0 / maxf(DisplayServer.window_get_size().y, 1.0), 0.5, 1.0); size = best; get_viewport().scaling_3d_scale = size # the 3D picture is 900 lines high at most; buttons and text stay sharp
	print("PHONE ", OS.get_model_name(), " ", DisplayServer.window_get_size(), " size ", size)
func _process(dt: float) -> void:
	warm += dt; if warm < 12.0: return # loading is always slow
	slow = clampf(slow + (dt if Engine.get_frames_per_second() < 38 else -dt * 0.5), 0.0, 4.0)
	if slow >= 4.0 and size > best * 0.6: slow = 0.0; size = maxf(size - 0.1, best * 0.6); get_viewport().scaling_3d_scale = size; print("PICTURE SCALE ", size)
func _notification(what: int) -> void:
	if on and Bag.ready and what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_GO_BACK_REQUEST]: Bag.save() # coins and powers are kept when the player leaves
	if what != NOTIFICATION_WM_GO_BACK_REQUEST or not on: return
	var raid = get_tree().current_scene.get("raid") if get_tree().current_scene else null; if raid == null: raid = get_tree().current_scene.get("hunt") if get_tree().current_scene else null
	if raid and raid.get("menu") is Menu and raid.menu.shop: raid.menu.close(); return
	var now := Time.get_ticks_msec() / 1000.0
	if now - asked < 3.0: get_tree().quit(); return
	asked = now
	if raid: raid.hud.say("", "Press Back again to leave the game"); await get_tree().create_timer(2.5).timeout; if is_instance_valid(raid) and raid.hud.story.text.begins_with("Press Back"): raid.hud.say("", "")
