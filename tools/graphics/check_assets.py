#!/usr/bin/env python3
"""Contrôle et intégration d'un lot d'illustrations.

    python3 tools/graphics/check_assets.py /mnt/project-files/graphics-inbox/lot_01_20261218/
    python3 tools/graphics/check_assets.py /mnt/project-files/graphics-inbox/lot_01_20261218/ --apply

Règles : docs/graphics/GRAPHICS_INTEGRATION_PLAN.md § 9 et § 10.2.
Code de sortie : 0 conforme, 1 avertissements, 2 rejets.

Le lot est d'abord copié dans un dossier local (le dossier partagé est un
montage réseau lent) ; seul le dossier désigné est lu, sans récursion.
Les sorties (rapport.md, planche_contact.png) sont écrites dans le lot.
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import re
import shutil
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageDraw, ImageOps

ROOT = Path(__file__).resolve().parents[2]
INVENTORY = ROOT / "docs/graphics/ASSETS_MANIFEST.json"
EMBEDDED = ROOT / "assets/graphics/ASSETS_MANIFEST.json"
PUBSPEC = ROOT / "pubspec.yaml"
CREDITS = ROOT / "assets/graphics/CREDITS.md"
GRAPHICS = ROOT / "assets/graphics"

MARGIN = 64
BORDER = 8
BUDGET_WARN = 60 * 1024 * 1024
BUDGET_REJECT = 70 * 1024 * 1024
SVG_FORBIDDEN = ("<filter", "<animate", "<style", "<text", "<image", "<foreignobject", "<script", "@import")
NAME_RE = re.compile(r"^[a-z0-9]+(?:_[a-z0-9]+)*\.(png|webp|svg)$")


class Item:
    def __init__(self, src: Path, entry: dict | None):
        self.src = src
        self.entry = entry
        self.errors: list[str] = []
        self.warnings: list[str] = []
        self.image: Image.Image | None = None
        self.canvas_rect: list[int] | None = None
        self.out_size: tuple[int, int] | None = None
        self.gray = False

    @property
    def id(self) -> str:
        return self.entry["id"] if self.entry else self.src.stem

    @property
    def status(self) -> int:
        return 2 if self.errors else (1 if self.warnings else 0)


def load_inventory() -> dict[str, dict]:
    data = json.loads(INVENTORY.read_text(encoding="utf-8"))
    return {Path(a["file"]).stem: a for a in data["assets"] if "<" not in a["file"]}


def integration(entry: dict) -> str:
    return entry.get("format", {}).get("integration", "")


def embedded_in_app(entry: dict) -> bool:
    return not integration(entry).startswith("non embarqué")


def quality(entry: dict) -> int:
    m = re.search(r"q(\d+)", integration(entry))
    return int(m.group(1)) if m else 90


def reduce_to(entry: dict) -> tuple[int, int] | None:
    m = re.search(r"réduit (\d+)×(\d+)", integration(entry))
    return (int(m.group(1)), int(m.group(2))) if m else None


def is_cropped(entry: dict) -> bool:
    return "rogné" in integration(entry)


def slice_insets(entry: dict) -> list[int] | None:
    m = re.search(r"slice (\d+)/(\d+)/(\d+)/(\d+)", integration(entry))
    return [int(x) for x in m.groups()] if m else None


def wants_gray(entry: dict) -> bool:
    """Version neutre à teinter : crinières, queue, robe, corps de Luna.
    Teint et cheveux de Kenza ne sont pas personnalisables (décision du 17/12)."""
    i = entry["id"]
    if i.endswith(("_t1", "_t2")):
        return True
    note = entry.get("sharing_note") or ""
    if "teint" not in note:
        return False
    return not i.startswith("characters/kenza/") or "robe" in i or "manche" in i


def dhash(img: Image.Image) -> int:
    g = img.convert("L").resize((9, 8), Image.LANCZOS)
    px = list(g.get_flattened_data() if hasattr(g, "get_flattened_data") else g.getdata())
    bits = 0
    for r in range(8):
        for c in range(8):
            bits = (bits << 1) | (px[r * 9 + c] > px[r * 9 + c + 1])
    return bits


def looks_like_fake_checker(img: Image.Image) -> bool:
    """Damier gris clair peint (faux fond transparent) dans les coins."""
    rgb = img.convert("RGB")
    w, h = rgb.size
    for x0, y0 in ((0, 0), (w - 64, 0), (0, h - 64), (w - 64, h - 64)):
        patch = rgb.crop((x0, y0, x0 + 64, y0 + 64)).convert("L")
        vals = sorted(set(patch.get_flattened_data() if hasattr(patch, "get_flattened_data") else patch.getdata()))
        if len(vals) > 6:
            continue
        light = [v for v in vals if v >= 180]
        if len(light) >= 2 and max(light) - min(light) >= 8:
            # Alternance régulière : la ligne du haut change de valeur par blocs.
            row = [patch.getpixel((x, 4)) for x in range(64)]
            changes = sum(1 for a, b in zip(row, row[1:]) if abs(a - b) >= 8)
            if 2 <= changes <= 8:
                return True
    return False


def check_svg(item: Item) -> None:
    text = item.src.read_text(encoding="utf-8", errors="replace").lower()
    for tag in SVG_FORBIDDEN:
        if tag in text:
            item.errors.append(f"SVG : élément interdit {tag}")


def check_raster(item: Item) -> None:
    e = item.entry
    try:
        img = Image.open(item.src)
        img.load()
    except Exception as ex:  # noqa: BLE001
        item.errors.append(f"illisible : {ex}")
        return
    want = (e["size"]["w"], e["size"]["h"])
    if img.size != want:
        item.errors.append(f"dimensions {img.size[0]}×{img.size[1]}, attendu {want[0]}×{want[1]}")
        return
    if img.mode not in ("RGBA", "RGB", "LA", "L", "P"):
        img = img.convert("RGBA")
    if e.get("transparent"):
        if img.mode != "RGBA":
            img = img.convert("RGBA") if img.mode in ("LA", "P") else img
        if img.mode != "RGBA":
            item.errors.append("fond opaque : un fond transparent (canal alpha) est attendu")
            if looks_like_fake_checker(img):
                item.errors.append("damier peint détecté : ce n'est pas une vraie transparence")
            return
        a = img.getchannel("A")
        w, h = img.size
        border = [a.getpixel((x, y)) for x in range(0, w, 4) for y in list(range(BORDER)) + list(range(h - BORDER, h))]
        border += [a.getpixel((x, y)) for y in range(0, h, 4) for x in list(range(BORDER)) + list(range(w - BORDER, w))]
        clear = sum(1 for v in border if v == 0) / max(1, len(border))
        if clear < 0.98:
            item.errors.append(f"bordure transparente à {clear:.0%} seulement (98 % exigés)")
        hist = a.histogram()
        total = w * h
        if hist[255] + sum(hist[250:255]) == 0:
            item.errors.append("aucun pixel opaque : sujet absent ?")
        partial = sum(hist[1:250]) / total
        if partial > 0.30:
            item.errors.append(f"{partial:.0%} de pixels semi-transparents : fond incrusté ?")
        if looks_like_fake_checker(img):
            item.errors.append("damier peint détecté : ce n'est pas une vraie transparence")
        # Sujet à 250–254 ramené à 255 (plafond fréquent des PNG générés).
        a = a.point(lambda v: 255 if v >= 250 else v)
        img.putalpha(a)
        bbox = a.getbbox()
        if bbox:
            l, t, r, b = bbox
            if min(l, t, w - r, h - b) < MARGIN:
                item.warnings.append(f"marge {min(l, t, w - r, h - b)} px (64 px demandés) : rien de coupé ?")
            if is_cropped(e):
                pad = 2
                box = (max(0, l - pad), max(0, t - pad), min(w, r + pad), min(h, b + pad))
                item.canvas_rect = [box[0], box[1], box[2] - box[0], box[3] - box[1]]
                img = img.crop(box)
        item.gray = wants_gray(e)
    else:
        if img.mode in ("RGBA", "LA") and img.getchannel("A").getextrema()[0] < 255:
            item.warnings.append("transparence dans une image opaque : aplatie sur blanc")
            bg = Image.new("RGB", img.size, (255, 255, 255))
            bg.paste(img, mask=img.getchannel("A"))
            img = bg
        img = img.convert("RGB")
    target = reduce_to(e)
    if target and img.size != target:
        img = img.resize(target, Image.LANCZOS)
    item.image = img
    item.out_size = img.size


def webp_bytes(img: Image.Image, q: int) -> bytes:
    import io

    buf = io.BytesIO()
    img.save(buf, "WEBP", quality=q, method=6)
    return buf.getvalue()


def gray_version(img: Image.Image) -> Image.Image:
    """Niveaux de gris clairs, luminance conservée, alpha intact."""
    a = img.getchannel("A")
    g = ImageOps.grayscale(img.convert("RGB"))
    g = g.point(lambda v: int(96 + v * 159 / 255))
    out = Image.merge("RGBA", (g, g, g, a))
    return out


def contact_sheet(items: list[Item], dest: Path) -> None:
    ok = [i for i in items if i.image is not None]
    if not ok:
        return
    cell, label = 220, 28
    cols = 4
    rows = (len(ok) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * cell * 2, rows * (cell + label)), (250, 248, 252))
    d = ImageDraw.Draw(sheet)
    for n, it in enumerate(ok):
        x0 = (n % cols) * cell * 2
        y0 = (n // cols) * (cell + label)
        for k, bg in enumerate(((236, 236, 236), (40, 32, 56))):
            tile = Image.new("RGB", (cell, cell), bg)
            if k == 0:
                td = ImageDraw.Draw(tile)
                for yy in range(0, cell, 16):
                    for xx in range(0, cell, 16):
                        if (xx // 16 + yy // 16) % 2:
                            td.rectangle((xx, yy, xx + 15, yy + 15), fill=(214, 214, 214))
            th = it.image.copy()
            th.thumbnail((cell - 12, cell - 12))
            pos = ((cell - th.width) // 2, (cell - th.height) // 2)
            tile.paste(th, pos, th if th.mode == "RGBA" else None)
            sheet.paste(tile, (x0 + k * cell, y0))
        d.text((x0 + 4, y0 + cell + 6), it.id[-60:], fill=(60, 40, 80))
    sheet.save(dest)


def update_pubspec(dirs: set[str]) -> None:
    text = PUBSPEC.read_text(encoding="utf-8")
    begin = "    # graphics:begin"
    end = "    # graphics:end"
    if begin not in text or end not in text:
        raise SystemExit("pubspec.yaml : marqueurs graphics:begin / graphics:end introuvables")
    head, rest = text.split(begin, 1)
    first_line, rest = rest.split("\n", 1)
    _, tail = rest.split(end, 1)
    lines = "".join(f"    - {d}\n" for d in sorted(dirs))
    PUBSPEC.write_text(head + begin + first_line + "\n" + lines + end + tail, encoding="utf-8")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("lot", type=Path)
    ap.add_argument("--apply", action="store_true", help="intégrer dans assets/graphics/ si aucun rejet")
    args = ap.parse_args()

    lot_dir: Path = args.lot
    if not lot_dir.is_dir():
        print(f"Dossier introuvable : {lot_dir}")
        return 2
    m = re.match(r"(lot_\d+)", lot_dir.name)
    lot = m.group(1) if m else lot_dir.name
    inv = load_inventory()

    work = Path(tempfile.mkdtemp(prefix="lot_"))
    items: list[Item] = []
    for f in sorted(lot_dir.iterdir()):
        if not f.is_file() or f.name.startswith(".") or f.name in ("rapport.md", "planche_contact.png", "notes.txt"):
            continue
        local = work / f.name
        shutil.copy2(f, local)
        entry = inv.get(f.stem)
        it = Item(local, entry)
        items.append(it)
        ext = f.suffix.lower()
        if ext in (".jpg", ".jpeg", ".heic", ".heif"):
            it.errors.append("JPEG/HEIC refusés (photos : jamais dans le projet)")
            continue
        if not NAME_RE.match(f.name):
            it.errors.append("nom de fichier hors convention (minuscules, chiffres, _ ; .png/.webp/.svg)")
        if entry is None:
            it.errors.append("identifiant absent de l'inventaire (docs/graphics/ASSETS_INVENTORY.csv)")
            continue
        if ext == ".svg":
            check_svg(it)
        else:
            check_raster(it)
        if it.image is not None and embedded_in_app(entry):
            size = len(webp_bytes(it.image, quality(entry)))
            cap = entry.get("max_kb")
            if cap and size > cap * 1024:
                it.warnings.append(f"{size // 1024} Ko après WebP (plafond {cap} Ko)")

    # Doublons visuels dans le lot.
    hashes: dict[int, str] = {}
    for it in items:
        if it.image is None:
            continue
        h = dhash(it.image)
        for other_h, other in hashes.items():
            if bin(h ^ other_h).count("1") <= 4:
                it.warnings.append(f"très proche de {other}")
        hashes[h] = it.id

    status = max((i.status for i in items), default=0)
    lines = [f"# Contrôle du {lot} — {dt.datetime.now():%d/%m/%Y %H:%M}", ""]
    lines.append(f"{len(items)} fichiers : {sum(i.status == 0 for i in items)} conformes, "
                 f"{sum(i.status == 1 for i in items)} avec avertissements, {sum(i.status == 2 for i in items)} rejetés.")
    expected = [a for a in inv.values() if a.get("lot") == lot]
    got = {i.id for i in items}
    missing = [a["id"] for a in expected if a["id"] not in got]
    if missing:
        lines.append(f"\nManquants par rapport à l'inventaire du {lot} ({len(missing)}) :")
        lines += [f"- {x}" for x in missing]
    lines.append("")
    for it in items:
        mark = ("OK", "AVERTISSEMENT", "REJET")[it.status]
        lines.append(f"## {it.src.name} — {mark}")
        lines += [f"- ✗ {e}" for e in it.errors] + [f"- ! {w}" for w in it.warnings]
        if it.canvas_rect:
            lines.append(f"- rogné, position dans la toile : {it.canvas_rect}")
        lines.append("")
    (lot_dir / "rapport.md").write_text("\n".join(lines), encoding="utf-8")
    contact_sheet(items, lot_dir / "planche_contact.png")
    print("\n".join(lines))

    if not args.apply:
        return status
    if status == 2:
        print("Rejets présents : rien n'est intégré.")
        return 2

    manifest = json.loads(EMBEDDED.read_text(encoding="utf-8"))
    images = manifest.setdefault("images", {})
    for it in items:
        e = it.entry
        if e is None or not embedded_in_app(e):
            continue
        rel = Path(e["path"])
        dest = ROOT / rel
        dest.parent.mkdir(parents=True, exist_ok=True)
        if it.src.suffix.lower() == ".svg":
            shutil.copy2(it.src, dest.with_suffix(".svg"))
            rel = rel.with_suffix(".svg")
            data = dest.with_suffix(".svg").read_bytes()
        else:
            data = webp_bytes(it.image, quality(e))
            dest.write_bytes(data)
        rec = {
            "path": rel.as_posix(),
            "size": list(it.out_size or (e["size"]["w"], e["size"]["h"])),
            "alpha": bool(e.get("transparent")),
            "bytes": len(data),
            "anchor": [e["anchor"]["x"], e["anchor"]["y"]],
            "lot": lot,
            "sha1": hashlib.sha1(data).hexdigest(),
        }
        if it.canvas_rect:
            rec["canvasRect"] = it.canvas_rect
        sl = slice_insets(e)
        if sl:
            rec["slice"] = sl
        images[e["id"]] = rec
        if it.gray and it.image is not None and it.image.mode == "RGBA":
            gdata = webp_bytes(gray_version(it.image), quality(e))
            gpath = dest.with_name(dest.stem + "_gris.webp")
            gpath.write_bytes(gdata)
            images[e["id"] + "_gris"] = {**rec, "path": gpath.relative_to(ROOT).as_posix(), "bytes": len(gdata),
                                          "sha1": hashlib.sha1(gdata).hexdigest()}
    total = sum(v.get("bytes", 0) for v in images.values())
    if total > BUDGET_REJECT:
        print(f"Budget dépassé : {total / 1e6:.1f} Mo > 70 Mo. Intégration annulée (fichiers écrits à retirer).")
        return 2
    if total > BUDGET_WARN:
        print(f"Attention : {total / 1e6:.1f} Mo d'illustrations (budget 60 Mo).")
        status = max(status, 1)
    # Scènes et rigs : fichiers JSON écrits par Claude, listés s'ils existent.
    manifest["scenes"] = sorted(p.parent.relative_to(GRAPHICS).as_posix() for p in GRAPHICS.glob("worlds/*/scene.json"))
    manifest["rigs"] = sorted(p.relative_to(GRAPHICS).as_posix()[: -len(".rig.json")] for p in GRAPHICS.glob("characters/*/*.rig.json"))
    manifest["generated"] = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    manifest["attendues"] = sum(1 for a in inv.values() if embedded_in_app(a))
    manifest["images"] = dict(sorted(images.items()))
    EMBEDDED.write_text(json.dumps(manifest, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")

    dirs = {"assets/graphics/"} | {p.parent.relative_to(ROOT).as_posix() + "/" for p in GRAPHICS.rglob("*") if p.is_file()}
    update_pubspec(dirs)
    with CREDITS.open("a", encoding="utf-8") as fh:
        if CREDITS.stat().st_size == 0:
            fh.write("# Illustrations\n\nIllustrations originales générées avec ChatGPT (OpenAI) d'après les fiches de\n"
                     "docs/graphics/, validées par le parent, intégrées par tools/graphics/check_assets.py.\n\n")
        fh.write(f"- {lot} : {sum(1 for i in items if i.status < 2)} fichiers, intégré le {dt.date.today():%d/%m/%Y}.\n")
    print(f"Intégré : {len(images)} images au total, {total / 1e6:.1f} Mo.")
    return status


if __name__ == "__main__":
    sys.exit(main())
