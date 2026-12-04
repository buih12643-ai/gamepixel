extends RefCounted
## Hình thái linh khí theo 12 linh căn (+ "none" cho người chưa kiểm tra linh căn).
## MỖI linh căn khác nhau về: hình hạt (sprite riêng), kiểu quỹ đạo, kiểu vệt đuôi, vùng xuất hiện, tốc độ.
## - spawn: ring (quanh người) | sky (từ trên) | ground (sát mặt đất) | rise (bốc lên từ dưới)
## - path : arc | wave | zigzag | swirl | drift | fall | rise
## - trail: streak | ribbon | jag | spark | smoke | none
## Sprite hạt: assets/effects/qi/<id>.png (4 khung x 3 cỡ, ô 16x16).

const STYLES := {
	"kim": {
		"main": Color(0.95, 0.78, 0.25), "core": Color(1.0, 0.97, 0.72), "glow": Color(1.0, 0.85, 0.35),
		"spawn": "ring", "path": "arc", "trail": "streak", "trail_len": 6, "trail_w": 1.0,
		"bulge": 22.0, "amp": 0.0, "turns": 0.0, "dur": Vector2(0.9, 1.4), "rate": 6.0, "count": 20, "accel": 1.7, "fps": 6.0,
	},
	"moc": {
		"main": Color(0.35, 0.82, 0.42), "core": Color(0.78, 1.0, 0.7), "glow": Color(0.4, 0.9, 0.5),
		"spawn": "ring", "path": "wave", "trail": "spark", "trail_len": 7, "trail_w": 1.0,
		"bulge": 36.0, "amp": 9.0, "turns": 0.0, "dur": Vector2(1.4, 2.1), "rate": 6.5, "count": 22, "accel": 1.2, "fps": 4.0,
	},
	"thuy": {
		"main": Color(0.26, 0.6, 1.0), "core": Color(0.8, 0.93, 1.0), "glow": Color(0.35, 0.65, 1.0),
		"spawn": "ring", "path": "wave", "trail": "ribbon", "trail_len": 12, "trail_w": 2.0,
		"bulge": 30.0, "amp": 14.0, "turns": 0.0, "dur": Vector2(1.3, 1.9), "rate": 6.0, "count": 20, "accel": 1.3, "fps": 5.0,
	},
	"hoa": {
		"main": Color(1.0, 0.45, 0.16), "core": Color(1.0, 0.89, 0.43), "glow": Color(1.0, 0.5, 0.2),
		"spawn": "rise", "path": "rise", "trail": "spark", "trail_len": 7, "trail_w": 1.0,
		"bulge": 30.0, "amp": 8.0, "turns": 0.0, "dur": Vector2(1.0, 1.6), "rate": 7.0, "count": 24, "accel": 1.5, "fps": 10.0,
	},
	"tho": {
		"main": Color(0.73, 0.53, 0.29), "core": Color(0.93, 0.8, 0.55), "glow": Color(0.8, 0.6, 0.3),
		"spawn": "ground", "path": "arc", "trail": "spark", "trail_len": 4, "trail_w": 1.0,
		"bulge": 10.0, "amp": 0.0, "turns": 0.0, "dur": Vector2(1.5, 2.2), "rate": 5.0, "count": 18, "accel": 1.15, "fps": 3.0,
	},
	"loi": {
		"main": Color(0.73, 0.43, 1.0), "core": Color(0.98, 0.94, 1.0), "glow": Color(0.7, 0.45, 1.0),
		"spawn": "ring", "path": "zigzag", "trail": "jag", "trail_len": 6, "trail_w": 1.0,
		"bulge": 10.0, "amp": 7.0, "turns": 0.0, "dur": Vector2(0.55, 0.9), "rate": 6.0, "count": 16, "accel": 1.9, "fps": 12.0,
	},
	"bang": {
		"main": Color(0.63, 0.89, 1.0), "core": Color(0.96, 0.99, 1.0), "glow": Color(0.6, 0.88, 1.0),
		"spawn": "sky", "path": "fall", "trail": "spark", "trail_len": 5, "trail_w": 1.0,
		"bulge": 24.0, "amp": 10.0, "turns": 0.0, "dur": Vector2(1.6, 2.4), "rate": 6.5, "count": 22, "accel": 1.1, "fps": 3.0,
	},
	"phong": {
		"main": Color(0.51, 0.93, 0.8), "core": Color(0.9, 1.0, 0.96), "glow": Color(0.55, 0.95, 0.82),
		"spawn": "ring", "path": "swirl", "trail": "ribbon", "trail_len": 10, "trail_w": 1.0,
		"bulge": 20.0, "amp": 0.0, "turns": 1.4, "dur": Vector2(1.1, 1.7), "rate": 7.0, "count": 22, "accel": 1.35, "fps": 8.0,
	},
	"quang": {
		"main": Color(1.0, 0.94, 0.63), "core": Color(1.0, 1.0, 0.98), "glow": Color(1.0, 0.95, 0.7),
		"spawn": "ring", "path": "arc", "trail": "streak", "trail_len": 9, "trail_w": 1.0,
		"bulge": 8.0, "amp": 0.0, "turns": 0.0, "dur": Vector2(0.8, 1.3), "rate": 6.0, "count": 18, "accel": 1.6, "fps": 8.0,
	},
	"am_u": {
		"main": Color(0.41, 0.2, 0.62), "core": Color(0.69, 0.47, 0.91), "glow": Color(0.5, 0.25, 0.75),
		"spawn": "ring", "path": "drift", "trail": "smoke", "trail_len": 6, "trail_w": 1.0,
		"bulge": 34.0, "amp": 16.0, "turns": 0.0, "dur": Vector2(1.8, 2.6), "rate": 5.5, "count": 18, "accel": 1.1, "fps": 3.0,
	},
	"am_khi": {
		"main": Color(0.43, 0.49, 0.89), "core": Color(0.75, 0.78, 1.0), "glow": Color(0.5, 0.55, 0.95),
		"spawn": "ring", "path": "drift", "trail": "ribbon", "trail_len": 12, "trail_w": 2.0,
		"bulge": 28.0, "amp": 20.0, "turns": 0.0, "dur": Vector2(1.8, 2.6), "rate": 5.5, "count": 18, "accel": 1.15, "fps": 3.0,
	},
	"duong": {
		"main": Color(1.0, 0.69, 0.2), "core": Color(1.0, 0.96, 0.67), "glow": Color(1.0, 0.72, 0.25),
		"spawn": "ring", "path": "swirl", "trail": "streak", "trail_len": 7, "trail_w": 2.0,
		"bulge": 12.0, "amp": 0.0, "turns": 0.7, "dur": Vector2(0.9, 1.4), "rate": 7.0, "count": 22, "accel": 1.5, "fps": 10.0,
	},
	"none": {
		"main": Color(0.63, 0.86, 1.0), "core": Color(0.96, 0.99, 1.0), "glow": Color(0.6, 0.85, 1.0),
		"spawn": "ring", "path": "arc", "trail": "streak", "trail_len": 5, "trail_w": 1.0,
		"bulge": 26.0, "amp": 0.0, "turns": 0.0, "dur": Vector2(1.1, 1.7), "rate": 5.5, "count": 18, "accel": 1.3, "fps": 4.0,
	},
}


static func get_style(root_id: String) -> Dictionary:
	if STYLES.has(root_id):
		return STYLES[root_id]
	return STYLES["none"]
