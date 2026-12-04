extends Node2D
## Linh khí trôi lơ lửng trong môi trường (menu / tạo nhân vật): các hạt sprite Pixel Art
## (sao, linh quang) bay chậm lên cao, lắc lư nhẹ, sáng tối theo nhịp thở. Dùng _draw nên rất nhẹ.

const Defs := preload("res://scripts/data/sprite_defs.gd")

@export var count := 34
@export var area := Rect2(0, 0, 1280, 720)
@export var pixel_scale := 2.0
@export var kinds: PackedStringArray = PackedStringArray(["quang", "none", "kim", "phong"])

var _texs: Array = []
var _motes: Array = []
var _clock := 0.0


func _ready() -> void:
	for k in kinds:
		_texs.append(load(Defs.QI_FX_DIR + String(k) + ".png"))
	for i in count:
		_motes.append(_new_mote(true))


func _new_mote(anywhere: bool) -> Dictionary:
	var x := randf_range(area.position.x, area.end.x)
	var y := randf_range(area.position.y, area.end.y) if anywhere else area.end.y + randf_range(0.0, 40.0)
	return {
		"pos": Vector2(x, y),
		"vel": Vector2(randf_range(4.0, 14.0), randf_range(-26.0, -9.0)),
		"phase": randf() * TAU,
		"tex": randi() % _texs.size(),
		"row": 0 if randf() < 0.7 else 1,
		"life": randf(),
		"speed": randf_range(0.06, 0.14),
	}


func _process(delta: float) -> void:
	_clock += delta
	for m in _motes:
		m["life"] = float(m["life"]) + delta * float(m["speed"])
		m["pos"] = (m["pos"] as Vector2) + (m["vel"] as Vector2) * delta
		if float(m["life"]) >= 1.0 or (m["pos"] as Vector2).y < area.position.y - 20.0:
			var n := _new_mote(false)
			for k in n:
				m[k] = n[k]
			m["life"] = 0.0
	queue_redraw()


func _draw() -> void:
	for m in _motes:
		var life := float(m["life"])
		var a := minf(1.0, life / 0.15) * minf(1.0, (1.0 - life) / 0.25)
		a *= 0.55 + 0.45 * sin(_clock * 2.0 + float(m["phase"]))
		if a <= 0.03:
			continue
		var tex: Texture2D = _texs[int(m["tex"])]
		var frame := int(_clock * 5.0 + float(m["phase"])) % 4
		var p: Vector2 = m["pos"]
		p.x += sin(_clock * 0.8 + float(m["phase"])) * 10.0
		var sz := 16.0 * pixel_scale
		draw_texture_rect_region(tex, Rect2(p.round() - Vector2(sz, sz) * 0.5, Vector2(sz, sz)), Rect2(frame * 16, int(m["row"]) * 16, 16, 16), Color(1, 1, 1, a * 0.9))
