# BÁO CÁO TIẾN ĐỘ — NÂNG CẤP UI & HÌNH ẢNH (TuTienPixel_UI_Upgrade)

Làm trực tiếp trên mã nguồn `TuTienPixel_GiaiDoan1.zip` (Godot 4 + GDScript). Không tạo dự án mới, không xóa gameplay. Giữ nguyên: 12 linh căn (`data/spirit_roots_12.gd`), dữ liệu nhân vật, lưu/tải (`version = 1`), điều khiển 4 hướng, tu luyện/đột phá (`GameState`), bản đồ, Trưởng Lão, Slime.

## A. Đã làm
**Menu chính** (`scripts/ui/main_menu.gd`): nền tiên giới 7 lớp (trời hoàng hôn, trăng lớn có quầng sáng, núi, đảo nổi + cung điện + cầu xích, mây trôi 3 tầng, vách đá + thông + cổng bài phường), sao nhấp nháy, linh khí lơ lửng, logo pixel art (TU TIÊN / PIXEL ONLINE, hai kiếm bắt chéo), 4 nút Bắt đầu / Tiếp tục / Cài đặt / Thoát (hover phóng + sáng, nhấn co lại, hỗ trợ phím), chuyển cảnh mờ dần. **Cài đặt thật** (`scripts/data/settings_store.gd`, lưu `user://settings.cfg`): toàn màn hình, VSync, mật độ hiệu ứng linh khí (Thấp/Vừa/Cao), rung màn hình.

**Tạo nhân vật** (`scripts/ui/character_creation.gd`): khu xem trước lớn (nhân vật phóng 5x trong `SubViewport`), xoay 4 hướng bằng nút hoặc kéo chuột, 3 trạng thái xem trước Đứng / Bước đi / **Thiền** (ngồi xếp bằng + hấp thụ linh khí), Nam/Nữ, 7 nhóm tùy chỉnh (khuôn mặt, mắt + màu mắt, tóc + màu tóc, da, trang phục + màu, phụ kiện, **hào quang**), ảnh thu nhỏ lấy từ sprite sheet thật cho từng lựa chọn, nút Ngẫu nhiên, Quay lại, Xác nhận. Trường mới `appearance.aura_id` (tùy chọn; thiếu thì = 0 nên save cũ vẫn tải được).

**Sprite nhân vật vẽ lại toàn bộ** (48x72, `tools/char_*.py`): vẽ từ bộ xương 3D rồi chiếu 4 hướng nên bộ phận luôn ghép khớp. Nam và nữ có khuôn mặt, vóc dáng, trang phục và tóc RIÊNG (face/eyes/hands/body theo giới; không dùng chung sprite). 9 lớp: phụ kiện sau, tóc sau, thân, mặt, mắt, áo, bàn tay, tóc trước, phụ kiện trước. 5 mặt, 6 kiểu mắt, 8 tóc/giới, 3 trang phục/giới, 4 phụ kiện. Shader `assets/shaders/tint_layer.gdshader` chỉ tô màu pixel xám (da/tóc/vải) và giữ nguyên viền, vàng kim, ngọc.

**Ngồi thiền xếp bằng thật**: sprite riêng cho nam và nữ, đủ 4 hướng. Hai chân bắt chéo phía trước, lưng thẳng, hai tay chắp trước bụng, vòng thở 4 khung, tóc/áo đung đưa nhẹ, giữ nguyên ngoại hình/giới tính/trang phục. Nhấn `Q`: hoạt ảnh 4 khung ngồi xuống rồi vào vòng thở. `Q` lần nữa **hoặc** nhấn phím di chuyển: phát ngược chuỗi ngồi để đứng dậy rồi mới di chuyển được (có xử lý ngắt giữa chừng). Tiến độ tu vi giữ nguyên trong `GameState`.

**Hiệu ứng hấp thụ linh khí** (`scripts/effects/qi_absorb_effect.gd`, `data/qi_styles.gd`): viết lại hoàn toàn. Linh khí sinh ra từ môi trường quanh người (vòng elip / từ trên xuống / sát đất / bốc lên tùy linh căn), bay theo đường cong Bézier, hội tụ về đan điền, nhỏ dần + mờ dần rồi hòa tan kèm chớp sáng nhỏ; nhiều cỡ và tốc độ. Có pháp trận xoay dưới chân, vòng linh khí quỹ đạo 3D (nửa trước/nửa sau), quầng sáng đan điền. Hạt ở phía trước tự mờ khi gần thân để không che nhân vật. Khi dừng thiền, luồng khí mờ dần, vòng tắt.

**12 linh căn khác nhau về HÌNH THỨC** (không chỉ đổi màu): mỗi linh căn có sprite hạt riêng + kiểu quỹ đạo + vệt đuôi + vùng xuất hiện + tốc độ: Kim (mảnh kim loại xoay, vệt thẳng), Mộc (lá bay lượn, bào tử), Thủy (giọt nước, dải sóng uốn), Hỏa (ngọn lửa bập bùng, tàn lửa bốc lên), Thổ (mảnh đá, bụi sát đất), Lôi (tia sét, vệt giật zigzag), Băng (bông tuyết rơi từ trên), Phong (xoáy gió xoắn ốc), Quang (sao bốn cánh, vệt sáng dài), Ám (làn khói u huyền), Âm (trăng khuyết, dải khí uốn lượn), Dương (tia mặt trời xoáy nóng). Người chưa kiểm tra linh căn dùng hình thái trung tính (không phải linh căn thứ 13).

**Đột phá**: hội tụ nhanh (1.25s, hạt dày + quầng sáng lớn dần) → bùng sáng + chớp → 2-3 sóng xung kích lan trên mặt đất + hạt tỏa ra + rung camera nhẹ (tắt được trong Cài đặt) → biểu ngữ "ĐỘT PHÁ THÀNH CÔNG" kèm cảnh giới mới, đồng bộ thời điểm bùng sáng. Hộp thoại "Đột phá thành công" cũ vẫn hoạt động.

**HUD** (`scripts/ui/hud.gd`, `ui_theme.gd`, `pixel_bar.gd`): khung pixel art, thanh HP/MP/Tu vi có gradient và nhấp sáng khi nhận tu vi, nhãn "Đang thiền định" khi ngồi thiền, nút + hộp xác nhận đột phá, hộp thoại NPC, gợi ý phím.

**NPC Trưởng Lão** vẽ lại cùng bộ xương/tỷ lệ 48x72 (râu bạc, gậy, hồ lô).

**Hào quang trang trí** (cosmetic, chọn khi tạo nhân vật, nằm sau lưng, không che nhân vật): Nguyệt Luân, Liên Hoa Tòa, Tinh Quang, Vân Khí, Kim Luân, Thái Cực Đồ.

## B. File đã sửa (so với ZIP gốc)
`scripts/player/player.gd` (viết lại hệ thiền/rig), `scripts/ui/main_menu.gd`, `scripts/ui/character_creation.gd`, `scripts/ui/hud.gd` (viết lại), `scripts/entities/sprite_factory.gd` (bỏ hàm lớp nhân vật cũ, thêm `char_frames`), `scripts/data/sprite_defs.gd`, `scripts/data/appearance_catalog.gd` (thêm hào quang), `scripts/npc/elder_npc.gd` (nhãn/vị trí), `tools/generate_assets.py` (chuyển phần nhân vật/NPC sang mô-đun mới), `README.md`, `docs/SPRITE_SHEETS.md`, `docs/ARCHITECTURE.md`, `PROJECT_PROGRESS.md`.
Không đổi: `scenes/*.tscn`, `scripts/autoload/game_state.gd`, `scripts/world/*`, `scripts/monsters/slime.gd`, `data/spirit_roots_12.gd`, `project.godot`, tileset/cây/đồ trang trí.

## C. File mới
- Script: `scripts/entities/character_rig.gd`, `scripts/effects/qi_absorb_effect.gd`, `scripts/effects/ambient_motes.gd`, `scripts/ui/ui_theme.gd`, `scripts/ui/pixel_bar.gd`, `scripts/data/settings_store.gd`, `data/qi_styles.gd`, `assets/shaders/tint_layer.gdshader`.
- Công cụ: `tools/pixel_kit.py`, `char_pose.py`, `char_body.py`, `char_head.py`, `char_sheets.py`, `char_npc.py`, `gen_fx.py`, `gen_ui.py`, `gen_menu_bg.py`, `check_gdscript.py`.
- Đã xóa (thay thế): sheet nhân vật cũ `face_N`, `eyes_N`, `acc_N` (nay là `face_<giới>_N`, `eyes_<giới>_N`, `accb_/accf_N`) và các hàm vẽ nhân vật cũ trong `generate_assets.py`.

## D. Tài nguyên mới
- `assets/characters/`: 72 sheet (14x4 frame 48x72). `assets/npc/elder.png` (4 khung 48x72).
- `assets/effects/qi/`: 13 bộ hạt + `formation`, `flare`, `shock_ring`, `glow`; `assets/effects/aura_1..6.png`.
- `assets/ui/`: panel/nút/ô chọn/thanh 9-slice, biểu tượng, `logo.png`, `banner.png`, `divider.png`.
- `assets/menu/`: 7 lớp nền (`sky, far, clouds_b, islands, clouds_c, mid, clouds_a, fore`).
- `assets/fonts/`: Crimson Text Regular/SemiBold/Bold (OFL, kèm `OFL_CrimsonText.txt`; hỗ trợ đủ dấu tiếng Việt).
Toàn bộ sinh lại bằng `python3 tools/generate_assets.py` (cần Pillow).

## E. Đã kiểm tra
- Sinh lại toàn bộ tài nguyên bằng Pillow thành công; **không có pixel màu mơ hồ** giữa ngưỡng "tô được" và "cố định" (`validate_palette`).
- Đã xem trực tiếp ảnh ghép (mô phỏng đúng thuật toán shader): nam/nữ, 8 kiểu tóc/giới, 3 trang phục/giới, 4 hướng, chuỗi đứng → đi → hạ gối → xếp chân → thở, nền menu + logo, 13 bộ hạt linh khí. Đã sửa các lỗi thấy được (da nhạt bị cháy sáng, mắt "Linh Động" thành thanh đen, tóc bị cắt đỉnh khung, bàn tay bị áo che, nền menu bị lốm đốm).
- `tools/check_gdscript.py` (kiểm tra tĩnh): 20 file `.gd` không có lỗi thụt lề bằng dấu cách, ngoặc cân bằng, mọi đường dẫn `res://` tồn tại, mọi tham chiếu `Alias.hàm/hằng` và `GameState.*` giữa các script đều tồn tại.
- Đọc rà soát luồng trạng thái ngồi/đứng/ngắt giữa chừng (`character_rig.gd`).

## F. CHƯA kiểm tra (quan trọng)
- **Môi trường này KHÔNG có Godot 4 nên chưa chạy game lần nào.** Không được xem đây là đã kiểm thử runtime. Chưa xác nhận: cú pháp GDScript/biên dịch shader trong engine, bố cục giao diện ở 1280x720, hiển thị `SubViewport` xem trước, hiệu ứng linh khí/đột phá trong game, FPS, rung camera, lưu/tải với `aura_id`, cài đặt toàn màn hình/VSync, nhập font/PNG lần đầu.
- Hãy mở bằng Godot 4.2+ (F5) và kiểm tra theo thứ tự: Menu → Tạo nhân vật (đủ 7 nhóm, 3 trạng thái xem trước) → vào làng → `Q` (ngồi, hấp thụ) → `Q`/phím di chuyển (đứng dậy) → `E` kiểm tra linh căn (hình thái linh khí đổi) → tích tu vi → đột phá.
- Nếu Godot báo lỗi khi mở, các điểm nên xem trước: `static var` trong `sprite_factory.gd`/`ui_theme.gd`/`qi_absorb_effect.gd`/`settings_store.gd`; `Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST` và `StyleBoxTexture.set_texture_margin_all` trong `character_creation.gd`/`ui_theme.gd`; cú pháp shader `tint_layer.gdshader`.
- Chưa tinh chỉnh cân bằng cảm giác (tốc độ/độ dày hạt, màu) vì chưa xem được trong engine; các thông số nằm ở `data/qi_styles.gd` để chỉnh nhanh.
- Chưa có âm thanh cho nút/hiệu ứng.

## G. Hướng dẫn mở & phím điều khiển
1. Giải nén `TuTienPixel_UI_Upgrade.zip`, mở **Godot 4.2+** → Import `TuTienPixelOnline/project.godot` → nhấn **F5**. Lần mở đầu Godot sẽ tự nhập (import) tài nguyên, có thể mất vài chục giây.
2. **WASD / mũi tên**: di chuyển · **E**: tương tác / kiểm tra linh căn · **Q**: ngồi thiền / đứng dậy (nhấn phím di chuyển cũng đứng dậy) · **Esc**: lưu và về menu.

## H. Lưu ý cho giai đoạn sau
- Giữ nguyên `version`, `character_id` và trường `extension` của 12 linh căn. Thêm linh căn mới: thêm mục vào `data/spirit_roots_12.gd` và `data/qi_styles.gd` + vẽ sprite hạt trong `tools/gen_fx.py`.
- Thêm kiểu tóc/trang phục: thêm công thức vào `HAIR` (`tools/char_head.py`) hoặc `draw_outfit` (`tools/char_body.py`), cập nhật tên trong `appearance_catalog.gd`, chạy lại generator.

---

# LỊCH SỬ — BÁO CÁO TIỂU GIAI ĐOẠN 1 (giữ nguyên để đối chiếu)

> Lưu ý: các thông số sprite `32x48`, `6x4` và mô tả hạt linh khí trong báo cáo cũ bên dưới đã được THAY THẾ bởi bản nâng cấp ở trên.

## 1. Chức năng đã lập trình hoàn chỉnh
- **Menu chính (`scripts/ui/main_menu.gd`):** Bắt đầu hành trình (tạo nhân vật), Tiếp tục hành trình (kiểm tra tồn tại `user://save_character.json`, vô hiệu hóa nút khi chưa có dữ liệu lưu), Thoát game.
- **Tạo nhân vật & tùy chỉnh ngoại hình (`scripts/ui/character_creation.gd`, `scripts/data/appearance_catalog.gd`, `tools/generate_assets.py`):**
  - 2 giới tính (Nam / Nữ) với bộ sprite tách biệt rõ vóc dáng (nam vai rộng/hàm vuông/đai lưng bản rộng ngang hông vs nữ vai thon/cằm V/chiết eo cao/tà váy xòe chữ A) — nhận rõ giới tính ngay cả khi cùng mặc đạo bào cổ trang.
  - 5 kiểu khuôn mặt, 6 kiểu mắt, 8 màu mắt, 8 kiểu tóc nam & 8 kiểu tóc nữ, 10 màu tóc, 6 tông màu da, 3 trang phục nam & 3 trang phục nữ, 8 màu trang phục, 4 phụ kiện.
  - Xem trước trực tiếp 4 hướng (Xuống, Trái, Phải, Lên) và 2 trạng thái (Đứng / Đi).
  - Không cho chọn linh căn tại màn hình tạo nhân vật.
- **Bản đồ Thôn Thanh Vân (`scripts/world/map_start.gd`, `scripts/world/tileset_builder.gd`):** Sử dụng `TileMapLayer` và `y_sort_enabled`, có va chạm biên bản đồ/hồ nước/đá/cây/vật thể, quảng trường, bia đo linh căn, lư hương, NPC Trưởng Lão và khu vực quái Slime.
- **Điều khiển & Camera (`scripts/player/player.gd`):** Di chuyển 4 hướng bằng WASD và phím mũi tên, hoạt ảnh 4 hướng đồng bộ nhiều lớp, va chạm chuẩn xác, camera bám mượt có giới hạn ranh giới bản đồ.
- **NPC Trưởng Lão & Quái vật Slime (`scripts/npc/elder_npc.gd`, `scripts/monsters/slime.gd`):** Hiển thị gợi ý `[E] Tương tác` khi lại gần Trưởng Lão, hội thoại giới thiệu tu tiên và kiểm tra linh căn qua Linh Thạch; Slime có hoạt ảnh đứng/di chuyển và tuần tra quanh điểm xuất hiện.
- **Hệ thống 12 loại linh căn (`data/spirit_roots_12.gd`):** Đúng 5 Ngũ hành (`Kim`, `Mộc`, `Thủy`, `Hỏa`, `Thổ`) và 7 Thất biến dị (`Lôi`, `Băng`, `Phong`, `Quang`, `Ám`, `Âm`, `Dương`), lưu và hiển thị màu đặc trưng trên HUD, kèm cấu trúc mở rộng (`absorb_rate`, `technique_affinity`, `element_power`, `awakenable`, `special_effect`).
- **Ngồi thiền (`Q`), hấp thụ linh khí & đột phá (`scripts/player/player.gd`, `scripts/autoload/game_state.gd`, `scripts/ui/hud.gd`):** Nhấn `Q` bật/tắt ngồi thiền, khóa di chuyển khi đang thiền, hạt linh khí xuất hiện xung quanh và hội tụ vào nhân vật mang màu theo linh căn, tích lũy tu vi và mở hộp thoại xác nhận đột phá chủ động khi đủ điều kiện.
- **Lưu và tải dữ liệu nhân vật (`scripts/autoload/game_state.gd`):** Lưu JSON tại `user://save_character.json` có `version`, `character_id`, ngoại hình, linh căn, cảnh giới, tầng, tu vi, HP/MP, vị trí trên bản đồ; tự lưu khi thay đổi quan trọng và khi thoát game.

## 2. Chức năng đã kiểm tra (tĩnh & dữ liệu hình ảnh)
- Đã chạy `python3 tools/generate_assets.py` bằng Pillow để tái tạo toàn bộ sprite sheet nhân vật (`192x192`, `6x4`, frame `32x48`), xác nhận sự khác biệt rõ rệt giữa sprite Nam và Nữ (`body_male.png` vs `body_female.png`: 2.720 pixel khác biệt; `outfit_male_0.png` vs `outfit_female_0.png`: 5.594 pixel khác biệt).
- Đã rà soát toàn bộ đường dẫn `res://...`, cấu hình `project.godot`, các scene `.tscn` và xóa 3 tệp script cũ trùng lặp trong `scripts/entities/`.

## 3. Chức năng chưa kiểm tra
- **Chưa chạy kiểm thử runtime trực tiếp bằng Godot 4** do môi trường thực thi hiện tại không cài đặt binary `godot4`. Người dùng cần mở dự án bằng Godot 4.2+ (nhấn `F5`) để nghiệm thu trực tiếp toàn bộ 32 mục trước khi chuyển sang Tiểu giai đoạn 2.

## 4. Hướng dẫn mở & phím điều khiển
1. Giải nén `TuTienPixel_GiaiDoan1.zip`.
2. Mở **Godot 4.2+** (bản Standard), chọn **Import** -> trỏ tới `TuTienPixelOnline/project.godot` -> **Import & Edit** -> nhấn **F5**.
3. Phím điều khiển: **WASD / Phím mũi tên** (di chuyển), **E** (tương tác NPC / kiểm tra linh căn), **Q** (bật/tắt ngồi thiền), **Esc** (lưu và quay về Menu chính).

## 5. Lưu ý khi chuyển sang Tiểu giai đoạn 2
- Giữ nguyên `version`, `character_id` trong `user://save_character.json` và trường `extension` của 12 linh căn trong `data/spirit_roots_12.gd` để mở rộng chiến đấu, 50 thiên phú, túi đồ 30 ô, trang bị, công pháp và nhiệm vụ mà không cần viết lại nền tảng.

## Sửa lỗi: màn Tạo nhân vật không thấy nút bắt đầu
- Nguyên nhân (tính từ kích thước trong code): chiều cao nội dung ~811px > 720px nên thanh dưới chứa nút xác nhận bị đẩy ra ngoài màn hình; chiều ngang ~1286px > 1280px.
- Đã sửa trong `scripts/ui/character_creation.gd`: thu gọn vùng xem trước (`VP_SIZE` 400x440, `FEET` y=382), tiêu đề 34pt, bỏ đường kẻ trên cùng, giảm lề/khoảng cách; ước tính tổng cao ~700px, rộng ~1264px.
- Nút mới "BẮT ĐẦU TU TIÊN" (viền vàng, nền tím đậm, chữ vàng, phát sáng khi rê chuột/focus; Enter trong ô đạo hiệu cũng xác nhận). Khi nhấn: kiểm tra đạo hiệu (không rỗng) + giới tính, chuẩn hóa ngoại hình, `GameState.create_character()`, xác nhận file lưu tồn tại, rồi chuyển sang `res://scenes/world/map_start.tscn`.
- Sửa lỗi cú pháp `draw_texture_rect()` ở `scripts/effects/qi_absorb_effect.gd` (thêm tham số `tile=false`).
- **Chưa chạy trong Godot** (môi trường này không có Godot): chiều cao/rộng ở trên là tính toán, cần kiểm tra thực tế ở 1280x720.

## Giai đoạn 1 (yêu cầu hoàn thiện: hội thoại + sự kiện tiên trưởng) — CHƯA CHẠY TRONG GODOT
- `scripts/ui/dialogue_box.gd`: hộp hội thoại chung, chữ hiện từng ký tự (E/Enter bỏ qua), lựa chọn, Tiếp tục / Kết thúc, khóa điều khiển khi đang thoại.
- `scripts/story/story_dialogues.gd`: kịch bản mở đầu với Trưởng Lão (hai chiều) và cảnh tiên trưởng (3 bên).
- `scripts/story/story_director.gd`: sự kiện một lần: camera hướng cổng làng, tiên trưởng hiện dần và bay vào, dân làng chú ý và tụ tập, Trưởng Lão tiến đến, hội thoại. Trạng thái `GameState.story_stage` (0/1/2) lưu vào save; tải lại đúng stage sẽ không lặp sự kiện.
- `scripts/npc/fairy_npc.gd`: Tiên Trưởng (dùng sprite trưởng lão, tint xanh + hào quang).
- Sửa: `game_state.gd` (story_stage, input_locked, lưu/tải), `elder_npc.gd` (hội thoại mở đầu khi stage 0), `player.gd` (khóa điều khiển khi input_locked), `map_start.gd` (thêm director).
- Lưu ý: Dân làng dùng lại sprite trưởng lão đã đổi màu vì project chưa có sprite dân làng riêng. Tên NPC vẫn là "Trưởng Lão" như cũ.
- Sau cảnh tiên trưởng, E với Trưởng Lão quay về luồng kiểm tra linh căn bằng Linh Thạch cũ; Giai đoạn 2 sẽ thay bằng đá đo linh căn và xếp hàng.

## Giai đoạn 2 (xếp hàng NPC + thức tỉnh linh căn) — CHƯA CHẠY TRONG GODOT
- `scripts/story/spirit_stone.gd`: đá đo linh căn tại vị trí bia đá (24,15), nhấn E khi đến lượt, phát sáng theo màu linh căn.
- `scripts/story/spirit_test.gd`: 5 đệ tử 15–18 tuổi (nam/nữ xen kẽ) xếp hàng, lần lượt tiến ra đá, đặt tay, đá phát sáng, hiện linh căn và lời nhận xét; rời về khu chờ. Sau đó tiên trưởng gọi tên người chơi; người chơi đi đến đá, nhấn E, thức tỉnh bằng `GameState.inspect_spirit_root()` (lưu vào `root_type`), đổi `story_stage` sang 3 và lưu save.
- Trưởng Lão: khi stage 2 báo hãy xếp hàng chờ; từ stage 3 quay về luồng cũ.
- Giữ 12 linh căn hiện có (`data/spirit_roots_12.gd`) thay vì 10 loại trong yêu cầu, vì ràng buộc dự án cũ yêu cầu đúng 12 và save cũ đang dùng dữ liệu này.
- Kết quả của đệ tử NPC chỉ hiển thị, không lưu.

## Giai đoạn 3 (nhiệm vụ tân thủ + lưu tiến trình) — CHƯA CHẠY TRONG GODOT
- `scripts/quest/quest_data.gd`: 5 nhiệm vụ: Gặp Trưởng Lão → Đón tiên trưởng → Khảo nghiệm linh căn → Diệt 3 yêu thú → Báo cáo tiên trưởng. Thưởng tu vi và vật phẩm (Linh Thạch, Hồi Khí Đan).
- `GameState`: `quest_index`, `quest_accepted`, `quest_progress`, `items`, lưu/tải trong save. Nhiệm vụ cốt truyện tự hoàn thành trước mỗi lần lưu. `quest_fairy_talk()` nhận lệnh và báo cáo. `report_kill(id)` là điểm nối cho hệ chiến đấu.
- `scripts/ui/quest_panel.gd`: khung nhiệm vụ góc phải; nhấn J mở danh sách đầy đủ có trạng thái Xong / đang làm / chưa làm.
- Map: thêm 2 Yêu Thú Sơ Cấp (tổng 3).
- **Giới hạn:** nhiệm vụ diệt yêu thú chưa thể hoàn thành đến khi Giai đoạn 4 gọi `GameState.report_kill("slime")` khi quái bị tiêu diệt. Chuỗi trước và sau nhiệm vụ này vẫn chạy được.
- Vật phẩm mới chỉ là số đếm trong save, chưa có túi đồ hiển thị.

## Giai đoạn 4 (chiến đấu và sát thương) — CHƯA CHẠY TRONG GODOT
- Tấn công: chuột trái hoặc phím K. Hồi chiêu 0.55 giây. Vệt kiếm hình cung, nhân vật lao tới nhẹ. Đánh trúng mục tiêu trong tầm 58px và trong vùng quạt phía trước.
- Chỉ số tách riêng trong `GameState`: Công (`player_attack`), Thủ (`player_defense`), Sinh lực (hp), tỷ lệ chí mạng 5%, sát thương chí mạng x1.5, tốc độ tấn công qua hồi chiêu.
- Công thức (`scripts/combat/combat.gd`): sát thương = max(1, Công - Thủ x 0.5) x ngẫu nhiên 0.9–1.1; chí mạng nhân thêm.
- `scripts/monsters/monster_base.gd`: lớp nền quái vật có máu, thanh máu trên đầu, số sát thương, AI tuần tra / đuổi / tấn công / quay về khi quá xa, hiệu ứng chết và thưởng (tu vi, vật phẩm). Gọi `GameState.report_kill` khi chết, nên nhiệm vụ diệt yêu thú hoạt động.
- `slime.gd` kế thừa lớp nền. Yêu thú cấp 1: 30 máu, đánh 5, thủ 1.
- Người chơi nhận sát thương từ quái, hiện số đỏ. Khi hết máu: về Thanh Vân Thôn với đầy máu.
- Giới hạn: quái chết không hồi sinh cho đến khi tải lại map. Quái khác sẽ làm ở Giai đoạn 5.

## Giai đoạn 5 (kỹ năng, phù, đại chiêu, thuộc tính) — CHƯA CHẠY TRONG GODOT
- Đánh thường: phím **Space** (hồi chiêu 0.55s). Kỹ năng 1–9. Chuột trái = dùng Phù Lôi tại con trỏ (slot 9).
- Đại chiêu: F Kim Chung, G Lôi Chướng, V Thanh Tâm Liên (hồi máu 35%), B Liệt Hỏa Thiên (nhắm con trỏ). Hồi chiêu dài, tốn nhiều linh khí, cần thần thức cao.
- Bảng kỹ năng `scripts/combat/skills.gd`: tên, cách đánh (single / self / cursor / heal), linh khí, hồi chiêu, thần thức, hệ số sát thương.
- Thanh kỹ năng `scripts/ui/combat_bar.gd`: 9 ô, 4 đại chiêu, Space, hiển thị hồi chiêu còn lại.
- Cấp độ: mỗi lần đột phá tầng: +15–25 sinh lực và linh khí (ngẫu nhiên), +5 điểm tự do, hồi đầy.
- Bảng thuộc tính (C): phân bổ điểm tự do vào Công (+2), Thủ (+1), Sinh lực (+10), Linh khí (+5), Thần thức (+1), Chí mạng (+1%). Lưu vào save.
- Thần thức: tối thiểu để thi triển từng kỹ năng; cộng thêm sức mạnh kỹ năng.
- Phù Lôi: phần thưởng nhiệm vụ diệt yêu thú (3 cái).
- Giả định cần xác nhận: "tăng từ 15 đến 25" hiểu là sinh lực/linh khí ngẫu nhiên mỗi cấp; chuột trái dùng phù.

## Cập nhật thuộc tính & thức tỉnh linh căn (theo yêu cầu bổ sung)
- Khởi đầu: sinh lực 200, linh lực 10. Công, Thủ, Thần Thức, Chí Mạng ngẫu nhiên 10–15. Ngộ Tĩnh 10 (tối đa 100).
- Mỗi lần đột phá tầng Luyện Khí: sinh lực +30, linh lực +30, các thuộc tính +15–25 ngẫu nhiên, nhận 5 điểm tự do.
- Điểm tự do: Công/Thủ/Thần Thức/Chí Mạng +1, Ngộ Tĩnh +0.1, Sinh lực +10, Linh lực +5. Ngộ Tĩnh không vượt 100 (tăng thêm qua thiên tài địa bảo, làm sau).
- Quan hệ giữa các thuộc tính: xem chú thích trong `game_state.gd`. Ngộ Tĩnh tăng tốc hấp thụ linh khí.
- Linh căn chỉ thức tỉnh MỘT lần (`inspect_spirit_root` không roll lại). Kết quả ghi rõ linh căn và phẩm cấp (Hạ / Trung / Thượng / Cực Phẩm). Nâng phẩm cấp sẽ làm sau bằng thiên tài địa bảo.
- Cập nhật: linh lực khởi đầu là 100 (thay cho 10).
- Nhãn Trưởng Lão theo ảnh tham chiếu: CHƯA sửa, vì chữ trong ảnh bị cắt. Cần nội dung chính xác của nhãn.
- Cập nhật: Ngộ Tĩnh không tăng khi đột phá; chỉ tăng bằng điểm tự do (+0.1) hoặc thiên tài địa bảo (sẽ làm sau).
- Sprite yêu quái v2 (placeholder, vẽ bằng code): mỗi loài có 4 bậc (`<loài>_thuong|tinh_anh|thu_linh|boss.png`). Bậc cao có đai vàng, sừng (thủ lĩnh, boss) và tông màu tối hơn (boss ngả tím). Sprite thật cần họa sĩ vẽ theo cùng cấu trúc sheet.

## Bổ sung 7 loài yêu quái (đề xuất, chờ duyệt hệ số) — CHƯA CHẠY TRONG GODOT
- Loài: Yêu Sói Khiếu Thiên (lang), Yêu Hồ (ho), Nhện Độc (chu), Ma Chu Hút Máu (ma_chu, mới), Thôn Thiên Mãng (xa), Trư Yêu Man Lực (truu), Hùng Yêu Hút Máu (hung).
- Kỹ năng: Nhện Độc dùng Độc Nha; Thôn Thiên Mãng dùng Quấn Trói; Ma Chu dùng Hút Máu (hồi 50% sát thương gây ra).
- Sprite placeholder 4 bậc cho 7 loài (vẽ bằng code, chưa phải sprite thật). Chỉ có một hướng (nghiêng phải, lật ngang khi quay trái). Chưa có sprite lên/xuống.
- Bảng chỉ số và các thay đổi cần duyệt: YEU_7_LOAI_CHI_SO.md.
