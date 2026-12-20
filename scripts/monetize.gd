extends Node
## Rewarded ads + in-app purchases (autoload "Monetize").
##
## Design rule: ads are ALWAYS the player's choice and always pay out something
## worth it. There are no forced/interstitial ads. Placements:
##   free_coins     Shop "+" button: free coins, short cooldown, daily cap
##   double_reward  Level Complete: double the coin reward
##   revive         Defeat screen: get back up with full health (once per level)
##   double_daily   Daily reward: double today's gift
##   free_potion    Waystone/Shop: a free healing draught (daily cap)
##
## TEST MODE: ads show a 5-second placeholder screen and purchases ask for a
## test confirmation. To go live, implement `_show_real_ad()` / `_buy_real()` with
## the AdMob and Google Play Billing plugins; nothing else in the game changes.

signal ad_finished(placement: String, rewarded: bool)

## Master switch. While false the game shows no ad buttons and no real-money offers;
## coins and gems are earned by playing. Turn on once the real plugins are connected.
const ENABLED := false
const TEST_MODE := true
const CAPS := {"free_coins": 6, "double_reward": 99, "revive": 99, "double_daily": 1, "free_potion": 3}
const COOLDOWN_SEC := {"free_coins": 240}

var _layer: CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _today() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)

func views_today(placement: String) -> int:
	if int(Save.get_value("ad_day", -1)) != _today():
		return 0
	return int(Save.get_value("ad_n_" + placement, 0))

func cooldown_left(placement: String) -> int:
	var cd: int = COOLDOWN_SEC.get(placement, 0)
	var last := int(Save.get_value("ad_t_" + placement, 0))
	return max(0, cd - (int(Time.get_unix_time_from_system()) - last))

func can_show(placement: String) -> bool:
	return ENABLED and views_today(placement) < CAPS.get(placement, 5) and cooldown_left(placement) == 0

func free_coin_amount() -> int:
	return 150 + 40 * (int(Save.get_value("campaign_level", 1)) - 1)

## Shows a rewarded ad; `on_done(rewarded: bool)` runs afterwards.
func show_rewarded(placement: String, on_done: Callable) -> void:
	if not can_show(placement):
		on_done.call(false)
		return
	var finish := func(ok: bool):
		if ok:
			if int(Save.get_value("ad_day", -1)) != _today():
				Save.set_value("ad_day", _today())
				for k in CAPS:
					Save.set_value("ad_n_" + k, 0)
			Save.set_value("ad_n_" + placement, views_today(placement) + 1)
			Save.set_value("ad_t_" + placement, int(Time.get_unix_time_from_system()))
		ad_finished.emit(placement, ok)
		on_done.call(ok)
	if TEST_MODE:
		_show_test_ad(finish)
	else:
		_show_real_ad(placement, finish)

func _show_real_ad(_placement: String, finish: Callable) -> void:
	# Hook for the AdMob plugin (rewarded ad unit). Call finish(true) from the
	# plugin's "user earned reward" callback and finish(false) on close/fail.
	finish.call(false)

## Starts a purchase; `on_done(ok: bool)` runs afterwards.
func buy(product_id: String, on_done: Callable) -> void:
	if not ENABLED or Shop.product_owned(product_id):
		on_done.call(false)
		return
	if TEST_MODE:
		_show_test_purchase(product_id, func(ok: bool):
			if ok:
				Shop.grant_product(product_id)
			on_done.call(ok))
	else:
		_buy_real(product_id, on_done)

func _buy_real(_product_id: String, on_done: Callable) -> void:
	# Hook for the Google Play Billing plugin: launch the purchase flow, then on a
	# verified purchase call Shop.grant_product(id) and acknowledge/consume it.
	on_done.call(false)

# ---------------- test-mode UI ----------------

func _overlay() -> Control:
	if _layer == null:
		_layer = CanvasLayer.new()
		_layer.layer = 50
		add_child(_layer)
	var root := ColorRect.new()
	root.color = Color(0, 0, 0, 0.92)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	_layer.add_child(root)
	return root

func _show_test_ad(finish: Callable) -> void:
	var was_paused := get_tree().paused
	get_tree().paused = true
	var root := _overlay()
	var l := Label.new()
	l.set_anchors_preset(Control.PRESET_CENTER)
	l.offset_left = -400
	l.offset_right = 400
	l.offset_top = -60
	l.offset_bottom = 60
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 34)
	root.add_child(l)
	var left := [5]
	var tick := func():
		l.text = "TEST AD\nReward in %d…" % left[0]
	tick.call()
	var timer := Timer.new()
	timer.wait_time = 1.0
	timer.process_mode = Node.PROCESS_MODE_ALWAYS
	root.add_child(timer)
	timer.timeout.connect(func():
		left[0] -= 1
		if left[0] <= 0:
			timer.stop()
			root.queue_free()
			get_tree().paused = was_paused
			finish.call(true)
		else:
			tick.call())
	timer.start()

func _show_test_purchase(product_id: String, finish: Callable) -> void:
	var was_paused := get_tree().paused
	get_tree().paused = true
	var root := _overlay()
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_CENTER)
	v.offset_left = -300
	v.offset_right = 300
	v.offset_top = -120
	v.offset_bottom = 120
	v.add_theme_constant_override("separation", 14)
	root.add_child(v)
	var p: Dictionary = Shop.PRODUCTS[product_id]
	var l := Label.new()
	l.text = "TEST PURCHASE\n%s — %s\n(no real money is charged)" % [p["name"], p["price"]]
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 24)
	v.add_child(l)
	for opt in [["Confirm", true], ["Cancel", false]]:
		var b := Button.new()
		b.text = opt[0]
		b.custom_minimum_size.y = 56
		var ok: bool = opt[1]
		b.pressed.connect(func():
			root.queue_free()
			get_tree().paused = was_paused
			finish.call(ok))
		v.add_child(b)
