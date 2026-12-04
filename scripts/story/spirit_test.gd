extends Node2D
## Giai đoạn 2: đệ tử 15-18 tuổi (nam và nữ) xếp hàng, lần lượt đặt tay lên đá đo linh căn.
## Tới lượt người chơi: tiên trưởng gọi tên, người chơi nhấn E tại đá -> thức tỉnh linh căn -> lưu vào GameState.root_type.
## GameState.story_stage: 2 = đang khảo nghiệm, 3 = người chơi đã thức tỉnh xong.

const Defs := preload("res://scripts/data/sprite_defs.gd")
const Factory := preload("res://scripts/entities/sprite_factory.gd")
const Rig := preload("res://scripts/entities/character_rig.gd")
const Catalog := preload("res://scripts/data/appearance_catalog.gd")
const SpiritRoots := preload("res://data/spirit_roots_12.gd")
const DialogueBoxScript := preload("res://scripts/ui/dialogue_box.gd")
const StoryData := preload("res://scripts/story/story_dialogues.gd")
const StoneScript := preload("res://scripts/story/spirit_stone.gd")

const TILE := 32
const STONE_CELL := Vector2i(24, 15)
const TEST_CELL := Vector2i(24, 17)
const LINE_CELLS := [Vector2i(21, 19), Vector2i(22, 19), Vector2i(23, 19), Vector2i(25, 19), Vector2i(26, 19)]
const WAIT_CELLS := [Vector2i(33, 17), Vector2i(34, 17), Vector2i(35, 17), Vector2i(36, 17), Vector2i(37, 17)]
## 5 đệ tử 15-18 tuổi, nam và nữ xen kẽ (thể hiện tuổi bằng tỷ lệ thu nhỏ)
const NPC_GENDERS := ["male", "female", "male", "female", "male"]
const TEEN_SCALE := Vector2(0.9, 0.9)

var ready_for_player := false
var _busy := false
var _stone: Node2D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	add_to_group("spirit_test")
	_rng.randomize()
	_stone = Node2D.new()
	_stone.set_script(StoneScript)
	_stone.position = _cell_pos(STONE_CELL)
	get_parent().add_child(_stone)


func _cell_pos(c: Vector2i) -> Vector2:
	return Vector2(c.x * TILE + TILE / 2.0, c.y * TILE + 29)


## Đệ tử lần lượt tiến ra đá, đặt tay, đá phát sáng và báo kết quả, rồi lui về khu chờ.
func start_queue() -> void:
	if _busy or GameState.story_stage != 2:
		return
	_busy = true
	ready_for_player = false
	var npcs: Array = []
	for i in NPC_GENDERS.size():
		npcs.append(_spawn_teen(LINE_CELLS[i], NPC_GENDERS[i], i))
	await get_tree().create_timer(0.8).timeout
	for i in npcs.size():
		var npc: Node2D = npcs[i]
		var rig: Rig = npc.get_meta("rig")
		var walk := create_tween()
		walk.tween_property(npc, "position", _cell_pos(TEST_CELL), 1.6).set_trans(Tween.TRANS_SINE)
		await walk.finished
		rig.set_facing("up")
		var root: Dictionary = SpiritRoots.roll_random_root(_rng)
		var col: Color = root["color"]
		_pulse(col, 0.6)
		_burst(col)
		_float_text(npc, String(root["name"]), col)
		GameState.dialogue_requested.emit("Tiên Trưởng", "%s linh căn, phẩm %s. %s" % [root["name"], GameState.roll_grade(_rng), root["description"]])
		await get_tree().create_timer(1.8).timeout
		rig.set_facing("down")
		var back := create_tween()
		back.tween_property(npc, "position", _cell_pos(WAIT_CELLS[i]), 1.8).set_trans(Tween.TRANS_SINE)
		await back.finished
	var box := DialogueBoxScript.new()
	get_tree().current_scene.add_child(box)
	box.run(StoryData.SPIRIT_CALL, "c1", _on_call_done)
	_busy = false


func _on_call_done() -> void:
	ready_for_player = true


## Người chơi nhấn E tại đá.
func on_player_interact() -> void:
	if GameState.story_stage < 2:
		GameState.dialogue_requested.emit("Tiên Trưởng", "Đá này chưa đến lúc khảo nghiệm.")
		return
	if GameState.story_stage >= 3:
		GameState.dialogue_requested.emit("Tiên Trưởng", "Linh căn của ngươi là %s. Hãy tu luyện cho vững." % GameState.root_type)
		return
	if _busy or not ready_for_player:
		GameState.dialogue_requested.emit("Tiên Trưởng", "Hãy chờ đến lượt, ta sẽ gọi tên.")
		return
	var player = get_tree().get_first_node_in_group("player")
	if player == null:
		return
	_busy = true
	GameState.input_locked = true
	var walk := create_tween()
	walk.tween_property(player, "position", _cell_pos(TEST_CELL), 1.0).set_trans(Tween.TRANS_SINE)
	await walk.finished
	player.rig.set_facing("up")
	var result: Dictionary = GameState.inspect_spirit_root()
	var col: Color = result["color"]
	_pulse(col, 1.0)
	_burst(col)
	await get_tree().create_timer(1.4).timeout
	GameState.story_stage = 3
	GameState.save_game()
	var text := "Ngươi thức tỉnh %s, phẩm cấp %s (%s). %s Linh căn chỉ thức tỉnh một lần; muốn nâng phẩm cấp cần thiên tài địa bảo." % [result["name"], result["grade"], result["category_label"], result["description"]]
	var tree := {"r1": {"speaker": StoryData.FAIRY, "text": text, "end": true}}
	var box := DialogueBoxScript.new()
	get_tree().current_scene.add_child(box)
	box.run(tree, "r1", _on_result_done)


func _on_result_done() -> void:
	ready_for_player = false
	_busy = false
	var player = get_tree().get_first_node_in_group("player")
	if player != null:
		player.rig.set_facing("down")


func _spawn_teen(c: Vector2i, gender: String, idx: int) -> Node2D:
	var n := Node2D.new()
	n.position = _cell_pos(c)
	n.add_child(Factory.make_shadow())
	var rig := Rig.new()
	rig.scale = TEEN_SCALE
	n.add_child(rig)
	var app: Dictionary = Catalog.default_appearance()
	app["gender"] = gender
	app["face_id"] = idx % 3
	app["hair_id"] = (idx + 1) % 4
	app["outfit_id"] = idx % 3
	rig.set_appearance(Catalog.sanitize_appearance(app))
	rig.set_facing("down")
	n.set_meta("rig", rig)
	get_parent().add_child(n)
	return n


func _pulse(col: Color, strength: float) -> void:
	if _stone != null:
		_stone.call("pulse", col, strength)


func _burst(col: Color) -> void:
	if _stone == null:
		return
	var p := CPUParticles2D.new()
	p.texture = load(Defs.FX_DIR + "aura_glow.png")
	p.position = _stone.position + Vector2(0, -14)
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 18
	p.lifetime = 1.2
	p.spread = 180.0
	p.initial_velocity_min = 30.0
	p.initial_velocity_max = 70.0
	p.scale_amount_min = 0.15
	p.scale_amount_max = 0.35
	p.color = col
	var add_mat := CanvasItemMaterial.new()
	add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	p.material = add_mat
	p.emitting = true
	get_parent().add_child(p)
	var t := create_tween()
	t.tween_interval(2.0)
	t.tween_callback(p.queue_free)


func _float_text(npc: Node2D, text: String, col: Color) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", load(Defs.FONT_BOLD))
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.16, 1.0))
	l.add_theme_constant_override("outline_size", 4)
	l.position = Vector2(-40, -110)
	l.size = Vector2(80, 20)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	npc.add_child(l)
	var t := create_tween()
	t.tween_property(l, "position:y", -150.0, 1.6)
	t.parallel().tween_property(l, "modulate:a", 0.0, 1.6)
	t.tween_callback(l.queue_free)
