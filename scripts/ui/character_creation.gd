extends Control
## Giao diện TẠO NHÂN VẬT (thiết kế lại hoàn toàn, giữ nguyên dữ liệu ngoại hình và luồng GameState.create_character):
## - Khu vực xem trước LỚN (nhân vật phóng 5x), xem 4 hướng (nút + kéo chuột), 3 trạng thái: Đứng / Bước đi / Thiền
##   (thiền: ngồi xếp bằng thật + hiệu ứng hấp thụ linh khí).
## - Giới tính Nam/Nữ (sprite riêng), 7 nhóm tùy chỉnh: khuôn mặt, mắt (+màu mắt), tóc (+màu tóc), da,
##   trang phục (+màu), phụ kiện, hào quang. Mỗi lựa chọn có ảnh thu nhỏ thật từ sprite sheet.

const Catalog := preload("res://scripts/data/appearance_catalog.gd")
const Factory := preload("res://scripts/entities/sprite_factory.gd")
const Defs := preload("res://scripts/data/sprite_defs.gd")
const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const Rig := preload("res://scripts/entities/character_rig.gd")
const QiFx := preload("res://scripts/effects/qi_absorb_effect.gd")
const MotesScript := preload("res://scripts/effects/ambient_motes.gd")

const TABS := [
	{"id": "face", "title": "Khuôn Mặt", "icon": "face"},
	{"id": "eyes", "title": "Đôi Mắt", "icon": "eye"},
	{"id": "hair", "title": "Mái Tóc", "icon": "hair"},
	{"id": "skin", "title": "Làn Da", "icon": "skin"},
	{"id": "outfit", "title": "Trang Phục", "icon": "outfit"},
	{"id": "acc", "title": "Phụ Kiện", "icon": "accessory"},
	{"id": "aura", "title": "Hào Quang", "icon": "aura"},
]
const FACINGS := ["down", "right", "up", "left"]
const FACING_LABELS := {"down": "Trước", "right": "Phải", "up": "Sau", "left": "Trái"}
const STATES := [
	{"id": "stand", "title": "Đứng"},
	{"id": "walk", "title": "Bước đi"},
	{"id": "meditate", "title": "Thiền"},
]
const VP_SIZE := Vector2i(400, 440)
const FEET := Vector2(200, 382)
const MAP_PATH := "res://scenes/world/map_start.tscn"

var draft_app: Dictionary = Catalog.default_appearance()
var preview_facing := "down"
var preview_state := "stand"
var current_tab := "face"

var rig: Node2D
var qi_fx: Node2D
var name_edit: LineEdit
var options_box: VBoxContainer
var options_scroll: ScrollContainer
var title_label: Label
var summary_box: VBoxContainer
var tab_buttons := {}
var gender_buttons := {}
var facing_buttons := {}
var state_buttons := {}
var _drag_accum := 0.0
var _ring_spr: Sprite2D
var start_button: Button
var status_label: Label
var _confirming := false


func _ready() -> void:
	theme = UiTheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	draft_app = Catalog.sanitize_appearance(GameState.appearance)
	_build_backdrop()

	var root := MarginContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("margin_left", 20)
	root.add_theme_constant_override("margin_right", 20)
	root.add_theme_constant_override("margin_top", 8)
	root.add_theme_constant_override("margin_bottom", 10)
	add_child(root)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	root.add_child(col)

	var title := UiTheme.label("TẠO NHÂN VẬT", 34, UiTheme.GOLD, "bold", 5)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)

	var main := HBoxContainer.new()
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 14)
	col.add_child(main)
	main.add_child(_build_options_panel())
	main.add_child(_build_preview_panel())
	main.add_child(_build_side_panel())

	col.add_child(_build_bottom_bar())

	_apply_all()
	UiTheme.fade_in(self, 0.5)


# ------------------------------------------------------------------ nền
func _build_backdrop() -> void:
	for n in ["sky", "far", "mid", "fore"]:
		var tr := TextureRect.new()
		tr.texture = load(Defs.MENU_DIR + n + ".png")
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.size = Vector2(1280, 720)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(tr)
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.02, 0.12, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dim)
	var motes := Node2D.new()
	motes.set_script(MotesScript)
	motes.set("count", 22)
	add_child(motes)


# ------------------------------------------------------------------ cột xem trước
func _build_preview_panel() -> Control:
	var wrap := VBoxContainer.new()
	wrap.add_theme_constant_override("separation", 8)
	wrap.custom_minimum_size = Vector2(424, 0)

	var frame := UiTheme.panel("panel_main", 14, Vector4(12, 12, 12, 12))
	wrap.add_child(frame)
	var holder := Control.new()
	holder.custom_minimum_size = Vector2(VP_SIZE)
	frame.add_child(holder)

	var vpc := SubViewportContainer.new()
	vpc.size = Vector2(VP_SIZE)
	vpc.mouse_filter = Control.MOUSE_FILTER_STOP
	vpc.gui_input.connect(_on_preview_input)
	holder.add_child(vpc)
	var vp := SubViewport.new()
	vp.size = VP_SIZE
	vp.transparent_bg = false
	vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vpc.add_child(vp)

	# nền sân khấu lấy từ chính nền tiên giới (cùng phong cách Pixel Art)
	for n in ["sky", "far", "clouds_c"]:
		var at := AtlasTexture.new()
		at.atlas = load(Defs.MENU_DIR + n + ".png")
		at.region = Rect2(110, 0, 100, 117)
		var tr := TextureRect.new()
		tr.texture = at
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.size = Vector2(VP_SIZE.x, VP_SIZE.y - 2)
		vp.add_child(tr)
	var floor_dim := ColorRect.new()
	floor_dim.color = Color(0.1, 0.06, 0.2, 0.35)
	floor_dim.size = Vector2(VP_SIZE)
	vp.add_child(floor_dim)

	# pháp trận bệ đứng
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	var ring_root := Node2D.new()
	ring_root.position = FEET + Vector2(0, -4)
	ring_root.scale = Vector2(3.3, 1.25)
	_ring_spr = Sprite2D.new()
	_ring_spr.texture = load(Defs.QI_FX_DIR + "formation.png")
	_ring_spr.material = add_mat
	_ring_spr.modulate = Color(1.0, 0.85, 0.45, 0.5)
	ring_root.add_child(_ring_spr)
	vp.add_child(ring_root)

	# lớp hiệu ứng sau -> nhân vật -> lớp hiệu ứng trước
	var fx_back := Node2D.new()
	fx_back.position = FEET
	fx_back.scale = Vector2(2, 2)
	vp.add_child(fx_back)
	qi_fx = QiFx.new()
	fx_back.add_child(qi_fx)

	var char_anchor := Node2D.new()
	char_anchor.position = FEET
	char_anchor.scale = Vector2(5, 5)
	vp.add_child(char_anchor)
	char_anchor.add_child(Factory.make_shadow())
	rig = Rig.new()
	char_anchor.add_child(rig)
	rig.stand_finished.connect(func(): rig.set_walking(preview_state == "walk"))

	var fx_front := Node2D.new()
	fx_front.position = FEET
	fx_front.scale = Vector2(2, 2)
	vp.add_child(fx_front)
	fx_front.add_child(qi_fx.front_painter)
	qi_fx.configure("")

	var hint := UiTheme.label("Kéo chuột để xoay nhân vật", 15, Color(1, 1, 1, 0.55), "regular", 3)
	hint.position = Vector2(0, 8)
	hint.size = Vector2(VP_SIZE.x, 20)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vp.add_child(hint)

	# hàng nút hướng nhìn
	var dir_row := HBoxContainer.new()
	dir_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dir_row.add_theme_constant_override("separation", 8)
	wrap.add_child(dir_row)
	var l_arrow := _icon_button("arrow_l", func(): _rotate(-1))
	dir_row.add_child(l_arrow)
	for f in FACINGS:
		var b := UiTheme.make_button(String(FACING_LABELS[f]), func(): _set_facing(f), Vector2(78, 42))
		b.add_theme_font_size_override("font_size", 18)
		dir_row.add_child(b)
		facing_buttons[f] = b
	dir_row.add_child(_icon_button("arrow_r", func(): _rotate(1)))

	# hàng trạng thái xem trước
	var st_row := HBoxContainer.new()
	st_row.alignment = BoxContainer.ALIGNMENT_CENTER
	st_row.add_theme_constant_override("separation", 8)
	wrap.add_child(st_row)
	for s in STATES:
		var sid: String = s["id"]
		var b2 := UiTheme.make_button(String(s["title"]), func(): _set_state(sid), Vector2(112, 42))
		b2.add_theme_font_size_override("font_size", 19)
		st_row.add_child(b2)
		state_buttons[sid] = b2
	return wrap


func _icon_button(icon_name: String, cb: Callable) -> Button:
	var b := UiTheme.make_button("", cb, Vector2(42, 42))
	var ic := TextureRect.new()
	ic.texture = UiTheme.tex2x("icon_" + icon_name)
	ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(ic)
	return b


# ------------------------------------------------------------------ cột tùy chỉnh (trái)
func _build_options_panel() -> Control:
	var panel := UiTheme.panel("panel_main", 14, Vector4(18, 16, 18, 16))
	panel.custom_minimum_size = Vector2(500, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	v.add_child(tabs)
	for t in TABS:
		var tid: String = t["id"]
		var b := Button.new()
		b.custom_minimum_size = Vector2(60, 60)
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = String(t["title"])
		b.pressed.connect(func(): _select_tab(tid))
		var ic := TextureRect.new()
		ic.texture = UiTheme.tex2x("icon_" + String(t["icon"]))
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		ic.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(ic)
		UiTheme.animate_button(b)
		tabs.add_child(b)
		tab_buttons[tid] = b

	title_label = UiTheme.label("", 28, UiTheme.GOLD, "bold", 4)
	v.add_child(title_label)

	options_scroll = ScrollContainer.new()
	options_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	options_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(options_scroll)
	options_box = VBoxContainer.new()
	options_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	options_box.add_theme_constant_override("separation", 12)
	options_scroll.add_child(options_box)
	return panel


# ------------------------------------------------------------------ cột thông tin (phải)
func _build_side_panel() -> Control:
	var panel := UiTheme.panel("panel_main", 14, Vector4(18, 16, 18, 16))
	panel.custom_minimum_size = Vector2(272, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	panel.add_child(v)

	v.add_child(UiTheme.label("Giới Tính", 24, UiTheme.GOLD, "bold", 4))
	var gr := HBoxContainer.new()
	gr.add_theme_constant_override("separation", 8)
	v.add_child(gr)
	for g in Catalog.GENDERS:
		var gid: String = g
		var b := Button.new()
		b.custom_minimum_size = Vector2(112, 70)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func(): _set_gender(gid))
		var ic := TextureRect.new()
		ic.texture = UiTheme.tex2x("icon_" + gid)
		ic.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		ic.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		ic.offset_top = 8
		ic.offset_bottom = 42
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(ic)
		var tl := UiTheme.label(String(Catalog.GENDER_LABELS[gid]), 18, UiTheme.TEXT, "bold", 3)
		tl.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		tl.offset_top = -26
		tl.offset_bottom = -4
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(tl)
		UiTheme.animate_button(b)
		gr.add_child(b)
		gender_buttons[gid] = b

	v.add_child(UiTheme.label("Đạo Hiệu", 24, UiTheme.GOLD, "bold", 4))
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Nhập đạo hiệu..."
	name_edit.max_length = 16
	name_edit.custom_minimum_size = Vector2(0, 48)
	name_edit.text = GameState.player_name if GameState.player_name != "Vô Danh" else ""
	name_edit.text_submitted.connect(func(_t: String): _on_confirm())
	name_edit.text_changed.connect(func(_t: String): _clear_message(status_label.text))
	v.add_child(name_edit)

	var div := TextureRect.new()
	div.texture = UiTheme.tex2x("divider")
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	div.custom_minimum_size = Vector2(0, 12)
	v.add_child(div)

	v.add_child(UiTheme.label("Tóm Tắt", 24, UiTheme.GOLD, "bold", 4))
	summary_box = VBoxContainer.new()
	summary_box.add_theme_constant_override("separation", 2)
	summary_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(summary_box)

	v.add_child(UiTheme.make_button("Ngẫu Nhiên", _randomize, Vector2(0, 52)))
	return panel


func _build_bottom_bar() -> Control:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 16)
	bar.custom_minimum_size = Vector2(0, 58)
	bar.add_child(UiTheme.make_button("Quay Lại", func(): UiTheme.fade_to_scene(self, "res://scenes/main_menu.tscn"), Vector2(200, 56)))
	# vùng thông báo (lỗi đạo hiệu / lỗi lưu) nằm giữa hai nút
	status_label = UiTheme.label("", 19, Color(1.0, 0.6, 0.5), "semibold", 3)
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.clip_text = true
	bar.add_child(status_label)
	start_button = _make_start_button()
	bar.add_child(start_button)
	return bar


## Nút BẮT ĐẦU TU TIÊN: viền vàng kim, nền tím đậm, chữ vàng sáng, phát sáng khi rê chuột.
func _make_start_button() -> Button:
	var b := Button.new()
	b.text = "BẮT ĐẦU TU TIÊN"
	b.custom_minimum_size = Vector2(420, 56)
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_override("font", UiTheme.font("bold"))
	b.add_theme_font_size_override("font_size", 28)
	b.add_theme_color_override("font_color", UiTheme.GOLD_LIGHT)
	b.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.85))
	b.add_theme_color_override("font_focus_color", UiTheme.GOLD_LIGHT)
	b.add_theme_color_override("font_pressed_color", UiTheme.GOLD)
	b.add_theme_color_override("font_disabled_color", Color(0.6, 0.55, 0.45))
	b.add_theme_color_override("font_outline_color", Color(0.1, 0.03, 0.2))
	b.add_theme_constant_override("outline_size", 4)
	b.add_theme_stylebox_override("normal", _start_style(Color(0.22, 0.08, 0.40), UiTheme.GOLD, 7, 0.35))
	b.add_theme_stylebox_override("focus", _start_style(Color(0.26, 0.10, 0.46), UiTheme.GOLD_LIGHT, 12, 0.55))
	b.add_theme_stylebox_override("hover", _start_style(Color(0.32, 0.13, 0.55), UiTheme.GOLD_LIGHT, 18, 0.75))
	b.add_theme_stylebox_override("pressed", _start_style(Color(0.14, 0.05, 0.27), UiTheme.GOLD, 4, 0.3))
	b.add_theme_stylebox_override("disabled", _start_style(Color(0.15, 0.1, 0.22), Color(0.45, 0.4, 0.3), 0, 0.0))
	b.pressed.connect(_on_confirm)
	UiTheme.animate_button(b)
	# nhịp sáng nhẹ để nút nổi bật (dùng modulate, tách biệt hiệu ứng hover dùng self_modulate)
	var tw := b.create_tween().set_loops()
	tw.tween_property(b, "modulate", Color(1.12, 1.08, 1.0), 1.1).set_trans(Tween.TRANS_SINE)
	tw.tween_property(b, "modulate", Color.WHITE, 1.1).set_trans(Tween.TRANS_SINE)
	return b


func _start_style(bg: Color, border: Color, glow: int, glow_alpha: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(3)
	sb.shadow_color = Color(1.0, 0.82, 0.35, glow_alpha)
	sb.shadow_size = glow
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 6
	sb.content_margin_bottom = 8
	return sb


# ------------------------------------------------------------------ cập nhật trạng thái
func _apply_all() -> void:
	rig.set_appearance(draft_app)
	rig.set_facing(preview_facing)
	_refresh_buttons()
	_rebuild_options()
	_refresh_summary()


func _refresh_buttons() -> void:
	for tid in tab_buttons:
		_style_selectable(tab_buttons[tid], tid == current_tab)
	for gid in gender_buttons:
		_style_selectable(gender_buttons[gid], gid == String(draft_app["gender"]))
	for f in facing_buttons:
		(facing_buttons[f] as Button).modulate = Color(1.25, 1.15, 0.8) if f == preview_facing else Color.WHITE
	for s in state_buttons:
		(state_buttons[s] as Button).modulate = Color(1.25, 1.15, 0.8) if s == preview_state else Color.WHITE


func _style_selectable(b: Button, selected: bool) -> void:
	var st := "tile_selected" if selected else "tile_normal"
	b.add_theme_stylebox_override("normal", UiTheme.box(st, 6))
	b.add_theme_stylebox_override("hover", UiTheme.box("tile_selected" if selected else "tile_hover", 6))
	b.add_theme_stylebox_override("pressed", UiTheme.box("tile_pressed", 6))
	b.add_theme_stylebox_override("focus", UiTheme.box(st, 6))


func _select_tab(id: String) -> void:
	current_tab = id
	_refresh_buttons()
	_rebuild_options()


func _set_gender(g: String) -> void:
	if String(draft_app["gender"]) == g:
		return
	draft_app["gender"] = g
	draft_app = Catalog.sanitize_appearance(draft_app)
	_apply_all()


func _set_facing(f: String) -> void:
	preview_facing = f
	rig.set_facing(f)
	_refresh_buttons()


func _rotate(step: int) -> void:
	var i := FACINGS.find(preview_facing)
	i = (i + step + FACINGS.size()) % FACINGS.size()
	_set_facing(String(FACINGS[i]))


func _set_state(s: String) -> void:
	preview_state = s
	if s == "meditate":
		rig.set_walking(false)
		rig.begin_sit()
		qi_fx.set_active(true)
	else:
		qi_fx.set_active(false)
		rig.begin_stand()
		rig.set_walking(s == "walk")
	_refresh_buttons()


func _on_preview_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if (mm.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_drag_accum += mm.relative.x
			if absf(_drag_accum) > 34.0:
				_rotate(1 if _drag_accum < 0.0 else -1)
				_drag_accum = 0.0


func _process(delta: float) -> void:
	if rig == null:
		return
	qi_fx.set_center(rig.body_center() * 2.5) # nhân vật phóng 5x, lớp hiệu ứng phóng 2x
	if _ring_spr != null:
		_ring_spr.rotation += delta * 0.25


func _randomize() -> void:
	var g: String = Catalog.GENDERS[randi() % 2]
	draft_app = {
		"gender": g,
		"face_id": randi() % Catalog.FACE_NAMES.size(),
		"eye_style_id": randi() % Catalog.EYE_STYLE_NAMES.size(),
		"eye_color_id": randi() % Catalog.EYE_COLORS.size(),
		"hair_id": randi() % 8,
		"hair_color_id": randi() % Catalog.HAIR_COLORS.size(),
		"skin_tone_id": randi() % Catalog.SKIN_TONES.size(),
		"outfit_id": randi() % 3,
		"outfit_color_id": randi() % Catalog.OUTFIT_COLORS.size(),
		"accessory_id": randi() % Catalog.ACCESSORY_NAMES.size(),
		"aura_id": randi() % Catalog.AURA_NAMES.size(),
	}
	draft_app = Catalog.sanitize_appearance(draft_app)
	_apply_all()


func _pick(field: String, value: int) -> void:
	draft_app[field] = value
	draft_app = Catalog.sanitize_appearance(draft_app)
	rig.set_appearance(draft_app)
	var keep: int = options_scroll.scroll_vertical
	_rebuild_options()
	_refresh_summary()
	call_deferred("_restore_scroll", keep)


func _restore_scroll(v: int) -> void:
	options_scroll.scroll_vertical = v


# ------------------------------------------------------------------ danh sách lựa chọn
func _names(kind: String) -> Array:
	var male: bool = String(draft_app["gender"]) == "male"
	match kind:
		"face":
			return Catalog.FACE_NAMES
		"eyes":
			return Catalog.EYE_STYLE_NAMES
		"hair":
			return Catalog.MALE_HAIR_NAMES if male else Catalog.FEMALE_HAIR_NAMES
		"outfit":
			return Catalog.MALE_OUTFIT_NAMES if male else Catalog.FEMALE_OUTFIT_NAMES
		"acc":
			return Catalog.ACCESSORY_NAMES
		"aura":
			return Catalog.AURA_NAMES
	return []


func _rebuild_options() -> void:
	for c in options_box.get_children():
		options_box.remove_child(c)
		c.queue_free()
	for t in TABS:
		if String(t["id"]) == current_tab:
			title_label.text = String(t["title"])
	match current_tab:
		"face":
			_add_tiles("face", "face_id")
		"eyes":
			_add_tiles("eyes", "eye_style_id")
			_add_swatches("Màu mắt", Catalog.EYE_COLORS, "eye_color_id")
		"hair":
			_add_tiles("hair", "hair_id")
			_add_swatches("Màu tóc", Catalog.HAIR_COLORS, "hair_color_id")
		"skin":
			_add_swatches("Màu da", Catalog.SKIN_TONES, "skin_tone_id", 64)
		"outfit":
			_add_tiles("outfit", "outfit_id")
			_add_swatches("Màu trang phục", Catalog.OUTFIT_COLORS, "outfit_color_id")
		"acc":
			_add_tiles("acc", "accessory_id")
		"aura":
			_add_tiles("aura", "aura_id")


func _add_tiles(kind: String, field: String) -> void:
	var names := _names(kind)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	options_box.add_child(grid)
	var sel: int = int(draft_app[field])
	for i in names.size():
		var idx := i
		var tile := _make_tile(_thumb(kind, i), String(names[i]), idx == sel, func(): _pick(field, idx))
		grid.add_child(tile)


func _add_swatches(title: String, colors: Array, field: String, size: int = 46) -> void:
	options_box.add_child(UiTheme.label(title, 21, UiTheme.GOLD_LIGHT, "semibold", 3))
	var grid := GridContainer.new()
	grid.columns = 8 if size <= 46 else 6
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	options_box.add_child(grid)
	var sel: int = int(draft_app[field])
	for i in colors.size():
		var idx := i
		var item: Dictionary = colors[i]
		grid.add_child(_make_swatch(item["color"], String(item["name"]), idx == sel, func(): _pick(field, idx), size))
	var cur: Dictionary = colors[sel]
	options_box.add_child(UiTheme.label("Đang chọn: " + String(cur["name"]), 17, UiTheme.TEXT_DIM, "regular"))


func _make_tile(thumb: Control, text: String, selected: bool, on_pick: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(104, 138)
	b.focus_mode = Control.FOCUS_NONE
	_style_selectable(b, selected)
	b.pressed.connect(on_pick)
	thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	thumb.position = Vector2((104.0 - thumb.custom_minimum_size.x) / 2.0, 8)
	b.add_child(thumb)
	var lbl := UiTheme.label(text, 15, UiTheme.GOLD_LIGHT if selected else UiTheme.TEXT, "semibold")
	lbl.position = Vector2(4, 104)
	lbl.size = Vector2(96, 32)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(lbl)
	UiTheme.animate_button(b)
	return b


func _make_swatch(col: Color, tip: String, selected: bool, on_pick: Callable, size: int) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(size, size)
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = col
		sb.set_border_width_all(4 if selected else 2)
		sb.border_color = UiTheme.GOLD_LIGHT if selected else (UiTheme.GOLD if st == "hover" else Color(0.07, 0.05, 0.14))
		b.add_theme_stylebox_override(st, sb)
	b.pressed.connect(on_pick)
	UiTheme.animate_button(b)
	return b


# ------------------------------------------------------------------ ảnh thu nhỏ lấy từ sprite sheet thật
func _thumb(kind: String, i: int) -> Control:
	var g: String = String(draft_app["gender"])
	var skin: Color = Catalog.SKIN_TONES[draft_app["skin_tone_id"]]["color"]
	var hair_c: Color = Catalog.HAIR_COLORS[draft_app["hair_color_id"]]["color"]
	var eye_c: Color = Catalog.EYE_COLORS[draft_app["eye_color_id"]]["color"]
	var out_c: Color = Catalog.OUTFIT_COLORS[draft_app["outfit_color_id"]]["color"]
	var d := Defs.CHAR_DIR
	var hair_id: int = draft_app["hair_id"]
	var face_id: int = draft_app["face_id"]
	var eye_id: int = draft_app["eye_style_id"]
	var outfit_id: int = draft_app["outfit_id"]
	var acc_id: int = draft_app["accessory_id"]
	var white := Color.WHITE
	match kind:
		"face":
			return _stack([
				[d + "body_%s.png" % g, skin], [d + "face_%s_%d.png" % [g, i], skin], [d + "eyes_%s_%d.png" % [g, eye_id], eye_c],
				[d + "hairb_%s_%d.png" % [g, hair_id], hair_c], [d + "hair_%s_%d.png" % [g, hair_id], hair_c],
			], Rect2(6, 4, 36, 36), 2.4, true)
		"eyes":
			return _stack([
				[d + "face_%s_%d.png" % [g, face_id], skin], [d + "eyes_%s_%d.png" % [g, i], eye_c],
			], Rect2(12, 16, 24, 16), 3.6, false)
		"hair":
			return _stack([
				[d + "hairb_%s_%d.png" % [g, i], hair_c], [d + "body_%s.png" % g, skin], [d + "face_%s_%d.png" % [g, face_id], skin],
				[d + "eyes_%s_%d.png" % [g, eye_id], eye_c], [d + "hair_%s_%d.png" % [g, i], hair_c],
			], Rect2(4, 0, 40, 40), 2.2, true)
		"outfit":
			return _stack([
				[d + "body_%s.png" % g, skin], [d + "outfit_%s_%d.png" % [g, i], out_c], [d + "hands_%s.png" % g, skin],
			], Rect2(4, 28, 40, 42), 2.1, false)
		"acc":
			return _stack([
				[d + "accb_%d.png" % i, white], [d + "body_%s.png" % g, skin], [d + "outfit_%s_%d.png" % [g, outfit_id], out_c],
				[d + "hands_%s.png" % g, skin], [d + "accf_%d.png" % i, white],
			], Rect2(0, 10, 48, 60), 1.5, false)
		"aura":
			if i == 0:
				var none_ctl := Control.new()
				none_ctl.custom_minimum_size = Vector2(80, 80)
				var nl := UiTheme.label("—", 40, UiTheme.TEXT_DIM, "bold")
				nl.size = Vector2(80, 80)
				nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				nl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				none_ctl.add_child(nl)
				return none_ctl
			var ctl := Control.new()
			ctl.custom_minimum_size = Vector2(88, 88)
			var tr := TextureRect.new()
			tr.texture = load(Defs.FX_DIR + "aura_%d.png" % i)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_SCALE
			tr.size = Vector2(88, 88)
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ctl.add_child(tr)
			return ctl
	return Control.new()


## Xếp chồng các lớp sprite (cùng shader tô màu như trong game) rồi cắt vùng crop từ frame đầu (hướng nhìn trước).
func _stack(layers: Array, crop: Rect2, zoom: float, _unused: bool) -> Control:
	var ctl := Control.new()
	ctl.custom_minimum_size = crop.size * zoom
	ctl.clip_contents = true
	var shader: Shader = load(Defs.TINT_SHADER)
	for l in layers:
		var at := AtlasTexture.new()
		at.atlas = load(String(l[0]))
		at.region = crop
		var tr := TextureRect.new()
		tr.texture = at
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_SCALE
		tr.size = crop.size * zoom
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var mat := ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("tint", l[1])
		tr.material = mat
		ctl.add_child(tr)
	return ctl


# ------------------------------------------------------------------ tóm tắt
func _refresh_summary() -> void:
	for c in summary_box.get_children():
		summary_box.remove_child(c)
		c.queue_free()
	var rows := [
		["Mặt", String(_names("face")[draft_app["face_id"]])],
		["Mắt", String(_names("eyes")[draft_app["eye_style_id"]])],
		["Tóc", String(_names("hair")[draft_app["hair_id"]])],
		["Da", String(Catalog.SKIN_TONES[draft_app["skin_tone_id"]]["name"])],
		["Áo", String(_names("outfit")[draft_app["outfit_id"]])],
		["Phụ kiện", String(_names("acc")[draft_app["accessory_id"]])],
		["Hào quang", String(_names("aura")[draft_app["aura_id"]])],
	]
	for r in rows:
		var l := UiTheme.label("%s: %s" % [r[0], r[1]], 16, UiTheme.TEXT, "regular")
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(230, 0)
		summary_box.add_child(l)


func _show_message(text: String, col: Color) -> void:
	status_label.text = text
	status_label.add_theme_color_override("font_color", col)
	get_tree().create_timer(3.5).timeout.connect(_clear_message.bind(text))


func _clear_message(snapshot: String) -> void:
	if is_instance_valid(status_label) and status_label.text == snapshot:
		status_label.text = ""


func _on_confirm() -> void:
	if _confirming:
		return
	# 1. đạo hiệu
	var char_name := name_edit.text.strip_edges()
	if char_name == "":
		_show_message("Hãy nhập đạo hiệu cho nhân vật!", Color(1.0, 0.6, 0.5))
		name_edit.grab_focus()
		return
	# 2. giới tính
	var gender := String(draft_app.get("gender", ""))
	if not Catalog.GENDERS.has(gender):
		_show_message("Hãy chọn giới tính cho nhân vật!", Color(1.0, 0.6, 0.5))
		return
	# 3-5. toàn bộ ngoại hình (mặt, mắt, tóc, da, trang phục, phụ kiện, hào quang) được chuẩn hóa rồi lưu
	var final_app: Dictionary = Catalog.sanitize_appearance(draft_app)
	_confirming = true
	start_button.disabled = true
	GameState.create_character(char_name, final_app)
	if not FileAccess.file_exists(GameState.SAVE_PATH):
		_confirming = false
		start_button.disabled = false
		_show_message("Không lưu được dữ liệu nhân vật, hãy thử lại!", Color(1.0, 0.6, 0.5))
		return
	_show_message("Đang bước vào Thanh Vân Thôn...", UiTheme.GOLD_LIGHT)
	# 6-8. vào Thanh Vân Thôn: map_start tự sinh người chơi, HUD và camera bám theo nhân vật
	UiTheme.fade_to_scene(self, MAP_PATH)
