extends Node2D
## Bản đồ "Thanh Vân Thôn" (Giai đoạn 2):
## TileMapLayer (cỏ, hoa, bụi cỏ, đất, đá, nước, đường lát đá, quảng trường),
## lớp bọt nước ven bờ, vật thể tiên hiệp (cây đào/thông/xanh, đèn đá, trúc, bia đo linh căn, lư hương)
## sắp xếp theo Y-Sort để nhân vật đi trước/sau tự nhiên, kèm hiệu ứng ánh sáng & cánh hoa rơi.

const TILE := 32
const MAP_W := 50
const MAP_H := 36
const PATH_ROW := 18
const PATH_COL := 25
const PLAZA := Rect2i(21, 14, 9, 7)

const Defs := preload("res://scripts/data/sprite_defs.gd")
const Factory := preload("res://scripts/entities/sprite_factory.gd")
const TB := preload("res://scripts/world/tileset_builder.gd")
const PlayerScript := preload("res://scripts/player/player.gd")
const ElderScript := preload("res://scripts/npc/elder_npc.gd")
const SlimeScript := preload("res://scripts/monsters/slime.gd")
const MonsterSpawnerScript := preload("res://scripts/monsters/monster_spawner.gd")
const HudScript := preload("res://scripts/ui/hud.gd")
const StoryDirectorScript := preload("res://scripts/story/story_director.gd")
const QuestPanelScript := preload("res://scripts/ui/quest_panel.gd")
const CombatBarScript := preload("res://scripts/ui/combat_bar.gd")
const StatPanelScript := preload("res://scripts/ui/stat_panel.gd")

# Hồ nước: tâm (ô) và bán kính (ô)
const PONDS := [
	{"c": Vector2(35, 9), "r": Vector2(5.5, 3.5)},
	{"c": Vector2(13, 26), "r": Vector2(6.5, 3.2)},
]
const ROCK_CELLS := [
	Vector2i(6, 8), Vector2i(7, 8), Vector2i(6, 9),
	Vector2i(43, 24), Vector2i(44, 24), Vector2i(43, 25),
	Vector2i(16, 6), Vector2i(30, 30), Vector2i(31, 30),
	Vector2i(41, 14), Vector2i(10, 31),
]

var ground: TileMapLayer
var shore: TileMapLayer
var props_layer: Node2D
var water_set := {}
var blocked := {}
var water_alt := false
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	y_sort_enabled = true
	rng.seed = 7
	var ts := TB.build()

	ground = TileMapLayer.new()
	ground.name = "GroundLayer"
	ground.tile_set = ts
	ground.z_index = -10
	add_child(ground)

	shore = TileMapLayer.new()
	shore.name = "ShoreLayer"
	shore.tile_set = ts
	shore.z_index = -9
	add_child(shore)

	props_layer = Node2D.new()
	props_layer.name = "WorldYSort"
	props_layer.y_sort_enabled = true
	add_child(props_layer)

	_paint_terrain()
	_paint_shore()
	_build_borders()
	_place_props()
	_spawn_entities()
	_add_ambient_effects()

	var hud := CanvasLayer.new()
	hud.set_script(HudScript)
	add_child(hud)
	var qp := CanvasLayer.new()
	qp.set_script(QuestPanelScript)
	add_child(qp)
	var cb := CanvasLayer.new()
	cb.set_script(CombatBarScript)
	add_child(cb)
	var sp := CanvasLayer.new()
	sp.set_script(StatPanelScript)
	add_child(sp)

	var t := Timer.new()
	t.wait_time = 0.7
	t.autostart = true
	t.timeout.connect(_toggle_water)
	add_child(t)


func _in_pond(x: int, y: int) -> bool:
	for p in PONDS:
		var dx: float = (x - p["c"].x) / p["r"].x
		var dy: float = (y - p["c"].y) / p["r"].y
		if dx * dx + dy * dy <= 1.0:
			return true
	return false


func _paint_terrain() -> void:
	# Lớp cỏ nền, hoa dại và bụi cỏ
	for x in MAP_W:
		for y in MAP_H:
			var r := rng.randf()
			var a: Vector2i = TB.GRASS[rng.randi_range(0, 3)]
			if r > 0.93:
				a = TB.GRASS_FLOWER
			elif r > 0.85:
				a = TB.GRASS_TUFT
			ground.set_cell(Vector2i(x, y), TB.SRC_TERRAIN, a)

	# Đường đất ven lối đi
	for x in MAP_W:
		for y in MAP_H:
			var near_path := absi(y - PATH_ROW) == 1 or absi(x - PATH_COL) == 1
			if near_path and rng.randf() < 0.42:
				ground.set_cell(Vector2i(x, y), TB.SRC_TERRAIN, TB.DIRT[rng.randi_range(0, 1)])

	# Đường lát đá chính
	for x in MAP_W:
		ground.set_cell(Vector2i(x, PATH_ROW), TB.SRC_TERRAIN, TB.PATH[x % 2])
	for y in MAP_H:
		ground.set_cell(Vector2i(PATH_COL, y), TB.SRC_TERRAIN, TB.PATH[y % 2])

	# Quảng trường trung tâm Thanh Vân Thôn
	for x in range(PLAZA.position.x, PLAZA.end.x):
		for y in range(PLAZA.position.y, PLAZA.end.y):
			var motif := 1 if (x == 25 and y == 17) else 0
			ground.set_cell(Vector2i(x, y), TB.SRC_TERRAIN, TB.PLAZA[motif])

	# Hồ nước (có va chạm)
	for x in MAP_W:
		for y in MAP_H:
			if _in_pond(x, y):
				var c := Vector2i(x, y)
				water_set[c] = true
				blocked[c] = true
				ground.set_cell(c, TB.SRC_TERRAIN, TB.WATER)

	# Đá tảng (có va chạm)
	for c in ROCK_CELLS:
		blocked[c] = true
		ground.set_cell(c, TB.SRC_TERRAIN, TB.ROCK[(c.x + c.y) % 2])


## Lớp bọt nước ở rìa hồ: mặt nạ 4 bit (Bắc=1, Đông=2, Nam=4, Tây=8).
func _paint_shore() -> void:
	var dirs := {1: Vector2i(0, -1), 2: Vector2i(1, 0), 4: Vector2i(0, 1), 8: Vector2i(-1, 0)}
	for c in water_set:
		var mask := 0
		for bit in dirs:
			var n: Vector2i = c + dirs[bit]
			var inside := n.x >= 0 and n.y >= 0 and n.x < MAP_W and n.y < MAP_H
			if inside and not water_set.has(n):
				mask |= bit
		if mask > 0:
			shore.set_cell(c, TB.SRC_SHORE, Vector2i(mask & 3, mask >> 2))


func _toggle_water() -> void:
	water_alt = not water_alt
	var a: Vector2i = TB.WATER2 if water_alt else TB.WATER
	for c in water_set:
		ground.set_cell(c, TB.SRC_TERRAIN, a)


func _build_borders() -> void:
	var w := float(MAP_W * TILE)
	var h := float(MAP_H * TILE)
	_add_wall(Rect2(-32, -32, w + 64, 32))
	_add_wall(Rect2(-32, h, w + 64, 32))
	_add_wall(Rect2(-32, 0, 32, h))
	_add_wall(Rect2(w, 0, 32, h))


func _add_wall(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.position = rect.get_center()
	var shape := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = rect.size
	shape.shape = rs
	body.add_child(shape)
	add_child(body)


func _cell_pos(c: Vector2i) -> Vector2:
	return Vector2(c.x * TILE + TILE / 2.0, c.y * TILE + 29)


func _add_tree(c: Vector2i, variant: int) -> void:
	blocked[c] = true
	props_layer.add_child(Factory.make_prop(Defs.TREES_SHEET, variant, Defs.TREES_FRAME, Defs.TREES_BASE_Y, _cell_pos(c), Vector2(14, 8)))


func _add_decor(c: Vector2i, variant: int, collider: Vector2) -> void:
	blocked[c] = true
	props_layer.add_child(Factory.make_prop(Defs.DECOR_SHEET, variant, Defs.DECOR_FRAME, Defs.DECOR_BASE_Y, _cell_pos(c), collider))


func _place_props() -> void:
	# Cây đào hoa ở bốn góc quảng trường
	for c in [Vector2i(20, 13), Vector2i(30, 13), Vector2i(20, 21), Vector2i(30, 21)]:
		_add_tree(c, 0)

	# Bia Đá Đo Linh Căn & Lư Hương Tiên Gia tại khu vực quảng trường
	_add_decor(Vector2i(24, 15), 2, Vector2(18, 10))
	_add_decor(Vector2i(26, 15), 3, Vector2(18, 10))

	# Đèn đá cạnh đường chính
	for c in [Vector2i(22, 17), Vector2i(28, 19)]:
		_add_decor(c, 0, Vector2(14, 8))

	# Khóm trúc ven hồ và lối nhỏ
	for c in [Vector2i(6, 22), Vector2i(7, 22), Vector2i(20, 27), Vector2i(19, 23), Vector2i(28, 7), Vector2i(41, 8)]:
		_add_decor(c, 1, Vector2(16, 8))

	# Rừng viền quanh bản đồ (chừa lối đi)
	for i in range(0, MAP_W, 2):
		for y in [1, MAP_H - 1]:
			if absi(i - PATH_COL) > 1:
				var c := Vector2i(i, y)
				if not blocked.has(c):
					_add_tree(c, rng.randi_range(1, 2))
	for j in range(2, MAP_H - 1, 2):
		for x in [0, MAP_W - 1]:
			if absi(j - PATH_ROW) > 1:
				var c := Vector2i(x, j)
				if not blocked.has(c):
					_add_tree(c, rng.randi_range(1, 2))

	# Cây rải rác bên trong
	var spawn := Vector2(25, 17)
	var placed := 0
	var tries := 0
	while placed < 70 and tries < 600:
		tries += 1
		var c := Vector2i(rng.randi_range(2, MAP_W - 3), rng.randi_range(3, MAP_H - 3))
		if blocked.has(c) or Vector2(c).distance_to(spawn) < 7.0:
			continue
		if absi(c.y - PATH_ROW) <= 1 or absi(c.x - PATH_COL) <= 1:
			continue
		if PLAZA.grow(1).has_point(c) or _near_blocked(c):
			continue
		_add_tree(c, rng.randi_range(0, 2))
		placed += 1


func _near_blocked(c: Vector2i) -> bool:
	for dx in range(-1, 2):
		for dy in range(-1, 2):
			if blocked.has(c + Vector2i(dx, dy)):
				return true
	return false


func _spawn_entities() -> void:
	var elder := StaticBody2D.new()
	elder.set_script(ElderScript)
	elder.position = _cell_pos(Vector2i(27, 16))
	props_layer.add_child(elder)

	# quái vật theo khu vực và cấp độ, hồi sinh sau khi bị giết (MonsterData.SPAWNS)
	var spawner := Node2D.new()
	spawner.set_script(MonsterSpawnerScript)
	props_layer.add_child(spawner)

	var player := CharacterBody2D.new()
	player.set_script(PlayerScript)
	player.position = GameState.last_map_pos if GameState.has_last_map_pos else _cell_pos(Vector2i(25, 17))
	props_layer.add_child(player)
	player.set_camera_limits(Rect2(0, 0, MAP_W * TILE, MAP_H * TILE))
	# Đạo diễn sự kiện tiên trưởng (chạy một lần, trạng thái lưu trong GameState.story_stage)
	var director := Node2D.new()
	director.set_script(StoryDirectorScript)
	props_layer.add_child(director)


## Hiệu ứng cánh hoa/lá nhẹ bay trong gió tạo chiều sâu cổ trang.
func _add_ambient_effects() -> void:
	var leaves := CPUParticles2D.new()
	leaves.name = "AmbientBlossomLeaves"
	leaves.texture = load(Defs.LEAF_TEX)
	leaves.amount = 24
	leaves.lifetime = 6.0
	leaves.preprocess = 2.0
	leaves.z_index = 20
	leaves.position = Vector2(MAP_W * TILE * 0.5, MAP_H * TILE * 0.4)
	leaves.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	leaves.emission_rect_extents = Vector2(MAP_W * TILE * 0.48, MAP_H * TILE * 0.45)
	leaves.direction = Vector2(0.45, 0.85)
	leaves.spread = 20.0
	leaves.gravity = Vector2(6.0, 10.0)
	leaves.initial_velocity_min = 10.0
	leaves.initial_velocity_max = 22.0
	leaves.angular_velocity_min = -45.0
	leaves.angular_velocity_max = 45.0
	add_child(leaves)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		GameState.set_meditating(false)
		GameState.save_game()
		get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
