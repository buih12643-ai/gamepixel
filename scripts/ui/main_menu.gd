extends Control
## Menu chính phong cách tiên hiệp: nền tiên giới nhiều lớp (mây trôi, đảo nổi, trăng, sao nhấp nháy, linh khí),
## logo nổi bật, 4 nút (Bắt đầu / Tiếp tục / Cài đặt / Thoát) có hiệu ứng hover - nhấn - chuyển cảnh.

const Defs := preload("res://scripts/data/sprite_defs.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const SettingsStore := preload("res://scripts/data/settings_store.gd")
const MotesScript := preload("res://scripts/effects/ambient_motes.gd")

var _bg_root: Control
var _clouds: Array = []
var _islands: TextureRect
var _moon_glow: TextureRect
var _stars: Array = []
var _logo: TextureRect
var _t := 0.0
var _settings_root: Control
var _buttons: Array = []
var _toggle_buttons := {}


func _ready() -> void:
	theme = UiTheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	SettingsStore.apply_display()
	_build_background()
	_build_logo()
	_build_buttons()
	_build_settings()

	var footer := UiTheme.label("Giai đoạn 2 · Nâng cấp giao diện & hình ảnh · Godot 4", 15, Color(1, 1, 1, 0.6), "regular", 3)
	footer.position = Vector2(24, 690)
	add_child(footer)

	UiTheme.fade_in(self, 0.7)
	for b in _buttons:
		if not (b as Button).disabled:
			(b as Button).grab_focus()
			break


func _add_layer(layer_name: String) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = load(Defs.MENU_DIR + layer_name + ".png")
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.size = Vector2(1280, 720)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_root.add_child(tr)
	return tr


func _add_cloud_layer(layer_name: String, speed: float) -> void:
	var a := _add_layer(layer_name)
	var b := _add_layer(layer_name)
	_clouds.append({"a": a, "b": b, "speed": speed, "off": randf() * 1280.0})


func _build_background() -> void:
	_bg_root = Control.new()
	_bg_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg_root)
	_add_layer("sky")

	# quầng sáng trăng (cộng sáng)
	_moon_glow = TextureRect.new()
	_moon_glow.texture = load(Defs.QI_FX_DIR + "glow.png")
	_moon_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_moon_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_moon_glow.size = Vector2(620, 620)
	_moon_glow.position = Vector2(1128, 176) - _moon_glow.size * 0.5
	_moon_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_moon_glow.material = add_mat
	_bg_root.add_child(_moon_glow)

	# sao nhấp nháy (sprite sao 4 cánh)
	var star_atlas := AtlasTexture.new()
	star_atlas.atlas = load(Defs.QI_FX_DIR + "quang.png")
	star_atlas.region = Rect2(0, 0, 16, 16)
	for i in 22:
		var s := TextureRect.new()
		s.texture = star_atlas
		s.size = Vector2(16, 16)
		s.position = Vector2(randf_range(10, 1000), randf_range(8, 250))
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bg_root.add_child(s)
		_stars.append({"node": s, "phase": randf() * TAU, "speed": randf_range(0.8, 2.2)})

	_add_layer("far")
	_add_cloud_layer("clouds_b", 4.0)
	_islands = _add_layer("islands")
	_add_cloud_layer("clouds_c", 7.0)
	_add_layer("mid")
	_add_cloud_layer("clouds_a", 12.0)
	_add_layer("fore")

	var motes := Node2D.new()
	motes.set_script(MotesScript)
	add_child(motes)


func _build_logo() -> void:
	_logo = TextureRect.new()
	_logo.texture = load(Defs.UI_DIR + "logo.png")
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_SCALE
	_logo.size = Vector2(660, 252)
	_logo.position = Vector2(310, 14)
	_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_logo)
	var tw := create_tween().set_loops()
	tw.tween_property(_logo, "position:y", 22.0, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(_logo, "position:y", 14.0, 2.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var sub := UiTheme.label("Nghịch thiên cải mệnh · Thành đạo trường sinh", 24, Color(1.0, 0.93, 0.8), "semibold", 5)
	sub.position = Vector2(0, 272)
	sub.size = Vector2(1280, 30)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(sub)


func _build_buttons() -> void:
	var panel := UiTheme.panel("panel_soft", 14, Vector4(34, 30, 34, 30))
	panel.position = Vector2(84, 338)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	var has_save := GameState.has_saved_game or FileAccess.file_exists(GameState.SAVE_PATH)
	var defs := [
		["Bắt Đầu Hành Trình", _on_start, true],
		["Tiếp Tục Hành Trình" if has_save else "Tiếp Tục (chưa có dữ liệu)", _on_continue, has_save],
		["Cài Đặt", _open_settings, true],
		["Thoát Game", _on_quit, true],
	]
	var delay := 0.0
	for d in defs:
		var b := UiTheme.make_button(String(d[0]), d[1], Vector2(340, 62))
		b.disabled = not bool(d[2])
		box.add_child(b)
		_buttons.append(b)
		b.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_interval(0.35 + delay)
		tw.tween_property(b, "modulate:a", 1.0, 0.4)
		delay += 0.12


func _build_settings() -> void:
	_settings_root = Control.new()
	_settings_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings_root.visible = false
	add_child(_settings_root)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.01, 0.08, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings_root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings_root.add_child(center)
	var panel := UiTheme.panel("panel_main", 14, Vector4(40, 34, 40, 34))
	center.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 16)
	panel.add_child(v)
	var title := UiTheme.label("CÀI ĐẶT", 34, UiTheme.GOLD, "bold", 5)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(title)
	var div := TextureRect.new()
	div.texture = UiTheme.tex2x("divider")
	div.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	v.add_child(div)

	_add_toggle_row(v, "fullscreen", "Chế độ toàn màn hình", false)
	_add_toggle_row(v, "vsync", "Đồng bộ dọc (VSync)", true)
	_add_toggle_row(v, "screen_shake", "Rung màn hình khi đột phá", true)
	_add_density_row(v)

	var close := UiTheme.make_button("Đóng", _close_settings, Vector2(0, 56))
	v.add_child(close)


func _add_toggle_row(parent: Control, key: String, text: String, default_value: bool) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(520, 0)
	var l := UiTheme.label(text, 22, UiTheme.TEXT, "semibold")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	var b := UiTheme.make_button("", func(): _on_toggle(key), Vector2(150, 50))
	row.add_child(b)
	parent.add_child(row)
	_toggle_buttons[key] = {"btn": b, "default": default_value}
	_refresh_toggle(key)


func _add_density_row(parent: Control) -> void:
	var row := HBoxContainer.new()
	var l := UiTheme.label("Mật độ hiệu ứng linh khí", 22, UiTheme.TEXT, "semibold")
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	var b := UiTheme.make_button("", _on_density, Vector2(150, 50))
	row.add_child(b)
	parent.add_child(row)
	_toggle_buttons["density"] = {"btn": b, "default": 1}
	_refresh_density()


func _refresh_toggle(key: String) -> void:
	var info: Dictionary = _toggle_buttons[key]
	var on := bool(SettingsStore.get_value(key, info["default"]))
	(info["btn"] as Button).text = "Bật" if on else "Tắt"


func _refresh_density() -> void:
	var idx := clampi(int(SettingsStore.get_value("qi_density", 1)), 0, SettingsStore.DENSITY_NAMES.size() - 1)
	((_toggle_buttons["density"] as Dictionary)["btn"] as Button).text = String(SettingsStore.DENSITY_NAMES[idx])


func _on_toggle(key: String) -> void:
	var info: Dictionary = _toggle_buttons[key]
	var cur := bool(SettingsStore.get_value(key, info["default"]))
	SettingsStore.set_value(key, not cur)
	_refresh_toggle(key)
	SettingsStore.apply_display()


func _on_density() -> void:
	var idx := clampi(int(SettingsStore.get_value("qi_density", 1)), 0, SettingsStore.DENSITY_NAMES.size() - 1)
	idx = (idx + 1) % SettingsStore.DENSITY_NAMES.size()
	SettingsStore.set_value("qi_density", idx)
	_refresh_density()


func _open_settings() -> void:
	_settings_root.visible = true
	_settings_root.modulate.a = 0.0
	create_tween().tween_property(_settings_root, "modulate:a", 1.0, 0.18)


func _close_settings() -> void:
	_settings_root.visible = false
	for b in _buttons:
		if not (b as Button).disabled:
			(b as Button).grab_focus()
			break


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _settings_root.visible:
		_close_settings()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_t += delta
	for c in _clouds:
		c["off"] = fposmod(float(c["off"]) + float(c["speed"]) * delta, 1280.0)
		var off := float(c["off"])
		var ca: Control = c["a"]
		var cb: Control = c["b"]
		ca.position.x = -off
		cb.position.x = 1280.0 - off
	_islands.position.y = roundf(sin(_t * 0.7) * 6.0 / 4.0) * 4.0
	var pulse := 0.5 + 0.5 * sin(_t * 0.9)
	_moon_glow.modulate = Color(1.0, 0.9, 0.78, 0.28 + 0.14 * pulse)
	for s in _stars:
		var a := 0.25 + 0.75 * absf(sin(_t * float(s["speed"]) + float(s["phase"])))
		var sn: Control = s["node"]
		sn.modulate.a = a


func _on_start() -> void:
	UiTheme.fade_to_scene(self, "res://scenes/character_creation.tscn")


func _on_continue() -> void:
	if GameState.load_game():
		UiTheme.fade_to_scene(self, "res://scenes/world/map_start.tscn")


func _on_quit() -> void:
	get_tree().quit()
