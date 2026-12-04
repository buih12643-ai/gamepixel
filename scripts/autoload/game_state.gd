extends Node
## Trạng thái toàn cục của người chơi (autoload "GameState") cho Tiểu giai đoạn 1.
## Quản lý nhân vật, ngoại hình, 12 loại linh căn, trạng thái ngồi thiền (Q),
## tích lũy tu vi / đột phá chủ động (có xác nhận), và lưu/tải dữ liệu nhân vật.

signal stats_changed
signal appearance_changed
signal meditation_changed(is_meditating: bool)
signal breakthrough_ready_changed(can_breakthrough: bool)
signal breakthrough_performed(realm_label: String, is_major: bool)
signal dialogue_requested(speaker: String, text: String)
signal quest_changed

const SAVE_PATH := "user://save_character.json"
const SAVE_SCHEMA_VERSION := 1
const REALMS := ["Luyện Khí"]
const MAX_LAYER := 9

const AppearanceCatalog := preload("res://scripts/data/appearance_catalog.gd")
const SpiritRoots := preload("res://data/spirit_roots_12.gd")
const QuestData := preload("res://scripts/quest/quest_data.gd")
const ATTACK_COOLDOWN := 0.55
const ATTACK_RANGE := 58.0

var character_id := ""
var player_name := "Vô Danh"
var root_type := "" # "" = Chưa xác định cho tới khi kiểm tra linh căn bằng Linh Thạch
var realm_index := 0
var realm_layer := 1
var max_hp := 100
var hp := 100
var max_mp := 50
var mp := 50
var qi := 0
var qi_needed := 100
var can_breakthrough := false
var is_meditating := false
var last_map_pos := Vector2.ZERO
var has_last_map_pos := false
var appearance: Dictionary = AppearanceCatalog.default_appearance()
var has_saved_game := false
var story_stage := 0 # 0 chưa gặp Trưởng Lão, 1 đang diễn sự kiện tiên trưởng, 2 đã xong
var input_locked := false # khóa điều khiển khi hội thoại / sự kiện (không lưu)
var quest_index := 0 # nhiệm vụ hiện tại trong QuestData.QUESTS
var quest_accepted := false # đã nhận từ tiên trưởng (nhiệm vụ kiểu kill)
var quest_progress := 0
var items := {} # vật phẩm: {id: số lượng}
var free_points := 0 # điểm tự do mỗi cấp, phân bổ trong bảng Thuộc Tính (C)
var attrs := {"atk": 12.0, "def": 12.0, "shen": 12.0, "crit": 12.0, "insight": 10.0}
var root_grade := "" # phẩm cấp linh căn đã thức tỉnh (Hạ / Trung / Thượng / Cực Phẩm)

var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_setup_input()
	has_saved_game = FileAccess.file_exists(SAVE_PATH)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		if is_meditating:
			set_meditating(false)
		save_game()


func _setup_input() -> void:
	var action_keys := {
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"interact": [KEY_E],
		"meditate": [KEY_Q],
	}
	for action in action_keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key in action_keys[action]:
			var exists := false
			for ev in InputMap.action_get_events(action):
				if ev is InputEventKey and ev.physical_keycode == key:
					exists = true
					break
			if not exists:
				var new_ev := InputEventKey.new()
				new_ev.physical_keycode = key
				InputMap.action_add_event(action, new_ev)


func root_text() -> String:
	if root_type.strip_edges() == "":
		return "Chưa xác định"
	var info := SpiritRoots.get_by_name(root_type)
	if info.is_empty():
		return "%s linh căn" % root_type
	return "%s (%s)" % [info["name"], info["category_label"]]


func root_color() -> Color:
	return SpiritRoots.get_color(root_type)


func realm_text() -> String:
	return "%s tầng %d" % [REALMS[clampi(realm_index, 0, REALMS.size() - 1)], realm_layer]


func create_character(char_name: String, custom_appearance: Dictionary) -> void:
	character_id = "char_%d_%d" % [Time.get_unix_time_from_system(), _rng.randi_range(1000, 9999)]
	player_name = char_name.strip_edges() if char_name.strip_edges() != "" else "Vô Danh"
	appearance = AppearanceCatalog.sanitize_appearance(custom_appearance)
	root_type = ""
	realm_index = 0
	realm_layer = 1
	qi = 0
	qi_needed = 100
	max_hp = 100
	max_mp = 50
	hp = max_hp
	mp = max_mp
	can_breakthrough = false
	is_meditating = false
	has_last_map_pos = false
	last_map_pos = Vector2.ZERO
	story_stage = 0
	input_locked = false
	quest_index = 0
	quest_accepted = false
	quest_progress = 0
	items = {}
	free_points = 0
	root_grade = ""
	attrs = {"atk": float(_rng.randi_range(10, 15)), "def": float(_rng.randi_range(10, 15)), "shen": float(_rng.randi_range(10, 15)), "crit": float(_rng.randi_range(10, 15)), "insight": 10.0}
	max_hp = 200
	hp = 200
	max_mp = 100
	mp = 100
	save_game()
	stats_changed.emit()
	appearance_changed.emit()
	breakthrough_ready_changed.emit(false)


## Kiểm tra linh căn thông qua Linh Thạch (được hướng dẫn bởi Trưởng Lão).
func inspect_spirit_root() -> Dictionary:
	# Linh căn chỉ thức tỉnh MỘT lần: đã có thì trả lại kết quả cũ, không roll lại
	if root_type.strip_edges() != "":
		var cur: Dictionary = SpiritRoots.get_by_name(root_type).duplicate()
		cur["grade"] = root_grade
		return cur
	var rolled: Dictionary = SpiritRoots.roll_random_root(_rng).duplicate() # tránh sửa dữ liệu hằng số
	root_type = String(rolled["name"])
	root_grade = roll_grade(_rng)
	max_hp += int(rolled.get("hp_bonus", 0))
	max_mp += int(rolled.get("mp_bonus", 0))
	hp = max_hp
	mp = max_mp
	rolled["grade"] = root_grade
	save_game()
	stats_changed.emit()
	return rolled


func set_meditating(active: bool) -> void:
	if is_meditating == active:
		return
	is_meditating = active
	meditation_changed.emit(is_meditating)
	if not is_meditating:
		save_game()


func get_absorption_rate() -> float:
	var base_rate := 12.0
	if root_type.strip_edges() != "":
		var info := SpiritRoots.get_by_name(root_type)
		if not info.is_empty():
			var ext: Dictionary = info.get("extension", {})
			base_rate *= float(ext.get("absorb_rate", 1.0))
	base_rate *= 1.0 + float(attrs["insight"]) / 200.0
	return base_rate


## Tích lũy tu vi khi ngồi thiền. Khi đạt yêu cầu sẽ báo có thể đột phá nhưng KHÔNG tự đột phá.
func add_cultivation_qi(amount: float) -> void:
	if amount <= 0.0:
		return
	var at_max_layer := realm_index >= REALMS.size() - 1 and realm_layer >= MAX_LAYER
	if at_max_layer and qi >= qi_needed:
		qi = qi_needed
		return

	qi = mini(int(round(float(qi) + amount)), qi_needed)
	var prev_ready := can_breakthrough
	can_breakthrough = (qi >= qi_needed) and not at_max_layer
	stats_changed.emit()
	if can_breakthrough != prev_ready:
		breakthrough_ready_changed.emit(can_breakthrough)
		if can_breakthrough:
			dialogue_requested.emit("Hệ thống", "Tu vi đã viên mãn! Có thể xác nhận đột phá tầng cảnh giới.")


## Thực hiện đột phá sau khi người chơi chủ động xác nhận.
func confirm_breakthrough() -> bool:
	if not can_breakthrough:
		return false
	var prev_realm := realm_index
	qi = maxi(0, qi - qi_needed)
	realm_layer += 1
	var is_major := false
	if realm_layer > MAX_LAYER:
		if realm_index < REALMS.size() - 1:
			realm_index += 1
			realm_layer = 1
			is_major = (realm_index != prev_realm)
		else:
			realm_layer = MAX_LAYER
	qi_needed = int(round(float(qi_needed) * 1.3))
	max_hp += 15
	max_mp += 10
	hp = max_hp
	mp = max_mp
	can_breakthrough = (qi >= qi_needed) and not (realm_index >= REALMS.size() - 1 and realm_layer >= MAX_LAYER)
	save_game()
	stats_changed.emit()
	breakthrough_ready_changed.emit(can_breakthrough)
	breakthrough_performed.emit(realm_text(), is_major)
	dialogue_requested.emit("Hệ thống", "Đột phá thành công! Đạt tới %s." % realm_text())
	_on_level_up()
	return true


func update_map_position(pos: Vector2) -> void:
	last_map_pos = pos
	has_last_map_pos = true


func save_game() -> void:
	_advance_story_quests()
	if character_id.strip_edges() == "":
		character_id = "char_%d" % Time.get_unix_time_from_system()
	var payload := {
		"version": SAVE_SCHEMA_VERSION,
		"character_id": character_id,
		"player_name": player_name,
		"root_type": root_type,
		"realm_index": realm_index,
		"realm_layer": realm_layer,
		"max_hp": max_hp,
		"hp": hp,
		"max_mp": max_mp,
		"mp": mp,
		"qi": qi,
		"qi_needed": qi_needed,
		"can_breakthrough": can_breakthrough,
		"story_stage": story_stage,
		"quest_index": quest_index,
		"quest_accepted": quest_accepted,
		"quest_progress": quest_progress,
		"items": items,
		"free_points": free_points,
		"attrs": attrs,
		"root_grade": root_grade,
		"has_last_map_pos": has_last_map_pos,
		"last_map_pos": {"x": last_map_pos.x, "y": last_map_pos.y},
		"appearance": AppearanceCatalog.sanitize_appearance(appearance),
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload, "\t"))
		f.close()
		has_saved_game = true


func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		has_saved_game = false
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var txt := f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(txt)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("File lưu nhân vật không hợp lệ hoặc bị lỗi JSON.")
		return false
	var d: Dictionary = parsed
	var ver := int(d.get("version", 1))
	if ver < 1 or ver > SAVE_SCHEMA_VERSION:
		push_warning("Phiên bản dữ liệu lưu không tương thích: %d" % ver)
		return false

	character_id = String(d.get("character_id", "")).strip_edges()
	if character_id == "":
		character_id = "char_loaded_%d" % Time.get_unix_time_from_system()
	player_name = String(d.get("player_name", "Vô Danh")).strip_edges()
	if player_name == "":
		player_name = "Vô Danh"

	var raw_root := String(d.get("root_type", "")).strip_edges()
	root_type = String(SpiritRoots.get_by_name(raw_root).get("name", "")) if raw_root != "" else ""

	realm_index = clampi(int(d.get("realm_index", 0)), 0, REALMS.size() - 1)
	realm_layer = clampi(int(d.get("realm_layer", 1)), 1, MAX_LAYER)
	max_hp = maxi(1, int(d.get("max_hp", 100)))
	max_mp = maxi(0, int(d.get("max_mp", 50)))
	hp = clampi(int(d.get("hp", max_hp)), 0, max_hp)
	mp = clampi(int(d.get("mp", max_mp)), 0, max_mp)
	qi_needed = maxi(10, int(d.get("qi_needed", 100)))
	qi = clampi(int(d.get("qi", 0)), 0, qi_needed)
	can_breakthrough = bool(d.get("can_breakthrough", qi >= qi_needed))
	story_stage = clampi(int(d.get("story_stage", 0)), 0, 9)
	quest_index = clampi(int(d.get("quest_index", 0)), 0, QuestData.QUESTS.size())
	quest_accepted = bool(d.get("quest_accepted", false))
	quest_progress = maxi(0, int(d.get("quest_progress", 0)))
	var it: Variant = d.get("items", {})
	items = it if typeof(it) == TYPE_DICTIONARY else {}
	free_points = maxi(0, int(d.get("free_points", 0)))
	var at: Variant = d.get("attrs", {})
	if typeof(at) == TYPE_DICTIONARY:
		for k in attrs.keys():
			attrs[k] = maxf(0.0, float(at.get(k, attrs[k])))
	root_grade = String(d.get("root_grade", ""))
	attrs["insight"] = minf(100.0, float(attrs["insight"]))
	input_locked = false
	is_meditating = false

	has_last_map_pos = bool(d.get("has_last_map_pos", false))
	var pos_val: Variant = d.get("last_map_pos", {})
	if typeof(pos_val) == TYPE_DICTIONARY:
		last_map_pos = Vector2(float(pos_val.get("x", 0.0)), float(pos_val.get("y", 0.0)))
	else:
		last_map_pos = Vector2.ZERO
		has_last_map_pos = false

	appearance = AppearanceCatalog.sanitize_appearance(d.get("appearance", {}))
	has_saved_game = true
	stats_changed.emit()
	appearance_changed.emit()
	breakthrough_ready_changed.emit(can_breakthrough)
	return true


## ------------------------------------------------------------------ nhiệm vụ tân thủ
func quest_current() -> Dictionary:
	if quest_index >= QuestData.QUESTS.size():
		return {}
	return QuestData.QUESTS[quest_index]


## Nhiệm vụ kiểu "story" tự hoàn thành theo tiến trình cốt truyện (được gọi trước mỗi lần lưu).
func _advance_story_quests() -> void:
	var changed := false
	while true:
		var q := quest_current()
		if q.is_empty() or String(q["goal"]["type"]) != "story":
			break
		if story_stage < int(q["goal"]["min_stage"]):
			break
		_complete_quest(q)
		changed = true
	if changed:
		quest_changed.emit()


func _complete_quest(q: Dictionary) -> void:
	var rw: Dictionary = q.get("reward", {})
	var lines := ["Hoàn thành nhiệm vụ: %s." % q["title"]]
	var exp_gain := int(rw.get("exp", 0))
	if exp_gain > 0:
		add_cultivation_qi(float(exp_gain))
		lines.append("+%d tu vi." % exp_gain)
	var its: Dictionary = rw.get("items", {})
	for k in its:
		items[k] = int(items.get(k, 0)) + int(its[k])
		lines.append("+%d %s." % [int(its[k]), String(QuestData.ITEM_NAMES.get(k, k))])
	quest_index += 1
	quest_accepted = false
	quest_progress = 0
	dialogue_requested.emit("Hệ thống", " ".join(lines))
	quest_changed.emit()


## Tiên trưởng nhận lệnh nhiệm vụ / nhận báo cáo. Trả về true nếu đã xử lý hội thoại.
func quest_fairy_talk() -> bool:
	var q := quest_current()
	if q.is_empty():
		return false
	var g: Dictionary = q["goal"]
	match String(g["type"]):
		"kill":
			if story_stage < 3:
				return false
			if not quest_accepted:
				quest_accepted = true
				quest_progress = 0
				dialogue_requested.emit("Tiên Trưởng", "Ngươi hãy diệt %d Yêu Thú Sơ Cấp quanh làng. Xong việc, hãy quay lại báo cáo." % int(g["count"]))
				quest_changed.emit()
				save_game()
			else:
				dialogue_requested.emit("Tiên Trưởng", "Yêu thú còn %d con chưa diệt. Hãy tiếp tục." % (int(g["count"]) - quest_progress))
			return true
		"talk":
			if String(g["target"]) == "fairy":
				_complete_quest(q)
				save_game()
				return true
	return false


## Hệ chiến đấu (Giai đoạn 4) gọi khi một quái vật bị tiêu diệt.
func report_kill(monster_id: String) -> void:
	var q := quest_current()
	if q.is_empty() or not quest_accepted:
		return
	var g: Dictionary = q["goal"]
	if String(g["type"]) != "kill" or String(g["target"]) != monster_id:
		return
	quest_progress = mini(quest_progress + 1, int(g["count"]))
	quest_changed.emit()
	if quest_progress >= int(g["count"]):
		_complete_quest(q)
		save_game()


## ------------------------------------------------------------------ chiến đấu
## Chỉ số tách riêng: Công, Thủ, Sinh lực (hp), tốc độ tấn công (ATTACK_COOLDOWN), tỷ lệ chí mạng, sát thương chí mạng.
func player_crit_mult() -> float:
	return 1.5

## ------------------------------------------------------------------ cấp độ & thuộc tính
## Thuộc tính (attrs): Công, Thủ, Thần Thức, Chí Mạng, Ngộ Tĩnh. Sinh lực / linh lực là max_hp / max_mp.
## Các thuộc tính ảnh hưởng lẫn nhau:
##   Công      : sát thương cơ bản (+ 20% Thần Thức)
##   Thần Thức : sức mạnh kỹ năng (x0.8), ngưỡng thi triển kỹ năng, góp vào sát thương cơ bản
##   Chí Mạng  : tỷ lệ chí mạng (+0.2%/điểm), Ngộ Tĩnh cũng góp thêm (+0.1%/điểm)
##   Ngộ Tĩnh  : tốc độ hấp thụ linh khí khi tu luyện (+0.5%/điểm), sức mạnh kỹ năng (+0.1/điểm); tối đa 100

func player_level() -> int:
	return realm_index * MAX_LAYER + realm_layer


func player_attack() -> float:
	return float(attrs["atk"]) + float(attrs["shen"]) * 0.2


func player_defense() -> float:
	return float(attrs["def"])


func player_crit_rate() -> float:
	return minf(0.6, 0.05 + float(attrs["crit"]) * 0.002 + float(attrs["insight"]) * 0.001)


func player_shen() -> float:
	return float(attrs["shen"])


## Sát thương kỹ năng = Công x hệ số + Thần Thức x 0.8 + Ngộ Tĩnh x 0.1
func skill_power(mult: float) -> float:
	return player_attack() * mult + player_shen() * 0.8 + float(attrs["insight"]) * 0.1


## Phẩm cấp linh căn khi thức tỉnh: Hạ 60% | Trung 30% | Thượng 9% | Cực 1%. Nâng phẩm cấp sẽ làm sau bằng thiên tài địa bảo.
func roll_grade(rng: RandomNumberGenerator) -> String:
	var r := rng.randf()
	if r < 0.6:
		return "Hạ Phẩm"
	if r < 0.9:
		return "Trung Phẩm"
	if r < 0.99:
		return "Thượng Phẩm"
	return "Cực Phẩm"


## Đột phá tầng Luyện Khí: sinh lực +30, linh lực +30, các thuộc tính +15–25 (Ngộ Tĩnh tối đa 100), 5 điểm tự do, hồi đầy.
func _on_level_up() -> void:
	free_points += 5
	max_hp += 30
	max_mp += 30
	hp = max_hp
	mp = max_mp
	# Ngộ Tĩnh KHÔNG tăng khi đột phá; chỉ tăng bằng điểm tự do (+0.1) hoặc thiên tài địa bảo (sẽ làm sau)
	for k in ["atk", "def", "shen", "crit"]:
		attrs[k] = float(attrs[k]) + float(_rng.randi_range(15, 25))
	stats_changed.emit()
	dialogue_requested.emit("Hệ thống", "Đột phá! Sinh lực và linh lực +30, Công/Thủ/Thần Thức/Chí Mạng tăng 15–25, nhận 5 điểm tự do (nhấn C để phân bổ).")


## Phân bổ 1 điểm tự do. hp +10 sinh lực, mp +5 linh lực, Ngộ Tĩnh +0.1 (tối đa 100), các thuộc tính khác +1.
func allocate(stat: String) -> bool:
	if free_points <= 0 or not attrs.has(stat) and stat != "hp" and stat != "mp":
		return false
	if stat == "insight" and float(attrs["insight"]) >= 100.0:
		return false
	free_points -= 1
	match stat:
		"hp":
			max_hp += 10
			hp += 10
		"mp":
			max_mp += 5
			mp += 5
		"insight":
			attrs["insight"] = minf(100.0, float(attrs["insight"]) + 0.1)
		_:
			attrs[stat] = float(attrs[stat]) + 1.0
	stats_changed.emit()
	save_game()
	return true


func add_item(id: String, n: int) -> void:
	items[id] = int(items.get(id, 0)) + n
