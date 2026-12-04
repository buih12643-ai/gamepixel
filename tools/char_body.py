"""Vẽ lớp THÂN THỂ và lớp TRANG PHỤC từ bộ xương 3D (4 hướng, mọi tư thế)."""
from pixel_kit import *
from char_pose import *

SKIN = (S_BASE, S_HI, S_SH, S_DK)


def _P(view, pose, k):
    return proj(view, pose.j[k])


def _D(view, pose, k):
    return depth(view, pose.j[k])


def _torso_pts(view, pose, grow=0.0, hem_extra=0.0):
    j, male = pose.j, pose.male
    cy, py = j["chest"][1], j["pelvis"][1]
    wy = cy + (py - cy) * 0.62
    if view in ("down", "up"):
        sgn = 1 if view == "down" else -1
        sw = (9.0 if male else 7.2) + grow
        ww = (7.0 if male else 5.0) + grow
        hw = (7.2 if male else 7.0) + grow
        pts = [(-sw, cy), (sw, cy), (ww, wy), (hw, py + 1 + hem_extra), (-hw, py + 1 + hem_extra), (-ww, wy)]
        return [(CX + x * sgn, y) for x, y in pts]
    zc = j["chest"][2]
    zp = j["pelvis"][2]
    zw = zc + (zp - zc) * 0.62
    fr = (4.0 if male else 4.4) + grow
    bk = 3.6 + grow
    pts = [(zc + fr, cy), (zc - bk, cy), (zw - bk + 0.6, wy), (zp - bk - 0.4, py + 1 + hem_extra), (zp + bk + 0.4, py + 1 + hem_extra), (zw + fr - 1.0, wy)]
    return [(CX - z, y) for z, y in pts]


def _shoe(view, pose, side, img):
    k = "an_" + side
    a = pose.j[k]
    x, y = proj(view, a)
    seated = pose.t > 0.85
    if view in ("down", "up"):
        shape(img, rect(x - 2.5, y + 0.5, x + 2.5, y + 2.5), BOOT, BOOT_H, BOOT)
    else:
        shape(img, poly([(x + 2.5, y - 0.5), (x - 4.5, y + 0.5), (x - 5, y + 2.5), (x + 2.5, y + 2.5)]), BOOT, BOOT_H, BOOT)


def draw_body(g, view, pose):
    img = new()
    j, male = pose.j, pose.male
    thigh_w, shin_w = (6.2, 4.6) if male else (5.4, 4.0)
    arm_w, fore_w = (4.2, 3.4) if male else (3.4, 2.8)
    parts = []

    def add(d, fn, tones=SKIN):
        parts.append((d, fn, tones))

    for s in ("l", "r"):
        add(_D(view, pose, "an_" + s) - 0.2, lambda d_, s=s: None, None)  # placeholder giữ thứ tự ổn định
    parts.clear()
    # chân
    for s in ("l", "r"):
        hip, kn, an = _P(view, pose, "hip_" + s), _P(view, pose, "kn_" + s), _P(view, pose, "an_" + s)
        dd = (_D(view, pose, "kn_" + s) + _D(view, pose, "an_" + s)) / 2.0
        add(dd - 1.0, union(capsule(hip, kn, thigh_w, thigh_w - 0.8), capsule(kn, an, shin_w, shin_w - 0.8)))
        parts.append((dd - 0.9, ("shoe", s), None))
    # thân (trần: dùng làm nền dưới áo)
    tp = _torso_pts(view, pose)
    parts.append((-0.5, poly(tp), SKIN))
    # cổ
    nk, ch = _P(view, pose, "neck"), _P(view, pose, "chest")
    parts.append((-0.4, capsule((nk[0], nk[1] - 1), (ch[0], ch[1] + 1.5), 4.6 if male else 3.4), SKIN))
    # tay
    for s in ("l", "r"):
        sh, el, ha = _P(view, pose, "sh_" + s), _P(view, pose, "el_" + s), _P(view, pose, "ha_" + s)
        dd = (_D(view, pose, "el_" + s) + _D(view, pose, "ha_" + s)) / 2.0
        parts.append((dd, union(capsule(sh, el, arm_w, arm_w - 0.4), capsule(el, ha, fore_w, fore_w - 0.4)), SKIN))
        parts.append((dd + 0.05, ellipse_hand(ha, male), SKIN))
    parts.sort(key=lambda t: t[0])
    for d, fn, tones in parts:
        if isinstance(fn, tuple):
            _shoe(view, pose, fn[1], img)
        else:
            shape(img, fn, *tones)
    return img


def ellipse_hand(ha, male):
    r = 2.0 if male else 1.7
    return ell(ha[0] - r, ha[1] - r, ha[0] + r, ha[1] + r + 0.6)


# ============================================================ TRANG PHỤC
def _skirt_pts(view, pose, style_w):
    """8 điểm: TL, TR, Rk, Ro, Rf, Lf, Lo, Lk. Nội suy giữa đứng (t=0) và ngồi (t=1)."""
    t = ease(pose.t) if pose.t < 1 else 1.0
    py = pose.j["pelvis"][1]
    male = pose.male
    top = py - 2.5
    hem = 55.5 + pose.hem * 0.0
    sw = style_w
    if view in ("down", "up"):
        st = [(-6.8, top), (6.8, top), (7.2 + sw * 0.4, 46), (7.8 + sw, hem - 3), (8.2 + sw, hem + 0.5), (-8.2 - sw, hem + 0.5), (-7.8 - sw, hem - 3), (-7.2 - sw * 0.4, 46)]
        kx = 14.5 if male else 13.0
        se = [(-7.4, top), (7.4, top), (kx - 0.5, 50.8), (kx + 3.8 + sw * 0.5, 55.5), (kx + 5.0 + sw * 0.5, 59.4), (-kx - 5.0 - sw * 0.5, 59.4), (-kx - 3.8 - sw * 0.5, 55.5), (-kx + 0.5, 50.8)]
        out = [(lerp(a[0], b[0], t), lerp(a[1], b[1], t)) for a, b in zip(st, se)]
        hm = pose.hem * (1.0 - t)
        for i_, dy_ in ((3, 1), (4, 1)):
            out[i_] = (out[i_][0], out[i_][1] - max(0.0, hm) * 1.2)
        for i_ in (5, 6):
            out[i_] = (out[i_][0], out[i_][1] - max(0.0, -hm) * 1.2)
        sgn = 1 if view == "down" else -1
        return [(CX + x * sgn, y) for x, y in out]
    st = [(-4.6, top), (4.6, top), (5.0 + sw * 0.3, 46), (5.6 + sw * 0.6, hem - 3), (6.0 + sw * 0.6, hem + 0.5), (-5.2 - sw * 0.3, hem + 0.5), (-5.0 - sw * 0.3, hem - 3), (-4.6, 46)]
    se = [(-4.6, top), (5.4, top), (11.5, 51.0), (15.5 + sw * 0.4, 55.5), (16.0 + sw * 0.4, 59.4), (-6.0, 59.4), (-6.0, 56.5), (-5.4, 52.5)]
    out = [(lerp(a[0], b[0], t), lerp(a[1], b[1], t)) for a, b in zip(st, se)]
    hm = pose.hem * (1.0 - t)
    out[3] = (out[3][0] + hm * 1.6, out[3][1]); out[4] = (out[4][0] + hm * 1.6, out[4][1])
    out[5] = (out[5][0] + hm * 1.0, out[5][1]); out[6] = (out[6][0] + hm * 1.0, out[6][1])
    zc = pose.j["pelvis"][2]
    # trong hệ chiếu trái: x màn hình = CX - z ; điểm 'x' của st/se ở trên là z
    return [(CX - (z + zc), y) for z, y in out]


def _hem_scallop(img, pts, y_base, col):
    pass


def draw_outfit(g, style, view, pose):
    img = new()
    j, male = pose.j, pose.male
    arm_w = 5.2 if male else 4.6
    # ---------------- cấu hình theo kiểu
    long_robe = style in (0, 1) if male else style in (0, 1)
    spec = {
        ("male", 0): dict(skirt=2.0, sleeve=1.0, collar="cross", sash=True, trim=GOLD),
        ("male", 1): dict(skirt=3.2, sleeve=1.6, collar="open", sash=True, trim=GOLD),
        ("male", 2): dict(skirt=0.0, sleeve=0.2, collar="round", sash=False, trim=GOLD_D),
        ("female", 0): dict(skirt=3.0, sleeve=1.2, collar="cross", sash=True, trim=GOLD),
        ("female", 1): dict(skirt=4.2, sleeve=1.8, collar="shawl", sash=True, trim=GOLD),
        ("female", 2): dict(skirt=1.6, sleeve=0.2, collar="round", sash=False, trim=GOLD_D),
    }[(g, style)]
    tones = (G_LT, G_HI, G_SH, G_DK)
    tones_skirt = (G_MD, G_LT, G_SH, G_DK)
    cy, py = j["chest"][1], j["pelvis"][1]
    parts = []

    # --- váy / quần
    if style == 2:
        thigh_w, shin_w = (6.8, 5.2) if male else (5.8, 4.6)
        for s in ("l", "r"):
            hip, kn, an = _P(view, pose, "hip_" + s), _P(view, pose, "kn_" + s), _P(view, pose, "an_" + s)
            an2 = (an[0], an[1] - (0.0 if pose.t > 0.85 else 2.5))
            dd = (_D(view, pose, "kn_" + s) + _D(view, pose, "an_" + s)) / 2.0 - 0.8
            parts.append((dd, union(capsule(hip, kn, thigh_w, thigh_w - 0.6), capsule(kn, an2, shin_w, shin_w - 0.5)), tones))
            # quấn ống chân
            parts.append((dd + 0.01, ("wrap", kn, an2), None))
        if not male:
            sk = _skirt_pts(view, pose, spec["skirt"])
            top_y = py - 2.5
            short = [(x, y) for x, y in sk]
            # váy ngắn xẻ: cắt gấu ở đầu gối (chỉ khi đứng)
            if pose.t < 0.5:
                for i in (3, 4, 5, 6):
                    short[i] = (short[i][0], 47.5 + pose.hem * (0.6 if i in (3, 4) else -0.6))
                short[2] = (short[2][0], 44)
                short[7] = (short[7][0], 44)
                parts.append((-0.2, poly(short), tones))
    elif pose.t >= 0.7:
        # NGỒI XẾP BẰNG: vạt áo rủ giữa hai chân + hai ống chân bọc vải bắt chéo
        sw_ = spec["skirt"] * 0.5
        pyy = py - 2.5
        if view in ("down", "up"):
            sg = 1 if view == "down" else -1
            drape = [(CX - 7.5, pyy), (CX + 7.5, pyy), (CX + 9 + sw_, 57), (CX + 2, 59.4), (CX - 2, 59.4), (CX - 9 - sw_, 57)]
        else:
            drape = [(CX - 4.6, pyy), (CX + 4.6, pyy), (CX + 6, 58), (CX - 7, 59.4), (CX - 5.5, 56)]
        parts.append((-0.3, poly(drape), tones_skirt))
        thigh_w, shin_w = (8.6, 6.6) if male else (7.6, 6.0)
        for s in ("l", "r"):
            hip, kn, an = _P(view, pose, "hip_" + s), _P(view, pose, "kn_" + s), _P(view, pose, "an_" + s)
            dd = (_D(view, pose, "kn_" + s) + _D(view, pose, "an_" + s)) / 2.0 - 0.8
            fn = union(capsule(hip, kn, thigh_w, thigh_w - 0.4), capsule(kn, an, shin_w, shin_w - 1.0))
            parts.append((dd, ("legcloth", fn, s), tones_skirt if s == "r" else tones))
    else:
        sk = _skirt_pts(view, pose, spec["skirt"])
        parts.append((-0.2, ("skirt", sk), tones_skirt))

    # --- thân áo
    short_tunic = style == 2
    tp = _torso_pts(view, pose, grow=1.0, hem_extra=(-3 if short_tunic and pose.t < 0.5 else 0))
    parts.append((-0.1, poly(tp), tones))

    # --- tay áo
    for s in ("l", "r"):
        sh, el, ha = _P(view, pose, "sh_" + s), _P(view, pose, "el_" + s), _P(view, pose, "ha_" + s)
        dd = (_D(view, pose, "el_" + s) + _D(view, pose, "ha_" + s)) / 2.0 + 0.2
        flare = spec["sleeve"]
        # cổ tay hở ra 1.5px
        vx, vy = ha[0] - el[0], ha[1] - el[1]
        ln = math.hypot(vx, vy) or 1.0
        end = (ha[0] - vx / ln * 1.6, ha[1] - vy / ln * 1.6)
        fn = union(capsule(sh, el, arm_w, arm_w + flare * 0.6), capsule(el, end, arm_w + flare * 0.6, arm_w + flare * 2.0))
        parts.append((dd, fn, tones))
        parts.append((dd + 0.02, ("cuff", end, el, spec["trim"]), None))
    parts.sort(key=lambda t: t[0])

    for d, fn, tn in parts:
        if isinstance(fn, tuple):
            kind = fn[0]
            if kind == "skirt":
                _paint_skirt(img, fn[1], view, pose, spec, tn)
            elif kind == "legcloth":
                shape(img, fn[1], *tn, ring=G_SH)
                kn_ = _P(view, pose, "kn_" + fn[2])
                an_ = _P(view, pose, "an_" + fn[2])
                # nếp vải dọc ống chân + gấu trang trí
                line(img, (kn_[0], kn_[1] + 1), (an_[0], an_[1]), G_DK)
                px(img, an_[0], an_[1] + 1, spec["trim"])
                px(img, an_[0] + 1, an_[1] + 1, spec["trim"])
            elif kind == "wrap":
                a, b = fn[1], fn[2]
                for k in range(3):
                    f = 0.35 + k * 0.22
                    x, y = lerp(a[0], b[0], f), lerp(a[1], b[1], f)
                    if view in ("down", "up"):
                        line(img, (x - 2, y), (x + 2, y), G_DK)
                    else:
                        line(img, (x - 1, y), (x + 2, y), G_DK)
            elif kind == "cuff":
                end, el, col = fn[1], fn[2], fn[3]
                vx, vy = end[0] - el[0], end[1] - el[1]
                ln = math.hypot(vx, vy) or 1.0
                nx, ny = -vy / ln, vx / ln
                for w in (-2.5, -1.5, -0.5, 0.5, 1.5, 2.5):
                    px(img, end[0] + nx * w, end[1] + ny * w, col)
        else:
            shape(img, fn, *tn, ring=(G_SH if d >= 0.0 else None))

    _decorate(img, g, style, view, pose, spec)
    return img


def _paint_skirt(img, sk, view, pose, spec, tones):
    shape(img, poly(sk), *tones)
    # nếp vải: các đường từ eo xuống gấu
    top_l, top_r = sk[0], sk[1]
    hem_l, hem_r = sk[6 if view == "down" else 5], sk[3 if view == "down" else 4]
    low_l, low_r = sk[5], sk[4]
    n = 4
    for i in range(1, n):
        f = i / n
        ax = lerp(top_l[0], top_r[0], f)
        ay = lerp(top_l[1], top_r[1], f)
        bx = lerp(low_l[0], low_r[0], f)
        by = lerp(low_l[1], low_r[1], f)
        if pose.t > 0.6:
            continue
        line(img, (ax, ay + 4), (bx, by - 1), G_SH)
    # đường viền gấu
    y_hem = max(sk[4][1], sk[5][1]) - 1
    for x in range(int(min(sk[5][0], sk[4][0])) + 1, int(max(sk[5][0], sk[4][0]))):
        px(img, x, y_hem, spec["trim"] if pose.t < 0.6 else G_DK)


def _decorate(img, g, style, view, pose, spec):
    j, male = pose.j, pose.male
    cy, py = j["chest"][1], j["pelvis"][1]
    wy = cy + (py - cy) * 0.62
    col = spec["trim"]
    if view == "down":
        # cổ áo
        if spec["collar"] == "cross":
            for i in range(0, 6):
                px(img, CX - 1 - 0 + i * 0.0 - (3 - i) * 0.0, cy + i, WHITE_F)
            for i in range(0, 6):
                px(img, CX - 3 + i, cy + i, WHITE_F)       # vạt phải-đè-trái
                px(img, CX + 3 - i, cy + i, G_DK)
            px(img, CX - 3, cy - 0.5, WHITE_F)
            px(img, CX + 3, cy - 0.5, WHITE_F)
        elif spec["collar"] == "open":
            # áo choàng ngoài mở vạt, lộ lớp trong sẫm màu viền vàng
            yend = 55 if pose.t < 0.6 else wy + 6
            y = cy
            while y < yend:
                w = 2 + (1 if y > cy + 6 else 0) + (1 if y > wy + 4 else 0)
                for x in range(-w + 1, w):
                    px(img, CX + x, y, G_DK if abs(x) < w - 1 else G_SH)
                px(img, CX - w, y, col)
                px(img, CX + w, y, col)
                y += 1
            for sx_ in (-1, 1):  # họa tiết vân vai
                px(img, CX + sx_ * 7, cy + 2, WHITE_F); px(img, CX + sx_ * 6, cy + 3, WHITE_F); px(img, CX + sx_ * 7, cy + 4, WHITE_F)
        elif spec["collar"] == "shawl":
            for i in range(-6, 7):
                px(img, CX + i, cy + abs(i) * 0.5 - 0.5, WHITE_F)
            for sx_ in (-1, 1):  # dải lụa phi bạch rủ trước ngực
                for k in range(0, 15):
                    px(img, CX + sx_ * (5 - (k // 6)), cy + 1 + k, WHITE_F if k % 5 else CREAM)
            if pose.t < 0.6:
                for x in range(-8, 9):
                    px(img, CX + x, 47 + (1 if abs(x) % 4 == 2 else 0), col)
        else:
            for i in range(-3, 4):
                px(img, CX + i, cy + (0 if abs(i) < 3 else 1), col)
        # đai lưng / dải eo
        if spec["sash"]:
            by = (cy + 7) if not male else wy + 1
            hw = (6 if male else 5)
            for x in range(-hw, hw + 1):
                px(img, CX + x, by, GOLD_D)
                px(img, CX + x, by + 1, col)
            if male:
                for x in range(-hw, hw + 1):
                    px(img, CX + x, by + 2, G_DK)
            # nút thắt + dải rủ
            px(img, CX, by, JADE)
            px(img, CX, by + 1, JADE_D)
            for k in range(1, 6 if not male else 4):
                px(img, CX + 1 + (k > 3), by + 1 + k, WHITE_F if not male else col)
        elif style == 2:
            by = wy + 2
            for x in range(-6, 7):
                px(img, CX + x, by, G_DK)
            px(img, CX + 1, by + 1, GOLD)
    elif view in ("left",):
        if spec["sash"]:
            by = (cy + 7) if not male else wy + 1
            ox = CX - j["pelvis"][2]
            for x in range(-4, 5):
                px(img, ox + x, by, GOLD_D)
                px(img, ox + x, by + 1, col)
        # cổ áo bên
        px(img, CX - j["chest"][2] - 3, cy + 1, WHITE_F)
        px(img, CX - j["chest"][2] - 3, cy + 2, WHITE_F)
    else:
        # lưng: đường sống áo + họa tiết mây nhỏ
        for y in range(int(cy) + 1, int(py) - 1):
            px(img, CX, y, G_SH)
        if spec["sash"]:
            by = (cy + 7) if not male else wy + 1
            for x in range(-5, 6):
                px(img, CX + x, by, GOLD_D)


def draw_hands(g, view, pose):
    """Lớp bàn tay nằm TRÊN áo (chỉ bàn tay phía gần người xem)."""
    img = new()
    male = pose.male
    for s in ("l", "r"):
        if view == "up":
            continue
        if view in ("left", "right") and s == "r":
            continue
        ha = _P(view, pose, "ha_" + s)
        if view == "down" and pose.t > 0.85:
            # thủ ấn thiền định: hai bàn tay chồng lên nhau trước bụng
            if s == "r":
                continue
            shape(img, union(ell(ha[0] - 4.6, ha[1] - 0.8, ha[0] + 2.6, ha[1] + 1.8), ell(ha[0] - 2.6, ha[1] - 1.6, ha[0] + 0.6, ha[1] + 0.2)), *SKIN)
            px(img, ha[0] - 3, ha[1] + 1, G_SH)
            px(img, ha[0] - 0.5, ha[1] + 1, G_SH)
            continue
        shape(img, ellipse_hand(ha, male), *SKIN)
    return img
