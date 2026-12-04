extends RefCounted
## Danh mục tùy chọn ngoại hình cho hệ thống tạo nhân vật (Giai đoạn 2).
## Thiết kế dạng dữ liệu mở rộng để dễ thêm kiểu tóc, trang phục, màu sắc hoặc phụ kiện ở các giai đoạn sau.

const GENDERS := ["male", "female"]
const GENDER_LABELS := {
	"male": "Nam",
	"female": "Nữ",
}

const FACE_NAMES := [
	"Thanh Tú",
	"Hiền Hòa",
	"Nghị Lực",
	"Thư Sinh",
	"Lãnh Đạm",
]

const EYE_STYLE_NAMES := [
	"Tiêu Chuẩn",
	"Phượng Nhãn",
	"Linh Động",
	"Ôn Nhu",
	"Kiếm Mi",
	"Tĩnh Tọa",
]

# 8 màu mắt
const EYE_COLORS := [
	{"name": "Huyền Mặc", "color": Color(0.20, 0.22, 0.34, 1.0)},
	{"name": "Tử Tinh", "color": Color(0.66, 0.36, 0.92, 1.0)},
	{"name": "Bích Ngọc", "color": Color(0.20, 0.80, 0.64, 1.0)},
	{"name": "Chu Sa", "color": Color(0.88, 0.28, 0.32, 1.0)},
	{"name": "Kim Đồng", "color": Color(0.95, 0.76, 0.22, 1.0)},
	{"name": "Hàn Sương", "color": Color(0.45, 0.76, 0.96, 1.0)},
	{"name": "Hổ Phách", "color": Color(0.82, 0.48, 0.20, 1.0)},
	{"name": "Bạch Lam", "color": Color(0.76, 0.84, 0.98, 1.0)},
]

const MALE_HAIR_NAMES := [
	"Búi Đạo Quán",
	"Đuôi Ngựa Lãng Khách",
	"Kiếm Tu Xõa Vai",
	"Thư Sinh Quan Mão",
	"Búi Lệch Phong Lưu",
	"Võ Tu Gọn Gàng",
	"Song Búi Tiểu Đồng",
	"Ẩn Sĩ Buông Tóc",
]

const FEMALE_HAIR_NAMES := [
	"Búi Tiên Nữ",
	"Song Hoàn Kế",
	"Trâm Hoa Xõa Tóc",
	"Búi Cao Thanh Lãnh",
	"Tóc Tết Lệch Vai",
	"Búi Thấp Ôn Uyển",
	"Phi Thiên Kế",
	"Ngắn Ngang Vai",
]

# 10 màu tóc cổ trang
const HAIR_COLORS := [
	{"name": "Hắc Diệu", "color": Color(0.22, 0.22, 0.28, 1.0)},
	{"name": "Ngân Bạch", "color": Color(0.90, 0.92, 0.96, 1.0)},
	{"name": "Huyền Tím", "color": Color(0.42, 0.28, 0.62, 1.0)},
	{"name": "Trúc Thanh", "color": Color(0.28, 0.64, 0.50, 1.0)},
	{"name": "Hồng Phấn", "color": Color(0.92, 0.56, 0.68, 1.0)},
	{"name": "Thu Phong (Nâu)", "color": Color(0.56, 0.36, 0.24, 1.0)},
	{"name": "Kim Sắc", "color": Color(0.92, 0.74, 0.30, 1.0)},
	{"name": "Lam U", "color": Color(0.30, 0.48, 0.78, 1.0)},
	{"name": "Xích Diễm", "color": Color(0.78, 0.28, 0.30, 1.0)},
	{"name": "Hôi Sương", "color": Color(0.58, 0.60, 0.68, 1.0)},
]

# 6 tông màu da (nhân trực tiếp lên sprite trắng-xám chuẩn)
const SKIN_TONES := [
	{"name": "Bạch Ngọc", "color": Color(1.00, 0.95, 0.91, 1.0)},
	{"name": "Hồng Nhuận", "color": Color(0.98, 0.84, 0.74, 1.0)},
	{"name": "Mật Ong", "color": Color(0.90, 0.70, 0.52, 1.0)},
	{"name": "Lúa Mạch", "color": Color(0.80, 0.58, 0.40, 1.0)},
	{"name": "Đồng Cổ", "color": Color(0.66, 0.45, 0.30, 1.0)},
	{"name": "Huyền Đồng", "color": Color(0.48, 0.32, 0.22, 1.0)},
]

const MALE_OUTFIT_NAMES := [
	"Đạo Bào Cổ Điển",
	"Trường Bào Tiên Môn",
	"Luyện Công Gọn Nhẹ",
]

const FEMALE_OUTFIT_NAMES := [
	"Tiên Bào Cổ Điển",
	"Vân Thường Tiên Môn",
	"Luyện Công Gọn Nhẹ",
]

# Bảng màu trang phục đa dạng (không mặc định trắng cho mọi người)
const OUTFIT_COLORS := [
	{"name": "Thanh Vân Lam", "color": Color(0.48, 0.72, 0.96, 1.0)},
	{"name": "Ngọc Bích Thanh", "color": Color(0.45, 0.84, 0.70, 1.0)},
	{"name": "Huyền Dạ Hắc", "color": Color(0.36, 0.38, 0.52, 1.0)},
	{"name": "Tử Tiêu Mộng", "color": Color(0.68, 0.54, 0.92, 1.0)},
	{"name": "Hồng Liên Đào", "color": Color(0.96, 0.62, 0.74, 1.0)},
	{"name": "Chu Sa Đỏ", "color": Color(0.92, 0.44, 0.44, 1.0)},
	{"name": "Kim Hào Hoàng", "color": Color(0.95, 0.80, 0.42, 1.0)},
	{"name": "Bạch Tuyết Tiên", "color": Color(0.98, 0.98, 1.00, 1.0)},
]

const ACCESSORY_NAMES := [
	"Không Phụ Kiện",
	"Trường Kiếm Sau Lưng",
	"Ngọc Bội & Trâm Vàng",
	"Hồ Lô Linh Tửu",
]


# Hào quang trang trí (0 = không). Ảnh: assets/effects/aura_N.png. anchor: "body" hoặc "head"
const AURA_NAMES := [
	"Không Hào Quang",
	"Nguyệt Luân",
	"Liên Hoa Tòa",
	"Tinh Quang",
	"Vân Khí",
	"Kim Luân",
	"Thái Cực Đồ",
]
const AURA_ANCHORS := ["body", "body", "body", "body", "body", "head", "body"]


static func default_appearance() -> Dictionary:
	return {
		"gender": "male",
		"face_id": 0,
		"eye_style_id": 0,
		"eye_color_id": 0,
		"hair_id": 0,
		"hair_color_id": 0,
		"skin_tone_id": 1,
		"outfit_id": 0,
		"outfit_color_id": 0,
		"accessory_id": 1,
		"aura_id": 0,
	}


static func sanitize_appearance(raw: Variant) -> Dictionary:
	var d := default_appearance()
	if typeof(raw) != TYPE_DICTIONARY:
		return d
	var src: Dictionary = raw
	var g := String(src.get("gender", "male"))
	if g in GENDERS:
		d["gender"] = g
	d["face_id"] = clampi(int(src.get("face_id", 0)), 0, FACE_NAMES.size() - 1)
	d["eye_style_id"] = clampi(int(src.get("eye_style_id", 0)), 0, EYE_STYLE_NAMES.size() - 1)
	d["eye_color_id"] = clampi(int(src.get("eye_color_id", 0)), 0, EYE_COLORS.size() - 1)
	var hair_max := MALE_HAIR_NAMES.size() - 1 if d["gender"] == "male" else FEMALE_HAIR_NAMES.size() - 1
	d["hair_id"] = clampi(int(src.get("hair_id", 0)), 0, hair_max)
	d["hair_color_id"] = clampi(int(src.get("hair_color_id", 0)), 0, HAIR_COLORS.size() - 1)
	d["skin_tone_id"] = clampi(int(src.get("skin_tone_id", 1)), 0, SKIN_TONES.size() - 1)
	var outfit_max := MALE_OUTFIT_NAMES.size() - 1 if d["gender"] == "male" else FEMALE_OUTFIT_NAMES.size() - 1
	d["outfit_id"] = clampi(int(src.get("outfit_id", 0)), 0, outfit_max)
	d["outfit_color_id"] = clampi(int(src.get("outfit_color_id", 0)), 0, OUTFIT_COLORS.size() - 1)
	d["accessory_id"] = clampi(int(src.get("accessory_id", 0)), 0, ACCESSORY_NAMES.size() - 1)
	d["aura_id"] = clampi(int(src.get("aura_id", 0)), 0, AURA_NAMES.size() - 1)
	return d
