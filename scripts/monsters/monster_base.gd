extends CharacterBody2D
## Lớp nền quái vật: máu, phòng thủ, AI tuần tra / đuổi / tấn công / quay về, thanh máu, số sát thương,
## animation (idle, move, attack, hurt, die khi có), chết và thưởng.
## Lớp con ghi cấu hình trong _configure() vào cfg. Hành vi đặc biệt đặt trong _extra_tick().

const Factory := preload("res://scripts/entities/sprite_factory.gd")
const Combat := preload("res://scripts/combat/combat.gd")
const QuestData := preload("res://scripts/quest/quest_data.gd")

signal died

var cfg: Dictionary = {}
var base_tint := Color.WHITE
var speed_mul := 1.0
var home := Vector2.ZERO
var hp := 1
var max_hp := 1
var alive := true
var state := "idle" # idle | chase | return | dead
var sprite: AnimatedSprite2D

var _dir := Vector2.ZERO
var _timer := 0.0
var _atk_timer := 0.0
var _bar_timer := 0.0
var _flash := 0.0
var _lock := 0.0 # khóa animation idle/move trong lúc attack / hurt


func _configure() -> void:
	pass


## Hành vi đặc biệt mỗi khung hình (kỹ năng, cuồng nộ...).
func _extra_tick(_delta: float) -> void:
	pass


func _ready() -> void:
	add_to_group("monster")
	_configure()
	hp = int(cfg["hp"])
	max_hp = hp
	home = global_position
	add_child(Factory.make_feet_collider(Vector2(18, 10)))
	add_child(Factory.make_shadow())
	sprite = Factory.make_sprite(cfg["frames"], cfg["frame"], int(cfg["feet_y"]))
	sprite.scale = Vector2.ONE * float(cfg.get("scale", 1.0))
	base_tint = cfg.get("tint", Color.WHITE)
	sprite.modulate = base_tint
	add_child(sprite)
	_play("idle")
	var lbl := Label.new()
	lbl.text = String(cfg["name"])
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", Color(1, 0.4, 0.4))
	lbl.position = Vector2(-50, -54)
	lbl.size = Vector2(100, 14)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(lbl)


## Chạy animation nếu sprite có animation đó (slime có thể thiếu một số animation).
func _play(anim: String) -> void:
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim):
		sprite.play(anim)


func _physics_process(delta: float) -> void:
	if not alive:
		return
	_extra_tick(delta)
	_atk_timer = maxf(0.0, _atk_timer - delta)
	_flash = maxf(0.0, _flash - delta)
	_lock = maxf(0.0, _lock - delta)
	if _bar_timer > 0.0:
		_bar_timer -= delta
		queue_redraw()
	sprite.modulate = Color(1, 0.45, 0.45) if _flash > 0.0 else base_tint

	var p := get_tree().get_first_node_in_group("player") as Node2D
	var to_p := Vector2.ZERO
	var dist := INF
	if p != null:
		to_p = p.global_position - global_position
		dist = to_p.length()

	var dir := Vector2.ZERO
	var speed := float(cfg["speed"]) * speed_mul
	match state:
		"idle":
			if p != null and dist <= float(cfg["detect"]) and GameState.hp > 0:
				state = "chase"
			else:
				_timer -= delta
				if _timer <= 0.0:
					_timer = randf_range(1.0, 2.5)
					_dir = Vector2.ZERO if randf() < 0.4 else Vector2.from_angle(randf() * TAU)
					if global_position.distance_to(home) > float(cfg["roam"]):
						_dir = (home - global_position).normalized()
				dir = _dir
		"chase":
			if p == null or global_position.distance_to(home) > float(cfg["leash"]):
				state = "return"
			elif dist <= float(cfg["attack_range"]):
				if _atk_timer <= 0.0:
					_atk_timer = float(cfg["attack_cd"])
					_play("attack")
					_lock = 0.35
					var res: Dictionary = Combat.damage(float(cfg["atk"]), GameState.player_defense(), 0.0, 1.0)
					if p.has_method("receive_damage"):
						p.receive_damage(int(res["dmg"]))
			else:
				dir = to_p.normalized()
		"return":
			var to_h := home - global_position
			if to_h.length() < 6.0:
				state = "idle"
			else:
				dir = to_h.normalized()
				speed *= 1.2

	velocity = dir * speed
	move_and_slide()
	if absf(velocity.x) > 1.0:
		sprite.flip_h = velocity.x < 0.0
	if _lock <= 0.0:
		_play("move" if velocity.length() > 1.0 else "idle")


## Người chơi đánh trúng.
func take_hit(dmg: int, crit: bool) -> void:
	if not alive:
		return
	hp = maxi(0, hp - dmg)
	_flash = 0.12
	_bar_timer = 3.0
	_play("hurt")
	_lock = 0.3
	queue_redraw()
	var col := Color(1.0, 0.85, 0.3) if crit else Color.WHITE
	Combat.popup(get_parent(), global_position + Vector2(0, -40), str(dmg) + ("!" if crit else ""), col)
	if state == "idle" or state == "return":
		state = "chase"
	if hp <= 0:
		_die()


func _draw() -> void:
	if not alive or _bar_timer <= 0.0:
		return
	draw_rect(Rect2(-14, -62, 28, 5), Color(0.1, 0.05, 0.05))
	draw_rect(Rect2(-13, -61, 26.0 * float(hp) / float(max_hp), 3), Color(0.9, 0.2, 0.2))


func _die() -> void:
	alive = false
	state = "dead"
	velocity = Vector2.ZERO
	_bar_timer = 0.0
	remove_from_group("monster")
	set_deferred("collision_layer", 0)
	set_deferred("collision_mask", 0)
	_play("die")
	var exp_gain := int(cfg["exp"])
	GameState.add_cultivation_qi(float(exp_gain))
	var loot_text := ""
	for entry in cfg["loot"]:
		var e: Dictionary = entry
		if randf() < float(e["chance"]):
			GameState.add_item(String(e["item"]), 1)
			loot_text += " +1 %s." % String(QuestData.ITEM_NAMES.get(e["item"], e["item"]))
	GameState.dialogue_requested.emit("Hệ thống", "Đã tiêu diệt %s. +%d tu vi.%s" % [cfg["name"], exp_gain, loot_text])
	GameState.report_kill(String(cfg["id"]))
	died.emit()
	var t := create_tween()
	t.tween_interval(0.5)
	t.tween_property(self, "modulate:a", 0.0, 0.5)
	t.tween_callback(queue_free)
