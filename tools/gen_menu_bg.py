"""Nền menu tiên giới 320x180 (hiển thị x4 = 1280x720), tách lớp để làm parallax:
sky, far, clouds_b, islands, clouds_c, mid, clouds_a, fore."""
import math
import os
import random
from PIL import Image, ImageDraw

W, H = 320, 180
BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def lerp(a, b, t):
    return a + (b - a) * t


def lerp_c(c0, c1, t):
    return tuple(lerp(c0[i], c1[i], t) for i in range(3))


def dith(c, x, y, step=14):
    th = (BAYER[y % 4][x % 4] / 16.0 - 0.5) * step
    return tuple(max(0, min(255, int(round((v + th) / step) * step))) for v in c)


def sky():
    im = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    stops = [(0, (14, 12, 48)), (34, (40, 30, 94)), (62, (96, 58, 138)), (88, (190, 96, 148)), (108, (250, 150, 138)), (128, (255, 200, 150)), (150, (255, 230, 184)), (180, (255, 240, 206))]
    p = im.load()
    for y in range(H):
        for i in range(len(stops) - 1):
            if stops[i][0] <= y <= stops[i + 1][0]:
                t = (y - stops[i][0]) / float(stops[i + 1][0] - stops[i][0])
                base = lerp_c(stops[i][1], stops[i + 1][1], t)
                break
        for x in range(W):
            p[x, y] = dith(base, x, y) + (255,)
    d = ImageDraw.Draw(im)
    rnd = random.Random(7)
    for _ in range(90):
        x, y = rnd.randrange(W), rnd.randrange(0, 74)
        c = (255, 244, 214) if rnd.random() < 0.5 else (190, 210, 255)
        a = 1 - y / 80.0
        if rnd.random() < a + 0.2:
            d.point((x, y), fill=c + (255,))
    # trăng lớn + vầng sáng
    mx, my = 282, 44
    for r, col in ((38, (255, 214, 190)), (30, (255, 226, 200)), (23, (255, 238, 214))):
        for yy in range(my - r, my + r):
            for xx in range(mx - r, mx + r):
                if 0 <= xx < W and 0 <= yy < H and (xx - mx) ** 2 + (yy - my) ** 2 <= r * r and (xx + yy) % 2 == 0:
                    cur = p[xx, yy]
                    p[xx, yy] = tuple(int(cur[i] * 0.6 + col[i] * 0.4) for i in range(3)) + (255,)
    d.ellipse([mx - 17, my - 17, mx + 17, my + 17], fill=(255, 248, 226, 255))
    d.ellipse([mx - 17, my - 17, mx + 17, my + 17], outline=(255, 232, 196, 255))
    for (cx, cy, r) in ((mx - 7, my - 5, 4), (mx + 6, my + 7, 3), (mx + 4, my - 9, 2), (mx - 8, my + 8, 2)):
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(240, 226, 204, 255))
        d.arc([cx - r, cy - r, cx + r, cy + r], 200, 340, fill=(255, 252, 240, 255))
    return im


def ridge(seed, n, rough=0.55, amp=1.0):
    """Nhiễu giá trị nhiều tầng, trả về n giá trị trong khoảng [-1, 1]."""
    rnd = random.Random(seed)
    out = [0.0] * n
    spacing, a, total = 64.0, 1.0, 0.0
    while spacing >= 2:
        cnt = int(n / spacing) + 3
        vals = [rnd.uniform(-1, 1) for _ in range(cnt)]
        for x in range(n):
            f = x / spacing
            i = int(f)
            t = f - i
            t = t * t * (3 - 2 * t)
            out[x] += (vals[i] * (1 - t) + vals[i + 1] * t) * a
        total += a
        a *= rough
        spacing /= 2.0
    return [max(-1.0, min(1.0, v / total * 1.6)) * amp for v in out]


def mountain_layer(seed, base, amp, col_top, col_bot, mist_col, peaks=(), W_=W):
    im = Image.new("RGBA", (W_, H), (0, 0, 0, 0))
    p = im.load()
    r = ridge(seed, W_, 0.58, 1.0)
    for x in range(W_):
        top = int(base - amp * (0.5 + 0.5 * r[x]))
        for y in range(max(0, top), H):
            t = min(1.0, (y - top) / 48.0)
            t = int(t * 4) / 4.0
            c = lerp_c(col_top, col_bot, t)
            if (y - top) < 1:
                c = tuple(min(255, int(v * 1.18 + 12)) for v in c)
            p[x, y] = tuple(int(v) for v in c) + (255,)
    d = ImageDraw.Draw(im)
    for (cx, bw, h_, tone) in peaks:  # đỉnh núi dựng đứng kiểu Quế Lâm
        top_y = base - h_
        left = [(cx - bw / 2, base + 30), (cx - bw / 2 + 1, base - h_ * 0.5), (cx - bw * 0.36, base - h_ * 0.88), (cx - 1, top_y), (cx + bw * 0.3, base - h_ * 0.93), (cx + bw / 2 - 1, base - h_ * 0.5), (cx + bw / 2, base + 30)]
        c_l = tuple(int(v * tone) for v in col_top)
        c_r = tuple(int(v * tone * 0.78) for v in col_top)
        d.polygon([(round(x), round(y)) for x, y in left], fill=c_l + (255,))
        d.polygon([(round(cx + bw * 0.08), round(top_y + 2)), (round(cx + bw * 0.3), round(base - h_ * 0.93)), (round(cx + bw / 2 - 1), round(base - h_ * 0.5)), (round(cx + bw / 2), round(base + 30)), (round(cx + bw * 0.1), round(base + 30))], fill=c_r + (255,))
        for k in range(1, 6):  # vân đá ngang
            yy = top_y + k * h_ / 6.5
            d.line([(round(cx - bw * 0.35), round(yy)), (round(cx + bw * 0.4), round(yy + 1))], fill=tuple(int(v * 0.86) for v in c_l) + (255,))
        # thông nhỏ trên đỉnh
        rnd = random.Random(cx)
        for _ in range(3):
            tx = cx + rnd.randint(-int(bw * 0.25), int(bw * 0.2))
            ty = top_y + rnd.randint(1, 5)
            d.line([(tx, ty), (tx, ty - 3)], fill=(30, 40, 60, 255))
            d.polygon([(tx - 2, ty - 1), (tx, ty - 5), (tx + 2, ty - 1)], fill=(36, 70, 80, 255))
    # sương chân núi
    for y in range(int(base) - 4, int(base) + 30):
        t = 1 - abs(y - (base + 10)) / 22.0
        if t > 0:
            a = (0.55 if t > 0.66 else (0.32 if t > 0.33 else 0.14))
            for x in range(W_):
                cur = p[x, y]
                if cur[3]:
                    p[x, y] = tuple(int(cur[i] * (1 - a) + mist_col[i] * a) for i in range(3)) + (255,)
    return im


def roof(d, x, y, w, col=(46, 78, 104), edge=(238, 190, 84)):
    pts = [(x - w / 2 - 5, y - 3), (x - w / 2 - 1, y + 1), (x + w / 2 + 1, y + 1), (x + w / 2 + 5, y - 3), (x + w / 2 - 1, y - 2), (x + w / 4, y - 5), (x - w / 4, y - 5), (x - w / 2 + 1, y - 2)]
    d.polygon([(round(a), round(b)) for a, b in pts], fill=col + (255,))
    d.line([(round(x - w / 2 - 5), round(y - 3)), (round(x - w / 2 - 1), round(y + 1)), (round(x + w / 2 + 1), round(y + 1)), (round(x + w / 2 + 5), round(y - 3))], fill=edge + (255,))
    d.point((round(x - w / 2 - 5), round(y - 4)), fill=edge + (255,)); d.point((round(x + w / 2 + 5), round(y - 4)), fill=edge + (255,))


def pagoda(d, x, base_y, tiers, w):
    y = base_y
    for t in range(tiers):
        tw = w - t * 5
        wall_h = 7
        d.rectangle([round(x - tw / 2 + 1), round(y - wall_h), round(x + tw / 2 - 1), round(y)], fill=(188, 52, 62, 255))
        d.line([(round(x - tw / 2 + 1), round(y - wall_h)), (round(x + tw / 2 - 1), round(y - wall_h))], fill=(120, 28, 44, 255))
        for k in range(-1, 2):
            d.rectangle([round(x + k * tw / 4 - 1), round(y - wall_h + 2), round(x + k * tw / 4 + 1), round(y - 1)], fill=(255, 214, 120, 255) if k == 0 else (64, 28, 52, 255))
        roof(d, x, y - wall_h, tw + 4)
        y -= wall_h + 4
    d.line([(round(x), round(y + 1)), (round(x), round(y - 7))], fill=(240, 196, 90, 255))
    d.ellipse([round(x - 1), round(y - 10), round(x + 1), round(y - 7)], fill=(255, 226, 120, 255))


def hall(d, x, base_y, w):
    d.rectangle([round(x - w / 2), round(base_y - 9), round(x + w / 2), round(base_y)], fill=(204, 64, 70, 255))
    for k in range(-2, 3):
        d.line([(round(x + k * w / 5), round(base_y - 9)), (round(x + k * w / 5), round(base_y))], fill=(110, 26, 44, 255))
    d.rectangle([round(x - 3), round(base_y - 6), round(x + 3), round(base_y)], fill=(255, 214, 120, 255))
    roof(d, x, base_y - 9, w + 4)


def island(d, cx, top_y, w, depth, seed, building=None):
    rnd = random.Random(seed)
    # phần đá treo bên dưới
    pts = [(cx - w / 2, top_y)]
    n = 8
    for k in range(1, n):
        t = k / n
        pts.append((cx - w / 2 + w * t * 0.1 + w * 0.12 * t, top_y + depth * (t ** 0.8) * (0.7 + rnd.random() * 0.3)))
    pts.append((cx + rnd.uniform(-3, 3), top_y + depth))
    for k in range(n - 1, 0, -1):
        t = k / n
        pts.append((cx + w / 2 - w * t * 0.1 - w * 0.12 * t, top_y + depth * (t ** 0.8) * (0.7 + rnd.random() * 0.3)))
    pts.append((cx + w / 2, top_y))
    d.polygon([(round(a), round(b)) for a, b in pts], fill=(96, 82, 120, 255))
    d.polygon([(round(a), round(b)) for a, b in pts[len(pts) // 2:]] + [(round(cx), round(top_y))], fill=(70, 58, 100, 255))
    for _ in range(8):  # vân đá
        yy = top_y + rnd.uniform(3, depth * 0.8)
        d.line([(round(cx - w * 0.3 + rnd.uniform(-4, 4)), round(yy)), (round(cx + w * 0.2 + rnd.uniform(-4, 4)), round(yy + 1))], fill=(54, 44, 82, 255))
    # mặt cỏ
    d.ellipse([round(cx - w / 2 - 1), round(top_y - 5), round(cx + w / 2 + 1), round(top_y + 4)], fill=(88, 170, 120, 255))
    d.ellipse([round(cx - w / 2 + 2), round(top_y - 5), round(cx + w / 2 - 2), round(top_y)], fill=(130, 208, 140, 255))
    # thác nước nhỏ
    wx = cx + w * 0.28
    d.line([(round(wx), round(top_y + 2)), (round(wx), round(top_y + depth * 0.9))], fill=(210, 236, 255, 255))
    d.line([(round(wx + 1), round(top_y + 4)), (round(wx + 1), round(top_y + depth * 0.7))], fill=(150, 196, 240, 255))
    # rễ treo
    for k in range(3):
        rx = cx - w * 0.3 + k * w * 0.25
        d.line([(round(rx), round(top_y + 2)), (round(rx - 1), round(top_y + 8 + k * 2))], fill=(60, 90, 70, 255))
    if building:
        building(d, cx, top_y - 3)


def islands():
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # đảo xa nhỏ (nhạt hơn)
    far = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    fd = ImageDraw.Draw(far)
    island(fd, 34, 92, 34, 16, 3, lambda dd, x, y: (pagoda(dd, x, y, 2, 12)))
    island(fd, 118, 84, 26, 13, 5, lambda dd, x, y: hall(dd, x, y, 14))
    far = Image.blend(far, Image.new("RGBA", (W, H), (210, 150, 190, 0)), 0.0)
    fp = far.load()
    for y in range(H):
        for x in range(W):
            r, g, b, a = fp[x, y]
            if a:
                fp[x, y] = (int(r * 0.55 + 160 * 0.45), int(g * 0.55 + 118 * 0.45), int(b * 0.55 + 170 * 0.45), a)
    im.alpha_composite(far)
    d = ImageDraw.Draw(im)
    # đảo chính: cung điện nhiều tầng bên phải
    def palace(dd, x, y):
        hall(dd, x - 20, y, 18)
        hall(dd, x + 22, y, 16)
        pagoda(dd, x, y, 4, 22)
        for k in (-34, 34):
            dd.line([(x + k, y), (x + k, y - 8)], fill=(80, 54, 70, 255))
            dd.ellipse([x + k - 1, y - 11, x + k + 1, y - 8], fill=(255, 214, 120, 255))
    island(d, 226, 108, 84, 32, 11, palace)
    # đảo trung bên trái: đình nghỉ
    def pavilion(dd, x, y):
        for k in (-7, 7):
            dd.rectangle([x + k - 1, y - 8, x + k, y], fill=(188, 52, 62, 255))
        roof(dd, x, y - 8, 18)
        dd.ellipse([x - 1, y - 14, x + 1, y - 12], fill=(255, 226, 120, 255))
    island(d, 132, 122, 48, 22, 21, pavilion)
    # cầu xích nối hai đảo
    pts = []
    for k in range(0, 41):
        t = k / 40.0
        x = lerp(156, 186, t)
        y = lerp(124, 118, t) + math.sin(t * math.pi) * 4
        pts.append((x, y))
    d.line([(round(a), round(b)) for a, b in pts], fill=(120, 70, 70, 255), width=1)
    for k in range(0, 41, 8):
        a, b = pts[k]
        d.line([(round(a), round(b)), (round(a), round(b) + 3)], fill=(80, 40, 50, 255))
    # đèn lồng phát sáng
    for (lx, ly) in ((196, 104), (256, 104), (114, 117), (150, 117)):
        d.rectangle([lx, ly, lx + 1, ly + 2], fill=(255, 190, 70, 255))
        d.point((lx, ly - 1), fill=(120, 40, 40, 255))
    return im


def cloud_layer(seed, y0, band, puffs, light, shade, w=W, rmin=10, rmax=22, ry_max=5):
    """Mây xếp thành dải dẹt, lặp ngang liền mạch."""
    im = Image.new("RGBA", (w, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    rnd = random.Random(seed)
    for _ in range(puffs):
        cx = rnd.randrange(w)
        cy = y0 + rnd.randint(-band, band)
        rx = rnd.randint(rmin, rmax)
        ry = rnd.randint(3, ry_max)
        for ox in (-w, 0, w):
            x = cx + ox
            d.ellipse([x - rx, cy - ry + 1, x + rx, cy + ry + 1], fill=shade + (255,))
            d.ellipse([x - rx + 1, cy - ry, x + rx - 2, cy + ry - 1], fill=light + (255,))
            d.ellipse([x - rx * 0.55, cy - ry - 2, x + rx * 0.1, cy + ry - 2], fill=light + (255,))
    return im


def fore():
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    DK, MD, LT = (22, 18, 44, 255), (40, 34, 76, 255), (70, 60, 112, 255)
    # vách đá góc dưới trái
    rr = ridge(33, 130, 0.55, 1.0)
    for x in range(0, 130):
        top = int(150 - 28 * (1 - x / 130.0) ** 0.7 - 6 * rr[x])
        d.line([(x, top), (x, H)], fill=MD)
        d.point((x, top), fill=LT)
        if x % 3 == 0:
            d.point((x, top + 2), fill=LT)
    # vách đá góc dưới phải
    rr2 = ridge(44, 120, 0.55, 1.0)
    for i in range(0, 120):
        x = W - 1 - i
        top = int(156 - 22 * (1 - i / 120.0) ** 0.7 - 5 * rr2[i])
        d.line([(x, top), (x, H)], fill=MD)
        d.point((x, top), fill=LT)
    for y in range(160, H):
        t = (y - 160) / 20.0
        d.line([(0, y), (W, y)], fill=(int(40 - 18 * t), int(34 - 16 * t), int(76 - 32 * t), 255 if y > 168 else 0))
    # cây thông tiền cảnh (trái)
    def pine(x, y, h, w):
        d.line([(x, y), (x, y - h)], fill=DK, width=2)
        for k in range(0, 5):
            yy = y - h * 0.25 - k * h * 0.17
            ww = w * (1 - k * 0.16)
            d.polygon([(round(x - ww), round(yy + 4)), (round(x), round(yy - 5)), (round(x + ww), round(yy + 4))], fill=(26, 40, 62, 255))
            d.line([(round(x - ww), round(yy + 4)), (round(x), round(yy - 5))], fill=(60, 96, 100, 255))
    pine(24, 150, 70, 20)
    pine(54, 156, 44, 14)
    # cành thông treo góc trên trái
    for k in range(0, 5):
        d.line([(0, 6 + k * 3), (30 + k * 8, 14 + k * 4 + (k % 2) * 3)], fill=(22, 36, 52, 255), width=2)
        for j in range(0, 6):
            bx = 8 + j * 6 + k * 2
            by = 8 + k * 3 + j * 2
            d.polygon([(bx - 4, by), (bx, by + 7), (bx + 4, by)], fill=(26, 52, 62, 255))
    # đèn đá + cổng bài phường bên phải
    gx = 282
    for k in (-14, 14):
        d.rectangle([gx + k - 2, 120, gx + k + 2, 158], fill=(150, 40, 54, 255))
        d.line([(gx + k - 2, 120), (gx + k - 2, 158)], fill=(214, 84, 84, 255))
    d.rectangle([gx - 20, 118, gx + 20, 123], fill=(60, 36, 60, 255))
    roof(d, gx, 118, 34, (36, 44, 76), (238, 190, 84))
    d.rectangle([gx - 12, 128, gx + 12, 131], fill=(120, 30, 46, 255))
    for k in (-8, 0, 8):
        d.rectangle([gx + k - 1, 132, gx + k + 1, 137], fill=(255, 196, 80, 255))
    return im


def fog():
    im = Image.new("RGBA", (W, 70), (0, 0, 0, 0))
    p = im.load()
    for y in range(70):
        a = (y / 70.0) ** 1.6
        for x in range(W):
            if BAYER[y % 4][x % 4] / 16.0 < a * 0.9:
                p[x, y] = (255, 232, 226, 150)
    return im


def generate_all(out):
    os.makedirs(out, exist_ok=True)
    sky().save(os.path.join(out, "sky.png"))
    mountain_layer(5, 114, 18, (166, 120, 184), (230, 168, 190), (255, 224, 214), peaks=((14, 12, 34, 1.0), (176, 10, 40, 0.96), (304, 12, 36, 0.98))).save(os.path.join(out, "far.png"))
    islands().save(os.path.join(out, "islands.png"))
    mountain_layer(17, 142, 20, (92, 68, 138), (150, 108, 168), (240, 196, 206), peaks=((204, 12, 40, 0.97), (62, 14, 44, 1.0), (300, 16, 50, 1.0))).save(os.path.join(out, "mid.png"))
    cloud_layer(3, 150, 6, 9, (255, 240, 234), (232, 176, 196), rmin=16, rmax=34, ry_max=6).save(os.path.join(out, "clouds_a.png"))
    cloud_layer(9, 96, 20, 7, (255, 246, 240), (236, 186, 206), rmin=8, rmax=18, ry_max=3).save(os.path.join(out, "clouds_b.png"))
    cloud_layer(21, 128, 8, 6, (255, 238, 232), (226, 168, 192), rmin=10, rmax=22, ry_max=4).save(os.path.join(out, "clouds_c.png"))
    fore().save(os.path.join(out, "fore.png"))
    print("Đã sinh nền menu tiên giới (7 lớp)")


if __name__ == "__main__":
    generate_all(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "menu"))
