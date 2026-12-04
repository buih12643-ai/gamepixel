extends RefCounted
## Chuỗi nhiệm vụ tân thủ (Giai đoạn 3). Dữ liệu thuần.
## goal.type:
##   "story" : tự hoàn thành khi GameState.story_stage >= min_stage
##   "kill"  : nhận từ tiên trưởng, đếm bằng GameState.report_kill(target) (hệ chiến đấu Giai đoạn 4)
##   "talk"  : hoàn thành khi trò chuyện với tiên trưởng (target = "fairy")

const ITEM_NAMES := {"linh_thach": "Linh Thạch", "hoi_khi_dan": "Hồi Khí Đan", "phu_loi": "Phù Lôi"}

const QUESTS := [
	{"title": "Gặp Trưởng Lão", "desc": "Đến gặp Trưởng Lão Thanh Vân Thôn và trò chuyện.",
		"goal": {"type": "story", "min_stage": 1}, "reward": {"exp": 20}},
	{"title": "Đón tiên trưởng", "desc": "Chờ tiên trưởng Thanh Hà Tông đến làng.",
		"goal": {"type": "story", "min_stage": 2}, "reward": {"exp": 20}},
	{"title": "Khảo nghiệm linh căn", "desc": "Đến đá đo linh căn và thức tỉnh tư chất.",
		"goal": {"type": "story", "min_stage": 3}, "reward": {"exp": 40, "items": {"linh_thach": 3}}},
	{"title": "Diệt yêu thú gần làng", "desc": "Gặp tiên trưởng nhận lệnh, rồi tiêu diệt 3 Yêu Thú Sơ Cấp quanh Thanh Vân Thôn.",
		"goal": {"type": "kill", "target": "slime", "count": 3}, "reward": {"exp": 60, "items": {"hoi_khi_dan": 2, "phu_loi": 3}}},
	{"title": "Báo cáo tiên trưởng", "desc": "Quay về báo cáo kết quả với tiên trưởng.",
		"goal": {"type": "talk", "target": "fairy"}, "reward": {"exp": 50, "items": {"linh_thach": 5}}},
]
