"""Generates NutriTrack launcher-icon and splash artwork.

The artwork matches the in-app NutriTrackBrandLogo widget: a blue gradient
tile (#1D4ED8 -> #3B82F6), the Material `eco_rounded` leaf in white, a soft
white ring top-right and a green accent dot bottom-right.

Usage:  python scripts/generate_app_icons.py <path-to-materialicons-regular.otf>
Output: assets/icon/*.png (consumed by flutter_launcher_icons and
        flutter_native_splash, see pubspec.yaml).
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFont

BLUE_DARK = (0x1D, 0x4E, 0xD8)
BLUE_LIGHT = (0x3B, 0x82, 0xF6)
GREEN = (0x10, 0xB9, 0x81)
LEAF_CODEPOINT = 0xF6F2  # Icons.eco_rounded
SS = 4  # supersampling factor for smooth edges
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "icon")


def gradient(size):
    """Diagonal top-left -> bottom-right gradient, like the Flutter widget."""
    img = Image.new("RGB", (size, size))
    px = img.load()
    for y in range(size):
        for x in range(size):
            t = (x + y) / (2 * (size - 1))
            px[x, y] = tuple(round(a + (b - a) * t) for a, b in zip(BLUE_DARK, BLUE_LIGHT))
    return img


def leaf_layer(font_path, target):
    """Renders the leaf glyph and crops it to its visible pixels, `target` px tall."""
    big = target * 2
    layer = Image.new("RGBA", (big * 2, big * 2), (0, 0, 0, 0))
    font = ImageFont.truetype(font_path, big)
    ImageDraw.Draw(layer).text((big // 2, big // 2), chr(LEAF_CODEPOINT), font=font, fill=(255, 255, 255, 255))
    glyph = layer.crop(layer.getbbox())
    scale = target / glyph.height
    return glyph.resize((max(1, round(glyph.width * scale)), target), Image.LANCZOS)


def draw_mark(canvas, box, font_path, ring=True):
    """Composites ring, leaf and dot inside `box` (x0, y0, size) on an RGBA canvas."""
    x0, y0, size = box
    overlay = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    if ring:  # soft translucent circle peeking in from the top-right corner
        r = size * 0.45 / 2
        cx, cy = x0 + size - r + size * 0.02, y0 + r - size * 0.02
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 255, 255, 38))
    # Leaf: about 46% of the tile, centred on its real pixel bounds
    leaf = leaf_layer(font_path, int(size * 0.46))
    overlay.alpha_composite(leaf, (int(x0 + (size - leaf.width) / 2), int(y0 + (size - leaf.height) / 2)))
    dr = size * 0.16 / 2
    dcx, dcy = x0 + size - size * 0.2 - dr, y0 + size - size * 0.2 - dr
    d.ellipse([dcx - dr, dcy - dr, dcx + dr, dcy + dr], fill=GREEN + (255,))
    canvas.alpha_composite(overlay)


def save(img, name, final):
    img.resize((final, final), Image.LANCZOS).save(os.path.join(OUT, name))
    print("wrote", name)


def main(font_path):
    os.makedirs(OUT, exist_ok=True)
    big = 1024 * SS

    # 1. Legacy launcher icon: full-bleed tile (launchers apply their own mask).
    full = gradient(big).convert("RGBA")
    draw_mark(full, (0, 0, big), font_path)
    save(full, "app_icon.png", 1024)

    # 2. Adaptive icon foreground: mark only, inside the 66% safe zone.
    fg = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    inner = int(big * 0.62)
    off = (big - inner) // 2
    draw_mark(fg, (off, off, inner), font_path, ring=False)
    save(fg, "app_icon_foreground.png", 1024)

    # 3. Adaptive icon background: the gradient alone.
    save(gradient(1024).convert("RGBA"), "app_icon_background.png", 1024)

    # 4. Splash logo: rounded tile on transparent background.
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, big - 1, big - 1], radius=int(big * 0.27), fill=255)
    tile = gradient(big).convert("RGBA")
    draw_mark(tile, (0, 0, big), font_path)
    tile.putalpha(mask)  # clip everything (including the ring) to the rounded tile
    save(tile, "splash_logo.png", 768)


if __name__ == "__main__":
    main(sys.argv[1])
