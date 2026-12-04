"""Trưởng Lão Thanh Vân Thôn: dựng từ cùng bộ xương/lớp với nhân vật chính để TỶ LỆ ĐỒNG NHẤT (frame 48x72)."""
from pixel_kit import *
from char_pose import *
from char_body import draw_body, draw_outfit, draw_hands
from char_head import draw_face, draw_eyes, draw_hair, head_c

SKIN_OLD = (0.93, 0.80, 0.66)
ROBE = (0.74, 0.88, 0.84)
WHITE_HAIR = (0.95, 0.96, 1.0)
EYE_C = (0.35, 0.42, 0.55)


def _beard(pose):
    img = new()
    hx, hy = head_c("down", pose)
    beard = (248, 248, 255, 255)
    shade = (196, 200, 224, 255)
    pts = [(hx - 5, hy + 4), (hx + 5, hy + 4), (hx + 4, hy + 11), (hx + 1, hy + 18), (hx - 1, hy + 18), (hx - 4, hy + 11)]
    shape(img, poly(pts), beard, beard, shade, shade)
    px(img, hx - 1, hy + 6, (230, 150, 150, 255))  # miệng
    for k in range(7, 17, 3):
        px(img, hx - 1, hy + k, shade)
    # lông mày bạc dài
    for sx in (-1, 1):
        for i in range(2, 7):
            px(img, hx + sx * i, hy - 2, beard)
    return img


def _staff(pose):
    img = new()
    x = CX + 14
    shape(img, capsule((x, 18), (x, 59), 2.4), SHEATH, SHEATH_H, SHEATH, SHEATH)
    shape(img, ell(x - 3, 13, x + 3, 19), GOLD_D, GOLD, GOLD_D, GOLD_D)
    px(img, x, 12, JADE)
    # hồ lô treo
    shape(img, union(ell(x - 2.5, 26, x + 2.5, 32), ell(x - 1.5, 23, x + 1.5, 27)), GOLD_D, GOLD, GOLD_D, GOLD_D)
    return img


def make_elder_sheet():
    sheet = new(W * 4, H)
    for col in range(4):
        pose = stand_pose("male", [0, 1, 0, 1][col])
        pose.sway = [0, 0, 1, 0][col]
        pose.j["ha_l"] = (pose.j["ha_l"][0] + 3, pose.j["ha_l"][1] - 2, 3)
        fr = new()
        layers = [
            (_staff(pose), None),
            (draw_hair("male", 0, "down", pose, "back"), WHITE_HAIR),
            (draw_body("male", "down", pose), SKIN_OLD),
            (draw_face("male", 1, "down", pose), SKIN_OLD),
            (draw_eyes("male", 3, "down", pose), EYE_C),
            (draw_outfit("male", 1, "down", pose), ROBE),
            (draw_hands("male", "down", pose), SKIN_OLD),
            (_beard(pose), None),
            (draw_hair("male", 0, "down", pose, "front"), WHITE_HAIR),
        ]
        for n, (im, t) in enumerate(layers):
            if t:
                im = tint_like_shader(im, t)
            fr.alpha_composite(im if n == 4 else outline(im))
        sheet.alpha_composite(fr, (col * W, 0))
    return sheet
