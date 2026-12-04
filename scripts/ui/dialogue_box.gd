extends CanvasLayer
## Hộp hội thoại dùng chung (Giai đoạn 1): chữ hiện từng ký tự, lựa chọn của người chơi,
## nút Tiếp tục / Kết thúc. Khóa điều khiển nhân vật trong lúc hội thoại (GameState.input_locked).
## Kịch bản: Dictionary {id: {speaker, text, choices:[{text,next}], next, end}}.
## Có choices -> hiện lựa chọn. Không có choices: next -> nút Tiếp tục; end hoặc không có next -> Kết thúc.
## Phím E / Enter: bỏ qua hiệu ứng chữ, hoặc tiếp tục / kết thúc khi đã hiện xong.

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const CHAR_DELAY := 0.035

var _tree: Dictionary = {}
var _node: Dictionary = {}
var _on_done: Callable
var _speaker: Label
var _text: Label
var _choices: VBoxContainer
var _cont_btn: Button
var _end_btn: Button
var _timer: Timer
var _typing := false
var _finished := false


func run(tree: Dictionary, start_id: String, on_done: Callable) -> void:
	_tree = tree
	_on_done = on_done
	layer = 60
	GameState.input_locked = true
	_build()
	_goto(start_id)


func _build() -> void:
	var panel := UiTheme.panel("panel_main", 14, Vector4(26, 16, 26, 16))
	panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 150.0
	panel.offset_right = -150.0
	panel.offset_top = -236.0
	panel.offset_bottom = -14.0
	add_child(panel)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 22)
	panel.add_child(hb)

	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 6)
	hb.add_child(left)
	_speaker = UiTheme.label("", 24, UiTheme.GOLD, "bold", 4)
	left.add_child(_speaker)
	_text = UiTheme.label("", 21, UiTheme.TEXT, "regular")
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(_text)

	var right := VBoxContainer.new()
	right.custom_minimum_size = Vector2(310, 0)
	right.add_theme_constant_override("separation", 6)
	hb.add_child(right)
	_choices = VBoxContainer.new()
	_choices.add_theme_constant_override("separation", 6)
	right.add_child(_choices)
	_cont_btn = UiTheme.make_button("Tiếp tục", _on_continue, Vector2(300, 40))
	_cont_btn.visible = false
	right.add_child(_cont_btn)
	_end_btn = UiTheme.make_button("Kết thúc trò chuyện", _finish, Vector2(300, 40))
	_end_btn.visible = false
	right.add_child(_end_btn)

	_timer = Timer.new()
	_timer.wait_time = CHAR_DELAY
	_timer.timeout.connect(_tick)
	add_child(_timer)


func _goto(id: String) -> void:
	if not _tree.has(id):
		push_warning("Hội thoại không có nút: " + id)
		_finish()
		return
	_node = _tree[id]
	_speaker.text = String(_node.get("speaker", "")).replace("{player}", GameState.player_name)
	_text.text = String(_node.get("text", "")).replace("{player}", GameState.player_name)
	_text.visible_characters = 0
	_clear_controls()
	_typing = true
	_timer.start()


func _tick() -> void:
	_text.visible_characters += 1
	if _text.visible_characters >= _text.get_total_character_count():
		_complete()


func _complete() -> void:
	_timer.stop()
	_typing = false
	_text.visible_characters = -1
	_show_controls()


func _show_controls() -> void:
	_clear_controls()
	var choices: Array = _node.get("choices", [])
	if choices.size() > 0:
		for c in choices:
			var ch: Dictionary = c
			var b := UiTheme.make_button(String(ch.get("text", "...")), _on_choice.bind(ch), Vector2(300, 40))
			b.add_theme_font_size_override("font_size", 18)
			_choices.add_child(b)
		return
	var nxt := String(_node.get("next", ""))
	if nxt != "":
		_cont_btn.visible = true
	if nxt == "" or bool(_node.get("end", false)):
		_end_btn.visible = true


func _clear_controls() -> void:
	for child in _choices.get_children():
		_choices.remove_child(child)
		child.queue_free()
	_cont_btn.visible = false
	_end_btn.visible = false


func _on_choice(ch: Dictionary) -> void:
	var nxt := String(ch.get("next", ""))
	if nxt == "":
		_finish()
	else:
		_goto(nxt)


func _on_continue() -> void:
	_goto(String(_node.get("next", "")))


func _finish() -> void:
	if _finished:
		return
	_finished = true
	_timer.stop()
	GameState.input_locked = false
	if _on_done.is_valid():
		_on_done.call()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if _finished:
		return
	if not (event.is_action_pressed("interact") or event.is_action_pressed("ui_accept")):
		return
	get_viewport().set_input_as_handled()
	if _typing:
		_complete()
	elif _cont_btn.visible:
		_on_continue()
	elif _end_btn.visible:
		_finish()
