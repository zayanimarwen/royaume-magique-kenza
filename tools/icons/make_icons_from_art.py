#!/usr/bin/env python3
"""Icônes Android (adaptatives + anciennes) et web à partir des illustrations du lot 14.

Sources (lot 22, 21/12) : tools/icons/lot22/icone_app_premier_plan.png (1024², transparent) et
icone_app_arriere_plan.png (1024², opaque). Remplace make_icons.py (dessin
programmatique d'origine, gardé pour l'historique).

Le premier plan est réduit pour tenir dans la zone sûre d'Android (cercle de
66 dp sur 108 dp) : tout pixel opaque reste à moins de 30,5 % du côté du centre.

Usage : python3 tools/icons/make_icons_from_art.py   (depuis la racine du projet)
"""
from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
SRC = Path(__file__).resolve().parent / "lot22"  # lot14/ = ancienne icône, gardée
RES = ROOT / "android" / "app" / "src" / "main" / "res"
WEB = ROOT / "web"
SAFE = 0.305  # rayon sûr / côté du calque (33 dp / 108 dp ≈ 0,3056)

DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def foreground() -> Image.Image:
    fg = Image.open(SRC / "icone_app_premier_plan.png").convert("RGBA")
    n = fg.width
    a = np.array(fg)[..., 3]
    ys, xs = np.nonzero(a)
    r = float(np.sqrt((xs - (n - 1) / 2) ** 2 + (ys - (n - 1) / 2) ** 2).max())
    k = min(1.0, SAFE * n / r)
    if k < 1.0:
        small = fg.resize((round(n * k), round(n * k)), Image.LANCZOS)
        out = Image.new("RGBA", (n, n), (0, 0, 0, 0))
        out.paste(small, ((n - small.width) // 2, (n - small.height) // 2), small)
        fg = out
    return fg


def background() -> Image.Image:
    return Image.open(SRC / "icone_app_arriere_plan.png").convert("RGBA")


def composite(fg: Image.Image, bg: Image.Image) -> Image.Image:
    c = bg.copy()
    c.alpha_composite(fg)
    return c


def visible(full: Image.Image) -> Image.Image:
    """Partie visible d'une icône adaptative (72 dp centraux sur 108)."""
    n = full.width
    m = round(n * 18 / 108)
    return full.crop((m, m, n - m, n - m))


def masked(img: Image.Image, size: int, radius: float) -> Image.Image:
    """Réduit [img] à [size] et applique un masque arrondi (radius en fraction du côté ; 0.5 = cercle)."""
    big = 4 * size
    mask = Image.new("L", (big, big), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, big - 1, big - 1), radius=radius * big, fill=255)
    out = img.resize((big, big), Image.LANCZOS)
    out.putalpha(mask)
    return out.resize((size, size), Image.LANCZOS)


def main() -> None:
    fg, bg = foreground(), background()
    full = composite(fg, bg)
    face = visible(full)
    for d, k in DENSITIES.items():
        folder = RES / f"mipmap-{d}"
        layer = round(108 * k)
        fg.resize((layer, layer), Image.LANCZOS).save(folder / "ic_launcher_foreground.png")
        bg.convert("RGB").resize((layer, layer), Image.LANCZOS).save(folder / "ic_launcher_background.png")
        legacy = round(48 * k)
        masked(face, legacy, 0.22).save(folder / "ic_launcher.png")
        masked(face, legacy, 0.5).save(folder / "ic_launcher_round.png")
    # Web : icônes arrondies, versions « maskable » à fond plein, favicon.
    masked(face, 192, 0.22).save(WEB / "icons" / "Icon-192.png")
    masked(face, 512, 0.22).save(WEB / "icons" / "Icon-512.png")
    full.resize((192, 192), Image.LANCZOS).save(WEB / "icons" / "Icon-maskable-192.png")
    full.resize((512, 512), Image.LANCZOS).save(WEB / "icons" / "Icon-maskable-512.png")
    face.convert("RGB").resize((180, 180), Image.LANCZOS).save(WEB / "icons" / "apple-touch-icon.png")
    masked(face, 64, 0.22).save(WEB / "favicon.png")
    print("icônes écrites")


if __name__ == "__main__":
    main()
