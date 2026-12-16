#!/usr/bin/env python3
"""Génère les icônes du Royaume Magique de Kenza (Android + web).

Dessin original (château + étoile sur fond violet pastel), entièrement
vectoriel via Pillow, rendu en sur-échantillonnage puis réduit.

Usage : python3 tools/icons/make_icons.py   (depuis la racine du projet)
Dépendance : Pillow (pip install Pillow).
"""
from __future__ import annotations

import math
import os
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
RES = ROOT / "android" / "app" / "src" / "main" / "res"
WEB = ROOT / "web"

SS = 4  # facteur de sur-échantillonnage

# Palette pastel
BG_TOP = (214, 196, 255)
BG_BOTTOM = (176, 146, 240)
WALL = (255, 247, 252)
WALL_SHADE = (240, 222, 244)
TOWER = (255, 214, 236)
TOWER_SHADE = (246, 190, 222)
ROOF = (236, 104, 168)
ROOF_SHADE = (214, 80, 148)
DOOR = (124, 86, 214)
WINDOW = (150, 116, 230)
STAR = (255, 210, 72)
STAR_EDGE = (245, 170, 40)
CLOUD = (255, 255, 255)
CLOUD_SHADE = (232, 224, 252)
OUTLINE = (110, 72, 170)
SPARKLE = (255, 255, 255)


def lerp(a, b, t):
    return tuple(int(round(x + (y - x) * t)) for x, y in zip(a, b))


def background(size: int) -> Image.Image:
    """Fond violet pastel avec dégradé radial doux et petites étincelles."""
    img = Image.new("RGB", (size, size))
    px = img.load()
    cx, cy = size * 0.45, size * 0.35
    maxd = math.hypot(size, size) * 0.75
    for y in range(size):
        for x in range(size):
            d = math.hypot(x - cx, y - cy) / maxd
            px[x, y] = lerp(BG_TOP, BG_BOTTOM, min(1.0, d))
    img = img.convert("RGBA")
    d = ImageDraw.Draw(img)
    for fx, fy, fr in [(0.14, 0.16, 0.018), (0.86, 0.72, 0.014), (0.12, 0.62, 0.012),
                       (0.30, 0.08, 0.010), (0.90, 0.40, 0.010)]:
        sparkle(d, fx * size, fy * size, fr * size * 2.2, (255, 255, 255, 200))
    return img


def sparkle(d: ImageDraw.ImageDraw, x, y, r, fill):
    w = r * 0.28
    d.polygon([(x, y - r), (x + w, y - w), (x + r, y), (x + w, y + w),
               (x, y + r), (x - w, y + w), (x - r, y), (x - w, y - w)], fill=fill)


def star_points(cx, cy, r_out, r_in, n=5, rot=-90):
    pts = []
    for i in range(n * 2):
        r = r_out if i % 2 == 0 else r_in
        a = math.radians(rot + i * 180 / n)
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def rounded_star(size, cx, cy, r):
    """Étoile aux branches arrondies : polygone + flou + seuil."""
    layer = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(layer)
    d.polygon(star_points(cx, cy, r, r * 0.5), fill=255)
    layer = layer.filter(ImageFilter.GaussianBlur(r * 0.08))
    return layer.point(lambda v: 255 if v > 110 else 0)


def art(size: int) -> Image.Image:
    """Château + étoile sur fond transparent, dans un carré size×size."""
    S = size
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    ow = max(1, int(S * 0.018))  # épaisseur du contour

    def P(x, y):
        return (x * S, y * S)

    def rect(x0, y0, x1, y1, fill, r=0.0):
        d.rounded_rectangle([P(x0, y0), P(x1, y1)], radius=r * S, fill=fill,
                            outline=OUTLINE, width=ow)

    def tri(apex, left, right, fill):
        d.polygon([P(*apex), P(*left), P(*right)], fill=fill, outline=OUTLINE, width=ow)

    def arch(x0, y0, x1, y1, fill):
        w = x1 - x0
        d.pieslice([P(x0, y0), P(x1, y0 + w)], 180, 360, fill=fill)
        d.rectangle([P(x0, y0 + w / 2), P(x1, y1)], fill=fill)

    # Nuage sous le château
    for (x, y, r) in [(0.22, 0.88, 0.11), (0.38, 0.90, 0.13), (0.56, 0.90, 0.13),
                      (0.74, 0.88, 0.11), (0.13, 0.90, 0.07), (0.86, 0.90, 0.07)]:
        d.ellipse([P(x - r, y - r * 0.75), P(x + r, y + r * 0.75)], fill=CLOUD_SHADE)
    for (x, y, r) in [(0.22, 0.86, 0.10), (0.38, 0.87, 0.12), (0.56, 0.87, 0.12),
                      (0.74, 0.86, 0.10)]:
        d.ellipse([P(x - r, y - r * 0.7), P(x + r, y + r * 0.7)], fill=CLOUD)

    # Tours latérales
    for x0, x1 in [(0.14, 0.31), (0.69, 0.86)]:
        rect(x0, 0.44, x1, 0.86, TOWER, 0.015)
        d.rectangle([P(x1 - 0.045, 0.44 + 0.012), P(x1 - 0.012, 0.86 - 0.012)], fill=TOWER_SHADE)
        cx = (x0 + x1) / 2
        arch(cx - 0.028, 0.55, cx + 0.028, 0.64, WINDOW)
        tri((cx, 0.22), (x0 - 0.03, 0.455), (x1 + 0.03, 0.455), ROOF)
        d.polygon([P(cx, 0.22 + 0.03), P(cx + 0.012, 0.44), P(x1 + 0.005, 0.44)], fill=ROOF_SHADE)

    # Donjon central
    rect(0.29, 0.50, 0.71, 0.86, WALL, 0.012)
    d.rectangle([P(0.65, 0.512), P(0.698, 0.848)], fill=WALL_SHADE)
    # créneaux
    for x in (0.29, 0.345, 0.595, 0.65):
        rect(x, 0.44, x + 0.06, 0.52, WALL, 0.008)
    d.rectangle([P(0.292, 0.495), P(0.708, 0.525)], fill=WALL)
    d.line([P(0.29, 0.50), P(0.71, 0.50)], fill=OUTLINE, width=ow)
    # tour centrale
    rect(0.40, 0.30, 0.60, 0.50, TOWER, 0.012)
    d.rectangle([P(0.555, 0.312), P(0.588, 0.49)], fill=TOWER_SHADE)
    arch(0.47, 0.36, 0.53, 0.45, WINDOW)
    tri((0.50, 0.06), (0.365, 0.315), (0.635, 0.315), ROOF)
    d.polygon([P(0.50, 0.09), P(0.515, 0.30), P(0.625, 0.30)], fill=ROOF_SHADE)
    # porte
    arch(0.435, 0.66, 0.565, 0.86, DOOR)
    d.ellipse([P(0.535, 0.77), P(0.55, 0.785)], fill=STAR)
    # cœur au-dessus de la porte
    hx, hy, hr = 0.50, 0.585, 0.028
    d.ellipse([P(hx - hr * 1.9, hy - hr), P(hx, hy + hr * 0.6)], fill=ROOF)
    d.ellipse([P(hx, hy - hr), P(hx + hr * 1.9, hy + hr * 0.6)], fill=ROOF)
    d.polygon([P(hx - hr * 1.85, hy - hr * 0.05), P(hx + hr * 1.85, hy - hr * 0.05),
               P(hx, hy + hr * 1.9)], fill=ROOF)

    # Étoile dorée (en haut à droite)
    scx, scy, sr = 0.80, 0.14, 0.13
    edge = rounded_star(S, scx * S, scy * S, sr * S * 1.12)
    img.paste(Image.new("RGBA", (S, S), OUTLINE + (255,)), (0, 0), edge)
    inner = rounded_star(S, scx * S, scy * S, sr * S)
    img.paste(Image.new("RGBA", (S, S), STAR + (255,)), (0, 0), inner)
    d = ImageDraw.Draw(img)
    # visage de l'étoile
    er = 0.012
    for ex in (scx - 0.032, scx + 0.032):
        d.ellipse([P(ex - er, scy - er), P(ex + er, scy + er * 1.3)], fill=OUTLINE)
    d.arc([P(scx - 0.03, scy - 0.005), P(scx + 0.03, scy + 0.045)], 20, 160,
          fill=OUTLINE, width=max(1, int(S * 0.008)))
    for ex in (scx - 0.055, scx + 0.055):
        d.ellipse([P(ex - 0.014, scy + 0.022), P(ex + 0.014, scy + 0.04)], fill=(255, 150, 170))
    # petites étincelles
    sparkle(d, *P(0.16, 0.14), 0.05 * S, SPARKLE)
    sparkle(d, *P(0.93, 0.36), 0.03 * S, SPARKLE)
    return img


def compose(size: int, art_scale: float, bg: bool = True, shape: str = "square") -> Image.Image:
    big = size * SS
    canvas = background(big // 4).resize((big, big), Image.BICUBIC) if bg else \
        Image.new("RGBA", (big, big), (0, 0, 0, 0))
    a = int(big * art_scale)
    layer = art(a)
    off = (big - a) // 2
    canvas.alpha_composite(layer, (off, off + int(big * 0.01)))
    if shape != "square":
        mask = Image.new("L", (big, big), 0)
        md = ImageDraw.Draw(mask)
        if shape == "circle":
            md.ellipse([0, 0, big - 1, big - 1], fill=255)
        else:  # coins arrondis
            md.rounded_rectangle([0, 0, big - 1, big - 1], radius=big * 0.22, fill=255)
        out = Image.new("RGBA", (big, big), (0, 0, 0, 0))
        out.paste(canvas, (0, 0), mask)
        canvas = out
    return canvas.resize((size, size), Image.LANCZOS)


def save(img: Image.Image, path: Path):
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, optimize=True)
    print("écrit", path.relative_to(ROOT), img.size)


def main():
    densities = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}
    for name, f in densities.items():
        legacy = int(48 * f)
        save(compose(legacy, 0.80, shape="rounded"), RES / f"mipmap-{name}" / "ic_launcher.png")
        save(compose(legacy, 0.74, shape="circle"), RES / f"mipmap-{name}" / "ic_launcher_round.png")
        adaptive = int(108 * f)
        # Icône adaptative (Android 8+) : contenu dans la zone sûre (66/108 ≈ 0.61)
        save(compose(adaptive, 0.68, bg=False), RES / f"mipmap-{name}" / "ic_launcher_foreground.png")
        save(background(adaptive), RES / f"mipmap-{name}" / "ic_launcher_background.png")
    anydpi = RES / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    xml = ('<?xml version="1.0" encoding="utf-8"?>\n'
           '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
           '    <background android:drawable="@mipmap/ic_launcher_background" />\n'
           '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
           '</adaptive-icon>\n')
    for n in ("ic_launcher.xml", "ic_launcher_round.xml"):
        (anydpi / n).write_text(xml, encoding="utf-8")
        print("écrit", (anydpi / n).relative_to(ROOT))

    # Web
    save(compose(192, 0.84), WEB / "icons" / "Icon-192.png")
    save(compose(512, 0.84), WEB / "icons" / "Icon-512.png")
    # maskable : zone sûre = cercle de 80 % → contenu réduit
    save(compose(192, 0.70), WEB / "icons" / "Icon-maskable-192.png")
    save(compose(512, 0.70), WEB / "icons" / "Icon-maskable-512.png")
    save(compose(64, 0.86, shape="rounded"), WEB / "favicon.png")
    save(compose(180, 0.84), WEB / "icons" / "apple-touch-icon.png")


if __name__ == "__main__":
    os.chdir(ROOT)
    main()
