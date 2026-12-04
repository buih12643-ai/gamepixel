"""Bộ công cụ vẽ Pixel Art dùng chung cho các trình sinh tài nguyên (Pillow).
Quy ước tô màu (khớp shader `res://assets/shaders/tint_layer.gdshader`):
- Màu XÁM trung tính (độ bão hòa <= 4/255) = màu CÓ THỂ tô (da, tóc, vải...).
- Màu có độ bão hòa >= 18/255 (viền tím đậm, vàng kim, ngọc...) = màu CỐ ĐỊNH, không bị tô.
"""
import math
from PIL import Image, ImageDraw

W, H = 48, 72
OFF_Y = 8  # khoảng trống phía trên đầu (tọa độ vẽ giữ hệ cũ 48x64, cộng OFF_Y khi ghi)

# --- Gam xám có thể tô (4 sắc độ) ---
G_HI = (255, 255, 255, 255)
G_LT = (236, 236, 237, 255)
G_MD = (206, 206, 208, 255)
G_SH = (164, 164, 167, 255)
G_DK = (124, 124, 128, 255)
G_DD = (92, 92, 96, 255)
# Gam xám riêng cho DA: hạ độ sáng nền để tông da nhạt (Bạch Ngọc) không bị cháy sáng thành trắng phẳng
S_BASE = (226, 226, 228, 255)
S_HI = (246, 246, 247, 255)
S_SH = (176, 176, 179, 255)
S_DK = (134, 134, 138, 255)

# --- Màu cố định ---
OL = (30, 22, 48, 255)          # viền tím đậm
OL_SOFT = (62, 44, 84, 255)
GOLD = (248, 206, 84, 255)
GOLD_D = (196, 134, 44, 255)
GOLD_L = (255, 240, 160, 255)
JADE = (110, 232, 188, 255)
JADE_D = (52, 168, 132, 255)
WHITE_F = (252, 244, 224, 255)  # trắng ấm cố định
CREAM = (238, 222, 190, 255)
BOOT = (46, 38, 70, 255)
BOOT_H = (104, 92, 134, 255)
LIP_F = (206, 96, 108, 255)
LIP_M = (176, 92, 92, 255)
BLUSH = (255, 150, 150, 255)
BROW_M = (60, 40, 54, 255)
SCLERA = (250, 244, 232, 255)
SHEATH = (104, 66, 48, 255)
SHEATH_H = (150, 100, 66, 255)
STEEL = (206, 224, 240, 255)
RED_F = (200, 60, 70, 255)


def new(w=48, h=72):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def mask_of(size, fn):
    m = Image.new("L", size, 0)
    fn(ImageDraw.Draw(m))
    return m


def paint(img, mask, base, hi=None, sh=None, dk=None):
    """Tô vùng mask bằng màu nền, viền sáng góc trên-trái, viền tối góc dưới-phải."""
    w, h = mask.size
    mp = mask.load()
    ip = img.load()
    for y in range(h):
        for x in range(w):
            if mp[x, y]:
                c = base
                up = mp[x - 1, y - 1] if (x > 0 and y > 0) else 0
                dn = mp[x + 1, y + 1] if (x < w - 1 and y < h - 1) else 0
                rt = mp[x + 1, y] if x < w - 1 else 0
                if hi is not None and not up:
                    c = hi
                elif dk is not None and not dn and not rt:
                    c = dk
                elif sh is not None and (not dn or not rt):
                    c = sh
                ip[x, y] = c


def shape(img, fn, base, hi=None, sh=None, dk=None, ring=None):
    m = mask_of(img.size, fn)
    paint(img, m, base, hi, sh, dk)
    if ring is not None:
        w, h = m.size
        mp = m.load()
        ip = img.load()
        for y in range(h):
            for x in range(w):
                if mp[x, y]:
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        nx, ny = x + dx, y + dy
                        if nx < 0 or ny < 0 or nx >= w or ny >= h or not mp[nx, ny]:
                            ip[x, y] = ring
                            break


def poly(pts):
    return lambda d: d.polygon([(round(x), round(y) + OFF_Y) for x, y in pts], fill=255)


def ell(x0, y0, x1, y1):
    return lambda d: d.ellipse([round(x0), round(y0) + OFF_Y, round(x1), round(y1) + OFF_Y], fill=255)


def rect(x0, y0, x1, y1):
    return lambda d: d.rectangle([round(x0), round(y0) + OFF_Y, round(x1), round(y1) + OFF_Y], fill=255)


def capsule(p0, p1, w0, w1=None):
    """Chi (tứ giác + 2 đầu tròn) từ p0 đến p1, độ rộng w0 -> w1."""
    if w1 is None:
        w1 = w0

    def fn(d):
        x0, y0 = p0
        x1, y1 = p1
        dx, dy = x1 - x0, y1 - y0
        ln = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / ln, dx / ln
        a = (x0 + nx * w0 / 2, y0 + ny * w0 / 2)
        b = (x0 - nx * w0 / 2, y0 - ny * w0 / 2)
        c = (x1 - nx * w1 / 2, y1 - ny * w1 / 2)
        e = (x1 + nx * w1 / 2, y1 + ny * w1 / 2)
        d.polygon([(round(v[0]), round(v[1]) + OFF_Y) for v in (a, b, c, e)], fill=255)
        for (cx, cy), w in (((x0, y0), w0), ((x1, y1), w1)):
            r = w / 2
            d.ellipse([round(cx - r + 0.5), round(cy - r + 0.5) + OFF_Y, round(cx + r - 0.5), round(cy + r - 0.5) + OFF_Y], fill=255)
    return fn


def union(*fns):
    def fn(d):
        for f in fns:
            f(d)
    return fn


def px(img, x, y, c):
    x, y = round(x), round(y) + OFF_Y
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c)


def line(img, a, b, c):
    ImageDraw.Draw(img).line([(round(a[0]), round(a[1]) + OFF_Y), (round(b[0]), round(b[1]) + OFF_Y)], fill=c)


def outline(img, color=OL):
    w, h = img.size
    src = img.load()
    out = img.copy()
    op = out.load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3] == 0:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] > 0:
                        op[x, y] = color
                        break
    return out


def mirror(img):
    return img.transpose(Image.FLIP_LEFT_RIGHT)


def sat(c):
    return max(c[:3]) - min(c[:3])


# ---------------------------------------------------------------- shader mô phỏng
def tint_like_shader(img, tint):
    """Mô phỏng shader tint_layer.gdshader để xem trước bằng Pillow."""
    out = img.copy()
    p = out.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = p[x, y]
            if a == 0:
                continue
            s = (max(r, g, b) - min(r, g, b)) / 255.0
            t = min(max((s - 0.035) / (0.07 - 0.035), 0.0), 1.0)
            m = 1.0 - t * t * (3 - 2 * t)
            lum = r / 255.0
            tr, tg, tb = (r / 255.0 * tint[0], g / 255.0 * tint[1], b / 255.0 * tint[2])
            shd = min(max((0.95 - lum) * 2.0, 0.0), 1.0)
            k = (1 - shd) + shd * 0.84, (1 - shd) + shd * 0.78, 1.0
            tr, tg, tb = tr * k[0], tg * k[1], tb * k[2]
            spec = (lum ** 8) * 0.12
            tr, tg, tb = tr + spec, tg + spec, tb + spec
            nr = r / 255.0 * (1 - m) + tr * m
            ng = g / 255.0 * (1 - m) + tg * m
            nb = b / 255.0 * (1 - m) + tb * m
            p[x, y] = (int(min(nr, 1) * 255), int(min(ng, 1) * 255), int(min(nb, 1) * 255), a)
    return out
