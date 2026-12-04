extends Node
## Bus tín hiệu toàn cục. Các hệ thống giao tiếp qua đây để không phụ thuộc trực tiếp nhau.

signal scene_change_started(path: String)
signal scene_change_finished(path: String)
signal game_saved(slot: int)
signal game_loaded(slot: int)
signal save_failed(slot: int, reason: String)
