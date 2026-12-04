extends StaticBody2D
## NPC Trưởng Lão Thanh Vân Thôn: hiển thị gợi ý nhấn E khi đến gần,
## giới thiệu thế giới tu tiên, hướng dẫn và thực hiện kiểm tra linh căn qua Linh Thạch.

const Defs := preload("res://scripts/data/sprite_defs.gd")
const Factory := preload("res://scripts/entities/sprite_factory.gd")
const DialogueBoxScript := preload("res://scripts/ui/dialogue_box.gd")
const StoryData := preload("res://scripts/story/story_dialogues.gd")

@export var npc_name := "Trưởng Lão"
@export var interact_radius := 68.0

var _prompt_label: Label
var _step := 0


func _ready() -> void:
	add_to_group("npc")
	add_to_group("elder")
	add_child(Factory.make_feet_collider(Vector2(18, 10)))
	add_child(Factory.make_shadow())
	var spr := Factory.make_sprite(Factory.elder_frames(), Defs.ELDER_FRAME, Defs.ELDER_FEET_Y)
	add_child(spr)
	spr.play("idle")

	var lbl := Label.new()
	lbl.text = npc_name
	lbl.add_theme_font_override("font", load(Defs.FONT_SEMIBOLD))
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
	lbl.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.16, 1.0))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.position = Vector2(-50, -92)
	lbl.size = Vector2(100, 16)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(lbl)

	_prompt_label = Label.new()
	_prompt_label.text = "[E] Tương tác"
	_prompt_label.add_theme_font_override("font", load(Defs.FONT_BOLD))
	_prompt_label.add_theme_font_size_override("font_size", 12)
	_prompt_label.add_theme_color_override("font_color", Color(0.85, 1.0, 0.9))
	_prompt_label.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.16, 1.0))
	_prompt_label.add_theme_constant_override("outline_size", 4)
	_prompt_label.position = Vector2(-56, -108)
	_prompt_label.size = Vector2(112, 16)
	_prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt_label.visible = false
	add_child(_prompt_label)


func _process(_delta: float) -> void:
	if _prompt_label == null:
		return
	var player := get_tree().get_first_node_in_group("player") as Node2D
	_prompt_label.visible = player != null and global_position.distance_to(player.global_position) <= interact_radius


func talk() -> void:
	if GameState.input_locked:
		return
	if GameState.story_stage == 0:
		# Hội thoại hai chiều mở đầu; xong sẽ kích hoạt sự kiện tiên trưởng
		if GameState.is_meditating:
			GameState.set_meditating(false)
		var box := DialogueBoxScript.new()
		get_tree().current_scene.add_child(box)
		box.run(StoryData.ELDER_OPENING, "start", _on_opening_done)
		return
	if GameState.story_stage == 1:
		return # sự kiện tiên trưởng đang diễn ra
	if GameState.story_stage == 2:
		GameState.dialogue_requested.emit(npc_name, "Hãy xếp hàng chờ, đến lượt sẽ có người gọi tên.")
		return
	if GameState.story_stage >= 3 and GameState.root_type != "":
		GameState.dialogue_requested.emit(npc_name, "Linh căn của ngươi: %s, phẩm %s. Linh căn chỉ thức tỉnh một lần." % [GameState.root_type, GameState.root_grade])
		return
	if GameState.is_meditating:
		GameState.set_meditating(false)
	match _step:
		0:
			GameState.dialogue_requested.emit(
				npc_name,
				"Chào mừng tân đệ tử đến với Thanh Vân Thôn. Thế giới tu tiên lấy hấp thu thiên địa linh khí làm gốc, từng bước vượt cảnh giới."
			)
		1:
			GameState.dialogue_requested.emit(
				npc_name,
				"Ta sẽ dùng Linh Thạch kiểm tra linh căn cho ngươi. Hãy bấm E lần nữa để cảm ứng Linh Thạch."
			)
		_:
			var res := GameState.inspect_spirit_root()
			GameState.dialogue_requested.emit(
				npc_name,
				"Linh Thạch phát sáng! Ngươi sở hữu %s (%s). %s Hãy bấm Q để ngồi thiền tu luyện." % [
					res["name"],
					res["category_label"],
					res["description"],
				]
			)
	_step = (_step + 1) % 3


func _on_opening_done() -> void:
	GameState.story_stage = 1
	GameState.save_game()
	var d = get_tree().get_first_node_in_group("story_director")
	if d != null:
		d.start_fairy_arrival()
