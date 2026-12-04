extends CanvasLayer
## Thanh kỹ năng: Công Thường (Space), kỹ năng 1–9, đại chiêu F/G/V/B. Hiện hồi chiêu còn lại.

const UiTheme := preload("res://scripts/ui/ui_theme.gd")
const SkillData := preload("res://scripts/combat/skills.gd")

const HOTBAR := ["1", "2", "3", "4", "5", "6", "7", "8", "9"]
const ULTS := ["F", "G", "V", "B"]

var _cells := {}


func _ready() -> void:
	layer = 3
	var root := Control.new()
	root.theme = UiTheme.get_theme()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	for i in HOTBAR.size():
		_make_cell(root, HOTBAR[i], Vector2(690 + i * 64, 660), Vector2(60, 46), HOTBAR[i], false)
	_make_cell(root, "SPACE", Vector2(690, 596), Vector2(100, 52), "Space", true)
	for i in ULTS.size():
		_make_cell(root, ULTS[i], Vector2(796 + i * 114, 596), Vector2(108, 52), ULTS[i], true)


func _make_cell(root: Control, slot: String, pos: Vector2, sz: Vector2, key_text: String, show_name: bool) -> void:
	var p := UiTheme.panel("tile_normal", 6, Vector4(4, 4, 4, 4))
	p.position = pos
	p.custom_minimum_size = sz
	p.size = sz
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(p)
	var name_text := "Công Thường" if slot == "SPACE" else String(SkillData.get_slot(slot).get("name", ""))
	p.tooltip_text = name_text
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(v)
	v.add_child(UiTheme.label(key_text, 13, UiTheme.GOLD_LIGHT, "bold", 2))
	if show_name:
		var nl := UiTheme.label(name_text, 12, UiTheme.TEXT, "semibold", 2)
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		nl.custom_minimum_size = Vector2(sz.x - 10, 0)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(nl)
	var cd := UiTheme.label("", 15, Color(1, 0.9, 0.5), "bold", 3)
	cd.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cd.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(cd)
	_cells[slot] = {"panel": p, "cd": cd}


func _process(_delta: float) -> void:
	var pl = get_tree().get_first_node_in_group("player")
	if pl == null:
		return
	for slot in _cells:
		var c: Dictionary = _cells[slot]
		var left: float = pl.basic_cd_left() if slot == "SPACE" else pl.cooldown_left(slot)
		(c["cd"] as Label).text = "%.1f" % left if left > 0.0 else ""
		(c["panel"] as Control).modulate = Color(0.55, 0.55, 0.62) if left > 0.0 else Color.WHITE
