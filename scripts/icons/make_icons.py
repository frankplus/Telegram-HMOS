#!/usr/bin/env python3
"""Draw TelegramCJ's icons: a speech bubble with a "CJ" monogram.

The app must not use the official Telegram logo (Telegram API terms 2.4),
so every icon resource that showed it is generated here instead:

  AppScope/resources/base/media/background.png, foreground.png
      the launcher's layered icon (1024 x 1024 layers)
  AppScope/resources/base/media/startIcon.png
      splash screen, QR-code centre, first entry of the icon picker
  entry/src/main/resources/base/media/appicon_*.png
      the other entries of Appearance > App Icon

Needs Pillow and DejaVu Sans Bold. Run from the repository root:
  python3 scripts/icons/make_icons.py
"""
import os
import sys

from PIL import Image, ImageChops, ImageDraw, ImageFont

FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
SS = 4  # supersampling factor for anti-aliasing

# name -> (gradient start, gradient end, bubble colour, letter colour)
# None for the letters means "cut out": the background shows through.
PALETTES = {
    "default":   ("#16C784", "#08756A", "#FFFFFF", None),
    "default_x": ("#0B3D36", "#062421", "#16C784", None),
    "aqua":      ("#45D9EC", "#0E7FB8", "#FFFFFF", None),
    "black":     ("#3A3A3C", "#111113", "#FFFFFF", None),
    "classic":   ("#FF9A44", "#E4572E", "#FFFFFF", None),
    "classic_x": ("#2B1A12", "#120B08", "#FF8A3D", None),
    "filled":    ("#FFFFFF", "#ECEFF1", "#0E9F6E", "#FFFFFF"),
    "filled_x":  ("#FFFFFF", "#ECEFF1", "#E4572E", "#FFFFFF"),
    "premium":   ("#9B5CF6", "#E2489B", "#FFFFFF", None),
    "sunset":    ("#FF5F6D", "#FFB25B", "#FFFFFF", None),
    "turbo":     ("#FFD43B", "#F08C00", "#FFFFFF", None),
}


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


def bubble_mask(size):
    """Speech bubble covering the central ~60%: the layered-icon safe zone."""
    s = size * SS
    m = Image.new("L", (s, s), 0)
    d = ImageDraw.Draw(m)
    left, top, right, bottom = 0.20 * s, 0.24 * s, 0.80 * s, 0.68 * s
    d.rounded_rectangle((left, top, right, bottom), radius=0.14 * s, fill=255)
    # Tail at the bottom left, pointing down and outwards.
    d.polygon([(0.30 * s, bottom - 0.05 * s), (0.46 * s, bottom - 0.02 * s),
               (0.26 * s, 0.80 * s)], fill=255)
    return m


def letters_mask(size):
    s = size * SS
    m = Image.new("L", (s, s), 0)
    d = ImageDraw.Draw(m)
    font = ImageFont.truetype(FONT, int(0.27 * s))
    text = "CJ"
    x0, y0, x1, y1 = d.textbbox((0, 0), text, font=font)
    cx, cy = 0.50 * s, 0.46 * s  # centre of the bubble body
    d.text((cx - (x0 + x1) / 2, cy - (y0 + y1) / 2), text, font=font, fill=255)
    return m


def down(mask, size):
    return mask.resize((size, size), Image.LANCZOS)


def foreground(size, palette):
    """The bubble layer alone, transparent around it."""
    _, end, bubble, letters = PALETTES[palette]
    b, t = bubble_mask(size), letters_mask(size)
    layer = Image.new("RGBA", (size * SS, size * SS), rgb(bubble) + (0,))
    if letters is None:
        alpha = ImageChops.subtract(b, t)
        layer.putalpha(alpha)
    else:
        layer.putalpha(b)
        ink = Image.new("RGBA", layer.size, rgb(letters) + (255,))
        layer = Image.composite(ink, layer, t)
    return layer.resize((size, size), Image.LANCZOS)


def composite(size, palette, shape="circle"):
    start, end, _, _ = PALETTES[palette]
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
    start, end, _, _ = PALETTES["default"]
    gradient(1024, start, end).save(os.path.join(app, "background.png"))
    foreground(1024, "default").save(os.path.join(app, "foreground.png"))
    composite(144, "default").save(os.path.join(app, "startIcon.png"))
    for name in PALETTES:
        if name == "default":
            continue
        composite(180, name).save(os.path.join(entry, f"appicon_{name}.png"))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else ".")
