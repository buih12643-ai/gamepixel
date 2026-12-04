"""Ghi toàn bộ sprite sheet nhân vật (14 cột x 4 hàng, frame 48x64) cho từng lớp ngoại hình."""
import os
from PIL import Image
from pixel_kit import *
from char_pose import *
from char_body import draw_body, draw_outfit, draw_hands
from char_head import draw_face, draw_eyes, draw_hair, draw_acc, HAIR

BREATH = [0.0, 0.5, 1.0, 0.5]
SWAY = [0, 1, 0, -1]


def pose_for(g, col):
    if col < 6:
        return stand_pose(g, col)
    if col < 10:
        return transition_pose(g, col - 6)
    k = col - 10
    return seated_pose(g, BREATH[k], SWAY[k])


def build_sheet(draw_fn, skip_outline=False):
    sheet = new(W * COLS, H * 4)
    for col in range(COLS):
        for row, view in enumerate(VIEWS):
            v = "left" if view == "right" else view
            pose = pose_for_cached(draw_fn.__self_g__, col) if False else None
    return sheet


_POSE_CACHE = {}


def get_pose(g, col):
    k = (g, col)
    if k not in _POSE_CACHE:
        _POSE_CACHE[k] = pose_for(g, col)
    return _POSE_CACHE[k]


def make_sheet(g, fn, no_outline=False):
    """fn(view, pose) -> Image 48x64."""
    sheet = new(W * COLS, H * 4)
    for col in range(COLS):
        pose = get_pose(g, col)
        left = fn("left", pose)
        imgs = {"down": fn("down", pose), "left": left, "up": fn("up", pose)}
        imgs["right"] = mirror(left)
        for row, view in enumerate(VIEWS):
            im = imgs[view]
            if not no_outline:
                im = outline(im)
            sheet.alpha_composite(im, (col * W, row * H))
    return sheet


def write_characters(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    for f in os.listdir(out_dir):
        if f.endswith(".png") or f.endswith(".png.import"):
            os.remove(os.path.join(out_dir, f))
    count = 0

    def save(name, img):
        nonlocal count
        img.save(os.path.join(out_dir, name))
        count += 1

    for g in ("male", "female"):
        save("body_%s.png" % g, make_sheet(g, lambda v, p, g=g: draw_body(g, v, p)))
        save("hands_%s.png" % g, make_sheet(g, lambda v, p, g=g: draw_hands(g, v, p)))
        for s in range(5):
            save("face_%s_%d.png" % (g, s), make_sheet(g, lambda v, p, g=g, s=s: draw_face(g, s, v, p)))
        for s in range(6):
            save("eyes_%s_%d.png" % (g, s), make_sheet(g, lambda v, p, g=g, s=s: draw_eyes(g, s, v, p), no_outline=True))
        for s in range(3):
            save("outfit_%s_%d.png" % (g, s), make_sheet(g, lambda v, p, g=g, s=s: draw_outfit(g, s, v, p)))
        for s in range(len(HAIR[g])):
            save("hair_%s_%d.png" % (g, s), make_sheet(g, lambda v, p, g=g, s=s: draw_hair(g, s, v, p, "front")))
            save("hairb_%s_%d.png" % (g, s), make_sheet(g, lambda v, p, g=g, s=s: draw_hair(g, s, v, p, "back")))
    for a in range(4):
        # phụ kiện dùng chung 2 giới (vị trí bám theo bộ xương nam)
        save("accb_%d.png" % a, make_sheet("male", lambda v, p, a=a: draw_acc(a, v, p, "back")))
        save("accf_%d.png" % a, make_sheet("male", lambda v, p, a=a: draw_acc(a, v, p, "front")))
    return count


def validate_palette(out_dir):
    """Kiểm tra quy ước: mọi pixel hoặc là xám tô được (sat<=9) hoặc cố định (sat>=18); báo pixel mơ hồ."""
    bad = {}
    for f in sorted(os.listdir(out_dir)):
        if not f.endswith(".png"):
            continue
        im = Image.open(os.path.join(out_dir, f)).convert("RGBA")
        p = im.load()
        n = 0
        for y in range(im.height):
            for x in range(im.width):
                r, g_, b, a = p[x, y]
                if a and 9 < (max(r, g_, b) - min(r, g_, b)) < 18:
                    n += 1
        if n:
            bad[f] = n
    return bad
