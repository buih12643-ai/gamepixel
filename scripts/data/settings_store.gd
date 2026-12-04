extends RefCounted
## Cài đặt người chơi (lưu user://settings.cfg): toàn màn hình, VSync, mật độ hiệu ứng linh khí, rung màn hình.

const PATH := "user://settings.cfg"
const DENSITY_NAMES := ["Thấp", "Vừa", "Cao"]
const DENSITY_VALUES := [0.6, 1.0, 1.4]

static var _cfg: ConfigFile = null


static func _cfg_ref() -> ConfigFile:
	if _cfg == null:
		_cfg = ConfigFile.new()
		_cfg.load(PATH) # không có file thì giữ giá trị mặc định
	return _cfg


static func get_value(key: String, default_value: Variant) -> Variant:
	return _cfg_ref().get_value("settings", key, default_value)


static func set_value(key: String, value: Variant) -> void:
	var c := _cfg_ref()
	c.set_value("settings", key, value)
	c.save(PATH)


static func qi_density() -> float:
	var idx := clampi(int(get_value("qi_density", 1)), 0, DENSITY_VALUES.size() - 1)
	return float(DENSITY_VALUES[idx])


static func screen_shake_enabled() -> bool:
	return bool(get_value("screen_shake", true))


## Áp dụng cài đặt hiển thị (gọi khi mở menu và khi người chơi đổi cài đặt).
static func apply_display() -> void:
	var full := bool(get_value("fullscreen", false))
	var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if full else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)
	var vs := DisplayServer.VSYNC_ENABLED if bool(get_value("vsync", true)) else DisplayServer.VSYNC_DISABLED
	DisplayServer.window_set_vsync_mode(vs)
