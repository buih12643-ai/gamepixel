extends CanvasLayer
## Bảng thuộc tính (nhấn C): cấp độ, điểm tự do, Công / Thủ / Thần Thức / Chí Mạng / Ngộ Tĩnh, sinh lực, linh lực.

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const STATS := [["atk", "Công"], ["def", "Thủ"], ["shen", "Thần Thức"], ["crit", "Chí Mạng"], ["insight", "Ngộ Tĩnh"], ["hp", "Sinh Lực"], ["mp", "Linh Lực"]]

var _panel: PanelContainer
var _level: Label
var _free: Label
var _vals := {}
var _btns := {}


func _ready() -> void:
	layer = 5
	var root := Control.new()
	root.theme = UiTheme.get_theme()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_panel = UiTheme.panel("panel_main", 14, Vector4(26, 18, 26, 18))
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_panel.offset_left = -240
	_panel.offset_right = 240
	_panel.offset_top = -290
	_panel.offset_bottom = 290
	_panel.visible = false
	root.add_child(_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	_panel.add_child(v)
	v.add_child(UiTheme.label("Thuộc Tính", 28, UiTheme.GOLD, "bold", 4))
	_level = UiTheme.label("", 19, UiTheme.TEXT, "semibold", 3)
	v.add_child(_level)
	_free = UiTheme.label("", 19, UiTheme.GOLD_LIGHT, "bold", 3)
	v.add_child(_free)
	for s in STATS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		v.add_child(row)
		var nl := UiTheme.label(String(s[1]), 19, UiTheme.TEXT, "regular")
		nl.custom_minimum_size = Vector2(160, 0)
		row.add_child(nl)
		var vl := UiTheme.label("", 19, UiTheme.GOLD_LIGHT, "semibold")
		vl.custom_minimum_size = Vector2(150, 0)
		row.add_child(vl)
		_vals[s[0]] = vl
		var sid: String = s[0]
		var b := UiTheme.make_button("+", func(): GameState.allocate(sid), Vector2(56, 34))
		row.add_child(b)
		_btns[sid] = b
	v.add_child(UiTheme.label("Mỗi điểm: Công/Thủ/Thần Thức/Chí Mạng +1 · Ngộ Tĩnh +0.1 · Sinh Lực +10 · Linh Lực +5. Nhấn C để đóng.", 14, UiTheme.TEXT_DIM, "regular"))
	GameState.stats_changed.connect(_refresh)


func _unhandled_input(event: InputEvent) -> void:
	if GameState.input_locked:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_C:
		_panel.visible = not _panel.visible
		_refresh()


func _refresh() -> void:
	if not _panel.visible:
		return
	_level.text = "Cấp độ: %s" % GameState.realm_text()
	_free.text = "Điểm tự do: %d" % GameState.free_points
	_vals["atk"].text = "%d" % int(GameState.player_attack())
	_vals["def"].text = "%d" % int(GameState.player_defense())
	_vals["shen"].text = "%d" % int(GameState.player_shen())
	_vals["crit"].text = "%.1f%%" % (GameState.player_crit_rate() * 100.0)
	_vals["insight"].text = "%.1f / 100" % float(GameState.attrs["insight"])
	_vals["hp"].text = "%d" % GameState.max_hp
	_vals["mp"].text = "%d" % GameState.max_mp
	for k in _btns:
		(_btns[k] as Button).disabled = GameState.free_points <= 0
