extends Node
## Player-facing options (BGMI-style): graphics preset, frame rate, resolution,
## shadows, effects, camera sensitivity, movement speed, button size/opacity.
## Every value lives in the save file; `apply()` pushes them into the running game.
##
## Graphics presets shown to the player: Lite, Smooth, Balanced, HD.
## Internally "quality" is 0..2 (Smooth..HD) and "lite" is a flag on top of quality 0,
## so Lite strips even more (no dynamic lights, cheapest ground, 30 fps, lower resolution).

signal changed

const PRESETS := ["Lite", "Smooth", "Balanced", "HD"]
const FPS_OPTIONS := [30, 45, 60, 90]

# RS_MOBILE=1 previews the phone/tablet defaults on desktop (test hook; never set in builds)
var mobile := OS.has_feature("mobile") or OS.get_environment("RS_MOBILE") == "1"
var _low_end := -1
var _tier := ""

## Device class for the starting graphics: "low" (Lite), "mid" (Smooth) or "high".
## High = Apple A13 or newer (6+ cores, 4+ GB) and Android flagships (8+ cores, 7.5+ GB):
## they start with shadows, glow, screen effects, anti-aliasing and full resolution.
func device_tier() -> String:
	if _tier == "":
		var forced := OS.get_environment("RS_DEVICE")  # test hook: low / mid / high
		if forced in ["low", "mid", "high"]:
			_tier = forced
		elif is_low_end_device():
			_tier = "low"
		else:
			var ram_gb := memory_gb()
			var cores := OS.get_processor_count()
			var apple := OS.get_name() == "iOS"
			print("TIER cores=%d ram=%.1f gpu=%s" % [cores, ram_gb, RenderingServer.get_video_adapter_name()])
			if (apple and cores >= 6 and ram_gb >= 3.5) or (not apple and cores >= 8 and ram_gb >= 7.5):
				_tier = "high"
			else:
				_tier = "mid"
	return _tier

## The device's memory in GB. Android does not report it to the engine (it comes back as -1,
## which used to put flagship phones on Lite), so read the kernel's own figure there.
func memory_gb() -> float:
	var b := float(OS.get_memory_info().get("physical", -1))
	if b > 0.0:
		return b / (1024.0 * 1024.0 * 1024.0)
	var f := FileAccess.open("/proc/meminfo", FileAccess.READ)
	if f:
		var parts := f.get_line().split(" ", false)   # "MemTotal:   11611084 kB"
		if parts.size() >= 2 and float(parts[1]) > 0.0:
			return float(parts[1]) / (1024.0 * 1024.0)
	return 6.0   # unknown: assume an ordinary modern phone

## Weak phones (few CPU cores or little RAM) start on Lite; other phones on Smooth.
func is_low_end_device() -> bool:
	if _low_end == -1:
		var ram_gb := memory_gb()
		var weak_gpu := false
		var gpu := RenderingServer.get_video_adapter_name().to_lower()
		for tag in ["mali-4", "mali-t", "mali-g31", "mali-g51", "mali-g52", "adreno (tm) 3", "adreno (tm) 4", "adreno (tm) 50", "adreno (tm) 51", "powervr", "ge8320"]:
			if gpu.contains(tag):
				weak_gpu = true
		_low_end = 1 if (OS.get_processor_count() <= 4 or ram_gb < 3.5 or weak_gpu) else 0
	return _low_end == 1

## Defaults chosen per platform: phones start light so they stay smooth.
func defaults() -> Dictionary:
	if mobile and device_tier() == "high":
		return {"quality": 1, "lite": false, "fps": 60, "render_scale": 1.0,
			"shadows": true, "effects": true, "auto_res": true,
			"sensitivity": 0.55, "move_speed": 0.85, "auto_camera": false, "joystick": "floating", "button_scale": 1.0, "button_opacity": 0.85}
	if mobile:
		var lite := device_tier() == "low"
		return {"quality": 0, "lite": lite, "fps": 30 if lite else 60, "render_scale": 0.6 if lite else 0.75,
			"shadows": false, "effects": false, "auto_res": true,
			"sensitivity": 0.55, "move_speed": 0.85, "auto_camera": false, "joystick": "floating", "button_scale": 1.0, "button_opacity": 0.85}
	return {"quality": 2, "lite": false, "fps": 60, "render_scale": 1.0, "shadows": true, "effects": true, "auto_res": false,
		"sensitivity": 1.0, "move_speed": 1.0, "auto_camera": true, "joystick": "floating", "button_scale": 1.0, "button_opacity": 1.0}

## Values a graphics preset sets in one tap (index into PRESETS); the player can still tweak each one after.
func preset_values(p: int) -> Dictionary:
	match p:
		0:
			return {"quality": 0, "lite": true, "fps": 30, "render_scale": 0.6 if mobile else 0.75, "shadows": false, "effects": false}
		1:
			return {"quality": 0, "lite": false, "render_scale": 0.75 if mobile else 0.85, "shadows": false, "effects": false}
		2:
			return {"quality": 1, "lite": false, "render_scale": 0.85 if mobile else 1.0, "shadows": true, "effects": false}
		_:
			return {"quality": 2, "lite": false, "render_scale": 1.0, "shadows": true, "effects": true}

## Which PRESETS entry is active.
func preset_index() -> int:
	return 0 if is_lite() else int(get_opt("quality")) + 1

func is_lite() -> bool:
	return bool(get_opt("lite"))

func get_opt(key: String):
	# test hook: RS_PRESET=0..3 previews a preset without touching the save
	var tp := OS.get_environment("RS_PRESET")
	if tp != "" and preset_values(int(tp)).has(key):
		return preset_values(int(tp))[key]
	return Save.get_value("opt_" + key, defaults()[key])

func set_opt(key: String, value) -> void:
	Save.set_value("opt_" + key, value)
	apply()
	changed.emit()

func set_preset(p: int) -> void:
	var vals := preset_values(p)
	for k in vals:
		Save.set_value("opt_" + k, vals[k])
	apply()
	changed.emit()

## The 3D world's render scale, capped on phones and tablets by a pixel budget: Retina screens
## have 3-4 million pixels, and drawing the 3D scene at that size costs far more than it shows
## (the HUD and text still draw at full sharpness).
func max_render_scale() -> float:
	var s := float(get_opt("render_scale"))
	if not mobile:
		return s
	var win := DisplayServer.window_get_size()
	var px := float(maxi(1, win.x * win.y))
	var budget := 0.75e6 if is_lite() else (1.1e6 if device_tier() == "mid" else 1.6e6)
	return clampf(minf(s, sqrt(budget / px)), 0.35, 1.0)

func apply() -> void:
	Engine.max_fps = int(get_opt("fps"))
	var lite := is_lite()
	# Lite runs the game logic at 30 Hz; physics interpolation keeps motion smooth on screen
	Engine.physics_ticks_per_second = 30 if lite else 60
	Engine.max_physics_steps_per_frame = 4 if lite else 8
	var vp := get_tree().root
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
	vp.scaling_3d_scale = max_render_scale()
	# anti-aliasing costs a lot on weak GPUs: off on Lite/Smooth, cheap FXAA on Balanced, MSAA on HD
	var q := int(get_opt("quality"))
	vp.msaa_3d = Viewport.MSAA_2X if q >= 2 else Viewport.MSAA_DISABLED
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if q == 1 else Viewport.SCREEN_SPACE_AA_DISABLED
	# tile-based phone/tablet GPUs resolve MSAA almost for free: use it instead of blurry FXAA
	if mobile and q >= 1:
		vp.msaa_3d = Viewport.MSAA_2X
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
	Controls.look_sensitivity = float(get_opt("sensitivity"))
	Controls.move_scale = float(get_opt("move_speed"))
	Controls.auto_camera = bool(get_opt("auto_camera"))
	var game := get_tree().current_scene
	if game and game.has_method("apply_live_settings"):
		game.apply_live_settings()

func _ready() -> void:
	# the joystick returns to floating for everyone once (a build briefly defaulted to fixed)
	if not Save.cfg.has_section_key("save", "joy_floating_v2"):
		Save.set_value("opt_joystick", "floating")
		Save.set_value("joy_floating_v2", true)
	# carry over the old single sensitivity value once
	if not mobile and Save.cfg.has_section_key("save", "sensitivity") and not Save.cfg.has_section_key("save", "opt_sensitivity"):
		Save.set_value("opt_sensitivity", float(Save.get_value("sensitivity", 1.0)))
	apply.call_deferred()
