extends RefCounted
## Dữ liệu chuẩn 12 loại linh căn cho Tu Tiên Pixel Online (Tiểu giai đoạn 1).
## Gồm chính xác 5 Ngũ hành linh căn + 7 Thất biến dị linh căn.
## Tuyệt đối giữ đúng 12 loại, không thêm loại thứ 13 hay nhóm thứ ba.

const ALL_ROOTS: Array[Dictionary] = [
	# --- 1. Ngũ hành linh căn (5) ---
	{
		"id": "kim",
		"name": "Kim",
		"category": "ngu_hanh",
		"category_label": "Ngũ Hành Linh Căn",
		"color": Color(0.96, 0.86, 0.42, 1.0),
		"aura_color": Color(1.0, 0.90, 0.48, 0.95),
		"hp_bonus": 20,
		"mp_bonus": 0,
		"description": "Kim linh căn: thân thể cứng cáp, linh khí sắc bén.",
		"extension": {
			"absorb_rate": 1.0,
			"technique_affinity": 1.0,
			"element_power": 1.0,
			"awakenable": true,
			"special_effect": "kim_phong_ho_the",
		},
	},
	{
		"id": "moc",
		"name": "Mộc",
		"category": "ngu_hanh",
		"category_label": "Ngũ Hành Linh Căn",
		"color": Color(0.32, 0.88, 0.48, 1.0),
		"aura_color": Color(0.38, 0.95, 0.55, 0.95),
		"hp_bonus": 10,
		"mp_bonus": 10,
		"description": "Mộc linh căn: sinh cơ dồi dào, hồi phục bền bỉ.",
		"extension": {
			"absorb_rate": 1.05,
			"technique_affinity": 1.0,
			"element_power": 1.0,
			"awakenable": true,
			"special_effect": "thanh_moc_hoi_xuan",
		},
	},
	{
		"id": "thuy",
		"name": "Thủy",
		"category": "ngu_hanh",
		"category_label": "Ngũ Hành Linh Căn",
		"color": Color(0.28, 0.68, 0.98, 1.0),
		"aura_color": Color(0.35, 0.76, 1.0, 0.95),
		"hp_bonus": 0,
		"mp_bonus": 20,
		"description": "Thủy linh căn: linh lực lưu chuyển nhuần nhuyễn.",
		"extension": {
			"absorb_rate": 1.05,
			"technique_affinity": 1.0,
			"element_power": 1.0,
			"awakenable": true,
			"special_effect": "nhu_thuy_hoan_linh",
		},
	},
	{
		"id": "hoa",
		"name": "Hỏa",
		"category": "ngu_hanh",
		"category_label": "Ngũ Hành Linh Căn",
		"color": Color(0.96, 0.36, 0.28, 1.0),
		"aura_color": Color(1.0, 0.45, 0.30, 0.95),
		"hp_bonus": 10,
		"mp_bonus": 10,
		"description": "Hỏa linh căn: khí thế bừng bừng, tu luyện mãnh liệt.",
		"extension": {
			"absorb_rate": 1.05,
			"technique_affinity": 1.0,
			"element_power": 1.05,
			"awakenable": true,
			"special_effect": "liet_hoa_nhiet_tuc",
		},
	},
	{
		"id": "tho",
		"name": "Thổ",
		"category": "ngu_hanh",
		"category_label": "Ngũ Hành Linh Căn",
		"color": Color(0.76, 0.56, 0.32, 1.0),
		"aura_color": Color(0.85, 0.66, 0.38, 0.95),
		"hp_bonus": 30,
		"mp_bonus": 0,
		"description": "Thổ linh căn: căn cơ vững như núi, thủ vững kiên cố.",
		"extension": {
			"absorb_rate": 1.0,
			"technique_affinity": 1.0,
			"element_power": 1.0,
			"awakenable": true,
			"special_effect": "huyen_tho_tran_nhac",
		},
	},

	# --- 2. Thất biến dị linh căn (7) ---
	{
		"id": "loi",
		"name": "Lôi",
		"category": "bien_di",
		"category_label": "Thất Biến Dị Linh Căn",
		"color": Color(0.68, 0.36, 0.98, 1.0),
		"aura_color": Color(0.76, 0.45, 1.0, 0.95),
		"hp_bonus": 15,
		"mp_bonus": 15,
		"description": "Lôi linh căn: dị linh căn cuồng bạo, dẫn thiên lôi rèn thân.",
		"extension": {
			"absorb_rate": 1.15,
			"technique_affinity": 1.05,
			"element_power": 1.15,
			"awakenable": true,
			"special_effect": "tu_loi_dan_the",
		},
	},
	{
		"id": "bang",
		"name": "Băng",
		"category": "bien_di",
		"category_label": "Thất Biến Dị Linh Căn",
		"color": Color(0.58, 0.90, 1.0, 1.0),
		"aura_color": Color(0.66, 0.95, 1.0, 0.95),
		"hp_bonus": 10,
		"mp_bonus": 20,
		"description": "Băng linh căn: dị linh căn hàn khí ngưng tụ, tâm cảnh băng thanh.",
		"extension": {
			"absorb_rate": 1.15,
			"technique_affinity": 1.05,
			"element_power": 1.15,
			"awakenable": true,
			"special_effect": "huyen_bang_ngung_tam",
		},
	},
	{
		"id": "phong",
		"name": "Phong",
		"category": "bien_di",
		"category_label": "Thất Biến Dị Linh Căn",
		"color": Color(0.42, 0.92, 0.78, 1.0),
		"aura_color": Color(0.50, 0.98, 0.84, 0.95),
		"hp_bonus": 10,
		"mp_bonus": 15,
		"description": "Phong linh căn: dị linh căn phiêu dật, thân pháp tiêu sái.",
		"extension": {
			"absorb_rate": 1.15,
			"technique_affinity": 1.05,
			"element_power": 1.15,
			"awakenable": true,
			"special_effect": "thanh_phong_nghe_van",
		},
	},
	{
		"id": "quang",
		"name": "Quang",
		"category": "bien_di",
		"category_label": "Thất Biến Dị Linh Căn",
		"color": Color(1.0, 0.96, 0.68, 1.0),
		"aura_color": Color(1.0, 0.97, 0.74, 0.95),
		"hp_bonus": 15,
		"mp_bonus": 20,
		"description": "Quang linh căn: dị linh căn thuần dương sáng rực, tà ma khó xâm.",
		"extension": {
			"absorb_rate": 1.20,
			"technique_affinity": 1.10,
			"element_power": 1.15,
			"awakenable": true,
			"special_effect": "linh_quang_pho_chieu",
		},
	},
	{
		"id": "am_u",
		"name": "Ám",
		"category": "bien_di",
		"category_label": "Thất Biến Dị Linh Căn",
		"color": Color(0.46, 0.24, 0.64, 1.0),
		"aura_color": Color(0.56, 0.30, 0.78, 0.95),
		"hp_bonus": 15,
		"mp_bonus": 20,
		"description": "Ám linh căn: dị linh căn u huyền thâm sâu, ẩn tàng biến hóa.",
		"extension": {
			"absorb_rate": 1.15,
			"technique_affinity": 1.05,
			"element_power": 1.15,
			"awakenable": true,
			"special_effect": "u_minh_tiem_anh",
		},
	},
	{
		"id": "am_khi",
		"name": "Âm",
		"category": "bien_di",
		"category_label": "Thất Biến Dị Linh Căn",
		"color": Color(0.34, 0.44, 0.86, 1.0),
		"aura_color": Color(0.42, 0.54, 0.96, 0.95),
		"hp_bonus": 10,
		"mp_bonus": 20,
		"description": "Âm linh căn: dị linh căn tĩnh mịch âm hàn, phù hợp ngưng thần.",
		"extension": {
			"absorb_rate": 1.15,
			"technique_affinity": 1.05,
			"element_power": 1.15,
			"awakenable": true,
			"special_effect": "thai_am_duong_than",
		},
	},
	{
		"id": "duong",
		"name": "Dương",
		"category": "bien_di",
		"category_label": "Thất Biến Dị Linh Căn",
		"color": Color(1.0, 0.64, 0.20, 1.0),
		"aura_color": Color(1.0, 0.72, 0.26, 0.95),
		"hp_bonus": 25,
		"mp_bonus": 15,
		"description": "Dương linh căn: dị linh căn chí dương chí cương, khí huyết hừng hực.",
		"extension": {
			"absorb_rate": 1.20,
			"technique_affinity": 1.10,
			"element_power": 1.20,
			"awakenable": true,
			"special_effect": "thuan_duong_ho_the",
		},
	},
]


static func get_by_name(root_name: String) -> Dictionary:
	var key := root_name.strip_edges()
	for item in ALL_ROOTS:
		if String(item["name"]).nocasecmp_to(key) == 0:
			return item
	return {}


static func get_color(root_name: String) -> Color:
	var entry := get_by_name(root_name)
	if entry.is_empty():
		return Color(0.72, 0.92, 1.0, 0.9)
	return entry["aura_color"]


static func roll_random_root(rng: RandomNumberGenerator = null) -> Dictionary:
	var idx := randi_range(0, ALL_ROOTS.size() - 1) if rng == null else rng.randi_range(0, ALL_ROOTS.size() - 1)
	return ALL_ROOTS[idx]
