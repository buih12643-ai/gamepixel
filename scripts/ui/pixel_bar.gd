extends Control
## Thanh chỉ số Pixel Art (khung vàng + phần tô gradient), tự làm mượt khi giá trị đổi.
## Dùng: bar.setup("bar_hp"); bar.set_values(value, max, "HP 80/100")

const UiTheme := preload("res://scripts/ui/ui_theme.gd")

var _bg: NinePatchRect
var _fill: NinePatchRect
var _label: Label
var _target := 0.0
var _shown := 0.0
var _flash := 0.0


func setup(fill_name: String, label_size: int = 14) -> void:
	_bg = NinePatchRect.new()
	_bg.texture = UiTheme.tex2x("bar_bg")
	for side in ["left", "right", "top", "bottom"]:
		_bg.set("patch_margin_" + side, 10)
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)
	_fill = NinePatchRect.new()
	_fill.texture = UiTheme.tex2x(fill_name)
	for side in ["left", "right", "top", "bottom"]:
		_fill.set("patch_margin_" + side, 4)
	add_child(_fill)
	_label = UiTheme.label("", label_size, Color(1, 1, 1), "bold", 3)
	_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_label)
	resized.connect(_layout)
	_layout()


func set_values(value: float, max_value: float, text: String) -> void:
	_target = clampf(value / maxf(1.0, max_value), 0.0, 1.0)
	_label.text = text
	set_process(true)


## Nhấp sáng khi tăng (ví dụ nhận tu vi).
func pulse() -> void:
	_flash = 1.0
	set_process(true)


func _process(delta: float) -> void:
	_shown = lerpf(_shown, _target, clampf(delta * 8.0, 0.0, 1.0))
	if absf(_shown - _target) < 0.002:
		_shown = _target
	_flash = maxf(0.0, _flash - delta * 2.5)
	_layout()
	if _shown == _target and _flash <= 0.0:
		set_process(false)


func _layout() -> void:
	if _fill == null:
		return
	var inner_w := size.x - 12.0
	var w := roundf(inner_w * _shown)
	_fill.visible = w >= 8.0
	_fill.position = Vector2(6, 6)
	_fill.size = Vector2(maxf(8.0, w), maxf(8.0, size.y - 12.0))
	var b := 1.0 + 0.5 * _flash
	_fill.self_modulate = Color(b, b, b, 1.0)
