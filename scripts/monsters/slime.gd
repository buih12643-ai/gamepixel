extends "res://scripts/monsters/monster_base.gd"
## Yêu Thú Sơ Cấp (Slime): quái nhẹ, máu thấp, đuổi và đánh người chơi khi đến gần.

const Defs := preload("res://scripts/data/sprite_defs.gd")


func _configure() -> void:
	cfg = {
		"id": "slime", "name": "Yêu Thú Sơ Cấp",
		"hp": 30, "atk": 5, "def": 1,
		"speed": 40.0, "detect": 150.0, "leash": 260.0, "roam": 120.0,
		"attack_range": 26.0, "attack_cd": 1.2,
		"exp": 8, "loot": [{"item": "linh_thach", "chance": 0.3}],
		"frames": Factory.slime_frames(), "frame": Defs.SLIME_FRAME, "feet_y": Defs.SLIME_FEET_Y,
	}
