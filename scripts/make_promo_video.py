"""Builds NutriTrack_Promo.mp4: a ~80 s animated promo with voice-over and music.

Everything is generated locally:
  * visuals  - drawn frame by frame with Pillow from the app screenshots in
               assets/screenshots and the logo in assets/icon
  * voice    - Windows OneCore text-to-speech (scripts/tts.ps1, voice "Mark")
  * music    - a lo-fi track synthesised with numpy (no third-party audio)
  * encoding - ffmpeg bundled with imageio-ffmpeg

Usage (from the repo root):
    python scripts/make_promo_video.py            # full render
    python scripts/make_promo_video.py --stills   # contact sheet of key frames
"""
import math
import os
import subprocess
import sys
import wave

import imageio_ffmpeg
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHOTS = os.path.join(ROOT, "assets", "screenshots")
LOGO = os.path.join(ROOT, "assets", "icon", "splash_logo.png")
TMP = os.path.join(ROOT, "scripts", "temp_promo")
OUT = os.path.join(ROOT, "NutriTrack_Promo.mp4")
FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()

W, H, FPS = 1920, 1080, 30
SR = 44100
XF = 0.6  # cross-fade between scenes (s)

FONT_DIR = "C:/Windows/Fonts"
EMOJI_FONT = f"{FONT_DIR}/seguiemj.ttf"

# Palette (matches the app)
NAVY_TOP = (9, 14, 32)
NAVY_BOT = (17, 28, 64)
WHITE = (241, 245, 249)
SOFT = (165, 180, 204)
GREEN = (52, 211, 153)
BLUE = (96, 165, 250)
ORANGE = (251, 191, 36)

os.makedirs(TMP, exist_ok=True)


# ── helpers ─────────────────────────────────────────────────────────────────
def clamp(x, a=0.0, b=1.0):
    return max(a, min(b, x))


def prog(t, a, b):
    return clamp((t - a) / (b - a)) if b > a else float(t >= a)


def ease_out(x):
    return 1 - (1 - x) ** 3


def ease_in_out(x):
    return 4 * x ** 3 if x < 0.5 else 1 - (-2 * x + 2) ** 3 / 2


def ease_back(x):
    c1, c3 = 1.70158, 2.70158
    return 1 + c3 * (x - 1) ** 3 + c1 * (x - 1) ** 2


_fonts = {}


def font(name, size, var=None):
    key = (name, size, var)
    if key not in _fonts:
        f = ImageFont.truetype(f"{FONT_DIR}/{name}", size)
        if var:
            f.set_variation_by_name(var)
        _fonts[key] = f
    return _fonts[key]


def head(size):
    return font("bahnschrift.ttf", size, "Bold")


def semi(size):
    return font("bahnschrift.ttf", size, "SemiBold")


def body(size):
    return font("segoeui.ttf", size)


def bold(size):
    return font("segoeuib.ttf", size)


_text_cache = {}


def text_img(text, fnt, fill, emoji=False):
    key = (text, id(fnt), fill, emoji)
    if key in _text_cache:
        return _text_cache[key]
    box = fnt.getbbox(text)
    pad = 12
    im = Image.new("RGBA", (box[2] - box[0] + 2 * pad, box[3] - box[1] + 2 * pad), (0, 0, 0, 0))
    ImageDraw.Draw(im).text((pad - box[0], pad - box[1]), text, font=fnt, fill=fill, embedded_color=emoji)
    _text_cache[key] = im
    return im


def with_alpha(img, alpha):
    if alpha >= 0.999:
        return img
    out = img.copy()
    lut = [int(v * alpha) for v in range(256)]
    out.putalpha(img.getchannel("A").point(lut))
    return out


def blit(canvas, img, cx, cy, alpha=1.0, scale=1.0, anchor="center"):
    """Alpha-composites img onto canvas, clipped to the canvas."""
    if alpha <= 0.003 or scale <= 0.01:
        return
    if abs(scale - 1) > 0.002:
        img = img.resize((max(1, int(img.width * scale)), max(1, int(img.height * scale))), Image.BICUBIC)
    img = with_alpha(img, alpha)
    if anchor == "center":
        x, y = int(cx - img.width / 2), int(cy - img.height / 2)
    else:  # left-top
        x, y = int(cx), int(cy)
    sx, sy = max(0, -x), max(0, -y)
    ex, ey = min(img.width, W - x), min(img.height, H - y)
    if ex <= sx or ey <= sy:
        return
    canvas.alpha_composite(img, (x + sx, y + sy), (sx, sy, ex, ey))


def rounded_mask(size, radius, ss=3):
    w, h = size
    m = Image.new("L", (w * ss, h * ss), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, w * ss - 1, h * ss - 1], radius=radius * ss, fill=255)
    return m.resize((w, h), Image.LANCZOS)


# ── animated phone ──────────────────────────────────────────────────────────
class PhoneRig:
    """A phone frame whose screen is redrawn every frame, so the app can 'work':
    taps, page slides, scrolling, loading and theme switches happen inside it."""

    def __init__(self, screen_h=860):
        self.sh = screen_h
        self.sw = int(screen_h * 1280 / 2856)
        bez, r, pad = 12, 58, 90
        pw, ph = self.sw + 2 * bez, self.sh + 2 * bez
        self.off = (pad + bez, pad + bez)
        body_ = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
        body_.paste(Image.new("RGBA", (pw, ph), (10, 14, 28, 255)), (0, 0), rounded_mask((pw, ph), r))
        size = (pw + 2 * pad, ph + 2 * pad)
        sh = Image.new("L", size, 0)
        ImageDraw.Draw(sh).rounded_rectangle([pad + 10, pad + 34, pad + pw - 10, pad + ph + 20], radius=r, fill=170)
        sh = sh.filter(ImageFilter.GaussianBlur(38))
        self.base = Image.merge("RGBA", (Image.new("L", size, 0),) * 3 + (sh,))
        self.base.alpha_composite(body_, (pad, pad))
        edge = Image.new("RGBA", (pw * 3, ph * 3), (0, 0, 0, 0))
        ImageDraw.Draw(edge).rounded_rectangle([2, 2, pw * 3 - 3, ph * 3 - 3], radius=r * 3, outline=(255, 255, 255, 46), width=5)
        self.edge = Image.new("RGBA", size, (0, 0, 0, 0))
        self.edge.alpha_composite(edge.resize((pw, ph), Image.LANCZOS), (pad, pad))
        self.mask = rounded_mask((self.sw, self.sh), r - bez)
        self._shots = {}

    def shot(self, name):
        if name not in self._shots:
            im = Image.open(os.path.join(SHOTS, name + ".png")).convert("RGBA")
            self._shots[name] = im.resize((self.sw, self.sh), Image.LANCZOS)
        return self._shots[name]

    def compose(self, screen):
        out = self.base.copy()
        out.paste(screen, self.off, self.mask)
        out.alpha_composite(self.edge)
        return out


def scr_slide(a, b, p, axis="x"):
    """Page transition: b pushes a out (x: from the right, y: scrolls up from below)."""
    p = ease_in_out(clamp(p))
    w, h = a.size
    c = Image.new("RGBA", (w, h), (0, 0, 0, 255))
    if axis == "x":
        c.paste(a, (int(-p * w * 0.35), 0))
        c.alpha_composite(Image.new("RGBA", (w, h), (0, 0, 0, int(90 * p))))
        c.paste(b, (int((1 - p) * w), 0))
    else:
        c.paste(a, (0, int(-p * h)))
        c.paste(b, (0, int((1 - p) * h)))
    return c


def scr_push_up(a, b, p):
    """A new page (b) slides up over a dimmed a, like opening a form."""
    p = ease_out(clamp(p))
    w, h = a.size
    c = a.copy()
    c.alpha_composite(Image.new("RGBA", (w, h), (0, 0, 0, int(110 * p))))
    c.paste(b, (0, int((1 - p) * h)))
    return c


def scr_circle(a, b, p, fx, fy):
    """Circular reveal of b over a from (fx, fy), like a theme switch."""
    p = ease_in_out(clamp(p))
    w, h = a.size
    cx, cy = fx * w, fy * h
    r = p * math.hypot(max(cx, w - cx), max(cy, h - cy))
    m = Image.new("L", (w * 2, h * 2), 0)
    ImageDraw.Draw(m).ellipse([2 * (cx - r), 2 * (cy - r), 2 * (cx + r), 2 * (cy + r)], fill=255)
    c = a.copy()
    c.paste(b, (0, 0), m.resize((w, h), Image.BILINEAR))
    return c


def _bg_color(img):
    return img.getpixel((img.width // 2, img.height - 140))


def scr_cascade(a, p, top_frac, spinner_t=None):
    """Content below top_frac is revealed top-to-bottom (p 0..1); before that a
    spinner shows, as if data is loading."""
    w, h = a.size
    y0 = int(top_frac * h)
    c = a.copy()
    cut = y0 + int(ease_out(clamp(p)) * (h - y0))
    if cut < h:
        bg = _bg_color(a)
        cover = Image.new("RGBA", (w, h - cut), bg)
        c.paste(cover, (0, cut))
        # soft edge
        edge_h = 40
        if cut - edge_h > y0:
            grad = Image.linear_gradient("L").resize((w, edge_h))
            band = Image.new("RGBA", (w, edge_h), bg)
            band.putalpha(grad)
            c.alpha_composite(band, (0, cut - edge_h))
    if spinner_t is not None and p <= 0:
        s = 64
        sp = Image.new("RGBA", (s * 3, s * 3), (0, 0, 0, 0))
        start = (spinner_t * 400) % 360
        ImageDraw.Draw(sp).arc([6, 6, s * 3 - 6, s * 3 - 6], start, start + 260, fill=(37, 99, 235, 255), width=14)
        sp = sp.resize((s, s), Image.LANCZOS)
        c.alpha_composite(sp, (w // 2 - s // 2, y0 + (h - y0) // 3))
    return c


_scroll_cache = {}


def scr_scroll(a, b, p, top_frac, bottom_frac):
    """Real-looking scroll: the content between a fixed top bar and a fixed
    bottom nav bar moves from a's position to b's. b is a later screenshot of
    the same page, so the two are stitched into one long page at the row
    offset where their content lines up."""
    w, h = a.size
    y0, y1 = int(top_frac * h), int(bottom_frac * h)
    ch = y1 - y0
    key = (id(a), id(b), y0, y1)
    if key not in _scroll_cache:
        ga = np.asarray(a.convert("L"), np.float32)[y0:y1]
        gb = np.asarray(b.convert("L"), np.float32)[y0:y1]
        m = 48  # rows compared; small so the match can sit near the bottom edge
        best_k, best = 1, 1e9
        for k in range(ch // 4, ch - m):
            diff = np.abs(ga[k:k + m] - gb[:m]).mean()
            if diff < best:
                best, best_k = diff, k
        long_page = Image.new("RGBA", (w, ch + best_k), _bg_color(a))
        long_page.paste(b.crop((0, y0, w, y1)), (0, best_k))
        long_page.paste(a.crop((0, y0, w, y1)), (0, 0))
        _scroll_cache[key] = (long_page, best_k)
    long_page, k = _scroll_cache[key]
    s = int(ease_in_out(clamp(p)) * k)
    c = a.copy()
    c.paste(long_page.crop((0, s, w, s + ch)), (0, y0))
    return c


def draw_tap(screen, fx, fy, t, t_tap):
    """Finger dot that arrives, presses at t_tap and leaves a ripple."""
    dt = t - t_tap
    if dt < -0.45 or dt > 0.75:
        return screen
    w, h = screen.size
    x, y = fx * w, fy * h
    layer = Image.new("RGBA", (w * 2, h * 2), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    if dt >= 0:  # ripple
        q = clamp(dt / 0.6)
        r = 18 + 46 * ease_out(q)
        d.ellipse([2 * (x - r), 2 * (y - r), 2 * (x + r), 2 * (y + r)], outline=(37, 99, 235, int(200 * (1 - q))), width=6)
    appear = ease_out(clamp((dt + 0.45) / 0.3))
    leave = 1 - clamp((dt - 0.25) / 0.35)
    a = appear * leave
    press = 0.82 if 0 <= dt < 0.18 else 1.0
    r = 22 * press
    yy = y + 30 * (1 - appear)
    d.ellipse([2 * (x - r), 2 * (yy - r) + 6, 2 * (x + r), 2 * (yy + r) + 6], fill=(15, 23, 42, int(70 * a)))
    d.ellipse([2 * (x - r), 2 * (yy - r), 2 * (x + r), 2 * (yy + r)], fill=(255, 255, 255, int(215 * a)), outline=(37, 99, 235, int(230 * a)), width=4)
    out = screen.copy()
    out.alpha_composite(layer.resize((w, h), Image.LANCZOS))
    return out


# Screen "flows" for each feature scene: (rig, t) -> screen image.
# Tap positions are fractions of the screen, taken from the emulator's UI dump.
def flow_auth(R, t):
    s = R.shot("01_auth_screen")
    if t >= 2.7:
        s = scr_slide(R.shot("01_auth_screen"), R.shot("02_dashboard"), (t - 2.7) / 0.6)
    return draw_tap(s, 0.5, 0.774, t, 2.5)


def flow_dashboard(R, t):
    s = R.shot("02_dashboard")
    if t >= 3.6:
        s = scr_scroll(R.shot("02_dashboard"), R.shot("01_dashboard"), (t - 3.6) / 1.1, 0.104, 0.893)
    s = draw_tap(s, 0.867, 0.617, t, 2.0)
    return draw_tap(s, 0.867, 0.617, t, 2.7)


def flow_add(R, t):
    s = R.shot("03_diary")
    if t >= 2.2:
        s = scr_push_up(R.shot("03_diary"), R.shot("06_meal_form"), (t - 2.2) / 0.55)
    s = draw_tap(s, 0.81, 0.843, t, 2.0)
    return draw_tap(s, 0.59, 0.634, t, 4.0)  # tap the Dinner chip in the form


def flow_diary(R, t):
    s = R.shot("03_diary")
    s = draw_tap(s, 0.378, 0.147, t, 1.8)
    s = draw_tap(s, 0.502, 0.206, t, 3.0)
    return draw_tap(s, 0.794, 0.147, t, 4.2)


def flow_food(R, t):
    s = R.shot("04_food_search")
    if t < 1.9:
        s = scr_cascade(s, 0.0, 0.196)
    else:
        s = scr_cascade(s, (t - 2.9) / 1.0, 0.196, spinner_t=t)
    return draw_tap(s, 0.87, 0.158, t, 1.7)


def flow_analytics(R, t):
    return scr_cascade(R.shot("02_analytics"), (t - 0.9) / 1.6, 0.16)


def scr_fade(a, b, p):
    return Image.blend(a, b, ease_in_out(clamp(p)))


def flow_photo(R, t):
    """Diary -> tap the photo thumbnail -> full-screen viewer -> back ->
    open the meal -> edit form showing the photo."""
    diary, viewer, form = R.shot("03_diary"), R.shot("08_photo_viewer"), R.shot("09_meal_photo_form")
    if t < 1.8:
        s = diary
    elif t < 4.2:
        s = scr_fade(diary, viewer, (t - 1.8) / 0.35)
    elif t < 5.6:
        s = scr_fade(viewer, diary, (t - 4.2) / 0.35)
    else:
        s = scr_push_up(diary, form, (t - 5.6) / 0.55)
    s = draw_tap(s, 0.153, 0.33, t, 1.6)
    return draw_tap(s, 0.5, 0.33, t, 5.4)


def flow_profile(R, t):
    s = R.shot("05_profile")
    s = draw_tap(s, 0.225, 0.218, t, 1.6)
    return draw_tap(s, 0.82, 0.538, t, 3.4)  # dark mode switch


FLOWS = {"photo": flow_photo, "profile": flow_profile, "auth": flow_auth, "dashboard": flow_dashboard, "add": flow_add,
         "diary": flow_diary, "food": flow_food, "analytics": flow_analytics}


# ── assets ──────────────────────────────────────────────────────────────────
def make_phone(name, screen_h=860):
    shot = Image.open(os.path.join(SHOTS, name + ".png")).convert("RGB")
    sw = int(screen_h * shot.width / shot.height)
    bez, r = 12, 58
    scr = shot.resize((sw, screen_h), Image.LANCZOS)
    pw, ph = sw + 2 * bez, screen_h + 2 * bez
    phone = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
    body_layer = Image.new("RGBA", (pw, ph), (10, 14, 28, 255))
    phone.paste(body_layer, (0, 0), rounded_mask((pw, ph), r))
    phone.paste(scr, (bez, bez), rounded_mask((sw, screen_h), r - bez))
    edge = Image.new("RGBA", (pw * 3, ph * 3), (0, 0, 0, 0))
    ImageDraw.Draw(edge).rounded_rectangle([2, 2, pw * 3 - 3, ph * 3 - 3], radius=r * 3, outline=(255, 255, 255, 46), width=5)
    phone.alpha_composite(edge.resize((pw, ph), Image.LANCZOS))
    pad = 90
    out = Image.new("RGBA", (pw + 2 * pad, ph + 2 * pad), (0, 0, 0, 0))
    sh = Image.new("L", out.size, 0)
    ImageDraw.Draw(sh).rounded_rectangle([pad + 10, pad + 34, pad + pw - 10, pad + ph + 20], radius=r, fill=170)
    sh = sh.filter(ImageFilter.GaussianBlur(38))
    out.putalpha(sh)
    out = Image.merge("RGBA", (Image.new("L", out.size, 0),) * 3 + (sh,))
    out.alpha_composite(phone, (pad, pad))
    return out


def make_orb(radius, color, strength):
    size = radius * 2
    y, x = np.mgrid[0:size, 0:size]
    d = np.sqrt((x - radius) ** 2 + (y - radius) ** 2) / radius
    a = np.clip(np.exp(-(d ** 2) * 2.6) * 255 * strength, 0, 255).astype(np.uint8)
    rgb = np.zeros((size, size, 3), np.uint8)
    rgb[:] = color
    return Image.fromarray(np.dstack([rgb, a]), "RGBA")


def make_background():
    t = np.linspace(0, 1, H)[:, None, None]
    top, bot = np.array(NAVY_TOP), np.array(NAVY_BOT)
    grad = (top + (bot - top) * t).astype(np.uint8)
    return Image.fromarray(np.repeat(grad, W, axis=1), "RGB").convert("RGBA")


def make_chip(emoji, label, size=34, tint=None):
    ef = font("seguiemj.ttf", int(size * 1.05))
    tf = bold(size)
    e_img = text_img(emoji, ef, (255, 255, 255), emoji=True) if emoji else None
    t_img = text_img(label, tf, WHITE)
    padx, gap = 30, 14
    ch = int(size * 2.25)
    cw = padx * 2 + t_img.width - 24 + (e_img.width - 24 + gap if e_img else 0)
    ss = 3
    pill = Image.new("RGBA", (cw * ss, ch * ss), (0, 0, 0, 0))
    fill = (255, 255, 255, 22) if tint is None else tint + (52,)
    outline = (255, 255, 255, 48) if tint is None else tint + (140,)
    ImageDraw.Draw(pill).rounded_rectangle([0, 0, cw * ss - 1, ch * ss - 1], radius=ch * ss // 2, fill=fill, outline=outline, width=2 * ss)
    pill = pill.resize((cw, ch), Image.LANCZOS)
    x = padx - 12
    if e_img:
        pill.alpha_composite(e_img, (x, (ch - e_img.height) // 2))
        x += e_img.width - 24 + gap
    pill.alpha_composite(t_img, (x, (ch - t_img.height) // 2))
    return pill


# ── storyboard ──────────────────────────────────────────────────────────────
SCENES = [
    dict(id="intro", lead=0.9, tail=1.6,
         vo="What if tracking your nutrition felt as easy as eating well?"),
    dict(id="logo", lead=0.7, tail=0.9,
         vo="Meet NutriTrack. Your smart meal and nutrition tracker."),
    dict(id="feature", shot="01_auth_screen", flow="auth", eyebrow="SECURE SIGN IN",
         title=["Your account,", "safe and synced"],
         chips=[("🔐", "Firebase sign in"), ("🔁", "Stay signed in"), ("✉️", "Password reset by email")],
         lead=0.6, tail=0.8,
         vo="Create an account in seconds. Sign in securely with Firebase, and stay signed in every time you open the app."),
    dict(id="feature", shot="02_dashboard", flow="dashboard", eyebrow="YOUR DAY AT A GLANCE",
         title=["Calories, macros", "and water in one place"],
         chips=[("🔥", "Daily calorie budget"), ("💪", "Protein, carbs and fats"), ("💧", "Water tracker")],
         lead=0.6, tail=0.8,
         vo="See your whole day at a glance. Calories left, protein, carbs and fats, and your water intake, all on one screen."),
    dict(id="feature", shot="06_meal_form", flow="add", eyebrow="LOG IN SECONDS",
         title=["Add a meal,", "photo and calories"],
         chips=[("📸", "Camera or gallery"), ("🍽️", "Breakfast to snacks"), ("⚡", "Saved instantly")],
         lead=0.6, tail=0.8,
         vo="Logging a meal takes seconds. Add a name, a photo and the calories, and it is saved instantly."),
    dict(id="feature", shot="03_diary", flow="diary", eyebrow="YOUR MEAL DIARY",
         title=["Search, filter", "and sort"],
         chips=[("🔎", "Live search"), ("🏷️", "Category filters"), ("↕️", "Five sort options")],
         lead=0.6, tail=0.8,
         vo="Your diary keeps every meal, with search, category filters and sorting built in."),
    dict(id="feature", shot="04_food_search", flow="food", eyebrow="LIVE FOOD DATABASE",
         title=["Nutrition facts", "for any food"],
         chips=[("🌍", "Open Food Facts API"), ("➕", "Add in one tap"), ("🥗", "Calories and macros")],
         lead=0.6, tail=0.8,
         vo="Not sure what is in your food? Search a live food database, and add the nutrition facts in one tap."),
    dict(id="offline", lead=0.6, tail=1.0,
         vo="No signal? No problem. NutriTrack saves everything on your phone, and syncs to the cloud the moment you are back online."),
    dict(id="feature", shot="02_analytics", flow="analytics", eyebrow="SEE YOUR PROGRESS",
         title=["Charts that", "keep you going"],
         chips=[("🍩", "Macro breakdown"), ("📈", "Weekly calories"), ("🎯", "Goal tracking")],
         lead=0.6, tail=0.8,
         vo="Clear charts show your macros and weekly progress, so you can see how you are really doing."),
    dict(id="dark", lead=0.6, tail=1.8,
         vo="And it looks beautiful, day or night."),
    dict(id="tech", lead=0.6, tail=0.9,
         vo="Built with Flutter and Firebase, with secure sign in and real time cloud sync."),
    dict(id="outro", lead=0.6, tail=3.2,
         vo="NutriTrack. Eat well. Track smarter."),
]


# The 2-5 minute walkthrough (python scripts/make_promo_video.py --demo).
DEMO_SCENES = [
    dict(id="intro", lead=0.9, tail=1.6,
         vo="What if tracking your nutrition felt as easy as eating well?"),
    dict(id="logo", lead=0.7, tail=1.0,
         vo="This is NutriTrack, a smart meal and nutrition tracker built with Flutter and Firebase. "
            "I am Hammad Mehdi, and in the next few minutes I will walk through every feature of the app."),
    dict(id="feature", shot="01_auth_screen", flow="auth", eyebrow="FEATURE 1 · AUTHENTICATION",
         title=["Firebase sign in", "with a real session"],
         chips=[("🔐", "Register, login, logout"), ("✉️", "Password reset email"), ("🔁", "Auto-login with StreamBuilder")],
         lead=0.6, tail=1.0,
         vo="Accounts use Firebase Authentication. Users register with their name, email and password, with validation "
            "and a password strength meter. Wrong passwords and unknown emails get clear messages, a forgotten password "
            "sends a reset email, and a stream builder on the sign in state keeps you logged in until you log out."),
    dict(id="feature", shot="02_dashboard", flow="dashboard", eyebrow="HOME DASHBOARD",
         title=["Your day", "at a glance"],
         chips=[("🔥", "Daily calorie budget"), ("💪", "Protein, carbs and fats"), ("💧", "Water tracker")],
         lead=0.6, tail=1.0,
         vo="The dashboard shows today's calorie budget, protein, carbs and fats against your goals, and a water tracker. "
            "Scrolling down groups today's meals into breakfast, lunch, dinner and snacks."),
    dict(id="feature", shot="06_meal_form", flow="add", eyebrow="FEATURE 2 · CREATE",
         title=["Add a meal", "in seconds"],
         chips=[("✅", "Validated form"), ("🍽️", "Category and macros"), ("⚡", "Saved instantly")],
         lead=0.6, tail=1.0,
         vo="Adding a meal opens a validated form, with a name, category, calories and optional macros. "
            "It is saved on the phone instantly, then written to Cloud Firestore in the background."),
    dict(id="feature", shot="09_meal_photo_form", flow="photo", eyebrow="FEATURE 5 · MEDIA",
         title=["Snap it, see it,", "sync it"],
         chips=[("📸", "Camera or gallery"), ("🗜️", "Compressed before upload"), ("🖼️", "Full-screen viewer")],
         lead=0.6, tail=1.0,
         vo="Meals can have a photo from the camera or the gallery. It is compressed before upload, shown as a thumbnail "
            "in the diary, and opens in a full screen viewer. Photos go to Firebase Storage, and if Storage is not "
            "available, a small compressed copy is kept in Firestore, so it still syncs."),
    dict(id="feature", shot="03_diary", flow="diary", eyebrow="FEATURES 2 & 6 · READ, SEARCH, FILTER",
         title=["A live diary", "you can search"],
         chips=[("🔎", "Search as you type"), ("🏷️", "Category and favourites"), ("↕️", "Five sort options")],
         lead=0.6, tail=1.0,
         vo="The diary is a real time list built with a stream builder. Search filters as you type, chips filter by "
            "category and favourites, and five sort options order the results. Editing and deleting both ask before "
            "they change anything."),
    dict(id="feature", shot="04_food_search", flow="food", eyebrow="FEATURE 3 · REST API",
         title=["Live food data", "from Open Food Facts"],
         chips=[("🌍", "HTTP GET with timeout"), ("🧩", "Typed JSON models"), ("🛟", "Errors handled, no crashes")],
         lead=0.6, tail=1.0,
         vo="The food database calls the Open Food Facts REST API. The app shows a loading state, parses the JSON into "
            "typed models, and handles timeouts, server errors and no internet without crashing. Any result can be "
            "added to the diary in one tap."),
    dict(id="offline", lead=0.6, tail=1.2,
         vo="NutriTrack is offline first. Every change is saved on the phone and queued, and a connectivity listener "
            "syncs the queue to Firestore the moment the network comes back. Security rules make sure each user can "
            "only read and write their own data."),
    dict(id="feature", shot="02_analytics", flow="analytics", eyebrow="ADVANCED · DATA VISUALISATION",
         title=["Charts that", "keep you going"],
         chips=[("🍩", "Macro donut"), ("📈", "Weekly calories"), ("📤", "Share daily report")],
         lead=0.6, tail=1.0,
         vo="For the advanced features, the analytics screen uses the F L chart package for summary cards, a macro donut "
            "and a weekly calorie chart. And with share plus, you can share any meal or your daily report."),
    dict(id="feature", shot="05_profile", flow="profile", eyebrow="FEATURE 8 · PROFILE & SETTINGS",
         title=["Your profile,", "your preferences"],
         chips=[("🖼️", "Profile picture"), ("✏️", "Edit name and email"), ("⚙️", "Saved settings")],
         lead=0.6, tail=1.0,
         vo="In profile and settings, you can edit your name and email, set a profile picture, and record body stats "
            "for your calorie target. Settings like dark mode, meal reminders and the daily goal are saved with "
            "shared preferences and survive restarts."),
    dict(id="dark", lead=0.6, tail=1.8,
         vo="Here is dark mode. The whole app switches instantly."),
    dict(id="tech", lead=0.6, tail=1.0,
         vo="Under the hood: Flutter with Provider for state, Firebase Authentication and Cloud Firestore, "
            "the Open Food Facts API, F L chart, and an offline first sync engine."),
    dict(id="stats", lead=0.6, tail=1.4,
         vo="The project passes all unit tests and static analysis, the security rules block anyone who is not signed in, "
            "and every bug found during device testing is logged in the test report."),
    dict(id="outro", lead=0.6, tail=3.2,
         vo="Thank you for watching. NutriTrack. Eat well. Track smarter."),
]

VO_PREFIX = "vo"


# ── voice-over ──────────────────────────────────────────────────────────────
def read_wav(path):
    with wave.open(path) as w:
        n, ch, sw, sr = w.getnframes(), w.getnchannels(), w.getsampwidth(), w.getframerate()
        raw = w.readframes(n)
    data = np.frombuffer(raw, dtype=np.int16 if sw == 2 else np.uint8).astype(np.float32)
    if sw == 2:
        data /= 32768.0
    if ch > 1:
        data = data.reshape(-1, ch).mean(axis=1)
    if sr != SR:
        x_old = np.linspace(0, len(data) / sr, len(data), endpoint=False)
        x_new = np.arange(0, len(data) / sr, 1 / SR)
        data = np.interp(x_new, x_old, data).astype(np.float32)
    # trim silence the TTS engine adds at both ends
    idx = np.where(np.abs(data) > 0.01)[0]
    if len(idx):
        data = data[max(0, idx[0] - int(0.03 * SR)): idx[-1] + int(0.08 * SR)]
    return data


def make_voice():
    ps = os.path.join(ROOT, "scripts", "tts.ps1")
    for i, sc in enumerate(SCENES):
        path = os.path.join(TMP, f"{VO_PREFIX}_{i:02d}.wav")
        txt_path = path + ".txt"
        if not (os.path.exists(path) and os.path.exists(txt_path) and open(txt_path, encoding="utf-8").read() == sc["vo"]):
            subprocess.run(["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", ps,
                            "-Text", sc["vo"], "-Out", path, "-Voice", "Mark", "-Rate", "0.98"],
                           check=True, capture_output=True)
            open(txt_path, "w", encoding="utf-8").write(sc["vo"])
        sc["audio"] = read_wav(path)
        sc["dur"] = sc["lead"] + len(sc["audio"]) / SR + sc["tail"]
    t = 0.0
    for sc in SCENES:
        sc["start"] = t
        t += sc["dur"] - XF
    return SCENES[-1]["start"] + SCENES[-1]["dur"]


# ── music ───────────────────────────────────────────────────────────────────
def midi(n):
    return 440.0 * 2 ** ((n - 69) / 12)


def make_music(total, logo_at):
    n = int(total * SR)
    t = np.arange(n) / SR
    out = np.zeros((n, 2), np.float32)
    bpm = 92
    beat = 60 / bpm
    bar = beat * 4
    # Cmaj9 – Am9 – Fmaj9 – G6add9 (two bars each)
    prog_ = [[48, 55, 59, 62, 64], [45, 52, 55, 59, 64], [41, 48, 52, 57, 60], [43, 50, 54, 57, 62]]
    prog_[3] = [43, 50, 55, 59, 64]

    def add(sig, start, gain=1.0, pan=0.0):
        s = int(start * SR)
        if s >= n:
            return
        e = min(n, s + len(sig))
        seg = sig[: e - s] * gain
        out[s:e, 0] += seg * (1 - pan) * 0.5 ** 0.5 * 1.4
        out[s:e, 1] += seg * (1 + pan) * 0.5 ** 0.5 * 1.4

    def tone(freq, dur, harmonics=(1, 0.35, 0.12, 0.05), attack=0.01, decay=None):
        tt = np.arange(int(dur * SR)) / SR
        sig = sum(a * np.sin(2 * np.pi * freq * (k + 1) * tt + 0.3 * k) for k, a in enumerate(harmonics))
        env = np.minimum(1, tt / max(attack, 1e-4))
        if decay:
            env *= np.exp(-tt / decay)
        else:
            rel = 0.35
            env *= np.clip((dur - tt) / rel, 0, 1)
        return (sig * env).astype(np.float32)

    chord_len = bar * 2
    n_chords = int(math.ceil(total / chord_len)) + 1
    rng = np.random.default_rng(7)
    for c in range(n_chords):
        start = c * chord_len
        notes = prog_[c % 4]
        # warm pad
        for k, m in enumerate(notes):
            for det in (-0.07, 0.07):
                f = midi(m + 12) * 2 ** (det / 12)
                add(tone(f, chord_len + 0.4, harmonics=(1, 0.18, 0.05), attack=0.9), start, 0.045, pan=(k - 2) * 0.25)
        # bass
        for b in range(8):
            add(tone(midi(notes[0] - 12), beat * 0.95, harmonics=(1, 0.25), attack=0.01, decay=0.5), start + b * beat, 0.16 if start >= logo_at else 0.0)
        # plucked arpeggio (eighth notes)
        arp = [notes[1], notes[2], notes[3], notes[4], notes[3], notes[2], notes[4] + 12 - 12, notes[1] + 12]
        for i8 in range(16):
            m = arp[i8 % len(arp)] + 12
            g = 0.06 if start >= logo_at else 0.035
            add(tone(midi(m), 0.6, harmonics=(1, 0.45, 0.2, 0.08), attack=0.003, decay=0.22), start + i8 * beat / 2, g, pan=0.35 if i8 % 2 else -0.35)

    # drums from the logo reveal onwards, out before the last bar
    def kick():
        tt = np.arange(int(0.35 * SR)) / SR
        f = 45 + 75 * np.exp(-tt * 28)
        return (np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-tt * 9)).astype(np.float32)

    def noise_hit(dur, decay, hp=True):
        x = rng.standard_normal(int(dur * SR)).astype(np.float32)
        if hp:
            x = np.diff(x, prepend=0)
        return x * np.exp(-np.arange(len(x)) / SR / decay)

    k_, hat, snare = kick(), noise_hit(0.08, 0.018), noise_hit(0.25, 0.06)
    b0 = math.ceil(logo_at / beat)
    last = total - bar * 1.5
    i = b0
    while i * beat < last:
        tb = i * beat
        if i % 4 in (0, 2):
            add(k_, tb, 0.42)
        if i % 4 in (1, 3):
            add(snare, tb, 0.05)
        add(hat, tb + beat / 2, 0.035, pan=0.3)
        i += 1

    # simple reverb: convolve with a decaying noise tail
    ir_len = int(2.2 * SR)
    ir = rng.standard_normal((ir_len, 2)).astype(np.float32) * np.exp(-np.arange(ir_len) / SR / 0.55)[:, None]
    ir[0] = 0
    nfft = 1 << int(np.ceil(np.log2(n + ir_len)))
    wet = np.stack([np.fft.irfft(np.fft.rfft(out[:, c], nfft) * np.fft.rfft(ir[:, c], nfft), nfft)[:n] for c in range(2)], axis=1)
    wet *= 0.25 / (np.abs(wet).max() + 1e-9) * (np.abs(out).max() + 1e-9)
    mix = out + wet * 0.9
    # fades
    fade_in = np.clip(t / 2.5, 0, 1)
    fade_out = np.clip((total - t) / 4.0, 0, 1)
    mix *= (fade_in * fade_out)[:, None]
    return mix / (np.abs(mix).max() + 1e-9)


def make_audio(total):
    n = int(total * SR)
    voice = np.zeros(n, np.float32)
    for sc in SCENES:
        s = int((sc["start"] + sc["lead"]) * SR)
        a = sc["audio"] / (np.abs(sc["audio"]).max() + 1e-9) * 0.9
        voice[s: s + len(a)] += a[: n - s]
    logo_at = SCENES[1]["start"]
    music = make_music(total, logo_at)
    # duck the music under the voice (moving averages via cumulative sums: O(n),
    # np.convolve with a 0.25 s window is far too slow for a 3-minute track)
    def smooth(x, win_s):
        k = int(win_s * SR)
        c = np.concatenate([[0.0], np.cumsum(x, dtype=np.float64)])
        lo = np.clip(np.arange(len(x)) - k // 2, 0, len(x))
        hi = np.clip(np.arange(len(x)) + k - k // 2, 0, len(x))
        return ((c[hi] - c[lo]) / k).astype(np.float32)

    env = smooth(np.abs(voice), 0.25)
    env = np.clip(env / 0.06, 0, 1)
    env = smooth(env, 0.3)
    gain = 0.34 * (1 - 0.6 * env)
    mix = music * gain[:, None] + voice[:, None] * 0.95
    mix /= max(1.0, np.abs(mix).max() / 0.97)
    path = os.path.join(TMP, "mix.wav")
    with wave.open(path, "wb") as w:
        w.setnchannels(2)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((mix * 32767).astype(np.int16).tobytes())
    return path


# ── scenes ──────────────────────────────────────────────────────────────────
class Assets:
    def __init__(self):
        self.bg = make_background()
        self.orbs = [
            (make_orb(560, (37, 99, 235), 0.42), (420, 300), (160, 90), 0.11, 0.0),
            (make_orb(480, (16, 185, 129), 0.26), (1520, 820), (140, 110), 0.09, 1.7),
            (make_orb(420, (129, 140, 248), 0.22), (1500, 180), (120, 80), 0.13, 3.1),
        ]
        self.logo = Image.open(LOGO).convert("RGBA").resize((300, 300), Image.LANCZOS)
        self.logo_glow = make_orb(330, (59, 130, 246), 0.55)
        ef = font("seguiemj.ttf", 120)
        self.fruits = [text_img(e, ef, (255, 255, 255), emoji=True) for e in "🍎🥑🍊🥦🍓🍌🥕🍇🍋🥝"]
        self.phones = {}
        self.chips = {}
        self.rig = PhoneRig(860)
        self.rig_dark = PhoneRig(800)

    def phone(self, name, h=860):
        key = (name, h)
        if key not in self.phones:
            self.phones[key] = make_phone(name, h)
        return self.phones[key]

    def stat_card(self, big, cap, width):
        key = ("stat", big, cap, width)
        if key not in self.chips:
            h = 300
            ss = 2
            card = Image.new("RGBA", (width * ss, h * ss), (0, 0, 0, 0))
            ImageDraw.Draw(card).rounded_rectangle([0, 0, width * ss - 1, h * ss - 1], radius=36 * ss,
                                                   fill=(255, 255, 255, 20), outline=(255, 255, 255, 50), width=2 * ss)
            card = card.resize((width, h), Image.LANCZOS)
            b = text_img(big, head(104), GREEN)
            card.alpha_composite(b, (36 - 12, 40))
            y = 175
            for line in cap.split("\n"):
                ti = text_img(line, body(30), WHITE)
                card.alpha_composite(ti, (36 - 12, y))
                y += 40
            self.chips[key] = card
        return self.chips[key]

    def chip(self, emoji, label, size=34, tint=None):
        key = (emoji, label, size, tint)
        if key not in self.chips:
            self.chips[key] = make_chip(emoji, label, size, tint)
        return self.chips[key]


def background(A, T):
    frame = A.bg.copy()
    for orb, (bx, by), (ax, ay), sp, ph in A.orbs:
        x = bx + ax * math.sin(T * sp * 2 * math.pi / 3 + ph)
        y = by + ay * math.cos(T * sp * 2 * math.pi / 3.7 + ph)
        blit(frame, orb, x, y)
    return frame


def line_in(canvas, img, x, y, t, delay, dur=0.7, dy=40, anchor="lt"):
    p = ease_out(prog(t, delay, delay + dur))
    if anchor == "lt":
        blit(canvas, img, x, y + dy * (1 - p), alpha=p, anchor="lt")
    else:
        blit(canvas, img, x, y + dy * (1 - p), alpha=p)


def scene_intro(A, c, t, d):
    # fruits orbit the centre, then rush in and shrink into the logo
    n = len(A.fruits)
    pull = ease_in_out(prog(t, d - 1.5, d - 0.25))
    for i, f in enumerate(A.fruits):
        ang = 2 * math.pi * i / n + t * 0.35
        rx, ry = 700 * (1 - pull), 360 * (1 - pull)
        x = W / 2 + rx * math.cos(ang)
        y = H / 2 + ry * math.sin(ang) + 18 * math.sin(t * 2.2 + i)
        appear = ease_out(prog(t, 0.1 + i * 0.08, 0.9 + i * 0.08))
        s = (0.75 + 0.25 * math.sin(i * 1.7) ** 2) * (1 - 0.7 * pull) * (0.6 + 0.4 * appear)
        blit(c, f, x, y, alpha=appear * (1 - pull ** 3), scale=s)
    fade = 1 - prog(t, d - 1.4, d - 0.9)
    l1 = text_img("What if tracking your nutrition", head(76), WHITE)
    l2 = text_img("felt as easy as eating well?", head(76), GREEN)
    p1 = ease_out(prog(t, 0.7, 1.5))
    p2 = ease_out(prog(t, 1.3, 2.1))
    blit(c, l1, W / 2, H / 2 - 50 + 30 * (1 - p1), alpha=p1 * fade)
    blit(c, l2, W / 2, H / 2 + 45 + 30 * (1 - p2), alpha=p2 * fade)


def scene_logo(A, c, t, d):
    pop = ease_back(prog(t, 0.0, 0.75))
    # fruit burst out of the logo
    for i, f in enumerate(A.fruits):
        p = ease_out(prog(t, 0.05, 1.3))
        ang = 2 * math.pi * i / len(A.fruits) + 0.4
        r = 120 + 520 * p
        blit(c, f, W / 2 + r * math.cos(ang), H / 2 - 90 + r * math.sin(ang) * 0.75, alpha=(1 - p) * 0.9, scale=0.45)
    blit(c, A.logo_glow, W / 2, H / 2 - 90, alpha=clamp(pop) * (0.85 + 0.15 * math.sin(t * 2)))
    # expanding ring
    rp = prog(t, 0.25, 1.4)
    if 0 < rp < 1:
        r = int(170 + 260 * ease_out(rp))
        ring = Image.new("RGBA", (2 * r + 8, 2 * r + 8), (0, 0, 0, 0))
        ImageDraw.Draw(ring).ellipse([4, 4, 2 * r + 4, 2 * r + 4], outline=(147, 197, 253, int(200 * (1 - rp))), width=5)
        blit(c, ring, W / 2, H / 2 - 90)
    blit(c, A.logo, W / 2, H / 2 - 90, alpha=clamp(prog(t, 0, 0.25)), scale=max(0.01, pop))
    title = text_img("NutriTrack", head(132), WHITE)
    line_in(c, title, W / 2, H / 2 + 150, t, 0.5, anchor="c")
    sub = text_img("Smart meal & nutrition tracker", body(44), SOFT)
    line_in(c, sub, W / 2, H / 2 + 245, t, 0.8, anchor="c")


def scene_feature(A, c, t, d, sc):
    x0 = 190
    eb = text_img(sc["eyebrow"], bold(30), GREEN)
    line_in(c, eb, x0, 270, t, 0.15)
    y = 320
    for i, ln in enumerate(sc["title"]):
        img = text_img(ln, head(92), WHITE)
        line_in(c, img, x0 - 6, y, t, 0.3 + i * 0.15)
        y += 104
    y += 50
    for i, (e, lab) in enumerate(sc["chips"]):
        chip = A.chip(e, lab)
        p = ease_out(prog(t, 1.0 + i * 0.35, 1.6 + i * 0.35))
        blit(c, chip, x0 + 60 * (1 - p), y, alpha=p, anchor="lt")
        y += chip.height + 22
    # Flows are choreographed for ~9 s; in longer scenes start them later so the
    # taps land while the narration is describing them, not in the first seconds.
    flow_t = t - max(0.0, (d - 9.0) * 0.6)
    ph = A.rig.compose(FLOWS[sc["flow"]](A.rig, flow_t))
    p = ease_out(prog(t, 0.1, 1.0))
    float_y = 10 * math.sin(t * 1.3)
    push_in = 0.035 * ease_in_out(prog(t, 1.0, d))  # slow zoom keeps long holds alive
    blit(c, ph, 1390, 545 + 160 * (1 - p) + float_y, alpha=p, scale=0.94 + 0.06 * p + push_in)


def scene_offline(A, c, t, d):
    l1 = text_img("Works offline.", head(92), WHITE)
    l2 = text_img("Syncs automatically.", head(92), GREEN)
    line_in(c, l1, W / 2, 175, t, 0.15, anchor="c")
    line_in(c, l2, W / 2, 280, t, 0.3, anchor="c")
    ph = A.phone("02_dashboard", 560)
    p = ease_out(prog(t, 0.3, 1.1))
    blit(c, ph, 620, 700 + 80 * (1 - p), alpha=p)
    cloud = text_img("☁️", font("seguiemj.ttf", 190), (255, 255, 255), emoji=True)
    blit(c, A.logo_glow, 1310, 640, alpha=0.5 * p, scale=0.8)
    blit(c, cloud, 1310, 640 + 6 * math.sin(t * 1.5), alpha=p)
    # phases: offline -> syncing -> synced
    span = d - 1.2
    ph_t = clamp((t - 0.6) / max(span, 0.1))
    x1, x2, yline = 820, 1160, 660
    dots = 9
    for i in range(dots):
        xx = x1 + (x2 - x1) * i / (dots - 1)
        blit(c, _dot(10, (148, 163, 184, 150)), xx, yline, alpha=p * 0.7)
    if 0.38 <= ph_t < 0.72:  # packets travelling to the cloud
        for k in range(3):
            q = ((t * 0.9) + k / 3) % 1
            blit(c, _dot(22, (96, 165, 250, 255)), x1 + (x2 - x1) * q, yline)
    if ph_t < 0.38:
        pill = A.chip("📴", "Offline: saved on your phone", 36, ORANGE)
    elif ph_t < 0.72:
        pill = A.chip("🔄", "Back online: syncing…", 36, BLUE)
    else:
        pill = A.chip("✅", "Synced to the cloud", 36, GREEN)
    blit(c, pill, 1310, 850, alpha=p)


_dots = {}


def _dot(size, color):
    key = (size, color)
    if key not in _dots:
        im = Image.new("RGBA", (size * 3, size * 3), (0, 0, 0, 0))
        ImageDraw.Draw(im).ellipse([0, 0, size * 3 - 1, size * 3 - 1], fill=color)
        _dots[key] = im.resize((size, size), Image.LANCZOS)
    return _dots[key]


def scene_dark(A, c, t, d):
    l1 = text_img("Beautiful, day or night", head(92), WHITE)
    line_in(c, l1, W / 2, 150, t, 0.15, anchor="c")
    R = A.rig_dark
    light, dark = R.shot("02_dashboard"), R.shot("07_dark_mode")
    t_tap = 1.3
    scr = scr_circle(light, dark, (t - t_tap - 0.1) / 0.8, 0.92, 0.04) if t > t_tap + 0.1 else light
    p = ease_out(prog(t, 0.1, 0.9))
    cx, cy = 960, 640 + 120 * (1 - p) + 8 * math.sin(t * 1.3)
    blit(c, R.compose(scr), cx, cy, alpha=p)
    # theme switch button beside the phone, tapped by the finger
    on = t > t_tap
    btn = A.chip("🌙" if not on else "☀️", "Dark mode" if not on else "Light mode", 36, BLUE if not on else ORANGE)
    bx, by = cx + 470, 560
    blit(c, btn, bx, by, alpha=p, scale=0.92 if t_tap <= t < t_tap + 0.15 else 1.0)
    dt = t - t_tap
    if -0.45 < dt < 0.75:
        a = ease_out(clamp((dt + 0.45) / 0.3)) * (1 - clamp((dt - 0.25) / 0.35))
        blit(c, _dot(46, (255, 255, 255, 220)), bx - btn.width / 2 + 50, by + 30 * (1 - a), alpha=a)
        if dt >= 0:
            q = clamp(dt / 0.6)
            r = int(30 + 60 * ease_out(q))
            ring = Image.new("RGBA", (2 * r + 8, 2 * r + 8), (0, 0, 0, 0))
            ImageDraw.Draw(ring).ellipse([4, 4, 2 * r + 4, 2 * r + 4], outline=(147, 197, 253, int(220 * (1 - q))), width=5)
            blit(c, ring, bx - btn.width / 2 + 50, by)


def scene_tech(A, c, t, d):
    l1 = text_img("Built with Flutter & Firebase", head(92), WHITE)
    line_in(c, l1, W / 2, 250, t, 0.15, anchor="c")
    items = [("💙", "Flutter"), ("🔐", "Firebase Auth"), ("🔥", "Cloud Firestore"),
             ("🍏", "Open Food Facts API"), ("📊", "fl_chart"), ("🔄", "Offline-first sync")]
    rows = [items[:3], items[3:]]
    y = 500
    k = 0
    for row in rows:
        chips = [A.chip(e, lab, 40) for e, lab in row]
        total_w = sum(ch.width for ch in chips) + 36 * (len(chips) - 1)
        x = W / 2 - total_w / 2
        for ch in chips:
            p = ease_back(prog(t, 0.5 + k * 0.18, 1.1 + k * 0.18))
            blit(c, ch, x + ch.width / 2, y + ch.height / 2, alpha=clamp(p), scale=max(0.01, 0.6 + 0.4 * p))
            x += ch.width + 36
            k += 1
        y += 150


def scene_stats(A, c, t, d):
    l1 = text_img("Tested and verified", head(92), WHITE)
    line_in(c, l1, W / 2, 230, t, 0.15, anchor="c")
    stats = [("4 / 4", "unit tests passing"), ("0", "analyzer issues"),
             ("403", "outsiders blocked by\nFirestore security rules"), ("16", "bugs logged and fixed")]
    cw, gap = 380, 36
    x0 = W / 2 - (4 * cw + 3 * gap) / 2
    for i, (big, cap) in enumerate(stats):
        p = ease_back(prog(t, 0.4 + i * 0.2, 1.0 + i * 0.2))
        card = A.stat_card(big, cap, cw)
        blit(c, card, x0 + i * (cw + gap) + cw / 2, 560, alpha=clamp(p), scale=max(0.01, 0.7 + 0.3 * p))
    note = text_img("Full results: TEST_REPORT.md", body(34), SOFT)
    line_in(c, note, W / 2, 820, t, 1.4, anchor="c")


def scene_outro(A, c, t, d):
    p = ease_back(prog(t, 0.0, 0.8))
    blit(c, A.logo_glow, W / 2, 380, alpha=clamp(p))
    blit(c, A.logo, W / 2, 380, scale=max(0.01, 0.8 * p))
    title = text_img("NutriTrack", head(132), WHITE)
    line_in(c, title, W / 2, 620, t, 0.4, anchor="c")
    tag = text_img("Eat well. Track smarter.", semi(56), GREEN)
    line_in(c, tag, W / 2, 725, t, 0.8, anchor="c")
    cred = text_img("Hammad Mehdi  ·  261039023  ·  Mobile App Development (FA2026)", body(30), SOFT)
    line_in(c, cred, W / 2, 930, t, 1.4, anchor="c")


def render_scene(A, sc, t):
    c = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = sc["dur"]
    kind = sc["id"]
    if kind == "intro":
        scene_intro(A, c, t, d)
    elif kind == "logo":
        scene_logo(A, c, t, d)
    elif kind == "feature":
        scene_feature(A, c, t, d, sc)
    elif kind == "offline":
        scene_offline(A, c, t, d)
    elif kind == "dark":
        scene_dark(A, c, t, d)
    elif kind == "tech":
        scene_tech(A, c, t, d)
    elif kind == "stats":
        scene_stats(A, c, t, d)
    elif kind == "outro":
        scene_outro(A, c, t, d)
    return c


def frame_at(A, T, total):
    frame = background(A, T)
    active = [sc for sc in SCENES if sc["start"] <= T < sc["start"] + sc["dur"]]
    for sc in active:
        layer = render_scene(A, sc, T - sc["start"])
        a_in = prog(T, sc["start"], sc["start"] + XF) if sc is not SCENES[0] else 1.0
        a_out = 1 - prog(T, sc["start"] + sc["dur"] - XF, sc["start"] + sc["dur"]) if sc is not SCENES[-1] else 1.0
        blit(frame, layer, 0, 0, alpha=min(a_in, a_out), anchor="lt")
    # fade from / to black
    k = min(prog(T, 0, 0.8), 1 - prog(T, total - 1.2, total))
    if k < 1:
        frame = Image.blend(Image.new("RGBA", (W, H), (0, 0, 0, 255)), frame, k)
    return frame.convert("RGB")


# ── main ────────────────────────────────────────────────────────────────────
def main():
    global SCENES, OUT, VO_PREFIX
    if "--demo" in sys.argv:
        SCENES, VO_PREFIX = DEMO_SCENES, "demo"
        OUT = os.path.join(ROOT, "261039023_AppDemo.mp4")
    total = make_voice()
    print(f"timeline: {total:.1f} s")
    for sc in SCENES:
        print(f"  {sc['start']:6.2f}s  {sc['dur']:5.2f}s  {sc['id']:8s} {sc.get('shot', '')}")
    A = Assets()

    if "--stills" in sys.argv:
        times = []
        for sc in SCENES:
            times += [sc["start"] + sc["dur"] * 0.25, sc["start"] + sc["dur"] * 0.7]
        thumbs = [frame_at(A, T, total).resize((640, 360), Image.LANCZOS) for T in times]
        cols = 4
        rows = math.ceil(len(thumbs) / cols)
        sheet = Image.new("RGB", (cols * 650 + 10, rows * 370 + 10), (60, 60, 60))
        for i, th in enumerate(thumbs):
            sheet.paste(th, (10 + (i % cols) * 650, 10 + (i // cols) * 370))
        sheet.save(os.path.join(TMP, "stills.png"))
        print("stills ->", os.path.join(TMP, "stills.png"))
        return

    audio = make_audio(total)
    n_frames = int(total * FPS)
    cmd = [FFMPEG, "-y", "-loglevel", "error",
           "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
           "-i", audio,
           "-c:v", "libx264", "-preset", "medium", "-crf", "18", "-pix_fmt", "yuv420p",
           "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", "-shortest", OUT]
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE)
    for i in range(n_frames):
        proc.stdin.write(frame_at(A, i / FPS, total).tobytes())
        if i % (FPS * 5) == 0:
            print(f"  frame {i}/{n_frames}", flush=True)
    proc.stdin.close()
    proc.wait()
    print("done ->", OUT)


if __name__ == "__main__":
    main()
