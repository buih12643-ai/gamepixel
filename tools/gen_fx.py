"""Sinh sprite hiệu ứng: 12 hình thái hạt linh khí theo linh căn, vòng trận, chớp hấp thụ, sóng đột phá, hào quang."""
import math
import os
from PIL import Image, ImageDraw
from pixel_kit import px as _px

CELL = 16


def _new(w=CELL, h=CELL):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def _rot(pts, ang, c=(7.5, 7.5)):
    ca, sa = math.cos(ang), math.sin(ang)
    return [(c[0] + (x - c[0]) * ca - (y - c[1]) * sa, c[1] + (x - c[0]) * sa + (y - c[1]) * ca) for x, y in pts]


def _P(d, pts, col):
    d.polygon([(round(x), round(y)) for x, y in pts], fill=col)


def _put(im, x, y, col):
    x, y = round(x), round(y)
    if 0 <= x < im.width and 0 <= y < im.height:
        im.putpixel((x, y), col)


# ---- bảng màu mỗi linh căn (viền tối, thân, lõi sáng)
C = {
    "kim": ((150, 100, 24, 255), (240, 196, 64, 255), (255, 246, 176, 255)),
    "moc": ((24, 108, 54, 255), (74, 206, 96, 255), (190, 255, 170, 255)),
    "thuy": ((20, 72, 164, 255), (66, 156, 255, 255), (200, 236, 255, 255)),
    "hoa": ((170, 36, 24, 255), (255, 116, 40, 255), (255, 226, 110, 255)),
    "tho": ((96, 62, 28, 255), (186, 136, 74, 255), (236, 204, 140, 255)),
    "loi": ((88, 38, 176, 255), (186, 110, 255, 255), (250, 240, 255, 255)),
    "bang": ((64, 150, 200, 255), (160, 228, 255, 255), (244, 252, 255, 255)),
    "phong": ((38, 150, 128, 255), (130, 236, 204, 255), (230, 255, 246, 255)),
    "quang": ((220, 170, 60, 255), (255, 240, 160, 255), (255, 255, 250, 255)),
    "am_u": ((46, 18, 80, 255), (104, 52, 158, 255), (176, 120, 232, 255)),
    "am_khi": ((52, 62, 150, 255), (110, 126, 226, 255), (190, 200, 255, 255)),
    "duong": ((220, 100, 20, 255), (255, 176, 50, 255), (255, 244, 170, 255)),
    "none": ((60, 120, 160, 255), (160, 220, 255, 255), (245, 252, 255, 255)),
}
ORDER = ["kim", "moc", "thuy", "hoa", "tho", "loi", "bang", "phong", "quang", "am_u", "am_khi", "duong", "none"]


def particle(kind, size, frame):
    """size: 0.55 / 0.8 / 1.0 ; frame 0..3. Trả về ảnh 16x16."""
    im = _new()
    d = ImageDraw.Draw(im)
    dk, md, lt = C[kind]
    s = size
    c = 7.5
    if kind == "kim":  # mảnh kim loại hình thoi xoay, lóe sáng
        wid = [1.0, 0.62, 0.28, 0.62][frame]
        pts = [(c, c - 7 * s), (c + 4.5 * s * wid, c), (c, c + 7 * s), (c - 4.5 * s * wid, c)]
        _P(d, pts, dk)
        inner = [(c, c - 5.4 * s), (c + 3 * s * wid, c), (c, c + 5.4 * s), (c - 3 * s * wid, c)]
        _P(d, inner, md)
        _P(d, [(c, c - 5.4 * s), (c + 1.5 * s * wid, c - 1), (c, c + 1), (c - 3 * s * wid, c)], lt)
        if frame == 0 and s > 0.7:
            for dx, dy in ((0, -8), (0, 7), (-7, 0), (7, 0)):
                _put(im, c + dx * 0.85, c + dy * 0.85, lt)
    elif kind == "moc":  # lá cây bay lượn
        ang = [-0.7, -0.25, 0.3, 0.75][frame]
        L, Wd = 7.2 * s, 3.4 * s
        pts = [(c, c - L)] + [(c + Wd * math.sin(math.pi * k / 6), c - L + 2 * L * k / 6) for k in range(1, 6)] + [(c, c + L)] + \
              [(c - Wd * math.sin(math.pi * k / 6), c - L + 2 * L * (6 - k) / 6) for k in range(1, 6)]
        pts = _rot(pts, ang)
        _P(d, pts, dk)
        pts2 = _rot([(c, c - L + 1)] + [(c + (Wd - 1) * math.sin(math.pi * k / 6), c - L + 1 + (2 * L - 2) * k / 6) for k in range(1, 6)] + [(c, c + L - 1)] + \
                    [(c - (Wd - 1) * math.sin(math.pi * k / 6), c - L + 1 + (2 * L - 2) * (6 - k) / 6) for k in range(1, 6)], ang)
        _P(d, pts2, md)
        a, b = _rot([(c, c - L + 2), (c, c + L - 1)], ang)
        d.line([a, b], fill=lt)
    elif kind == "thuy":  # giọt nước / vệt nước mềm
        st = [1.0, 1.12, 1.0, 0.9][frame]
        r = 4.6 * s
        d.ellipse([c - r, c + 1 * s - r * st, c + r, c + 1 * s + r], fill=dk)
        _P(d, [(c, c - 7.2 * s * st), (c + r * 0.85, c), (c - r * 0.85, c)], dk)
        r2 = r - 1
        d.ellipse([c - r2, c + 1 * s - r2 * st, c + r2, c + 1 * s + r2], fill=md)
        _P(d, [(c, c - 6 * s * st), (c + r2 * 0.7, c), (c - r2 * 0.7, c)], md)
        _put(im, c - 1.6 * s, c + 1, lt); _put(im, c - 1.6 * s, c + 2, lt); _put(im, c - 0.6 * s, c, lt)
    elif kind == "hoa":  # ngọn lửa bập bùng
        w = 4.4 * s
        tip = [7.4, 6.6, 7.8, 6.9][frame] * s
        lean = [0, 1.2, -1.0, 0.6][frame]
        def flame(wd, tp, col, off=0.0):
            _P(d, [(c + lean * 0.6, c - tp + off), (c + wd * 0.9, c - tp * 0.1), (c + wd * 0.5, c + 3.6 * s), (c - wd * 0.5, c + 3.6 * s), (c - wd * 0.9, c - tp * 0.1)], col)
            d.ellipse([c - wd, c - 1 * s, c + wd, c + 5.4 * s], fill=col)
        flame(w, tip, dk)
        flame(w - 1.1, tip - 1.4, md, 1.0)
        flame(w - 2.2 * s, tip - 3.6 * s, lt, 2.0)
    elif kind == "tho":  # mảnh đá / hạt đất
        ang = [0.0, 0.5, 1.0, 1.5][frame]
        pts = _rot([(c - 4 * s, c - 2 * s), (c - 1 * s, c - 5 * s), (c + 3.6 * s, c - 3 * s), (c + 5 * s, c + 1 * s), (c + 1.5 * s, c + 5 * s), (c - 3.4 * s, c + 3.6 * s)], ang)
        _P(d, pts, dk)
        pts2 = _rot([(c - 3 * s, c - 1.6 * s), (c - 0.6 * s, c - 4 * s), (c + 2.8 * s, c - 2.4 * s), (c + 3.6 * s, c + 0.8 * s), (c + 1 * s, c + 3.4 * s), (c - 2.4 * s, c + 2.6 * s)], ang)
        _P(d, pts2, md)
        a = _rot([(c - 1.4 * s, c - 2.4 * s)], ang)[0]
        _put(im, a[0], a[1], lt); _put(im, a[0] + 1, a[1], lt)
        if s > 0.7:
            _put(im, c + 6 * s * (1 if frame % 2 else -1), c + 5 * s, md)
    elif kind == "loi":  # tia sét
        variants = [
            [(8, 0), (4, 7), (8, 7), (3, 15)], [(9, 0), (5, 6), (10, 8), (5, 15)],
            [(7, 0), (11, 6), (6, 8), (10, 15)], [(8, 0), (5, 8), (9, 8), (6, 15)],
        ]
        pts = [(c + (x - 8) * s, c + (y - 7.5) * s) for x, y in variants[frame]]
        d.line([(round(x), round(y)) for x, y in pts], fill=dk, width=3 if s > 0.7 else 2)
        d.line([(round(x), round(y)) for x, y in pts], fill=md, width=2 if s > 0.7 else 1)
        d.line([(round(x), round(y)) for x, y in pts], fill=lt, width=1)
    elif kind == "bang":  # tinh thể băng / bông tuyết
        ang = [0.0, 0.26, 0.52, 0.78][frame]
        L = 7 * s
        for k in range(6):
            a = ang + k * math.pi / 3
            ex, ey = c + L * math.sin(a), c - L * math.cos(a)
            d.line([(round(c), round(c)), (round(ex), round(ey))], fill=md, width=2 if s > 0.7 else 1)
            mx, my = c + L * 0.6 * math.sin(a), c - L * 0.6 * math.cos(a)
            for sg in (-1, 1):
                bx, by = mx + 2 * s * math.sin(a + sg * 1.0), my - 2 * s * math.cos(a + sg * 1.0)
                d.line([(round(mx), round(my)), (round(bx), round(by))], fill=dk)
            _put(im, ex, ey, lt)
        d.ellipse([c - 1.6 * s, c - 1.6 * s, c + 1.6 * s, c + 1.6 * s], fill=lt)
    elif kind == "phong":  # luồng gió xoáy
        ang = frame * math.pi / 2
        for arm in range(2):
            a0 = ang + arm * math.pi
            prev = None
            for k in range(0, 22):
                t = k / 21.0
                r = (1.2 + 6.0 * t) * s
                a = a0 + t * 3.6
                pt = (c + r * math.cos(a), c + r * math.sin(a))
                if prev:
                    d.line([(round(prev[0]), round(prev[1])), (round(pt[0]), round(pt[1]))], fill=md if t < 0.8 else dk, width=2 if (s > 0.7 and t < 0.6) else 1)
                prev = pt
            _put(im, prev[0], prev[1], lt)
        _put(im, c, c, lt)
    elif kind == "quang":  # sao bốn cánh rực sáng
        ray = [7.4, 6.2, 5.0, 6.2][frame] * s
        shortr = ray * 0.45
        _P(d, [(c, c - ray), (c + 1.2, c - 1.2), (c + ray, c), (c + 1.2, c + 1.2), (c, c + ray), (c - 1.2, c + 1.2), (c - ray, c), (c - 1.2, c - 1.2)], md)
        _P(d, [(c, c - ray + 1), (c + 0.8, c - 0.8), (c + ray - 1, c), (c + 0.8, c + 0.8), (c, c + ray - 1), (c - 0.8, c + 0.8), (c - ray + 1, c), (c - 0.8, c - 0.8)], lt)
        d.ellipse([c - 1.8 * s, c - 1.8 * s, c + 1.8 * s, c + 1.8 * s], fill=(255, 255, 255, 255))
        for sg in (-1, 1):
            _put(im, c + sg * shortr * 0.8, c + sg * shortr * 0.8, md)
            _put(im, c - sg * shortr * 0.8, c + sg * shortr * 0.8, md)
    elif kind == "am_u":  # làn khói u huyền
        wob = [0.0, 0.8, 0.0, -0.8][frame]
        blobs = [(0, 0, 4.4), (-3.2 + wob, 1.4, 3.2), (3.2 - wob, 1.0, 3.0), (-1 + wob, -2.8, 3.0), (1.6, -2.0 + wob, 2.4)]
        for bx, by, r in blobs:
            r *= s
            d.ellipse([c + bx * s - r, c + by * s - r, c + bx * s + r, c + by * s + r], fill=md)
        for bx, by, r in blobs:
            r *= s * 0.62
            d.ellipse([c + bx * s - r, c + by * s - r + 0.5, c + bx * s + r, c + by * s + r + 0.5], fill=dk)
        _put(im, c - 2 * s, c - 3 * s, lt); _put(im, c - 1 * s, c - 3.5 * s, lt)
        _put(im, c + 3.4 * s - wob, c - 0.5 * s, lt)
    elif kind == "am_khi":  # vầng trăng khuyết âm khí
        ang = [-0.5, -0.2, 0.2, 0.5][frame]
        R = 6.4 * s
        pts_o, pts_i = [], []
        for k in range(0, 13):
            a = math.pi * (0.15 + 0.7 * k / 12.0) + ang
            pts_o.append((c + R * math.cos(a + math.pi / 2), c + R * math.sin(a + math.pi / 2)))
        for k in range(12, -1, -1):
            a = math.pi * (0.15 + 0.7 * k / 12.0) + ang
            pts_i.append((c + (R * 0.6) * math.cos(a + math.pi / 2) + 2.0 * s * math.cos(ang + math.pi / 2 + math.pi / 2), c + (R * 0.6) * math.sin(a + math.pi / 2) + 2.0 * s * math.sin(ang + math.pi / 2 + math.pi / 2)))
        _P(d, pts_o + pts_i, md)
        d.line([(round(x), round(y)) for x, y in pts_o], fill=dk, width=1)
        _put(im, pts_o[6][0], pts_o[6][1], lt); _put(im, pts_o[5][0], pts_o[5][1], lt)
        _put(im, c + 3 * s, c - 3 * s, lt)
    elif kind == "duong":  # tia dương nóng rực
        ang = frame * math.pi / 8
        for k in range(8):
            a = ang + k * math.pi / 4
            L1 = (6.9 if k % 2 == 0 else 5.2) * s
            d.line([(round(c + 2.6 * s * math.cos(a)), round(c + 2.6 * s * math.sin(a))), (round(c + L1 * math.cos(a)), round(c + L1 * math.sin(a)))], fill=dk if k % 2 else md, width=1 if k % 2 else 2)
        d.ellipse([c - 3.6 * s, c - 3.6 * s, c + 3.6 * s, c + 3.6 * s], fill=dk)
        d.ellipse([c - 2.8 * s, c - 2.8 * s, c + 2.8 * s, c + 2.8 * s], fill=md)
        d.ellipse([c - 1.5 * s, c - 1.5 * s, c + 1.5 * s, c + 1.5 * s], fill=lt)
    else:  # none: hạt linh khí trung tính
        r = 3.6 * s
        d.ellipse([c - r - 1, c - r - 1, c + r + 1, c + r + 1], fill=dk)
        d.ellipse([c - r, c - r, c + r, c + r], fill=md)
        d.ellipse([c - r * 0.5, c - r * 0.5, c + r * 0.5, c + r * 0.5], fill=lt)
        _put(im, c + [0, 3, 0, -3][frame] * s, c + [-4, 0, 4, 0][frame] * s, lt)
    return im


def particle_sheet(kind):
    sheet = _new(CELL * 4, CELL * 3)
    for row, s in enumerate((0.55, 0.8, 1.0)):
        for f in range(4):
            sheet.alpha_composite(particle(kind, s, f), (f * CELL, row * CELL))
    return sheet


# ------------------------------------------------------------------ vòng trận, chớp, sóng
def formation_ring(n=96):
    """Pháp trận dưới chân: vòng ngoài khắc 8 quẻ, vòng trong hoa văn, màu trắng xám (tô theo linh căn bằng modulate)."""
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = n / 2.0 - 0.5
    def ring(r, col, w=1):
        d.ellipse([c - r, c - r, c + r, c + r], outline=col, width=w)
    W1, W2, W3 = (255, 255, 255, 255), (214, 214, 214, 255), (150, 150, 150, 255)
    ring(46, W3, 1); ring(44, W1, 2); ring(38, W2, 1); ring(30, W1, 1); ring(22, W2, 1); ring(12, W1, 1)
    for k in range(8):  # 8 quẻ: mỗi quẻ 3 vạch ở vòng ngoài
        a = k * math.pi / 4
        for j, rr in enumerate((40.0, 41.6, 43.2)):
            if (k + j) % 3 == 0:  # vạch đứt
                for sg in (-1, 1):
                    a0 = a + sg * 0.12
                    d.line([(c + rr * math.cos(a0 - 0.1), c + rr * math.sin(a0 - 0.1)), (c + rr * math.cos(a0 + 0.1), c + rr * math.sin(a0 + 0.1))], fill=W1, width=1)
            else:
                d.line([(c + rr * math.cos(a - 0.22), c + rr * math.sin(a - 0.22)), (c + rr * math.cos(a + 0.22), c + rr * math.sin(a + 0.22))], fill=W1, width=1)
    for k in range(16):  # vạch chia nhỏ
        a = k * math.pi / 8
        d.line([(c + 30 * math.cos(a), c + 30 * math.sin(a)), (c + 36 * math.cos(a), c + 36 * math.sin(a))], fill=W2, width=1)
    # ngôi sao 8 cánh bên trong
    pts = []
    for k in range(16):
        r = 22 if k % 2 == 0 else 11
        a = k * math.pi / 8 - math.pi / 2
        pts.append((c + r * math.cos(a), c + r * math.sin(a)))
    d.polygon([(round(x), round(y)) for x, y in pts], outline=W1)
    return im


def flare_sheet():
    """Chớp hấp thụ: 4 khung 32x32 (lóe sao 4 cánh nở ra rồi tan)."""
    sh = Image.new("RGBA", (128, 32), (0, 0, 0, 0))
    for f, (ray, core) in enumerate(((5, 3), (10, 5), (13, 3), (15, 1))):
        d = ImageDraw.Draw(sh)
        cx, cy = f * 32 + 15.5, 15.5
        a = 255 if f < 3 else 170
        col = (255, 255, 255, a)
        d.polygon([(cx, cy - ray), (cx + 1.5, cy - 1.5), (cx + ray, cy), (cx + 1.5, cy + 1.5), (cx, cy + ray), (cx - 1.5, cy + 1.5), (cx - ray, cy), (cx - 1.5, cy - 1.5)], fill=col)
        d.ellipse([cx - core, cy - core, cx + core, cy + core], fill=col)
        if f >= 1:
            for k in range(8):
                ang = k * math.pi / 4 + f * 0.2
                d.point((round(cx + (ray + 2) * math.cos(ang)), round(cy + (ray + 2) * math.sin(ang))), fill=col)
    return sh


def shock_ring(n=96):
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = n / 2 - 0.5
    d.ellipse([c - 44, c - 44, c + 44, c + 44], outline=(255, 255, 255, 255), width=3)
    d.ellipse([c - 40, c - 40, c + 40, c + 40], outline=(255, 255, 255, 150), width=1)
    for k in range(24):  # răng cưa phát sáng
        a = k * math.pi / 12
        d.line([(c + 44 * math.cos(a), c + 44 * math.sin(a)), (c + 47 * math.cos(a), c + 47 * math.sin(a))], fill=(255, 255, 255, 255))
    return im


def soft_glow(n=64):
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    p = im.load()
    for y in range(n):
        for x in range(n):
            dist = math.hypot(x - (n - 1) / 2, y - (n - 1) / 2) / (n / 2.0)
            if dist < 1.0:
                # chia bậc 5 mức để giữ chất pixel art
                lv = int((1.0 - dist) * 5) / 5.0
                p[x, y] = (255, 255, 255, int(255 * lv * lv))
    return im


# ------------------------------------------------------------------ hào quang cosmetic (96x96)
def aura_sheet(kind, n=96):
    im = Image.new("RGBA", (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = n / 2 - 0.5
    if kind == 1:  # Nguyệt Luân: vầng trăng bạc hai lớp
        for r, col, w in ((44, (210, 226, 255, 235), 2), (40, (150, 176, 232, 200), 1), (36, (255, 255, 255, 120), 1)):
            d.ellipse([c - r, c - r, c + r, c + r], outline=col, width=w)
        d.ellipse([c - 33, c - 33, c + 33, c + 33], fill=(170, 196, 255, 46))
        for k in range(12):
            a = k * math.pi / 6
            d.ellipse([c + 44 * math.cos(a) - 1, c + 44 * math.sin(a) - 1, c + 44 * math.cos(a) + 1, c + 44 * math.sin(a) + 1], fill=(255, 255, 255, 255))
    elif kind == 2:  # Liên Hoa: nở cánh sen phía sau
        for layer, (cnt, r0, r1, col, edge) in enumerate(((9, 18, 44, (255, 188, 214, 230), (200, 100, 150, 255)), (7, 14, 34, (255, 222, 236, 240), (230, 140, 180, 255)), (5, 10, 24, (255, 244, 250, 255), (240, 170, 200, 255)))):
            for k in range(cnt):
                a = -math.pi / 2 + (k - (cnt - 1) / 2.0) * (math.pi * 1.1 / (cnt - 1) if cnt > 1 else 0)
                tip = (c + r1 * math.cos(a), c + r1 * math.sin(a))
                lft = (c + r0 * math.cos(a - 0.34) , c + r0 * math.sin(a - 0.34))
                rgt = (c + r0 * math.cos(a + 0.34), c + r0 * math.sin(a + 0.34))
                mid = (c + (r0 + r1) / 2 * math.cos(a), c + (r0 + r1) / 2 * math.sin(a))
                pts = [(c, c), lft, ((lft[0] + mid[0]) / 2 + 3 * math.cos(a - 1.5), (lft[1] + mid[1]) / 2 + 3 * math.sin(a - 1.5)), tip,
                       ((rgt[0] + mid[0]) / 2 + 3 * math.cos(a + 1.5), (rgt[1] + mid[1]) / 2 + 3 * math.sin(a + 1.5)), rgt]
                d.polygon([(round(x), round(y)) for x, y in pts], fill=col, outline=edge)
    elif kind == 3:  # Tinh Quang: vầng sao rải
        for k in range(14):
            a = k * 2 * math.pi / 14 + 0.3
            r = 40 if k % 2 == 0 else 33
            x, y = c + r * math.cos(a), c + r * math.sin(a)
            sz = 3 if k % 3 == 0 else 2
            d.polygon([(x, y - sz - 1), (x + 1, y - 1), (x + sz + 1, y), (x + 1, y + 1), (x, y + sz + 1), (x - 1, y + 1), (x - sz - 1, y), (x - 1, y - 1)], fill=(255, 244, 170, 255) if k % 2 == 0 else (190, 230, 255, 255))
        d.ellipse([c - 36, c - 36, c + 36, c + 36], outline=(190, 220, 255, 90), width=1)
    elif kind == 4:  # Vân Khí: vòng mây cuộn
        for k in range(10):
            a = k * 2 * math.pi / 10
            for r, rad, col in ((38, 8, (255, 255, 255, 235)), (38, 6, (214, 232, 255, 255))):
                x, y = c + r * math.cos(a), c + r * math.sin(a)
                d.ellipse([x - rad, y - rad * 0.8, x + rad, y + rad * 0.8], fill=col)
        for k in range(10):
            a = k * 2 * math.pi / 10 + 0.31
            x, y = c + 42 * math.cos(a), c + 42 * math.sin(a)
            d.ellipse([x - 4, y - 3, x + 4, y + 3], fill=(240, 248, 255, 255))
        d.ellipse([c - 36, c - 36, c + 36, c + 36], fill=(200, 224, 255, 36))
    elif kind == 5:  # Kim Luân: bánh xe vàng có tia
        d.ellipse([c - 42, c - 42, c + 42, c + 42], outline=(255, 214, 96, 255), width=3)
        d.ellipse([c - 36, c - 36, c + 36, c + 36], outline=(196, 134, 44, 255), width=1)
        d.ellipse([c - 30, c - 30, c + 30, c + 30], fill=(255, 226, 120, 52))
        for k in range(12):
            a = k * math.pi / 6
            d.line([(c + 24 * math.cos(a), c + 24 * math.sin(a)), (c + 47 * math.cos(a), c + 47 * math.sin(a))], fill=(255, 240, 160, 255), width=2 if k % 3 == 0 else 1)
        for k in range(12):
            a = k * math.pi / 6 + math.pi / 12
            d.line([(c + 38 * math.cos(a), c + 38 * math.sin(a)), (c + 46 * math.cos(a), c + 46 * math.sin(a))], fill=(255, 255, 255, 255))
    elif kind == 6:  # Thái Cực: âm dương xoay
        r = 38
        d.ellipse([c - r, c - r, c + r, c + r], fill=(246, 246, 255, 70), outline=(255, 255, 255, 230), width=2)
        d.pieslice([c - r, c - r, c + r, c + r], 90, 270, fill=(30, 26, 60, 150))
        d.ellipse([c - r / 2, c - r, c + r / 2, c], fill=(246, 246, 255, 180))
        d.ellipse([c - r / 2, c, c + r / 2, c + r], fill=(30, 26, 60, 190))
        d.ellipse([c - 4, c - r / 2 - 4, c + 4, c - r / 2 + 4], fill=(30, 26, 60, 255))
        d.ellipse([c - 4, c + r / 2 - 4, c + 4, c + r / 2 + 4], fill=(246, 246, 255, 255))
        for k in range(8):  # 8 quẻ
            a = k * math.pi / 4
            for j, rr in enumerate((42.0, 44.0, 46.0)):
                d.line([(c + rr * math.cos(a - 0.2), c + rr * math.sin(a - 0.2)), (c + rr * math.cos(a + 0.2), c + rr * math.sin(a + 0.2))], fill=(255, 244, 190, 255) if (k + j) % 2 == 0 else (190, 210, 255, 255))
    return im


def generate_all(fx_dir):
    qd = os.path.join(fx_dir, "qi")
    os.makedirs(qd, exist_ok=True)
    for k in ORDER:
        particle_sheet(k).save(os.path.join(qd, k + ".png"))
    formation_ring().save(os.path.join(qd, "formation.png"))
    flare_sheet().save(os.path.join(qd, "flare.png"))
    shock_ring().save(os.path.join(qd, "shock_ring.png"))
    soft_glow().save(os.path.join(qd, "glow.png"))
    for k in range(1, 7):
        aura_sheet(k).save(os.path.join(fx_dir, "aura_%d.png" % k))
    print("Đã sinh hiệu ứng linh khí (13 bộ hạt, vòng trận, chớp, sóng, 6 hào quang)")


if __name__ == "__main__":
    generate_all(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "effects"))
