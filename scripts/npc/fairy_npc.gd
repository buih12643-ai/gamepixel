extends StaticBody2D
## Tiên Trưởng Thanh Hà Tông: nữ tu khoảng 20 tuổi, dựng bằng CharacterRig (cùng hệ lớp sprite với nhân vật),
## xuất hiện sau khi Trưởng Lão trò chuyện xong, có hào quang nhấp nháy.

const Defs := preload("res://scripts/data/sprite_defs.gd")
const Factory := preload("res://scripts/entities/sprite_factory.gd")
const Rig := preload("res://scripts/entities/character_rig.gd")
const Catalog := preload("res://scripts/data/appearance_catalog.gd")


func _ready() -> void:
	add_to_group("npc")
	add_child(Factory.make_feet_collider(Vector2(18, 10)))
	add_child(Factory.make_shadow())

	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var glow := Sprite2D.new()
	glow.texture = load(Defs.FX_DIR + "aura_glow.png")
	glow.material = add_mat
	glow.modulate = Color(0.7, 0.9, 1.0, 0.8)
	glow.scale = Vector2(2.4, 2.4)
	glow.position = Vector2(0, -36)
	add_child(glow)
	var pulse := create_tween().set_loops()
	pulse.tween_property(glow, "modulate:a", 0.35, 1.2).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(glow, "modulate:a", 0.85, 1.2).set_trans(Tween.TRANS_SINE)

	# nữ tu ~20 tuổi: ngoại hình nữ đầy đủ (đầu, tóc, thân, áo) lấy từ tài nguyên nữ
	var app: Dictionary = Catalog.default_appearance()
	app["gender"] = "female"
	app["face_id"] = 1
	app["eye_style_id"] = 2
	app["hair_id"] = 2
	app["outfit_id"] = 1
	app["aura_id"] = 0
	var rig := Rig.new()
	add_child(rig)
	rig.set_appearance(Catalog.sanitize_appearance(app))
	rig.set_facing("down")
	rig.modulate = Color(0.9, 0.97, 1.0)

	var lbl := Label.new()
	lbl.text = "Tiên Trưởng"
	lbl.add_theme_font_override("font", load(Defs.FONT_SEMIBOLD))
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(0.7, 0.95, 1.0))
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.16, 1.0))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.position = Vector2(-50, -92)
	lbl.size = Vector2(100, 16)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(lbl)


func talk() -> void:
	if GameState.input_locked:
		return
	if GameState.is_meditating:
		GameState.set_meditating(false)
	if GameState.quest_fairy_talk():
		return
	GameState.dialogue_requested.emit("Tiên Trưởng", "Ngươi hãy xếp hàng cùng dân làng. Đến lượt, ta sẽ gọi tên.")
