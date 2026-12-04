extends CanvasLayer
## HUD Pixel Art tiên hiệp: bảng trạng thái (tên, linh căn, cảnh giới, HP/MP/Tu vi), nút + hộp xác nhận đột phá chủ động,
## hộp thoại NPC, gợi ý phím, trạng thái đang tu luyện và biểu ngữ "ĐỘT PHÁ THÀNH CÔNG" đồng bộ với hiệu ứng bùng sáng.

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const BarScript := preload("res://scripts/ui/pixel_bar.gd")

var name_label: Label
var root_label: Label
var realm_label: Label
var hp_bar: Control
var mp_bar: Control
var qi_bar: Control
var cultivate_label: Label
var breakthrough_btn: Button
var confirm_dialog: Control
var dialog_panel: PanelContainer
var dialog_speaker: Label
var dialog_label: Label
var banner: Control
var banner_sub: Label
var flash_rect: ColorRect

var _dialog_tween: Tween
var _last_qi := -1
var _root: Control


func _ready() -> void:
	_root = Control.new()
	_root.theme = UiTheme.get_theme()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_build_status_panel()
	_build_hint_bar()
	_build_dialog()
	_build_confirm()
	_build_banner()

	flash_rect = ColorRect.new()
	flash_rect.color = Color(1.0, 0.97, 0.88, 0.0)
	flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(flash_rect)

	GameState.stats_changed.connect(_refresh)
	GameState.breakthrough_ready_changed.connect(_on_ready_changed)
	GameState.dialogue_requested.connect(show_dialogue)
	GameState.meditation_changed.connect(_on_meditation_changed)
	GameState.breakthrough_performed.connect(_on_breakthrough_performed)
	_refresh()
	_on_ready_changed(GameState.can_breakthrough)
	_on_meditation_changed(GameState.is_meditating)


# ------------------------------------------------------------------ bảng trạng thái
func _build_status_panel() -> void:
	var panel := UiTheme.panel("panel_main", 14, Vector4(24, 20, 24, 20))
	panel.position = Vector2(14, 14)
	_root.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	panel.add_child(box)

	name_label = UiTheme.label("", 26, UiTheme.GOLD, "bold", 4)
	box.add_child(name_label)
	root_label = UiTheme.label("", 19, UiTheme.TEXT, "semibold", 3)
	box.add_child(root_label)
	realm_label = UiTheme.label("", 19, Color(0.98, 0.88, 0.5), "semibold", 3)
	box.add_child(realm_label)

	hp_bar = _make_bar("bar_hp", box)
	mp_bar = _make_bar("bar_mp", box)
	qi_bar = _make_bar("bar_qi", box)

	cultivate_label = UiTheme.label("Đang thiền định · Q hoặc phím di chuyển để đứng dậy", 16, Color(0.6, 1.0, 0.9), "semibold", 3)
	cultivate_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cultivate_label.custom_minimum_size = Vector2(300, 0)
	box.add_child(cultivate_label)

	breakthrough_btn = UiTheme.make_button("Đột Phá Cảnh Giới", _on_breakthrough_pressed, Vector2(300, 52))
	breakthrough_btn.visible = false
	box.add_child(breakthrough_btn)


func _on_breakthrough_pressed() -> void:
	if GameState.can_breakthrough:
		confirm_dialog.visible = true


func _on_confirm_ok() -> void:
	confirm_dialog.visible = false
	GameState.confirm_breakthrough()


func _make_bar(fill_name: String, parent: Control) -> Control:
	var bar := Control.new()
	bar.set_script(BarScript)
	bar.custom_minimum_size = Vector2(304, 30)
	parent.add_child(bar)
	bar.call("setup", fill_name, 15)
	return bar


func _build_hint_bar() -> void:
	var p := UiTheme.panel("panel_soft", 14, Vector4(22, 10, 22, 10))
	p.position = Vector2(14, 662)
	_root.add_child(p)
	p.add_child(UiTheme.label("WASD: Di chuyển · E: Tương tác · Q: Thiền · Space: Đánh · C: Thuộc tính · J: Nhiệm vụ", 16, Color(1, 1, 1, 0.85), "semibold"))


func _build_dialog() -> void:
	dialog_panel = UiTheme.panel("panel_main", 14, Vector4(30, 20, 30, 20))
	dialog_panel.position = Vector2(220, 540)
	dialog_panel.custom_minimum_size = Vector2(840, 118)
	dialog_panel.visible = false
	_root.add_child(dialog_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	dialog_panel.add_child(v)
	dialog_speaker = UiTheme.label("", 24, UiTheme.GOLD, "bold", 4)
	v.add_child(dialog_speaker)
	dialog_label = UiTheme.label("", 21, UiTheme.TEXT, "regular")
	dialog_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_label.custom_minimum_size = Vector2(780, 0)
	v.add_child(dialog_label)


func _build_confirm() -> void:
	confirm_dialog = Control.new()
	confirm_dialog.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	confirm_dialog.visible = false
	_root.add_child(confirm_dialog)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.01, 0.08, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	confirm_dialog.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	confirm_dialog.add_child(center)
	var p := UiTheme.panel("panel_main", 14, Vector4(36, 30, 36, 30))
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	p.add_child(v)
	var t := UiTheme.label("ĐỘT PHÁ", 32, UiTheme.GOLD, "bold", 5)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var msg := UiTheme.label("Tu vi đã đủ điều kiện. Bạn có muốn xác nhận đột phá ngay bây giờ?", 21, UiTheme.TEXT, "regular")
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.custom_minimum_size = Vector2(480, 0)
	msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(msg)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	v.add_child(row)
	var ok := UiTheme.make_button("Xác Nhận Đột Phá", _on_confirm_ok, Vector2(240, 56))
	row.add_child(ok)
	var cancel := UiTheme.make_button("Để Sau", func(): confirm_dialog.visible = false, Vector2(200, 56))
	row.add_child(cancel)


func _build_banner() -> void:
	banner = Control.new()
	banner.size = Vector2(700, 150)
	banner.position = Vector2(290, 70)
	banner.pivot_offset = banner.size / 2.0
	banner.modulate.a = 0.0
	banner.visible = false
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(banner)
	var np := NinePatchRect.new()
	np.texture = UiTheme.tex2x("banner")
	np.patch_margin_left = 46
	np.patch_margin_right = 46
	np.patch_margin_top = 0
	np.patch_margin_bottom = 0
	np.size = Vector2(700, 96)
	np.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(np)
	var title := UiTheme.label("ĐỘT PHÁ THÀNH CÔNG", 40, Color(1.0, 0.93, 0.6), "bold", 6)
	title.size = Vector2(700, 96)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(title)
	banner_sub = UiTheme.label("", 30, Color(0.7, 1.0, 0.92), "bold", 5)
	banner_sub.position = Vector2(0, 100)
	banner_sub.size = Vector2(700, 44)
	banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(banner_sub)


# ------------------------------------------------------------------ cập nhật
func _refresh() -> void:
	name_label.text = GameState.player_name
	root_label.text = "Linh căn: %s" % GameState.root_text()
	root_label.add_theme_color_override("font_color", GameState.root_color().lightened(0.25))
	realm_label.text = "Cảnh giới: %s" % GameState.realm_text()
	hp_bar.call("set_values", GameState.hp, GameState.max_hp, "HP  %d / %d" % [GameState.hp, GameState.max_hp])
	mp_bar.call("set_values", GameState.mp, GameState.max_mp, "MP  %d / %d" % [GameState.mp, GameState.max_mp])
	qi_bar.call("set_values", GameState.qi, GameState.qi_needed, "Tu vi  %d / %d" % [GameState.qi, GameState.qi_needed])
	if _last_qi >= 0 and GameState.qi > _last_qi:
		qi_bar.call("pulse")
	_last_qi = GameState.qi


func _on_ready_changed(ready: bool) -> void:
	breakthrough_btn.visible = ready
	if not ready:
		confirm_dialog.visible = false


func _on_meditation_changed(active: bool) -> void:
	cultivate_label.visible = active


func _on_breakthrough_performed(realm_text: String, is_major: bool) -> void:
	# đồng bộ với thời điểm bùng sáng của hiệu ứng (sau giai đoạn hội tụ ~1.25s)
	var tw := create_tween()
	tw.tween_interval(1.25)
	tw.tween_callback(_show_banner.bind(realm_text, is_major))


func _show_banner(realm_text: String, is_major: bool) -> void:
	banner_sub.text = ("Đại cảnh giới mới: " if is_major else "Đạt tới ") + realm_text
	banner.visible = true
	banner.modulate.a = 0.0
	banner.scale = Vector2(0.6, 0.6)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(banner, "modulate:a", 1.0, 0.25)
	tw.tween_property(banner, "scale", Vector2(1, 1), 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(2.6)
	tw.chain().tween_property(banner, "modulate:a", 0.0, 0.7)
	tw.chain().tween_callback(func(): banner.visible = false)
	flash_rect.color = Color(1.0, 0.97, 0.88, 0.0)
	var f := create_tween()
	f.tween_property(flash_rect, "color:a", 0.38, 0.06)
	f.tween_property(flash_rect, "color:a", 0.0, 0.55)


func show_dialogue(speaker: String, text: String) -> void:
	dialog_speaker.text = speaker
	dialog_label.text = text
	dialog_panel.visible = true
	if _dialog_tween != null and _dialog_tween.is_valid():
		_dialog_tween.kill()
	_dialog_tween = create_tween()
	_dialog_tween.tween_interval(4.5)
	_dialog_tween.tween_callback(func(): dialog_panel.visible = false)
