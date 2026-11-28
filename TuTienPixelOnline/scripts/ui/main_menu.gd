extends Control
## Menu chính. Giao diện dựng bằng code để dễ kiểm soát.
## Nút nào chưa có chức năng thật thì bị khoá (disabled) và ghi rõ lý do, không giả lập.

const BG_PATH := "res://assets/backgrounds/menu_bg.png"
const CLOUD_PATHS := [
	"res://assets/backgrounds/cloud_a.png",
	"res://assets/backgrounds/cloud_b.png",
	"res://assets/backgrounds/cloud_c.png",
]

var _clouds: Array[Dictionary] = []
var _buttons: Dictionary = {}

func _ready() -> void:
	_build_background()
	_build_clouds()
	_build_title()
	_build_buttons()

func _build_background() -> void:
	var bg := TextureRect.new()
	bg.texture = load(BG_PATH)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

func _build_clouds() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in 6:
		var spr := Sprite2D.new()
		spr.texture = load(CLOUD_PATHS[i % CLOUD_PATHS.size()])
		spr.centered = false
		spr.position = Vector2(rng.randf_range(-100.0, 640.0), rng.randf_range(20.0, 230.0))
		spr.modulate.a = rng.randf_range(0.55, 0.9)
		add_child(spr)
		_clouds.append({"node": spr, "speed": rng.randf_range(5.0, 18.0)})

func _process(delta: float) -> void:
	for c in _clouds:
		var n: Sprite2D = c["node"]
		n.position.x += float(c["speed"]) * delta
		if n.position.x > 660.0:
			n.position.x = -float(n.texture.get_width()) - 10.0

func _build_title() -> void:
	var title := Label.new()
	title.text = "TU TIÊN PIXEL ONLINE"
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color("ffe9a8"))
	title.add_theme_color_override("font_outline_color", Color("3a1d5c"))
	title.add_theme_constant_override("outline_size", 8)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.anchor_left = 0.0
	title.anchor_right = 1.0
	title.offset_top = 34.0
	title.offset_bottom = 90.0
	add_child(title)

func _build_buttons() -> void:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 0.5
	box.anchor_bottom = 0.5
	box.offset_left = -80.0
	box.offset_right = 80.0
	box.offset_top = -20.0
	box.offset_bottom = 140.0
	add_child(box)

	_add_button(box, "start", "Bắt đầu", _on_start, false, "Chưa có: tạo nhân vật (Giai đoạn 1)")
	_add_button(box, "continue", "Tiếp tục", _on_continue, false, "Chưa có: tải nhân vật (Giai đoạn 1)")
	_add_button(box, "settings", "Cài đặt", _on_settings, false, "Chưa có (sẽ làm sau)")
	_add_button(box, "quit", "Thoát game", _on_quit, true, "")

func _add_button(parent: Control, id: String, text: String, cb: Callable, enabled: bool, why_disabled: String) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(160, 28)
	b.pivot_offset = Vector2(80, 14)
	b.disabled = not enabled
	if not enabled:
		b.tooltip_text = why_disabled
	else:
		b.pressed.connect(cb)
		b.mouse_entered.connect(_hover.bind(b, true))
		b.mouse_exited.connect(_hover.bind(b, false))
		b.button_down.connect(_press.bind(b))
	parent.add_child(b)
	_buttons[id] = b

func _hover(b: Button, on: bool) -> void:
	var t := create_tween()
	t.tween_property(b, "scale", Vector2(1.08, 1.08) if on else Vector2.ONE, 0.1)

func _press(b: Button) -> void:
	var t := create_tween()
	t.tween_property(b, "scale", Vector2(0.95, 0.95), 0.05)
	t.tween_property(b, "scale", Vector2(1.08, 1.08), 0.08)

func _on_start() -> void:
	pass # Giai đoạn 1: chuyển sang tạo nhân vật

func _on_continue() -> void:
	pass # Giai đoạn 1: tải nhân vật

func _on_settings() -> void:
	pass

func _on_quit() -> void:
	get_tree().quit()
