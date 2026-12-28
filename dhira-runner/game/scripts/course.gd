class_name Course extends Node3D
## Lays the run in front of Dhira: things to jump, slide under, hit, swing on and collect. One pattern after another, harder with distance.
var world: World; var things := []; var next := 34.0; var n := 0; var rng := RandomNumberGenerator.new(); var last := ""; var level := 0.0; var since := 0; var seen := {}
func solid(pic: String, high: float, x: float, z := 0.0, tint := Color.WHITE, layers := 4, thick := 0.62) -> Node3D: # one drawing stacked in depth, darker towards the back: it reads as a thing with a side
	var r := Node3D.new(); for i in layers: var k := i / float(maxi(layers - 1, 1)); var c := Art.piece(pic, high * (1.0 - k * 0.05), {"tint": tint.darkened(k * 0.45), "shadow": i == 0}); c.position.z = 0.25 - k * thick; r.add_child(c)
	r.position = Vector3(x, World.h(x) - 0.05, z); add_child(r); return r
func put(kind: String, node: Node3D, x: float, o := {}) -> Dictionary: var d := {"kind": kind, "node": node, "x": x, "w": 0.5, "lo": 0.0, "hi": 1.0, "on": true}; d.merge(o, true); things.append(d); return d
func drop(x: float, y: float) -> void: var m := MeshInstance3D.new(); m.mesh = Art.drop(); m.position = Vector3(x, y, 0); m.rotation.y = x; add_child(m); put("drop", m, x, {"y": y})
func line(a: float, b: float, up := 0.75) -> void: var x := a; while x <= b: drop(x, World.h(x) + up); x += 1.25
func arc(c: float, w: float, top: float) -> void: for i in 7: var u := i / 3.0 - 1.0; drop(c + u * w, World.h(c + u * w) + 0.8 + top * (1.0 - u * u))
func power(x: float, up := 1.0) -> void:
	var k: String = ["p_mango", "p_garland", "p_lotus"][rng.randi() % 3]; var r := Node3D.new(); for i in 3: var c := Art.piece(k, 0.95 - i * 0.05, {"tint": Color.WHITE.darkened(i * 0.25)}); c.position = Vector3(0, -0.47, -i * 0.06); r.add_child(c)
	var g := Art.piece("glow", 2.6, {"tint": Color(1.0, 0.92, 0.6)}); var gm := StandardMaterial3D.new(); gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; gm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; gm.albedo_texture = Art.tex("glow"); gm.albedo_color = Color(1.0, 0.8, 0.35, 0.55); g.get_child(0).material_override = gm; g.position = Vector3(0, -1.3, -0.3); r.add_child(g); r.position = Vector3(x, World.h(x) + up, 0); add_child(r); put("power", r, x, {"y": World.h(x) + up, "what": k})
func gap(a: float, w: float) -> void: world.gaps.append([a, a + w]); put("gap", null, a, {"end": a + w})
func beast(k: String, x: float, o := {}) -> Dictionary: var b := Beast.make(k); b.position = Vector3(x, World.h(x), 0); add_child(b); return put(k, b, x, o)
func ledge(x: float, up: float) -> void: # a mossy bough to run on
	var r := Node3D.new(); for i in 4: var c := Art.piece("ledge", 0.98, {"tint": Color.WHITE.darkened(i * 0.13), "shadow": i == 1}); c.position = Vector3(0, -0.62, 0.45 - i * 0.32); r.add_child(c)
	var y := World.h(x) + up; r.position = Vector3(x, y, 0); add_child(r); put("ledge", r, x, {"y": y, "half": 2.5}); for s in [-1.7, 1.7]: var v := Art.piece("vine", 7.0, {"tint": Color(0.8, 0.88, 0.85)}); v.position = Vector3(x + s, y + 0.05, -0.65); add_child(v); put("prop", v, x + s)
func fill(x: float) -> void: while next < x: next = pattern(next)
func pattern(x: float) -> float: # returns where the next one may begin
	n += 1; since += 1; level = clampf(x / 1400.0, 0.0, 1.0); var room := lerpf(12.0, 9.5, level) + rng.randf_range(0.0, 3.0); var first := ["log", "drops", "branch", "gate", "gap", "elephant", "boar", "vine", "ledges", "hornbill", "porcupine", "two"]; var k := ""
	if n <= first.size(): k = first[n - 1]; room = 13.0
	else:
		var bag := ["log", "log", "branch", "branch", "gate", "gate", "gap", "gap", "boar", "boar", "hornbill", "hornbill", "porcupine", "vine", "ledges", "ledges", "two", "two", "elephant", "drops"]; k = bag[rng.randi() % bag.size()]; while k == last: k = bag[rng.randi() % bag.size()]
	last = k; var pl: String = Places.at(x).name
	match k:
		"drops": line(x, x + 7.5); power(x + 9.5); return x + 9.5 + room * 0.6
		"log":
			var stone := rng.randf() < 0.35 and n > 12; put("jump", solid("rock0" if stone else "log", 1.15 if stone else 1.3, x, 0.0, Color.WHITE, 4, 0.55), x, {"w": 0.95 if stone else 1.15, "hi": 0.80}); arc(x, 3.0, 1.75); return x + room
		"branch":
			var r := Node3D.new(); for i in 4: var c := Art.piece("branch", 2.35, {"tint": Color.WHITE.darkened(i * 0.16), "shadow": i == 1, "sway": 0.0}); c.position = Vector3(i * 0.12, 0.95 + i * 0.03, 0.35 - i * 0.35); r.add_child(c)
			var t := Art.piece("banyan" if rng.randf() < 0.5 else "sal", 10.5, {"sway": 0.12, "shadow": true}); t.position = Vector3(-1.6, -0.1, -3.4); r.add_child(t); r.position = Vector3(x, World.h(x), 0); add_child(r); put("slide", r, x, {"w": 1.3, "lo": 1.0, "hi": 3.2}); line(x - 2.5, x + 2.5, 0.42); return x + room
		"gate":
			put("gate", solid("gate", 2.7, x, 0.0, Color.WHITE, 3, 0.30), x, {"w": 0.55, "hi": 2.5}); line(x + 2.0, x + 6.0); return x + room
		"gap": var w := lerpf(3.4, 5.0, level) + rng.randf_range(0, 0.6); gap(x, w); arc(x + w * 0.5, w * 0.5 + 0.8, 1.9); return x + w + room
		"vine":
			gap(x, 9.4); var px := x + 4.7; var v := Node3D.new(); for i in 2: var c := Art.piece("vine", 6.6, {"tint": Color.WHITE.darkened(i * 0.3)}); c.position = Vector3(0.05 * i, -6.6, -0.12 * i); v.add_child(c)
			v.position = Vector3(px, World.h(px) + 7.2, 0); v.rotation.z = -0.62; add_child(v); put("vine", v, px, {"free": true}); var top := Art.piece("branch", 2.6, {"tint": Color(0.75, 0.82, 0.8)}); top.position = Vector3(px, World.h(px) + 6.1, -0.5); add_child(top); put("prop", top, px)
			for i in 5: var a := lerpf(-0.5, 0.5, i / 4.0); drop(px + sin(a) * 5.3, World.h(px) + 7.2 - cos(a) * 5.5)
			return x + 9.4 + room
		"ledges":
			for i in 3: var up := 1.75 + (i % 2) * 0.75; ledge(x + 2.5 + i * 6.3, up); for j in 4: drop(x + 1.2 + i * 6.3 + j * 0.9, World.h(x + 2.5 + i * 6.3) + up + 0.7)
			put("jump", solid("thorn", 1.0, x + 8.5, 0.0, Color.WHITE, 4, 0.8), x + 8.5, {"w": 0.8, "hi": 0.75}); power(x + 15.1, 3.4); return x + 18.0 + room * 0.8
		"elephant": beast("elephant", x, {"hi": 2.0}); for i in 14: var u := i / 13.0; drop(x + 1.0 + u * 13.5, World.h(x + 1.0 + u * 13.5) + 1.2 + 5.2 * (1.0 - pow(u * 2.0 - 1.0, 2.0))); return x + 17.0 + room * 0.8
		"boar": beast("boar", x + 9.0, {"w": 0.85, "hi": 0.85, "v": -4.5, "wake": 27.0}); line(x - 4.0, x - 1.0); return x + room + 3.0
		"hornbill": var h := beast("hornbill", x + 9.0, {"w": 0.8, "lo": 1.05, "hi": 1.75, "v": -5.0, "wake": 28.0, "fly": 1.42}); h.node.position.y += 1.42; return x + room + 2.0
		"porcupine": beast("porcupine", x, {"w": 0.75, "hi": 0.75, "v": -0.6, "wake": 30.0}); arc(x - 0.6, 2.6, 1.6); return x + room
		"two": put("jump", solid("log", 1.2, x, 0.0, Color.WHITE, 4, 0.55), x, {"w": 1.1, "hi": 0.75}); put("gate", solid("gate", 2.7, x + 9.5, 0.0, Color.WHITE, 3, 0.30), x + 9.5, {"w": 0.55, "hi": 2.5}); arc(x, 2.8, 1.7); return x + 9.5 + room
	return x + room
func clear_behind(x: float) -> void:
	for i in range(things.size() - 1, -1, -1):
		if things[i].x < x or not things[i].on:
			if things[i].node and is_instance_valid(things[i].node): things[i].node.queue_free()
			things.remove_at(i)
