# Bàn giao Giai đoạn 2 – Tu Tiên Pixel Online

- Đã giữ nguyên cấu trúc dự án và các file `.tscn` / cấu hình từ Giai đoạn 1.
- Đã cập nhật hệ thống tạo nhân vật & tùy chỉnh ngoại hình đa lớp (`scripts/data/appearance_catalog.gd`, `scripts/entities/sprite_factory.gd`, `scripts/ui/character_creation.gd`), không cố định nam/trang phục trắng và không chọn linh căn khi tạo nhân vật.
- Đã cập nhật `GameState` (`scripts/autoload/game_state.gd`) lưu/tải ngoại hình & tiến độ qua `user://save_character.json` và giữ trạng thái linh căn `"Chưa xác định"` khi chưa đo.
- Đã nâng cấp hoạt ảnh 4 hướng (`scripts/player/player.gd`, `scripts/npc/elder_npc.gd`, `scripts/monsters/slime.gd`) và bản đồ Thanh Vân Thôn (`scripts/world/tileset_builder.gd`, `scripts/world/map_start.gd`) dùng `TileMapLayer` và `y_sort_enabled`.
- Lưu ý: môi trường hiện tại không có `Pillow` và `godot4`, nên các file `.png` mới chưa được render tự động trong gói ZIP này và game chưa được chạy thử trực tiếp trên Godot runtime.
