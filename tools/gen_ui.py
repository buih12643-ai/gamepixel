"""Sinh bộ giao diện Pixel Art: khung 9-slice, nút, ô chọn, thanh, logo, biểu tượng, biểu ngữ đột phá."""
import math
import os
import random
from PIL import Image, ImageDraw, ImageFont

INK = (14, 12, 30, 255)
NAVY = (26, 24, 56, 255)
NAVY2 = (36, 34, 78, 255)
NAVY3 = (52, 50, 106, 255)
GOLD = (226, 178, 74, 255)
GOLD_L = (255, 232, 150, 255)
GOLD_D = (150, 98, 34, 255)
JADE = (96, 214, 178, 255)
RED = (176, 48, 60, 255)
FONT_B = None


def _img(w, h, c=(0, 0, 0, 0)):
    return Image.new("RGBA", (w, h), c)


def _grad_fill(im, box, c0, c1):
    d = ImageDraw.Draw(im)
    x0, y0, x1, y1 = box
    for y in range(y0, y1 + 1):
        t = (y - y0) / max(1, (y1 - y0))
        d.line([(x0, y), (x1, y)], fill=tuple(int(c0[i] + (c1[i] - c0[i]) * t) for i in range(3)) + (255,))


def _frame(w, h, fill_top, fill_bot, border=GOLD, inner=GOLD_D, glow=None, corner=True, thick=1):
    """Khung pixel: viền đen, viền vàng, vân trong, mấu góc."""
    im = _img(w, h)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, w - 1, h - 1], radius=4, fill=INK)
    _grad_fill(im, (2, 2, w - 3, h - 3), fill_top, fill_bot)
    # bo góc: xóa pixel góc ngoài cùng
    for (x, y) in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
        im.putpixel((x, y), (0, 0, 0, 0))
    d.rounded_rectangle([1, 1, w - 2, h - 2], radius=3, outline=border, width=thick)
    d.rounded_rectangle([3, 3, w - 4, h - 4], radius=2, outline=inner)
    if glow:
        d.rounded_rectangle([2, 2, w - 3, h - 3], radius=3, outline=glow)
    if corner and w >= 28 and h >= 28:
        for (cx, cy) in ((5, 5), (w - 6, 5), (5, h - 6), (w - 6, h - 6)):
            d.polygon([(cx, cy - 3), (cx + 3, cy), (cx, cy + 3), (cx - 3, cy)], fill=GOLD_L, outline=GOLD_D)
    return im


def panel_main():
    return _frame(48, 48, (30, 28, 66, 255), (18, 16, 40, 255))


def panel_soft():
    im = _frame(48, 48, (24, 22, 52, 235), (14, 12, 32, 235), border=(120, 100, 70, 255), inner=(60, 54, 90, 255), corner=False)
    return im


def panel_inset():
    im = _img(24, 24)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, 23, 23], radius=3, fill=(12, 10, 26, 255), outline=(70, 60, 110, 255))
    d.rounded_rectangle([1, 1, 22, 22], radius=2, outline=(26, 22, 54, 255))
    return im


def button(state):
    w, h = 48, 28
    if state == "normal":
        im = _frame(w, h, (66, 52, 108, 255), (34, 28, 70, 255), corner=False)
    elif state == "hover":
        im = _frame(w, h, (110, 82, 150, 255), (60, 44, 104, 255), border=GOLD_L, inner=GOLD, glow=(255, 240, 190, 255), corner=False)
    elif state == "pressed":
        im = _frame(w, h, (24, 20, 50, 255), (48, 38, 84, 255), border=GOLD_D, inner=(96, 70, 40, 255), corner=False)
    else:
        im = _frame(w, h, (44, 44, 56, 255), (30, 30, 40, 255), border=(90, 90, 100, 255), inner=(60, 60, 70, 255), corner=False)
    return im


def tile(state):
    w = h = 36
    if state == "normal":
        im = _frame(w, h, (30, 28, 62, 255), (18, 16, 40, 255), border=(110, 96, 150, 255), inner=(52, 46, 90, 255), corner=False)
    elif state == "hover":
        im = _frame(w, h, (60, 52, 110, 255), (34, 30, 70, 255), border=GOLD, inner=GOLD_D, corner=False)
    elif state == "selected":
        im = _frame(w, h, (86, 66, 128, 255), (44, 34, 84, 255), border=GOLD_L, inner=GOLD, glow=(255, 250, 220, 255), corner=False, thick=2)
    else:  # pressed
        im = _frame(w, h, (20, 18, 44, 255), (40, 34, 74, 255), border=GOLD_D, inner=(90, 70, 40, 255), corner=False)
    return im


def bar_bg():
    im = _img(32, 16)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, 31, 15], radius=3, fill=INK, outline=GOLD_D)
    d.rounded_rectangle([1, 1, 30, 14], radius=2, outline=GOLD)
    d.rectangle([3, 3, 28, 12], fill=(10, 8, 22, 255))
    return im


def bar_fill(c_top, c_mid, c_bot):
    im = _img(16, 16)
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, 15, 15], radius=2, fill=c_bot)
    d.rectangle([1, 1, 14, 9], fill=c_mid)
    d.rectangle([1, 1, 14, 3], fill=c_top)
    for x in range(2, 16, 4):  # sọc chéo nhẹ
        d.line([(x, 4), (x - 2, 14)], fill=tuple(int(v * 0.85) for v in c_mid[:3]) + (255,))
    return im


def divider():
    im = _img(160, 12)
    d = ImageDraw.Draw(im)
    d.line([(6, 6), (70, 6)], fill=GOLD_D); d.line([(6, 5), (70, 5)], fill=GOLD)
    d.line([(90, 6), (154, 6)], fill=GOLD_D); d.line([(90, 5), (154, 5)], fill=GOLD)
    d.polygon([(80, 0), (85, 6), (80, 11), (75, 6)], fill=GOLD_L, outline=GOLD_D)
    d.polygon([(68, 3), (72, 6), (68, 9), (64, 6)], fill=GOLD, outline=GOLD_D)
    d.polygon([(92, 3), (96, 6), (92, 9), (88, 6)], fill=GOLD, outline=GOLD_D)
    return im


def banner():
    """Biểu ngữ đột phá: dải lụa ngang, 9-slice theo chiều ngang (margin 40)."""
    w, h = 160, 48
    im = _img(w, h)
    d = ImageDraw.Draw(im)
    _grad_fill(im, (22, 8, w - 23, h - 9), (150, 34, 54), (92, 18, 38))
    d.polygon([(0, 8), (22, 8), (22, h - 9), (0, h - 9), (10, 24)], fill=(110, 22, 42, 255))
    d.polygon([(w - 1, 8), (w - 23, 8), (w - 23, h - 9), (w - 1, h - 9), (w - 11, 24)], fill=(110, 22, 42, 255))
    d.rectangle([22, 8, w - 23, h - 9], outline=GOLD)
    d.line([(22, 11), (w - 23, 11)], fill=GOLD_D); d.line([(22, h - 12), (w - 23, h - 12)], fill=GOLD_D)
    for x in range(30, w - 28, 12):
        d.polygon([(x, 6), (x + 3, 9), (x, 12), (x - 3, 9)], fill=GOLD_L)
    d.line([(0, 8), (22, 8)], fill=GOLD_D); d.line([(0, h - 9), (22, h - 9)], fill=GOLD_D)
    d.line([(w - 1, 8), (w - 23, 8)], fill=GOLD_D); d.line([(w - 1, h - 9), (w - 23, h - 9)], fill=GOLD_D)
    return im


# ---------------------------------------------------------------- BIỂU TƯỢNG 16x16
def _icon(fn):
    im = _img(16, 16)
    d = ImageDraw.Draw(im)
    fn(d)
    return im


def icons():
    G, GL, GD = GOLD, GOLD_L, GOLD_D
    ic = {}
    ic["face"] = _icon(lambda d: (d.ellipse([3, 1, 12, 13], fill=GL, outline=GD), d.point([(6, 6), (9, 6)], fill=INK), d.line([(7, 10), (8, 10)], fill=RED)))
    ic["eye"] = _icon(lambda d: (d.polygon([(1, 8), (5, 4), (11, 4), (15, 8), (11, 12), (5, 12)], fill=(250, 244, 232, 255), outline=GD), d.ellipse([6, 6, 10, 10], fill=(90, 80, 200, 255)), d.point([(7, 7)], fill=(255, 255, 255, 255))))
    ic["hair"] = _icon(lambda d: (d.pieslice([1, 1, 14, 14], 180, 360, fill=(70, 60, 100, 255), outline=GD), d.rectangle([1, 7, 3, 14], fill=(70, 60, 100, 255)), d.rectangle([12, 7, 14, 14], fill=(70, 60, 100, 255)), d.ellipse([5, 7, 10, 13], fill=GL)))
    ic["haircolor"] = _icon(lambda d: (d.ellipse([1, 3, 14, 13], fill=(60, 50, 90, 255), outline=GD), [d.ellipse([3 + i * 3, 5 + (i % 2) * 3, 5 + i * 3, 7 + (i % 2) * 3], fill=c) for i, c in enumerate(((230, 90, 110, 255), (250, 210, 80, 255), (90, 220, 150, 255), (100, 160, 250, 255)))]))
    ic["skin"] = _icon(lambda d: (d.ellipse([2, 2, 13, 13], fill=(250, 214, 184, 255), outline=GD), d.pieslice([2, 2, 13, 13], 270, 450, fill=(200, 150, 110, 255))))
    ic["outfit"] = _icon(lambda d: (d.polygon([(5, 1), (11, 1), (15, 5), (13, 8), (12, 7), (12, 15), (4, 15), (4, 7), (3, 8), (1, 5)], fill=(120, 170, 240, 255), outline=GD), d.line([(8, 1), (8, 15)], fill=GD), d.line([(4, 10), (12, 10)], fill=GL)))
    ic["accessory"] = _icon(lambda d: (d.line([(3, 13), (12, 4)], fill=(210, 224, 240, 255), width=2), d.line([(11, 3), (14, 6)], fill=GL, width=2), d.line([(2, 14), (4, 12)], fill=GD, width=2)))
    ic["aura"] = _icon(lambda d: (d.ellipse([0, 0, 15, 15], outline=(170, 200, 255, 255)), d.ellipse([3, 3, 12, 12], outline=GL), d.ellipse([6, 6, 9, 9], fill=GL)))
    ic["male"] = _icon(lambda d: (d.ellipse([2, 5, 9, 12], outline=(110, 180, 255, 255), width=2), d.line([(8, 7), (13, 2)], fill=(110, 180, 255, 255), width=2), d.line([(9, 2), (13, 2)], fill=(110, 180, 255, 255), width=2), d.line([(13, 2), (13, 6)], fill=(110, 180, 255, 255), width=2)))
    ic["female"] = _icon(lambda d: (d.ellipse([3, 1, 12, 9], outline=(255, 140, 190, 255), width=2), d.line([(7, 9), (7, 14)], fill=(255, 140, 190, 255), width=2), d.line([(4, 12), (10, 12)], fill=(255, 140, 190, 255), width=2)))
    ic["arrow_l"] = _icon(lambda d: d.polygon([(11, 2), (4, 8), (11, 14)], fill=GL, outline=GD))
    ic["arrow_r"] = _icon(lambda d: d.polygon([(4, 2), (11, 8), (4, 14)], fill=GL, outline=GD))
    ic["dantian"] = _icon(lambda d: (d.ellipse([2, 2, 13, 13], outline=(120, 230, 210, 255), width=1), d.ellipse([5, 5, 10, 10], fill=(200, 255, 240, 255))))
    ic["sit"] = _icon(lambda d: (d.ellipse([6, 1, 10, 5], fill=GL), d.polygon([(8, 5), (11, 9), (15, 13), (1, 13), (5, 9)], fill=(120, 170, 240, 255), outline=GD)))
    return ic


# ---------------------------------------------------------------- LOGO
def _font(size, bold=True):
    p = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "fonts", "CrimsonText-Bold.ttf" if bold else "CrimsonText-Regular.ttf")
    return ImageFont.truetype(p, size)


def _text_mask(text, font, size, tracking=0):
    m = Image.new("L", size, 0)
    d = ImageDraw.Draw(m)
    d.fontmode = "1"
    x = 0
    # đo bề rộng toàn chuỗi để căn giữa
    widths = [d.textlength(ch, font=font) + tracking for ch in text]
    total = sum(widths) - tracking
    x = (size[0] - total) / 2.0
    bbox = font.getbbox("TIÊN")
    for ch, w in zip(text, widths):
        d.text((round(x), 0), ch, fill=255, font=font)
        x += w
    return m


def logo(w=220, h=84):
    im = _img(w, h)
    d = ImageDraw.Draw(im)
    cx = w // 2
    # vầng sáng + vòng tròn đạo
    for r, col in ((40, (255, 220, 140, 36)), (34, (255, 230, 170, 40))):
        d.ellipse([cx - r - 10, 26 - r // 2, cx + r + 10, 26 + r + 6], fill=col)
    d.ellipse([cx - 50, 4, cx + 50, 76], outline=(255, 214, 120, 120))
    # hai thanh kiếm bắt chéo phía sau
    for sg in (-1, 1):
        ang = sg * 0.42
        ca, sa = math.cos(ang), math.sin(ang)
        def rot(x, y):
            return (cx + x * ca - y * sa, 27 + x * sa + y * ca)
        blade = [rot(-3, -30), rot(3, -30), rot(2, 22), rot(-2, 22)]
        d.polygon([(round(x), round(y)) for x, y in blade], fill=(206, 224, 244, 255), outline=(90, 110, 150, 255))
        d.line([tuple(round(v) for v in rot(0, -28)), tuple(round(v) for v in rot(0, 20))], fill=(255, 255, 255, 255))
        guard = [rot(-7, 22), rot(7, 22), rot(7, 24), rot(-7, 24)]
        d.polygon([(round(x), round(y)) for x, y in guard], fill=GOLD, outline=GOLD_D)
        grip = [rot(-1.5, 24), rot(1.5, 24), rot(1.5, 30), rot(-1.5, 30)]
        d.polygon([(round(x), round(y)) for x, y in grip], fill=RED, outline=INK)
    # chữ chính: TU TIÊN
    f = _font(46)
    mask = _text_mask("TU TIÊN", f, (w, 58), tracking=3)
    # tìm hộp chữ thực để căn dọc
    bb = mask.getbbox()
    mask = mask.crop((0, bb[1], w, bb[3]))
    mh = mask.height
    oy = 12
    # bóng đổ + viền dày 2px
    big = mask
    px_ = big.load()
    layer_out = _img(w, mh + 8)
    lo = layer_out.load()
    for y in range(mh):
        for x in range(w):
            if px_[x, y]:
                for dx in range(-2, 3):
                    for dy in range(-2, 4):
                        if abs(dx) + abs(dy) <= 3:
                            xx, yy = x + dx, y + dy + 1
                            if 0 <= xx < w and 0 <= yy < mh + 8:
                                lo[xx, yy] = (46, 16, 20, 255)
    im.alpha_composite(layer_out, (0, oy - 1))
    # tô vàng gradient theo dải (5 bậc)
    bands = [(255, 252, 214), (255, 238, 150), (255, 206, 82), (232, 156, 44), (170, 98, 30)]
    fill = _img(w, mh)
    fp = fill.load()
    for y in range(mh):
        t = y / max(1, mh - 1)
        col = bands[min(4, int(t * 5))]
        for x in range(w):
            if px_[x, y]:
                c = col
                if x > 0 and not px_[x - 1, y]:
                    c = (255, 255, 235)       # mép sáng trái
                if y + 1 < mh and not px_[x, y + 1]:
                    c = (120, 64, 24)         # mép tối đáy
                fp[x, y] = c + (255,)
    im.alpha_composite(fill, (0, oy))
    # dòng phụ: PIXEL ONLINE
    f2 = _font(15)
    m2 = _text_mask("P I X E L   O N L I N E", f2, (w, 20), tracking=0)
    bb2 = m2.getbbox()
    m2 = m2.crop((0, bb2[1], w, bb2[3]))
    y2 = oy + mh + 8
    ol = Image.new("RGBA", (w, m2.height + 4), (0, 0, 0, 0))
    p2 = m2.load()
    olp = ol.load()
    for y in range(m2.height):
        for x in range(w):
            if p2[x, y]:
                for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1), (1, 1)):
                    if 0 <= x + dx < w and 0 <= y + dy + 1 < ol.height:
                        olp[x + dx, y + dy + 1] = (24, 20, 56, 255)
    im.alpha_composite(ol, (0, y2 - 1))
    for y in range(m2.height):
        for x in range(w):
            if p2[x, y]:
                im.putpixel((x, y2 + y), (170, 244, 224, 255) if y < m2.height // 2 else (110, 206, 190, 255))
    # hoa văn hai bên dòng phụ
    for sg in (-1, 1):
        x0 = cx + sg * 80
        d.line([(x0 + sg * 6, y2 + 4), (x0 + sg * 34, y2 + 4)], fill=GOLD)
        d.polygon([(x0, y2 + 1), (x0 + sg * 4, y2 + 4), (x0, y2 + 7), (x0 - sg * 4, y2 + 4)], fill=GOLD_L, outline=GOLD_D)
    return im


# ---------------------------------------------------------------- XUẤT
def generate_all(root):
    ui = os.path.join(root, "assets", "ui")
    os.makedirs(ui, exist_ok=True)
    panel_main().save(os.path.join(ui, "panel_main.png"))
    panel_soft().save(os.path.join(ui, "panel_soft.png"))
    panel_inset().save(os.path.join(ui, "panel_inset.png"))
    for st in ("normal", "hover", "pressed", "disabled"):
        button(st).save(os.path.join(ui, "btn_%s.png" % st))
    for st in ("normal", "hover", "selected", "pressed"):
        tile(st).save(os.path.join(ui, "tile_%s.png" % st))
    bar_bg().save(os.path.join(ui, "bar_bg.png"))
    bar_fill((255, 150, 150, 255), (214, 54, 70, 255), (120, 24, 44, 255)).save(os.path.join(ui, "bar_hp.png"))
    bar_fill((160, 200, 255, 255), (60, 110, 230, 255), (28, 52, 140, 255)).save(os.path.join(ui, "bar_mp.png"))
    bar_fill((190, 255, 240, 255), (60, 206, 176, 255), (20, 110, 110, 255)).save(os.path.join(ui, "bar_qi.png"))
    divider().save(os.path.join(ui, "divider.png"))
    banner().save(os.path.join(ui, "banner.png"))
    for k, im in icons().items():
        im.save(os.path.join(ui, "icon_%s.png" % k))
    logo().save(os.path.join(ui, "logo.png"))
    try:
        import gen_menu_bg
        gen_menu_bg.generate_all(os.path.join(root, "assets", "menu"))
    except ImportError:
        pass
    print("Đã sinh bộ giao diện UI + logo")


if __name__ == "__main__":
    generate_all(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
