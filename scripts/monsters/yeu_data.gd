extends RefCounted
## Dữ liệu yêu quái. Mốc tham chiếu: bảng Nhân tộc đã duyệt (RACE_STATS_DESIGN.md).
## Chỉ số = Nhân tộc cùng tầng LK x hệ số loài x hệ số bậc. Không random.
## Id quái: "yeu:<loài>:<bậc>:<tầng LK>", ví dụ "yeu:lang:thuong:2".
## Hệ số loài (mult) và kỹ năng là ĐỀ XUẤT, chờ chủ dự án duyệt (xem YEU_7_LOAI_CHI_SO.md).

const HUMAN_BASE := {"hp": 200.0, "mp": 100.0, "atk": 20.0, "def": 10.0, "shen": 20.0, "phach": 10.0}
const HUMAN_GROW := {"hp": 30.0, "mp": 30.0, "atk": 20.0, "def": 20.0, "shen": 24.0, "phach": 20.0}
const BASE_SPEED := 60.0

## Hệ số bậc so với Nhân tộc cùng tầng
const TIER := {"thuong": 1.45, "tinh_anh": 1.9, "thu_linh": 2.4, "boss": 3.2}
const TIER_NAME := {"thuong": "", "tinh_anh": "Tinh Anh ", "thu_linh": "Thủ Lĩnh ", "boss": "Boss "}
const TIER_SCALE := {"thuong": 1.0, "tinh_anh": 1.15, "thu_linh": 1.3, "boss": 1.6}
const TIER_TINT := {"thuong": Color(1, 1, 1), "tinh_anh": Color(1, 0.92, 0.7), "thu_linh": Color(1, 0.8, 0.8), "boss": Color(1, 0.7, 0.7)}
const TIER_DROP := {"thuong": 0.25, "tinh_anh": 0.4, "thu_linh": 0.6, "boss": 1.0}
## Tầng LK mà mỗi bậc xuất hiện
const BAND := {"thuong": [1, 3], "tinh_anh": [3, 5], "thu_linh": [5, 7], "boss": [7, 9]}

## mult: hệ số loài cho HP, linh lực, công, thủ, thần thức, thể phách, tốc độ
const SPECIES := {
	"lang": {"name": "Yêu Sói Khiếu Thiên", "mult": {"hp": 0.9, "mp": 0.7, "atk": 1.25, "def": 0.85, "shen": 0.75, "phach": 0.9, "speed": 1.35},
		"detect": 190.0, "attack_range": 28.0, "attack_cd": 0.9, "scale": 1.0,
		"skill": "dash", "skill_name": "Cuồng Phong", "skill_cd": 5.0, "skill_mp": 12},
	"ho": {"name": "Yêu Hồ", "mult": {"hp": 0.85, "mp": 1.4, "atk": 0.85, "def": 0.8, "shen": 1.35, "phach": 0.8, "speed": 1.05},
		"detect": 200.0, "attack_range": 26.0, "attack_cd": 1.4, "scale": 1.0,
		"skill": "ranged", "skill_name": "Linh Thuật", "skill_cd": 3.0, "skill_mp": 15},
	"chu": {"name": "Nhện Độc", "mult": {"hp": 1.0, "mp": 1.1, "atk": 1.0, "def": 0.95, "shen": 1.0, "phach": 1.0, "speed": 0.95},
		"detect": 170.0, "attack_range": 26.0, "attack_cd": 1.2, "scale": 1.0,
		"skill": "poison", "skill_name": "Độc Nha", "skill_cd": 6.0, "skill_mp": 10},
	"ma_chu": {"name": "Ma Chu Hút Máu", "mult": {"hp": 1.2, "mp": 0.9, "atk": 1.4, "def": 1.2, "shen": 0.9, "phach": 1.2, "speed": 0.9},
		"detect": 180.0, "attack_range": 30.0, "attack_cd": 1.1, "scale": 1.1,
		"skill": "lifesteal", "skill_name": "Hút Máu", "skill_cd": 4.0, "skill_mp": 12},
	"xa": {"name": "Thôn Thiên Mãng", "mult": {"hp": 1.55, "mp": 0.8, "atk": 1.05, "def": 1.45, "shen": 0.8, "phach": 1.3, "speed": 0.8},
		"detect": 150.0, "attack_range": 30.0, "attack_cd": 1.3, "scale": 1.25,
		"skill": "trap", "skill_name": "Quấn Trói", "skill_cd": 7.0, "skill_mp": 12},
	"truu": {"name": "Trư Yêu Man Lực", "mult": {"hp": 1.3, "mp": 0.5, "atk": 1.35, "def": 1.2, "shen": 0.5, "phach": 1.35, "speed": 0.85},
		"detect": 140.0, "attack_range": 34.0, "attack_cd": 1.5, "scale": 1.05,
		"skill": "charge", "skill_name": "Đâm Húc", "skill_cd": 5.0, "skill_mp": 14},
	"hung": {"name": "Hùng Yêu Hút Máu", "mult": {"hp": 1.5, "mp": 0.6, "atk": 1.2, "def": 1.35, "shen": 0.6, "phach": 1.4, "speed": 0.7},
		"detect": 130.0, "attack_range": 34.0, "attack_cd": 1.6, "scale": 1.2,
		"skill": "aoe", "skill_name": "Đại Địa Đập", "skill_cd": 6.0, "skill_mp": 18},
}


## Dựng dictionary cấu hình cho monster_base / generic_monster. Không random.
static func build_def(species: String, tier: String, n: int) -> Dictionary:
	var sp: Dictionary = SPECIES[species]
	var m: Dictionary = sp["mult"]
	var t: float = TIER[tier]
	var h := {}
	for k in HUMAN_BASE.keys():
		h[k] = float(HUMAN_BASE[k]) + float(HUMAN_GROW[k]) * float(n - 1)
	var phach_v: float = h["phach"] * float(m["phach"]) * t
	var def_v: float = h["def"] * float(m["def"]) * t
	var drop: float = TIER_DROP[tier]
	return {
		"name": "%s%s" % [TIER_NAME[tier], sp["name"]], "lv": n, "tier": tier, "species": species,
		"boss": tier == "boss",
		"hp": h["hp"] * float(m["hp"]) * t,
		"mp": h["mp"] * float(m["mp"]) * t,
		"atk": h["atk"] * float(m["atk"]) * t,
		"def": def_v + phach_v * 0.5, # thể phách góp thêm vào phòng thủ hiệu dụng
		"shen": h["shen"] * float(m["shen"]) * t,
		"phach": phach_v,
		"speed": BASE_SPEED * float(m["speed"]) * (1.0 + 0.02 * float(n - 1)),
		"detect": float(sp["detect"]), "leash": 320.0, "roam": 120.0,
		"attack_range": float(sp["attack_range"]), "attack_cd": float(sp["attack_cd"]),
		"exp": int(round(8.0 * float(n) * t)),
		"loot": [{"item": "linh_thach", "chance": drop}, {"item": "hoi_khi_dan", "chance": drop * 0.5}],
		"tint": TIER_TINT[tier], "scale": TIER_SCALE[tier] * float(sp["scale"]),
		"respawn": 45.0 if tier == "thuong" else 90.0,
		"skill": sp["skill"], "skill_name": sp["skill_name"],
		"skill_cd": float(sp["skill_cd"]), "skill_mp": float(sp["skill_mp"]),
	}
