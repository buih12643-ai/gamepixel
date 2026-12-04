extends RefCounted
## Dữ liệu mô tả các Sprite Sheet và lớp ngoại hình nhân vật (Giai đoạn 2).
## Mỗi sheet đều có kích thước frame cố định, sắp xếp 6 cột x 4 hàng (down, left, right, up).

const CHAR_DIR := "res://assets/characters/"
const NPC_DIR := "res://assets/npc/"
const MON_DIR := "res://assets/monsters/"
const TILE_DIR := "res://assets/tilesets/"
const FX_DIR := "res://assets/effects/"

# --- Nhân vật nhiều lớp: 14 cột x 4 hàng, frame 48x72 (bản nâng cấp UI/hình ảnh) ---
# Cột 0..1: idle | 2..5: walk | 6..9: sit (chuyển đứng -> ngồi, phát ngược để đứng dậy) | 10..13: med (thở khi thiền)
# Hàng 0: down | Hàng 1: left | Hàng 2: right | Hàng 3: up
# Lớp (từ dưới lên): accb, hairb, body, face, eyes, outfit, hands, hair, accf
const CHAR_FRAME := Vector2i(48, 72)
const CHAR_FEET_Y := 68
const DIRS := ["down", "left", "right", "up"]
const CHAR_IDLE_COLS := [0, 1]
const CHAR_WALK_COLS := [2, 3, 4, 5]
const CHAR_SIT_COLS := [6, 7, 8, 9]
const CHAR_MED_COLS := [10, 11, 12, 13]
const TINT_SHADER := "res://assets/shaders/tint_layer.gdshader"
const QI_FX_DIR := "res://assets/effects/qi/"
const UI_DIR := "res://assets/ui/"
const MENU_DIR := "res://assets/menu/"
const FONT_REGULAR := "res://assets/fonts/CrimsonText-Regular.ttf"
const FONT_SEMIBOLD := "res://assets/fonts/CrimsonText-SemiBold.ttf"
const FONT_BOLD := "res://assets/fonts/CrimsonText-Bold.ttf"

const FACE_COUNT := 5
const EYES_COUNT := 6
const HAIR_COUNT := 8
const OUTFIT_COUNT := 3
const ACC_COUNT := 4

# --- NPC Trưởng Lão: 4 cột x 1 hàng, frame 48x72 (cùng tỷ lệ nhân vật) ---
const ELDER_SHEET := NPC_DIR + "elder.png"
const ELDER_FRAME := Vector2i(48, 72)
const ELDER_FEET_Y := 68

# --- Slime: 4 cột x 2 hàng (hàng 0 = idle, hàng 1 = move), frame 32x32 ---
const SLIME_SHEET := MON_DIR + "slime.png"
const SLIME_FRAME := Vector2i(32, 32)
const SLIME_FEET_Y := 29

# --- Tilesets & Vật trang trí Thanh Vân Thôn ---
const TERRAIN_SHEET := TILE_DIR + "terrain.png"
const SHORE_SHEET := TILE_DIR + "shore.png"
const TREES_SHEET := TILE_DIR + "trees.png"
const TREES_FRAME := Vector2i(64, 96)
const TREES_BASE_Y := 88

# decor.png: 4 cột x 1 hàng, frame 48x72, đáy ở y=68
# 0 = đèn đá, 1 = khóm trúc, 2 = bia đá đo linh căn, 3 = lư hương tiên gia
const DECOR_SHEET := TILE_DIR + "decor.png"
const DECOR_FRAME := Vector2i(48, 72)
const DECOR_BASE_Y := 68

# --- Hiệu ứng ---
const SHADOW_TEX := FX_DIR + "shadow.png"
const GLOW_TEX := FX_DIR + "aura_glow.png"
const LEAF_TEX := FX_DIR + "leaf_particle.png"
