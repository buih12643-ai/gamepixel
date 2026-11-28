# PROJECT_STRUCTURE
Theo đúng cấu trúc đề xuất trong yêu cầu; chưa điều chỉnh gì.
- autoload/: event_bus.gd, save_manager.gd, game_state.gd, scene_manager.gd
- scenes/main/Main.tscn (main scene), scenes/menu/MainMenu.tscn
- scripts/core/main.gd, scripts/ui/main_menu.gd
- assets/backgrounds/: menu_bg.png, cloud_a/b/c.png (tạo bằng Python/PIL, pixel art)
- tests/test_save_manager.gd
- Các thư mục còn lại có .gitkeep, chờ giai đoạn sau.

Quyết định: giao diện menu dựng bằng code (không dùng .tscn dài) để tránh lỗi định dạng khi chưa có Godot để kiểm tra.
