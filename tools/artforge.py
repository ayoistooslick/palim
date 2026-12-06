#!/usr/bin/env python3
"""PALIM art forge.

Everything the platformer renders that is not Kenney's CC0 pack is generated
here, from code, so it is original work owned by the project and reproducible:

    python3 tools/artforge.py

Outputs
-------
assets/palim/art/hero_sheet.png    16x16... posed sprite sheet of the player
assets/palim/art/hero.json         animation manifest (frame indices, fps)
assets/palim/art/portrait.png      HUD portrait crop
assets/palim/bg/<district>_<layer>.png   three parallax strips per district
assets/palim/sheets/tiles_<district>.png recoloured Kenney tile sheets

The art direction is "risograph West Africa": flat ink-block colour, warm paper
grain, chunky dark outlines, and a two-colour overprint. District backdrops are
paper-cut silhouettes of real PALIM landmarks rather than generic hills.
"""

from __future__ import annotations

import json
import math
import os
import random

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART = os.path.join(ROOT, "assets", "palim", "art")
BG = os.path.join(ROOT, "assets", "palim", "bg")
SHEETS = os.path.join(ROOT, "assets", "palim", "sheets")
KENNEY = os.path.join(ROOT, "assets", "kenney", "new-platformer", "sheets")

INK = (12, 14, 22, 255)
PAPER = (246, 241, 228, 255)


def ensure_dirs() -> None:
    for path in (ART, BG, SHEETS):
        os.makedirs(path, exist_ok=True)


# ---------------------------------------------------------------------------
# Drawing helpers (all coordinates are in "cell units", scaled by S)
# ---------------------------------------------------------------------------


class Canvas:
    """Supersampled RGBA canvas with world coordinates in cell units."""

    def __init__(self, w: float, h: float, scale: int = 4, bg=(0, 0, 0, 0)):
        self.s = scale
        self.w = int(w)
        self.h = int(h)
        self.image = Image.new("RGBA", (self.w * scale, self.h * scale), bg)
        self.d = ImageDraw.Draw(self.image)

    def p(self, pt):
        return (pt[0] * self.s, pt[1] * self.s)

    def poly(self, points, fill, outline=None, width=0.0):
        pts = [self.p(p) for p in points]
        self.d.polygon(pts, fill=fill)
        if outline is not None and width > 0:
            self.d.line(pts + [pts[0]], fill=outline, width=int(width * self.s), joint="curve")

    def ellipse(self, box, fill, outline=None, width=0.0):
        x0, y0, x1, y1 = [v * self.s for v in box]
        self.d.ellipse((x0, y0, x1, y1), fill=fill, outline=outline,
                       width=int(width * self.s) if outline else 0)

    def rect(self, box, fill, outline=None, width=0.0, radius=0.0):
        x0, y0, x1, y1 = [v * self.s for v in box]
        if radius:
            self.d.rounded_rectangle((x0, y0, x1, y1), radius=radius * self.s,
                                     fill=fill, outline=outline,
                                     width=int(width * self.s) if outline else 0)
        else:
            self.d.rectangle((x0, y0, x1, y1), fill=fill, outline=outline,
                             width=int(width * self.s) if outline else 0)

    def cap(self, p0, p1, r, fill, outline=INK, ol=2.4):
        """A round-capped limb: outline capsule then fill capsule."""
        if outline is not None:
            self.d.line([self.p(p0), self.p(p1)], fill=outline,
                        width=int((r + ol) * 2 * self.s))
            for q in (p0, p1):
                x, y = self.p(q)
                rr = (r + ol) * self.s
                self.d.ellipse((x - rr, y - rr, x + rr, y + rr), fill=outline)
        self.d.line([self.p(p0), self.p(p1)], fill=fill, width=int(r * 2 * self.s))
        for q in (p0, p1):
            x, y = self.p(q)
            rr = r * self.s
            self.d.ellipse((x - rr, y - rr, x + rr, y + rr), fill=fill)

    def arc(self, box, start, end, fill, width):
        x0, y0, x1, y1 = [v * self.s for v in box]
        self.d.arc((x0, y0, x1, y1), start, end, fill=fill, width=int(width * self.s))

    def finish(self, size=None) -> Image.Image:
        if size is None:
            size = (self.w, self.h)
        return self.image.resize(size, Image.LANCZOS)


def add(a, b):
    return (a[0] + b[0], a[1] + b[1])


def limb(origin, a1, a2, l1, l2):
    """Forward kinematics. Angles in degrees, 0 = straight down, + = forward."""
    r1 = math.radians(a1)
    p1 = (origin[0] + math.sin(r1) * l1, origin[1] + math.cos(r1) * l1)
    r2 = math.radians(a1 + a2)
    p2 = (p1[0] + math.sin(r2) * l2, p1[1] + math.cos(r2) * l2)
    return p1, p2


# ---------------------------------------------------------------------------
# The player: Adaeze, a WAEC candidate with a wrapper, gele and satchel
# ---------------------------------------------------------------------------

SKIN = (122, 74, 44, 255)
SKIN_DARK = (94, 55, 32, 255)
SKIN_LIGHT = (150, 96, 60, 255)
INDIGO = (43, 58, 143, 255)
INDIGO_DARK = (28, 38, 102, 255)
OCHRE = (228, 160, 60, 255)
OCHRE_DARK = (190, 124, 40, 255)
CREAM = (244, 234, 213, 255)
WRAP = (216, 88, 70, 255)


def _torso_points(hip, neck, lean):
    """A tapered torso quad, wider at the shoulders, leaning with the run."""
    hx, hy = hip
    nx, ny = neck
    dx, dy = nx - hx, ny - hy
    length = max(math.hypot(dx, dy), 0.001)
    px, py = -dy / length, dx / length  # perpendicular
    w_hip, w_chest = 9.0, 10.5
    return [
        (hx + px * w_hip, hy + py * w_hip),
        (nx + px * w_chest, ny + py * w_chest),
        (nx - px * w_chest, ny - py * w_chest),
        (hx - px * w_hip, hy - py * w_hip),
    ]


def _pattern(img: Image.Image, torso_pts, scale: int, phase: float = 0.0):
    """Ochre adire diamonds printed onto the wrapper, clipped to the torso."""
    mask = Image.new("L", img.size, 0)
    md = ImageDraw.Draw(mask)
    md.polygon([(x * scale, y * scale) for x, y in torso_pts], fill=255)
    layer = Image.new("RGBA", img.size, (0, 0, 0, 0))
    ld = ImageDraw.Draw(layer)
    xs = [p[0] for p in torso_pts]
    ys = [p[1] for p in torso_pts]
    step = 9.0
    x = min(xs) - step
    while x < max(xs) + step:
        y = min(ys) - step
        while y < max(ys) + step:
            off = ((x + y + phase) * 0.5) % step
            cx, cy = (x + off) * scale, (y + off) * scale
            r = 2.5 * scale
            ld.polygon([(cx, cy - r), (cx + r, cy), (cx, cy + r), (cx - r, cy)], fill=OCHRE)
            y += step
        x += step
    layer.putalpha(ImageChops.multiply(layer.getchannel("A"), mask))
    img.alpha_composite(layer)


def render_hero(pose: dict, scale: int = 4) -> Image.Image:
    c = Canvas(96, 96, scale)
    ground = 90.0

    hip = pose.get("hip", (46.0, 61.0))
    lean = pose.get("lean", 6.0)
    torso_len = 21.0
    neck = (hip[0] + math.sin(math.radians(lean)) * torso_len,
            hip[1] - math.cos(math.radians(lean)) * torso_len)
    head_c = add(neck, (pose.get("head", (0.0, 0.0))[0], -11.0 + pose.get("head", (0.0, 0.0))[1]))

    legs = pose.get("legs", ((16, -6), (-16, -8)))
    arms = pose.get("arms", ((-18, -12), (22, -22)))
    thigh, shin = 14.0, 14.0

    # Solve leg endpoints first so the pose can be grounded.
    leg_pts = []
    for i, (a1, a2) in enumerate(legs):
        h = add(hip, ((i - 0.5) * 7.0, 0.0))
        knee, foot = limb(h, a1, a2, thigh, shin)
        leg_pts.append((h, knee, foot))

    lowest = max(p[2][1] for p in leg_pts)
    dy = ground - (lowest + 3.6) if pose.get("ground", True) else 0.0
    if pose.get("ground", True):
        hip = add(hip, (0.0, dy))
        neck = add(neck, (0.0, dy))
        head_c = add(head_c, (0.0, dy))
        leg_pts = [(add(h, (0, dy)), add(k, (0, dy)), add(f, (0, dy))) for h, k, f in leg_pts]

    torso_pts = _torso_points(hip, neck, lean)

    # --- back leg and arm -------------------------------------------------
    h, knee, foot = leg_pts[1]
    c.cap(h, knee, 5.0, SKIN_DARK)
    c.cap(knee, foot, 4.0, SKIN_DARK)
    c.ellipse((foot[0] - 6.0, foot[1] - 2.6, foot[0] + 4.6, foot[1] + 3.6), CREAM, INK, 2.0)
    if pose.get("shorts", True):
        c.poly([(hip[0] - 10, hip[1] - 6), (hip[0] + 9, hip[1] - 6),
                (hip[0] + 8, hip[1] + 9), (hip[0] - 9, hip[1] + 9)], CREAM, INK, 2.0)

    sh = add(neck, (-2.0, 2.0))
    elbow, hand = limb(sh, *arms[1], 10.0, 10.0) if len(arms[1]) == 2 else (sh, sh)
    c.cap(sh, elbow, 3.4, SKIN_DARK)
    c.cap(elbow, hand, 3.0, SKIN_DARK)
    c.ellipse((hand[0] - 3.4, hand[1] - 3.4, hand[0] + 3.4, hand[1] + 3.4), SKIN_DARK, INK, 1.8)

    # --- torso ------------------------------------------------------------
    c.poly(torso_pts, INDIGO, INK, 2.6)
    _pattern(c.image, torso_pts, c.s, pose.get("phase", 0.0))

    # satchel strap across the chest
    c.cap(add(neck, (-6.0, 2.0)), add(hip, (7.0, -2.0)), 2.0, OCHRE_DARK, INK, 1.6)
    # wrapper hem
    c.cap(add(hip, (-9.0, 1.0)), add(hip, (9.0, 1.0)), 2.2, OCHRE, INK, 1.4)

    # --- front leg --------------------------------------------------------
    h, knee, foot = leg_pts[0]
    c.cap(h, knee, 5.2, SKIN)
    c.cap(knee, foot, 4.2, SKIN)
    c.ellipse((foot[0] - 6.4, foot[1] - 2.8, foot[0] + 5.0, foot[1] + 3.8), CREAM, INK, 2.0)

    # --- head -------------------------------------------------------------
    hx, hy = head_c
    c.ellipse((hx - 9.5, hy - 9.5, hx + 9.5, hy + 9.5), SKIN, INK, 2.4)
    # ear
    c.ellipse((hx - 10.4, hy - 1.5, hx - 6.4, hy + 4.0), SKIN_DARK, INK, 1.4)
    # eyes, brows and smile, kept clear of the gele
    ex = hx + (1.4 if lean >= 0 else -7.4)
    c.ellipse((ex, hy + 1.6, ex + 2.8, hy + 4.6), PAPER)
    c.ellipse((ex + 0.7, hy + 2.2, ex + 2.3, hy + 4.4), INK)
    c.ellipse((ex + 5.4, hy + 1.6, ex + 8.2, hy + 4.6), PAPER)
    c.ellipse((ex + 6.1, hy + 2.2, ex + 7.7, hy + 4.4), INK)
    c.arc((ex + 0.4, hy + 4.0, ex + 8.0, hy + 9.4), 20, 150, INK, 1.1)
    c.cap((hx + 0.4, hy + 5.2), (hx + 0.4, hy + 6.4), 0.7, SKIN_DARK, None)
    # gele: a wrapped band sitting high on the head, knot and trailing tail
    c.ellipse((hx - 10.4, hy - 12.2, hx + 10.0, hy - 1.2), OCHRE, INK, 2.4)
    c.poly([(hx - 9.8, hy - 8.6), (hx + 9.4, hy - 9.8), (hx + 9.0, hy - 5.2), (hx - 9.6, hy - 4.0)],
           INDIGO_DARK)
    knot = add(head_c, (-9.0, -4.0))
    lift = pose.get("scarf", 0.0)
    c.poly([knot, add(knot, (-11.0, -4.0 + lift)), add(knot, (-9.0, 3.0 + lift)),
            add(knot, (-4.0, 2.0))], OCHRE, INK, 2.0)
    c.ellipse((knot[0] - 3.4, knot[1] - 3.4, knot[0] + 3.4, knot[1] + 3.4), OCHRE_DARK, INK, 1.8)

    # --- front arm --------------------------------------------------------
    sh = add(neck, (2.2, 2.0))
    elbow, hand = limb(sh, *arms[0], 10.0, 10.0) if len(arms[0]) == 2 else (sh, sh)
    c.cap(sh, elbow, 3.6, SKIN)
    c.cap(elbow, hand, 3.2, SKIN)
    c.ellipse((hand[0] - 3.6, hand[1] - 3.6, hand[0] + 3.6, hand[1] + 3.6), SKIN, INK, 1.8)

    return c.finish((96, 96))


def render_ball(angle: float, scale: int = 4, squash: float = 1.0) -> Image.Image:
    """The spin attack: the hero curls into a wheel of wrapper and scarf."""
    c = Canvas(96, 96, scale)
    cx, cy = 48.0, 78.0
    rx, ry = 20.0 * squash, 20.0 / max(squash, 0.6)
    c.ellipse((cx - rx, cy - ry, cx + rx, cy + ry), INDIGO, INK, 3.0)
    # rotating adire wedges
    for i in range(4):
        a = math.radians(angle + i * 90)
        p0 = (cx + math.cos(a) * rx * 0.15, cy + math.sin(a) * ry * 0.15)
        p1 = (cx + math.cos(a - 0.5) * rx * 0.95, cy + math.sin(a - 0.5) * ry * 0.95)
        p2 = (cx + math.cos(a + 0.5) * rx * 0.95, cy + math.sin(a + 0.5) * ry * 0.95)
        c.poly([p0, p1, p2], OCHRE)
    c.ellipse((cx - rx * 0.42, cy - ry * 0.42, cx + rx * 0.42, cy + ry * 0.42), CREAM, INK, 2.0)
    c.ellipse((cx - 5.0, cy - 5.0, cx + 5.0, cy + 5.0), SKIN, INK, 1.6)
    # scarf tail whipping out behind the ball
    tail = math.radians(angle * 0.5)
    kx, ky = cx - rx * 0.8, cy - ry * 0.35
    c.poly([(kx, ky), (kx - 12.0, ky - 3.0 + math.sin(tail) * 4.0),
            (kx - 10.0, ky + 4.0)], OCHRE, INK, 2.0)
    # tucked shoes peeking out
    c.ellipse((cx + rx * 0.35, cy + ry * 0.55, cx + rx * 0.9, cy + ry * 0.95), CREAM, INK, 1.8)
    return c.finish((96, 96))


def hero_frames() -> tuple[Image.Image, dict]:
    cols, rows = 6, 4
    cell = 96
    sheet = Image.new("RGBA", (cols * cell, rows * cell), (0, 0, 0, 0))

    idle_a = dict(hip=(46, 61), lean=4, head=(0, 0), legs=((6, -4), (-7, -6)),
                  arms=((6, -10), (-8, -8)), scarf=0.0, phase=0)
    frames: list[tuple[str, Image.Image]] = []

    # 0-3 idle: a slow breath and a scarf drift
    for i in range(4):
        p = dict(idle_a)
        p["hip"] = (46, 61 + (0.9 if i in (1, 2) else 0.0))
        p["scarf"] = math.sin(i / 4 * math.tau) * 2.4
        p["head"] = (0, 0.4 if i in (1, 2) else 0.0)
        frames.append(("idle", render_hero(p)))

    # 4-9 run cycle: contact, passing, push, mirrored
    run_poses = [
        dict(lean=13, legs=((34, -6), (-30, -54)), arms=((-34, -46), (30, -30)), scarf=3.0),
        dict(lean=11, legs=((16, -10), (-6, -78)), arms=((-18, -34), (16, -20)), scarf=1.0),
        dict(lean=15, legs=((-14, -8), (26, -26)), arms=((10, -22), (-16, -30)), scarf=4.5),
        dict(lean=13, legs=((-30, -54), (34, -6)), arms=((30, -30), (-34, -46)), scarf=3.0),
        dict(lean=11, legs=((-6, -78), (16, -10)), arms=((16, -20), (-18, -34)), scarf=1.0),
        dict(lean=15, legs=((26, -26), (-14, -8)), arms=((-16, -30), (10, -22)), scarf=4.5),
    ]
    for i, p in enumerate(run_poses):
        p = dict(p)
        p["hip"] = (46, 60.5)
        p["phase"] = i * 3.0
        frames.append(("run", render_hero(p)))

    # 10-11 jump rise and fall
    frames.append(("jump", render_hero(dict(lean=8, hip=(46, 61), legs=((26, -16), (-16, -44)),
                                            arms=((-52, -40), (34, -50)), scarf=6.0))))
    frames.append(("fall", render_hero(dict(lean=4, hip=(46, 61), legs=((14, -20), (-10, -30)),
                                            arms=((-26, -22), (18, -26)), scarf=2.0))))

    # 12 skid
    frames.append(("skid", render_hero(dict(lean=-13, hip=(45, 63), legs=((30, -8), (2, -50)),
                                            arms=((-16, -18), (-30, -40)), scarf=-3.0))))

    # 13 look up
    frames.append(("look", render_hero(dict(lean=-4, hip=(46, 61), head=(-1, -1.4),
                                            legs=((4, -2), (-5, -4)), arms=((2, -8), (-6, -6)),
                                            scarf=0.0))))

    # 14-15 victory: both arms up
    frames.append(("victory", render_hero(dict(lean=-3, hip=(46, 61), legs=((4, -2), (-5, -4)),
                                               arms=((-150, -18), (150, -18)), scarf=2.0))))
    frames.append(("victory", render_hero(dict(lean=-1, hip=(46, 60), legs=((6, -4), (-7, -6)),
                                               arms=((-158, -10), (158, -10)), scarf=-1.0))))

    # 16-19 spin ball
    for i in range(4):
        frames.append(("roll", render_ball(i * 26.0)))

    # 20-21 spin dash charge (low, coiled, scarf up)
    frames.append(("charge", render_hero(dict(lean=36, hip=(45, 72), legs=((58, -24), (-34, -68)),
                                              arms=((-24, -10), (-40, -6)), scarf=10.0))))
    frames.append(("charge", render_hero(dict(lean=40, hip=(45, 73), legs=((62, -20), (-30, -70)),
                                              arms=((-30, -6), (-46, -2)), scarf=13.0))))

    # 22-23 hurt
    frames.append(("hurt", render_hero(dict(lean=-22, hip=(47, 63), legs=((22, -30), (-24, -20)),
                                            arms=((-88, -30), (76, -30)), scarf=-8.0))))
    frames.append(("hurt", render_hero(dict(lean=-18, hip=(47, 64), legs=((18, -24), (-20, -16)),
                                            arms=((-70, -24), (60, -24)), scarf=-5.0))))

    # 24-25 talk / greet (used in cut-ins)
    frames.append(("talk", render_hero(dict(lean=2, hip=(46, 61), legit=None) if False else dict(
        lean=2, hip=(46, 61), legs=((4, -2), (-6, -4)), arms=((-40, -70), (-6, -8)), scarf=1.0))))
    frames.append(("talk", render_hero(dict(lean=2, hip=(46, 61), legs=((4, -2), (-6, -4)),
                                            arms=((-30, -60), (-4, -6)), scarf=-1.0))))

    manifest = {
        "frame_size": [cell, cell],
        "columns": cols,
        "animations": {
            "idle": {"frames": [0, 1, 2, 3], "fps": 6.0, "loop": True},
            "run": {"frames": [4, 5, 6, 7, 8, 9], "fps": 15.0, "loop": True},
            "jump": {"frames": [10], "fps": 1.0, "loop": False},
            "fall": {"frames": [11], "fps": 1.0, "loop": False},
            "skid": {"frames": [12], "fps": 1.0, "loop": False},
            "look": {"frames": [13], "fps": 1.0, "loop": False},
            "victory": {"frames": [14, 15], "fps": 5.0, "loop": True},
            "roll": {"frames": [16, 17, 18, 19], "fps": 22.0, "loop": True},
            "charge": {"frames": [20, 21], "fps": 16.0, "loop": True},
            "hurt": {"frames": [22, 23], "fps": 8.0, "loop": True},
            "talk": {"frames": [24, 25], "fps": 4.0, "loop": True},
        },
    }

    for i, (_name, img) in enumerate(frames):
        x, y = (i % cols) * cell, (i // cols) * cell
        sheet.alpha_composite(img, (x, y))
    return sheet, manifest


# ---------------------------------------------------------------------------
# District backdrops: paper-cut landmarks, three depths each
# ---------------------------------------------------------------------------

DISTRICTS = {
    "mathematics": {
        "name": "Oja-Ile",
        "sky": ((86, 150, 214), (250, 226, 190)),
        "glow": (255, 214, 150),
        "far": (128, 158, 186),
        "mid": (64, 96, 122),
        "near": (26, 40, 54),
        "kind": "market",
    },
    "physics": {
        "name": "Ina Ridge",
        "sky": ((40, 78, 128), (226, 202, 196)),
        "glow": (255, 190, 150),
        "far": (104, 120, 152),
        "mid": (58, 68, 96),
        "near": (22, 26, 40),
        "kind": "ridge",
    },
    "chemistry": {
        "name": "Saba Works",
        "sky": ((34, 90, 104), (206, 224, 206)),
        "glow": (250, 224, 150),
        "far": (92, 138, 140),
        "mid": (48, 88, 92),
        "near": (18, 38, 42),
        "kind": "works",
    },
    "biology": {
        "name": "Egan Creek",
        "sky": ((60, 126, 140), (232, 238, 198)),
        "glow": (255, 238, 170),
        "far": (110, 154, 138),
        "mid": (52, 100, 82),
        "near": (18, 44, 38),
        "kind": "creek",
    },
    "english": {
        "name": "Iwe Lane",
        "sky": ((96, 74, 132), (250, 202, 190)),
        "glow": (255, 206, 158),
        "far": (132, 112, 150),
        "mid": (74, 62, 100),
        "near": (30, 24, 44),
        "kind": "lane",
    },
}

W = 1920


def wrapx(draw_fn, x, width=W):
    """Call draw_fn at x, and again off both edges so the strip tiles."""
    for offset in (-width, 0, width):
        draw_fn(x + offset)


def grain(img: Image.Image, amount: int = 12, seed: int = 7) -> Image.Image:
    rng = random.Random(seed)
    small = Image.new("L", (img.width // 3, img.height // 3))
    small.putdata([128 + rng.randint(-amount, amount) for _ in range(small.width * small.height)])
    noise = small.resize(img.size, Image.BILINEAR).convert("RGB")
    rgb = ImageChops.overlay(img.convert("RGB"), noise)
    out = rgb.convert("RGBA")
    out.putalpha(img.getchannel("A"))
    return out


def blend(c1, c2, t):
    return tuple(int(a + (b - a) * t) for a, b in zip(c1[:3], c2[:3]))


def draw_sky(cols, h=420):
    top, bottom = cols["sky"]
    img = Image.new("RGBA", (W, h))
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / max(h - 1, 1)
        d.line([(0, y), (W, y)], fill=blend(top, bottom, t ** 0.9))
    # sun / moon disc with a print-style halo
    sx, sy = int(W * 0.72), int(h * 0.30)
    for r, a in ((150, 22), (110, 28), (78, 44)):
        halo = Image.new("RGBA", (W, h), (0, 0, 0, 0))
        ImageDraw.Draw(halo).ellipse((sx - r, sy - r, sx + r, sy + r),
                                     fill=cols["glow"] + (a,))
        img.alpha_composite(halo)
    d.ellipse((sx - 52, sy - 52, sx + 52, sy + 52), fill=cols["glow"] + (235,))
    return img


def draw_cloud_band(cols, h=260, seed=3):
    rng = random.Random(seed)
    img = Image.new("RGBA", (W, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    colour = blend(cols["sky"][1], (255, 255, 255), 0.55) + (150,)
    for i in range(14):
        cx = rng.randint(0, W)
        cy = rng.randint(28, h - 60)
        scale = rng.uniform(0.6, 1.5)

        def blob(x, cx=cx, cy=cy, scale=scale):
            for j in range(rng.randint(3, 5)):
                w = rng.uniform(50, 110) * scale
                hh = rng.uniform(16, 30) * scale
                ox = rng.uniform(-60, 60) * scale
                d.ellipse((x + ox - w / 2, cy - hh / 2, x + ox + w / 2, cy + hh / 2), fill=colour)
        wrapx(blob, cx)
    return grain(img, 5, seed)


def _palm(d, x, base, h, colour, trunk=None):
    trunk = trunk or blend(colour, (0, 0, 0), 0.2) + (255,)
    d.line([(x, base), (x + h * 0.10, base - h)], fill=trunk, width=max(3, int(h * 0.055)))
    for k in range(6):
        a = math.radians(-160 + k * 28)
        ex = x + h * 0.10 + math.cos(a) * h * 0.34
        ey = base - h + math.sin(a) * h * 0.30
        d.line([(x + h * 0.10, base - h), (ex, ey)], fill=colour, width=max(3, int(h * 0.05)))


def draw_far(cols, h=420, seed=11):
    rng = random.Random(seed)
    img = Image.new("RGBA", (W, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    base = h - 90
    colour = cols["far"] + (255,)
    kind = cols["kind"]

    if kind == "market":
        for i in range(24):
            x = i * 84 + rng.randint(-10, 10)
            bh = rng.randint(50, 150)
            w = rng.randint(54, 100)
            wrapx(lambda xx, bh=bh, w=w: d.rectangle((xx, base - bh, xx + w, base + 130), fill=colour), x)
            if rng.random() < 0.3:
                _palm(d, x + w, base + 20, rng.randint(70, 120), colour)
    elif kind == "ridge":
        # layered hills using periodic sums so the band tiles seamlessly
        for layer, (amp, off, alpha) in enumerate(((120, 40, 210), (86, 96, 255))):
            pts = []
            for i in range(0, W + 8, 8):
                t = i / W * math.tau
                y = base - off - amp * (0.5 + 0.5 * math.sin(t * 2 + layer) * 0.7
                                        + 0.3 * math.sin(t * 5 + 1.7))
                pts.append((i, y))
            d.polygon(pts + [(W, h), (0, h)], fill=blend(cols["far"], cols["sky"][1], 0.15 * layer) + (alpha,))
        # mast silhouette on the ridge
        mx = int(W * 0.30)
        d.line([(mx, base - 30), (mx, base - 330)], fill=colour, width=7)
        for k in range(1, 5):
            yy = base - 30 - k * 62
            d.line([(mx - 26, yy), (mx + 26, yy)], fill=colour, width=3)
            d.line([(mx - 26, yy), (mx, yy - 30)], fill=colour, width=3)
            d.line([(mx + 26, yy), (mx, yy - 30)], fill=colour, width=3)
    elif kind == "works":
        for i in range(10):
            x = i * 200 + rng.randint(-20, 20)
            ch = rng.randint(140, 260)
            w = rng.randint(40, 80)
            wrapx(lambda xx, ch=ch, w=w: d.rectangle((xx, base - ch, xx + w, base + 130), fill=colour), x)
            wrapx(lambda xx, ch=ch, w=w: d.rectangle((xx - 6, base - ch - 12, xx + w + 6, base - ch),
                                                     fill=colour), x)
            if rng.random() < 0.55:
                for k in range(3):
                    r = 26 + k * 16
                    wrapx(lambda xx, ch=ch, w=w, r=r, k=k: d.ellipse(
                        (xx + w / 2 - r, base - ch - 12 - r * 2 - k * 26,
                         xx + w / 2 + r, base - ch - 12 + r * 0.4 - k * 26),
                        fill=colour[:3] + (60,)), x)
    elif kind == "creek":
        for i in range(22):
            x = i * 96 + rng.randint(-16, 16)
            r = rng.randint(50, 96)
            wrapx(lambda xx, r=r: d.ellipse((xx - r, base - r * 1.35, xx + r, base + r * 0.5), fill=colour), x)
            wrapx(lambda xx, r=r: d.rectangle((xx - 4, base - 20, xx + 4, base + 120), fill=colour), x)
    else:  # lane
        for i in range(18):
            x = i * 116 + rng.randint(-14, 14)
            bh = rng.randint(90, 210)
            w = rng.randint(70, 110)
            wrapx(lambda xx, bh=bh, w=w: d.rectangle((xx, base - bh, xx + w, base + 130), fill=colour), x)
            wrapx(lambda xx, bh=bh, w=w: d.polygon(
                [(xx - 8, base - bh), (xx + w / 2, base - bh - 30), (xx + w + 8, base - bh)], fill=colour), x)
            if rng.random() < 0.35:
                wrapx(lambda xx, bh=bh, w=w: d.line(
                    [(xx + w * 0.5, base - bh - 30), (xx + w * 0.5, base - bh - 70)], fill=colour, width=3), x)
    return grain(img, 6, seed)


def draw_mid(cols, h=420, seed=21):
    rng = random.Random(seed)
    img = Image.new("RGBA", (W, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    base = h - 54
    colour = cols["mid"] + (255,)
    light = blend(cols["mid"], cols["glow"], 0.55) + (255,)
    kind = cols["kind"]

    if kind == "market":
        # stalls with striped awnings, a covered market, the Brass Clock
        for i in range(9):
            x = i * 210 + rng.randint(-24, 24)
            y = base - rng.randint(40, 70)
            def stall(xx, y=y):
                d.rectangle((xx, y, xx + 150, base + 120), fill=colour)
                for s in range(5):
                    d.polygon([(xx + s * 30, y), (xx + s * 30 + 30, y),
                               (xx + s * 30 + 34, y - 26), (xx + s * 30 + 4, y - 26)],
                              fill=light if s % 2 == 0 else colour)
                d.line([(xx - 4, y), (xx + 154, y)], fill=colour, width=5)
            wrapx(stall, x)
        # clock tower
        tx = int(W * 0.44)
        d.rectangle((tx - 40, base - 250, tx + 40, base + 120), fill=colour)
        d.rectangle((tx - 52, base - 250, tx + 52, base - 236), fill=light)
        d.polygon([(tx - 56, base - 250), (tx, base - 320), (tx + 56, base - 250)], fill=colour)
        d.ellipse((tx - 26, base - 226, tx + 26, base - 174), fill=light)
        d.ellipse((tx - 26, base - 226, tx + 26, base - 174), outline=colour, width=5)
        d.line([(tx, base - 200), (tx, base - 214)], fill=colour, width=4)
        d.line([(tx, base - 200), (tx + 12, base - 196)], fill=colour, width=4)
        # wire lines with bulbs
        for k in range(3):
            y = base - 120 - k * 34
            d.line([(0, y), (W, y + 8)], fill=colour, width=2)
            for i in range(0, W, 96):
                d.ellipse((i + k * 32 - 4, y - 4 + i * 0.002, i + k * 32 + 4, y + 4 + i * 0.002), fill=light)
    elif kind == "ridge":
        # rock faces, the funicular rail and the rail workshop
        for i in range(8):
            x = i * 260 + rng.randint(-30, 30)
            hh = rng.randint(110, 200)
            def rock(xx, hh=hh):
                d.polygon([(xx - 30, base + 120), (xx + 20, base - hh),
                           (xx + 96, base - hh * 0.72), (xx + 150, base + 120)], fill=colour)
            wrapx(rock, x)
        # funicular: a diagonal track with a small car
        d.line([(0, base + 40), (W * 0.55, base - 210)], fill=colour, width=8)
        d.line([(0, base + 62), (W * 0.55, base - 188)], fill=colour, width=8)
        for k in range(26):
            t = k / 26
            x0 = W * 0.55 * t
            y0 = base + 51 - 199 * t
            d.line([(x0 - 8, y0 + 8), (x0 + 8, y0 - 8)], fill=light, width=4)
        carx, cary = W * 0.36, base - 96
        d.polygon([(carx, cary), (carx + 54, cary - 26), (carx + 54, cary + 22), (carx, cary + 40)], fill=light)
        d.rectangle((carx + 12, cary - 2, carx + 26, cary + 18), fill=colour)
        # workshop shed
        sx = int(W * 0.72)
        d.rectangle((sx, base - 96, sx + 220, base + 120), fill=colour)
        d.polygon([(sx - 16, base - 96), (sx + 110, base - 160), (sx + 236, base - 96)], fill=colour)
    elif kind == "works":
        # dye vats, pipes and gantries
        for i in range(5):
            x = i * 400 + 90
            for row in range(3):
                vx = x + row * 92
                vy = base - 20 - row * 8
                def vat(vx, vy):
                    d.rectangle((vx, vy - 96, vx + 70, vy + 30), fill=colour)
                    d.ellipse((vx, vy - 112, vx + 70, vy - 80), fill=light)
                    d.ellipse((vx, vy - 112, vx + 70, vy - 80), outline=colour, width=4)
                    d.line([(vx + 6, vy - 40), (vx + 64, vy - 40)], fill=light, width=4)
                    d.line([(vx + 6, vy - 20), (vx + 64, vy - 20)], fill=light, width=4)
                wrapx(lambda xx, vy=vy: vat(xx, vy), vx)
            wrapx(lambda xx: d.line([(xx, base - 150), (xx, base - 96)], fill=colour, width=14), x + 30)
        # overhead pipe run
        d.line([(0, base - 210), (W, base - 210)], fill=colour, width=18)
        for i in range(0, W, 160):
            d.rectangle((i, base - 200, i + 14, base - 120), fill=colour)
        d.ellipse((W * 0.62, base - 236, W * 0.62 + 66, base - 170), fill=colour)
    elif kind == "creek":
        # stilt houses and the boardwalk
        for i in range(6):
            x = i * 340 + rng.randint(-20, 20)
            def house(xx):
                d.rectangle((xx, base - 96, xx + 130, base - 10), fill=colour)
                d.polygon([(xx - 14, base - 96), (xx + 65, base - 156), (xx + 144, base - 96)], fill=colour)
                for s in range(3):
                    d.line([(xx + 16 + s * 42, base - 10), (xx + 16 + s * 42, base + 96)], fill=colour, width=0)
                for s in range(4):
                    d.rectangle((xx + 12 + s * 30, base - 74, xx + 24 + s * 30, base - 52), fill=light)
            wrapx(house, x)
        d.rectangle((0, base - 4, W, base + 10), fill=colour)
        for i in range(0, W, 46):
            d.line([(i, base + 6), (i, base + 70)], fill=colour, width=5)
        # mangrove roots
        for i in range(10):
            x = i * 200 + rng.randint(-20, 20)
            for k in range(4):
                a = math.radians(-70 + k * 34)
                def root(xx, a=a):
                    d.line([(xx, base + 40), (xx + math.cos(a) * 80, base + 40 - abs(math.sin(a)) * 110)],
                           fill=colour, width=6)
                wrapx(root, x)
    else:  # lane
        # narrow street: balconies, signage, the Daily Compass press
        for i in range(7):
            x = i * 290 + rng.randint(-20, 20)
            bh = rng.randint(180, 280)
            def building(xx, bh=bh):
                d.rectangle((xx, base - bh, xx + 190, base + 120), fill=colour)
                for r in range(3):
                    for c in range(4):
                        wx = xx + 22 + c * 40
                        wy = base - bh + 28 + r * 46
                        d.rectangle((wx, wy, wx + 26, wy + 32), fill=light)
                d.rectangle((xx - 10, base - bh + 96, xx + 200, base - bh + 108), fill=colour)
            wrapx(building, x)
        # radio mast
        rx = int(W * 0.55)
        d.line([(rx, base + 60), (rx, base - 360)], fill=colour, width=6)
        for k in range(4):
            r = 40 + k * 10
            d.arc((rx - r, base - 300 - k * 26, rx + r, base - 220 - k * 26), 300, 360, light, 4)
            d.arc((rx - r, base - 300 - k * 26, rx + r, base - 220 - k * 26), 180, 240, light, 4)
        # hanging shop signs
        for i in range(12):
            x = i * 170 + 60
            d.line([(x, base - 210), (x, base - 172)], fill=colour, width=3)
            d.rectangle((x - 18, base - 172, x + 22, base - 140), fill=light)
    return grain(img, 6, seed)


def draw_near(cols, h=200, seed=31):
    rng = random.Random(seed)
    img = Image.new("RGBA", (W, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    base = h - 6
    colour = cols["near"] + (255,)
    kind = cols["kind"]

    if kind == "market":
        for i in range(16):
            x = i * 128 + rng.randint(-14, 14)
            def thing(xx):
                d.rectangle((xx, base - 62, xx + 58, base), fill=colour)
                d.ellipse((xx - 6, base - 82, xx + 64, base - 52), fill=colour)
                d.rectangle((xx + 8, base - 30, xx + 50, base - 8), fill=colour)
            wrapx(thing, x)
    elif kind == "ridge":
        for i in range(14):
            x = i * 150 + rng.randint(-20, 20)
            bw = rng.randint(60, 120)
            def rock(xx, bw=bw):
                d.ellipse((xx, base - bw * 0.62, xx + bw, base + 30), fill=colour)
            wrapx(rock, x)
    elif kind == "works":
        for i in range(18):
            x = i * 112 + rng.randint(-10, 10)
            def barrel(xx):
                d.rectangle((xx, base - 66, xx + 44, base), fill=colour)
                d.ellipse((xx, base - 76, xx + 44, base - 56), fill=colour)
                d.line([(xx + 6, base - 44), (xx + 38, base - 44)], fill=cols["mid"] + (255,), width=4)
            wrapx(barrel, x)
    elif kind == "creek":
        for i in range(20):
            x = i * 100 + rng.randint(-8, 8)
            for k in range(4):
                lean = rng.uniform(-10, 10)
                def reed(xx, k=k, lean=lean):
                    d.line([(xx + k * 6, base), (xx + k * 6 + lean, base - rng.randint(60, 110))],
                           fill=colour, width=5)
                wrapx(reed, x)
    else:
        for i in range(16):
            x = i * 126 + rng.randint(-12, 12)
            def lamp(xx):
                d.rectangle((xx, base - 120, xx + 10, base), fill=colour)
                d.polygon([(xx - 12, base - 120), (xx + 22, base - 120), (xx + 16, base - 142),
                           (xx - 6, base - 142)], fill=colour)
                d.ellipse((xx - 8, base - 40, xx + 18, base - 20), fill=colour)
            wrapx(lamp, x)
    return grain(img, 5, seed)


def make_backgrounds():
    for key, cols in DISTRICTS.items():
        draw_sky(cols).save(os.path.join(BG, f"{key}_sky.png"))
        draw_cloud_band(cols).save(os.path.join(BG, f"{key}_clouds.png"))
        draw_far(cols).save(os.path.join(BG, f"{key}_far.png"))
        draw_mid(cols).save(os.path.join(BG, f"{key}_mid.png"))
        draw_near(cols).save(os.path.join(BG, f"{key}_near.png"))
        print("bg", key)


# ---------------------------------------------------------------------------
# District tile palettes: recolour the Kenney tile sheet into the art direction
# ---------------------------------------------------------------------------

# Hue windows in degrees (PIL HSV: 0-255) and the replacement tone per district.
TILE_TONES = {
	# (hue degrees, saturation 0-255, value 0-255) per family. Districts get
	# genuinely different earth, not one brown with a different rim.
	"mathematics": {"grass": (44, 200, 210), "grass_lo": (36, 180, 150),
					"dirt": (14, 120, 96), "stone": (26, 40, 170)},
	"physics": {"grass": (206, 90, 190), "grass_lo": (208, 80, 140),
				"dirt": (22, 110, 70), "stone": (214, 42, 112)},
	"chemistry": {"grass": (86, 120, 185), "grass_lo": (92, 110, 140),
				  "dirt": (168, 70, 82), "stone": (186, 34, 150)},
	"biology": {"grass": (104, 150, 165), "grass_lo": (100, 140, 120),
				"dirt": (36, 110, 74), "stone": (62, 40, 140)},
	"english": {"grass": (282, 95, 195), "grass_lo": (286, 85, 150),
				"dirt": (320, 72, 84), "stone": (272, 44, 92)},
}


def recolour_tiles(district: str, source: Image.Image) -> Image.Image:
    tone = TILE_TONES[district]
    src = source.convert("RGBA")
    hsv = src.convert("HSV")
    out = Image.new("RGBA", src.size)
    sp, op, hp = src.load(), out.load(), hsv.load()
    for y in range(src.height):
        for x in range(src.width):
            r, g, b, a = sp[x, y]
            if a == 0:
                op[x, y] = (0, 0, 0, 0)
                continue
            h, s, v = hp[x, y]
            # greens: grass tops and foliage
            if 40 <= h <= 110 and s > 40:
                t = tone["grass"] if v > 140 else tone["grass_lo"]
                nh, ns, nv = t
                nh = int(nh * 255 / 360)
                op[x, y] = _hsv(nh, min(255, int(ns * (s / 255) * 1.25)), v, a)
            # oranges and browns: soil, whatever its brightness
            elif (h < 46 or h > 232) and s > 22:
                nh, ns, nv = tone["dirt"]
                nh = int(nh * 255 / 360)
                op[x, y] = _hsv(nh, min(255, int(ns * (s / 255) * 1.2)), int(v * 0.92), a)
            # desaturated stone
            elif s < 40 and v > 90:
                nh, ns, nv = tone["stone"]
                nh = int(nh * 255 / 360)
                op[x, y] = _hsv(nh, max(0, int(ns * (v / 255) * 0.8)), v, a)
            else:
                op[x, y] = (r, g, b, a)
    return out


def _hsv(h, s, v, a):
    """HSV triplet (PIL 0-255 hue) to RGBA. Must convert from an HSV image."""
    img = Image.new("HSV", (1, 1))
    img.putpixel((0, 0), (h, s, v))
    r, g, b = img.convert("RGB").getpixel((0, 0))
    return (r, g, b, a)


def make_tilesheets():
    src_path = os.path.join(KENNEY, "spritesheet-tiles-default.png")
    src = Image.open(src_path)
    for district in TILE_TONES:
        out = recolour_tiles(district, src)
        out.save(os.path.join(SHEETS, f"tiles_{district}.png"))
        print("tiles", district)


# ---------------------------------------------------------------------------
# Contact sheet for review
# ---------------------------------------------------------------------------


def contact_sheet(sheet: Image.Image, path: str):
    bg = Image.new("RGBA", (sheet.width * 2, sheet.height * 2), (36, 42, 58, 255))
    bg.alpha_composite(sheet.resize((sheet.width * 2, sheet.height * 2), Image.NEAREST))
    bg.convert("RGB").save(path)


def backdrop_sheet(path: str):
    tiles = []
    for key in DISTRICTS:
        cell = Image.new("RGBA", (640, 250), (0, 0, 0, 255))
        for row, layer in enumerate(("far", "mid", "near")):
            img = Image.open(os.path.join(BG, f"{key}_{layer}.png")).resize((640, 140), Image.LANCZOS)
            cell.alpha_composite(img, (0, row * 56 if row else 0))
        tiles.append(cell)
    out = Image.new("RGBA", (640, 250 * len(tiles)), (0, 0, 0, 255))
    for i, t in enumerate(tiles):
        out.alpha_composite(t, (0, i * 250))
    out.convert("RGB").save(path)


def make_paper(path: str, size: int = 256, seed: int = 99):
    """Tileable paper grain used by the in-game print overlay."""
    rng = random.Random(seed)
    small = Image.new("L", (size // 2, size // 2))
    small.putdata([128 + rng.randint(-17, 17) for _ in range(small.width * small.height)])
    img = small.resize((size, size), Image.BICUBIC)
    fibres = ImageDraw.Draw(img)
    for _ in range(90):
        x = rng.randint(0, size - 1)
        y = rng.randint(0, size - 1)
        fibres.line([(x, y), (x + rng.randint(-6, 6), y + rng.randint(1, 9))],
                    fill=128 + rng.randint(-26, 26), width=1)
    img.save(path)


def make_vignette(path: str, w: int = 640, h: int = 360):
    """Radial darkening with a paper-white centre: cheap, no shader."""
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()
    cx, cy = w / 2, h / 2
    maxd = (cx ** 2 + cy ** 2) ** 0.5
    for y in range(h):
        for x in range(w):
            d = ((x - cx) ** 2 + ((y - cy) * 0.78) ** 2) ** 0.5 / maxd
            a = int(max(0.0, (d - 0.52)) * 150)
            px[x, y] = (8, 10, 20, min(150, a))
    img.save(path)


def _badge_face(path: str, mood: str) -> None:
    """An original PALIM reaction badge. Deliberately not anybody's sticker:
    it is drawn here, shipped offline, and licensed with the rest of the art."""
    S = 4
    size = 512
    img = Image.new("RGBA", (size * S, size * S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    cx = cy = size * S // 2
    ink = (18, 17, 24, 255)
    paper = (246, 240, 223, 255)
    lime = (198, 242, 78, 255)
    mango = (240, 160, 72, 255)
    r = 196 * S
    # printed sticker edge
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=paper, outline=ink, width=10 * S)
    d.ellipse([cx - r + 18 * S, cy - r + 18 * S, cx + r - 18 * S, cy + r - 18 * S], outline=lime, width=6 * S)
    # halo
    d.ellipse([cx - 96 * S, cy - 196 * S, cx + 96 * S, cy - 132 * S], outline=mango, width=9 * S)
    # face
    d.ellipse([cx - 108 * S, cy - 128 * S, cx + 108 * S, cy + 96 * S], fill=(150, 96, 66, 255), outline=ink, width=8 * S)
    # hair
    d.chord([cx - 112 * S, cy - 152 * S, cx + 112 * S, cy - 20 * S], 180, 360, fill=ink)
    if mood == "peace":
        for side in (-1, 1):
            ex = cx + side * 44 * S
            ey = cy - 26 * S
            d.arc([ex - 20 * S, ey - 14 * S, ex + 20 * S, ey + 14 * S], 200, 340, fill=ink, width=7 * S)
        d.arc([cx - 44 * S, cy + 2 * S, cx + 44 * S, cy + 62 * S], 20, 160, fill=ink, width=8 * S)
        d.ellipse([cx + 60 * S, cy - 60 * S, cx + 78 * S, cy - 42 * S], fill=lime, outline=ink, width=3 * S)
    else:
        for side in (-1, 1):
            ex = cx + side * 44 * S
            ey = cy - 26 * S
            d.line([ex - 16 * S, ey - 16 * S, ex + 16 * S, ey + 16 * S], fill=ink, width=8 * S)
            d.line([ex + 16 * S, ey - 16 * S, ex - 16 * S, ey + 16 * S], fill=ink, width=8 * S)
        d.arc([cx - 40 * S, cy + 46 * S, cx + 40 * S, cy + 86 * S], 200, 340, fill=ink, width=8 * S)
        # the shatter
        d.line([cx - 150 * S, cy - 150 * S, cx - 60 * S, cy - 40 * S, cx - 96 * S, cy + 34 * S,
                cx - 30 * S, cy + 150 * S], fill=mango, width=7 * S, joint="curve")
    img = img.resize((size, size), Image.LANCZOS)
    img.save(path)


def make_reactions() -> None:
    _badge_face(os.path.join(ART, "peace.png"), "peace")
    _badge_face(os.path.join(ART, "shatter.png"), "fail")


def main():
    ensure_dirs()
    make_paper(os.path.join(ART, "paper.png"))
    make_vignette(os.path.join(ART, "vignette.png"))
    sheet, manifest = hero_frames()
    sheet.save(os.path.join(ART, "hero_sheet.png"))
    with open(os.path.join(ART, "hero.json"), "w", encoding="utf-8") as fh:
        json.dump(manifest, fh, indent=2)
    # portrait: the head of the idle frame, cropped for HUD use
    portrait = sheet.crop((0, 0, 96, 96)).resize((192, 192), Image.LANCZOS)
    portrait.save(os.path.join(ART, "portrait.png"))
    contact_sheet(sheet, os.path.join(ROOT, "artifacts", "hero_contact.png"))
    make_backgrounds()
    backdrop_sheet(os.path.join(ROOT, "artifacts", "bg_contact.png"))
    make_tilesheets()
    make_reactions()
    print("art forged")


if __name__ == "__main__":
    main()
