extends Node
## Điểm vào của game: chuyển ngay sang menu chính.

const MAIN_MENU := "res://scenes/menu/MainMenu.tscn"

func _ready() -> void:
	SceneManager.change_scene.call_deferred(MAIN_MENU, 0.2)
