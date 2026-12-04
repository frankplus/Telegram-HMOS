#!/usr/bin/env python3
"""Draw TelegramCJ's icons: an origami paper plane climbing on a dashed trail.

The app must not use the official Telegram logo (Telegram API terms 2.4),
so every icon resource that showed it is generated here instead. The plane
is deliberately not Telegram's: a three-facet folded plane climbing steeply,
with a curved dashed trail, on green/teal rather than a flat white plane
flying right on blue.

  AppScope/resources/base/media/background.png, foreground.png
      the launcher's layered icon (1024 x 1024 layers)
  AppScope/resources/base/media/startIcon.png
      splash screen, QR-code centre, first entry of the icon picker
  entry/src/main/resources/base/media/appicon_*.png
      the other entries of Appearance > App Icon

Needs Pillow. Run from the repository root:
  python3 scripts/icons/make_icons.py
"""
import math
import os
import sys

from PIL import Image, ImageDraw

SS = 4  # supersampling factor for anti-aliasing

# name -> (gradient start, gradient end, upper wing, lower wing, keel, trail)
PALETTES = {
    "default":   ("#16C784", "#08756A", "#FFFFFF", "#D2F5E6", "#8FDCC0", "#FFFFFF"),
    "default_x": ("#0B3D36", "#062421", "#3BE3A0", "#22B981", "#14805C", "#3BE3A0"),
    "aqua":      ("#45D9EC", "#0E7FB8", "#FFFFFF", "#D4F3FA", "#8CCFE6", "#FFFFFF"),
    "black":     ("#3A3A3C", "#111113", "#FFFFFF", "#D9D9DE", "#9A9AA2", "#FFFFFF"),
    "classic":   ("#FF9A44", "#E4572E", "#FFFFFF", "#FFE3CF", "#F6B08A", "#FFFFFF"),
    "classic_x": ("#2B1A12", "#120B08", "#FF9A44", "#E4732E", "#A84A1C", "#FF9A44"),
    "filled":    ("#FFFFFF", "#ECEFF1", "#16C784", "#0E9F6E", "#08756A", "#16C784"),
    "filled_x":  ("#FFFFFF", "#ECEFF1", "#FF8A3D", "#E4572E", "#B23A1A", "#FF8A3D"),
    "premium":   ("#9B5CF6", "#E2489B", "#FFFFFF", "#F1DDF7", "#D7A6E6", "#FFFFFF"),
    "sunset":    ("#FF5F6D", "#FFB25B", "#FFFFFF", "#FFE1D6", "#F7B39E", "#FFFFFF"),
    "turbo":     ("#FFD43B", "#F08C00", "#FFFFFF", "#FFF0C7", "#F5C46A", "#FFFFFF"),
}

# The plane, in units of the icon's side (y grows downwards). It sits in the
# central ~60% so the launcher's mask never clips it.
NOSE = (0.78, 0.22)
WING_TIP = (0.22, 0.44)   # upper wing
FOLD = (0.47, 0.53)       # where the wings meet the keel
LOWER_TIP = (0.57, 0.78)  # lower wing
KEEL = (0.43, 0.64)       # bottom of the keel


def rgb(hex_colour):
    h = hex_colour.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def gradient(size, start, end):
    """Diagonal gradient, top-left to bottom-right."""
    a, b = rgb(start), rgb(end)
    small = Image.new("RGB", (256, 256))
    px = small.load()
    for y in range(256):
        for x in range(256):
            t = (x + y) / 510
            px[x, y] = tuple(round(a[i] + (b[i] - a[i]) * t) for i in range(3))
    return small.resize((size, size), Image.BILINEAR)


def down(mask, size):
    return mask.resize((size, size), Image.LANCZOS)


def trail_points(n=200):
    """Quadratic Bezier from behind the keel, sweeping down to the left."""
    p0, p1, p2 = (0.40, 0.68), (0.34, 0.88), (0.17, 0.80)
    pts = []
    for i in range(n + 1):
        t = i / n
        x = (1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * p1[0] + t * t * p2[0]
        y = (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * p1[1] + t * t * p2[1]
        pts.append((x, y))
    return pts


def foreground(size, palette):
    """The plane and its trail, transparent around them."""
    _, _, upper, lower, keel, trail = PALETTES[palette]
    s = size * SS
    layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    P = lambda pt: (pt[0] * s, pt[1] * s)

    # Dashed trail: dashes shrink and fade towards its end.
    pts = trail_points()
    lengths = [0.0]
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        lengths.append(lengths[-1] + math.hypot(x1 - x0, y1 - y0))
    total, dash, gap = lengths[-1], 0.045, 0.035
    r, g, b = rgb(trail)
    start = 0.0
    while start < total:
        seg = [P(p) for p, l in zip(pts, lengths) if start <= l <= start + dash]
        frac = start / total
        if len(seg) > 1:
            d.line(seg, fill=(r, g, b, round(235 * (1 - 0.6 * frac))),
                   width=max(1, round(s * 0.028 * (1 - 0.45 * frac))), joint="curve")
        start += dash + gap

    d.polygon([P(FOLD), P(KEEL), P(LOWER_TIP)], fill=rgb(keel) + (255,))
    d.polygon([P(NOSE), P(FOLD), P(LOWER_TIP)], fill=rgb(lower) + (255,))
    d.polygon([P(NOSE), P(WING_TIP), P(FOLD)], fill=rgb(upper) + (255,))
    return layer.resize((size, size), Image.LANCZOS)


def composite(size, palette, shape="circle"):
    start, end = PALETTES[palette][:2]
    img = gradient(size, start, end).convert("RGBA")
    img.alpha_composite(foreground(size, palette))
    if shape == "circle":
        m = Image.new("L", (size * SS, size * SS), 0)
        ImageDraw.Draw(m).ellipse((0, 0, size * SS - 1, size * SS - 1), fill=255)
        img.putalpha(down(m, size))
    return img


def main(root):
    app = os.path.join(root, "AppScope/resources/base/media")
    entry = os.path.join(root, "entry/src/main/resources/base/media")
    start, end = PALETTES["default"][:2]
    gradient(1024, start, end).save(os.path.join(app, "background.png"))
    foreground(1024, "default").save(os.path.join(app, "foreground.png"))
    composite(144, "default").save(os.path.join(app, "startIcon.png"))
    for name in PALETTES:
        if name == "default":
            continue
        composite(180, name).save(os.path.join(entry, f"appicon_{name}.png"))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else ".")
