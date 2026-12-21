class_name HeroManager
extends Node3D
## HeroManager + HeroDeployment: roster for this battle, deploy costs/cooldowns, placement preview with range
## visualisation and placement rules, in-battle upgrades, relocation.

signal roster_changed

var battle
var roster: Array = []          # hero ids available this battle (max 6)
var deployed := {}              # id -> Hero
var cooldown := {}              # id -> seconds until it can be (re)deployed
var placing := ""               # id currently being placed
var ghost: Node3D
var ghost_model: CharModel
var ghost_ring: MeshInstance3D
var ghost_ok := false
var ghost_reason := ""
var selected: Hero

func setup(b, ids: Array) -> void:
	battle = b
	roster = ids
	for id in roster:
		cooldown[id] = 0.0

func _process(delta: float) -> void:
	for id in cooldown.keys():
		if cooldown[id] > 0.0:
			cooldown[id] = max(0.0, cooldown[id] - delta)

func cost(id: String) -> int:
	return int(HeroData.HEROES[id]["cost"])

func card_state(id: String) -> String:
	if deployed.has(id):
		return "deployed"
	if cooldown[id] > 0.0:
		return "cooldown"
	if not battle.resources.can_afford(cost(id)):
		return "poor"
	return "ready"

func begin_place(id: String) -> void:
	if card_state(id) != "ready":
		Audio.play("deny")
		return
	cancel_place()
	placing = id
	ghost = Node3D.new()
	add_child(ghost)
	ghost_model = CharModel.new()
	ghost.add_child(ghost_model)
	ghost_model.setup(id, Color(0.4, 0.8, 1.0), Color(0.5, 0.9, 1.0), false)
	ghost_model.scale = Vector3.ONE * HeroData.HEROES[id]["scale"]
	ghost_model.position.y = HeroData.HEROES[id].get("hover", 0.0)
	for mi in ghost_model.meshes:
		mi.transparency = 0.45
	ghost_ring = MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(2, 2); q.orientation = PlaneMesh.FACE_Y
	ghost_ring.mesh = q
	ghost_ring.material_override = Mats.shader("res://shaders/ring.gdshader", {"color": Color(0.3, 1.0, 0.5), "width": 0.04, "fade": 1.0})
	ghost_ring.position.y = 0.15
	var r: float = HeroData.HEROES[id]["range"] * Save.stat_mult(id, "range")
	ghost_ring.scale = Vector3.ONE * r
	ghost.add_child(ghost_ring)
	ghost.visible = false
	battle.overlay.show_grid(true)
	Audio.play("click")

func update_ghost(p: Vector3) -> void:
	if ghost == null:
		return
	ghost.visible = true
	ghost.global_position = Vector3(p.x, 0.18, p.z)
	ghost_reason = battle.city.can_place(p)
	if ghost_reason == "":
		for h in deployed.values():
			if is_instance_valid(h) and h.global_position.distance_to(ghost.global_position) < 2.4:
				ghost_reason = "Too close to another hero"
	ghost_ok = ghost_reason == ""
	(ghost_ring.material_override as ShaderMaterial).set_shader_parameter("color", Color(0.3, 1.0, 0.55) if ghost_ok else Color(1.0, 0.25, 0.2))

func confirm_place() -> bool:
	if ghost == null or not ghost.visible:
		cancel_place()
		return false
	if not ghost_ok:
		battle.hud.toast(ghost_reason.to_upper(), Color(1, 0.4, 0.35))
		Audio.play("deny")
		cancel_place()
		return false
	var id := placing
	var p := ghost.global_position
	cancel_place()
	if not battle.resources.spend(cost(id)):
		return false
	var h := Hero.new()
	battle.add_child(h)
	h.setup(id, p, battle)
	h.rotation.y = atan2(-p.x, -p.z)
	deployed[id] = h
	battle.heroes.append(h)
	cooldown[id] = 0.0
	roster_changed.emit()
	select(h)
	return true

func cancel_place() -> void:
	placing = ""
	if ghost:
		ghost.queue_free()
		ghost = null
	battle.overlay.show_grid(false)

func select(h: Hero) -> void:
	if selected and is_instance_valid(selected):
		selected.set_selected(false)
	selected = h
	if h:
		h.set_selected(true)
	battle.hud.on_select(h)

func upgrade_cost(h: Hero) -> int:
	if h.field_level >= 3:
		return -1
	return HeroData.FIELD_COST[h.field_level]

func upgrade(h: Hero) -> void:
	var c := upgrade_cost(h)
	if c < 0 or not battle.resources.spend(c):
		Audio.play("deny")
		return
	h.field_level += 1
	h.max_hp *= 1.15
	h.hp = h.max_hp
	h.recompute()
	battle.vfx.shockwave(h.global_position, h.D["glow"], 4.0)
	battle.vfx.burst("energy", h.center(), h.D["glow"], 1.6)
	Audio.play("confirm")
	battle.hud.on_select(h)

func on_defeated(h: Hero) -> void:
	deployed.erase(h.id)
	cooldown[h.id] = 18.0
	if selected == h:
		select(null)
	roster_changed.emit()
