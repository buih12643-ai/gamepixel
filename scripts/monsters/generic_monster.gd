extends "res://scripts/monsters/monster_base.gd"
## Quái vật theo dữ liệu: loài thường (MonsterData.DEFS) hoặc yêu quái (id "yeu:<loài>:<bậc>:<lv>", YeuData).
## Kỹ năng riêng của từng loài xử lý trong _species_tick(). Lang Vương (boss cũ) giữ kỹ năng Hống Thiên.

const Defs := preload("res://scripts/data/sprite_defs.gd")
const MonsterData := preload("res://scripts/monsters/monster_data.gd")
const YeuData := preload("res://scripts/monsters/yeu_data.gd")
const YeuSprites := preload("res://scripts/monsters/yeu_sprites.gd")

const SLAM_RADIUS := 90.0

var monster_id := "slime"
var mp := 0.0
var max_mp := 0.0
var _slam_cd := 0.0
var _enraged := false
var _skill_cd := 0.0
var _dash_t := 0.0
var _dash_mult := 1.0
var _charge_hit := false


func _is_yeu() -> bool:
	return monster_id.begins_with("yeu:")


func _configure() -> void:
	if _is_yeu():
		var parts := monster_id.split(":")
		cfg = YeuData.build_def(parts[1], parts[2], int(parts[3]))
		cfg["frames"] = YeuSprites.frames(parts[1], parts[2])
		cfg["frame"] = Vector2i(48, 48)
		cfg["feet_y"] = 44
		cfg["name"] = "%s Lv%d" % [cfg["name"], int(cfg["lv"])]
	else:
		var d: Dictionary = MonsterData.DEFS.get(monster_id, MonsterData.DEFS["slime"]).duplicate(true)
		d["name"] = "%s Lv%d" % [d["name"], int(d["lv"])]
		d["frames"] = Factory.slime_frames()
		d["frame"] = Defs.SLIME_FRAME
		d["feet_y"] = Defs.SLIME_FEET_Y
		cfg = d
	cfg["id"] = monster_id
	mp = float(cfg.get("mp", 0.0))
	max_mp = mp


func _extra_tick(delta: float) -> void:
	if _is_yeu():
		mp = minf(max_mp, mp + 3.0 * delta)
		_skill_cd = maxf(0.0, _skill_cd - delta)
		speed_mul = _dash_mult if _dash_t > 0.0 else 1.0
		_dash_t = maxf(0.0, _dash_t - delta)
		var p0 := get_tree().get_first_node_in_group("player") as Node2D
		if p0 != null and alive and state == "chase":
			_species_tick(p0)
	elif bool(cfg.get("boss", false)):
		_boss_tick(delta)


## Kỹ năng riêng của loài. Chỉ dùng khi đang đuổi người chơi và đủ linh lực.
func _species_tick(p: Node2D) -> void:
	var dist := global_position.distance_to(p.global_position)
	var sk := String(cfg["skill"])
	if _dash_t > 0.0 and sk == "charge" and not _charge_hit and dist <= float(cfg["attack_range"]) + 8.0:
		_charge_hit = true
		var dir := (p.global_position - global_position).normalized()
		_hit_player(p, 1.0)
		if p.has_method("apply_knockback"):
			p.apply_knockback(dir * 170.0)
	if _skill_cd > 0.0 or mp < float(cfg["skill_mp"]):
		return
	match sk:
		"dash": # Lang: lao tới nhanh
			if dist >= 60.0 and dist <= 150.0:
				_dash_mult = 2.5
				_dash_t = 0.35
				_cast()
		"aoe": # Hùng: đập đất đánh vùng quanh mình
			if dist <= 70.0:
				_hit_player(p, 1.0)
				if p.has_method("apply_root"):
					p.apply_root(0.8)
				_ring(70.0, Color(0.85, 0.7, 0.4))
				_cast()
		"ranged": # Hồ: linh thuật từ xa, theo thần thức
			if dist >= 110.0 and dist <= 200.0:
				_hit_player(p, 1.3, 0.5)
				_cast()
		"poison": # Nhện Độc: cắn độc, gây suy yếu theo thời gian
			if dist <= float(cfg["attack_range"]) + 6.0:
				if p.has_method("apply_poison"):
					p.apply_poison(float(cfg["atk"]) * 0.08, 4.0)
				_cast()
		"charge": # Trư: húc lao, đẩy lùi người chơi
			if dist >= 90.0 and dist <= 200.0:
				_dash_mult = 2.2
				_dash_t = 0.4
				_charge_hit = false
				_cast()
		"lifesteal": # Ma Chu: cắn hút máu, hồi lại một phần sinh lực đã gây ra
			if dist <= float(cfg["attack_range"]) + 10.0:
				var before := GameState.hp
				_hit_player(p, 1.0)
				var dealt := maxi(0, before - GameState.hp)
				hp = mini(max_hp, hp + int(dealt * 0.5))
				if dealt > 0:
					Combat.popup(get_parent(), global_position + Vector2(0, -36), "+%d" % int(dealt * 0.5), Color(0.9, 0.3, 0.3))
				_cast()
		"trap": # Thôn Thiên Mãng: quấn trói người chơi tại chỗ đứng
			if dist <= 200.0:
				_place_trap(p.global_position)
				_cast()


func _cast() -> void:
	mp -= float(cfg["skill_mp"])
	_skill_cd = float(cfg["skill_cd"]) * (0.8 if String(cfg["tier"]) == "boss" else 1.0)
	Combat.popup(get_parent(), global_position + Vector2(0, -56), String(cfg["skill_name"]), Color(1, 0.85, 0.5))


## Sát thương kỹ năng = Công x mult + Thần thức x shen_k, tính với thủ người chơi.
func _hit_player(p: Node2D, mult: float, shen_k: float = 0.0) -> void:
	var power := float(cfg["atk"]) * mult + float(cfg.get("shen", 0.0)) * shen_k
	var res: Dictionary = Combat.damage(power, GameState.player_defense(), 0.0, 1.0)
	if p.has_method("receive_damage"):
		p.receive_damage(int(res["dmg"]))


func _ring(radius: float, col: Color) -> void:
	var poly := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 28:
		pts.append(Vector2.from_angle(TAU * float(i) / 28.0) * radius)
	poly.polygon = pts
	poly.color = Color(col.r, col.g, col.b, 0.35)
	poly.position = global_position + Vector2(0, -8)
	poly.z_index = 25
	get_parent().add_child(poly)
	var t := poly.create_tween()
	t.tween_property(poly, "modulate:a", 0.0, 0.5)
	t.tween_callback(poly.queue_free)


func _place_trap(pos: Vector2) -> void:
	var poly := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 20:
		pts.append(Vector2.from_angle(TAU * float(i) / 20.0) * 28.0)
	poly.polygon = pts
	poly.color = Color(0.6, 1.0, 0.6, 0.35)
	poly.position = pos
	poly.z_index = 5
	get_parent().add_child(poly)
	var t := poly.create_tween()
	t.tween_interval(0.9)
	t.tween_callback(_trap_fire.bind(pos, poly))


func _trap_fire(pos: Vector2, poly: Polygon2D) -> void:
	var p = get_tree().get_first_node_in_group("player")
	if p != null and p.global_position.distance_to(pos) <= 28.0 and p.has_method("apply_root"):
		p.apply_root(2.0)
		Combat.popup(get_parent(), pos + Vector2(0, -40), "Bị trói!", Color(0.6, 1.0, 0.6))
	if is_instance_valid(poly):
		poly.queue_free()


## Lang Vương (boss cũ): cuồng nộ dưới 50% máu, Hống Thiên đánh vùng mỗi 6 giây.
func _boss_tick(delta: float) -> void:
	_slam_cd = maxf(0.0, _slam_cd - delta)
	if not _enraged and hp < max_hp / 2:
		_enraged = true
		cfg["speed"] = float(cfg["speed"]) * 1.4
		Combat.popup(get_parent(), global_position + Vector2(0, -60), "Cuồng nộ!", Color(1, 0.4, 0.3))
	var p := get_tree().get_first_node_in_group("player") as Node2D
	if p == null or state != "chase" or _slam_cd > 0.0:
		return
	if global_position.distance_to(p.global_position) <= SLAM_RADIUS:
		_slam_cd = 6.0
		_hit_player(p, 1.8)
		Combat.popup(get_parent(), global_position + Vector2(0, -60), "Hống Thiên!", Color(0.8, 0.9, 1.0))
		_ring(SLAM_RADIUS, Color(0.7, 0.85, 1.0))
