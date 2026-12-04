extends Node2D
## Hiệu ứng HẤP THỤ LINH KHÍ (viết lại hoàn toàn, không dùng hạt ngẫu nhiên).
## - Luồng linh khí xuất hiện từ môi trường quanh nhân vật, bay theo đường cong Bézier mềm mại,
##   hội tụ về đan điền, rồi hòa tan (nhỏ dần + mờ dần) kèm chớp sáng nhỏ tại điểm hấp thụ.
## - 12 linh căn khác nhau về HÌNH HẠT, QUỸ ĐẠO, VỆT ĐUÔI, VÙNG XUẤT HIỆN và TỐC ĐỘ (data/qi_styles.gd).
## - Pháp trận dưới chân, vòng linh khí xoay quanh người (quỹ đạo elip 3D: nửa trước/nửa sau).
## - Đột phá: hội tụ -> bùng sáng -> sóng xung kích lan tỏa + hạt tỏa ra.
## Cách ghép vào nhân vật: add_child(effect) TRƯỚC rig, add_child(effect.front_painter) SAU rig.

const Defs := preload("res://scripts/data/sprite_defs.gd")
const Styles := preload("res://data/qi_styles.gd")
const SpiritRoots := preload("res://data/spirit_roots_12.gd")
const SettingsStore := preload("res://scripts/data/settings_store.gd")

signal burst_triggered(is_major: bool)

const CELL := 16
const ORBIT_COUNT := 8
const MAX_FLARES := 14
const CHARGE_TIME := 1.25
const BT_TOTAL := 3.0

class Particle:
	var p0 := Vector2.ZERO
	var c1 := Vector2.ZERO
	var c2 := Vector2.ZERO
	var p3 := Vector2.ZERO
	var pos := Vector2.ZERO
	var t := 0.0
	var dur := 1.0
	var row := 1
	var phase := 0.0
	var front := false
	var side := 1.0
	var amp := 8.0
	var turns := 0.0
	var jag := Vector2.ZERO
	var jag_t := 0.0
	var burst := false
	var trail := PackedVector2Array()

static var _tex_cache: Dictionary = {}

var back_painter: Node2D
var front_painter: Node2D

var _style: Dictionary = {}
var _style_id := "none"
var _tex: Texture2D
var _glow_tex: Texture2D
var _flare_tex: Texture2D
var _ring_tex: Texture2D
var _shock_tex: Texture2D

var _center := Vector2(0, -20)
var _active := false
var _fade := 0.0
var _clock := 0.0
var _spawn_accum := 0.0
var _pulse := 0.0
var _orbit_angle := 0.0
var _charge := 0.0
var _flash := 0.0

var particles: Array[Particle] = []
var _flares: Array = []
var _shocks: Array = []

var _bt_active := false
var _bt_time := 0.0
var _bt_major := false
var _bt_burst_done := false

var _ring_root: Node2D
var _ring_spr: Sprite2D
var _glow_spr: Sprite2D


func _init() -> void:
	front_painter = Node2D.new()
	front_painter.name = "QiFront"
	front_painter.draw.connect(_on_front_draw)


func _ready() -> void:
	back_painter = Node2D.new()
	back_painter.name = "QiBack"
	back_painter.draw.connect(_on_back_draw)
	add_child(back_painter)

	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD

	_ring_root = Node2D.new()
	_ring_root.position = Vector2(0, -2)
	_ring_root.scale = Vector2(0.92, 0.4)
	_ring_spr = Sprite2D.new()
	_ring_spr.texture = _load_tex(Defs.QI_FX_DIR + "formation.png")
	_ring_spr.material = add_mat
	_ring_root.add_child(_ring_spr)
	add_child(_ring_root)
	move_child(_ring_root, 0)

	_glow_spr = Sprite2D.new()
	_glow_spr.texture = _load_tex(Defs.QI_FX_DIR + "glow.png")
	_glow_spr.material = add_mat
	_glow_spr.position = _center
	add_child(_glow_spr)

	_glow_tex = _load_tex(Defs.QI_FX_DIR + "glow.png")
	_flare_tex = _load_tex(Defs.QI_FX_DIR + "flare.png")
	_shock_tex = _load_tex(Defs.QI_FX_DIR + "shock_ring.png")
	if _style.is_empty():
		configure(GameState.root_type)
	_ring_root.visible = false
	_glow_spr.visible = false
	set_process(false)


static func _load_tex(path: String) -> Texture2D:
	if not _tex_cache.has(path):
		_tex_cache[path] = load(path)
	return _tex_cache[path]


## Đặt hình thái theo tên linh căn (Kim, Mộc, ...). Rỗng/không hợp lệ -> hình thái trung tính.
func configure(root_name: String) -> void:
	var id := "none"
	if root_name.strip_edges() != "":
		var info := SpiritRoots.get_by_name(root_name)
		if not info.is_empty():
			id = String(info["id"])
	_style_id = id
	_style = Styles.get_style(id)
	_tex = _load_tex(Defs.QI_FX_DIR + id + ".png")
	particles.clear()
	if _ring_spr != null:
		var m: Color = _style["main"]
		_ring_spr.modulate = Color(m.r, m.g, m.b, 0.0)
		var g: Color = _style["glow"]
		_glow_spr.modulate = Color(g.r, g.g, g.b, 0.0)


func set_center(c: Vector2) -> void:
	_center = c


func set_active(on: bool) -> void:
	if on == _active:
		return
	_active = on
	if on:
		set_process(true)
		if _ring_root != null:
			_ring_root.visible = true
			_glow_spr.visible = true


func is_active() -> bool:
	return _active


## Hiệu ứng đột phá: hội tụ -> bùng sáng -> lan tỏa.
func play_breakthrough(is_major: bool) -> void:
	_bt_active = true
	_bt_time = 0.0
	_bt_major = is_major
	_bt_burst_done = false
	set_process(true)
	if _ring_root != null:
		_ring_root.visible = true
		_glow_spr.visible = true


func _process(delta: float) -> void:
	_clock += delta
	var want_on := _active or _bt_active
	if want_on:
		_fade = minf(1.0, _fade + delta / 1.2)
	else:
		_fade = maxf(0.0, _fade - delta / 0.9)

	_update_breakthrough(delta)

	var density := SettingsStore.qi_density()
	var max_count := int(float(_style.get("count", 20)) * density * (1.0 + 0.8 * _charge))
	if want_on:
		var rate: float = float(_style.get("rate", 6.0)) * density * _fade
		rate += 38.0 * _charge
		_spawn_accum += rate * delta
		while _spawn_accum >= 1.0:
			_spawn_accum -= 1.0
			if particles.size() < max_count:
				_spawn_one(_charge > 0.05)
	else:
		_spawn_accum = 0.0

	_update_particles(delta)
	_update_flares(delta)
	_orbit_angle += delta * (1.25 + 2.5 * _charge)
	_pulse = maxf(0.0, _pulse - delta * 1.6)
	_flash = maxf(0.0, _flash - delta * 2.2)
	_update_ring_and_glow(delta)

	back_painter.queue_redraw()
	front_painter.queue_redraw()

	if not want_on and _fade <= 0.0 and particles.is_empty() and _flares.is_empty() and _shocks.is_empty() and _flash <= 0.0:
		_ring_root.visible = false
		_glow_spr.visible = false
		set_process(false)


func _update_breakthrough(delta: float) -> void:
	if not _bt_active:
		_charge = maxf(0.0, _charge - delta * 2.0)
		return
	_bt_time += delta
	if _bt_time < CHARGE_TIME:
		_charge = clampf(_bt_time / CHARGE_TIME, 0.0, 1.0)
	elif not _bt_burst_done:
		_bt_burst_done = true
		_charge = 0.0
		_trigger_burst()
	if _bt_time >= BT_TOTAL:
		_bt_active = false


func _trigger_burst() -> void:
	_flash = 1.0
	_pulse = 1.0
	var n := 44 if _bt_major else 32
	for i in n:
		var p := Particle.new()
		var ang := TAU * float(i) / float(n) + randf_range(-0.08, 0.08)
		var dir := Vector2(cos(ang), sin(ang) * 0.75)
		p.burst = true
		p.p0 = _center
		p.p3 = _center + dir * randf_range(70.0, 150.0 if _bt_major else 120.0)
		p.dur = randf_range(0.7, 1.1)
		p.row = 2
		p.phase = randf()
		p.front = randf() < 0.5
		particles.append(p)
	_shocks.append({"t": 0.0, "delay": 0.0, "max": 2.6 if _bt_major else 2.0})
	_shocks.append({"t": 0.0, "delay": 0.14, "max": 3.4 if _bt_major else 2.6})
	if _bt_major:
		_shocks.append({"t": 0.0, "delay": 0.3, "max": 4.2})
	for k in 5:
		_add_flare(_center + Vector2(randf_range(-10.0, 10.0), randf_range(-14.0, 10.0)))
	burst_triggered.emit(_bt_major)


func _spawn_one(fast: bool) -> void:
	var p := Particle.new()
	var c := _center
	var spawn := String(_style.get("spawn", "ring"))
	var ang := randf() * TAU
	match spawn:
		"sky":
			p.p0 = c + Vector2(randf_range(-95.0, 95.0), randf_range(-110.0, -72.0))
		"ground":
			p.p0 = Vector2(cos(ang) * randf_range(70.0, 118.0), 2.0 + sin(ang) * randf_range(8.0, 22.0))
		"rise":
			p.p0 = Vector2(cos(ang) * randf_range(55.0, 100.0), randf_range(0.0, 14.0))
		_:
			p.p0 = c + Vector2(cos(ang) * randf_range(66.0, 116.0), sin(ang) * randf_range(36.0, 72.0))
	p.p3 = c + Vector2(randf_range(-5.0, 5.0), randf_range(-8.0, 7.0))
	p.side = 1.0 if randf() < 0.5 else -1.0
	var d := p.p3 - p.p0
	var perp := Vector2(-d.y, d.x).normalized()
	var bulge: float = float(_style.get("bulge", 24.0)) * randf_range(0.6, 1.4) * p.side
	p.c1 = p.p0 + d * 0.33 + perp * bulge
	p.c2 = p.p0 + d * 0.68 - perp * bulge * 0.45
	match String(_style.get("path", "arc")):
		"rise":
			p.c1.y -= 46.0
			p.c2.y -= 24.0
		"fall":
			p.c1.y += 20.0
		"arc":
			if spawn == "ground":
				p.c1 = Vector2(p.p0.x * 0.6, 3.0)
				p.c2 = Vector2(p.p3.x + p.side * 8.0, 2.0)
	var r := randf()
	p.row = 0 if r < 0.35 else (1 if r < 0.8 else 2)
	var dr: Vector2 = _style.get("dur", Vector2(1.0, 1.6))
	p.dur = randf_range(dr.x, dr.y) * (1.0 + 0.12 * float(p.row))
	if fast:
		p.dur *= 0.45
		p.row = maxi(p.row, 1)
	p.phase = randf()
	p.amp = float(_style.get("amp", 8.0)) * randf_range(0.7, 1.2)
	p.turns = float(_style.get("turns", 0.0)) * randf_range(0.8, 1.2)
	var below := p.p0.y > c.y - 8.0
	p.front = randf() < (0.55 if below else 0.25)
	particles.append(p)


static func _bez(a: Vector2, b: Vector2, c: Vector2, d: Vector2, t: float) -> Vector2:
	var u := 1.0 - t
	return a * (u * u * u) + b * (3.0 * u * u * t) + c * (3.0 * u * t * t) + d * (t * t * t)


func _eval(p: Particle) -> Vector2:
	var te := pow(clampf(p.t, 0.0, 1.0), float(_style.get("accel", 1.3)))
	var base := _bez(p.p0, p.c1, p.c2, p.p3, te)
	var ahead := _bez(p.p0, p.c1, p.c2, p.p3, minf(1.0, te + 0.03))
	var nrm := Vector2(-(ahead.y - base.y), ahead.x - base.x).normalized()
	var fall := 1.0 - te
	match String(_style.get("path", "arc")):
		"wave":
			base += nrm * sin(te * TAU * 2.0 + p.phase * TAU) * p.amp * fall
		"zigzag":
			base += p.jag * fall
		"swirl":
			var rel := base - p.p3
			base = p.p3 + rel.rotated(p.turns * fall * TAU * p.side)
		"drift":
			base += nrm * (sin(te * TAU * 1.5 + p.phase * TAU) + 0.6 * sin(te * TAU * 3.7 + p.phase * 9.0)) * p.amp * fall
		"fall":
			base.x += sin(te * TAU * 2.0 + p.phase * TAU) * p.amp * fall
		"rise":
			base.x += sin(te * TAU * 3.0 + p.phase * TAU) * p.amp * 0.5 * fall
	return base


func _update_particles(delta: float) -> void:
	var trail_len := int(_style.get("trail_len", 6))
	var zigzag := String(_style.get("path", "")) == "zigzag"
	var i := particles.size() - 1
	while i >= 0:
		var p: Particle = particles[i]
		p.t += delta / p.dur
		if p.burst:
			var tt := clampf(p.t, 0.0, 1.0)
			p.pos = p.p0.lerp(p.p3, 1.0 - pow(1.0 - tt, 2.2))
		else:
			if zigzag:
				p.jag_t -= delta
				if p.jag_t <= 0.0:
					p.jag_t = 0.07
					p.jag = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * p.amp
			p.pos = _eval(p)
		if p.trail.is_empty() or p.trail[p.trail.size() - 1].distance_to(p.pos) > 2.2:
			p.trail.append(p.pos)
			if p.trail.size() > trail_len:
				p.trail.remove_at(0)
		if p.t >= 1.0:
			if not p.burst:
				_pulse = minf(1.0, _pulse + 0.2)
				_add_flare(p.p3)
			particles.remove_at(i)
		i -= 1


func _add_flare(pos: Vector2) -> void:
	if _flares.size() >= MAX_FLARES:
		_flares.remove_at(0)
	_flares.append({"pos": pos, "t": 0.0})


func _update_flares(delta: float) -> void:
	var i := _flares.size() - 1
	while i >= 0:
		_flares[i]["t"] = float(_flares[i]["t"]) + delta / 0.28
		if float(_flares[i]["t"]) >= 1.0:
			_flares.remove_at(i)
		i -= 1
	var j := _shocks.size() - 1
	while j >= 0:
		var s: Dictionary = _shocks[j]
		if float(s["delay"]) > 0.0:
			s["delay"] = float(s["delay"]) - delta
		else:
			s["t"] = float(s["t"]) + delta / 0.85
		if float(s["t"]) >= 1.0:
			_shocks.remove_at(j)
		j -= 1


func _update_ring_and_glow(delta: float) -> void:
	var m: Color = _style["main"]
	var g: Color = _style["glow"]
	_ring_spr.rotation += delta * (0.35 + 1.6 * _charge)
	_ring_spr.modulate = Color(m.r, m.g, m.b, (0.5 + 0.2 * _pulse + 0.3 * _charge) * _fade)
	_glow_spr.position = _center
	var breathe := 0.5 + 0.5 * sin(_clock * 2.0)
	var s := 1.1 + 0.35 * _pulse + 0.9 * _charge
	_glow_spr.scale = Vector2(s, s)
	_glow_spr.modulate = Color(g.r, g.g, g.b, (0.12 + 0.1 * breathe + 0.3 * _pulse + 0.4 * _charge) * _fade)


# ----------------------------------------------------------------- VẼ
func _on_back_draw() -> void:
	_paint(back_painter, false)
	# sóng xung kích lan trên mặt đất
	if _shock_tex != null:
		var m: Color = _style.get("main", Color.WHITE)
		for s in _shocks:
			if float(s["delay"]) > 0.0:
				continue
			var t := float(s["t"])
			var sc := lerpf(0.2, float(s["max"]), 1.0 - pow(1.0 - t, 2.0))
			back_painter.draw_set_transform(Vector2(0, -2), 0.0, Vector2(sc, sc * 0.42))
			var sz := _shock_tex.get_size()
			back_painter.draw_texture(_shock_tex, -sz * 0.5, Color(m.r, m.g, m.b, (1.0 - t) * 0.9))
		back_painter.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _on_front_draw() -> void:
	_paint(front_painter, true)
	var core: Color = _style.get("core", Color.WHITE)
	# chớp sáng nhỏ tại điểm hấp thụ
	if _flare_tex != null:
		for f in _flares:
			var t := float(f["t"])
			var frame := mini(3, int(t * 4.0))
			var src := Rect2(frame * 32, 0, 32, 32)
			var pos: Vector2 = f["pos"]
			front_painter.draw_texture_rect_region(_flare_tex, Rect2(pos.round() - Vector2(8, 8), Vector2(16, 16)), src, Color(core.r, core.g, core.b, 0.85 * (1.0 - t * 0.4)))
	# bùng sáng đột phá
	if _flash > 0.0 and _glow_tex != null:
		var g: Color = _style.get("glow", Color.WHITE)
		var sc := 3.4 - 1.2 * _flash
		var sz := Vector2(64, 64) * sc
		front_painter.draw_texture_rect(_glow_tex, Rect2(_center - sz * 0.5, sz), false, Color(1.0, 0.98, 0.92, 0.55 * _flash))
		var sz2 := sz * 0.55
		front_painter.draw_texture_rect(_glow_tex, Rect2(_center - sz2 * 0.5, sz2), false, Color(g.r, g.g, g.b, 0.6 * _flash))


func _paint(canvas: Node2D, front_pass: bool) -> void:
	if _tex == null or _style.is_empty():
		return
	for p in particles:
		if p.front == front_pass:
			_draw_trail(canvas, p)
	var fps := float(_style.get("fps", 5.0))
	for p in particles:
		if p.front != front_pass:
			continue
		var a := _particle_alpha(p) * _fade
		if a <= 0.03:
			continue
		var row := p.row
		if p.t > 0.86:
			row = maxi(0, row - 1)
		if p.t > 0.94:
			row = 0
		var frame := int(_clock * fps + p.phase * 4.0) % 4
		var src := Rect2(frame * CELL, row * CELL, CELL, CELL)
		canvas.draw_texture_rect_region(_tex, Rect2(p.pos.round() - Vector2(8, 8), Vector2(CELL, CELL)), src, Color(1, 1, 1, a))
	# vòng linh khí xoay quanh người (nửa trước / nửa sau)
	var ring_a := _fade * 0.9
	if ring_a > 0.03:
		var frame2 := int(_clock * fps) % 4
		for i in ORBIT_COUNT:
			var ang := _orbit_angle + TAU * float(i) / float(ORBIT_COUNT)
			var sy := sin(ang)
			if (sy > 0.0) != front_pass:
				continue
			var pos := _center + Vector2(0, 2) + Vector2(cos(ang) * 29.0, sy * 9.0)
			var row2 := 0 if sy < 0.0 else 1
			var src2 := Rect2(((frame2 + i) % 4) * CELL, row2 * CELL, CELL, CELL)
			var aa := ring_a * (0.55 + 0.35 * sy)
			canvas.draw_texture_rect_region(_tex, Rect2(pos.round() - Vector2(8, 8), Vector2(CELL, CELL)), src2, Color(1, 1, 1, aa))


func _particle_alpha(p: Particle) -> float:
	var a := minf(1.0, p.t / 0.12) * minf(1.0, (1.0 - p.t) / 0.22)
	if p.burst:
		a = pow(maxf(0.0, 1.0 - p.t), 0.8)
	var d := p.pos.distance_to(_center)
	if p.front and d < 22.0:
		a *= clampf(d / 22.0, 0.25, 1.0) # không che khuất nhân vật
	return clampf(a, 0.0, 1.0) * 0.95


func _hash01(i: int, k: int) -> float:
	return fposmod(sin(float(i) * 12.9898 + float(k) * 78.233) * 43758.5453, 1.0)


func _draw_trail(canvas: Node2D, p: Particle) -> void:
	var n := p.trail.size()
	var kind := String(_style.get("trail", "streak"))
	if n < 2 or kind == "none":
		return
	var main: Color = _style["main"]
	var core: Color = _style["core"]
	var base_a := _particle_alpha(p) * _fade
	if base_a <= 0.03:
		return
	var w := float(_style.get("trail_w", 1.0))
	match kind:
		"streak", "ribbon":
			var pts := PackedVector2Array()
			var cols := PackedColorArray()
			for i in n:
				pts.append(p.trail[i].round())
				var f := float(i + 1) / float(n)
				var c: Color = main.lerp(core, f) if kind == "streak" else main
				cols.append(Color(c.r, c.g, c.b, base_a * f * (0.9 if kind == "streak" else 0.55)))
			pts.append(p.pos.round())
			cols.append(Color(core.r, core.g, core.b, base_a * (0.9 if kind == "streak" else 0.6)))
			canvas.draw_polyline_colors(pts, cols, w)
		"jag":
			var step := int(_clock * 24.0)
			var pts2 := PackedVector2Array()
			var cols2 := PackedColorArray()
			for i in n:
				var j := Vector2(_hash01(i, step) - 0.5, _hash01(i + 40, step) - 0.5) * 5.0
				pts2.append((p.trail[i] + j).round())
				var f2 := float(i + 1) / float(n)
				cols2.append(Color(core.r, core.g, core.b, base_a * f2))
			pts2.append(p.pos.round())
			cols2.append(Color(1, 1, 1, base_a))
			canvas.draw_polyline_colors(pts2, cols2, w)
		"spark":
			for i in n:
				if i % 2 == 1:
					continue
				var f3 := float(i + 1) / float(n)
				var c3 := core if i % 4 == 0 else main
				canvas.draw_rect(Rect2(p.trail[i].round(), Vector2(1, 1)), Color(c3.r, c3.g, c3.b, base_a * f3 * 0.9))
		"smoke":
			if _glow_tex != null:
				for i in n:
					var f4 := float(i + 1) / float(n)
					var sz := 8.0 + 8.0 * f4
					canvas.draw_texture_rect(_glow_tex, Rect2(p.trail[i].round() - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), false, Color(main.r, main.g, main.b, base_a * f4 * 0.35))
