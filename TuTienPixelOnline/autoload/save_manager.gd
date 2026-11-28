extends Node
## Lưu / tải dữ liệu JSON tại user://saves. Ghi an toàn: ghi file tạm rồi đổi tên.

const SAVE_DIR := "user://saves"
const SAVE_VERSION := 1
const MAX_SLOTS := 3

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)

func slot_path(slot: int) -> String:
	return "%s/slot_%d.json" % [SAVE_DIR, slot]

func has_save(slot: int = 1) -> bool:
	return FileAccess.file_exists(slot_path(slot))

func has_any_save() -> bool:
	for s in range(1, MAX_SLOTS + 1):
		if has_save(s):
			return true
	return false

## Trả về true nếu ghi thành công.
func save_data(data: Dictionary, slot: int = 1) -> bool:
	if slot < 1 or slot > MAX_SLOTS:
		EventBus.save_failed.emit(slot, "slot không hợp lệ")
		return false
	var payload := {"version": SAVE_VERSION, "saved_at": Time.get_unix_time_from_system(), "data": data}
	var final_path := slot_path(slot)
	var tmp_path := final_path + ".tmp"
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		EventBus.save_failed.emit(slot, "không mở được file: %s" % error_string(FileAccess.get_open_error()))
		return false
	f.store_string(JSON.stringify(payload, "\t"))
	f.close()
	if FileAccess.file_exists(final_path):
		DirAccess.remove_absolute(final_path)
	var err := DirAccess.rename_absolute(tmp_path, final_path)
	if err != OK:
		EventBus.save_failed.emit(slot, "không đổi tên được file: %s" % error_string(err))
		return false
	EventBus.game_saved.emit(slot)
	return true

## Trả về Dictionary dữ liệu, hoặc {} nếu không có / lỗi.
func load_data(slot: int = 1) -> Dictionary:
	if not has_save(slot):
		return {}
	var f := FileAccess.open(slot_path(slot), FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		EventBus.save_failed.emit(slot, "file lưu bị hỏng")
		return {}
	var payload: Dictionary = parsed
	if int(payload.get("version", 0)) > SAVE_VERSION:
		EventBus.save_failed.emit(slot, "file lưu từ phiên bản mới hơn")
		return {}
	var data: Variant = payload.get("data", {})
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	EventBus.game_loaded.emit(slot)
	return data

func delete_save(slot: int = 1) -> void:
	if has_save(slot):
		DirAccess.remove_absolute(slot_path(slot))
