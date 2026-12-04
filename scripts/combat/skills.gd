extends RefCounted
## Bảng kỹ năng (Giai đoạn 5). Phím 1–9: kỹ năng thường / phù. Phím F, G, V, B: đại chiêu.
## shape: single (mục tiêu gần nhất trong tầm) | self (vòng quanh người) | cursor (vòng tại con trỏ, trong tầm)
##        | heal (hồi máu). Thần thức (shen) phải đủ mới thi triển; cost là linh khí (MP).

const SLOTS := {
	"1": {"name": "Lôi Chướng", "shape": "single", "cost": 10, "cd": 2.5, "shen": 3, "mult": 1.2, "range": 170.0, "radius": 0.0, "color": Color(0.9, 0.9, 1.0)},
	"2": {"name": "Hỏa Cầu", "shape": "cursor", "cost": 12, "cd": 3.0, "shen": 4, "mult": 1.5, "range": 260.0, "radius": 60.0, "color": Color(1.0, 0.45, 0.16)},
	"3": {"name": "Thủy Tiễn", "shape": "single", "cost": 8, "cd": 1.5, "shen": 2, "mult": 1.0, "range": 200.0, "radius": 0.0, "color": Color(0.3, 0.6, 1.0)},
	"4": {"name": "Kim Chung", "shape": "self", "cost": 15, "cd": 6.0, "shen": 5, "mult": 0.8, "range": 0.0, "radius": 80.0, "color": Color(1.0, 0.85, 0.4)},
	"5": {"name": "Băng Chấm", "shape": "single", "cost": 10, "cd": 4.0, "shen": 4, "mult": 1.3, "range": 170.0, "radius": 0.0, "color": Color(0.7, 0.95, 1.0)},
	"6": {"name": "Kim Mang", "shape": "single", "cost": 12, "cd": 3.5, "shen": 5, "mult": 1.8, "range": 120.0, "radius": 0.0, "color": Color(1.0, 0.9, 0.5)},
	"7": {"name": "Địa Thích", "shape": "self", "cost": 14, "cd": 5.0, "shen": 6, "mult": 1.2, "range": 0.0, "radius": 90.0, "color": Color(0.7, 0.55, 0.3)},
	"8": {"name": "Thanh Đằng", "shape": "single", "cost": 9, "cd": 2.0, "shen": 3, "mult": 0.9, "range": 150.0, "radius": 0.0, "color": Color(0.4, 0.9, 0.5)},
	"9": {"name": "Phù Lôi", "shape": "cursor", "cost": 0, "cd": 1.0, "shen": 1, "mult": 1.6, "range": 300.0, "radius": 50.0, "color": Color(0.9, 0.9, 0.3), "item": "phu_loi"},
	"F": {"name": "Kim Chung Đại Chiêu", "shape": "self", "cost": 45, "cd": 30.0, "shen": 12, "mult": 2.2, "range": 0.0, "radius": 130.0, "color": Color(1.0, 0.8, 0.3), "ultimate": true},
	"G": {"name": "Lôi Chướng Đại Chiêu", "shape": "self", "cost": 50, "cd": 35.0, "shen": 14, "mult": 2.4, "range": 0.0, "radius": 160.0, "color": Color(0.8, 0.9, 1.0), "ultimate": true},
	"V": {"name": "Thanh Tâm Liên", "shape": "heal", "cost": 40, "cd": 40.0, "shen": 10, "mult": 0.0, "range": 0.0, "radius": 0.0, "color": Color(0.5, 1.0, 0.7), "heal": 0.35, "ultimate": true},
	"B": {"name": "Liệt Hỏa Thiên", "shape": "cursor", "cost": 55, "cd": 40.0, "shen": 15, "mult": 3.0, "range": 300.0, "radius": 120.0, "color": Color(1.0, 0.3, 0.1), "ultimate": true},
}


static func get_slot(slot: String) -> Dictionary:
	return SLOTS.get(slot, {})
