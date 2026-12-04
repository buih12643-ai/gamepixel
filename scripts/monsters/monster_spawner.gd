extends Node2D
## Quản lý hồi sinh quái theo MonsterData.SPAWNS: giết xong sẽ hồi sinh tại đúng điểm sau một khoảng thời gian.

const MonsterData := preload("res://scripts/monsters/monster_data.gd")
const GenericScript := preload("res://scripts/monsters/generic_monster.gd")
const TILE := 32


func _ready() -> void:
	call_deferred("_spawn_all")


func _spawn_all() -> void:
	for e in MonsterData.SPAWNS:
		_spawn(e)


func _spawn(e: Dictionary) -> void:
	var m := CharacterBody2D.new()
	m.set_script(GenericScript)
	m.set("monster_id", e["id"])
	m.position = _cell_pos(e["cell"])
	get_parent().add_child(m)
	m.died.connect(_on_died.bind(e))


func _on_died(e: Dictionary) -> void:
	var d: Dictionary = MonsterData.DEFS[e["id"]]
	get_tree().create_timer(float(d.get("respawn", 30.0))).timeout.connect(_spawn.bind(e))


func _cell_pos(c: Vector2i) -> Vector2:
	return Vector2(c.x * TILE + TILE / 2.0, c.y * TILE + 29)
