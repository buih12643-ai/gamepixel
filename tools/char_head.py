"""Vẽ KHUÔN MẶT, MẮT, TÓC (trước/sau) và PHỤ KIỆN, gắn theo vị trí đầu/thân của bộ xương."""
from pixel_kit import *
from char_pose import *

SKINT = (S_BASE, S_HI, S_SH, S_DK)
HAIRT = (G_MD, G_HI, G_SH, G_DK)

# (cw: nửa rộng sọ, jw: nửa rộng hàm, chw: nửa rộng cằm, chin: độ sâu cằm, brow: độ dày mày)
FACE = {
    "male": [(6.5, 5.8, 3.0, 7.5, 1), (7.0, 6.6, 4.6, 7.0, 1), (7.0, 6.9, 5.6, 7.5, 2), (6.0, 5.0, 2.6, 7.5, 1), (6.6, 6.2, 3.8, 7.5, 1)],
    "female": [(6.0, 5.0, 2.0, 7.0, 0), (6.6, 6.2, 3.4, 6.8, 0), (6.0, 5.6, 3.0, 7.0, 1), (5.7, 4.6, 1.8, 7.2, 0), (6.0, 5.2, 2.4, 7.0, 0)],
}


def head_c(view, pose):
    x, y = proj(view, pose.j["head"])
    return round(x), round(y)


def draw_face(g, style, view, pose):
    img = new()
    male = g == "male"
    cw, jw, chw, chin, brow = FACE[g][style]
    hx, hy = head_c(view, pose)
    if view in ("down", "up"):
        sk = union(ell(hx - cw, hy - 8, hx + cw, hy + 2.5),
                   poly([(hx - cw, hy - 2), (hx + cw, hy - 2), (hx + jw, hy + 4), (hx + chw, hy + chin), (hx - chw, hy + chin), (hx - jw, hy + 4)]))
        shape(img, sk, *SKINT)
        # tai
        for sx in (-1, 1):
            px(img, hx + sx * (cw + 0.5), hy + 1, G_LT)
            px(img, hx + sx * (cw + 0.5), hy + 2, G_SH)
        if view == "up":
            return img
        # lông mày
        for sx in (-1, 1):
            for i in range(0, 4):
                bx = hx + sx * (2 + i) if True else 0
                by = hy - 2 + (0 if male else (1 if i == 3 else 0))
                px(img, bx, by, BROW_M)
                if brow == 2:
                    px(img, bx, by - 1, BROW_M)
            if male and style in (3, 4):
                px(img, hx + sx * 6, hy - 1, BROW_M)
        # mũi
        px(img, hx, hy + 3, G_SH)
        if male:
            px(img, hx, hy + 4, G_SH)
            px(img, hx - 1, hy + 4, G_DK)
        # miệng
        if male:
            for i in (-1, 0, 1):
                px(img, hx + i, hy + 6, LIP_M)
            if style == 4:
                px(img, hx - 2, hy + 6, G_SH)
        else:
            px(img, hx - 1, hy + 6, LIP_F)
            px(img, hx, hy + 6, LIP_F)
            px(img, hx + 1, hy + 6, LIP_F)
            px(img, hx, hy + 7, (226, 130, 138, 255)) if chin >= 7 else None
        # má hồng
        if not male or style == 1:
            px(img, hx - 5, hy + 4, BLUSH)
            px(img, hx + 5, hy + 4, BLUSH)
        # bóng dưới cằm
        for x in range(int(hx - chw + 1), int(hx + chw)):
            px(img, x, hy + chin - 0.01 if False else hy + int(chin), G_SH)
    else:  # profile trái
        top = ell(hx - 7, hy - 8, hx + 6.5, hy + 3)
        face = poly([(hx - 6.5, hy - 3), (hx - 7.5, hy + 0), (hx - (8.5 if male else 7.8), hy + 3), (hx - 6.2, hy + 4), (hx - (6.2 if male else 5.2), hy + 7.5),
                     (hx + 2, hy + chin), (hx + 5.5, hy + 4), (hx + 6.5, hy)])
        shape(img, union(top, face), *SKINT)
        px(img, hx + 1.5, hy + 2, G_LT); px(img, hx + 1.5, hy + 3, G_SH); px(img, hx + 2.5, hy + 2, G_SH)
        for i in range(0, 4):
            px(img, hx - 6 + i, hy - 2, BROW_M)
        px(img, hx - (8 if male else 7.2), hy + 3, G_HI)
        for i in range(0, 2 + (1 if male else 0)):
            px(img, hx - 6 + i, hy + 6, LIP_M if male else LIP_F)
        if not male:
            px(img, hx - 4, hy + 4, BLUSH)
    return img


# 4x3: o=mi/viền, w=lòng trắng, i=mống mắt (tô màu), h=điểm sáng, d=đồng tử
EYES = [
    ["oooo", "whiw", "wiiw"],      # 0 tiêu chuẩn
    ["..oo", "oiih", "wiiw"],      # 1 phượng nhãn (đuôi mắt hếch lên)
    ["oooo", "hiih", "wiiw"],      # 2 linh động (mắt tròn long lanh, hai điểm sáng)
    ["oooo", "wiiw", ".ii."],      # 3 ôn nhu (mắt cụp hiền)
    ["ooo.", "wiid", "wiiw"],      # 4 kiếm mi (sắc, hẹp)
    ["oooo", "oiio", "...."],      # 5 tĩnh tọa (mắt khép nhẹ)
]
_EC = {"o": (44, 30, 56, 255), "w": SCLERA, "i": (214, 214, 216, 255), "h": (255, 255, 236, 255), "d": (22, 14, 36, 255)}


def draw_eyes(g, style, view, pose):
    img = new()
    if view == "up":
        return img
    hx, hy = head_c(view, pose)
    male = g == "male"
    pat = EYES[style]
    ey = hy + 1
    def put(ox, oy, mir):
        for r, row in enumerate(pat):
            for c, ch in enumerate(row):
                if ch == ".":
                    continue
                cc = (3 - c) if mir else c
                col = _EC[ch]
                if ch == "h" and mir:
                    col = _EC["i"]
                px(img, ox + cc, oy + r, col)
    if view == "down":
        put(hx - 5.4, ey, False)
        put(hx + 1.4, ey, True)
        if not male:
            px(img, hx - 6, ey, _EC["o"]); px(img, hx + 6, ey, _EC["o"])
            px(img, hx - 6, ey - 1, _EC["o"]); px(img, hx + 6, ey - 1, _EC["o"])
    else:
        put(hx - 5.4, ey, False)
        if not male:
            px(img, hx - 2, ey - 1, _EC["o"])
    return img


# ------------------------------------------------------------------ TÓC
# cap/bangs/back/side/bun/tail/braid/hat/band theo kiểu
HAIR = {
    "male": [
        dict(bangs="none", back=22, side=4, bun=("top", 0, 4.0), guan=True),
        dict(bangs="swept", back=0, side=3, tail=16, band=True),
        dict(bangs="swept", back=13, side=9),
        dict(hat=True, back=6, side=0, ribbon=True),
        dict(bangs="part", back=20, side=15, bun=("side", -4, 3.4)),
        dict(bangs="straight", back=0, side=0, band=True, short=True),
        dict(bangs="straight", back=0, side=3, bun2=(6.5, 3.0)),
        dict(bangs="part", back=26, side=12),
    ],
    "female": [
        dict(bangs="part", back=24, side=14, bun=("top", 0, 4.2), pin=True),
        dict(bangs="straight", back=20, side=10, bun2=(6.0, 3.6)),
        dict(bangs="swept", back=26, side=12, flower=True),
        dict(bangs="none", back=0, side=6, bun=("top", 0, 3.2), tail=18),
        dict(bangs="part", back=14, side=4, braid=20),
        dict(bangs="part", back=3, side=9, bun=("nape", 0, 3.6)),
        dict(bangs="part", back=18, side=10, crest=True),
        dict(bangs="straight", back=9, side=5, bob=True),
    ],
}


def _cap_pts_down(hx, hy, bangs):
    top = [(hx - 7.5, hy - 1), (hx - 7.8, hy - 5), (hx - 5.5, hy - 8.5), (hx, hy - 10), (hx + 5.5, hy - 8.5), (hx + 7.8, hy - 5), (hx + 7.5, hy - 1)]
    if bangs == "none":
        low = [(hx + 6.2, hy - 4), (hx + 3, hy - 6.5), (hx, hy - 6), (hx - 3, hy - 6.5), (hx - 6.2, hy - 4)]
    elif bangs == "part":
        low = [(hx + 6.8, hy - 1.5), (hx + 4, hy - 3.2), (hx + 1.2, hy - 5.2), (hx, hy - 6), (hx - 1.2, hy - 5.2), (hx - 4, hy - 3.2), (hx - 6.8, hy - 1.5)]
    elif bangs == "swept":
        low = [(hx + 6.8, hy - 1.5), (hx + 3, hy - 3.2), (hx - 1.5, hy - 2.2), (hx - 4.5, hy - 1.2), (hx - 6.8, hy - 0.5)]
    else:  # straight
        low = [(hx + 6.8, hy - 1.5), (hx + 6, hy - 2.5), (hx + 3, hy - 2.8), (hx - 3, hy - 2.8), (hx - 6, hy - 2.5), (hx - 6.8, hy - 1.5)]
    return top + low


def draw_hair(g, style, view, pose, part):
    """part = 'front' hoặc 'back' (phần nằm sau thân)."""
    img = new()
    r = HAIR[g][style]
    hx, hy = head_c(view, pose)
    sx = round(pose.sway)
    ch_y = pose.j["chest"][1]
    back = r.get("back", 0)
    side = r.get("side", 0)

    def S(fn, tn=HAIRT):
        shape(img, fn, *tn)

    # ------------------------------------------------------------ MẶT TRƯỚC
    if view == "down":
        if part == "back":
            if back > 0 and not r.get("bob"):
                w = 8.6 if back < 15 else 9.6
                S(poly([(hx - 7, hy - 4), (hx + 7, hy - 4), (hx + w + sx * 0.5, hy + back), (hx - w + sx * 0.5, hy + back)]))
            if r.get("bob"):
                S(poly([(hx - 7.5, hy - 4), (hx + 7.5, hy - 4), (hx + 8.5, hy + 8), (hx - 8.5, hy + 8)]))
            if r.get("tail"):
                S(poly([(hx - 2, hy - 7), (hx + 2, hy - 7), (hx + 3 + sx, hy + r["tail"] - 4), (hx - 3 + sx, hy + r["tail"] - 4)]))
            return img
        if r.get("hat"):
            S(union(rect(hx - 7, hy - 9, hx + 7, hy - 3), poly([(hx - 7, hy - 9), (hx - 5, hy - 12), (hx + 5, hy - 12), (hx + 7, hy - 9)])))
            for x in range(-7, 8):
                px(img, hx + x, hy - 3, GOLD)
            px(img, hx, hy - 3, JADE)
            return img
        S(poly(_cap_pts_down(hx, hy, r.get("bangs", "none"))))
        # sợi tóc
        for k in (-4, -1, 2, 5):
            px(img, hx + k, hy - 7 + (abs(k) // 3), G_HI)
        if r.get("short"):
            pass
        if side:
            for s_ in (-1, 1):
                S(rect(hx + s_ * 7 - 1 + (0 if s_ > 0 else 0), hy - 2, hx + s_ * 7 + 0.4, hy + min(side, 18)), HAIRT)
        if r.get("bun"):
            kind, ox, rad = r["bun"]
            if kind == "top":
                S(ell(hx - rad + ox, hy - 10 - rad * 1.6, hx + rad + ox, hy - 9.5))
            elif kind == "side":
                S(ell(hx - rad + ox - 2, hy - 11 - rad, hx + rad + ox - 2, hy - 11 + rad))
        if r.get("bun2"):
            ox, rad = r["bun2"]
            for s_ in (-1, 1):
                S(ell(hx + s_ * ox - rad, hy - 10 - rad, hx + s_ * ox + rad, hy - 10 + rad))
        if r.get("crest"):
            for s_ in (-1, 1):
                S(poly([(hx + s_ * 1, hy - 9), (hx + s_ * 7, hy - 16), (hx + s_ * 9, hy - 12), (hx + s_ * 5, hy - 8)]))
            px(img, hx, hy - 10, GOLD)
        if r.get("tail"):
            S(ell(hx - 2.5, hy - 12, hx + 2.5, hy - 8))
        if r.get("braid"):
            L = r["braid"]
            S(capsule((hx - 7, hy), (hx - 8 + sx * 0.5, hy + L), 3.4, 2.6))
            for k in range(2, L, 3):
                px(img, hx - 8 + sx * 0.5, hy + k, G_SH)
            px(img, hx - 8 + sx * 0.5, hy + L, RED_F)
        if r.get("guan"):
            for x in range(-2, 3):
                px(img, hx + x, hy - 10, GOLD)
            px(img, hx, hy - 11, GOLD_L)
            for y_ in range(-1, 2):
                px(img, hx, hy - 12 - 0 + y_ * 0, GOLD) if False else None
        if r.get("pin"):
            px(img, hx + 2, hy - 12, GOLD); px(img, hx + 3, hy - 13, GOLD_L); px(img, hx + 1, hy - 11, GOLD_D)
        if r.get("flower"):
            for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
                px(img, hx - 5 + dx, hy - 5 + dy, (255, 160, 190, 255))
            px(img, hx - 5, hy - 5, GOLD)
        if r.get("band"):
            for x in range(-7, 8):
                px(img, hx + x, hy - 3.5 if False else hy - 4, RED_F if g == "male" else WHITE_F)
        return img

    if view == "left":
        if part == "back":
            if back > 0:
                S(poly([(hx + 0.5, hy - 5), (hx + 8, hy - 4), (hx + 8.5 + sx * 0.5, hy + back), (hx + 1 + sx * 0.5, hy + back)]))
            if r.get("tail"):
                S(poly([(hx + 4, hy - 9), (hx + 9, hy - 6), (hx + 10 + sx, hy + r["tail"] - 4), (hx + 5 + sx, hy + r["tail"] - 6)]))
            if r.get("ribbon"):
                S(poly([(hx + 5, hy - 6), (hx + 8, hy - 6), (hx + 10 + sx, hy + 10), (hx + 7 + sx, hy + 10)]))
            if r.get("bun") and r["bun"][0] == "nape":
                S(ell(hx + 3, hy + 2, hx + 9, hy + 8))
            return img
        if r.get("hat"):
            S(union(rect(hx - 6, hy - 9, hx + 7.5, hy - 2), poly([(hx - 6, hy - 9), (hx - 4, hy - 12), (hx + 5, hy - 12), (hx + 7.5, hy - 9)])))
            for x in range(-6, 8):
                px(img, hx + x, hy - 3, GOLD)
            return img
        cap = [(hx - 6.5, hy - 2), (hx - 6.5, hy - 5), (hx - 4, hy - 8.5), (hx + 1, hy - 10), (hx + 6, hy - 8), (hx + 8.5, hy - 3), (hx + 8.5, hy + 3), (hx + 6.5, hy + 6),
               (hx + 3.5, hy + 3), (hx + 3, hy - 1), (hx - 1, hy - 3.5), (hx - 4, hy - 2.5)]
        if r.get("bangs") == "none":
            cap = [(hx - 5.5, hy - 5), (hx - 4, hy - 8.5), (hx + 1, hy - 10), (hx + 6, hy - 8), (hx + 8.5, hy - 3), (hx + 8.5, hy + 3), (hx + 6.5, hy + 6), (hx + 3.5, hy + 3), (hx + 2.5, hy - 2.5), (hx - 3, hy - 4.5)]
        S(poly(cap))
        for k in (-2, 1, 4):
            px(img, hx + k, hy - 8 + abs(k) // 3, G_HI)
        if side:
            S(rect(hx - 4, hy - 3, hx - 2.4, hy + min(side, 18) - 2))
        if r.get("bun"):
            kind, ox, rad = r["bun"]
            if kind == "top":
                S(ell(hx - rad + 1, hy - 10 - rad * 1.6, hx + rad + 1, hy - 9.5))
            elif kind == "side":
                S(ell(hx - rad - 1, hy - 11 - rad, hx + rad - 1, hy - 11 + rad))
        if r.get("bun2"):
            S(ell(hx + 1 - 3, hy - 13, hx + 1 + 3, hy - 7))
        if r.get("crest"):
            S(poly([(hx, hy - 9), (hx + 6, hy - 16), (hx + 8, hy - 12), (hx + 4, hy - 8)]))
            px(img, hx + 1, hy - 10, GOLD)
        if r.get("tail"):
            S(ell(hx + 1, hy - 12, hx + 6, hy - 8))
        if r.get("braid"):
            L = r["braid"]
            S(capsule((hx + 0.5, hy + 2), (hx - 0.5 + sx * 0.5, hy + L), 3.2, 2.4))
        if r.get("guan"):
            for x in range(-1, 4):
                px(img, hx + x, hy - 10, GOLD)
            px(img, hx + 1, hy - 11, GOLD_L)
        if r.get("pin"):
            px(img, hx + 2, hy - 12, GOLD); px(img, hx + 3, hy - 13, GOLD_L)
        if r.get("flower"):
            for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
                px(img, hx + 2 + dx, hy - 5 + dy, (255, 160, 190, 255))
        if r.get("band"):
            for x in range(-6, 9):
                px(img, hx + x, hy - 4, RED_F if g == "male" else WHITE_F)
        return img

    # ------------------------------------------------------------ SAU LƯNG (up)
    if part == "back":
        return img
    S(ell(hx - 8, hy - 10, hx + 8, hy + 4))
    if r.get("hat"):
        S(union(rect(hx - 7, hy - 9, hx + 7, hy - 2), poly([(hx - 7, hy - 9), (hx - 5, hy - 12), (hx + 5, hy - 12), (hx + 7, hy - 9)])))
        for x in range(-7, 8):
            px(img, hx + x, hy - 3, GOLD)
        for s_ in (-1, 1):
            S(poly([(hx + s_ * 1, hy - 2), (hx + s_ * 4 + sx, hy - 2), (hx + s_ * 5 + sx, hy + 11), (hx + s_ * 2 + sx, hy + 11)]))
        return img
    L = back if back > 0 else 5
    if r.get("bob"):
        L = 9
    w = 8.6 if L < 15 else 9.4
    S(poly([(hx - 7.8, hy - 2), (hx + 7.8, hy - 2), (hx + w + sx * 0.5, hy + L), (hx - w + sx * 0.5, hy + L)]))
    for k in (-4, 0, 4):
        line(img, (hx + k, hy + 1), (hx + k * 1.3 + sx * 0.5, hy + L - 2), G_SH)
    if r.get("tail"):
        S(capsule((hx, hy - 9), (hx + sx, hy + r["tail"]), 4.6, 3.0))
        for k in range(0, r["tail"], 4):
            px(img, hx + sx * 0.3, hy - 6 + k, G_HI)
    if r.get("bun"):
        kind, ox, rad = r["bun"]
        if kind == "top":
            S(ell(hx - rad + ox, hy - 10 - rad * 1.6, hx + rad + ox, hy - 9.5))
        elif kind == "side":
            S(ell(hx - rad + ox - 2, hy - 11 - rad, hx + rad + ox - 2, hy - 11 + rad))
        elif kind == "nape":
            S(ell(hx - rad, hy + 1, hx + rad, hy + 1 + rad * 1.6))
    if r.get("bun2"):
        ox, rad = r["bun2"]
        for s_ in (-1, 1):
            S(ell(hx + s_ * ox - rad, hy - 10 - rad, hx + s_ * ox + rad, hy - 10 + rad))
    if r.get("crest"):
        for s_ in (-1, 1):
            S(poly([(hx + s_ * 1, hy - 9), (hx + s_ * 7, hy - 16), (hx + s_ * 9, hy - 12), (hx + s_ * 5, hy - 8)]))
    if r.get("braid"):
        S(capsule((hx - 7, hy + 2), (hx - 8 + sx * 0.5, hy + r["braid"]), 3.4, 2.6))
    if r.get("guan"):
        for x in range(-2, 3):
            px(img, hx + x, hy - 10, GOLD)
    if r.get("band"):
        for x in range(-8, 9):
            px(img, hx + x, hy - 4, RED_F if g == "male" else WHITE_F)
    if r.get("pin"):
        px(img, hx + 2, hy - 12, GOLD)
    return img


# ------------------------------------------------------------------ PHỤ KIỆN
def draw_acc(acc, view, pose, part):
    """acc: 0 không, 1 kiếm sau lưng, 2 ngọc bội & trâm vàng, 3 hồ lô linh tửu. part: 'back' | 'front'."""
    img = new()
    if acc == 0:
        return img
    j = pose.j
    cx, cy = proj(view, j["chest"])
    px_, py_ = proj(view, j["pelvis"])
    seated = pose.t > 0.85
    if acc == 1:
        # kiếm đeo chéo sau lưng: chuôi nhô qua vai phải, vỏ chéo xuống hông trái
        if view in ("down", "left", "right"):
            if part != "back":
                return img
        else:
            if part != "front":
                return img
        ox = cx
        if view in ("down", "up"):
            sgn = 1 if view == "down" else -1
            a = (ox - 6 * sgn, cy - 6)
            b = (ox + 7 * sgn, py_ + (3 if not seated else 4))
            line_w = capsule(a, b, 2.6)
            shape(img, line_w, SHEATH, SHEATH_H, SHEATH, SHEATH)
            hilt = capsule((ox - 6 * sgn, cy - 6), (ox - 8 * sgn, cy - 11), 2.2)
            shape(img, hilt, GOLD_D, GOLD, GOLD_D, GOLD_D)
            px(img, ox - 8 * sgn, cy - 12, GOLD_L)
            px(img, ox - 5 * sgn, cy - 5, GOLD)
            px(img, ox - 7 * sgn, cy - 6, GOLD)
        else:
            a = (ox + 3.5, cy - 7)
            b = (ox + 4.0, py_ + 3)
            shape(img, capsule(a, b, 2.6), SHEATH, SHEATH_H, SHEATH, SHEATH)
            shape(img, capsule(a, (a[0] + 0.6, a[1] - 5), 2.2), GOLD_D, GOLD, GOLD_D, GOLD_D)
        return img
    if acc == 2:
        if part == "front":
            if view == "down":
                wy = cy + (py_ - cy) * 0.62
                px(img, cx + 5, wy + 3, GOLD); px(img, cx + 5, wy + 4, JADE); px(img, cx + 5, wy + 5, JADE_D)
                px(img, cx + 4, wy + 4.5, JADE); px(img, cx + 6, wy + 4.5, JADE)
                px(img, cx + 5, wy + 6, WHITE_F)
            elif view == "left":
                wy = cy + (py_ - cy) * 0.62
                px(img, cx - 3, wy + 3, GOLD); px(img, cx - 3, wy + 4, JADE); px(img, cx - 3, wy + 5, JADE_D)
            # trâm vàng cài tóc
            hx, hy = head_c(view, pose)
            if view != "up":
                px(img, hx + (3 if view == "down" else 1), hy - 9, GOLD)
                px(img, hx + (4 if view == "down" else 2), hy - 10, GOLD_L)
                px(img, hx + (3 if view == "down" else 1), hy - 8, GOLD_D)
        return img
    if acc == 3:
        if part == "front":
            if seated:
                gx, gy = (cx + 17, 54) if view == "down" else ((cx - 15, 55) if view == "left" else (cx - 17, 54))
                if view == "up":
                    gx = cx + 17
                shape(img, union(ell(gx - 3, gy - 1, gx + 3, gy + 5), ell(gx - 2, gy - 4, gx + 2, gy)), GOLD_D, GOLD, GOLD_D, GOLD_D)
                px(img, gx, gy - 5, RED_F)
            else:
                wy = cy + (py_ - cy) * 0.62
                gx = cx + (7 if view == "down" else (-1 if view == "left" else 0)) * (1 if view != "up" else -1)
                if view == "up":
                    return img
                shape(img, union(ell(gx - 2.5, wy + 3, gx + 2.5, wy + 9), ell(gx - 1.5, wy + 1, gx + 1.5, wy + 4)), GOLD_D, GOLD, GOLD_D, GOLD_D)
                px(img, gx, wy, RED_F)
                px(img, gx, wy + 1, RED_F)
        return img
    return img
