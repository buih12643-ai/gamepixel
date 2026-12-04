extends CanvasLayer
## Bảng nhiệm vụ: khung nhỏ góc phải hiện nhiệm vụ đang làm; nhấn J mở danh sách đầy đủ.

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const QuestData := preload("res://scripts/quest/quest_data.gd")

var _mini: PanelContainer
var _mini_label: Label
var _full: PanelContainer
var _full_box: VBoxContainer


func _ready() -> void:
	layer = 4
	var root := Control.new()
	root.theme = UiTheme.get_theme()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_mini = UiTheme.panel("panel_main", 14, Vector4(16, 12, 16, 12))
	_mini.position = Vector2(1280 - 330, 14)
	_mini.custom_minimum_size = Vector2(316, 0)
	root.add_child(_mini)
	_mini_label = UiTheme.label("", 18, UiTheme.TEXT, "semibold", 3)
	_mini_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mini_label.custom_minimum_size = Vector2(284, 0)
	_mini.add_child(_mini_label)

	_full = UiTheme.panel("panel_main", 14, Vector4(26, 20, 26, 20))
	_full.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_full.offset_left = -300
	_full.offset_right = 300
	_full.offset_top = -220
	_full.offset_bottom = 220
	_full.visible = false
	root.add_child(_full)
	_full_box = VBoxContainer.new()
	_full_box.add_theme_constant_override("separation", 8)
	_full.add_child(_full_box)

	GameState.quest_changed.connect(_refresh)
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if GameState.input_locked:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_J:
		_full.visible = not _full.visible
		_refresh()


func _refresh() -> void:
	var cur: Dictionary = GameState.quest_current()
	if cur.is_empty():
		_mini_label.text = "Nhiệm Vụ: đã hoàn thành tất cả"
	else:
		var status := "Chưa nhận (gặp tiên trưởng)" if not GameState.quest_accepted and String(cur["goal"]["type"]) == "kill" else _progress_text(cur)
		_mini_label.text = "Nhiệm vụ: %s\n%s\n%s" % [cur["title"], cur["desc"], status]
	if not _full.visible:
		return
	for c in _full_box.get_children():
		_full_box.remove_child(c)
		c.queue_free()
	_full_box.add_child(UiTheme.label("Nhiệm Vụ Tân Thủ", 26, UiTheme.GOLD, "bold", 4))
	for i in QuestData.QUESTS.size():
		var q: Dictionary = QuestData.QUESTS[i]
		var mark := "[Xong]" if i < GameState.quest_index else ("[>]" if i == GameState.quest_index else "[ ]")
		var col := UiTheme.TEXT_DIM if i > GameState.quest_index else (UiTheme.GOLD_LIGHT if i == GameState.quest_index else UiTheme.TEXT)
		var l := UiTheme.label("%s %s — %s" % [mark, q["title"], q["desc"]], 18, col, "regular")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(540, 0)
		_full_box.add_child(l)
	var rw := UiTheme.label("Nhấn J để đóng.", 16, UiTheme.TEXT_DIM, "regular")
	_full_box.add_child(rw)


func _progress_text(q: Dictionary) -> String:
	var g: Dictionary = q["goal"]
	if String(g["type"]) == "kill":
		return "Tiến độ: %d/%d" % [GameState.quest_progress, int(g["count"])]
	if String(g["type"]) == "talk":
		return "Gặp tiên trưởng để báo cáo."
	return "Đang thực hiện."
