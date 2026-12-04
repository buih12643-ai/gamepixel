# Định hướng kiến trúc – Tu Tiên Pixel Online (Giai đoạn 2)

**Hiện tại (Giai đoạn 2):** chạy offline cục bộ trên Godot 4 (`GL Compatibility`), hỗ trợ tạo nhân vật nhiều lớp ngoại hình, lưu/tải dữ liệu nhân vật (`user://save_character.json`), hoạt ảnh 4 hướng, NPC Trưởng Lão, Slime và bản đồ Thanh Vân Thôn nâng cấp với `TileMapLayer` và `y_sort_enabled`. Linh căn chưa được chọn khi tạo nhân vật (`"Chưa xác định"`).

**Multiplayer (Giai đoạn 6):**
- Máy chủ có thẩm quyền (authoritative server) dùng Godot High-Level Multiplayer (ENet/WebSocket).
- Client chỉ gửi input; server tính di chuyển, chiến đấu, EXP và trả trạng thái.
- PostgreSQL lưu tài khoản, nhân vật, túi đồ, tiến độ tu luyện (server truy cập DB, client không bao giờ truy cập trực tiếp).
- `GameState` sẽ chuyển thành bộ đệm dữ liệu do server đồng bộ xuống.

**Lộ trình:** GĐ2 sprite/hoạt ảnh & tùy chỉnh ngoại hình -> GĐ3 chiến đấu -> GĐ4 kỹ năng/trang bị -> GĐ5 nhiệm vụ/túi đồ -> GĐ6 online -> GĐ7 hoàn thiện.

## Kiến trúc hiển thị nhân vật & hiệu ứng (bản nâng cấp UI/hình ảnh)
- `scripts/entities/character_rig.gd`: dựng 9 lớp `AnimatedSprite2D` (SpriteFrames lấy từ `SpriteFactory.char_frames`, có cache) và điều khiển đồng bộ một bộ máy trạng thái `stand / walk / sit / med / rise`. Dùng chung cho người chơi và khung xem trước tạo nhân vật.
- `assets/shaders/tint_layer.gdshader`: tô màu da/tóc/mắt/trang phục nhưng giữ pixel viền và trang sức.
- `scripts/effects/qi_absorb_effect.gd` + `data/qi_styles.gd`: hấp thụ linh khí theo đường cong Bézier, 12 hình thái, pháp trận, vòng quỹ đạo, đột phá. Hai `Node2D` vẽ (`back_painter` trước nhân vật trong cây node, `front_painter` sau nhân vật) để luồng khí chui ra phía sau/trước người mà vẫn y-sort đúng với cây cối.
- `scripts/ui/ui_theme.gd`, `pixel_bar.gd`: theme pixel art dùng chung cho menu, tạo nhân vật, HUD.
- `scripts/data/settings_store.gd`: cài đặt người chơi (`user://settings.cfg`).
- Dữ liệu lưu giữ nguyên `version = 1`; trường mới `appearance.aura_id` là tùy chọn (thiếu thì mặc định 0) nên save cũ vẫn tải được.
