# Tài liệu quy cách Sprite Sheet – Bản nâng cấp UI/hình ảnh

Tất cả sprite sheet được sinh tự động bằng `python3 tools/generate_assets.py` (cần `Pillow`).
Nhân vật được vẽ từ **bộ xương 3D** (`tools/char_pose.py`) rồi chiếu ra 4 hướng, nên mọi bộ phận luôn ghép khớp ở mọi tư thế.

## 1. Nhân vật đa lớp (`assets/characters/`)
- **Kích thước sheet:** `672x288` px (`14 cột x 4 hàng`), mỗi frame `48x72` px, điểm chân tại `y = 68` (`Defs.CHAR_FEET_Y`).
- **Hàng (4 hướng):** `0` down · `1` left · `2` right (lật ngang của left) · `3` up.
- **Cột (hoạt ảnh):**
  - `0..1` `idle` (đứng, 2 frame)
  - `2..5` `walk` (đi bộ, 4 frame)
  - `6..9` `sit` (chuyển từ đứng sang ngồi xếp bằng; phát NGƯỢC để đứng dậy)
  - `10..13` `med` (ngồi thiền xếp bằng, vòng thở nhẹ 4 frame, tóc/áo đung đưa)
- **Lớp (vẽ từ dưới lên, mỗi lớp 1 sheet):**

| Lớp | Tệp | Tô màu |
|---|---|---|
| `accb` phụ kiện sau lưng | `accb_0..3.png` | không |
| `hairb` tóc sau thân | `hairb_<male/female>_0..7.png` | màu tóc |
| `body` thân thể | `body_<male/female>.png` | màu da |
| `face` khuôn mặt (nam/nữ riêng) | `face_<male/female>_0..4.png` | màu da |
| `eyes` mắt (nam/nữ riêng) | `eyes_<male/female>_0..5.png` | màu mắt |
| `outfit` trang phục | `outfit_<male/female>_0..2.png` | màu trang phục |
| `hands` bàn tay (nằm trên áo) | `hands_<male/female>.png` | màu da |
| `hair` tóc trước | `hair_<male/female>_0..7.png` | màu tóc |
| `accf` phụ kiện phía trước | `accf_0..3.png` | không |

- **Quy ước tô màu (shader `assets/shaders/tint_layer.gdshader`):** pixel XÁM trung tính (độ bão hòa ≤ 9/255) được nhân với màu tô; pixel có màu (≥ 18/255: viền tím đậm, vàng kim, ngọc, môi, má hồng, lòng trắng mắt...) giữ nguyên. Bóng đổ ngả tím lạnh. `tools/char_sheets.py::validate_palette` kiểm tra không có pixel nằm giữa hai ngưỡng.
- **Hào quang trang trí:** `assets/effects/aura_1..6.png` (96x96) đặt sau lưng nhân vật (`appearance.aura_id`, 0 = không).

## 2. NPC & Quái vật
- **Trưởng Lão (`assets/npc/elder.png`):** `192x72` px (`4 cột x 1 hàng`), frame `48x72`, chân tại `y = 68` — dựng từ cùng bộ xương/lớp với nhân vật chính để TỶ LỆ ĐỒNG NHẤT.
- **Slime (`assets/monsters/slime.png`):** `128x64` px (`4 cột x 2 hàng`), frame `32x32`, chân tại `y = 29`, hàng `0` = `idle`, hàng `1` = `move`.

## 2b. Hiệu ứng linh khí (`assets/effects/qi/`)
- `<id>.png` cho 12 linh căn (`kim, moc, thuy, hoa, tho, loi, bang, phong, quang, am_u, am_khi, duong`) + `none` (chưa xác định): `64x48` px = `4 khung (cột) x 3 cỡ (hàng)`, ô `16x16`. Mỗi linh căn có HÌNH HẠT riêng (mảnh kim loại, lá, giọt nước, ngọn lửa, đá, tia sét, bông tuyết, xoáy gió, sao, khói, trăng khuyết, tia dương).
- `formation.png` (pháp trận 96x96), `flare.png` (chớp hấp thụ, 4 khung 32x32), `shock_ring.png` (sóng xung kích), `glow.png` (quầng sáng).
- Cách hạt di chuyển (quỹ đạo, vệt đuôi, vùng xuất hiện, tốc độ) khai báo trong `data/qi_styles.gd`.

## 2c. Giao diện (`assets/ui/`, `assets/menu/`, `assets/fonts/`)
- `panel_*`, `btn_*`, `tile_*`, `bar_*` là texture 9-slice (phóng 2x khi chạy bằng `UiTheme.tex2x`). `icon_*` 16x16, `logo.png` 220x84 (hiển thị x3), `banner.png`, `divider.png`.
- Nền menu `assets/menu/*.png` 320x180 (hiển thị x4 = 1280x720): `sky, far, clouds_b, islands, clouds_c, mid, clouds_a, fore` (lớp mây lặp liền mạch theo chiều ngang).
- Font Crimson Text (giấy phép OFL, xem `assets/fonts/OFL_CrimsonText.txt`) hỗ trợ đầy đủ dấu tiếng Việt.

## 3. Tilesets & Vật trang trí (`assets/tilesets/`)
- `terrain.png`: `256x64` px (`8 cột x 2 hàng`, tile `32x32` — cỏ, hoa, bụi cỏ, đất, đường đá, quảng trường, đá tảng, nước).
- `shore.png`: `128x128` px (`4 cột x 4 hàng`, tile `32x32` — mặt nạ bọt nước 4 hướng).
- `trees.png`: `192x96` px (`3 cột x 1 hàng`, frame `64x96`, gốc tại `y = 88` — đào hoa, cây xanh, thông).
- `decor.png`: `192x72` px (`4 cột x 1 hàng`, frame `48x72`, đáy tại `y = 68` — đèn đá, trúc, bia đo linh căn, lư hương).
