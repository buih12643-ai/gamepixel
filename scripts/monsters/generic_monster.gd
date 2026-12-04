extends "res://scripts/monsters/monster_base.gd"
## Quái vật theo dữ liệu MonsterData (Giai đoạn 5). Chọn loại bằng biến monster_id trước khi thêm vào cảnh.
## Boss (boss = true): kỹ năng "Hống Thiên" đánh vùng quanh boss mỗi 6 giây, và cuồng nộ (nhanh hơn) khi còn dưới 50% máu.

const Defs := preload("res://scripts/data/sprite_defs.gd")
const MonsterData := preload("res://scripts/monsters/monster_data.gd")

var monster_id := "slime"
var _slam_cd := 0.0
var _enraged := false
const SLAM_RADIUS := 90.0


func _configure() -> void:
	var d: Dictionary = MonsterData.DEFS.get(monster_id, MonsterData.DEFS["slime"]).duplicate(true)
	d["id"] = monster_id
	d["name"] = "%s Lv%d" % [d["name"], int(d["lv"])]
	d["frames"] = Factory.slime_frames()
	d["frame"] = Defs.SLIME_FRAME
	d["feet_y"] = Defs.SLIME_FEET_Y
	cfg = d


func _extra_tick(delta: float) -> void:
	if not bool(cfg.get("boss", false)):
		return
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
		_slam(p)


func _slam(p: Node2D) -> void:
	var res: Dictionary = Combat.damage(float(cfg["atk"]) * 1.8, GameState.player_defense(), 0.0, 1.0)
	if p.has_method("receive_damage"):
		p.receive_damage(int(res["dmg"]))
	Combat.popup(get_parent(), global_position + Vector2(0, -60), "Hống Thiên!", Color(0.8, 0.9, 1.0))
	var poly := Polygon2D.new()
	var pts := PackedVector2Array()
	for i in 28:
		pts.append(Vector2.from_angle(TAU * float(i) / 28.0) * SLAM_RADIUS)
	poly.polygon = pts
	poly.color = Color(0.7, 0.85, 1.0, 0.35)
	poly.position = global_position + Vector2(0, -8)
	poly.z_index = 25
	get_parent().add_child(poly)
	var t := poly.create_tween()
	t.tween_property(poly, "modulate:a", 0.0, 0.5)
	t.tween_callback(poly.queue_free)
