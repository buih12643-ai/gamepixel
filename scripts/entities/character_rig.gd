extends Node2D
## CharacterRig: nhân vật nhiều lớp (9 lớp AnimatedSprite2D + SpriteFrames) dùng chung cho
## người chơi trong thế giới và khung xem trước ở màn hình tạo nhân vật.
## - Mọi lớp luôn cùng một hoạt ảnh/frame (điều khiển thủ công, không bao giờ lệch pha).
## - Trạng thái: stand / walk / sit (ngồi xuống) / med (thiền, thở nhẹ) / rise (đứng dậy).
## - Gốc tọa độ (0,0) nằm ở CHÂN nhân vật.

const Defs := preload("res://scripts/data/sprite_defs.gd")
const Catalog := preload("res://scripts/data/appearance_catalog.gd")
const Factory := preload("res://scripts/entities/sprite_factory.gd")

signal sit_finished
signal stand_finished

## Thứ tự vẽ từ dưới lên (thứ tự node con quyết định, KHÔNG dùng z_index để y-sort với cây cối vẫn đúng).
const LAYER_ORDER := ["accb", "hairb", "body", "face", "eyes", "outfit", "hands", "hair", "accf"]
const FPS_IDLE := 2.5
const FPS_WALK := 9.0
const FPS_SIT := 8.0
const FPS_MED := 2.4

var layers := {}
var facing := "down"
var mode := "stand" # stand | walk | sit | med | rise
var gender := "male"

var _anim := "idle"
var _seq: Array = [0, 1]
var _pos := 0
var _acc := 0.0
var _fps := FPS_IDLE
var _loop := true
var _aura: Sprite2D
var _aura_anchor := "body"
var _aura_time := 0.0
var _aura_y := -34.0


func _ready() -> void:
	_ensure_layers()
	_apply_frame()


func _ensure_layers() -> void:
	if not layers.is_empty():
		return
	var shader: Shader = load(Defs.TINT_SHADER)
	_aura = Sprite2D.new()
	_aura.name = "CosmeticAura"
	_aura.visible = false
	_aura.position = Vector2(0, _aura_y)
	add_child(_aura)
	for key in LAYER_ORDER:
		var spr := AnimatedSprite2D.new()
		spr.name = "Layer_" + String(key)
		spr.position = Vector2(0, -(Defs.CHAR_FEET_Y - Defs.CHAR_FRAME.y / 2.0))
		var mat := ShaderMaterial.new()
		mat.shader = shader
		spr.material = mat
		add_child(spr)
		layers[key] = spr


## Áp dụng ngoại hình (từ GameState hoặc bản nháp ở màn hình tạo nhân vật).
func set_appearance(app_raw: Dictionary) -> void:
	_ensure_layers()
	var app := Catalog.sanitize_appearance(app_raw)
	gender = String(app["gender"])
	var g := gender
	var skin: Color = Catalog.SKIN_TONES[app["skin_tone_id"]]["color"]
	var hair_c: Color = Catalog.HAIR_COLORS[app["hair_color_id"]]["color"]
	var eye_c: Color = Catalog.EYE_COLORS[app["eye_color_id"]]["color"]
	var out_c: Color = Catalog.OUTFIT_COLORS[app["outfit_color_id"]]["color"]
	var d := Defs.CHAR_DIR
	var acc: int = app["accessory_id"]
	_set_layer("accb", d + "accb_%d.png" % acc, Color.WHITE)
	_set_layer("hairb", d + "hairb_%s_%d.png" % [g, app["hair_id"]], hair_c)
	_set_layer("body", d + "body_%s.png" % g, skin)
	_set_layer("face", d + "face_%s_%d.png" % [g, app["face_id"]], skin)
	_set_layer("eyes", d + "eyes_%s_%d.png" % [g, app["eye_style_id"]], eye_c)
	_set_layer("outfit", d + "outfit_%s_%d.png" % [g, app["outfit_id"]], out_c)
	_set_layer("hands", d + "hands_%s.png" % g, skin)
	_set_layer("hair", d + "hair_%s_%d.png" % [g, app["hair_id"]], hair_c)
	_set_layer("accf", d + "accf_%d.png" % acc, Color.WHITE)
	var aura_id: int = app["aura_id"]
	if aura_id <= 0:
		_aura.visible = false
	else:
		_aura.texture = load(Defs.FX_DIR + "aura_%d.png" % aura_id)
		_aura_anchor = String(Catalog.AURA_ANCHORS[aura_id])
		_aura.visible = true
	_apply_frame()


func _set_layer(key: String, path: String, tint: Color) -> void:
	var spr: AnimatedSprite2D = layers[key]
	spr.sprite_frames = Factory.char_frames(path)
	(spr.material as ShaderMaterial).set_shader_parameter("tint", tint)


func set_facing(f: String) -> void:
	if f == facing:
		return
	facing = f
	_apply_frame()


## Đứng yên / đi bộ (chỉ có tác dụng khi đang ở trạng thái đứng).
func set_walking(walking: bool) -> void:
	if mode != "stand" and mode != "walk":
		return
	if walking and mode != "walk":
		_start("walk", [0, 1, 2, 3], FPS_WALK, true, "walk")
	elif not walking and mode != "stand":
		_start("idle", [0, 1], FPS_IDLE, true, "stand")


## Bắt đầu ngồi xuống xếp bằng (từ đứng) rồi chuyển sang vòng thở.
func begin_sit() -> void:
	if mode == "sit" or mode == "med":
		return
	var from_frame := 0
	if mode == "rise":
		from_frame = int(_seq[_pos]) # đang đứng dậy dở: ngồi lại từ đúng khung hiện tại
	_start("sit", [0, 1, 2, 3], FPS_SIT, false, "sit")
	_pos = clampi(from_frame, 0, 3)
	_apply_frame()


## Đứng dậy: phát ngược chuỗi ngồi, rồi về trạng thái đứng.
func begin_stand() -> void:
	if mode == "stand" or mode == "walk" or mode == "rise":
		return
	var start_frame := 3
	if mode == "sit":
		start_frame = int(_seq[_pos])
	var seq: Array = []
	var i := start_frame
	while i >= 0:
		seq.append(i)
		i -= 1
	_start("sit", seq, FPS_SIT, false, "rise")


## Vào thẳng tư thế thiền không hoạt ảnh (dùng khi tải game hoặc xem trước).
func snap_meditating() -> void:
	_start("med", [0, 1, 2, 3], FPS_MED, true, "med")


func snap_standing() -> void:
	_start("idle", [0, 1], FPS_IDLE, true, "stand")


func is_seated() -> bool:
	return mode == "med" or mode == "sit"


## Đang trong hoạt ảnh chuyển tư thế (khóa di chuyển).
func is_transitioning() -> bool:
	return mode == "sit" or mode == "rise"


## Vị trí đan điền (tâm hấp thụ linh khí) theo tọa độ cục bộ, đáy chân là (0,0).
func body_center() -> Vector2:
	if mode == "med" or mode == "sit" or mode == "rise":
		return Vector2(0, -20)
	return Vector2(0, -32)


func _start(anim: String, seq: Array, fps: float, loop: bool, mode_name: String) -> void:
	_anim = anim
	_seq = seq
	_fps = fps
	_loop = loop
	_pos = 0
	_acc = 0.0
	mode = mode_name
	_apply_frame()


func _process(delta: float) -> void:
	if layers.is_empty():
		return
	_acc += delta
	var step := 1.0 / _fps
	var changed := false
	while _acc >= step:
		_acc -= step
		if _pos < _seq.size() - 1:
			_pos += 1
			changed = true
		elif _loop:
			_pos = 0
			changed = true
		else:
			_finish()
			changed = false
			break
	if changed:
		_apply_frame()
	_update_aura(delta)


func _finish() -> void:
	if mode == "sit":
		_start("med", [0, 1, 2, 3], FPS_MED, true, "med")
		sit_finished.emit()
	elif mode == "rise":
		_start("idle", [0, 1], FPS_IDLE, true, "stand")
		stand_finished.emit()


func _apply_frame() -> void:
	if layers.is_empty():
		return
	var anim_name := "%s_%s" % [_anim, facing]
	var idx: int = int(_seq[_pos])
	for key in layers:
		var spr: AnimatedSprite2D = layers[key]
		var sf: SpriteFrames = spr.sprite_frames
		if sf == null or not sf.has_animation(anim_name):
			continue
		if spr.animation != StringName(anim_name):
			spr.animation = anim_name
		if spr.frame != idx:
			spr.frame = idx


## Hào quang trang trí: nằm sau lưng nhân vật, nhịp thở nhẹ, không che nhân vật.
func _update_aura(delta: float) -> void:
	if _aura == null or not _aura.visible:
		return
	_aura_time += delta
	var seated := mode == "med" or mode == "sit" or mode == "rise"
	var target_y := -34.0
	if _aura_anchor == "head":
		target_y = -50.0
	if seated:
		target_y = -22.0 if _aura_anchor == "body" else -38.0
	_aura_y = lerpf(_aura_y, target_y, clampf(delta * 8.0, 0.0, 1.0))
	_aura.position = Vector2(0, roundf(_aura_y))
	var pulse := 0.5 + 0.5 * sin(_aura_time * 1.8)
	_aura.modulate = Color(1, 1, 1, 0.66 + 0.2 * pulse)
