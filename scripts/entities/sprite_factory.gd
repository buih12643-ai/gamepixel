extends RefCounted
## Tạo SpriteFrames / sprite / bóng / va chạm / thực thể đa lớp cho Godot 4.
## Mọi thực thể có gốc tọa độ (0,0) nằm ở CHÂN nhân vật để y-sort hiển thị chính xác.

const Defs := preload("res://scripts/data/sprite_defs.gd")

## Bộ nhớ đệm SpriteFrames của từng sheet nhân vật (mỗi lớp ngoại hình dùng 1 sheet).
static var _char_cache: Dictionary = {}


static func _add_anim(sf: SpriteFrames, anim: String, tex: Texture2D, row: int, cols: Array, size: Vector2i, fps: float) -> void:
	sf.add_animation(anim)
	sf.set_animation_speed(anim, fps)
	sf.set_animation_loop(anim, true)
	for c in cols:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(c * size.x, row * size.y, size.x, size.y)
		sf.add_frame(anim, at)


## SpriteFrames cho 1 lớp nhân vật: idle / walk / sit / med x 4 hướng (down, left, right, up).
## Hoạt ảnh được CharacterRig điều khiển đồng bộ thủ công nên mọi lớp luôn cùng một frame.
static func char_frames(tex_path: String) -> SpriteFrames:
	if _char_cache.has(tex_path):
		return _char_cache[tex_path]
	var tex: Texture2D = load(tex_path)
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for row in Defs.DIRS.size():
		var d: String = Defs.DIRS[row]
		_add_anim(sf, "idle_" + d, tex, row, Defs.CHAR_IDLE_COLS, Defs.CHAR_FRAME, 2.5)
		_add_anim(sf, "walk_" + d, tex, row, Defs.CHAR_WALK_COLS, Defs.CHAR_FRAME, 9.0)
		_add_anim(sf, "sit_" + d, tex, row, Defs.CHAR_SIT_COLS, Defs.CHAR_FRAME, 8.0)
		_add_anim(sf, "med_" + d, tex, row, Defs.CHAR_MED_COLS, Defs.CHAR_FRAME, 2.4)
	_char_cache[tex_path] = sf
	return sf


static func elder_frames() -> SpriteFrames:
	var tex: Texture2D = load(Defs.ELDER_SHEET)
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	_add_anim(sf, "idle", tex, 0, [0, 1, 2, 3], Defs.ELDER_FRAME, 3.0)
	return sf


static func slime_frames() -> SpriteFrames:
	var tex: Texture2D = load(Defs.SLIME_SHEET)
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	_add_anim(sf, "idle", tex, 0, [0, 1, 2, 3], Defs.SLIME_FRAME, 3.0)
	_add_anim(sf, "move", tex, 1, [0, 1, 2, 3], Defs.SLIME_FRAME, 6.0)
	return sf


## AnimatedSprite2D đặt sao cho đáy bàn chân trùng với gốc tọa độ của node cha.
static func make_sprite(frames: SpriteFrames, frame_size: Vector2i, feet_y: int) -> AnimatedSprite2D:
	var s := AnimatedSprite2D.new()
	s.sprite_frames = frames
	s.position = Vector2(0, -(feet_y - frame_size.y / 2.0))
	return s


static func make_shadow() -> Sprite2D:
	var sh := Sprite2D.new()
	sh.texture = load(Defs.SHADOW_TEX)
	sh.position = Vector2(0, -2)
	return sh


## Hộp va chạm nhỏ ở chân (kiểu top-down: chỉ phần chân bị chặn).
static func make_feet_collider(size: Vector2) -> CollisionShape2D:
	var cs := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = size
	cs.shape = rect
	cs.position = Vector2(0, -size.y / 2.0)
	return cs


## Vật thể tĩnh (cây, đèn đá, trúc, bia đá đo linh căn, lư hương) lấy từ sheet, đáy vật thể nằm tại gốc tọa độ.
static func make_prop(sheet_path: String, frame: int, frame_size: Vector2i, base_y: int, pos: Vector2, collider: Vector2) -> Node2D:
	var node := Node2D.new()
	node.position = pos
	var at := AtlasTexture.new()
	at.atlas = load(sheet_path)
	at.region = Rect2(frame * frame_size.x, 0, frame_size.x, frame_size.y)
	var spr := Sprite2D.new()
	spr.texture = at
	spr.position = Vector2(0, -(base_y - frame_size.y / 2.0))
	node.add_child(spr)
	if collider != Vector2.ZERO:
		var body := StaticBody2D.new()
		body.add_child(make_feet_collider(collider))
		node.add_child(body)
	return node
