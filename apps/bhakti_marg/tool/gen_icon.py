"""Generates the app icon (saffron sunrise, glowing Om, lotus petals) for
Android (legacy + adaptive), iOS and the Play Store listing (512 px).
Run from the app folder: python3 tool/gen_icon.py"""
import math, os
from PIL import Image, ImageDraw, ImageFilter, ImageFont

S = 1024
FONT = "assets/fonts/TiroDevanagariHindi-Regular.ttf"

def lerp(a, b, t): return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))

def background(size, rounded):
    img = Image.new("RGBA", (size, size))
    px = img.load()
    top, mid, bot = (255, 183, 77), (239, 108, 0), (142, 36, 0)
    cx, cy = size * 0.5, size * 0.38
    for y in range(size):
        for x in range(size):
            d = min(1.0, math.hypot(x - cx, y - cy) / (size * 0.78))
            c = lerp(top, mid, d / 0.55) if d < 0.55 else lerp(mid, bot, (d - 0.55) / 0.45)
            px[x, y] = c + (255,)
    if rounded:
        mask = Image.new("L", (size, size), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, size - 1, size - 1], radius=int(size * 0.22), fill=255)
        img.putalpha(mask)
    return img

def emblem(size, scale=1.0):
    """Om with a soft halo and a ring of lotus petals, on transparency."""
    layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    cx, cy = size / 2, size / 2
    # Halo
    halo = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    r = size * 0.30 * scale
    hd.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 241, 200, 150))
    layer = Image.alpha_composite(layer, halo.filter(ImageFilter.GaussianBlur(size * 0.05)))
    # Lotus petals
    petals = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    pd = ImageDraw.Draw(petals)
    pr, pw, ph = size * 0.37 * scale, size * 0.03 * scale, size * 0.085 * scale
    for i in range(16):
        a = 2 * math.pi * i / 16
        px, py = cx + pr * math.cos(a), cy + pr * math.sin(a)
        petal = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        ImageDraw.Draw(petal).ellipse([px - pw, py - ph, px + pw, py + ph], fill=(255, 236, 179, 120))
        petals = Image.alpha_composite(petals, petal.rotate(-math.degrees(a) + 90, center=(px, py)))
    layer = Image.alpha_composite(layer, petals)
    # Om glyph with glow
    font = ImageFont.truetype(FONT, int(size * 0.56 * scale))
    glyph = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glyph)
    box = gd.textbbox((0, 0), "ॐ", font=font)
    w, h = box[2] - box[0], box[3] - box[1]
    pos = (cx - w / 2 - box[0], cy - h / 2 - box[1])
    glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    ImageDraw.Draw(glow).text(pos, "ॐ", font=font, fill=(255, 255, 255, 255), stroke_width=int(size * 0.02 * scale), stroke_fill=(255, 255, 255, 255))
    layer = Image.alpha_composite(layer, glow.filter(ImageFilter.GaussianBlur(size * 0.02)))
    gd.text(pos, "ॐ", font=font, fill=(122, 28, 0, 255), stroke_width=max(1, int(size * 0.008 * scale)), stroke_fill=(122, 28, 0, 255))
    return Image.alpha_composite(layer, glyph)

def save(img, path, size):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.resize((size, size), Image.LANCZOS).save(path)

full = Image.alpha_composite(background(S, rounded=False), emblem(S))
rounded = Image.alpha_composite(background(S, rounded=True), emblem(S))

# iOS: square, opaque (the system rounds the corners).
ios_dir = "ios/Runner/Assets.xcassets/AppIcon.appiconset"
for name in os.listdir(ios_dir):
    if name.endswith(".png"):
        dim = float(name.split("-")[-1].split("x")[0])
        mult = int(name.split("@")[1][0])
        save(full.convert("RGB"), f"{ios_dir}/{name}", int(round(dim * mult)))

# Android legacy launcher icons.
for folder, px in {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}.items():
    save(rounded, f"android/app/src/main/res/mipmap-{folder}/ic_launcher.png", px)
    # Adaptive icon foreground: emblem inside the 66% safe zone.
    fg = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    fg = Image.alpha_composite(fg, emblem(S, scale=0.72))
    save(fg, f"android/app/src/main/res/mipmap-{folder}/ic_launcher_foreground.png", int(px * 108 / 48))
    save(background(S, rounded=False), f"android/app/src/main/res/mipmap-{folder}/ic_launcher_background.png", int(px * 108 / 48))

os.makedirs("android/app/src/main/res/mipmap-anydpi-v26", exist_ok=True)
open("android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml", "w").write(
    """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
""")

# Play Store listing icon and an in-app copy.
save(full.convert("RGB"), "store/play_icon_512.png", 512)
save(rounded, "assets/images/app_icon.png", 512)
print("icons written")
