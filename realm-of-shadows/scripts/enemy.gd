extends CharacterBody3D
const FIRE := preload("res://scripts/fire.gd")
## Skeleton enemies (minion / rogue / warrior / mage, optional elite) and the
## boss "Varkhul, the Hollow King". Telegraphed attacks, blocking, poise,
## stagger, dodges, ranged casting and a three-phase boss pattern.

signal died(enemy)

const TYPES := {
	"minion": {
		"name": "Hollow Minion", "model": "Skeleton_Minion", "hp": 45.0, "speed": 3.3, "dmg": 9.0,
		"reach": 1.7, "cd": 1.5, "poise": 18.0, "xp": 12, "coins": Vector2i(2, 5),
		"right": "Skeleton_Blade",
		"attacks": [["1H_Melee_Attack_Slice_Diagonal", 0.42], ["1H_Melee_Attack_Chop", 0.45], ["1H_Melee_Attack_Slice_Horizontal", 0.4]],
		"idle": "Idle_Combat", "run": "Walking_D_Skeletons", "run_speed": 1.5,
	},
	"pyro": {
		"name": "Cinder Thrower", "model": "Skeleton_Rogue", "hp": 50.0, "speed": 3.2, "dmg": 12.0,
		"reach": 11.0, "cd": 2.6, "poise": 20.0, "xp": 20, "coins": Vector2i(3, 8),
		"ranged": true, "thrower": true, "torch": true,
		"attacks": [["Throw", 0.5]],
		"idle": "Idle_Combat", "run": "Running_C", "run_speed": 1.0,
	},
	"rogue": {
		"name": "Bone Stalker", "model": "Skeleton_Rogue", "hp": 60.0, "speed": 5.4, "dmg": 11.0,
		"reach": 1.9, "cd": 1.0, "poise": 26.0, "xp": 18, "coins": Vector2i(3, 7),
		"right": "Skeleton_Blade", "left": "Skeleton_Blade",
		"attacks": [["Dualwield_Melee_Attack_Slice", 0.4], ["Dualwield_Melee_Attack_Stab", 0.4], ["1H_Melee_Attack_Slice_Diagonal", 0.42]],
		"idle": "Idle_Combat", "run": "Running_C", "run_speed": 1.0,
	},
	"warrior": {
		"name": "Grave Warden", "model": "Skeleton_Warrior", "hp": 130.0, "speed": 2.7, "dmg": 20.0,
		"reach": 2.3, "cd": 2.1, "poise": 70.0, "xp": 30, "coins": Vector2i(6, 12),
		"right": "Skeleton_Axe", "left": "Skeleton_Shield_Large_A", "shield": true,
		"attacks": [["1H_Melee_Attack_Chop", 0.5], ["1H_Melee_Attack_Slice_Horizontal", 0.45], ["Block_Attack", 0.42]],
		"idle": "Idle_Combat", "run": "Walking_D_Skeletons", "run_speed": 1.25,
	},
	"mage": {
		"name": "Ash Seer", "model": "Skeleton_Mage", "hp": 52.0, "speed": 3.0, "dmg": 13.0,
		"reach": 14.0, "cd": 2.3, "poise": 18.0, "xp": 22, "coins": Vector2i(4, 9),
		"right": "Skeleton_Staff", "ranged": true,
		"attacks": [["Spellcast_Shoot", 0.45]],
		"idle": "Idle", "run": "Walking_B", "run_speed": 1.3,
	},
	"boss": {
		"name": "Varkhul, the Hollow King", "model": "Skeleton_Warrior", "hp": 900.0, "speed": 3.6, "dmg": 26.0,
		"reach": 3.6, "cd": 1.5, "poise": 260.0, "xp": 400, "coins": Vector2i(120, 160),
		"right": "Skeleton_Axe", "left": "Skeleton_Shield_Large_A", "shield": true,
		"attacks": [], "idle": "Idle_Combat", "run": "Running_C", "run_speed": 0.9,
	},
}

## Boss roster: one full boss per level, cycling. Each changes model, weapons,
## colours and which special moves it uses.
const BOSSES := {
	"colossus": {"name": "Oskar, the Bone Colossus", "title": "Warden of the {land}", "model": "Skeleton_Warrior",
		"right": "Skeleton_Axe", "left": "Skeleton_Shield_Large_A", "shield": true, "tint": Color(0.85, 0.75, 0.6), "aura": Color(1.0, 0.55, 0.2),
		"hp": 0.7, "speed": 3.2, "specials": ["leap", "spin", "summon"], "summon": "minion"},
	"lich": {"name": "Morwen, the Ash Lich", "title": "Keeper of the {land}", "model": "Skeleton_Mage",
		"right": "Skeleton_Staff", "tint": Color(0.7, 0.55, 0.9), "aura": Color(0.7, 0.3, 1.0),
		"hp": 0.75, "speed": 3.0, "specials": ["barrage", "nova", "blink", "summon"], "summon": "mage"},
	"varkhul": {"name": "Varkhul, the Hollow King", "title": "Lord of the {land}", "model": "Skeleton_Warrior",
		"right": "Skeleton_Axe", "left": "Skeleton_Shield_Large_A", "shield": true, "tint": Color(0.55, 0.5, 0.6), "aura": Color(1.0, 0.25, 0.1),
		"hp": 1.0, "speed": 3.6, "specials": ["leap", "spin", "summon"], "summon": "minion"},
	"stalker": {"name": "Sythe, the Night Stalker", "title": "Hunter of {land}", "model": "Skeleton_Rogue",
		"right": "Skeleton_Blade", "left": "Skeleton_Blade", "tint": Color(0.45, 0.5, 0.65), "aura": Color(0.3, 0.6, 1.0),
		"hp": 0.8, "speed": 5.2, "specials": ["blink", "spin", "summon"], "summon": "rogue"},
	"tyrant": {"name": "Gorrak, the Frost Tyrant", "title": "Ruler of {land}", "model": "Skeleton_Warrior",
		"right": "Skeleton_Axe", "left": "Skeleton_Shield_Large_A", "shield": true, "tint": Color(0.7, 0.85, 1.0), "aura": Color(0.5, 0.85, 1.0),
		"hp": 1.1, "speed": 3.4, "specials": ["leap", "nova", "spin", "summon"], "summon": "warrior"},
}
const BOSS_ORDER := ["colossus", "lich", "varkhul", "stalker", "tyrant"]

enum S { IDLE, CHASE, ATTACK, STAGGER, DODGE, DEAD, RETURN, SPECIAL, VULNERABLE, DORMANT }

var game: Node
var type := "minion"
var elite := false
var t: Dictionary
var display_name := ""
var alive := true
var max_hp := 45.0
var hp := 45.0
var dmg := 9.0
var speed := 3.0
var scale_factor := 1.0
var body_radius := 0.45
var state := S.IDLE
var home := Vector3.ZERO
var visual: Node3D
var model: Node3D
var ap: AnimationPlayer
var facing := 0.0
var cooldown := 1.0
var action_time := 0.0
var action_len := 0.0
var hit_frac := 0.5
var hit_done := false
var cur_attack := ""
var poise_dmg := 0.0
var block_streak := 0
var dodge_cd := 0.0
var dodge_dir := Vector3.ZERO
var bar_time := 0.0
var knock := Vector3.ZERO
var aggro := false
var _overlay: StandardMaterial3D
var _flash := 0.0
var _strafe := 1.0
var _strafe_t := 0.0
# boss
var is_boss := false
var phase := 1
var special := ""
var special_target := Vector3.ZERO
var special_tick := 0.0
var special_hits := 0
var summon_cd := 0.0
var leap_from := Vector3.ZERO
var shield_node: Node3D
var aura: OmniLight3D
var boss_id := ""
var boss_title := ""
var cine_hold := false
var finishing := false   # held still while the hero's finisher plays   # boss stays put during its intro cutscene
var slow_time := 0.0

func setup(kind: String, is_elite := false, variant := "") -> void:
	type = kind
	elite = is_elite
	t = TYPES[kind]
	is_boss = kind == "boss"
	if is_boss:
		boss_id = variant if BOSSES.has(variant) else "varkhul"
		var bc: Dictionary = BOSSES[boss_id]
		t = t.duplicate()
		for k in ["name", "model", "right", "shield"]:
			if bc.has(k):
				t[k] = bc[k]
		if bc.has("left"):
			t["left"] = bc["left"]
		else:
			t.erase("left")
		t["hp"] = t["hp"] * bc["hp"]
		t["speed"] = bc["speed"]
		boss_title = (bc["title"] as String).replace("{land}", Terrain.biome["name"])
	display_name = t["name"]
	max_hp = t["hp"]
	dmg = t["dmg"]
	speed = t["speed"]
	scale_factor = 1.0
	if elite:
		max_hp *= 2.4
		dmg *= 1.4
		scale_factor = 1.22
		display_name = "Elite " + display_name
	if is_boss:
		scale_factor = 2.5
		state = S.DORMANT
	hp = max_hp
	body_radius = 0.45 * scale_factor

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1 | 4
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.36 * scale_factor
	cap.height = 1.7 * scale_factor
	col.shape = cap
	col.position.y = 0.85 * scale_factor
	add_child(col)
	visual = Node3D.new()
	add_child(visual)
	model = load("res://assets/characters/%s.glb" % t["model"]).instantiate()
	visual.add_child(model)
	model.scale = Vector3.ONE * 0.78 * scale_factor
	ap = model.find_child("AnimationPlayer", true, false)
	for n in [t["idle"], t["run"], "Idle", "Walking_A", "Walking_B", "Running_A", "Running_B", "Running_C", "Walking_D_Skeletons", "Idle_Combat", "Unarmed_Idle", "2H_Melee_Attack_Spinning", "Idle_B", "Blocking"]:
		var a := ap.get_animation(n)
		if a:
			a.loop_mode = Animation.LOOP_LINEAR
	var skel: Skeleton3D = model.find_child("Skeleton3D", true, false)
	if t.has("right"):
		_attach(skel, "handslot.r", t["right"])
	if t.has("left"):
		shield_node = _attach(skel, "handslot.l", t["left"])
	if t.get("torch", false):
		_attach_torch(skel)
	_overlay = StandardMaterial3D.new()
	_overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_overlay.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_overlay.albedo_color = Color(1, 1, 1, 0)
	var tint := Color.WHITE
	var eye := Color(0, 0, 0, 0)
	if elite:
		tint = Color(1.0, 0.55, 0.5)
		eye = Color(1.0, 0.25, 0.1)
	if type == "mage":
		eye = Color(0.75, 0.35, 1.0)
	if type == "pyro":
		eye = Color(1.0, 0.5, 0.1)
		if not elite:
			tint = Color(1.0, 0.78, 0.62)
	if is_boss:
		tint = BOSSES[boss_id]["tint"]
		eye = BOSSES[boss_id]["aura"]
	# every skeleton's eyes glow (soft for rank and file, hot for elites, mages and bosses)
	_eye_base = 6.0 if eye.a > 0.0 else 2.2
	if eye.a <= 0.0:
		eye = Color(1.0, 0.78, 0.42)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		mi.material_overlay = _overlay
		if mi.name.ends_with("Eyes"):
			if _eye_mat == null:
				_eye_mat = Fx.glow_material(eye, _eye_base)
			mi.material_override = _eye_mat
	# stylized shading, rim light and ink outline (weapons and shields included)
	Toon.apply(model, "boss" if is_boss else "enemy", tint)
	Toon.add_blob(self, 0.5 * scale_factor)
	head_look = load("res://scripts/head_look.gd").new()
	head_look.max_yaw = deg_to_rad(55.0)
	var sk_for_look: Skeleton3D = model.find_child("Skeleton3D", true, false)
	if sk_for_look:
		sk_for_look.add_child(head_look)
	if is_boss:
		aura = OmniLight3D.new()
		aura.light_color = BOSSES[boss_id]["aura"]
		aura.light_energy = 1.6
		aura.omni_range = 7.0
		aura.position.y = 2.4
		add_child(aura)
		var p := Fx.trail_particles(BOSSES[boss_id]["aura"])
		p.amount = 40
		p.lifetime = 1.2
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		p.emission_sphere_radius = 1.2
		p.gravity = Vector3(0, 1.5, 0)
		p.position.y = 2.0
		add_child(p)
		p.emitting = true
		_anim("Skeleton_Inactive_Standing_Pose", 0.0)
	else:
		_anim(t["idle"], 0.0)
		ap.seek(randf() * 1.5, true)
	facing = randf() * TAU
	visual.rotation.y = facing
	cooldown = randf_range(0.6, 1.4)
	_strafe = 1.0 if randf() < 0.5 else -1.0

## A burning torch in the right hand (Cinder Throwers).
func _attach_torch(skel: Skeleton3D) -> void:
	if skel == null or skel.find_bone("handslot.r") < 0:
		return
	var ba := BoneAttachment3D.new()
	ba.bone_name = "handslot.r"
	skel.add_child(ba)
	var stick := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.06
	cm.bottom_radius = 0.045
	cm.height = 0.7
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.32, 0.2, 0.12)
	cm.material = m
	stick.mesh = cm
	stick.position.y = 0.2
	ba.add_child(stick)
	var f: Node3D = FIRE.new().setup(0.75, true, 1.6)
	f.position.y = 0.52
	ba.add_child(f)

func _attach(skel: Skeleton3D, bone: String, item: String) -> Node3D:
	if skel == null or skel.find_bone(bone) < 0:
		return null
	var ba := BoneAttachment3D.new()
	ba.bone_name = bone
	skel.add_child(ba)
	var n: Node3D = load("res://assets/weapons/%s.gltf" % item).instantiate()
	ba.add_child(n)
	return n

## Each type's own gait (a shamble, a stalk) is used while it moves slowly; faster than
## that clip can stride, it breaks into this run. Both are rate-matched in _sync_locomotion.
const FAST_CLIP := {"Walking_D_Skeletons": "Running_C", "Walking_B": "Running_B", "Walking_A": "Running_A"}

var head_look: SkeletonModifier3D
var _eye_mat: StandardMaterial3D
var _eye_base := 2.2
var _eye_flare := 0.0
var _eye_t := randf() * 10.0

## Head tracks the hero once roused; eyes pulse slowly and flare when an attack winds up.
func _update_eyes(delta: float, p: Node3D, dist: float) -> void:
	if head_look:
		head_look.has_target = state != S.DEAD and state != S.DORMANT and (aggro or dist < 12.0) and dist < 18.0
		head_look.target = p.global_position + Vector3(0, 1.0, 0)
	if _eye_mat:
		_eye_t += delta
		_eye_flare = max(0.0, _eye_flare - delta * 2.2)
		_eye_mat.emission_energy_multiplier = _eye_base * (0.85 + 0.15 * sin(_eye_t * 2.6)) + _eye_flare * 14.0

func _anim(n: String, blend := 0.15, spd := 1.0, restart := false) -> void:
	if not ap.has_animation(n):
		n = "Idle"
	# already in this gait's faster run: keep it (speed is set from velocity after moving)
	if not restart and n == t["run"] and ap.current_animation == FAST_CLIP.get(n, n):
		return
	if ap.current_animation == n and not restart:
		ap.speed_scale = spd
		return
	ap.play(n, blend)
	ap.speed_scale = spd
	if restart:
		ap.seek(0.0, true)

func _len(n: String) -> float:
	return ap.get_animation(n).length if ap.has_animation(n) else 1.0

func _face(dir: Vector3, delta: float, rate := 8.0) -> void:
	dir.y = 0
	if dir.length_squared() < 0.0001:
		return
	facing = lerp_angle(facing, atan2(dir.x, dir.z), min(1.0, delta * rate))
	visual.rotation.y = facing

func forward() -> Vector3:
	return Vector3(sin(facing), 0, cos(facing))

# ---------------- loop ----------------

func _physics_process(delta: float) -> void:
	bar_time -= delta
	if _flash > 0.0:
		_flash -= delta
		_overlay.albedo_color.a = clamp(_flash * 3.0, 0.0, 0.32)
	if state == S.DEAD or finishing:
		return
	var p: Node3D = game.player
	var to_p := p.global_position - global_position
	to_p.y = 0
	var dist := to_p.length()
	if dist > 42.0 and not is_boss:
		return
	_update_eyes(delta, p, dist)
	var tick := delta
	if slow_time > 0.0:
		slow_time -= delta
		tick *= 0.35
		ap.speed_scale = min(ap.speed_scale, 0.4)
	cooldown -= tick
	dodge_cd -= tick
	summon_cd -= tick
	var move := Vector3.ZERO

	match state:
		S.DORMANT:
			pass
		S.IDLE:
			_anim(t["idle"], 0.25)
			var detect := 16.0 if type == "mage" else 12.0
			if p.alive and (dist < detect or aggro):
				_set_aggro()
		S.RETURN:
			var to_home := home - global_position
			to_home.y = 0
			if to_home.length() < 1.0:
				state = S.IDLE
				hp = max_hp
			else:
				move = to_home.normalized() * speed
				_face(move, delta)
				_anim(t["run"], 0.2, t["run_speed"])
			if dist < 9.0 and p.alive:
				state = S.CHASE
		S.CHASE:
			if not p.alive:
				state = S.RETURN
			elif not is_boss and global_position.distance_to(home) > 34.0 and dist > 10.0:
				state = S.RETURN
			else:
				move = _chase(delta, to_p, dist)
		S.ATTACK:
			_attack_update(delta, to_p, dist)
		S.STAGGER:
			action_time -= delta
			if action_time <= 0.0:
				state = S.CHASE
				cooldown = max(cooldown, 0.4)
		S.DODGE:
			action_time -= delta
			move = dodge_dir * 7.0 * clamp(action_time * 2.5, 0.0, 1.0)
			if action_time <= 0.0:
				state = S.CHASE
		S.SPECIAL:
			move = _special_update(delta, to_p, dist)
		S.VULNERABLE:
			action_time -= delta
			if action_time <= 0.0:
				state = S.CHASE
				cooldown = 0.6

	if not is_boss:
		for o in game.enemies:
			if o == self or not o.alive:
				continue
			var d: Vector3 = global_position - o.global_position
			d.y = 0
			var l := d.length()
			var min_d: float = body_radius + o.body_radius + 0.3
			if l < min_d and l > 0.001:
				move += d / l * (min_d - l) * 4.0
	if dist < body_radius + 0.5 and p.alive:
		move -= to_p.normalized() * 2.0

	if slow_time > 0.0:
		move *= 0.35
	knock = knock.move_toward(Vector3.ZERO, delta * 18.0)
	velocity.x = move.x + knock.x
	velocity.z = move.z + knock.z
	if is_on_floor():
		velocity.y = -0.5
	else:
		velocity.y -= 20.0 * delta
	if special != "leap":
		move_and_slide()
	_sync_locomotion()
	if global_position.y < -20:
		global_position = home

func _sync_locomotion() -> void:
	if (state != S.CHASE and state != S.RETURN) or slow_time > 0.0:
		return
	var walk: String = t["run"]
	var fast: String = FAST_CLIP.get(walk, walk)
	if not ap.has_animation(fast):
		fast = walk
	var cur := ap.current_animation
	if cur != walk and cur != fast:
		return
	var hv := Vector2(velocity.x - knock.x, velocity.z - knock.z).length()
	var ms := 0.78 * scale_factor
	var clip := walk
	var walk_ref: float = Locomotion.CLIP_SPEED.get(walk, 0.0) * ms
	# hysteresis: break into a run above 1.9x the gait's stride, drop back below 1.5x
	var limit := 1.5 if cur == fast and fast != walk else 1.9
	if fast != walk and walk_ref > 0.0 and hv / walk_ref > limit:
		clip = fast
	if clip != cur:
		ap.play(clip, 0.2)
	ap.speed_scale = Locomotion.rate(clip, hv, ms, 0.55, 1.9)

func _set_aggro() -> void:
	if state == S.DEAD or state == S.DORMANT:
		return
	if not aggro:
		aggro = true
		for o in game.enemies:
			if o != self and o.alive and not o.aggro and o.global_position.distance_to(global_position) < 9.0 and o.state == S.IDLE:
				o.aggro = true
	state = S.CHASE

func _chase(delta: float, to_p: Vector3, dist: float) -> Vector3:
	var dirn := to_p.normalized()
	_face(dirn, delta, 7.0)
	var reach: float = t["reach"]
	if is_boss:
		return _boss_think(delta, to_p, dist)
	if t.get("ranged", false):
		var want := Vector3.ZERO
		if dist > 12.0:
			want = dirn * speed
		elif dist < 6.5:
			want = -dirn * speed * 0.9
		else:
			_strafe_t -= delta
			if _strafe_t <= 0.0:
				_strafe_t = randf_range(1.2, 2.4)
				_strafe *= -1.0
			want = dirn.cross(Vector3.UP) * _strafe * speed * 0.5
		if want.length() > 0.1:
			_anim(t["run"], 0.2, t["run_speed"])
		else:
			_anim(t["idle"], 0.2)
		if cooldown <= 0.0 and dist < 16.0:
			_start_attack()
		return want
	# rogues dodge the player's swings
	if type == "rogue" and dodge_cd <= 0.0 and dist < 3.2 and game.player.state == 1 and randf() < 0.5:
		_dodge(dirn.cross(Vector3.UP) * (1.0 if randf() < 0.5 else -1.0))
		return Vector3.ZERO
	if dist <= reach * 0.9:
		_anim(t["idle"], 0.2)
		if cooldown <= 0.0:
			_start_attack()
		return Vector3.ZERO
	var spd := speed
	if dist < 5.0 and cooldown > 0.6:
		# circle at a menacing distance while waiting for the opening
		_strafe_t -= delta
		if _strafe_t <= 0.0:
			_strafe_t = randf_range(1.0, 2.0)
			_strafe *= -1.0
		_anim(t["run"], 0.2, t["run_speed"] * 0.7)
		return (dirn.cross(Vector3.UP) * _strafe * 0.6 + dirn * 0.15) * spd
	_anim(t["run"], 0.2, t["run_speed"])
	return dirn * spd

func _dodge(dir: Vector3) -> void:
	dodge_dir = dir.normalized()
	dodge_cd = 2.5
	state = S.DODGE
	action_time = 0.42
	var local := dodge_dir.rotated(Vector3.UP, -facing)
	_anim("Dodge_Left" if local.x > 0 else "Dodge_Right", 0.05, 1.5, true)

func _start_attack(name_override := "", frac := -1.0, spd := 0.9) -> void:
	var atk: Array = t["attacks"].pick_random() if name_override == "" else [name_override, frac]
	cur_attack = atk[0]
	hit_frac = atk[1]
	action_len = _len(cur_attack) / spd
	action_time = 0.0
	hit_done = false
	state = S.ATTACK
	_anim(cur_attack, 0.1, spd, true)
	_eye_flare = 1.0
	# telegraph glint so mobile players can read the attack
	var glint_pos := global_position + Vector3(0, 1.6 * scale_factor, 0) + forward() * 0.4 * scale_factor
	Fx.sparks(glint_pos, Color(1.0, 0.35, 0.2) if not t.get("ranged", false) else Color(0.8, 0.4, 1.0), 10, 1.5, 0.35 * scale_factor)

func _attack_update(delta: float, to_p: Vector3, dist: float) -> void:
	action_time += delta
	var f := action_time / action_len
	if f < hit_frac * 0.8:
		_face(to_p, delta, 5.0)
	if not hit_done and f >= hit_frac:
		hit_done = true
		if t.get("thrower", false):
			_throw_fire()
		elif t.get("ranged", false):
			_cast_bolt()
		else:
			_melee_hit(t["reach"] + 0.4 * scale_factor, 80.0, dmg, false)
	if f >= 1.0:
		state = S.CHASE
		cooldown = t["cd"] * randf_range(0.8, 1.3)
		if is_boss:
			cooldown = (1.4 if phase == 1 else 1.0 if phase == 2 else 0.7) * randf_range(0.8, 1.2)

func _melee_hit(reach: float, arc: float, amount: float, unblockable: bool) -> void:
	var p: Node3D = game.player
	var to := p.global_position - global_position
	to.y = 0
	if to.length() > reach:
		return
	if arc < 360.0 and rad_to_deg(forward().angle_to(to.normalized())) > arc * 0.5:
		return
	p.take_damage(amount, global_position, self, unblockable)

## Cinder Thrower: a fireball lobbed in an arc at where the hero is heading; it bursts on
## the ground and leaves a patch of fire that burns anyone standing in it.
func _throw_fire() -> void:
	var p: Node3D = game.player
	var from := global_position + Vector3(0, 1.7 * scale_factor, 0) + forward() * 0.5
	var target: Vector3 = p.global_position + p.velocity * 0.45
	target.y = p.global_position.y
	var ball := Node3D.new()
	game.add_child(ball)
	ball.global_position = from
	var core := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.17
	sm.height = 0.34
	var cm := StandardMaterial3D.new()
	cm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	cm.albedo_color = Color(1.0, 0.75, 0.3)
	cm.emission_enabled = true
	cm.emission = Color(1.0, 0.45, 0.1)
	cm.emission_energy_multiplier = 4.0
	sm.material = cm
	core.mesh = sm
	ball.add_child(core)
	var fl: Node3D = FIRE.new().setup(0.5, true, 1.6)
	fl.position.y = -0.15
	ball.add_child(fl)
	var dur: float = clamp(from.distance_to(target) / 10.0, 0.55, 1.15)
	var dmg_now := dmg
	var tw := ball.create_tween()
	tw.tween_method(func(k: float): ball.global_position = from.lerp(target, k) + Vector3(0, sin(k * PI) * 2.4, 0), 0.0, 1.0, dur)
	tw.tween_callback(func():
		ball.queue_free()
		_fire_burst(game, target, dmg_now))
	Sfx.play("swing")

static func _fire_burst(g: Node, at: Vector3, amount: float) -> void:
	Fx.quake(at, 1.7, Color(1.0, 0.5, 0.15), 0.45)
	Fx.sparks(at + Vector3(0, 0.3, 0), Color(1.0, 0.55, 0.15), 22, 5.0, 0.2)
	Fx.light_flash(at + Vector3(0, 1.0, 0), Color(1.0, 0.5, 0.15), 4.0, 0.25, 7.0)
	Sfx.play("hit_heavy")
	var p: Node3D = g.player
	if p.alive and p.global_position.distance_to(at) < 1.8:
		p.take_damage(amount, at, null)
	# the ground keeps burning for a few seconds
	var patch: Node3D = FIRE.new().setup(0.75, true, 1.8)
	g.add_child(patch)
	patch.global_position = at
	for i in 6:
		g.get_tree().create_timer(0.5 + i * 0.5).timeout.connect(func():
			if is_instance_valid(p) and p.alive and p.global_position.distance_to(at) < 1.3:
				p.take_damage(amount * 0.25, at, null, true))
	var fade := patch.create_tween()
	fade.tween_interval(3.2)
	fade.tween_property(patch, "scale", Vector3(0.05, 0.05, 0.05), 0.6)
	fade.tween_callback(patch.queue_free)

func _cast_bolt(spread := 0.0, col := Color(0.75, 0.3, 1.0)) -> void:
	var b: Node3D = load("res://scripts/projectile.gd").new()
	game.add_child(b)
	b.game = game
	b.from_player = false
	b.setup(col, 0.2 if not is_boss else 0.3)
	b.damage = dmg
	b.radius = 0.7
	b.life = 3.0
	b.global_position = global_position + Vector3(0, 1.5 * scale_factor, 0) + forward() * 0.7
	var aim: Vector3 = game.player.global_position + Vector3(0, 1.0, 0) + game.player.velocity * 0.35
	b.velocity = (aim - b.global_position).normalized().rotated(Vector3.UP, spread) * 12.0
	Sfx.play("magic")

# ---------------- damage ----------------

func take_damage(amount: float, src: Vector3, heavy := false, poise := 0.0, crit := false) -> String:
	if not alive or state == S.DORMANT:
		return "none"
	if finishing and not game.finisher_striking:
		return "none"   # held for the finisher: only its scripted blows land
	_set_aggro()
	bar_time = 4.0
	var to_src := src - global_position
	to_src.y = 0
	var front := forward().dot(to_src.normalized()) > 0.35
	var behind := forward().dot(to_src.normalized()) < -0.35
	var shielded: bool = t.get("shield", false) and shield_node != null and shield_node.visible
	if shielded and front and not heavy and state in [S.CHASE, S.IDLE] and randf() < (0.4 if is_boss else 0.75):
		block_streak += 1
		_anim("Block_Hit", 0.05, 1.4, true)
		Fx.sparks(global_position + Vector3(0, 1.2 * scale_factor, 0) + forward() * 0.5, Color(1, 0.85, 0.5), 14, 4.0, 0.16)
		Fx.number(global_position + Vector3(0, 2.2 * scale_factor, 0), "BLOCKED", Color(0.8, 0.8, 0.8))
		Sfx.play("block")
		if block_streak >= 3 and not is_boss:
			block_streak = 0
			_start_attack("Block_Attack", 0.4, 1.2)
		return "blocked"
	if shielded and front and heavy and not is_boss and poise > 25.0:
		Fx.number(global_position + Vector3(0, 2.3 * scale_factor, 0), "GUARD BREAK", Color(1, 0.75, 0.3), true)
		stagger(1.3)
	block_streak = 0
	if is_boss and behind:
		amount *= 1.5
		Fx.number(global_position + Vector3(0, 3.2 * scale_factor * 0.5 + 1.8, 0), "BACKSTAB", Color(1, 0.9, 0.4))
	if state == S.VULNERABLE:
		amount *= 2.0
		crit = true
	# a blow that would end this enemy hands over to a cinematic finisher instead
	if not finishing and hp - amount <= (max_hp * 0.1 if is_boss else 0.0) and game.wants_finisher(self):
		amount = max(0.0, hp - max(1.0, max_hp * 0.04))
		finishing = true
		game.start_finisher.call_deferred(self)
	hp -= amount
	_flash = 0.12
	var col := Color(1, 0.95, 0.85) if not crit else Color(1.0, 0.75, 0.2)
	Fx.number(global_position + Vector3(0, 1.9 * scale_factor, 0), str(int(round(amount))) + ("!" if crit else ""), col, crit or heavy)
	Fx.sparks(global_position + Vector3(0, 1.0 * scale_factor, 0) + to_src.normalized() * 0.3, Color(1.0, 0.85, 0.6), 12 if heavy else 8, 4.0, 0.14)
	Sfx.play("hit_heavy" if heavy else "hit")
	if hp <= 0.0:
		_die()
		return "killed"
	if is_boss:
		_boss_check_phase()
	poise_dmg += poise
	var threshold: float = t["poise"] * (1.6 if elite else 1.0)
	if poise_dmg >= threshold and state != S.SPECIAL:
		poise_dmg = 0.0
		stagger(0.55 if not is_boss else 1.1)
	elif not is_boss and state in [S.CHASE, S.IDLE] and type != "warrior":
		_anim("Hit_A" if randf() < 0.5 else "Hit_B", 0.05, 1.6, true)
	return "hit"

func stagger(duration: float) -> void:
	if not alive or state == S.DORMANT:
		return
	if is_boss:
		if state == S.SPECIAL:
			return
		duration = min(duration, 0.9)
	state = S.STAGGER
	action_time = duration
	special = ""
	_anim("Hit_B", 0.05, 1.0 if duration > 1.0 else 1.5, true)

func slow(duration: float) -> void:
	slow_time = max(slow_time, duration * (0.5 if is_boss else 1.0))
	_overlay.albedo_color = Color(0.5, 0.85, 1.0, 0.0)

func knockback(v: Vector3) -> void:
	if is_boss:
		return
	knock = Vector3(v.x, 0, v.z)

func _die() -> void:
	if head_look:
		head_look.has_target = false
	if _eye_mat:
		var tw_eye := create_tween()
		tw_eye.tween_property(_eye_mat, "emission_energy_multiplier", 0.0, 0.8)
	alive = false
	hp = 0.0
	state = S.DEAD
	collision_layer = 0
	_anim("Death_C_Skeletons" if ap.has_animation("Death_C_Skeletons") else "Death_A", 0.08, 1.0, true)
	Sfx.play("death")
	Fx.sparks(global_position + Vector3(0, 1.0 * scale_factor, 0), Color(0.8, 0.85, 1.0), 18, 3.0, 0.2)
	Fx.stars(global_position + Vector3(0, 1.0 * scale_factor, 0), 30 if is_boss else 8, 9.0 if is_boss else 6.0, 0.7 if is_boss else 0.42)
	Fx.star_pop(global_position + Vector3(0, 1.2 * scale_factor, 0), Color(1.8, 1.6, 0.5), 3.0 if is_boss else 1.3)
	died.emit(self)
	# once the body has fallen, a rift opens exactly under it and swallows it straight down,
	# then closes
	var lie := 1.1 if not is_boss else 4.0
	var sink := 0.8 if not is_boss else 1.6
	var tw := create_tween()
	tw.tween_interval(lie)
	tw.tween_callback(func():
		var at := lying_center()
		var rad := 1.0 * scale_factor + 0.25
		var col := Color(0.62, 0.22, 1.0) if not is_boss else Color(1.0, 0.3, 0.12)
		Fx.ground_portal(at, rad, col, sink + 0.15)
		Sfx.play("magic"))
	tw.tween_interval(0.4)
	tw.tween_property(self, "global_position", global_position - Vector3(0, 2.2 * scale_factor, 0), sink).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(queue_free)

# ---------------- boss ----------------

## Where the model's body actually stands (centre of its meshes), which can differ from the
## node origin when a model's pivot is off-centre.
func body_center() -> Vector3:
	var box := AABB()
	var first := true
	for n in visual.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var b: AABB = mi.global_transform * mi.get_aabb()
		if first:
			box = b
			first = false
		else:
			box = box.merge(b)
	if first:
		return visual.global_position
	var c := box.get_center()
	return Vector3(c.x, visual.global_position.y, c.z)

## Where the fallen body actually lies: the middle of the torso (hips to chest) from the
## animated skeleton, at the height of the floor the enemy stood on.
func lying_center() -> Vector3:
	var sk: Skeleton3D = model.find_child("Skeleton3D", true, false) if model else null
	var c := body_center()
	if sk:
		var pts: Array[Vector3] = []
		for b in ["hips", "spine", "chest", "head"]:
			var i := sk.find_bone(b)
			if i >= 0:
				pts.append(sk.global_transform * sk.get_bone_global_pose(i).origin)
		if not pts.is_empty():
			var sum := Vector3.ZERO
			for q in pts:
				sum += q
			c = sum / pts.size()
	return Vector3(c.x, global_position.y, c.z)

## Boss entrance: a big rift tears open and the boss rises up out of it.
func rise_from_portal(time := 1.8) -> void:
	visual.visible = true
	if aura:
		aura.visible = true
	var base_y := visual.position.y
	visual.position.y = base_y - 5.0 * scale_factor
	var tw := create_tween()
	tw.tween_property(visual, "position:y", base_y, time).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func wake() -> void:
	state = S.SPECIAL
	special = "awaken"
	special_tick = 0.0
	_anim("Skeletons_Awaken_Standing", 0.1, 0.8, true)

func _boss_check_phase() -> void:
	var r := hp / max_hp
	if phase == 1 and r < 0.66:
		phase = 2
		game.on_boss_phase(2)
		_begin_special("summon")
	elif phase == 2 and r < 0.33:
		phase = 3
		speed = 4.4
		aura.light_energy = 3.5
		if shield_node:
			shield_node.visible = false
		game.on_boss_phase(3)
		_begin_special("enrage")

func _boss_think(_delta: float, _to_p: Vector3, dist: float) -> Vector3:
	var dirn := _to_p.normalized()
	if cooldown > 0.0:
		if dist > 4.0:
			_anim(t["run"], 0.2, t["run_speed"])
			return dirn * speed * 0.8
		_anim(t["idle"], 0.2)
		return Vector3.ZERO
	var r := randf()
	var sp: Array = BOSSES[boss_id]["specials"]
	if phase >= 2 and sp.has("summon") and summon_cd <= 0.0 and r < 0.15:
		_begin_special("summon")
		return Vector3.ZERO
	if phase >= 3 and sp.has("spin") and r < 0.32:
		_begin_special("spin")
		return Vector3.ZERO
	if sp.has("barrage") and (dist > 6.0 or r < 0.25) and r < (0.55 if phase == 1 else 0.7):
		_begin_special("barrage")
		return Vector3.ZERO
	if sp.has("nova") and dist < 6.0 and r < 0.35:
		_begin_special("nova")
		return Vector3.ZERO
	if sp.has("blink") and phase >= 2 and r < 0.3:
		_begin_special("blink")
		return Vector3.ZERO
	if sp.has("leap") and phase >= 2 and (dist > 7.0 or r < 0.3):
		_begin_special("leap")
		return Vector3.ZERO
	if dist > t["reach"]:
		_anim(t["run"], 0.2, t["run_speed"])
		return dirn * speed
	var choice := randi() % 3
	match choice:
		0:
			_start_attack("1H_Melee_Attack_Chop", 0.5, 0.85 if phase == 1 else 1.0)
		1:
			_start_attack("1H_Melee_Attack_Slice_Horizontal", 0.45, 0.85 if phase == 1 else 1.05)
		2:
			_start_attack("2H_Melee_Attack_Stab", 0.48, 0.9)
	return Vector3.ZERO

func _begin_special(kind: String) -> void:
	state = S.SPECIAL
	special = kind
	special_tick = 0.0
	special_hits = 0
	match kind:
		"summon":
			summon_cd = 22.0
			_anim("Spellcast_Summon", 0.1, 1.0, true)
			Sfx.play("roar")
			Fx.ring(global_position, 6.0, 1.0, Color(0.8, 0.3, 1.0, 0.8))
		"enrage":
			_anim("Taunt", 0.1, 0.9, true)
			Sfx.play("roar")
			Fx.shockwave(global_position, 9.0, Color(1.0, 0.3, 0.1))
			Fx.shake(1.2, 0.8)
		"leap":
			special_target = game.player.global_position
			leap_from = global_position
			_anim("1H_Melee_Attack_Jump_Chop", 0.1, 0.8, true)
			Fx.ring(special_target, 3.6, 0.95, Color(1, 0.15, 0.1, 0.9))
		"spin":
			_anim("2H_Melee_Attack_Spinning", 0.1, 1.1, true)
			Fx.ring(global_position, 3.4, 0.5, Color(1, 0.3, 0.1, 0.8))
		"barrage":
			_anim("Spellcast_Long" if ap.has_animation("Spellcast_Long") else "Spellcast_Shoot", 0.1, 1.0, true)
			Fx.sparks(global_position + Vector3(0, 2.5 * scale_factor * 0.6, 0), BOSSES[boss_id]["aura"], 20, 2.0, 0.4)
		"nova":
			_anim("Spellcast_Raise" if ap.has_animation("Spellcast_Raise") else "Taunt", 0.1, 0.9, true)
			Fx.ring(global_position, 5.5, 1.1, Color(BOSSES[boss_id]["aura"], 0.85))
		"blink":
			_anim("Dodge_Backward" if ap.has_animation("Dodge_Backward") else "Idle_B", 0.05, 1.4, true)

func _special_update(delta: float, to_p: Vector3, _dist: float) -> Vector3:
	special_tick += delta
	match special:
		"awaken":
			if cine_hold:
				# the boss holds its ground and faces the hero while its intro plays
				if special_tick > 2.6 and special_tick - delta <= 2.6:
					_anim("Idle_B" if ap.has_animation("Idle_B") else "Idle_A", 0.3, 0.7, true)
				_face(to_p, delta, 3.0)
				return Vector3.ZERO
			if special_tick > 2.6:
				special = ""
				state = S.CHASE
				cooldown = 1.0
				aggro = true
				_anim("Taunt", 0.15, 1.0, true)
			return Vector3.ZERO
		"summon":
			if special_tick > 0.9 and special_hits == 0:
				special_hits = 1
				var kind: String = BOSSES[boss_id].get("summon", "minion")
				var n := 3 if kind == "minion" else 2
				for i in n:
					var a := TAU * i / n + randf()
					var pos := global_position + Vector3(cos(a), 0, sin(a)) * 4.0
					game.spawn_enemy(kind, pos, false, true)
			if special_tick > 2.0:
				state = S.CHASE
				cooldown = 0.6
			return Vector3.ZERO
		"enrage":
			if special_tick > 2.0:
				state = S.CHASE
				cooldown = 0.3
			return Vector3.ZERO
		"leap":
			var dur := 0.95
			var k: float = clamp(special_tick / dur, 0.0, 1.0)
			var pos := leap_from.lerp(special_target, smoothstep(0.0, 1.0, k))
			pos.y = Terrain.height(pos.x, pos.z) + sin(k * PI) * 5.0
			global_position = pos
			_face(special_target - leap_from, delta, 10.0)
			if k >= 1.0 and special_hits == 0:
				special_hits = 1
				Fx.quake(global_position, 4.6, Color(1.0, 0.45, 0.2), 1.2)
				Fx.sparks(global_position + Vector3(0, 0.3, 0), Color(1.0, 0.6, 0.3), 36, 8.0, 0.3)
				Sfx.play("slam")
				_melee_hit(3.8, 360.0, dmg * 1.35, false)
			if special_tick > dur + 0.8:
				special = ""
				state = S.CHASE
				cooldown = 0.8
			return Vector3.ZERO
		"barrage":
			var shots := 3 if phase == 1 else (5 if phase == 2 else 7)
			if special_tick >= 0.55 + special_hits * 0.28 and special_hits < shots:
				special_hits += 1
				_face(to_p, 1.0, 30.0)
				var spread := (special_hits - (shots + 1) * 0.5) * 0.16
				_cast_bolt(spread, BOSSES[boss_id]["aura"])
			if special_tick > 0.7 + shots * 0.28:
				special = ""
				state = S.CHASE
				cooldown = 1.0
			return Vector3.ZERO
		"nova":
			if special_tick > 1.1 and special_hits == 0:
				special_hits = 1
				Fx.shockwave(global_position, 5.5, BOSSES[boss_id]["aura"])
				Fx.shake(1.0, 0.4)
				Sfx.play("frost" if boss_id == "tyrant" else "nova")
				_melee_hit(5.5, 360.0, dmg * 1.1, false)
			if special_tick > 1.9:
				special = ""
				state = S.VULNERABLE if phase < 3 else S.CHASE
				action_time = 1.4
				cooldown = 0.6
			return Vector3.ZERO
		"blink":
			if special_tick > 0.25 and special_hits == 0:
				special_hits = 1
				var pp: Vector3 = game.player.global_position
				var behind: Vector3 = -game.player.forward() * 2.6
				Fx.sparks(global_position + Vector3(0, 1.5, 0), BOSSES[boss_id]["aura"], 30, 4.0, 0.3)
				var dest := pp + behind
				dest.y = Terrain.height(dest.x, dest.z) + 0.2
				global_position = dest
				Fx.sparks(global_position + Vector3(0, 1.5, 0), BOSSES[boss_id]["aura"], 30, 4.0, 0.3)
				Sfx.play("dodge")
			if special_tick > 0.45:
				special = ""
				_face(game.player.global_position - global_position, 1.0, 30.0)
				_start_attack("1H_Melee_Attack_Slice_Diagonal" if ap.has_animation("1H_Melee_Attack_Slice_Diagonal") else "1H_Melee_Attack_Chop", 0.45, 1.1)
			return Vector3.ZERO
		"spin":
			if special_tick >= 0.35 * (special_hits + 1) and special_tick < 2.8:
				special_hits += 1
				Fx.slash(global_position + Vector3(0, 1.6, 0), facing + special_hits * 2.3, 3.6, 0.0, Color(1, 0.35, 0.15))
				Sfx.play("swing_heavy")
				_melee_hit(3.5, 360.0, dmg * 0.55, false)
			if special_tick >= 2.8:
				special = ""
				state = S.VULNERABLE
				action_time = 2.5
				_anim("Idle_B", 0.2, 0.5, true)
				Fx.number(global_position + Vector3(0, 5.0, 0), "VULNERABLE!", Color(1.0, 0.85, 0.3), true)
				return Vector3.ZERO
			return to_p.normalized() * 3.2
	state = S.CHASE
	return Vector3.ZERO
