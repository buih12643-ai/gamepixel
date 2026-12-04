extends Node2D
## Đá đo linh căn ở giữa Thanh Vân Thôn. Nhấn E gần đá khi đến lượt để thức tỉnh linh căn.
## Đá phát sáng theo màu linh căn vừa đo (pulse).

const Defs := preload("res://scripts/data/sprite_defs.gd")

var _glow: Sprite2D


func _ready() -> void:
	add_to_group("npc")
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow = Sprite2D.new()
	_glow.texture = load(Defs.FX_DIR + "aura_glow.png")
	_glow.material = add_mat
	_glow.position = Vector2(0, -14)
	_glow.scale = Vector2(1.2, 1.2)
	_glow.modulate = Color(1, 1, 1, 0.25)
	add_child(_glow)
	var idle := create_tween().set_loops()
	idle.tween_property(_glow, "modulate:a", 0.12, 1.6).set_trans(Tween.TRANS_SINE)
	idle.tween_property(_glow, "modulate:a", 0.35, 1.6).set_trans(Tween.TRANS_SINE)


func talk() -> void:
	if GameState.input_locked:
		return
	if GameState.is_meditating:
		GameState.set_meditating(false)
	var t := get_tree().get_first_node_in_group("spirit_test")
	if t != null:
		t.on_player_interact()


func pulse(col: Color, strength: float) -> void:
	_glow.modulate = Color(col.r, col.g, col.b, 0.9)
	var tw := create_tween()
	tw.tween_property(_glow, "scale", Vector2(1.2, 1.2) * (1.0 + 2.0 * strength), 0.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_glow, "scale", Vector2(1.2, 1.2), 1.0).set_trans(Tween.TRANS_SINE)
