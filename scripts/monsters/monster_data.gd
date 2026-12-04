extends RefCounted
## Dữ liệu quái vật Giai đoạn 5, phân theo khu vực:
##   Vòng ngoài Thanh Vân Thôn (Lv1): Slime, Dã Lang, Sơn Miêu, Yêu Thỏ
##   Phía đông và nam (Lv2–3): Hắc Lang, Độc Xà, Hỏa Hồ, Thạch Yêu
##   Vùng nguy hiểm phía tây bắc (Lv4): Ma Trùng, Yêu Hổ
##   Boss (Lv5): Lang Vương ở phía bắc
## Mọi loại dùng chung sprite slime, phân biệt bằng màu (tint) và kích thước (scale) cho đến khi có sprite riêng.

const DEFS := {
	"slime": {"name": "Yêu Thú Sơ Cấp", "lv": 1, "hp": 30, "atk": 5, "def": 1, "speed": 40.0, "detect": 150.0, "leash": 260.0, "roam": 120.0, "attack_range": 26.0, "attack_cd": 1.2, "exp": 8, "loot": [{"item": "linh_thach", "chance": 0.3}], "tint": Color(1, 1, 1), "scale": 1.0, "respawn": 30.0},
	"da_lang": {"name": "Dã Lang", "lv": 1, "hp": 60, "atk": 6, "def": 2, "speed": 55.0, "detect": 170.0, "leash": 260.0, "roam": 120.0, "attack_range": 28.0, "attack_cd": 1.1, "exp": 12, "loot": [{"item": "linh_thach", "chance": 0.2}], "tint": Color(0.85, 0.85, 0.92), "scale": 1.0, "respawn": 35.0},
	"son_meo": {"name": "Sơn Miêu", "lv": 1, "hp": 45, "atk": 7, "def": 1, "speed": 75.0, "detect": 150.0, "leash": 260.0, "roam": 120.0, "attack_range": 24.0, "attack_cd": 1.0, "exp": 12, "loot": [{"item": "linh_thach", "chance": 0.2}], "tint": Color(1, 0.75, 0.45), "scale": 0.95, "respawn": 35.0},
	"yeu_tho": {"name": "Yêu Thỏ", "lv": 1, "hp": 25, "atk": 3, "def": 0, "speed": 65.0, "detect": 110.0, "leash": 220.0, "roam": 100.0, "attack_range": 22.0, "attack_cd": 1.4, "exp": 6, "loot": [], "tint": Color(1, 1, 1), "scale": 0.8, "respawn": 30.0},
	"hac_lang": {"name": "Hắc Lang", "lv": 2, "hp": 120, "atk": 11, "def": 4, "speed": 60.0, "detect": 180.0, "leash": 300.0, "roam": 140.0, "attack_range": 30.0, "attack_cd": 1.1, "exp": 25, "loot": [{"item": "linh_thach", "chance": 0.3}], "tint": Color(0.4, 0.4, 0.5), "scale": 1.05, "respawn": 40.0},
	"doc_xa": {"name": "Độc Xà", "lv": 2, "hp": 90, "atk": 13, "def": 3, "speed": 70.0, "detect": 150.0, "leash": 300.0, "roam": 140.0, "attack_range": 26.0, "attack_cd": 1.0, "exp": 28, "loot": [{"item": "linh_thach", "chance": 0.3}], "tint": Color(0.55, 1, 0.45), "scale": 0.9, "respawn": 40.0},
	"hoa_ho": {"name": "Hỏa Hồ", "lv": 3, "hp": 150, "atk": 15, "def": 5, "speed": 80.0, "detect": 170.0, "leash": 320.0, "roam": 150.0, "attack_range": 30.0, "attack_cd": 1.0, "exp": 40, "loot": [{"item": "linh_thach", "chance": 0.4}], "tint": Color(1, 0.45, 0.35), "scale": 1.0, "respawn": 45.0},
	"thach_yeu": {"name": "Thạch Yêu", "lv": 3, "hp": 260, "atk": 14, "def": 14, "speed": 30.0, "detect": 120.0, "leash": 260.0, "roam": 100.0, "attack_range": 34.0, "attack_cd": 1.6, "exp": 50, "loot": [{"item": "linh_thach", "chance": 0.5}], "tint": Color(0.7, 0.6, 0.45), "scale": 1.2, "respawn": 50.0},
	"ma_trung": {"name": "Ma Trùng", "lv": 4, "hp": 200, "atk": 20, "def": 6, "speed": 90.0, "detect": 190.0, "leash": 340.0, "roam": 160.0, "attack_range": 26.0, "attack_cd": 0.9, "exp": 70, "loot": [{"item": "linh_thach", "chance": 0.5}, {"item": "hoi_khi_dan", "chance": 0.2}], "tint": Color(0.75, 0.45, 1.0), "scale": 0.95, "respawn": 55.0},
	"yeu_ho": {"name": "Yêu Hổ", "lv": 4, "hp": 320, "atk": 24, "def": 10, "speed": 85.0, "detect": 200.0, "leash": 360.0, "roam": 160.0, "attack_range": 34.0, "attack_cd": 1.1, "exp": 90, "loot": [{"item": "linh_thach", "chance": 0.6}, {"item": "hoi_khi_dan", "chance": 0.3}], "tint": Color(1, 0.85, 0.35), "scale": 1.15, "respawn": 60.0},
	"lang_vuong": {"name": "Lang Vương", "lv": 5, "boss": true, "hp": 1200, "atk": 32, "def": 16, "speed": 70.0, "detect": 240.0, "leash": 420.0, "roam": 160.0, "attack_range": 36.0, "attack_cd": 1.0, "exp": 400, "loot": [{"item": "linh_thach", "chance": 1.0}, {"item": "hoi_khi_dan", "chance": 0.6}], "tint": Color(0.7, 0.8, 1.0), "scale": 1.6, "respawn": 300.0},
}

## Điểm hồi sinh (ô lưới). Mỗi điểm sinh một quái, bị giết sẽ hồi sinh sau "respawn" giây tại đúng chỗ.
const SPAWNS := [
	{"id": "slime", "cell": Vector2i(36, 20)},
	{"id": "slime", "cell": Vector2i(12, 18)},
	{"id": "slime", "cell": Vector2i(40, 28)},
	{"id": "da_lang", "cell": Vector2i(6, 30)},
	{"id": "son_meo", "cell": Vector2i(44, 12)},
	{"id": "yeu_tho", "cell": Vector2i(16, 30)},
	{"id": "hac_lang", "cell": Vector2i(46, 20)},
	{"id": "doc_xa", "cell": Vector2i(46, 6)},
	{"id": "hoa_ho", "cell": Vector2i(42, 32)},
	{"id": "thach_yeu", "cell": Vector2i(34, 32)},
	{"id": "ma_trung", "cell": Vector2i(6, 6)},
	{"id": "yeu_ho", "cell": Vector2i(4, 30)},
	{"id": "lang_vuong", "cell": Vector2i(24, 5)},
	# yêu quái theo loài và bậc (id "yeu:<loài>:<bậc>:<lv>")
	{"id": "yeu:lang:thuong:2", "cell": Vector2i(30, 28), "respawn": 45.0},
	{"id": "yeu:ho:thuong:2", "cell": Vector2i(20, 12), "respawn": 45.0},
	{"id": "yeu:xa:thuong:2", "cell": Vector2i(10, 10), "respawn": 45.0},
	{"id": "yeu:chu:thuong:3", "cell": Vector2i(18, 24), "respawn": 45.0},
	{"id": "yeu:hung:tinh_anh:4", "cell": Vector2i(40, 4), "respawn": 60.0},
	{"id": "yeu:truu:tinh_anh:3", "cell": Vector2i(32, 22), "respawn": 60.0},
	{"id": "yeu:ho:thu_linh:6", "cell": Vector2i(44, 24), "respawn": 120.0},
	{"id": "yeu:ma_chu:tinh_anh:4", "cell": Vector2i(8, 14), "respawn": 60.0},
]
