extends RefCounted
## Công thức chiến đấu (Giai đoạn 4).
## Sát thương gốc = max(1, Công - Thủ x 0.5) x ngẫu nhiên 0.9–1.1. Chí mạng: nhân thêm chỉ số sát thương chí mạng.

const Defs := preload("res://scripts/data/sprite_defs.gd")


static func damage(atk: float, def: float, crit_rate: float, crit_mult: float) -> Dictionary:
	var base := maxf(1.0, atk - def * 0.5) * randf_range(0.9, 1.1)
	var crit := randf() < crit_rate
	if crit:
		base *= crit_mult
	return {"dmg": maxi(1, int(round(base))), "crit": crit}


## Số sát thương / chữ nổi bay lên rồi mờ dần.
static func popup(host: Node, world_pos: Vector2, text: String, col: Color) -> void:
	if host == null:
		return
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", load(Defs.FONT_BOLD))
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.16, 1.0))
	l.add_theme_constant_override("outline_size", 4)
	l.position = world_pos + Vector2(-40, -10)
	l.size = Vector2(80, 24)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.z_index = 50
	host.add_child(l)
	var t := l.create_tween()
	t.tween_property(l, "position:y", l.position.y - 30.0, 0.8)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.8)
	t.tween_callback(l.queue_free)
