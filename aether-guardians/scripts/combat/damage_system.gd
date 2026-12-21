class_name DamageSystem
extends RefCounted
## DamageSystem: single, area and line damage; armour; crits; damage numbers; ult charge + XP attribution.

var battle

func _init(b) -> void:
	battle = b

func deal(target, amount: float, source = null, kind := "normal") -> float:
	if target == null or not is_instance_valid(target) or not target.alive:
		return 0.0
	var crit := false
	if source != null and randf() < 0.1:
		amount *= 1.6
		crit = true
	var done: float = target.take_damage(amount, source, kind)
	if done <= 0.0:
		return 0.0
	if source != null and is_instance_valid(source) and source is Hero:
		source.damage_done += done
		source.ult_charge = min(1.0, source.ult_charge + done / float(source.D["ult"]["charge"]) * source.charge_mult)
		if not target.alive:
			source.kills += 1
	if bool(Save.setting("damage_numbers")):
		var col := Color(1, 1, 1)
		match kind:
			"lightning": col = Color(0.6, 0.95, 1.0)
			"web": col = Color(1.0, 0.6, 0.7)
			"beam": col = Color(0.6, 1.0, 0.7)
			"missile", "blast", "splash": col = Color(1.0, 0.7, 0.35)
		if crit:
			col = Color(1.0, 0.85, 0.2)
		battle.overlay.add_number(target.center() + Vector3(randf_range(-0.4, 0.4), 0.6, 0), done, col, crit)
	if kind in ["bolt", "bolt_small", "disc", "missile"]:
		Audio.play_at("hit_metal" if target.faction == "null" else "hit_flesh", target.global_position, -10.0, 1.0, 0.06)
	return done

func area(pos: Vector3, radius: float, amount: float, source = null, kind := "normal", exclude = null) -> int:
	var n := 0
	for e in battle.enemies.duplicate():
		if e == exclude or not e.alive:
			continue
		var d := Vector2(e.global_position.x - pos.x, e.global_position.z - pos.z).length()
		var vy: float = abs(e.center().y - pos.y)
		if d <= radius + (0.6 if not e.boss else 2.0) and (not e.air or vy < radius + 4.0):
			deal(e, amount * (1.0 if d < radius * 0.5 else 0.7), source, kind)
			n += 1
	battle.city.blast_props(pos, radius * 0.6)
	return n

func on_line(a: Vector3, b: Vector3, width: float) -> Array:
	var out := []
	var a2 := Vector2(a.x, a.z)
	var b2 := Vector2(b.x, b.z)
	var ab := b2 - a2
	var L := ab.length()
	if L < 0.01:
		return out
	var dir := ab / L
	var pairs := []
	for e in battle.enemies:
		if not e.alive:
			continue
		var p := Vector2(e.global_position.x, e.global_position.z) - a2
		var t := p.dot(dir)
		if t < 0.0 or t > L:
			continue
		var off = abs(p.cross(dir))
		if off <= width * 0.5 + (1.5 if e.boss else 0.4):
			pairs.append([t, e])
	pairs.sort_custom(func(x, y): return x[0] < y[0])
	for p2 in pairs:
		out.append(p2[1])
	return out

func line(a: Vector3, b: Vector3, width: float, amount: float, source = null, kind := "beam") -> int:
	var hits := on_line(a, b, width)
	for e in hits:
		deal(e, amount, source, kind)
	return hits.size()
