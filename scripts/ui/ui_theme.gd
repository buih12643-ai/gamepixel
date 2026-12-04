extends RefCounted
## Theme Pixel Art kiểu tiên hiệp cho toàn bộ giao diện (khung 9-slice, nút, ô nhập, nhãn...).
## Texture UI được phóng 2x (nearest) khi chạy để nét pixel dày, thống nhất với nền menu x4.

const Defs := preload("res://scripts/data/sprite_defs.gd")

const GOLD := Color(0.96, 0.82, 0.42)
const GOLD_LIGHT := Color(1.0, 0.95, 0.7)
const INK := Color(0.08, 0.05, 0.16)
const TEXT := Color(0.94, 0.9, 0.8)
const TEXT_DIM := Color(0.7, 0.66, 0.78)

static var _theme: Theme = null
static var _tex_cache: Dictionary = {}
static var _fonts: Dictionary = {}


static func font(kind: String = "regular") -> Font:
	if not _fonts.has(kind):
		var path := Defs.FONT_REGULAR
		if kind == "bold":
			path = Defs.FONT_BOLD
		elif kind == "semibold":
			path = Defs.FONT_SEMIBOLD
		_fonts[kind] = load(path)
	return _fonts[kind]


## Texture UI (assets/ui/<name>.png) phóng 2x bằng nearest.
static func tex2x(name: String) -> Texture2D:
	if not _tex_cache.has(name):
		var src: Texture2D = load(Defs.UI_DIR + name + ".png")
		var img: Image = src.get_image()
		img.resize(img.get_width() * 2, img.get_height() * 2, Image.INTERPOLATE_NEAREST)
		_tex_cache[name] = ImageTexture.create_from_image(img)
	return _tex_cache[name]


static func box(name: String, margin: int, pad: Vector4 = Vector4(0, 0, 0, 0)) -> StyleBoxTexture:
	var sb := StyleBoxTexture.new()
	sb.texture = tex2x(name)
	sb.set_texture_margin_all(float(margin * 2))
	sb.content_margin_left = pad.x
	sb.content_margin_top = pad.y
	sb.content_margin_right = pad.z
	sb.content_margin_bottom = pad.w
	return sb


static func get_theme() -> Theme:
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = font("regular")
	t.default_font_size = 20
	t.set_color("font_color", "Label", TEXT)
	for st in ["normal", "hover", "pressed", "disabled"]:
		t.set_stylebox(st, "Button", box("btn_" + st, 10, Vector4(18, 8, 18, 10)))
	t.set_stylebox("focus", "Button", box("btn_hover", 10, Vector4(18, 8, 18, 10)))
	t.set_font("font", "Button", font("bold"))
	t.set_font_size("font_size", "Button", 22)
	t.set_color("font_color", "Button", TEXT)
	t.set_color("font_hover_color", "Button", GOLD_LIGHT)
	t.set_color("font_focus_color", "Button", GOLD_LIGHT)
	t.set_color("font_pressed_color", "Button", GOLD)
	t.set_color("font_hover_pressed_color", "Button", GOLD)
	t.set_color("font_disabled_color", "Button", Color(0.5, 0.5, 0.56))
	t.set_color("font_outline_color", "Button", INK)
	t.set_constant("outline_size", "Button", 3)
	t.set_stylebox("panel", "PanelContainer", box("panel_main", 14, Vector4(24, 22, 24, 22)))
	t.set_stylebox("panel", "Panel", box("panel_main", 14))
	t.set_stylebox("normal", "LineEdit", box("panel_inset", 6, Vector4(14, 8, 14, 8)))
	t.set_stylebox("focus", "LineEdit", box("tile_hover", 6, Vector4(14, 8, 14, 8)))
	t.set_color("font_color", "LineEdit", GOLD_LIGHT)
	t.set_color("caret_color", "LineEdit", GOLD)
	t.set_color("font_placeholder_color", "LineEdit", TEXT_DIM)
	t.set_font("font", "LineEdit", font("semibold"))
	t.set_font_size("font_size", "LineEdit", 22)
	_theme = t
	return t


static func label(text: String, size: int = 20, color: Color = TEXT, kind: String = "regular", outline: int = 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font(kind))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	if outline > 0:
		l.add_theme_color_override("font_outline_color", INK)
		l.add_theme_constant_override("outline_size", outline)
	return l


static func panel(style: String = "panel_main", margin: int = 14, pad: Vector4 = Vector4(24, 22, 24, 22)) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(style, margin, pad))
	return p


## Nút có hiệu ứng hover (phóng nhẹ + sáng), nhấn (co lại), hỗ trợ bàn phím (focus).
static func animate_button(b: Control) -> void:
	b.pivot_offset = b.size / 2.0
	b.resized.connect(func(): b.pivot_offset = b.size / 2.0)
	b.mouse_entered.connect(func(): _tween_to(b, 1.05, 1.12))
	b.mouse_exited.connect(func(): _tween_to(b, 1.0, 1.0))
	b.focus_entered.connect(func(): _tween_to(b, 1.05, 1.12))
	b.focus_exited.connect(func(): _tween_to(b, 1.0, 1.0))
	if b is BaseButton:
		var bb := b as BaseButton
		bb.button_down.connect(func(): _tween_to(b, 0.95, 0.9))
		bb.button_up.connect(func(): _tween_to(b, 1.05 if bb.is_hovered() else 1.0, 1.12 if bb.is_hovered() else 1.0))


static func _tween_to(c: Control, s: float, bright: float) -> void:
	if c.has_meta("_tw"):
		var old: Tween = c.get_meta("_tw")
		if old != null and old.is_valid():
			old.kill()
	var tw := c.create_tween().set_parallel(true)
	tw.tween_property(c, "scale", Vector2(s, s), 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "self_modulate", Color(bright, bright, bright, 1.0), 0.09)
	c.set_meta("_tw", tw)


static func make_button(text: String, callback: Callable, min_size: Vector2 = Vector2(0, 0)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(callback)
	animate_button(b)
	return b


## Chuyển cảnh: màn đen mờ dần rồi đổi scene.
static func fade_to_scene(host: Node, path: String, time: float = 0.45) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	host.add_child(layer)
	var rect := ColorRect.new()
	rect.color = Color(0.02, 0.01, 0.06, 0.0)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_STOP
	layer.add_child(rect)
	var tw := host.create_tween()
	tw.tween_property(rect, "color:a", 1.0, time)
	tw.tween_callback(func(): host.get_tree().change_scene_to_file(path))


## Màn đen mờ dần khi vào cảnh.
static func fade_in(host: Node, time: float = 0.6) -> void:
	var layer := CanvasLayer.new()
	layer.layer = 100
	host.add_child(layer)
	var rect := ColorRect.new()
	rect.color = Color(0.02, 0.01, 0.06, 1.0)
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(rect)
	var tw := host.create_tween()
	tw.tween_property(rect, "color:a", 0.0, time)
	tw.tween_callback(layer.queue_free)
