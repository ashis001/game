extends Node
## Autoload "Web": saving, picture size, and on CrazyGames their connection. Outside a browser it only saves and fits the picture.
var js: JavaScriptObject; var fingers := true; var quiet_cb: JavaScriptObject; var low := 0.0; var warm := 0.0; var playing := false; var top := 1.0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; fingers = OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
	if OS.has_feature("web"): js = JavaScriptBridge.get_interface("dhira")
	if js: quiet_cb = JavaScriptBridge.create_callback(_quiet); js.onMute(quiet_cb); fingers = fingers or bool(js.touch)
	if js and js.onHold: hold_cb = JavaScriptBridge.create_callback(func(_a: Array) -> void: hold.emit()); js.onHold(hold_cb)
	fit(); get_viewport().size_changed.connect(fit)
func light() -> bool: return RenderingServer.get_current_rendering_method() == "gl_compatibility"
func _quiet(a: Array) -> void: AudioServer.set_bus_mute(0, bool(a[0])) # CrazyGames decides about sound
func play(on: bool) -> void:
	if on == playing: return
	playing = on
	if js: js.play(on)
signal hold # the website asks for a pause
var hold_cb: JavaScriptObject; var ad_cb: JavaScriptObject; var ad_then := Callable(); var ad_on := false
func ad(first: bool, then: Callable) -> void: ## shows an advert where the website has them, then goes on. first = right after the first press
	if ad_on: return
	if js == null or not js.ad: then.call(); return
	ad_on = true; get_tree().paused = true; RenderingServer.render_loop_enabled = false; ad_then = then; ad_cb = JavaScriptBridge.create_callback(_ad_over); js.ad(first, ad_cb)
func _ad_over(_a: Array) -> void:
	if ad_on: ad_on = false; get_tree().paused = false; RenderingServer.render_loop_enabled = true; ad_then.call()
func cheer() -> void: if js: js.cheer()
func read(path: String) -> ConfigFile:
	var c := ConfigFile.new()
	if js: c.parse(str(js.read()))
	else: c.load(path)
	return c
func keep(c: ConfigFile, path: String) -> void:
	if js: js.keep(c.encode_to_text())
	else: c.save(path)
func fit() -> void: var h := maxf(get_viewport().get_visible_rect().size.y, 1.0); h = maxf(h, get_window().size.y); var most := 900.0 if fingers else 1080.0; get_viewport().scaling_3d_scale = clampf(most / h, 0.4, 1.0) * top
var before := 0.0; var stop := false
func _process(dt: float) -> void: # a slow machine gets a smaller 3D picture; words and buttons stay sharp
	if stop or not playing or get_tree().paused: return
	warm += dt
	if warm < 5.0: return
	var fps := Engine.get_frames_per_second()
	if before > 0.0: # did the last step help? If not, the screen itself is slow (30 Hz), so give the sharp picture back
		if fps < before * 1.08 and top < 0.8: top = 1.0; stop = true; fit(); return
		before = 0.0
	low = clampf(low + (dt if fps < 45 else -dt * 0.5), 0.0, 2.5)
	if low < 2.5: return
	low = 0.0; warm = 2.0; before = 0.0
	if top > 0.95: first = fps
	else: before = first
	if top < 0.6: stop = true; get_viewport().msaa_3d = Viewport.MSAA_DISABLED; return
	top -= 0.15; fit(); print("PICTURE ", top)
var first := 0.0
