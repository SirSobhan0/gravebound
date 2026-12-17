#!/usr/bin/env python3
"""Generate all pixel-art assets for Gravebound into ../assets."""
import math
import os
import random
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets")
os.makedirs(OUT, exist_ok=True)

OUTLINE = (12, 7, 18, 255)
S = 4  # supersample factor


def _sc(v):
    return int(round(v * S))


class Pen:
    def __init__(self, w, h):
        self.w = w
        self.h = h
        self.img = Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.img)

    def rect(self, box, fill):
        x0, y0, x1, y1 = box
        self.d.rectangle([_sc(x0), _sc(y0), _sc(x1), _sc(y1)], fill=fill)

    def ellipse(self, box, fill):
        x0, y0, x1, y1 = box
        self.d.ellipse([_sc(x0), _sc(y0), _sc(x1), _sc(y1)], fill=fill)

    def poly(self, pts, fill):
        self.d.polygon([(_sc(x), _sc(y)) for x, y in pts], fill=fill)

    def line(self, pts, fill, width=1):
        self.d.line([(_sc(x), _sc(y)) for x, y in pts], fill=fill, width=_sc(width))

    def dot(self, x, y, fill, size=1):
        self.d.rectangle([_sc(x), _sc(y), _sc(x + size) - 1, _sc(y + size) - 1], fill=fill)

    def finish(self, outline=True):
        img = self.img.resize((self.w, self.h), Image.NEAREST)
        if outline:
            img = add_outline(img)
        return img


def add_outline(img, color=OUTLINE):
    w, h = img.size
    src = img.load()
    out = img.copy()
    dst = out.load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3] > 40:
                continue
            near = False
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] > 140:
                    near = True
                    break
            if near:
                dst[x, y] = color
    return out


def save(img, name):
    img.save(os.path.join(OUT, name))


# ----------------------------------------------------------------------------
# palette
# ----------------------------------------------------------------------------
P_DARK = (48, 34, 90, 255)
P_MAIN = (82, 60, 148, 255)
P_LIGHT = (122, 98, 196, 255)
P_GLOW = (158, 128, 255, 255)
BONE = (222, 212, 190, 255)
BONE_SH = (166, 154, 132, 255)
CYAN = (125, 249, 255, 255)
CYAN_D = (58, 158, 180, 255)
GREEN = (140, 255, 158, 255)
GOLD = (232, 195, 90, 255)
GOLD_D = (160, 122, 48, 255)
WOOD = (96, 66, 40, 255)
WOOD_D = (58, 40, 24, 255)
RED = (214, 74, 86, 255)
RED_D = (124, 38, 50, 255)
STEEL = (110, 112, 140, 255)
STEEL_D = (66, 68, 94, 255)
TEAL = (63, 168, 160, 255)
TEAL_D = (32, 96, 98, 255)
MAGENTA = (192, 92, 255, 255)
MAGENTA_D = (104, 42, 148, 255)
EMBER = (255, 168, 74, 255)
EMBER_D = (178, 92, 38, 255)
ASH = (96, 88, 92, 255)
ASH_D = (58, 52, 58, 255)
HUSK = (122, 138, 106, 255)
HUSK_D = (76, 90, 66, 255)
WHITE = (255, 255, 255, 255)


# ----------------------------------------------------------------------------
# characters
# ----------------------------------------------------------------------------
def human_class(robe, robe_d, hair, skin, accent, gear="sword"):
    p = Pen(32, 32)
    p.poly([(11, 15), (21, 15), (24, 30), (8, 30)], robe)
    p.poly([(11, 15), (13, 15), (10, 30), (8, 30)], robe_d)
    p.poly([(19, 15), (21, 15), (24, 30), (22, 30)], robe_d)
    p.rect((11, 26, 21, 30), (30, 24, 24, 255))
    p.rect((11, 21, 21, 23), (92, 62, 40, 255))
    p.rect((15, 21, 17, 23), accent)
    p.ellipse((7, 15, 12, 22), robe)
    p.ellipse((20, 15, 25, 22), robe)
    p.ellipse((11, 5, 21, 16), skin)
    p.ellipse((11, 5, 21, 9), hair)
    p.rect((12, 8, 13, 9), (40, 28, 22, 255))
    p.rect((19, 8, 20, 9), (40, 28, 22, 255))
    p.rect((14, 12, 18, 13), (180, 120, 110, 255))
    if gear == "sword":
        p.rect((24, 12, 25, 25), (190, 195, 205, 255))
        p.rect((22, 12, 27, 13), (120, 82, 50, 255))
    elif gear == "staff":
        p.rect((26, 5, 27, 30), WOOD)
        p.ellipse((24, 2, 30, 8), accent)
        p.dot(25, 3, WHITE)
    elif gear == "bow":
        p.d.arc([_sc(18), _sc(8), _sc(30), _sc(24)], 270, 90, fill=WOOD, width=_sc(1.5))
        p.line([(24, 8), (24, 24)], (215, 205, 185, 255), 0.8)
    elif gear == "shield":
        p.ellipse((1, 15, 9, 27), robe_d)
        p.ellipse((2, 17, 8, 25), accent)
    elif gear == "mace":
        p.rect((25, 14, 27, 26), WOOD_D)
        p.ellipse((23, 10, 30, 18), STEEL)
    elif gear == "dagger":
        p.rect((23, 16, 25, 24), (200, 205, 215, 255))
        p.rect((22, 24, 26, 25), WOOD_D)
    elif gear == "axe":
        p.rect((25, 10, 26, 28), WOOD)
        p.poly([(26, 9), (31, 12), (26, 17)], STEEL)
    elif gear == "orb":
        p.ellipse((23, 14, 30, 21), accent)
        p.ellipse((25, 16, 28, 19), WHITE)
    elif gear == "skull":
        p.rect((25, 10, 26, 28), WOOD_D)
        p.ellipse((22, 4, 30, 12), BONE)
        p.dot(24, 7, (30, 20, 40, 255))
        p.dot(28, 7, (30, 20, 40, 255))
    return p.finish()


def human():
    p = Pen(32, 32)
    # cloak body
    p.poly([(11, 15), (21, 15), (24, 30), (8, 30)], (52, 66, 96, 255))
    p.poly([(11, 15), (13, 15), (10, 30), (8, 30)], (38, 48, 72, 255))
    p.poly([(19, 15), (21, 15), (24, 30), (22, 30)], (38, 48, 72, 255))
    # boots + belt
    p.rect((11, 26, 21, 30), (30, 24, 24, 255))
    p.rect((11, 21, 21, 23), (92, 62, 40, 255))
    p.rect((15, 21, 17, 23), (190, 150, 70, 255))
    # arms
    p.ellipse((7, 15, 12, 22), (52, 66, 96, 255))
    p.ellipse((20, 15, 25, 22), (52, 66, 96, 255))
    # head
    p.ellipse((11, 5, 21, 16), (222, 190, 160, 255))
    p.ellipse((11, 5, 21, 9), (78, 54, 38, 255))
    p.rect((12, 8, 13, 9), (40, 28, 22, 255))
    p.rect((19, 8, 20, 9), (40, 28, 22, 255))
    p.rect((14, 12, 18, 13), (180, 120, 110, 255))
    # sword hilt on belt
    p.rect((24, 16, 25, 25), (170, 175, 185, 255))
    p.rect((22, 16, 27, 17), (120, 82, 50, 255))
    p.dot(25, 16, (220, 220, 230, 255))
    return p.finish()


def lich():
    p = Pen(32, 32)
    # cloak body
    p.poly([(11, 15), (21, 15), (25, 30), (7, 30)], P_MAIN)
    p.poly([(11, 15), (13, 15), (10, 30), (7, 30)], P_DARK)
    p.poly([(19, 15), (21, 15), (25, 30), (22, 30)], P_DARK)
    p.rect((12, 26, 20, 30), P_DARK)
    # shoulders
    p.ellipse((8, 13, 14, 19), P_LIGHT)
    p.ellipse((18, 13, 24, 19), P_LIGHT)
    # hood
    p.ellipse((9, 3, 23, 18), P_MAIN)
    p.ellipse((11, 5, 21, 16), P_DARK)
    # crown
    p.poly([(12, 4), (13, 1), (15, 4)], GOLD)
    p.poly([(15, 4), (16, 1), (17, 4)], GOLD)
    p.poly([(17, 4), (19, 1), (20, 4)], GOLD)
    p.rect((12, 4, 20, 5), GOLD_D)
    # skull face
    p.ellipse((13, 8, 19, 15), BONE)
    p.rect((14, 13, 18, 14), BONE_SH)
    # eye sockets + glow
    p.rect((14, 10, 15, 12), (20, 14, 30, 255))
    p.rect((17, 10, 18, 12), (20, 14, 30, 255))
    p.dot(14, 10, CYAN)
    p.dot(17, 10, CYAN)
    # staff
    p.rect((25, 8, 26, 31), WOOD)
    p.rect((25, 8, 26, 12), WOOD_D)
    p.ellipse((23, 3, 28, 8), GREEN)
    p.dot(24, 4, WHITE)
    return p.finish()


def husk():
    p = Pen(32, 32)
    # hunched body
    p.ellipse((10, 13, 23, 30), HUSK)
    p.ellipse((10, 13, 23, 22), HUSK)
    p.rect((11, 25, 14, 31), HUSK_D)
    p.rect((19, 25, 22, 31), HUSK_D)
    # arms reaching forward (right)
    p.rect((21, 17, 29, 21), HUSK)
    p.rect((26, 18, 30, 21), HUSK_D)
    # head
    p.ellipse((11, 5, 21, 16), HUSK)
    p.ellipse((12, 8, 20, 15), HUSK_D)
    p.rect((13, 10, 14, 12), RED)
    p.rect((17, 10, 18, 12), RED)
    p.rect((14, 13, 18, 14), BONE_SH)
    # torn cloth
    p.rect((10, 20, 23, 22), ASH_D)
    return p.finish()


def shambler():
    p = Pen(32, 32)
    # robed burnt figure
    p.poly([(10, 12), (22, 12), (25, 31), (7, 31)], ASH)
    p.poly([(10, 12), (13, 12), (10, 31), (7, 31)], ASH_D)
    # ember cracks
    for (x, y) in ((15, 17), (17, 21), (13, 25), (19, 27), (16, 29)):
        p.dot(x, y, EMBER, 2)
    # head
    p.ellipse((11, 4, 21, 15), ASH)
    p.ellipse((12, 6, 20, 14), (30, 24, 26, 255))
    p.dot(14, 9, EMBER, 2)
    p.dot(18, 9, EMBER, 2)
    p.rect((15, 12, 17, 13), EMBER_D)
    # arms
    p.rect((21, 15, 28, 18), ASH)
    p.ellipse((26, 14, 31, 19), EMBER)
    # hood
    p.ellipse((10, 3, 22, 12), ASH_D)
    p.ellipse((12, 6, 20, 13), (30, 24, 26, 255))
    return p.finish()


def warden():
    p = Pen(32, 32)
    # armored body
    p.poly([(9, 12), (23, 12), (25, 30), (7, 30)], STEEL)
    p.poly([(9, 12), (12, 12), (10, 30), (7, 30)], STEEL_D)
    p.rect((13, 16, 19, 22), STEEL_D)
    # pauldrons
    p.ellipse((5, 10, 13, 18), STEEL_D)
    p.ellipse((19, 10, 27, 18), STEEL_D)
    p.dot(7, 13, STEEL)
    p.dot(22, 12, STEEL)
    # helmet
    p.rect((12, 3, 20, 13), STEEL)
    p.rect((12, 3, 16, 13), STEEL_D)
    p.rect((14, 7, 18, 9), (24, 18, 36, 255))
    p.dot(15, 7, CYAN)
    p.dot(17, 7, CYAN)
    # shield (left side of sprite)
    p.ellipse((2, 14, 10, 28), STEEL_D)
    p.ellipse((3, 16, 9, 26), STEEL)
    p.rect((5, 18, 6, 24), GOLD_D)
    # legs
    p.rect((10, 28, 14, 32), STEEL_D)
    p.rect((18, 28, 22, 32), STEEL_D)
    # mace hand
    p.rect((24, 18, 28, 20), STEEL_D)
    p.ellipse((25, 20, 31, 26), STEEL)
    return p.finish()


def stalker():
    p = Pen(32, 32)
    # quadruped bone hound
    p.ellipse((7, 14, 24, 22), BONE)
    p.rect((8, 17, 23, 19), BONE_SH)
    # spine
    for x in (10, 13, 16, 19, 22):
        p.rect((x, 11, x + 1, 15), BONE)  # type: ignore
    # legs
    p.rect((9, 21, 11, 30), BONE_SH)
    p.rect((13, 21, 15, 30), BONE_SH)
    p.rect((18, 21, 20, 30), BONE_SH)
    p.rect((22, 21, 24, 30), BONE_SH)
    p.rect((9, 29, 12, 31), BONE)
    p.rect((13, 29, 16, 31), BONE)
    p.rect((18, 29, 21, 31), BONE)
    p.rect((22, 29, 25, 31), BONE)
    # skull head
    p.ellipse((21, 9, 30, 18), BONE)
    p.ellipse((24, 13, 30, 18), BONE_SH)
    p.rect((27, 14, 30, 16), BONE)
    p.dot(25, 12, CYAN, 2)
    # jaw spikes
    p.poly([(23, 8), (25, 4), (26, 9)], BONE)
    # tail
    p.line([(8, 16), (4, 11), (2, 12)], BONE_SH, 1.5)
    return p.finish()


def leech():
    p = Pen(32, 32)
    # floating jellyfish soul leech
    p.ellipse((8, 6, 24, 20), TEAL)
    p.ellipse((8, 6, 24, 14), TEAL_D)
    p.ellipse((11, 8, 21, 17), (20, 40, 44, 255))
    # big eye
    p.ellipse((12, 9, 20, 16), (232, 246, 246, 255))
    p.ellipse((14, 11, 18, 15), (28, 30, 44, 255))
    p.dot(15, 12, CYAN)
    # tendrils
    for i, x in enumerate((10, 13, 16, 19, 22)):
        sway = 1 if i % 2 == 0 else -1
        p.line([(x, 19), (x + sway, 24), (x - sway, 29)], TEAL_D, 1.5)
    # glow spots
    p.dot(9, 9, WHITE)
    p.dot(22, 16, CYAN)
    return p.finish()


def reaver():
    p = Pen(32, 32)
    # tall wraith
    p.poly([(11, 10), (21, 10), (26, 32), (6, 32)], MAGENTA_D)
    p.poly([(12, 10), (16, 10), (14, 32), (8, 32)], (72, 28, 104, 255))
    # hood + horns
    p.ellipse((10, 3, 22, 16), MAGENTA_D)
    p.ellipse((12, 6, 20, 15), (24, 12, 34, 255))
    p.poly([(10, 6), (7, 0), (13, 5)], BONE)
    p.poly([(22, 6), (25, 0), (19, 5)], BONE)
    # face
    p.ellipse((13, 8, 19, 14), (30, 16, 30, 255))
    p.dot(14, 10, MAGENTA, 2)
    p.dot(17, 10, MAGENTA, 2)
    # blade arm
    p.rect((21, 16, 29, 18), STEEL_D)
    p.poly([(28, 14), (31, 10), (30, 18), (28, 19)], STEEL)
    # hands
    p.dot(8, 20, BONE_SH, 2)
    return p.finish()


def minion_skeleton():
    p = Pen(24, 24)
    p.ellipse((8, 3, 16, 11), BONE)
    p.rect((10, 6, 11, 8), (20, 14, 30, 255))
    p.rect((13, 6, 14, 8), (20, 14, 30, 255))
    p.rect((11, 9, 13, 10), BONE_SH)
    # ribcage
    p.rect((10, 12, 14, 13), BONE)
    p.rect((10, 15, 14, 16), BONE)
    p.rect((11, 17, 13, 20), BONE_SH)
    # arms
    p.rect((6, 12, 9, 14), BONE)
    p.rect((15, 12, 18, 14), BONE)
    # sword
    p.rect((18, 8, 19, 18), STEEL)
    p.rect((17, 12, 20, 13), WOOD)
    # legs
    p.rect((9, 20, 10, 23), BONE_SH)
    p.rect((14, 20, 15, 23), BONE_SH)
    return p.finish()


def minion_archer():
    p = Pen(24, 24)
    p.ellipse((7, 3, 15, 11), BONE)
    p.rect((9, 6, 10, 8), (20, 14, 30, 255))
    p.rect((12, 6, 13, 8), (20, 14, 30, 255))
    p.rect((10, 9, 12, 10), BONE_SH)
    # ribs
    p.rect((9, 12, 13, 13), BONE)
    p.rect((9, 15, 13, 16), BONE)
    p.rect((10, 17, 12, 20), BONE_SH)
    # bow
    p.d.arc([_sc(12), _sc(8), _sc(22), _sc(20)], 270, 90, fill=WOOD, width=_sc(1.5))
    p.line([(17, 8), (17, 20)], (210, 200, 180, 255), 0.8)
    # quiver-ish detail
    p.rect((5, 12, 8, 14), BONE)
    p.rect((8, 20, 9, 23), BONE_SH)
    p.rect((12, 20, 13, 23), BONE_SH)
    return p.finish()


def boss_warden():
    p = Pen(48, 48)
    # massive armored body
    p.poly([(14, 18), (34, 18), (38, 46), (10, 46)], STEEL)
    p.poly([(14, 18), (20, 18), (16, 46), (10, 46)], STEEL_D)
    p.rect((20, 26, 30, 36), STEEL_D)
    p.ellipse((22, 29, 28, 35), (30, 14, 40, 255))
    # skull pauldrons
    p.ellipse((4, 14, 18, 28), BONE_SH)
    p.ellipse((30, 14, 44, 28), BONE_SH)
    p.ellipse((7, 17, 15, 25), BONE)
    p.ellipse((33, 17, 41, 25), BONE)
    p.dot(9, 20, RED, 2)
    p.dot(13, 20, RED, 2)
    p.dot(35, 20, RED, 2)
    p.dot(39, 20, RED, 2)
    # helm
    p.rect((17, 4, 31, 20), STEEL)
    p.rect((17, 4, 22, 20), STEEL_D)
    p.rect((20, 10, 29, 13), (22, 14, 32, 255))
    p.dot(22, 10, MAGENTA, 2)
    p.dot(26, 10, MAGENTA, 2)
    # crown of horns
    p.poly([(18, 5), (15, -1 if False else 1), (22, 4)], BONE)
    p.poly([(30, 5), (33, 1), (26, 4)], BONE)
    # shield arm (left)
    p.ellipse((0, 22, 14, 42), STEEL_D)
    p.ellipse((2, 25, 12, 39), STEEL)
    p.poly([(7, 27), (10, 32), (7, 37), (4, 32)], GOLD_D)
    # mace arm (right)
    p.rect((36, 26, 42, 31), STEEL_D)
    p.rect((40, 30, 43, 44), WOOD_D)
    p.ellipse((36, 26, 46, 36), STEEL)
    p.dot(38, 28, MAGENTA)
    p.dot(43, 31, MAGENTA)
    return p.finish()


def boss_sovereign():
    p = Pen(48, 48)
    # floating cloak
    p.poly([(14, 14), (34, 14), (40, 46), (8, 46)], P_MAIN)
    p.poly([(14, 14), (20, 14), (16, 46), (8, 46)], P_DARK)
    p.poly([(30, 14), (34, 14), (40, 46), (33, 46)], P_DARK)
    # tattered bottom
    for x in (10, 16, 22, 28, 34, 39):
        p.poly([(x, 43), (x + 3, 43), (x + 1, 48)], P_DARK)
    # shoulders
    p.ellipse((8, 12, 20, 24), P_LIGHT)
    p.ellipse((28, 12, 40, 24), P_LIGHT)
    p.dot(11, 16, P_GLOW)
    p.dot(35, 16, P_GLOW)
    # hood
    p.ellipse((13, 2, 35, 24), P_MAIN)
    p.ellipse((16, 6, 32, 22), P_DARK)
    # crown
    for cx in (17, 21, 25, 29):
        p.poly([(cx, 5), (cx + 2, -3 if False else 0), (cx + 4, 5)], GOLD)
    p.rect((17, 5, 33, 7), GOLD_D)
    p.dot(22, 5, MAGENTA)
    p.dot(28, 5, MAGENTA)
    # skull face
    p.ellipse((19, 11, 29, 21), BONE)
    p.rect((21, 18, 27, 20), BONE_SH)
    p.rect((20, 14, 22, 17), (20, 12, 30, 255))
    p.rect((26, 14, 28, 17), (20, 12, 30, 255))
    p.dot(20, 14, MAGENTA, 2)
    p.dot(26, 14, MAGENTA, 2)
    # scythe / orb
    p.line([(40, 10), (43, 34)], WOOD_D, 2)
    p.ellipse((37, 6, 47, 16), MAGENTA_D)
    p.ellipse((39, 8, 45, 14), MAGENTA)
    p.dot(41, 10, WHITE)
    # glowing hands
    p.ellipse((4, 26, 12, 34), P_GLOW)
    p.dot(7, 29, CYAN)
    return p.finish()


# ----------------------------------------------------------------------------
# effects / projectiles
# ----------------------------------------------------------------------------
def bolt():
    p = Pen(16, 16)
    p.ellipse((2, 4, 14, 12), CYAN_D)
    p.ellipse((4, 5, 13, 10), CYAN)
    p.rect((1, 7, 8, 9), BONE)
    p.rect((8, 6, 15, 10), GREEN)
    p.dot(10, 7, WHITE, 1)
    return p.finish()


def orb():
    p = Pen(16, 16)
    p.ellipse((2, 2, 14, 14), MAGENTA_D)
    p.ellipse((4, 4, 12, 12), MAGENTA)
    p.ellipse((6, 6, 10, 10), (255, 210, 255, 255))
    p.dot(7, 7, WHITE)
    return p.finish()


def arrow():
    p = Pen(16, 10)
    p.rect((2, 4, 13, 5), BONE)
    p.poly([(12, 2), (16, 4.5), (12, 7)], BONE)
    p.rect((1, 3, 3, 6), BONE_SH)
    return p.finish()


def soul():
    p = Pen(12, 12)
    p.ellipse((2, 1, 10, 10), CYAN_D)
    p.ellipse((3, 2, 9, 9), CYAN)
    p.ellipse((5, 4, 7, 6), WHITE)
    p.poly([(4, 9), (8, 9), (6, 12)], CYAN_D)
    return p.finish()


def torch():
    p = Pen(16, 28)
    p.rect((6, 14, 10, 27), WOOD)
    p.rect((6, 14, 7, 27), WOOD_D)
    p.rect((4, 11, 12, 15), STEEL_D)
    # flame
    p.poly([(8, 1), (12, 8), (11, 12), (5, 12), (4, 8)], EMBER)
    p.poly([(8, 4), (10, 9), (9, 12), (7, 12), (6, 9)], (255, 236, 150, 255))
    return p.finish()


def dust():
    img = Image.new("RGBA", (8, 8), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([1, 1, 6, 6], fill=(255, 255, 255, 255))
    return img


def shadow():
    img = Image.new("RGBA", (32, 12), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.ellipse([1, 1, 30, 10], fill=(0, 0, 0, 150))
    return img


def glow():
    img = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    for r in range(31, 0, -1):
        a = int(90 * (1 - r / 31.0) ** 1.6)
        d.ellipse([32 - r, 32 - r, 32 + r, 32 + r], fill=(255, 190, 120, a))
    return img


def vignette():
    img = Image.new("RGBA", (320, 180), (0, 0, 0, 0))
    px = img.load()
    cx, cy = 160, 90
    for y in range(180):
        for x in range(320):
            dx = (x - cx) / cx
            dy = (y - cy) / cy
            d = math.sqrt(dx * dx + dy * dy)
            a = int(max(0.0, min(1.0, (d - 0.55) * 1.5)) * 210)
            px[x, y] = (5, 2, 10, a)
    return img


def hub_bg():
    W, H = 1280, 720
    img = Image.new("RGBA", (W, H), (8, 5, 14, 255))
    d = ImageDraw.Draw(img)
    for y in range(H):
        t = y / float(H)
        d.line([(0, y), (W, y)], fill=(int(22 - 11 * t), int(14 - 8 * t), int(36 - 17 * t), 255))
    glow = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    for r in range(560, 0, -8):
        a = int(150 * (1 - r / 560.0) ** 1.6)
        gd.ellipse([640 - r, 400 - r * 0.8, 640 + r, 400 + r * 0.8], fill=(112, 74, 190, a))
    img.alpha_composite(glow)
    for x in range(0, W, 80):
        d.line([(x, 0), (x, H)], fill=(26, 19, 42, 60))
    for y in range(0, H, 80):
        d.line([(0, y), (W, y)], fill=(26, 19, 42, 60))
    dark = (5, 3, 10, 255)
    d.rectangle([110, 130, 214, H], fill=dark)
    d.ellipse([110, 54, 214, 206], fill=dark)
    d.rectangle([1066, 130, 1170, H], fill=dark)
    d.ellipse([1066, 54, 1170, 206], fill=dark)
    d.rectangle([0, 646, W, H], fill=(8, 5, 14, 255))
    rng = random.Random(11)
    for i in range(16):
        x = rng.randint(50, W - 70)
        y = rng.randint(610, 686)
        w = rng.randint(14, 26)
        h = rng.randint(18, 38)
        d.ellipse([x, y - h, x + w, y - h + 16], fill=dark)
        d.rectangle([x, y - h + 8, x + w, y], fill=dark)
    for i in range(46):
        x = rng.randint(40, W - 40)
        y = rng.randint(70, 620)
        r = rng.choice([1, 1, 2])
        d.ellipse([x, y, x + r, y + r], fill=(190, 130, 235, rng.randint(70, 170)))
    return img


# ----------------------------------------------------------------------------
# tiles / room backgrounds
# ----------------------------------------------------------------------------
def _stone_tile(d, seed, variant):
    rng = random.Random(seed)
    base = (27, 21, 40) if variant == 0 else (24, 19, 36)
    d.rectangle([0, 0, 31, 31], fill=base)
    # grout lines
    d.rectangle([0, 0, 31, 1], fill=(18, 13, 28, 255))
    d.rectangle([0, 0, 1, 31], fill=(18, 13, 28, 255))
    d.rectangle([0, 30, 31, 31], fill=(36, 28, 52, 255))
    d.rectangle([30, 0, 31, 31], fill=(36, 28, 52, 255))
    # cracks
    for _ in range(rng.randint(1, 4)):
        x, y = rng.randint(4, 27), rng.randint(4, 27)
        ln = rng.randint(2, 6)
        for i in range(ln):
            d.point((x, y), fill=(20, 15, 30, 255))
            x += rng.choice((-1, 0, 1))
            y += 1
    # moss / pebble
    if rng.random() < 0.25:
        d.point((rng.randint(5, 26), rng.randint(5, 26)), fill=(42, 70, 62, 255))
    if rng.random() < 0.3:
        d.point((rng.randint(5, 26), rng.randint(5, 26)), fill=(52, 42, 74, 255))


def room_bg(variant):
    W, H = 480, 360
    img = Image.new("RGBA", (W, H), (8, 5, 13, 255))
    d = ImageDraw.Draw(img)
    # floor tiles
    for ty in range(0, H, 32):
        for tx in range(0, W, 32):
            tile = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
            td = ImageDraw.Draw(tile)
            _stone_tile(td, variant * 1000 + tx * 7 + ty * 13, (tx // 32 + ty // 32) % 2)
            img.paste(tile, (tx, ty), tile)
    # wall band (24px)
    B = 24
    wall_c = (58, 48, 80, 255)
    wall_d = (34, 28, 50, 255)
    wall_l = (78, 66, 106, 255)
    for x in range(0, W, 32):
        d.rectangle([x, 0, x + 31, B - 1], fill=wall_c)
        d.rectangle([x, 0, x + 31, 2], fill=wall_l)
        d.rectangle([x, B - 4, x + 31, B - 1], fill=wall_d)
        d.line([(x, 0), (x, B - 1)], fill=wall_d)
        d.rectangle([x, H - B, x + 31, H - 1], fill=wall_c)
        d.rectangle([x, H - B, x + 31, H - B + 3], fill=wall_d)
        d.rectangle([x, H - 4, x + 31, H - 1], fill=wall_d)
        d.line([(x, H - B), (x, H - 1)], fill=wall_d)
        d.line([(x, B), (x, H - B - 1)], fill=wall_d)
    for y in range(0, H, 32):
        d.rectangle([0, y, B - 1, y + 31], fill=wall_c)
        d.rectangle([W - B, y, W - 1, y + 31], fill=wall_c)
        d.rectangle([0, y, 3, y + 31], fill=wall_l)
        d.rectangle([B - 4, y, B - 1, y + 31], fill=wall_d)
        d.rectangle([W - B, y, W - B + 3, y + 31], fill=wall_d)
        d.rectangle([W - 4, y, W - 1, y + 31], fill=wall_d)
        d.line([(0, y), (W - 1, y)], fill=(40, 32, 58, 255))
    # inner shadow edge
    d.rectangle([B, B, W - B - 1, H - B - 1], outline=(14, 10, 22, 255))
    # corner cracks
    rng = random.Random(variant + 7)
    for _ in range(6):
        x = rng.randint(B + 30, W - B - 30)
        y = rng.randint(B + 30, H - B - 30)
        d.line([(x, y), (x + rng.randint(-14, 14), y + rng.randint(6, 22))], fill=(18, 13, 28, 255))
    return img


def door(open_state):
    p = Pen(32, 48)
    if open_state:
        p.rect((2, 2, 30, 46), (12, 8, 20, 255))
        # glowing portal
        p.ellipse((7, 8, 25, 42), (34, 60, 76, 255))
        p.ellipse((10, 12, 22, 38), (60, 160, 170, 255))
        p.ellipse((13, 17, 19, 31), CYAN)
        # frame
        p.rect((0, 0, 3, 48), STEEL_D)
        p.rect((29, 0, 32, 48), STEEL_D)
        p.rect((0, 0, 32, 4), STEEL_D)
    else:
        p.rect((2, 2, 30, 46), STEEL_D)
        for x in (6, 12, 18, 24):
            p.rect((x, 4, x + 3, 44), STEEL)
        p.rect((2, 10, 30, 14), (48, 50, 72, 255))
        p.rect((2, 30, 30, 34), (48, 50, 72, 255))
        p.ellipse((13, 22, 19, 28), GOLD_D)
        p.dot(15, 23, GOLD)
    return p.finish()


def pillar():
    p = Pen(24, 56)
    p.rect((4, 4, 20, 52), (74, 64, 98, 255))
    p.rect((4, 4, 9, 52), (98, 86, 126, 255))
    p.rect((17, 4, 20, 52), (46, 38, 64, 255))
    p.rect((2, 0, 22, 6), (88, 78, 112, 255))
    p.rect((2, 50, 22, 56), (60, 52, 80, 255))
    # cracks
    p.line([(12, 14), (14, 22), (11, 28)], (40, 32, 54, 255))
    p.rect((4, 24, 20, 26), (58, 50, 76, 255))
    return p.finish()


def tombstone():
    p = Pen(24, 32)
    p.ellipse((4, 4, 20, 20), (86, 80, 104, 255))
    p.rect((4, 12, 20, 29), (86, 80, 104, 255))
    p.rect((4, 12, 8, 29), (108, 100, 128, 255))
    p.rect((2, 27, 22, 31), (54, 48, 72, 255))
    # engraving
    p.rect((11, 9, 13, 21), (44, 38, 60, 255))
    p.rect((8, 12, 16, 14), (44, 38, 60, 255))
    # crack
    p.line([(17, 8), (19, 16)], (48, 42, 64, 255))
    return p.finish()


def chest():
    p = Pen(36, 30)
    p.rect((2, 12, 34, 28), (96, 66, 40, 255))
    p.rect((2, 12, 34, 18), (74, 50, 30, 255))
    p.rect((2, 6, 34, 13), (112, 80, 46, 255))
    p.rect((2, 6, 34, 8), (140, 104, 60, 255))
    p.rect((15, 12, 21, 24), GOLD_D)
    p.rect((17, 14, 19, 20), GOLD)
    p.rect((2, 26, 34, 28), (58, 40, 24, 255))
    p.dot(6, 20, GOLD_D, 2)
    p.dot(30, 20, GOLD_D, 2)
    return p.finish()


def shrine():
    p = Pen(40, 50)
    p.rect((4, 34, 36, 48), (78, 72, 98, 255))
    p.rect((4, 34, 36, 38), (100, 92, 118, 255))
    p.rect((8, 28, 32, 35), (94, 86, 112, 255))
    p.rect((12, 22, 28, 29), (64, 58, 80, 255))
    p.rect((16, 18, 24, 23), (50, 44, 66, 255))
    p.poly([(20, 2), (28, 14), (26, 22), (14, 22), (12, 14)], GREEN)
    p.poly([(20, 6), (24, 14), (22, 20), (18, 20), (16, 14)], (215, 255, 215, 255))
    p.dot(20, 13, WHITE, 2)
    p.dot(9, 40, GREEN)
    p.dot(30, 42, GREEN)
    p.dot(13, 44, (80, 180, 90, 255))
    p.dot(27, 38, (80, 180, 90, 255))
    return p.finish()


def trap():
    p = Pen(32, 32)
    p.rect((2, 20, 28, 30), (18, 14, 26, 255))
    for i in range(4):
        x = 4 + i * 7
        p.poly([(x, 28), (x + 3, 10), (x + 6, 28)], (150, 150, 170, 255))
        p.poly([(x + 1, 28), (x + 3, 14), (x + 5, 28)], (205, 205, 220, 255))
    p.rect((1, 27, 30, 31), (10, 8, 16, 255))
    p.dot(8, 22, RED_D)
    return p.finish()


# ----------------------------------------------------------------------------
# UI icons / emblem
# ----------------------------------------------------------------------------
def icon_bolt():
    p = Pen(32, 32)
    p.rect((4, 4, 28, 28), (32, 24, 54, 255))
    p.rect((4, 4, 28, 28), (32, 24, 54, 0))
    p.poly([(6, 22), (20, 8), (27, 9), (26, 16), (12, 26)], CYAN)
    p.poly([(10, 20), (20, 11), (24, 12), (22, 16)], BONE)
    p.dot(18, 13, WHITE, 2)
    return p.finish()


def icon_drain():
    p = Pen(32, 32)
    # crimson orb with tendrils
    p.ellipse((8, 8, 24, 24), RED_D)
    p.ellipse((11, 11, 21, 21), RED)
    p.ellipse((14, 13, 18, 17), (255, 170, 170, 255))
    for (x0, y0, x1, y1) in ((10, 22, 6, 30), (16, 23, 16, 31), (22, 22, 26, 30)):
        p.line([(x0, y0), (x1, y1)], RED_D, 2)
    return p.finish()


def icon_raise():
    p = Pen(32, 32)
    # skull
    p.ellipse((8, 6, 24, 22), BONE)
    p.rect((11, 20, 21, 26), BONE)
    p.ellipse((11, 11, 15, 16), (22, 16, 34, 255))
    p.ellipse((17, 11, 21, 16), (22, 16, 34, 255))
    p.dot(12, 12, GREEN)
    p.dot(18, 12, GREEN)
    p.rect((14, 18, 15, 21), BONE_SH)
    p.rect((17, 18, 18, 21), BONE_SH)
    p.rect((13, 24, 14, 26), BONE_SH)
    p.rect((18, 24, 19, 26), BONE_SH)
    # green aura
    p.dot(4, 8, GREEN)
    p.dot(27, 14, GREEN)
    return p.finish()


def icon_dash():
    p = Pen(32, 32)
    p.poly([(4, 8), (14, 16), (4, 24)], (150, 200, 255, 255))
    p.poly([(12, 8), (22, 16), (12, 24)], CYAN)
    p.poly([(20, 8), (30, 16), (20, 24)], WHITE)
    return p.finish()


def icon_heart():
    p = Pen(24, 24)
    p.ellipse((3, 4, 12, 13), RED)
    p.ellipse((12, 4, 21, 13), RED)
    p.poly([(4, 10), (12, 21), (20, 10)], RED)
    p.ellipse((6, 6, 9, 9), (255, 150, 150, 255))
    return p.finish()


def icon_soul():
    p = Pen(24, 24)
    p.ellipse((5, 3, 19, 18), CYAN_D)
    p.ellipse((7, 5, 17, 16), CYAN)
    p.ellipse((10, 8, 14, 12), WHITE)
    p.poly([(8, 15), (16, 15), (12, 23)], CYAN_D)
    return p.finish()


def icon_essence():
    p = Pen(24, 24)
    p.poly([(12, 2), (21, 10), (12, 22), (3, 10)], MAGENTA_D)
    p.poly([(12, 4), (18, 10), (12, 18), (6, 10)], MAGENTA)
    p.poly([(12, 4), (15, 10), (12, 18), (9, 10)], (240, 200, 255, 255))
    return p.finish()


def icon_scattershot():
    p = Pen(32, 32)
    p.rect((4, 4, 28, 28), (28, 22, 48, 255))
    p.poly([(5, 13), (16, 9), (24, 8), (17, 13)], CYAN)
    p.poly([(5, 16), (18, 16), (27, 16), (19, 19)], BONE)
    p.poly([(5, 19), (17, 23), (24, 24), (16, 19)], CYAN)
    p.dot(25, 8, WHITE)
    p.dot(28, 16, WHITE)
    p.dot(25, 24, WHITE)
    return p.finish()


def icon_lance():
    p = Pen(32, 32)
    p.rect((4, 4, 28, 28), (26, 22, 48, 255))
    p.line([(4, 27), (24, 7)], CYAN_D, 2)
    p.poly([(20, 4), (29, 3), (28, 12)], CYAN)
    p.line([(8, 30), (14, 24)], (150, 220, 255, 255), 1)
    p.line([(2, 24), (8, 18)], (150, 220, 255, 255), 1)
    p.dot(26, 6, WHITE)
    return p.finish()


def icon_nova():
    p = Pen(32, 32)
    p.rect((4, 4, 28, 28), (40, 14, 22, 255))
    p.ellipse((6, 6, 26, 26), RED_D)
    p.ellipse((10, 10, 22, 22), RED)
    p.ellipse((14, 14, 18, 18), (255, 200, 200, 255))
    for i in range(8):
        a = i * math.tau / 8
        p.dot(16 + math.cos(a) * 12, 16 + math.sin(a) * 12, (255, 140, 120, 255), 2)
    return p.finish()


def icon_siphon():
    p = Pen(32, 32)
    p.rect((4, 4, 28, 28), (36, 12, 24, 255))
    p.ellipse((7, 7, 25, 25), RED_D)
    p.ellipse((11, 11, 25, 25), (36, 12, 24, 255))
    p.ellipse((12, 12, 20, 20), RED)
    p.dot(16, 16, (255, 190, 190, 255), 2)
    p.dot(7, 9, RED)
    p.dot(25, 23, RED)
    return p.finish()


def icon_host():
    p = Pen(32, 32)
    p.rect((4, 4, 28, 28), (24, 30, 26, 255))
    for ox in (3, 15):
        p.ellipse((ox, 9, ox + 12, 21), BONE)
        p.rect((ox + 3, 19, ox + 9, 24), BONE)
        p.rect((ox + 3, 13, ox + 5, 16), (20, 16, 30, 255))
        p.rect((ox + 7, 13, ox + 9, 16), (20, 16, 30, 255))
        p.dot(ox + 4, 14, GREEN)
        p.dot(ox + 8, 14, GREEN)
    return p.finish()


def icon_archer():
    p = Pen(32, 32)
    p.rect((4, 4, 28, 28), (28, 24, 40, 255))
    p.ellipse((8, 7, 21, 21), BONE)
    p.rect((11, 19, 18, 24), BONE)
    p.rect((11, 12, 14, 16), (20, 16, 30, 255))
    p.rect((16, 12, 19, 16), (20, 16, 30, 255))
    p.dot(12, 13, GREEN)
    p.dot(17, 13, GREEN)
    for ang in (-60, -30, 0, 30, 60):
        a = math.radians(ang)
        p.dot(25 + math.cos(a) * 5, 16 + math.sin(a) * 11, WOOD, 2)
    p.line([(27, 5), (27, 27)], (220, 210, 190, 255), 0.8)
    return p.finish()


def icon_volley():
    p = Pen(32, 32)
    p.rect((4, 4, 28, 28), (26, 22, 48, 255))
    p.ellipse((5, 19, 13, 27), CYAN_D)
    for ang, ln in ((-34, 14), (-17, 18), (0, 21), (17, 18), (34, 14)):
        a = math.radians(ang - 45)
        x0, y0 = 9, 23
        x1, y1 = x0 + math.cos(a) * ln, y0 + math.sin(a) * ln
        col = BONE if ang == 0 else CYAN
        p.line([(x0, y0), (x1, y1)], col, 2)
        p.dot(x1, y1, WHITE)
    return p.finish()


def icon_rend():
    p = Pen(32, 32)
    p.rect((4, 4, 28, 28), (34, 12, 24, 255))
    p.ellipse((11, 8, 25, 22), BONE_SH)
    p.ellipse((14, 11, 22, 18), (20, 16, 30, 255))
    for off in (0, 4, 8):
        col = (255, 150, 150, 255) if off == 4 else RED
        p.line([(5 + off, 27), (19 + off, 6)], col, 2)
        p.dot(19 + off, 6, RED_D)
    p.dot(25, 25, RED)
    return p.finish()


def icon_colossus():
    p = Pen(32, 32)
    p.rect((4, 4, 28, 28), (24, 22, 42, 255))
    p.rect((5, 19, 9, 28), BONE_SH)
    p.rect((23, 19, 27, 28), BONE_SH)
    p.ellipse((8, 5, 24, 21), BONE)
    p.rect((11, 18, 21, 27), BONE)
    p.rect((12, 10, 16, 15), (20, 16, 30, 255))
    p.rect((17, 10, 21, 15), (20, 16, 30, 255))
    p.dot(13, 12, RED)
    p.dot(18, 12, RED)
    p.line([(9, 5), (12, 2)], (210, 200, 170, 255), 1)
    p.line([(23, 5), (20, 2)], (210, 200, 170, 255), 1)
    p.line([(13, 23), (13, 27)], BONE_SH, 1)
    p.line([(16, 23), (16, 27)], BONE_SH, 1)
    p.line([(19, 23), (19, 27)], BONE_SH, 1)
    return p.finish()


def recolor(img, mapping):
    out = img.copy()
    px = out.load()
    for y in range(out.height):
        for x in range(out.width):
            c = px[x, y]
            key = (c[0], c[1], c[2], 255)
            if key in mapping:
                px[x, y] = mapping[key]
    return out


def boss_regent():
    mapping = {
        P_MAIN: (118, 30, 44, 255),
        P_DARK: (62, 16, 26, 255),
        P_LIGHT: (168, 58, 66, 255),
        P_GLOW: (255, 160, 110, 255),
        MAGENTA: (255, 190, 80, 255),
        MAGENTA_D: (168, 96, 30, 255),
        (255, 210, 255, 255): (255, 240, 200, 255),
    }
    return recolor(boss_sovereign(), mapping)


def bomber():
    p = Pen(32, 32)
    # round ember cask body
    p.ellipse((7, 12, 25, 30), (92, 52, 40, 255))
    p.ellipse((9, 14, 23, 28), EMBER_D)
    p.ellipse((11, 16, 21, 26), EMBER)
    p.ellipse((13, 18, 19, 24), (255, 226, 160, 255))
    # fuse + spark
    p.line([(16, 12), (17, 7), (20, 4)], WOOD_D, 1.6)
    p.dot(21, 3, GOLD, 2)
    p.dot(20, 4, RED, 1.4)
    # eyes
    p.rect((12, 19, 14, 21), (30, 16, 20, 255))
    p.rect((18, 19, 20, 21), (30, 16, 20, 255))
    # legs
    p.rect((11, 28, 14, 31), ASH_D)
    p.rect((18, 28, 21, 31), ASH_D)
    return p.finish()


def acolyte():
    p = Pen(32, 32)
    # teal choir robe
    p.poly([(11, 11), (21, 11), (24, 31), (8, 31)], TEAL_D)
    p.poly([(11, 11), (14, 11), (11, 31), (8, 31)], (20, 64, 66, 255))
    p.rect((13, 21, 19, 23), TEAL)
    # hood
    p.ellipse((10, 3, 22, 16), TEAL)
    p.ellipse((12, 6, 20, 15), (16, 44, 48, 255))
    # pale mask with singing mouth
    p.ellipse((13, 8, 19, 15), BONE)
    p.rect((14, 10, 15, 11), (20, 30, 34, 255))
    p.rect((17, 10, 18, 11), (20, 30, 34, 255))
    p.ellipse((15, 12, 17, 14), (20, 30, 34, 255))
    # halo
    p.d.arc([_sc(8), _sc(0), _sc(24), _sc(10)], 180, 360, fill=GOLD, width=_sc(1.2))
    # hands raised
    p.ellipse((5, 15, 10, 20), BONE)
    p.ellipse((22, 15, 27, 20), BONE)
    return p.finish()


def splitter():
    p = Pen(32, 32)
    # lumpy green husk with a glowing seam
    p.ellipse((7, 9, 25, 30), HUSK)
    p.ellipse((9, 11, 23, 27), HUSK_D)
    p.ellipse((11, 13, 21, 26), HUSK)
    # glowing seam down the middle
    p.line([(16, 4), (15, 12), (17, 20), (15, 28)], GREEN, 1.8)
    p.dot(16, 5, CYAN)
    p.dot(15, 28, CYAN)
    # eyes
    p.dot(12, 15, RED, 2)
    p.dot(20, 15, RED, 2)
    # stubby arms
    p.ellipse((3, 16, 9, 23), HUSK_D)
    p.ellipse((23, 16, 29, 23), HUSK_D)
    # feet
    p.rect((10, 28, 14, 31), HUSK_D)
    p.rect((18, 28, 22, 31), HUSK_D)
    return p.finish()


def boss_choir():
    p = Pen(48, 48)
    # tall teal-black robe
    p.poly([(15, 16), (33, 16), (40, 47), (8, 47)], (28, 70, 86, 255))
    p.poly([(15, 16), (21, 16), (17, 47), (8, 47)], (16, 42, 54, 255))
    p.poly([(30, 16), (33, 16), (40, 47), (34, 47)], (16, 42, 54, 255))
    # golden halo
    p.d.arc([_sc(10), _sc(1), _sc(38), _sc(22)], 180, 360, fill=GOLD, width=_sc(2.0))
    p.dot(24, 1, GOLD, 2)
    # hood
    p.ellipse((13, 5, 35, 27), (28, 70, 86, 255))
    p.ellipse((16, 9, 32, 25), (10, 28, 36, 255))
    # porcelain mask
    p.ellipse((18, 11, 30, 24), BONE)
    p.rect((20, 15, 22, 17), (10, 20, 28, 255))
    p.rect((26, 15, 28, 17), (10, 20, 28, 255))
    p.ellipse((22, 19, 26, 23), (10, 20, 28, 255))
    # floating candles
    for cx, cy in ((4, 22), (43, 18), (7, 38)):
        p.rect((cx, cy, cx + 3, cy + 8), (232, 226, 210, 255))
        p.dot(cx + 1.5, cy - 2, GOLD, 2)
    # raised hands
    p.ellipse((6, 28, 15, 36), BONE)
    p.ellipse((33, 28, 42, 36), BONE)
    return p.finish()


def boss_devourer():
    p = Pen(48, 48)
    # massive maw
    p.ellipse((4, 12, 44, 44), (86, 58, 52, 255))
    p.ellipse((8, 16, 40, 40), (60, 38, 36, 255))
    # gullet
    p.ellipse((15, 23, 33, 39), (28, 14, 18, 255))
    # teeth upper + lower
    for x in (13, 17, 21, 25, 29, 33):
        p.poly([(x, 22), (x + 4, 22), (x + 2, 28)], BONE)
    for x in (14, 18, 22, 26, 30):
        p.poly([(x, 39), (x + 4, 39), (x + 2, 33)], BONE)
    # eye cluster above the maw
    for ex, ey in ((14, 12), (20, 9), (27, 9), (33, 12)):
        p.ellipse((ex, ey, ex + 6, ey + 6), (30, 16, 18, 255))
        p.ellipse((ex + 1, ey + 1, ex + 5, ey + 5), EMBER)
        p.dot(ex + 2, ey + 2, (255, 236, 190, 255))
    # claws
    p.ellipse((0, 26, 10, 36), (86, 58, 52, 255))
    p.ellipse((38, 26, 48, 36), (86, 58, 52, 255))
    p.poly([(1, 34), (4, 42), (7, 34)], BONE)
    p.poly([(40, 34), (43, 42), (46, 34)], BONE)
    # spore clouds
    p.dot(6, 18, MAGENTA_D, 2)
    p.dot(41, 40, MAGENTA_D, 2)
    return p.finish()


def mirror_wraith():
    p = Pen(32, 32)
    # pale blue floating wraith holding a mirror disc
    p.poly([(10, 12), (22, 12), (26, 31), (6, 31)], (72, 92, 128, 255))
    p.poly([(10, 12), (14, 12), (11, 31), (6, 31)], (48, 62, 90, 255))
    p.ellipse((10, 3, 22, 16), (96, 118, 158, 255))
    p.ellipse((12, 6, 20, 15), (26, 36, 58, 255))
    p.dot(14, 10, (210, 240, 255, 255), 2)
    p.dot(18, 10, (210, 240, 255, 255), 2)
    # mirror
    p.ellipse((1, 12, 11, 26), (160, 190, 220, 255))
    p.ellipse((2, 14, 10, 24), (220, 240, 255, 255))
    p.line([(4, 16), (8, 22)], WHITE, 0.8)
    # shards
    p.poly([(24, 16), (27, 18), (24, 22)], CYAN)
    p.poly([(27, 24), (30, 26), (27, 29)], CYAN)
    return p.finish()


def bone_summoner():
    p = Pen(32, 32)
    # hooded bone-robed summoner with staff and raised hand
    p.poly([(10, 11), (22, 11), (25, 31), (7, 31)], (66, 58, 52, 255))
    p.poly([(10, 11), (14, 11), (11, 31), (7, 31)], (44, 38, 34, 255))
    p.rect((12, 20, 20, 22), BONE_SH)
    p.ellipse((10, 3, 22, 16), (82, 72, 64, 255))
    p.ellipse((12, 6, 20, 15), (24, 20, 18, 255))
    p.dot(14, 10, GREEN, 2)
    p.dot(18, 10, GREEN, 2)
    # staff + raised hand
    p.rect((25, 4, 26, 30), WOOD)
    p.ellipse((23, 1, 29, 7), BONE)
    p.dot(25, 3, GREEN)
    p.ellipse((4, 14, 10, 20), BONE)
    p.dot(7, 16, GREEN)
    return p.finish()


def iron_juggernaut():
    p = Pen(32, 32)
    # heavy iron golem
    p.ellipse((7, 8, 25, 26), (88, 94, 116, 255))
    p.ellipse((9, 10, 23, 24), (62, 68, 88, 255))
    p.ellipse((11, 12, 21, 22), (104, 110, 134, 255))
    # shoulders / fists
    p.ellipse((1, 12, 10, 24), (78, 84, 106, 255))
    p.ellipse((22, 12, 31, 24), (78, 84, 106, 255))
    p.dot(5, 18, (220, 230, 255, 255), 1.4)
    p.dot(27, 18, (220, 230, 255, 255), 1.4)
    # head slit eyes
    p.rect((11, 14, 21, 17), (40, 44, 58, 255))
    p.dot(14, 15, CYAN, 1.4)
    p.dot(18, 15, CYAN, 1.4)
    # rivets
    p.dot(12, 11, (180, 190, 215, 255))
    p.dot(20, 11, (180, 190, 215, 255))
    p.dot(16, 22, (180, 190, 215, 255))
    # feet
    p.rect((9, 26, 14, 31), (62, 68, 88, 255))
    p.rect((18, 26, 23, 31), (62, 68, 88, 255))
    return p.finish()


def censer_wraith():
    p = Pen(32, 32)
    # hooded green wraith swinging a smoking censer
    p.poly([(10, 12), (22, 12), (25, 31), (7, 31)], (58, 82, 66, 255))
    p.poly([(10, 12), (14, 12), (11, 31), (7, 31)], (36, 54, 46, 255))
    p.ellipse((10, 3, 22, 16), (74, 102, 82, 255))
    p.ellipse((12, 6, 20, 15), (20, 30, 24, 255))
    p.dot(14, 10, (170, 255, 160, 255), 2)
    p.dot(18, 10, (170, 255, 160, 255), 2)
    # chain + censer
    p.line([(25, 14), (28, 20)], (150, 150, 140, 255), 0.7)
    p.ellipse((24, 20, 30, 27), GOLD)
    p.dot(27, 23, (180, 255, 170, 255), 2)
    # smoke
    p.dot(29, 17, (140, 190, 150, 255), 2)
    p.dot(26, 14, (110, 160, 120, 255), 1.4)
    return p.finish()


def bone_ballista():
    p = Pen(32, 32)
    # skeletal gunner with a bone-launching ballista
    p.poly([(9, 15), (19, 15), (21, 30), (7, 30)], (74, 68, 62, 255))
    p.poly([(9, 15), (12, 15), (9, 30), (7, 30)], (48, 44, 40, 255))
    p.ellipse((10, 4, 20, 15), BONE)
    p.dot(12, 8, (30, 24, 24, 255), 2)
    p.dot(17, 8, (30, 24, 24, 255), 2)
    p.rect((12, 21, 18, 22), (200, 190, 170, 255))
    p.rect((13, 24, 17, 25), (200, 190, 170, 255))
    # ballista bow & bolt
    p.rect((20, 12, 31, 14), WOOD)
    p.rect((20, 10, 22, 17), WOOD_D)
    p.ellipse((25, 6, 31, 20), WOOD_D)
    p.line([(21, 12), (21, 16)], (210, 200, 180, 255), 0.6)
    p.rect((17, 11, 26, 13), BONE_SH)
    p.poly([(26, 9), (31, 12), (26, 15)], STEEL)
    return p.finish()


def thrall():
    p = Pen(32, 32)
    # small hunched clawed thrall
    p.ellipse((10, 14, 22, 26), (108, 86, 78, 255))
    p.ellipse((12, 16, 20, 24), (78, 58, 54, 255))
    p.ellipse((11, 6, 21, 16), (128, 104, 92, 255))
    p.dot(13, 10, (255, 90, 60, 255), 2)
    p.dot(19, 10, (255, 90, 60, 255), 2)
    p.rect((14, 13, 17, 14), (30, 20, 20, 255))
    # claws
    p.poly([(3, 22), (8, 18), (10, 23), (6, 26)], BONE)
    p.poly([(29, 22), (24, 18), (22, 23), (26, 26)], BONE)
    p.rect((11, 25, 14, 30), (72, 56, 50, 255))
    p.rect((18, 25, 21, 30), (72, 56, 50, 255))
    return p.finish()


def boss_tyrant():
    p = Pen(48, 48)
    # towering crowned bone king with a greatsword
    p.poly([(12, 20), (36, 20), (41, 45), (7, 45)], (72, 70, 92, 255))
    p.poly([(12, 20), (19, 20), (14, 45), (7, 45)], (48, 46, 64, 255))
    p.poly([(29, 20), (36, 20), (41, 45), (34, 45)], (48, 46, 64, 255))
    p.rect((18, 32, 30, 36), (30, 26, 34, 255))
    p.rect((23, 30, 26, 38), GOLD)
    p.ellipse((15, 8, 33, 23), BONE)
    p.rect((18, 14, 21, 17), (20, 16, 20, 255))
    p.rect((27, 14, 30, 17), (20, 16, 20, 255))
    p.rect((17, 19, 31, 21), (20, 16, 20, 255))
    # bone spikes on shoulders
    p.poly([(8, 20), (12, 12), (15, 20)], BONE_SH)
    p.poly([(40, 20), (36, 12), (33, 20)], BONE_SH)
    # crown
    p.poly([(15, 8), (17, 2), (20, 7), (24, 1), (28, 7), (31, 2), (33, 8)], GOLD)
    p.dot(24, 6, RED, 2)
    # greatsword
    p.rect((41, 6, 43, 40), (190, 196, 210, 255))
    p.poly([(41, 6), (43, 6), (42, 1)], (220, 226, 240, 255))
    p.rect((38, 38, 46, 40), GOLD)
    p.rect((41, 40, 43, 45), WOOD_D)
    return p.finish()


def boss_widow():
    p = Pen(48, 48)
    # ashen spider-widow with a red hourglass and too many legs
    legs = [((10, 26), (2, 18)), ((10, 28), (1, 30)), ((11, 31), (4, 42)), ((38, 26), (46, 18)), ((38, 28), (47, 30)), ((37, 31), (44, 42))]
    for a, b in legs:
        p.line([a, b], (74, 66, 84, 255), 1.6)
        p.dot(b[0], b[1], (120, 110, 136, 255), 1.6)
    p.ellipse((13, 16, 35, 38), (60, 52, 70, 255))
    p.ellipse((16, 19, 32, 35), (86, 76, 98, 255))
    p.ellipse((16, 8, 32, 22), (104, 92, 116, 255))
    # eyes
    for ex, ey in [(20, 14), (24, 12), (28, 14), (22, 17), (26, 17)]:
        p.dot(ex, ey, RED, 2.2)
    # hourglass mark
    p.poly([(22, 24), (26, 24), (24, 28)], RED)
    p.poly([(22, 34), (26, 34), (24, 30)], RED)
    # veil
    p.poly([(14, 8), (34, 8), (30, 5), (18, 5)], (200, 190, 210, 255))
    return p.finish()


ADV_BASES = [
    ((70, 82, 110), (46, 54, 78), (120, 90, 50), (222, 190, 160), GOLD, "shield"),
    ((140, 60, 40), (92, 34, 26), (40, 26, 20), (222, 180, 150), EMBER, "staff"),
    ((48, 56, 70), (28, 34, 46), (40, 30, 30), (214, 180, 150), (200, 210, 220), "dagger"),
    ((56, 86, 54), (34, 54, 36), (92, 62, 36), (218, 186, 150), (200, 170, 90), "bow"),
    ((216, 204, 170), (170, 158, 128), (120, 96, 60), (224, 192, 164), GOLD, "mace"),
    ((110, 70, 50), (72, 44, 32), (150, 70, 40), (206, 168, 132), (180, 50, 40), "axe"),
    ((74, 64, 80), (48, 40, 54), (30, 26, 30), (196, 178, 170), RED, "dagger"),
    ((90, 60, 110), (58, 36, 74), (220, 210, 190), (220, 188, 160), (220, 200, 120), "sword"),
    ((40, 36, 56), (24, 20, 38), (30, 26, 40), (200, 196, 186), GREEN, "skull"),
    ((52, 44, 120), (32, 26, 84), (210, 210, 235), (222, 196, 180), CYAN, "orb"),
    ((96, 52, 52), (62, 30, 30), (200, 160, 80), (214, 176, 142), (230, 90, 60), "axe"),
    ((44, 78, 92), (26, 48, 60), (210, 200, 190), (206, 172, 146), CYAN, "staff"),
]


def _shift(c, dr, dg, db):
    alpha = c[3] if len(c) > 3 else 255
    return (max(0, min(255, c[0] + dr)), max(0, min(255, c[1] + dg)), max(0, min(255, c[2] + db)), alpha)


def adv_look(index):
    robe, robe_d, hair, skin, accent, gear = ADV_BASES[index % 12]
    v = index // 12
    gears = ["sword", "staff", "bow", "shield", "mace", "dagger", "axe", "orb", "skull"]
    if v == 1:
        robe = _shift(robe, 30, 8, -10)
        robe_d = _shift(robe_d, 20, 6, -6)
        hair = _shift(hair, 30, 12, 0)
        skin = _shift(skin, 8, -6, -10)
        accent = _shift(accent, -30, 25, 25)
        gear = gears[(index + 3) % len(gears)]
    elif v == 2:
        robe = _shift(robe, -20, 14, 30)
        robe_d = _shift(robe_d, -12, 10, 20)
        hair = _shift(hair, -15, 22, 28)
        skin = _shift(skin, -16, -6, 4)
        accent = _shift(accent, 25, -10, 35)
        gear = gears[(index + 5) % len(gears)]
    return human_class(robe, robe_d, hair, skin, accent, gear)


def emblem():
    p = Pen(96, 96)
    # dark crest disc
    p.ellipse((4, 4, 92, 92), (26, 18, 44, 255))
    p.ellipse((10, 10, 86, 86), (44, 30, 74, 255))
    p.ellipse((16, 16, 80, 80), (18, 12, 32, 255))
    # crossed bone ring
    for i in range(16):
        a = i * math.tau / 16
        x = 48 + math.cos(a) * 38
        y = 48 + math.sin(a) * 38
        p.dot(x, y, (90, 70, 130, 255), 3)
    # hood
    p.ellipse((20, 18, 76, 82), P_MAIN)
    p.ellipse((28, 28, 68, 74), P_DARK)
    # crown
    for cx in (28, 40, 52, 64):
        p.poly([(cx, 20), (cx + 4, 4), (cx + 8, 20)], GOLD)
    p.rect((26, 18, 70, 24), GOLD_D)
    # skull
    p.ellipse((32, 34, 64, 66), BONE)
    p.rect((36, 60, 60, 68), BONE)
    p.ellipse((36, 44, 46, 54), (18, 12, 32, 255))
    p.ellipse((50, 44, 60, 54), (18, 12, 32, 255))
    p.dot(39, 46, CYAN, 3)
    p.dot(53, 46, CYAN, 3)
    p.rect((46, 56, 50, 62), BONE_SH)
    p.rect((42, 64, 44, 70), BONE_SH)
    p.rect((52, 64, 54, 70), BONE_SH)
    return p.finish()


# ----------------------------------------------------------------------------
# main
# ----------------------------------------------------------------------------
def main():
    save(human(), "human.png")
    save(human_class((70, 82, 110, 255), (46, 54, 78, 255), (120, 90, 50, 255), (222, 190, 160, 255), GOLD, "shield"), "class_knight.png")
    save(human_class((140, 60, 40, 255), (92, 34, 26, 255), (40, 26, 20, 255), (222, 180, 150, 255), EMBER, "staff"), "class_pyromancer.png")
    save(human_class((48, 56, 70, 255), (28, 34, 46, 255), (40, 30, 30, 255), (214, 180, 150, 255), (200, 210, 220, 255), "dagger"), "class_rogue.png")
    save(human_class((56, 86, 54, 255), (34, 54, 36, 255), (92, 62, 36, 255), (218, 186, 150, 255), (200, 170, 90, 255), "bow"), "class_ranger.png")
    save(human_class((216, 204, 170, 255), (170, 158, 128, 255), (120, 96, 60, 255), (224, 192, 164, 255), GOLD, "mace"), "class_cleric.png")
    save(human_class((110, 70, 50, 255), (72, 44, 32, 255), (150, 70, 40, 255), (206, 168, 132, 255), (180, 50, 40, 255), "axe"), "class_barbarian.png")
    save(human_class((74, 64, 80, 255), (48, 40, 54, 255), (30, 26, 30, 255), (196, 178, 170, 255), RED, "dagger"), "class_wretch.png")
    save(human_class((90, 60, 110, 255), (58, 36, 74, 255), (220, 210, 190, 255), (220, 188, 160, 255), (220, 200, 120, 255), "sword"), "class_duelist.png")
    save(human_class((40, 36, 56, 255), (24, 20, 38, 255), (30, 26, 40, 255), (200, 196, 186, 255), GREEN, "skull"), "class_necromancer.png")
    save(human_class((52, 44, 120, 255), (32, 26, 84, 255), (210, 210, 235, 255), (222, 196, 180, 255), CYAN, "orb"), "class_sorcerer.png")
    save(human_class((96, 52, 52, 255), (62, 30, 30, 255), (200, 160, 80, 255), (214, 176, 142, 255), (230, 90, 60, 255), "axe"), "class_berserker.png")
    save(mirror_wraith(), "enemy_mirror.png")
    save(bone_summoner(), "enemy_summoner.png")
    save(iron_juggernaut(), "enemy_juggernaut.png")
    save(censer_wraith(), "enemy_censer.png")
    save(bone_ballista(), "enemy_ballista.png")
    save(thrall(), "enemy_thrall.png")
    save(boss_tyrant(), "boss_tyrant.png")
    save(boss_widow(), "boss_widow.png")
    for i in range(36):
        save(adv_look(i), "adv_%02d.png" % i)
    save(lich(), "lich.png")
    save(husk(), "enemy_husk.png")
    save(shambler(), "enemy_shambler.png")
    save(warden(), "enemy_warden.png")
    save(stalker(), "enemy_stalker.png")
    save(leech(), "enemy_leech.png")
    save(reaver(), "enemy_reaver.png")
    save(minion_skeleton(), "minion_skeleton.png")
    save(minion_archer(), "minion_archer.png")
    save(boss_warden(), "boss_warden.png")
    save(boss_sovereign(), "boss_sovereign.png")
    save(bolt(), "bolt.png")
    save(orb(), "orb.png")
    save(arrow(), "arrow.png")
    save(soul(), "soul.png")
    save(torch(), "torch.png")
    save(dust(), "dust.png")
    save(shadow(), "shadow.png")
    save(glow(), "glow.png")
    save(vignette(), "vignette.png")
    save(hub_bg(), "hub_bg.png")
    save(door(False), "door_closed.png")
    save(door(True), "door_open.png")
    save(pillar(), "pillar.png")
    save(tombstone(), "tombstone.png")
    save(chest(), "chest.png")
    save(shrine(), "shrine.png")
    save(trap(), "trap.png")
    save(boss_regent(), "boss_regent.png")
    save(bomber(), "enemy_bomber.png")
    save(acolyte(), "enemy_acolyte.png")
    save(splitter(), "enemy_splitter.png")
    save(boss_choir(), "boss_choir.png")
    save(boss_devourer(), "boss_devourer.png")
    save(icon_scattershot(), "icon_scattershot.png")
    save(icon_lance(), "icon_lance.png")
    save(icon_nova(), "icon_nova.png")
    save(icon_siphon(), "icon_siphon.png")
    save(icon_host(), "icon_host.png")
    save(icon_archer(), "icon_archer.png")
    save(icon_volley(), "icon_volley.png")
    save(icon_rend(), "icon_rend.png")
    save(icon_colossus(), "icon_colossus.png")
    save(icon_bolt(), "icon_bolt.png")
    save(icon_drain(), "icon_drain.png")
    save(icon_raise(), "icon_raise.png")
    save(icon_dash(), "icon_dash.png")
    save(icon_heart(), "icon_heart.png")
    save(icon_soul(), "icon_soul.png")
    save(icon_essence(), "icon_essence.png")
    save(emblem(), "emblem.png")
    for v in range(5):
        save(room_bg(v), "room_bg_%d.png" % v)
    # project icon + contact sheet
    save(emblem().resize((128, 128), Image.NEAREST), "../icon.png")
    print("generated", len(os.listdir(OUT)), "files")


if __name__ == "__main__":
    main()
