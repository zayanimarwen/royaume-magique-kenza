#!/usr/bin/env python3
"""Voix propres des personnages des scènes (assets/audio/cast/).

Prend des enregistrements WAV nommés <textKey>.wav (une réplique par fichier,
clé = render_tts.text_key de la réplique prononcée, « Kénza » compris) et :
1. les normalise comme les autres voix (silences rognés, crête -3 dB) et les
   encode en MP3 22,05 kHz dans assets/audio/cast/<personnage>/ ;
2. calcule leur piste de visèmes (build_visemes : resynthèse Piper + DTW) dans
   assets/audio/cast/<personnage>/visemes.json ;
3. met à jour la liste « fichiers » de assets/audio/cast/cast.json.

Les WAV sources (et le choix des voix) restent hors du dépôt : voir
docs/audio/VOIX_PERSONNAGES.md.

Usage : ~/pvenv/bin/python tools/audio/build_cast.py <personnage> <dossier_wav> [--aligner siwis|pierre]
"""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
from pathlib import Path

import numpy as np

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import build_visemes as BV  # noqa: E402
import render_tts as RT  # noqa: E402

ROOT = HERE.parents[1]
CAST = ROOT / "assets" / "audio" / "cast"
SCENE_LINES = ROOT / "assets" / "content" / "scene_lines.json"


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("who")
    ap.add_argument("src", type=Path)
    ap.add_argument("--aligner", default="siwis", choices=sorted(BV.ALIGNER))
    a = ap.parse_args()

    import soundfile as sf
    import librosa

    lines = json.loads(SCENE_LINES.read_text(encoding="utf-8"))["repliques"].get(a.who) or []
    texts = {}
    for t in lines:
        s = RT.normalize(RT.speak_form(t))
        texts[RT.text_key(s)] = s
    out = CAST / a.who
    out.mkdir(parents=True, exist_ok=True)
    rel, spk = BV.ALIGNER[a.aligner]
    BV._init_voice(BV.patched_model(rel), spk, False)
    vis, done = {}, []
    for wav in sorted(a.src.glob("*.wav")):
        key = wav.stem
        if key not in texts:
            print(f"ignoré (pas une réplique de {a.who}) : {wav.name}")
            continue
        x, sr = sf.read(str(wav), dtype="float64")
        if x.ndim > 1:
            x = x.mean(axis=1)
        x = RT._postprocess(x, sr)
        pcm = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
        mp3 = out / f"{key}.mp3"
        subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-f", "s16le", "-ar", str(sr),
                        "-ac", "1", "-i", "-", "-c:a", "libmp3lame", "-b:a", RT.BITRATE, "-ar", str(RT.OUT_SR),
                        "-ac", "1", str(mp3)], input=pcm, check=True)
        try:
            vis[key] = BV.build({"text": texts[key], "kind": "scene"}, mp3, 1.0)
        except Exception as e:  # noqa: BLE001  (bouche au volume en repli)
            print(f"  visèmes en échec pour {key} : {e}")
        done.append(key)
        print(f"{a.who} {key} {len(x) / sr:.2f}s  {texts[key]}")
    missing = [t for k, t in texts.items() if k not in done and not (out / f"{k}.mp3").exists()]
    (out / "visemes.json").write_text(
        json.dumps({"version": 1, "codes": "XMFAEIOUCS", "v": dict(sorted(vis.items()))},
                   ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    cast = json.loads((CAST / "cast.json").read_text(encoding="utf-8"))
    files = sorted(p.stem for p in out.glob("*.mp3") if p.stem in texts)
    cast.setdefault("fichiers", {})[a.who] = files
    (CAST / "cast.json").write_text(json.dumps(cast, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(f"{a.who} : {len(files)}/{len(texts)} répliques" + (f", sans fichier : {missing}" if missing else ""))


if __name__ == "__main__":
    main()
