"""Bộ xương 3D đơn giản + phép chiếu 4 hướng cho nhân vật 48x64.
Trục: x dương = bên TRÁI nhân vật (bên phải màn hình khi nhìn chính diện), y xuống, z dương = phía trước mặt.
Chân đứng ở y=59 (đáy sprite), tâm ngang x=24.
"""
import math

CX = 24
FLOOR = 59
VIEWS = ["down", "left", "right", "up"]  # right = lật ngang của left

# Bố cục sheet: cột 0-1 idle | 2-5 walk | 6-9 sit (chuyển đứng->ngồi) | 10-13 med (thở)
COLS = 14
ANIMS = {"idle": [0, 1], "walk": [2, 3, 4, 5], "sit": [6, 7, 8, 9], "med": [10, 11, 12, 13]}


def lerp(a, b, t):
    return a + (b - a) * t


def lerp3(a, b, t):
    return (lerp(a[0], b[0], t), lerp(a[1], b[1], t), lerp(a[2], b[2], t))


def ease(t):
    return t * t * (3 - 2 * t)


class Pose:
    def __init__(self, g, t=0.0):
        self.g = g
        self.t = t          # 0 = đứng, 1 = ngồi hẳn
        self.j = {}
        self.sway = 0.0     # đung đưa tóc/áo (px, có thể lẻ)
        self.hem = 0.0      # gợn gấu váy
        self.breath = 0.0

    @property
    def male(self):
        return self.g == "male"


def _mirror_lr(p, name_l, name_r):
    pass


def stand_pose(g, col):
    """col 0..5: idle0, idle1, walk0..3"""
    p = Pose(g, 0.0)
    male = g == "male"
    bob = [0, -1, 0, -1, 0, -1][col]
    swing = [0, 0, 1.0, 0, -1.0, 0][col]        # +: chân trái ra trước
    lift_l = [0, 0, 0, 1, 0, 0][col]
    lift_r = [0, 0, 0, 0, 0, 1][col]
    # tay đung đưa ngược chân
    sw = 8.5 if male else 6.5
    sy = 24 + bob
    j = p.j
    j["pelvis"] = (0, 39 + bob, 0)
    j["chest"] = (0, sy, 0)
    j["neck"] = (0, sy - 3, 0)
    j["head"] = (0, 13 + bob, 0)
    j["sh_l"], j["sh_r"] = (sw - 1.5, sy + 1.5, 0), (-(sw - 1.5), sy + 1.5, 0)
    hipx = 3.2 if male else 3.0
    j["hip_l"], j["hip_r"] = (hipx, 39 + bob, 0), (-hipx, 39 + bob, 0)
    j["kn_l"] = (hipx, 49 + bob * 0.5 - lift_l * 1, swing * 2.5)
    j["kn_r"] = (-hipx, 49 + bob * 0.5 - lift_r * 1, -swing * 2.5)
    j["an_l"] = (hipx, 57 - lift_l * 2, swing * 5)
    j["an_r"] = (-hipx, 57 - lift_r * 2, -swing * 5)
    ax = sw + (0.5 if male else 0.2)
    j["el_l"] = (ax, sy + 9, -swing * 2)
    j["el_r"] = (-ax, sy + 9, swing * 2)
    j["ha_l"] = (ax - 0.5, sy + 16, -swing * 4)
    j["ha_r"] = (-(ax - 0.5), sy + 16, swing * 4)
    p.sway = [0, 1, 1, 0, -1, 0][col]
    p.hem = swing
    return p


def seated_pose(g, breath=0.0, sway=0.0):
    """Ngồi xếp bằng (kiết già giản lược): hai ống chân bắt chéo phía trước, lưng thẳng, tay đặt trước bụng."""
    p = Pose(g, 1.0)
    male = g == "male"
    sw = 8.5 if male else 6.5
    b = breath
    j = p.j
    j["pelvis"] = (0, 51.5, 0)
    j["chest"] = (0, 37.5 - b, 0)
    j["neck"] = (0, 34.5 - b, 0)
    j["head"] = (0, 26.5 - b, 0)
    j["sh_l"], j["sh_r"] = (sw - 1.5, 39 - b, 0), (-(sw - 1.5), 39 - b, 0)
    hx = 4.0
    j["hip_l"], j["hip_r"] = (hx, 51.5, 0), (-hx, 51.5, 0)
    kx = 14.5 if male else 13.0
    j["kn_l"], j["kn_r"] = (kx, 54.5, 5.5), (-kx, 54.5, 5.5)
    j["an_l"], j["an_r"] = (-6.5, 57.0, 11.5), (6.5, 57.0, 10.5)  # bắt chéo
    j["el_l"], j["el_r"] = (sw - 0.5, 45.5 - b * 0.5, 3), (-(sw - 0.5), 45.5 - b * 0.5, 3)
    j["ha_l"], j["ha_r"] = (2.4, 48.5, 9.5), (-2.4, 48.5, 9.5)
    p.sway = sway
    p.breath = b
    return p


def transition_pose(g, i):
    """i = 0..3: các khung chuyển từ đứng sang ngồi (đứng -> hạ gối -> chống tay -> xếp chân -> gần ngồi hẳn)."""
    st = stand_pose(g, 0)
    se = seated_pose(g, 0.0, 0.0)
    ts = [0.22, 0.48, 0.74, 0.92][i]
    e = ease(ts)
    p = Pose(g, ts)
    lean = math.sin(math.pi * min(1.0, ts * 1.05)) * 4.5
    for k in st.j:
        a, b = st.j[k], se.j[k]
        if k in ("pelvis", "hip_l", "hip_r"):
            q = lerp3(a, b, min(1.0, e * 1.25))
        elif k in ("kn_l", "kn_r"):
            q = lerp3(a, b, e)
            q = (q[0], q[1] - math.sin(math.pi * ts) * 3.0, q[2] + math.sin(math.pi * ts) * 4.0)
        elif k in ("an_l", "an_r"):
            q = lerp3(a, b, ease(max(0.0, ts - 0.1) / 0.9))
            if ts < 0.7:
                q = (q[0] * 0.5 + a[0] * 0.5, q[1], q[2] * 0.6)
        elif k in ("ha_l", "ha_r", "el_l", "el_r"):
            q = lerp3(a, b, ease(max(0.0, ts - 0.25) / 0.75))
            if ts < 0.75:  # tay chống đầu gối khi hạ người
                sgn = 1 if k.endswith("_l") else -1
                kn = lerp3(st.j["kn_" + k[-1]], se.j["kn_" + k[-1]], e)
                w = 1.0 - ease(max(0.0, ts - 0.25) / 0.5)
                tgt = (kn[0] * 0.7 + sgn * 2, kn[1] - 3, kn[2] * 0.5 + 3) if k.startswith("ha") else (kn[0] * 0.8 + sgn * 3, kn[1] - 9, 0)
                q = lerp3(q, tgt, w * 0.7)
        else:
            q = lerp3(a, b, e)
        if k in ("chest", "neck", "head", "sh_l", "sh_r"):
            q = (q[0], q[1], q[2] + lean)
        p.j[k] = q
    p.sway = [0, 1, -1, 0][i]
    p.hem = 0.5
    return p


def proj(view, pt):
    x, y, z = pt
    if view == "down":
        return (CX + x, y)
    if view == "up":
        return (CX - x, y)
    return (CX - z + 0.0, y)  # left (và right sau khi lật)


def depth(view, pt):
    x, y, z = pt
    if view == "down":
        return z
    if view == "up":
        return -z
    return x
