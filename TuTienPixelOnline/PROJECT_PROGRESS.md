# PROJECT_PROGRESS

## Nền tảng (Phần II) — đã viết mã, CHƯA chạy thử trong Godot

### Đã có
- project.godot (Godot 4.3, GL Compatibility, viewport 640x360, filter nearest cho pixel art)
- Autoload: EventBus, SaveManager, GameState, SceneManager
- SaveManager: lưu/tải JSON tại user://saves/slot_N.json, ghi file tạm rồi đổi tên, có version
- SceneManager: chuyển scene có mờ dần
- Main.tscn → tự chuyển sang MainMenu
- MainMenu: nền pixel art (trăng, núi, đảo nổi), 6 đám mây trôi, tiêu đề, hiệu ứng rê chuột/nhấn
- Nút "Thoát game" hoạt động thật
- tests/test_save_manager.gd

### Chưa có / cố ý khoá
- Nút Bắt đầu, Tiếp tục, Cài đặt đang bị khoá (disabled) vì chức năng đứng sau chưa tồn tại
- Toàn bộ Giai đoạn 1, 2, 3

### Kiểm thử
- KHÔNG có kết quả kiểm thử. Môi trường làm việc không có Godot nên chưa mở được project, chưa chạy được test.
- Đã kiểm tra: ảnh nền và mây được tạo ra đúng kích thước, nền mây trong suốt.
- Rủi ro đã biết: test_save_manager.gd tự tạo EventBus/SaveManager; nếu Godot đã nạp autoload sẵn ở chế độ -s thì có thể trùng tên.

### Lỗi còn tồn tại
- Chưa biết (chưa chạy). Cần mở bằng Godot 4.3+ và báo lại lỗi ở tab Output.
