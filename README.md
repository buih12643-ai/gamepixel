# Tu Tiên Pixel Online – Giai đoạn 2 (bản nâng cấp UI & hình ảnh)

Game nhập vai tu tiên 2D Pixel Art phong cách Trung Hoa cổ trang, phát triển bằng **Godot 4** và **GDScript**.

## Nâng cấp UI & hình ảnh (TuTienPixel_UI_Upgrade)
- Menu chính tiên giới: nền nhiều lớp (mây trôi, đảo nổi, cung điện, trăng lớn, sao nhấp nháy, linh khí), logo pixel art, nút Bắt đầu / Tiếp tục / Cài đặt / Thoát có hiệu ứng hover, nhấn và chuyển cảnh.
- Tạo nhân vật mới: khu xem trước lớn (xoay 4 hướng, Đứng / Bước đi / Thiền), sprite Nam và Nữ riêng, ảnh thu nhỏ thật cho từng lựa chọn, thêm **Hào quang**.
- Nhân vật vẽ lại 48x72: **ngồi thiền xếp bằng thật** (`Q`), có hoạt ảnh ngồi xuống / đứng dậy và vòng thở; HUD tiên hiệp; hiệu ứng **hấp thụ linh khí** hội tụ về đan điền theo 12 hình thái linh căn; hiệu ứng **đột phá** (hội tụ - bùng sáng - lan tỏa) kèm biểu ngữ.
- Xem `PROJECT_PROGRESS.md` để biết phần nào đã/chưa kiểm tra.

## Chức năng Giai đoạn 2
- Hệ thống tạo nhân vật & tùy chỉnh ngoại hình đa lớp (giới tính Nam/Nữ, 5 khuôn mặt, 6 kiểu mắt, 8 màu mắt, 8 kiểu tóc nam/nữ, 10 màu tóc, 6 tông màu da, 3 kiểu trang phục nam/nữ, 8 màu trang phục, 4 phụ kiện, khung xem trước trực tiếp 4 hướng & đứng/đi).
- Linh căn **không** chọn khi tạo nhân vật (mặc định `"Chưa xác định"` trên HUD cho tới khi đo linh căn ở Thanh Vân Thôn).
- Lưu & tải dữ liệu nhân vật qua `user://save_character.json` (nút **Tiếp tục** trên Menu chính).
- Hoạt ảnh 4 hướng đồng bộ cho nhân vật, NPC Trưởng Lão (`elder.png`), Quái vật Slime (`slime.png`).
- Nâng cấp bản đồ **Thanh Vân Thôn** dùng `TileMapLayer`, `y_sort_enabled`, bóng đổ, bia đo linh căn, lư hương, đèn đá, trúc, rừng đào/thông và hiệu ứng cánh hoa rơi.

## Cách mở và chạy bằng Godot 4
1. Cài **Godot 4.2+** (bản Standard, không cần .NET).
2. Mở Godot -> **Import** -> chọn tệp `project.godot` trong thư mục dự án -> **Import & Edit**.
3. Nhấn **F5** để chạy game từ màn hình Menu chính (`res://scenes/main_menu.tscn`).

## Điều khiển
- **WASD / Phím mũi tên**: Di chuyển
- **E**: Nói chuyện với NPC Trưởng Lão / kiểm tra linh căn
- **Q**: Ngồi thiền xếp bằng / đứng dậy (nhấn phím di chuyển cũng sẽ đứng dậy)
- **Esc**: Lưu và quay về Menu chính
