"""Portfolio presentations for Ceylon Review from real app captures.

Generic device frames (no manufacturer logos), drawn here; screenshots are
placed unaltered except for scaling and the screen's rounded corners.
"""
import json
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

# The app's own fonts (PR #50 adds Fraunces): <repo>/app/assets/fonts
FONTS = Path(__file__).resolve().parents[4] / "app/assets/fonts"
SRC = Path(sys.argv[1])          # final2/
OUT = Path(sys.argv[2])          # docs/portfolio/ceylon-review/
ACCENT = (145, 132, 230)
TEAL = (63, 184, 201)
INK = (242, 240, 250)
MUTED = (169, 167, 189)


def font(name, size):
    return ImageFont.truetype(str(FONTS / name), size)


def rr_mask(size, r, scale=4):
    big = Image.new("L", (size[0] * scale, size[1] * scale), 0)
    ImageDraw.Draw(big).rounded_rectangle([0, 0, big.width - 1, big.height - 1], r * scale, fill=255)
    return big.resize(size, Image.LANCZOS)


def vgrad(size, top, bottom):
    g = Image.new("RGB", (1, 256))
    for y in range(256):
        t = y / 255
        g.putpixel((0, y), tuple(int(a + (b - a) * t) for a, b in zip(top, bottom)))
    return g.resize(size, Image.BICUBIC)


def hgrad(size, stops):
    """stops: list of (pos, rgb)."""
    g = Image.new("RGB", (256, 1))
    for x in range(256):
        t = x / 255
        for (p0, c0), (p1, c1) in zip(stops, stops[1:]):
            if p0 <= t <= p1:
                u = (t - p0) / (p1 - p0 or 1)
                g.putpixel((x, 0), tuple(int(a + (b - a) * u) for a, b in zip(c0, c1)))
                break
    return g.resize(size, Image.BICUBIC)


# ---------------------------------------------------------------- devices
def iphone(shot: Image.Image) -> Image.Image:
    """Titanium-edged phone with a pill-shaped camera island."""
    W, H = shot.size                       # 1290 x 2796
    bezel, rim, btn = 34, 16, 10
    ow, oh = W + 2 * (bezel + rim), H + 2 * (bezel + rim)
    R = 165 + bezel + rim
    dev = Image.new("RGBA", (ow + 2 * btn, oh), (0, 0, 0, 0))
    # side buttons (left: action + volume, right: power)
    d = ImageDraw.Draw(dev)
    for y, h in ((560, 150), (800, 240), (1100, 240)):
        d.rounded_rectangle([0, y, btn + 8, y + h], 6, fill=(118, 116, 124, 255))
    d.rounded_rectangle([ow + btn - 8, 920, ow + 2 * btn, 920 + 360], 6, fill=(118, 116, 124, 255))
    # titanium rim with a brushed horizontal gradient
    rimimg = hgrad((ow, oh), [(0, (92, 90, 98)), (0.08, (168, 166, 172)), (0.5, (120, 118, 126)),
                              (0.92, (170, 168, 175)), (1, (88, 86, 94))])
    dev.paste(rimimg, (btn, 0), rr_mask((ow, oh), R))
    inner = Image.new("RGB", (ow - 2 * rim, oh - 2 * rim), (8, 8, 11))
    dev.paste(inner, (btn + rim, rim), rr_mask(inner.size, R - rim))
    dev.paste(shot.convert("RGB"), (btn + rim + bezel, rim + bezel), rr_mask((W, H), 165))
    # camera island: 125 x 37 pt at 11 pt from the top (3x)
    iw, ih, top = 375, 111, 33
    x0 = btn + rim + bezel + (W - iw) // 2
    y0 = rim + bezel + top
    island = Image.new("RGBA", (iw, ih), (0, 0, 0, 255))
    dev.paste(island, (x0, y0), rr_mask((iw, ih), ih // 2))
    ImageDraw.Draw(dev).ellipse([x0 + iw - 86, y0 + 34, x0 + iw - 44, y0 + 76], fill=(16, 18, 32, 255))
    return dev


def android(shot: Image.Image) -> Image.Image:
    """Matte graphite phone with even bezels and a punch-hole camera."""
    W, H = shot.size
    bezel, rim, btn = 40, 12, 10
    ow, oh = W + 2 * (bezel + rim), H + 2 * (bezel + rim)
    R = 120 + bezel + rim
    dev = Image.new("RGBA", (ow + 2 * btn, oh), (0, 0, 0, 0))
    d = ImageDraw.Draw(dev)
    d.rounded_rectangle([ow + btn - 8, 760, ow + 2 * btn, 760 + 210], 5, fill=(70, 72, 80, 255))
    d.rounded_rectangle([ow + btn - 8, 1080, ow + 2 * btn, 1080 + 390], 5, fill=(70, 72, 80, 255))
    rimimg = hgrad((ow, oh), [(0, (46, 48, 56)), (0.06, (84, 87, 98)), (0.5, (58, 60, 68)),
                              (0.94, (86, 89, 100)), (1, (44, 46, 54))])
    dev.paste(rimimg, (btn, 0), rr_mask((ow, oh), R))
    inner = Image.new("RGB", (ow - 2 * rim, oh - 2 * rim), (6, 6, 9))
    dev.paste(inner, (btn + rim, rim), rr_mask(inner.size, R - rim))
    dev.paste(shot.convert("RGB"), (btn + rim + bezel, rim + bezel), rr_mask((W, H), 120))
    cx, cy, r = btn + rim + bezel + W // 2, rim + bezel + 66, 22
    ImageDraw.Draw(dev).ellipse([cx - r, cy - r, cx + r, cy + r], fill=(0, 0, 0, 255))
    ImageDraw.Draw(dev).ellipse([cx - 8, cy - 8, cx + 8, cy + 8], fill=(18, 20, 34, 255))
    return dev


# ---------------------------------------------------------------- canvas
def canvas(W, H, seed=7, glows=((0.5, 0.78, ACCENT, 0.30), (0.12, 0.1, TEAL, 0.10))):
    bg = vgrad((W, H), (27, 29, 44), (11, 12, 19)).convert("RGBA")
    for gx, gy, col, a in glows:
        layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
        rx, ry = W * 0.42, H * 0.30
        ImageDraw.Draw(layer).ellipse([W * gx - rx, H * gy - ry, W * gx + rx, H * gy + ry],
                                      fill=col + (int(255 * a),))
        bg.alpha_composite(layer.filter(ImageFilter.GaussianBlur(min(W, H) * 0.12)))
    # fine grain so gradients don't band in JPEG
    rnd = random.Random(seed)
    noise = Image.effect_noise((W // 2, H // 2), 18).resize((W, H)).convert("L")
    grain = Image.merge("RGBA", (noise, noise, noise, Image.new("L", (W, H), 7)))
    bg.alpha_composite(grain)
    return bg


def place(bg, dev, x, y, shadow=0.55):
    a = dev.split()[3]
    sh = Image.new("RGBA", bg.size, (0, 0, 0, 0))
    blur = max(30, dev.height // 28)
    sh.paste((0, 0, 0, int(255 * shadow)), (int(x + dev.width * 0.02), int(y + dev.height * 0.03)), a)
    bg.alpha_composite(sh.filter(ImageFilter.GaussianBlur(blur)))
    bg.alpha_composite(dev, (int(x), int(y)))


def fit(dev, height):
    return dev.resize((round(dev.width * height / dev.height), height), Image.LANCZOS)


def text(d, xy, s, f, fill, anchor="la", spacing=0):
    if spacing:
        x, y = xy
        if anchor[0] == "m":
            total = sum(d.textlength(c, font=f) + spacing for c in s) - spacing
            x -= total / 2
            anchor = "l" + anchor[1]
        for c in s:
            d.text((x, y), c, font=f, fill=fill, anchor=anchor)
            x += d.textlength(c, font=f) + spacing
    else:
        d.text(xy, s, font=f, fill=fill, anchor=anchor)


def save(img, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    img.convert("RGB").save(path, "JPEG", quality=90, optimize=True, progressive=True, subsampling=0)


OSM = "Map data © OpenStreetMap contributors"
SCREENS = json.loads((Path(__file__).parent / "screens.json").read_text())


def shot(lang, key):
    return Image.open(SRC / lang / f"{key}.png")


# ---------------------------------------------------------------- singles
def singles(kind, maker, folder):
    for key, title in SCREENS.items():
        W, H = 2000, 2600
        bg = canvas(W, H, glows=((0.5, 0.72, ACCENT, 0.28), (0.1, 0.08, TEAL, 0.08)))
        dev = fit(maker(shot("en", key)), 2150)
        place(bg, dev, (W - dev.width) / 2, 150)
        d = ImageDraw.Draw(bg)
        cap = f"Ceylon Review  ·  {title}"
        text(d, (W / 2, H - 120), cap, font("Inter-Medium.ttf", 40), MUTED, anchor="ms")
        if key == "06-map":
            text(d, (W / 2, H - 62), OSM, font("Inter-Regular.ttf", 30), MUTED, anchor="ms")
        save(bg, OUT / folder / f"{kind}-{key}.jpg")


# ---------------------------------------------------------------- compositions
def hero():
    W, H = 4000, 2600
    bg = canvas(W, H, glows=((0.66, 0.62, ACCENT, 0.32), (0.92, 0.12, TEAL, 0.12), (0.4, 1.0, (232, 140, 110), 0.10)))
    d = ImageDraw.Draw(bg)
    text(d, (260, 760), "CEYLON REVIEW", font("Inter-SemiBold.ttf", 44), ACCENT, spacing=10)
    f = font("Fraunces-SemiBold.ttf", 150)
    text(d, (252, 920), "Places you'll", f, INK)
    text(d, (252, 1090), "love, across", f, INK)
    text(d, (252, 1260), "the island.", f, INK)
    body = font("Inter-Regular.ttf", 50)
    for i, line in enumerate(["A trilingual travel-review app for Sri Lanka —",
                              "discover places, read real reviews, write your own."]):
        text(d, (260, 1440 + i * 78), line, body, MUTED)
    # Inter has no Sinhala/Tamil glyphs: draw each script in its own font.
    x, y = 260, 1440 + 2 * 78 + body.getmetrics()[0]   # shared baseline
    for seg, fn in (("Flutter · Supabase · English, ", "Inter-Regular.ttf"),
                    ("සිංහල", "NotoSansSinhala-Regular.ttf"), (", ", "Inter-Regular.ttf"),
                    ("தமிழ்", "NotoSansTamil-Regular.ttf")):
        f2 = font(fn, 50 if fn.startswith("Inter") else 44)
        d.text((x, y), seg, font=f2, fill=MUTED, anchor="ls")
        x += d.textlength(seg, font=f2)
    phones = [("03-place-ministry-of-crab", 2050, 2020, 330),
              ("04-place-mirissa-beach", 3240, 2020, 330),
              ("01-home", 2600, 2300, 150)]
    for key, x, h, y in phones:
        dev = fit(iphone(shot("en", key)), h)
        place(bg, dev, x - dev.width / 2, y)
    save(bg, OUT / "showcase-compositions" / "01-hero-iphone.jpg")


def flow():
    keys = ["01-home", "02-explore-categories-beaches", "03-place-ministry-of-crab", "07-write-review"]
    labels = ["Discover", "Explore categories", "Place details", "Write a review"]
    W, H = 4400, 2600
    bg = canvas(W, H, glows=((0.5, 0.75, ACCENT, 0.26), (0.05, 0.05, TEAL, 0.08)))
    d = ImageDraw.Draw(bg)
    text(d, (W / 2, 230), "From discovery to review", font("Fraunces-SemiBold.ttf", 110), INK, anchor="ms")
    text(d, (W / 2, 320), "THE CORE FLOW", font("Inter-SemiBold.ttf", 38), ACCENT, anchor="ms", spacing=8)
    for i, (k, lab) in enumerate(zip(keys, labels)):
        dev = fit(iphone(shot("en", k)), 1950)
        cx = 640 + i * 1040
        place(bg, dev, cx - dev.width / 2, 430)
        text(d, (cx, 2490), f"{i + 1:02d}", font("Inter-SemiBold.ttf", 36), ACCENT, anchor="ms")
        text(d, (cx, 2545), lab, font("Inter-Medium.ttf", 44), MUTED, anchor="ms")
    save(bg, OUT / "showcase-compositions" / "02-core-flow-iphone.jpg")


def trilingual(key, name, out):
    W, H = 3800, 2700
    bg = canvas(W, H, glows=((0.5, 0.8, ACCENT, 0.26), (0.9, 0.1, TEAL, 0.08)))
    d = ImageDraw.Draw(bg)
    text(d, (W / 2, 230), "Built for every Sri Lankan", font("Fraunces-SemiBold.ttf", 110), INK, anchor="ms")
    text(d, (W / 2, 320), f"{name.upper()} · ENGLISH · SINHALA · TAMIL", font("Inter-SemiBold.ttf", 38),
         ACCENT, anchor="ms", spacing=6)
    labs = {"en": ("English", "Inter-Medium.ttf"), "si": ("සිංහල", "NotoSansSinhala-Medium.ttf"),
            "ta": ("தமிழ்", "NotoSansTamil-Medium.ttf")}
    for i, lang in enumerate(("en", "si", "ta")):
        dev = fit(iphone(shot(lang, key)), 2050)
        cx = 700 + i * 1200
        place(bg, dev, cx - dev.width / 2, 430)
        lab, fn = labs[lang]
        text(d, (cx, 2600), lab, font(fn, 50), MUTED, anchor="ms")
    save(bg, OUT / "showcase-compositions" / out)


def cross_platform():
    W, H = 3600, 2600
    bg = canvas(W, H, glows=((0.3, 0.7, ACCENT, 0.26), (0.75, 0.6, TEAL, 0.16)))
    d = ImageDraw.Draw(bg)
    text(d, (W / 2, 230), "One codebase, iOS and Android", font("Fraunces-SemiBold.ttf", 110), INK, anchor="ms")
    text(d, (W / 2, 320), "FLUTTER · SUPABASE", font("Inter-SemiBold.ttf", 38), ACCENT, anchor="ms", spacing=8)
    a = fit(iphone(shot("en", "01-home")), 2000)
    b = fit(android(shot("en", "06-map")), 2000)
    place(bg, a, W * 0.30 - a.width / 2, 430)
    place(bg, b, W * 0.70 - b.width / 2, 430)
    f = font("Inter-Medium.ttf", 42)
    text(d, (W * 0.30, 2530), "iPhone · Discover", f, MUTED, anchor="ms")
    text(d, (W * 0.70, 2530), "Android · Interactive map", f, MUTED, anchor="ms")
    text(d, (W * 0.70, 2580), OSM, font("Inter-Regular.ttf", 28), MUTED, anchor="ms")
    save(bg, OUT / "showcase-compositions" / "05-cross-platform.jpg")


def overview():
    keys = list(SCREENS)
    W, H = 5200, 3500
    bg = canvas(W, H, glows=((0.5, 0.55, ACCENT, 0.24), (0.1, 0.1, TEAL, 0.08), (0.9, 0.95, (232, 140, 110), 0.08)))
    d = ImageDraw.Draw(bg)
    text(d, (W / 2, 220), "Ceylon Review — every screen", font("Fraunces-SemiBold.ttf", 110), INK, anchor="ms")
    text(d, (W / 2, 300), "NOCTURNE CINEMA · PHASE 1 DESIGN SYSTEM", font("Inter-SemiBold.ttf", 36), ACCENT,
         anchor="ms", spacing=6)
    rows = [keys[:5], keys[5:]]
    for r, row in enumerate(rows):
        for i, k in enumerate(row):
            dev = fit(iphone(shot("en", k)), 1380)
            cx = W / 2 + (i - (len(row) - 1) / 2) * 960
            y = 400 + r * 1500
            place(bg, dev, cx - dev.width / 2, y, shadow=0.5)
            text(d, (cx, y + 1440), SCREENS[k], font("Inter-Medium.ttf", 34), MUTED, anchor="ms")
    text(d, (W / 2, H - 40), OSM + " (map screen)", font("Inter-Regular.ttf", 26), MUTED, anchor="ms")
    save(bg, OUT / "showcase-compositions" / "06-all-screens-overview.jpg")


def auth():
    W, H = 3000, 2600
    bg = canvas(W, H, glows=((0.5, 0.7, ACCENT, 0.28), (0.1, 0.1, TEAL, 0.08)))
    d = ImageDraw.Draw(bg)
    text(d, (W / 2, 230), "Sign in or join in seconds", font("Fraunces-SemiBold.ttf", 110), INK, anchor="ms")
    text(d, (W / 2, 320), "SUPABASE AUTH", font("Inter-SemiBold.ttf", 38), ACCENT, anchor="ms", spacing=8)
    for i, (k, lab, mk) in enumerate((("10a-login", "Sign in · iPhone", iphone),
                                      ("10b-register", "Create account · Android", android))):
        dev = fit(mk(shot("en", k)), 2000)
        cx = W * (0.3 + 0.4 * i)
        place(bg, dev, cx - dev.width / 2, 430)
        text(d, (cx, 2540), lab, font("Inter-Medium.ttf", 42), MUTED, anchor="ms")
    save(bg, OUT / "showcase-compositions" / "07-sign-in-and-register.jpg")


def android_trio():
    W, H = 4000, 2600
    bg = canvas(W, H, glows=((0.5, 0.7, TEAL, 0.20), (0.2, 0.2, ACCENT, 0.18)))
    d = ImageDraw.Draw(bg)
    text(d, (W / 2, 230), "Search, save and share what you love", font("Fraunces-SemiBold.ttf", 110), INK,
         anchor="ms")
    text(d, (W / 2, 320), "ANDROID", font("Inter-SemiBold.ttf", 38), ACCENT, anchor="ms", spacing=8)
    for i, (k, lab) in enumerate((("08-search-beach", "Search"), ("04-place-mirissa-beach", "Place details"),
                                  ("09-profile", "Your profile"))):
        dev = fit(android(shot("en", k)), 2000 if i == 1 else 1850)
        cx = W / 2 + (i - 1) * 1200
        y = 420 if i == 1 else 500
        place(bg, dev, cx - dev.width / 2, y)
        text(d, (cx, 2540), lab, font("Inter-Medium.ttf", 42), MUTED, anchor="ms")
    save(bg, OUT / "showcase-compositions" / "08-android-search-detail-profile.jpg")


if __name__ == "__main__":
    what = sys.argv[3] if len(sys.argv) > 3 else "all"
    if what in ("all", "iphone"):
        singles("iphone", iphone, "iphone-presentations")
    if what in ("all", "android"):
        singles("android", android, "android-presentations")
    if what in ("all", "comp"):
        hero()
        flow()
        trilingual("01-home", "Discover", "03-trilingual-home.jpg")
        trilingual("03-place-ministry-of-crab", "Place details", "04-trilingual-place-details.jpg")
        cross_platform()
        overview()
        auth()
        android_trio()
