extends Node
## Trạng thái ván chơi hiện tại. Ở nền tảng chỉ giữ khung; các giai đoạn sau mở rộng
## bằng cách thêm module riêng (character, cultivation, inventory...) và đăng ký vào to_dict/from_dict.

var current_slot: int = 1
var has_active_game: bool = false
var player_data: Dictionary = {}

func new_game(slot: int = 1) -> void:
	current_slot = slot
	player_data = {}
	has_active_game = true

func to_dict() -> Dictionary:
	return {"player": player_data}

func from_dict(d: Dictionary) -> void:
	var p: Variant = d.get("player", {})
	player_data = p if typeof(p) == TYPE_DICTIONARY else {}
	has_active_game = true

func save_game() -> bool:
	return SaveManager.save_data(to_dict(), current_slot)

func load_game(slot: int = 1) -> bool:
	var d := SaveManager.load_data(slot)
	if d.is_empty():
		return false
	current_slot = slot
	from_dict(d)
	return true
