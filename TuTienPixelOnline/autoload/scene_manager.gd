extends CanvasLayer
## Chuyển scene có hiệu ứng mờ dần.

var _fade: ColorRect
var _busy := false

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.modulate.a = 0.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fade)

func change_scene(path: String, duration: float = 0.35) -> void:
	if _busy:
		return
	if not ResourceLoader.exists(path):
		push_error("SceneManager: không tìm thấy scene %s" % path)
		return
	_busy = true
	EventBus.scene_change_started.emit(path)
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var t := create_tween()
	t.tween_property(_fade, "modulate:a", 1.0, duration)
	await t.finished
	var err := get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("SceneManager: lỗi đổi scene (%s)" % error_string(err))
	await get_tree().process_frame
	await get_tree().process_frame
	t = create_tween()
	t.tween_property(_fade, "modulate:a", 0.0, duration)
	await t.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false
	EventBus.scene_change_finished.emit(path)
