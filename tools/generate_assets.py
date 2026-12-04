#!/usr/bin/env python3
"""Sinh toàn bộ tài nguyên Pixel Art cho Tu Tiên Pixel Online (bản nâng cấp UI/hình ảnh).
Chạy: python3 tools/generate_assets.py   (yêu cầu: pip install pillow)

Mô-đun:
- pixel_kit.py     : công cụ vẽ pixel (đổ bóng, viền, mô phỏng shader tô màu)
- char_pose.py     : bộ xương 3D + chiếu 4 hướng (đứng/đi/ngồi/chuyển tư thế/thở)
- char_body.py     : lớp thân thể, bàn tay, trang phục
- char_head.py     : khuôn mặt, mắt, tóc trước/sau, phụ kiện
- char_sheets.py   : ghi sprite sheet nhân vật (14 cột x 4 hàng, frame 48x72)
- char_npc.py      : NPC Trưởng Lão (cùng tỷ lệ nhân vật)
- gen_fx.py        : sprite hiệu ứng linh khí 12 linh căn, vòng trận, hào quang
- gen_ui.py        : bộ giao diện (khung, nút, logo, biểu tượng) + nền menu tiên giới
Phần quái Slime, tileset, cây, vật trang trí giữ nguyên ở file này.
"""
import math
import os
import random
from PIL import Image, ImageDraw

ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
DIR_CHAR = os.path.join(ROOT, "assets", "characters")
DIR_NPC = os.path.join(ROOT, "assets", "npc")
DIR_MON = os.path.join(ROOT, "assets", "monsters")
DIR_TILE = os.path.join(ROOT, "assets", "tilesets")
DIR_FX = os.path.join(ROOT, "assets", "effects")

for d in (DIR_CHAR, DIR_NPC, DIR_MON, DIR_TILE, DIR_FX):
    os.makedirs(d, exist_ok=True)

OL = (30, 24, 44, 255)
EYE_BASE = (232, 232, 240, 255)
EYE_DARK = (46, 46, 58, 255)
EYE_SPEC = (255, 255, 255, 255)

# Màu trung tính để modulate trong Godot giữ nguyên sắc độ sáng/tối
BASE_LT = (246, 246, 250, 255)
BASE_MD = (206, 206, 214, 255)
BASE_DK = (162, 162, 174, 255)

GOLD = (244, 204, 84, 255)
GOLD_D = (196, 144, 44, 255)
JADE = (118, 226, 184, 255)
JADE_D = (68, 174, 138, 255)
BOOT = (44, 42, 66, 255)
BOOT_H = (96, 90, 120, 255)
SHEATH = (96, 62, 44, 255)
BLUSH = (242, 168, 160, 170)

def new(w: int, h: int) -> Image.Image:
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def M(pts):
    return [(31 - x, y) for x, y in pts]


def ell(d: ImageDraw.ImageDraw, box, fill):
    if box[2] >= box[0] and box[3] >= box[1]:
        d.ellipse(box, fill=fill)


def outline(img: Image.Image, color=OL) -> Image.Image:
    w, h = img.size
    px = img.load()
    out = img.copy()
    opx = out.load()
    for y in range(h):
        for x in range(w):
            if px[x, y][3] == 0:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3] > 0:
                        opx[x, y] = color
                        break
    return out


# ==============================================================================
# 8. QUÁI VẬT SLIME (assets/monsters/slime.png - 128x64, 4 cột x 2 hàng)
# ==============================================================================
def draw_slime_frame(sq: float, hop: float) -> Image.Image:
    im = new(32, 32)
    d = ImageDraw.Draw(im)
    DK = (48, 142, 96, 255)
    MD = (96, 204, 130, 255)
    LT = (166, 238, 180, 255)
    cx = 16
    rx = 11 + sq
    ry = 9 - 0.8 * sq
    base = 29 - hop
    top = base - 2 * ry
    d.ellipse([cx - rx, top, cx + rx, base], fill=DK)
    d.polygon([(cx - 4, top + 4), (cx, top - 3), (cx + 4, top + 4)], fill=DK)
    d.ellipse([cx - rx + 1, top + 1, cx + rx - 1, base - 2], fill=MD)
    d.polygon([(cx - 3, top + 4), (cx, top - 1), (cx + 3, top + 4)], fill=MD)
    d.ellipse([cx - rx + 3, top + 3, cx + rx - 6, base - 8], fill=LT)
    d.ellipse([cx - rx + 4, top + 3, cx - rx + 7, top + 6], fill=(240, 255, 244, 255))
    ey = top + ry + 1
    for ex in (cx - 6, cx + 3):
        d.rectangle([ex, ey, ex + 2, ey + 3], fill=(40, 28, 52, 255))
        d.point((ex, ey), fill=(255, 255, 255, 255))
    d.line([(cx - 1, ey + 6), (cx + 1, ey + 6)], fill=DK)
    return outline(im)


def generate_slime():
    sheet = new(32 * 4, 64)
    idle = [(0, 0), (1, 0), (0, 0), (-1, 0)]
    move = [(2, 0), (-2, 5), (-1, 6), (1, 2)]
    for i in range(4):
        sheet.paste(draw_slime_frame(*idle[i]), (i * 32, 0))
        sheet.paste(draw_slime_frame(*move[i]), (i * 32, 32))
    sheet.save(os.path.join(DIR_MON, "slime.png"))


# ==============================================================================
# 9. TILESETS & VẬT TRANG TRÍ THANH VÂN THÔN (assets/tilesets/)
# ==============================================================================
G0 = (68, 124, 74, 255)
G1 = (90, 152, 86, 255)
G2 = (118, 178, 100, 255)


def grass_tile(seed: int, extra=None) -> Image.Image:
    r = random.Random(seed)
    im = Image.new("RGBA", (32, 32), G1)
    px = im.load()
    for y in range(32):
        for x in range(32):
            v = r.random()
            if v < 0.13:
                px[x, y] = G0
            elif v > 0.9:
                px[x, y] = G2
    d = ImageDraw.Draw(im)
    for _ in range(4):
        x, y = r.randint(3, 28), r.randint(4, 28)
        d.line([(x, y), (x, y - 2)], fill=G2)
        d.point((x + 1, y - 1), fill=G2)
        d.point((x - 1, y - 1), fill=G0)
    if extra == "flower":
        for _ in range(4):
            x, y = r.randint(3, 28), r.randint(3, 28)
            col = r.choice([(255, 255, 255, 255), (255, 190, 210, 255), (255, 226, 120, 255)])
            d.rectangle([x, y, x + 1, y + 1], fill=col)
            d.point((x, y + 2), fill=G0)
    elif extra == "tuft":
        for _ in range(3):
            x, y = r.randint(4, 26), r.randint(8, 28)
            for k in (-2, 0, 2):
                d.line([(x + k, y), (x + k + (k // 2), y - 5)], fill=G2 if k else G0)
    return im


def dirt_tile(seed: int) -> Image.Image:
    r = random.Random(seed)
    im = Image.new("RGBA", (32, 32), (152, 118, 84, 255))
    px = im.load()
    for y in range(32):
        for x in range(32):
            v = r.random()
            if v < 0.15:
                px[x, y] = (130, 98, 68, 255)
            elif v > 0.88:
                px[x, y] = (174, 140, 102, 255)
    d = ImageDraw.Draw(im)
    for _ in range(4):
        x, y = r.randint(2, 27), r.randint(2, 29)
        d.rectangle([x, y, x + 2, y + 1], fill=(176, 170, 160, 255))
        d.line([(x, y + 2), (x + 2, y + 2)], fill=(110, 84, 62, 255))
    return im


def path_tile(seed: int) -> Image.Image:
    r = random.Random(seed)
    im = Image.new("RGBA", (32, 32), (104, 96, 92, 255))
    d = ImageDraw.Draw(im)
    rows = [[(0, 15), (16, 31)], [(0, 7), (8, 23), (24, 31)], [(0, 11), (12, 31)], [(0, 19), (20, 31)]]
    for i, row in enumerate(rows):
        y0 = i * 8
        for x0, x1 in row:
            c = r.randint(-8, 8)
            base = (176 + c, 170 + c, 160 + c, 255)
            d.rectangle([x0, y0, x1 - 1, y0 + 6], fill=base)
            d.line([(x0, y0), (x1 - 1, y0)], fill=(206 + c, 202 + c, 192 + c, 255))
            d.line([(x0, y0 + 6), (x1 - 1, y0 + 6)], fill=(140 + c, 134 + c, 128 + c, 255))
    return im


def plaza_tile(motif: int) -> Image.Image:
    im = Image.new("RGBA", (32, 32), (206, 199, 187, 255))
    d = ImageDraw.Draw(im)
    d.rectangle([0, 0, 31, 31], outline=(150, 142, 134, 255))
    d.line([(1, 1), (30, 1)], fill=(232, 226, 214, 255))
    d.line([(1, 1), (1, 30)], fill=(232, 226, 214, 255))
    d.line([(1, 30), (30, 30)], fill=(176, 168, 156, 255))
    d.line([(30, 1), (30, 30)], fill=(176, 168, 156, 255))
    r = random.Random(3 + motif)
    for _ in range(10):
        d.point((r.randint(3, 28), r.randint(3, 28)), fill=(190, 182, 170, 255))
    if motif:
        d.ellipse([6, 6, 25, 25], outline=(168, 160, 148, 255))
        d.polygon([(15, 9), (22, 16), (15, 22), (9, 16)], outline=(168, 160, 148, 255))
        d.point((15, 15), fill=(120, 170, 200, 255))
        d.point((16, 16), fill=(120, 170, 200, 255))
    return im


def rock_tile(seed: int, moss: bool) -> Image.Image:
    bg = grass_tile(seed + 50)
    sh = new(32, 32)
    ImageDraw.Draw(sh).ellipse([3, 20, 30, 31], fill=(40, 80, 50, 140))
    bg = Image.alpha_composite(bg, sh)
    rk = new(32, 32)
    d = ImageDraw.Draw(rk)
    if not moss:
        body = [(6, 27), (4, 17), (9, 8), (18, 5), (26, 9), (29, 18), (27, 27)]
        top = [(8, 20), (7, 15), (11, 10), (18, 8), (24, 11), (26, 17), (23, 21)]
    else:
        body = [(5, 27), (6, 15), (12, 6), (21, 6), (28, 14), (28, 27)]
        top = [(8, 21), (9, 14), (13, 9), (20, 9), (25, 14), (24, 21)]
    d.polygon(body, fill=(92, 94, 108, 255))
    d.polygon(top, fill=(142, 144, 156, 255))
    d.polygon([(top[1][0] + 1, top[1][1]), (top[2][0] + 1, top[2][1]), (top[3][0], top[3][1] + 1), (top[2][0] + 3, top[2][1] + 4)], fill=(190, 194, 206, 255))
    d.line([(15, 12), (13, 18)], fill=(96, 98, 112, 255))
    d.line([(13, 18), (16, 21)], fill=(96, 98, 112, 255))
    if moss:
        d.polygon([(9, 14), (13, 9), (20, 9), (17, 13), (12, 14)], fill=(98, 160, 92, 255))
    rk = outline(rk)
    return Image.alpha_composite(bg, rk)


def water_tile(shift: int) -> Image.Image:
    r = random.Random(11)
    im = Image.new("RGBA", (32, 32), (60, 128, 186, 255))
    px = im.load()
    for y in range(32):
        for x in range(32):
            v = r.random()
            if v < 0.12:
                px[x, y] = (48, 108, 168, 255)
            elif v > 0.94:
                px[x, y] = (84, 156, 208, 255)
    d = ImageDraw.Draw(im)
    spots = [(4, 6, 6), (18, 11, 8), (7, 19, 7), (20, 26, 6), (12, 2, 4)]
    for x, y, w in spots:
        xx = (x + shift * 3) % 26
        d.line([(xx, y + shift), (xx + w, y + shift)], fill=(124, 194, 232, 255))
        d.line([(xx + 1, y + shift + 1), (xx + w - 1, y + shift + 1)], fill=(92, 164, 214, 255))
    d.point(((9 + shift * 5) % 30, 14), fill=(220, 240, 252, 255))
    d.point(((24 + shift * 4) % 30, 22), fill=(220, 240, 252, 255))
    return im


def generate_tilesets():
    t = new(32 * 8, 64)
    tiles = [
        grass_tile(1), grass_tile(2), grass_tile(3), grass_tile(4),
        grass_tile(5, "flower"), grass_tile(6, "tuft"),
        dirt_tile(1), dirt_tile(2),
        path_tile(1), path_tile(2),
        plaza_tile(0), plaza_tile(1),
        rock_tile(1, False), rock_tile(2, True),
        water_tile(0), water_tile(1),
    ]
    for i, im in enumerate(tiles):
        t.paste(im, ((i % 8) * 32, (i // 8) * 32))
    t.save(os.path.join(DIR_TILE, "terrain.png"))

    sh = new(32 * 4, 32 * 4)
    for m in range(16):
        im = new(32, 32)
        px = im.load()
        r = random.Random(m)
        for side, bit in (("N", 1), ("E", 2), ("S", 4), ("W", 8)):
            if not (m & bit):
                continue
            for i in range(32):
                th = 3 + (1 if r.random() < 0.4 else 0)
                for k in range(th + 2):
                    x, y = {"N": (i, k), "S": (i, 31 - k), "W": (k, i), "E": (31 - k, i)}[side]
                    col = (236, 248, 254, 235) if k < 2 else (150, 208, 238, 150)
                    if k >= th:
                        col = (150, 208, 238, 90)
                    if px[x, y][3] < col[3]:
                        px[x, y] = col
        sh.paste(im, ((m % 4) * 32, (m // 4) * 32))
    sh.save(os.path.join(DIR_TILE, "shore.png"))

    trees = new(64 * 3, 96)
    for i, k in enumerate(["blossom", "green", "pine"]):
        trees.paste(make_tree(k, 10 + i), (i * 64, 0))
    trees.save(os.path.join(DIR_TILE, "trees.png"))

    decor = new(48 * 4, 72)
    decor.paste(make_lantern(), (0, 0))
    decor.paste(make_bamboo(), (48, 0))
    decor.paste(make_spirit_stone(), (96, 0))
    decor.paste(make_incense_burner(), (144, 0))
    decor.save(os.path.join(DIR_TILE, "decor.png"))


def make_tree(kind: str, seed: int) -> Image.Image:
    r = random.Random(seed)
    tr = new(64, 96)
    d = ImageDraw.Draw(tr)
    trunk = (112, 76, 52, 255) if kind != "blossom" else (92, 62, 56, 255)
    trunk_s = (82, 54, 40, 255)
    d.polygon([(25, 88), (39, 88), (36, 80), (35, 58), (29, 58), (28, 80)], fill=trunk)
    d.polygon([(32, 58), (35, 58), (36, 80), (39, 88), (32, 88)], fill=trunk_s)
    if kind == "pine":
        pal = [(30, 78, 68, 255), (42, 112, 88, 255), (70, 150, 108, 255)]
        for i in range(4):
            y0 = 6 + i * 15
            y1 = y0 + 28
            w = 12 + i * 5
            d.polygon([(32, y0), (32 - w, y1), (32 + w, y1)], fill=pal[0])
            d.polygon([(32, y0 + 2), (32 - w + 2, y1 - 2), (32, y1 - 3)], fill=pal[1])
            d.polygon([(32, y0 + 3), (32 - w + 5, y1 - 5), (32 - 3, y1 - 8)], fill=pal[2])
            for k in range(-w, w, 5):
                d.polygon([(32 + k, y1), (32 + k + 3, y1 + 3), (32 + k + 6, y1)], fill=pal[0])
    else:
        pals = {
            "green": [(34, 88, 60, 255), (56, 130, 76, 255), (92, 170, 94, 255), (150, 210, 120, 255)],
            "blossom": [(176, 92, 128, 255), (226, 132, 168, 255), (250, 188, 208, 255), (255, 232, 240, 255)],
        }
        pal = pals[kind]
        for cx, cy, rad in [(32, 18, 12), (21, 29, 13), (43, 29, 13), (17, 46, 13), (47, 46, 13), (32, 36, 20), (32, 52, 12)]:
            ell(d, [cx - rad, cy - rad, cx + rad, cy + rad], pal[0])
            ell(d, [cx - rad + 1, cy - rad + 1, cx + rad - 2, cy + rad - 3], pal[1])
            ell(d, [cx - rad + 3, cy - rad + 2, cx + rad - 6, cy + rad - 8], pal[2])
            ell(d, [cx - rad + 5, cy - rad + 3, cx + rad - 10, cy + rad - 13], pal[3])
        px = tr.load()
        for _ in range(110):
            x, y = r.randint(6, 58), r.randint(6, 66)
            if px[x, y][3] and px[x, y][:3] == pal[1][:3]:
                px[x, y] = pal[2]
            elif px[x, y][3] and px[x, y][:3] == pal[0][:3]:
                px[x, y] = pal[1]
    tr = outline(tr)
    sh = new(64, 96)
    ImageDraw.Draw(sh).ellipse([12, 81, 52, 94], fill=(0, 0, 0, 70))
    res = Image.alpha_composite(sh, tr)
    if kind == "blossom":
        d2 = ImageDraw.Draw(res)
        for _ in range(8):
            d2.point((r.randint(14, 50), r.randint(84, 93)), fill=(250, 188, 208, 255))
    return res


def make_lantern() -> Image.Image:
    im = new(48, 72)
    d = ImageDraw.Draw(im)
    S1, S2, S3 = (168, 168, 180, 255), (124, 124, 140, 255), (92, 92, 108, 255)
    d.rectangle([14, 62, 34, 67], fill=S1)
    d.rectangle([26, 62, 34, 67], fill=S2)
    d.rectangle([19, 40, 29, 62], fill=S1)
    d.rectangle([25, 40, 29, 62], fill=S2)
    d.rectangle([14, 28, 34, 40], fill=S1)
    d.rectangle([28, 28, 34, 40], fill=S2)
    d.rectangle([18, 31, 30, 38], fill=(255, 222, 128, 255))
    d.line([(24, 31), (24, 38)], fill=(150, 104, 44, 255))
    d.line([(18, 35), (30, 35)], fill=(150, 104, 44, 255))
    d.polygon([(8, 28), (40, 28), (32, 18), (16, 18)], fill=S3)
    d.polygon([(16, 20), (24, 18), (24, 28), (10, 28)], fill=S2)
    d.rectangle([22, 12, 26, 18], fill=S2)
    ell(d, [20, 6, 28, 13], (244, 204, 84, 255))
    im = outline(im)
    sh = new(48, 72)
    ImageDraw.Draw(sh).ellipse([8, 63, 40, 72], fill=(0, 0, 0, 60))
    glow = new(48, 72)
    ImageDraw.Draw(glow).ellipse([10, 22, 38, 46], fill=(255, 220, 120, 50))
    return Image.alpha_composite(Image.alpha_composite(sh, glow), im)


def make_bamboo() -> Image.Image:
    im = new(48, 72)
    d = ImageDraw.Draw(im)
    for x, h in [(10, 52), (19, 62), (28, 56), (37, 48)]:
        top = 68 - h
        d.rectangle([x, top, x + 3, 67], fill=(104, 168, 80, 255))
        d.rectangle([x, top, x, 67], fill=(150, 208, 110, 255))
        d.rectangle([x + 3, top, x + 3, 67], fill=(70, 124, 62, 255))
        for ny in range(67, top, -10):
            d.line([(x, ny), (x + 3, ny)], fill=(60, 110, 56, 255))
        for k in range(3):
            lx, ly = x + 2, top + 4 + k * 6
            sg = -1 if k % 2 == 0 else 1
            d.polygon([(lx, ly), (lx + sg * 10, ly - 3), (lx + sg * 6, ly + 2)], fill=(92, 176, 84, 255))
    im = outline(im)
    sh = new(48, 72)
    ImageDraw.Draw(sh).ellipse([4, 63, 44, 72], fill=(0, 0, 0, 55))
    return Image.alpha_composite(sh, im)


def make_spirit_stone() -> Image.Image:
    """Bia Đá Đo Linh Căn ở quảng trường Thanh Vân Thôn (cột 2 trong decor.png)."""
    im = new(48, 72)
    d = ImageDraw.Draw(im)
    # Bệ đá
    d.rectangle([10, 58, 38, 67], fill=(124, 126, 142, 255))
    d.rectangle([13, 52, 35, 58], fill=(154, 156, 172, 255))
    # Thân bia đá cao
    d.polygon([(16, 52), (17, 16), (24, 10), (31, 16), (32, 52)], fill=(138, 144, 162, 255))
    d.polygon([(24, 10), (31, 16), (32, 52), (24, 52)], fill=(108, 114, 132, 255))
    # Viên ngọc cảm ứng linh căn ở giữa bia
    ell(d, [19, 24, 29, 34], (84, 198, 224, 255))
    ell(d, [21, 26, 26, 31], (196, 248, 255, 255))
    # Hoa văn cổ tự
    d.line([(24, 38), (24, 48)], fill=GOLD)
    d.line([(20, 42), (28, 42)], fill=GOLD)
    im = outline(im)
    sh = new(48, 72)
    ImageDraw.Draw(sh).ellipse([6, 62, 42, 71], fill=(0, 0, 0, 65))
    glow = new(48, 72)
    ImageDraw.Draw(glow).ellipse([12, 18, 36, 42], fill=(120, 225, 255, 55))
    return Image.alpha_composite(Image.alpha_composite(sh, glow), im)


def make_incense_burner() -> Image.Image:
    """Đỉnh đồng / lư hương tiên gia (cột 3 trong decor.png)."""
    im = new(48, 72)
    d = ImageDraw.Draw(im)
    B1, B2 = (182, 142, 68, 255), (138, 102, 46, 255)
    # 3 chân đỉnh
    d.rectangle([14, 56, 17, 67], fill=B2)
    d.rectangle([22, 58, 25, 67], fill=B1)
    d.rectangle([31, 56, 34, 67], fill=B2)
    # Thân đỉnh
    ell(d, [11, 38, 37, 59], B1)
    d.chord([11, 38, 37, 59], start=270, end=90, fill=B2)
    d.rectangle([13, 36, 35, 40], fill=GOLD)
    # Quai đỉnh hai bên
    d.rectangle([8, 34, 12, 42], fill=GOLD_D)
    d.rectangle([36, 34, 40, 42], fill=GOLD_D)
    # Ba nén hương cháy đỏ
    for hx in (20, 24, 28):
        d.line([(hx, 26), (hx, 36)], fill=(168, 124, 78, 255))
        d.point((hx, 25), fill=(255, 110, 70, 255))
    im = outline(im)
    sh = new(48, 72)
    ImageDraw.Draw(sh).ellipse([8, 63, 40, 72], fill=(0, 0, 0, 60))
    return Image.alpha_composite(sh, im)


def generate_effects():
    g = new(64, 64)
    px = g.load()
    for y in range(64):
        for x in range(64):
            dist = math.hypot(x - 31.5, y - 31.5) / 32.0
            if dist < 1.0:
                px[x, y] = (140, 220, 255, int(150 * (1.0 - dist) ** 2))
    g.save(os.path.join(DIR_FX, "aura_glow.png"))

    s = new(28, 12)
    d = ImageDraw.Draw(s)
    d.ellipse([0, 0, 27, 11], fill=(0, 0, 0, 45))
    d.ellipse([3, 2, 24, 9], fill=(0, 0, 0, 70))
    s.save(os.path.join(DIR_FX, "shadow.png"))

    lf = new(8, 8)
    ld = ImageDraw.Draw(lf)
    ld.polygon([(1, 4), (4, 1), (7, 4), (4, 6)], fill=(252, 184, 206, 235))
    ld.point((4, 3), fill=(255, 232, 240, 255))
    lf.save(os.path.join(DIR_FX, "leaf_particle.png"))


def generate_characters_and_npc():
    import char_sheets
    import char_npc
    n = char_sheets.write_characters(DIR_CHAR)
    bad = char_sheets.validate_palette(DIR_CHAR)
    if bad:
        print("CẢNH BÁO: pixel có độ bão hòa mơ hồ:", bad)
    char_npc.make_elder_sheet().save(os.path.join(DIR_NPC, "elder.png"))
    print("Đã sinh %d sheet nhân vật + Trưởng Lão" % n)


if __name__ == "__main__":
    import sys
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    generate_characters_and_npc()
    generate_slime()
    generate_tilesets()
    generate_effects()
    try:
        import gen_fx
        gen_fx.generate_all(DIR_FX)
    except ImportError:
        pass
    try:
        import gen_ui
        gen_ui.generate_all(ROOT)
    except ImportError:
        pass
    print("Hoàn tất sinh tài nguyên Pixel Art!")
