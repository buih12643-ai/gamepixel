extends Node2D
## Đạo diễn sự kiện Giai đoạn 1: tiên trưởng đến làng đúng MỘT lần.
## GameState.story_stage: 0 chưa nói chuyện Trưởng Lão, 1 đang diễn / chờ sự kiện, 2 đã xong (lưu vào save).

const Defs := preload("res://scripts/data/sprite_defs.gd")
const Factory := preload("res://scripts/entities/sprite_factory.gd")
const DialogueBoxScript := preload("res://scripts/ui/dialogue_box.gd")
const StoryData := preload("res://scripts/story/story_dialogues.gd")
const FairyScript := preload("res://scripts/npc/fairy_npc.gd")
const SpiritTestScript := preload("res://scripts/story/spirit_test.gd")
const Rig := preload("res://scripts/entities/character_rig.gd")
const Catalog := preload("res://scripts/data/appearance_catalog.gd")

const TILE := 32
const FAIRY_SPAWN := Vector2i(25, 33)
const FAIRY_POS := Vector2i(25, 22)
const GATE_VIEW := Vector2i(25, 26)
const ELDER_TALK := Vector2i(24, 20)
const VILLAGER_START := [Vector2i(21, 17), Vector2i(29, 17), Vector2i(28, 21)]
const VILLAGER_GATHER := [Vector2i(23, 23), Vector2i(27, 23), Vector2i(25, 24)]
## dân làng xếp hàng: nam và nữ, tuổi 15-18 (thể hiện bằng tỷ lệ thu nhỏ nhẹ)
const VILLAGER_GENDERS := ["male", "female", "male"]
const TEEN_SCALE := Vector2(0.9, 0.9)
const CAM_HOME := Vector2(0, -28)

var _running := false
var _fairy: StaticBody2D
var _elder_home := Vector2.ZERO


func _ready() -> void:
	add_to_group("story_director")
	call_deferred("_post_ready")


func _post_ready() -> void:
	# khu khảo nghiệm linh căn (đá đo + đệ tử xếp hàng) luôn có mặt trong làng
	var st := Node2D.new()
	st.set_script(SpiritTestScript)
	get_parent().add_child(st)
	if GameState.story_stage >= 2:
		_spawn_fairy(_cell_pos(FAIRY_POS))
	if GameState.story_stage == 2:
		st.start_queue()
	elif GameState.story_stage == 1:
		start_fairy_arrival()


func _cell_pos(c: Vector2i) -> Vector2:
	return Vector2(c.x * TILE + TILE / 2.0, c.y * TILE + 29)


func _spawn_fairy(pos: Vector2) -> void:
	_fairy = FairyScript.new()
	_fairy.position = pos
	get_parent().add_child(_fairy)


## Được gọi khi Trưởng Lão nói xong (hoặc khi tải lại save đang ở stage 1).
func start_fairy_arrival() -> void:
	if _running or GameState.story_stage != 1:
		return
	var player = get_tree().get_first_node_in_group("player")
	var elder = get_tree().get_first_node_in_group("elder")
	if player == null or elder == null:
		return
	_running = true
	GameState.input_locked = true
	var cam: Camera2D = player.camera
	_elder_home = elder.position
	cam.position_smoothing_enabled = false

	# 1. camera hướng về cổng làng
	var cam_out := create_tween()
	cam_out.tween_property(cam, "position", _cell_pos(GATE_VIEW) - player.global_position, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	# 2. tiên trưởng xuất hiện từ xa, hiện dần rồi bay vào làng
	_spawn_fairy(_cell_pos(FAIRY_SPAWN))
	_fairy.modulate = Color(1, 1, 1, 0)
	var fairy_tw := create_tween()
	fairy_tw.tween_property(_fairy, "modulate", Color.WHITE, 1.0)
	fairy_tw.parallel().tween_property(_fairy, "position", _cell_pos(FAIRY_POS), 3.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await fairy_tw.finished

	# 3. camera trở về nhân vật
	var cam_back := create_tween()
	cam_back.tween_property(cam, "position", CAM_HOME, 1.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await cam_back.finished

	# 4. dân làng chú ý rồi tụ tập quanh tiên trưởng
	var gather := create_tween().set_parallel(true)
	for i in VILLAGER_START.size():
		var v := _spawn_villager(VILLAGER_START[i], VILLAGER_GENDERS[i], i)
		_alert(v)
		gather.tween_property(v, "position", _cell_pos(VILLAGER_GATHER[i]), 1.6).set_trans(Tween.TRANS_SINE)
	await gather.finished

	# 5. trưởng lão tiến đến chào
	var elder_tw := create_tween()
	elder_tw.tween_property(elder, "position", _cell_pos(ELDER_TALK), 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await elder_tw.finished

	# 6. hội thoại ba bên (kết thúc trong _on_arrival_talk_done)
	var box := DialogueBoxScript.new()
	get_tree().current_scene.add_child(box)
	box.run(StoryData.FAIRY_ARRIVAL, "f1", _on_arrival_talk_done)


func _on_arrival_talk_done() -> void:
	GameState.story_stage = 2
	GameState.save_game()
	_running = false
	var player = get_tree().get_first_node_in_group("player")
	var elder = get_tree().get_first_node_in_group("elder")
	if player != null:
		player.camera.position_smoothing_enabled = true
	if elder != null:
		var back := create_tween()
		back.tween_property(elder, "position", _elder_home, 1.4).set_trans(Tween.TRANS_SINE)
	var st = get_tree().get_first_node_in_group("spirit_test")
	if st != null:
		st.start_queue()


func _spawn_villager(c: Vector2i, gender: String, idx: int) -> Node2D:
	var n := Node2D.new()
	n.position = _cell_pos(c)
	n.add_child(Factory.make_shadow())
	var rig := Rig.new()
	rig.scale = TEEN_SCALE
	n.add_child(rig)
	var app: Dictionary = Catalog.default_appearance()
	app["gender"] = gender
	app["face_id"] = idx % 3
	app["hair_id"] = idx % 4
	app["outfit_id"] = idx % 3
	rig.set_appearance(Catalog.sanitize_appearance(app))
	rig.set_facing("down")
	get_parent().add_child(n)
	return n


func _alert(v: Node2D) -> void:
	var l := Label.new()
	l.text = "!"
	l.add_theme_font_override("font", load(Defs.FONT_BOLD))
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.16, 1.0))
	l.add_theme_constant_override("outline_size", 4)
	l.position = Vector2(-6, -100)
	v.add_child(l)
	var t := create_tween()
	t.tween_interval(1.4)
	t.tween_callback(l.queue_free)
