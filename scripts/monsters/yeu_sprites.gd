extends RefCounted
## Bộ điều khiển animation cho yêu quái: đọc sheet placeholder assets/monsters/yeu/<loài>_placeholder.png.
## Hàng sheet (48x48 mỗi frame): 0 idle(2) | 1 move(4) | 2 attack(3) | 3 hurt(1) | 4 die(3).
## Khi có sprite thật: giữ đúng cấu trúc hàng/cột này, thay file PNG là xong, không cần sửa code.

const SIZE := 48
## tên, số frame, fps, lặp
const ROWS := [
	["idle", 2, 4.0, true],
	["move", 4, 8.0, true],
	["attack", 3, 12.0, false],
	["hurt", 1, 12.0, false],
	["die", 3, 6.0, false],
]


static func frames(species: String, tier: String = "thuong") -> SpriteFrames:
	# file theo loài và bậc: <loài>_<bậc>.png; thiếu thì dùng bản thường
	var path := "res://assets/monsters/yeu/%s_%s.png" % [species, tier]
	if not ResourceLoader.exists(path):
		path = "res://assets/monsters/yeu/%s_thuong.png" % species
	var tex: Texture2D = load(path)
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for r in ROWS.size():
		var row: Array = ROWS[r]
		var anim := String(row[0])
		sf.add_animation(anim)
		sf.set_animation_speed(anim, float(row[2]))
		sf.set_animation_loop(anim, bool(row[3]))
		for i in int(row[1]):
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2(i * SIZE, r * SIZE, SIZE, SIZE)
			sf.add_frame(anim, at)
	return sf
