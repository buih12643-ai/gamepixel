extends SceneTree
## Chạy: godot --headless --path . -s tests/test_save_manager.gd
## (Autoload không có sẵn khi chạy -s, nên script này tự tạo SaveManager.)

func _init() -> void:
	var sm: Node = load("res://autoload/save_manager.gd").new()
	var bus: Node = load("res://autoload/event_bus.gd").new()
	bus.name = "EventBus"
	root.add_child(bus)
	root.add_child(sm)
	var fails := 0
	var slot := 3
	sm.delete_save(slot)
	if sm.has_save(slot): fails += 1; print("FAIL: slot phải trống")
	if not sm.save_data({"player": {"name": "Test", "hp": 100}}, slot): fails += 1; print("FAIL: save")
	var d: Dictionary = sm.load_data(slot)
	if d.get("player", {}).get("name", "") != "Test": fails += 1; print("FAIL: load đúng dữ liệu")
	sm.delete_save(slot)
	if sm.has_save(slot): fails += 1; print("FAIL: delete")
	print("KẾT QUẢ: %s" % ("ĐẠT" if fails == 0 else "%d LỖI" % fails))
	quit(1 if fails > 0 else 0)
