extends CharacterBody2D
## Người chơi: di chuyển 4 hướng, camera, tương tác E, ngồi thiền Q (xếp bằng thật) và hiệu ứng đột phá.
## Q: ngồi xuống -> thiền (hấp thụ linh khí). Q lần nữa hoặc nhấn phím di chuyển: đứng dậy bằng hoạt ảnh,
## tiến độ tu vi đã tích lũy được giữ nguyên (nằm trong GameState).

const SPEED := 160.0
const Defs := preload("res://scripts/data/sprite_defs.gd")
const Factory := preload("res://scripts/entities/sprite_factory.gd")
const Rig := preload("res://scripts/entities/character_rig.gd")
const QiFx := preload("res://scripts/effects/qi_absorb_effect.gd")
const SettingsStore := preload("res://scripts/data/settings_store.gd")

var camera: Camera2D
var rig: Node2D
var _attack_cd := 0.0
var _poison_t := 0.0
var _poison_dps := 0.0
var _poison_acc := 0.0
var _root_t := 0.0
var _kb := Vector2.ZERO
var _cds := {} # hồi chiêu kỹ năng theo phím
const SkillData := preload("res://scripts/combat/skills.gd")
const Combat := preload("res://scripts/combat/combat.gd")
var qi_fx: Node2D
var name_label: Label
var facing := "down"
var _qi_accumulator := 0.0
var _save_timer := 0.0
var _shake := 0.0
var _root_cache := ""


func _ready() -> void:
	add_to_group("player")
	add_child(Factory.make_feet_collider(Vector2(16, 10)))
	add_child(Factory.make_shadow())

	# Thứ tự node = thứ tự vẽ: hiệu ứng lớp sau -> nhân vật -> hiệu ứng lớp trước
	qi_fx = QiFx.new()
	add_child(qi_fx)
	rig = Rig.new()
	add_child(rig)
	add_child(qi_fx.front_painter)

	rig.set_appearance(GameState.appearance)
	rig.set_facing(facing)
	_root_cache = GameState.root_type
	qi_fx.configure(GameState.root_type)
	qi_fx.set_center(rig.body_center())
	qi_fx.burst_triggered.connect(_on_burst)

	camera = Camera2D.new()
	camera.zoom = Vector2(2, 2)
	camera.position = Vector2(0, -28)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 8.0
	add_child(camera)

	name_label = Label.new()
	name_label.text = GameState.player_name
	name_label.add_theme_font_override("font", load(Defs.FONT_SEMIBOLD))
	name_label.add_theme_font_size_override("font_size", 13)
	name_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.8))
	name_label.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.16, 1.0))
	name_label.add_theme_constant_override("outline_size", 4)
	name_label.position = Vector2(-50, -86)
	name_label.size = Vector2(100, 16)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(name_label)

	GameState.appearance_changed.connect(_on_appearance_changed)
	GameState.stats_changed.connect(_on_stats_changed)
	GameState.meditation_changed.connect(_on_meditation_changed)
	GameState.breakthrough_performed.connect(_on_breakthrough_performed)
	if GameState.is_meditating:
		rig.snap_meditating()
		qi_fx.set_active(true)


func _on_appearance_changed() -> void:
	rig.set_appearance(GameState.appearance)


func _on_stats_changed() -> void:
	if name_label != null:
		name_label.text = GameState.player_name
	if GameState.root_type != _root_cache:
		_root_cache = GameState.root_type
		qi_fx.configure(GameState.root_type) # kiểm tra linh căn xong: linh khí đổi sang hình thái tương ứng


func _on_meditation_changed(active: bool) -> void:
	if active:
		velocity = Vector2.ZERO
		rig.begin_sit()
		qi_fx.set_active(true)
	else:
		rig.begin_stand()
		qi_fx.set_active(false)


func _on_breakthrough_performed(_realm_label: String, is_major: bool) -> void:
	qi_fx.play_breakthrough(is_major)


func _on_burst(is_major: bool) -> void:
	if SettingsStore.screen_shake_enabled():
		_shake = 0.5 if is_major else 0.35


func set_camera_limits(area: Rect2) -> void:
	camera.limit_left = int(area.position.x)
	camera.limit_top = int(area.position.y)
	camera.limit_right = int(area.end.x)
	camera.limit_bottom = int(area.end.y)


func _process(delta: float) -> void:
	qi_fx.set_center(rig.body_center())
	if _shake > 0.0:
		_shake = maxf(0.0, _shake - delta)
		camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * 3.0 * (_shake / 0.35)
	elif camera.offset != Vector2.ZERO:
		camera.offset = Vector2.ZERO


func _physics_process(delta: float) -> void:
	_attack_cd = maxf(0.0, _attack_cd - delta)
	_status_tick(delta)
	for s in _cds.keys():
		_cds[s] = maxf(0.0, float(_cds[s]) - delta)
	# Đang hội thoại / sự kiện: khóa di chuyển
	if GameState.input_locked:
		velocity = Vector2.ZERO
		rig.set_walking(false)
		return
	# Đang thiền hoặc đang chuyển tư thế (ngồi xuống / đứng dậy): khóa di chuyển
	if GameState.is_meditating or rig.is_transitioning():
		velocity = Vector2.ZERO
		if GameState.is_meditating and rig.mode == "med":
			_qi_accumulator += GameState.get_absorption_rate() * delta
			if _qi_accumulator >= 1.0:
				var gain := int(floor(_qi_accumulator))
				_qi_accumulator -= float(gain)
				GameState.add_cultivation_qi(float(gain))
			_save_timer += delta
			if _save_timer >= 3.0:
				_save_timer = 0.0
				GameState.update_map_position(global_position)
				GameState.save_game()
		return

	var dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = dir * SPEED * (0.0 if _root_t > 0.0 else 1.0) + _kb
	if dir != Vector2.ZERO:
		if absf(dir.x) > absf(dir.y):
			facing = "right" if dir.x > 0.0 else "left"
		else:
			facing = "down" if dir.y > 0.0 else "up"
		rig.set_facing(facing)
	rig.set_walking(dir != Vector2.ZERO)
	move_and_slide()
	GameState.update_map_position(global_position)


func _unhandled_input(event: InputEvent) -> void:
	if GameState.input_locked:
		return
	if _is_attack_press(event):
		_try_attack()
		return
	var slot := _slot_from_event(event)
	if slot != "":
		cast(slot)
		return
	if event.is_action_pressed("interact"):
		_interact()
	elif event.is_action_pressed("meditate"):
		GameState.set_meditating(not GameState.is_meditating)
	elif GameState.is_meditating and _is_move_press(event):
		GameState.set_meditating(false) # nhấn phím di chuyển: kết thúc thiền, đứng dậy


func _is_move_press(event: InputEvent) -> bool:
	return event.is_action_pressed("move_left") or event.is_action_pressed("move_right") \
		or event.is_action_pressed("move_up") or event.is_action_pressed("move_down")


func _interact() -> void:
	if rig.is_transitioning():
		return # không tương tác khi đang ngồi xuống / đứng dậy
	for n in get_tree().get_nodes_in_group("npc"):
		if global_position.distance_to(n.global_position) < 68.0:
			if n.has_method("talk"):
				n.talk() # talk() tự dừng thiền nếu đang thiền
			return


## ------------------------------------------------------------------ chiến đấu
func _is_attack_press(event: InputEvent) -> bool:
	return event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE


## Phím 1–9, F/G/V/B, hoặc chuột trái (phù tại con trỏ -> slot "9").
func _slot_from_event(event: InputEvent) -> String:
	if event is InputEventMouseButton:
		return "9" if event.pressed and event.button_index == MOUSE_BUTTON_LEFT else ""
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = event.keycode
		if k >= KEY_1 and k <= KEY_9:
			return str(k - KEY_0)
		match k:
			KEY_F:
				return "F"
			KEY_G:
				return "G"
			KEY_V:
				return "V"
			KEY_B:
				return "B"
	return ""


func _facing_dir() -> Vector2:
	match facing:
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
	return Vector2.DOWN


func _try_attack() -> void:
	if _attack_cd > 0.0 or rig.is_transitioning():
		return
	if GameState.is_meditating:
		GameState.set_meditating(false)
	_attack_cd = GameState.ATTACK_COOLDOWN
	var dir := _facing_dir()
	_swing(dir)
	var lunge := create_tween()
	lunge.tween_property(rig, "position", dir * 4.0, 0.08)
	lunge.tween_property(rig, "position", Vector2.ZERO, 0.12)
	for m in get_tree().get_nodes_in_group("monster"):
		var to: Vector2 = m.global_position - global_position
		var dist := to.length()
		if dist > GameState.ATTACK_RANGE:
			continue
		if dist > 18.0 and dir.dot(to.normalized()) < 0.25:
			continue # ngoài vùng quạt đánh
		var mcfg: Dictionary = m.cfg
		var res: Dictionary = Combat.damage(GameState.player_attack(), float(mcfg["def"]), GameState.player_crit_rate(), GameState.player_crit_mult())
		m.take_hit(int(res["dmg"]), bool(res["crit"]))


## Vệt kiếm hình cung hướng về phía đang nhìn.
func _swing(dir: Vector2) -> void:
	var ln := Line2D.new()
	ln.width = 4.0
	ln.default_color = Color(1.0, 0.9, 0.5, 0.9)
	ln.z_index = 30
	var base := dir.angle()
	for i in 9:
		var a := base - 1.0 + 2.0 * float(i) / 8.0
		ln.add_point(Vector2.from_angle(a) * 34.0)
	ln.position = global_position + Vector2(0, -20)
	get_parent().add_child(ln)
	var t := ln.create_tween()
	t.tween_property(ln, "modulate:a", 0.0, 0.25)
	t.tween_callback(ln.queue_free)


## Nhận sát thương từ quái. Hết máu thì về Thanh Vân Thôn với đầy máu.
func receive_damage(amount: int) -> void:
	GameState.hp = maxi(0, GameState.hp - amount)
	Combat.popup(get_parent(), global_position + Vector2(0, -30), "-%d" % amount, Color(1.0, 0.4, 0.4))
	GameState.stats_changed.emit()
	if GameState.hp <= 0:
		_respawn()


func _respawn() -> void:
	GameState.hp = GameState.max_hp
	GameState.mp = GameState.max_mp
	velocity = Vector2.ZERO
	global_position = Vector2(25 * 32 + 16, 17 * 32 + 29)
	GameState.stats_changed.emit()
	GameState.dialogue_requested.emit("Hệ thống", "Ngươi kiệt sức, được đưa về Thanh Vân Thôn nghỉ ngơi.")

## ------------------------------------------------------------------ kỹ năng & đại chiêu
func basic_cd_left() -> float:
	return _attack_cd


func cooldown_left(slot: String) -> float:
	return float(_cds.get(slot, 0.0))


## Thi triển kỹ năng theo slot. Không có mục tiêu thì không tốn linh khí hay hồi chiêu.
func cast(slot: String) -> void:
	if GameState.input_locked or rig.is_transitioning():
		return
	var sk: Dictionary = SkillData.get_slot(slot)
	if sk.is_empty() or cooldown_left(slot) > 0.0:
		return
	var item := String(sk.get("item", ""))
	if GameState.player_shen() < float(sk["shen"]):
		GameState.dialogue_requested.emit("Hệ thống", "Thần thức chưa đủ để thi triển %s." % sk["name"])
		return
	if item != "" and int(GameState.items.get(item, 0)) <= 0:
		GameState.dialogue_requested.emit("Hệ thống", "Ngươi không còn %s." % GameState.QuestData.ITEM_NAMES.get(item, item))
		return
	if GameState.mp < int(sk["cost"]):
		GameState.dialogue_requested.emit("Hệ thống", "Linh khí không đủ để thi triển %s." % sk["name"])
		return
	if GameState.is_meditating:
		GameState.set_meditating(false)
	var shape := String(sk["shape"])
	var col: Color = sk["color"]

	if shape == "heal":
		GameState.mp -= int(sk["cost"])
		var heal := int(GameState.max_hp * float(sk["heal"]))
		GameState.hp = mini(GameState.max_hp, GameState.hp + heal)
		_cds[slot] = float(sk["cd"])
		GameState.stats_changed.emit()
		Combat.popup(get_parent(), global_position + Vector2(0, -40), "+%d" % heal, col)
		_burst(global_position + Vector2(0, -16), 60.0, col)
		return

	var center := _aim_point(sk)
	var targets := _find_targets(sk, center)
	if targets.is_empty():
		GameState.dialogue_requested.emit("Hệ thống", "Không có mục tiêu trong tầm.")
		return
	if shape == "single":
		center = targets[0].global_position + Vector2(0, -16)
	GameState.mp -= int(sk["cost"])
	if item != "":
		GameState.add_item(item, -1)
	_cds[slot] = float(sk["cd"])
	var power := GameState.skill_power(float(sk["mult"]))
	for m in targets:
		var res: Dictionary = Combat.damage(power, float(m.cfg["def"]), GameState.player_crit_rate(), GameState.player_crit_mult())
		m.take_hit(int(res["dmg"]), bool(res["crit"]))
	_burst(center, 24.0 if shape == "single" else float(sk["radius"]), col)
	GameState.stats_changed.emit()
	Combat.popup(get_parent(), global_position + Vector2(0, -52), String(sk["name"]), col)


func _aim_point(sk: Dictionary) -> Vector2:
	if String(sk["shape"]) == "cursor":
		var m := get_global_mouse_position()
		var d := m - global_position
		var reach := float(sk["range"])
		if d.length() > reach:
			m = global_position + d.normalized() * reach
		return m
	return global_position + Vector2(0, -16)


func _find_targets(sk: Dictionary, center: Vector2) -> Array:
	var out: Array = []
	var monsters := get_tree().get_nodes_in_group("monster")
	if String(sk["shape"]) == "single":
		var best: Node = null
		var best_d := float(sk["range"])
		for m in monsters:
			var d: float = m.global_position.distance_to(global_position)
			if d <= best_d:
				best_d = d
				best = m
		if best != null:
			out.append(best)
		return out
	var radius := float(sk["radius"])
	for m in monsters:
		if m.global_position.distance_to(center) <= radius + 12.0:
			out.append(m)
	return out


func _burst(center: Vector2, radius: float, col: Color) -> void:
	var poly := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 24:
		pts.append(Vector2.from_angle(TAU * float(i) / 24.0) * maxf(radius, 6.0))
	poly.polygon = pts
	poly.color = Color(col.r, col.g, col.b, 0.45)
	poly.position = center
	poly.z_index = 30
	get_parent().add_child(poly)
	var t := poly.create_tween()
	t.tween_property(poly, "modulate:a", 0.0, 0.45)
	t.tween_callback(poly.queue_free)


## ------------------------------------------------------------------ trạng thái từ yêu quái
## Độc: mất sinh lực theo thời gian (không cộng dồn, lấy mức mạnh hơn).
func apply_poison(dps: float, secs: float) -> void:
	_poison_dps = maxf(_poison_dps, dps)
	_poison_t = maxf(_poison_t, secs)


## Trói: không di chuyển được trong thời gian ngắn.
func apply_root(secs: float) -> void:
	_root_t = maxf(_root_t, secs)


## Đẩy lùi: vận tốc đẩy giảm dần.
func apply_knockback(v: Vector2) -> void:
	_kb = v


func _status_tick(delta: float) -> void:
	if _root_t > 0.0:
		_root_t = maxf(0.0, _root_t - delta)
	_kb = _kb.move_toward(Vector2.ZERO, 900.0 * delta)
	if _poison_t > 0.0:
		_poison_t = maxf(0.0, _poison_t - delta)
		_poison_acc += _poison_dps * delta
		if _poison_acc >= 1.0:
			var n := int(_poison_acc)
			_poison_acc -= float(n)
			GameState.hp = maxi(0, GameState.hp - n)
			GameState.stats_changed.emit()
			if GameState.hp <= 0:
				_respawn()
	else:
		_poison_dps = 0.0

