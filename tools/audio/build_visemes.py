#!/usr/bin/env python3
"""Séquences de visèmes horodatées des voix enregistrées (synchronisation labiale).

Pour chaque voix de assets/audio/tts/<voix>/, écrit visemes.json :
  {"version": 1, "codes": "XMFAEIOUCS", "v": {"<clé>": "X0 S85 E140 …"}}
chaque élément = code de forme de bouche + instant de début en ms dans le
fichier MP3 livré.

Méthode (aucune reconnaissance vocale : on connaît le texte et la voix) :
1. Les modèles Piper sont copiés dans un cache avec une sortie de plus : le
   nœud /Ceil, c'est-à-dire la durée de chaque phonème décidée par le modèle.
2. La réplique est resynthétisée avec ces durées : on sait exactement quand
   chaque phonème commence dans CETTE resynthèse.
3. Un alignement temporel dynamique (DTW sur MFCC) entre la resynthèse et le
   fichier livré transporte ces instants sur le fichier livré (dont la durée
   diffère un peu : bruit de durée de VITS, sons étirés, rognage).
   Mesuré : erreur médiane 6 ms (même voix), 15 ms (voix croisée : css10,
   aligné sur la voix de Pierre faute de durées internes).
4. Phonèmes -> 10 visèmes, silences détectés sur le signal, fusion des
   segments trop courts (sauf les fermetures M/B/P).

Codes : X repos (bouche fermée), M (m b p), F (f v), A (a, an/en), E (é è,
in), I (i, y consonne), O (o, eu, e muet, on), U (ou, u, w), C (ch, j),
S (autres consonnes : t d n l s z r k g…).

Usage : ~/pvenv/bin/python tools/audio/build_visemes.py [--voices siwis,…] [--jobs 4] [--keys k1,k2]
Dépendances (outillage seulement, rien dans l'app) : piper-tts, onnx, librosa.
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
import unicodedata
import warnings
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

warnings.filterwarnings("ignore")
HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import render_tts as RT  # noqa: E402  (clés, IPA, réglages des voix)

ROOT = HERE.parents[1]
TTS = ROOT / "assets" / "audio" / "tts"
PIPER_DIR = Path(os.environ.get("PIPER_DIR", "/root/piper"))
CACHE = Path(os.environ.get("PIPER_ALIGN_CACHE", "/root/piper_al"))
SR = 22050
HOP = 128

# Voix -> (modèle d'alignement, locuteur). css10 (Coqui, sans durées
# exploitables) est aligné sur la voix masculine de Pierre.
ALIGNER = {
    "siwis": ("vits-piper-fr_FR-siwis-medium/fr_FR-siwis-medium.onnx", None),
    "jessica": ("vits-piper-fr_FR-upmc-medium/fr_FR-upmc-medium.onnx", 0),
    "pierre": ("vits-piper-fr_FR-upmc-medium/fr_FR-upmc-medium.onnx", 1),
    "gilles": ("vits-piper-fr_FR-gilles-low/fr_FR-gilles-low.onnx", None),
    "tom": ("vits-piper-fr_FR-tom-medium/fr_FR-tom-medium.onnx", None),
    "css10": ("vits-piper-fr_FR-upmc-medium/fr_FR-upmc-medium.onnx", 1),
    # Luna (Supertonic, sans durées internes) : alignée sur Siwis, voix féminine proche.
    "luna": ("vits-piper-fr_FR-siwis-medium/fr_FR-siwis-medium.onnx", None),
}

VIS = {}
for chars, code in [("aɑ", "A"), ("eɛ", "E"), ("ij", "I"), ("oɔøœə", "O"), ("uyɥw", "U"),
                    ("mbp", "M"), ("fv", "F"), ("ʃʒ", "C")]:
    for c in chars:
        VIS[c] = code
NASAL = {"A": "A", "E": "E", "O": "O"}  # ɑ̃ an, ɛ̃ in, ɔ̃ on, œ̃ un
PAUSE = set(",.;:!?…—")
# Espaces et traits d'union entre les mots portent encore du son (liaison,
# coarticulation) : ils prolongent le phonème précédent.
SKIP = {"ˈ", "ˌ", "_", " ", "-"}


def patched_model(rel: str) -> Path:
    """Copie du modèle avec la sortie des durées (/Ceil) en plus."""
    src = PIPER_DIR / rel
    dst = CACHE / src.name
    if dst.exists():
        return dst
    import onnx
    CACHE.mkdir(parents=True, exist_ok=True)
    m = onnx.load(str(src))
    ceil = [n for n in m.graph.node if n.op_type == "Ceil"]
    if len(m.graph.output) == 1 and ceil:
        m.graph.output.append(onnx.helper.make_tensor_value_info(ceil[0].output[0], onnx.TensorProto.FLOAT, None))
    onnx.save(m, str(dst))
    shutil.copy(str(src) + ".json", str(dst) + ".json")
    return dst


_V = None
_SPK = None
_INV = None


def _init(model: str, spk):
    global _V, _SPK, _INV
    from piper import PiperVoice
    _V = PiperVoice.load(str(model))
    _SPK = spk
    _INV = {i: k for k, lst in _V.config.phoneme_id_map.items() for i in lst}


def _synth_ids(ph: list[str], ls: float):
    from piper_tts import SynthesisConfig
    ph = [p for p in ph if p in _V.config.phoneme_id_map]
    ids = _V.phonemes_to_ids(ph)
    audio, al = _V.phoneme_ids_to_audio(
        ids, SynthesisConfig(speaker_id=_SPK, length_scale=ls, normalize_audio=False), include_alignments=True)
    audio = np.asarray(audio, dtype=np.float64)
    sr = _V.config.sample_rate
    if al is None:
        raise RuntimeError("modèle sans sortie de durées")
    edges = np.concatenate([[0], np.cumsum(al)]) / sr
    segs = [(_INV.get(i, "_"), edges[n], edges[n + 1]) for n, i in enumerate(ids)]
    if sr != SR:
        import librosa
        audio = librosa.resample(audio, orig_sr=sr, target_sr=SR)
    return audio, segs


def reference(entry: dict, ls: float):
    """Resynthèse + segments (phonème, début, fin) en secondes."""
    kind = entry["kind"]
    parts = []  # (audio, segs)
    if kind in ("syllable", "pseudo"):
        parts.append(_synth_ids(RT.ipa_to_phonemes(entry["ipa"]), ls))
    elif kind == "phoneme":
        ph = RT.ipa_to_phonemes(entry["ipa"], stress=False)
        vowel = any(p in RT.VOWELS for p in ph)
        parts.append(_synth_ids(ph + ["ː", "ː"] if vowel else ph * 4, ls))
        if entry.get("example"):
            parts.append(_synth_ids([p for s in _V.phonemize("comme dans " + entry["example"]) for p in s], ls))
    else:
        # Texte tel que la voix l'a lu (Supertonic : nombres et symboles en lettres).
        text = RT.supertonic_text(entry["text"]) if _SUPERTONIC else entry["text"]
        for sent in _V.phonemize(text):
            parts.append(_synth_ids(sent, ls))
    audio, segs, t = [], [], 0.0
    gap = np.zeros(int(0.25 * SR))
    for n, (a, s) in enumerate(parts):
        if n:
            audio.append(gap)
            segs.append((" ", t, t + 0.25))
            t += 0.25
        audio.append(a)
        segs += [(p, t + b, t + e) for p, b, e in s]
        t += len(a) / SR
    return np.concatenate(audio), segs


def mfcc(y):
    import librosa
    m = librosa.feature.mfcc(y=y, sr=SR, n_mfcc=20, hop_length=HOP, n_fft=1024)
    f = np.vstack([m[1:], librosa.feature.delta(m)])
    return (f - f.mean(1, keepdims=True)) / (f.std(1, keepdims=True) + 1e-6)


def trim(y, top_db=40):
    import librosa
    _, (a, b) = librosa.effects.trim(y, top_db=top_db)
    return y[a:b], a / SR


def dtw_map(ref, tgt):
    import librosa
    A, B = mfcc(ref), mfcc(tgt)
    _, wp = librosa.sequence.dtw(X=A, Y=B, metric="cosine")
    wp = wp[::-1]
    tr = np.zeros(A.shape[1])
    cnt = np.zeros(A.shape[1])
    for i, j in wp:
        tr[i] += j
        cnt[i] += 1
    tr = np.maximum.accumulate(tr / np.maximum(cnt, 1))
    return lambda t: float(np.interp(t * SR / HOP, np.arange(len(tr)), tr)) * HOP / SR


def load_mp3(path: Path):
    pcm = subprocess.run(["ffmpeg", "-v", "error", "-i", str(path), "-ac", "1", "-ar", str(SR), "-f", "s16le", "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(pcm, dtype=np.int16).astype(np.float64) / 32768.0


def phones(segs):
    """Segments de Piper -> (code visème, début, fin). Les silences de
    remplissage (_) et l'accent prolongent le phonème précédent ; la nasale
    et « ː » le modifient ; espaces et ponctuation deviennent des pauses."""
    out = []
    for p, b, e in segs:
        if p in ("^", "$"):
            out.append(["X", b, e])
        elif p in SKIP or p in ("ː", "\u0303"):
            if out:
                out[-1][2] = e
        elif p in PAUSE:
            out.append(["X" if e - b > 0.08 else (out[-1][0] if out else "X"), b, e])
        else:
            out.append([VIS.get(p, "S"), b, e])
    return out


def build(entry: dict, mp3: Path, ls: float) -> str:
    ref, segs = reference(entry, ls)
    ref_t, ref_off = trim(ref)
    tgt = load_mp3(mp3)
    tgt_t, tgt_off = trim(tgt)
    f = dtw_map(np.concatenate([np.zeros(int(0.05 * SR)), ref_t]), np.concatenate([np.zeros(int(0.05 * SR)), tgt_t]))

    def mapt(t):
        return max(0.0, f(t - ref_off + 0.05) - 0.05 + tgt_off)

    ph = [[c, mapt(b), mapt(e)] for c, b, e in phones(segs)]
    end = len(tgt) / SR
    # Silence mesuré dans le fichier livré : bouche fermée.
    rms = np.sqrt(np.convolve(tgt ** 2, np.ones(441) / 441, mode="same"))[::220]
    quiet = rms < max(0.008, 0.035 * rms.max())
    tl = []  # (code, début)
    for c, b, e in ph:
        if e - b <= 0.001:
            continue
        i0, i1 = int(b * 100), int(e * 100)
        if c != "X" and i1 > i0 and quiet[i0:i1].mean() > 0.9 and c not in ("M",):
            c = "X"
        tl.append([c, b])
    tl.insert(0, ["X", 0.0])
    tl.append(["X", min(end, max(tl[-1][1] + 0.05, ph[-1][2] if ph else end))])
    # Fusion : codes identiques consécutifs ; segments < 45 ms absorbés par le
    # voisin, sauf les fermetures M (≥ 50 ms, indispensables pour m, p, b).
    tl.sort(key=lambda x: x[1])
    merged = []
    for c, t in tl:
        if merged and merged[-1][0] == c:
            continue
        merged.append([c, t])
    # Segments trop courts pour être vus : d'abord les consonnes S (< 45 ms),
    # puis les autres (< 30 ms). Les fermetures M durent au moins 50 ms.
    def dur(i):
        return (merged[i + 1][1] if i + 1 < len(merged) else end) - merged[i][1]

    def dedupe(lst):
        out = []
        for c, t in lst:
            if not (out and out[-1][0] == c):
                out.append([c, t])
        return out

    for _ in range(200):
        cand = [(dur(i), i) for i in range(1, len(merged) - 1)
                if (merged[i][0] == "S" and dur(i) < 0.045) or (merged[i][0] not in "SMX" and dur(i) < 0.03)]
        if not cand:
            break
        del merged[min(cand)[1]]
        merged = dedupe(merged)
    for i in range(1, len(merged) - 1):
        if merged[i][0] == "M" and dur(i) < 0.05:
            nxt = merged[i + 2][1] if i + 2 < len(merged) else end
            merged[i + 1][1] = min(merged[i][1] + 0.05, max(merged[i + 1][1], nxt - 0.03))
    return " ".join(f"{c}{int(round(t * 1000))}" for c, t in merged)


def _job(args):
    key, entry, path, ls = args
    try:
        return key, build(entry, Path(path), ls)
    except Exception as e:  # une réplique en échec garde le repli par le volume
        return key, None if os.environ.get("QUIET") else f"!{type(e).__name__}: {e}"


_SUPERTONIC = False


def _init_voice(model, spk, supertonic):
    global _SUPERTONIC
    _SUPERTONIC = supertonic
    _init(model, spk)


def run_voice(voice: str, jobs: int, only: set[str] | None, missing: bool = False):
    d = TTS / voice
    man = json.loads((d / "manifest.json").read_text())["entries"]
    vcfg = RT.VOICES[voice]
    rel, spk = ALIGNER[voice]
    model = patched_model(rel)
    work = []
    for k, e in man.items():
        if only and k not in only:
            continue
        ls = (1.1 if e["kind"] in RT.SLOW_KINDS else 1.0) * vcfg["rate"] * (vcfg.get("word_rate", 1.0) if e["kind"] == "word" else 1.0)
        if voice == "css10":
            ls = 1.1 if e["kind"] in RT.SLOW_KINDS else 1.0
        work.append((k, e, str(d / e["file"]), ls))
    out_path = d / "visemes.json"
    old = json.loads(out_path.read_text())["v"] if out_path.exists() and (only or missing) else {}
    if missing:  # reprise : seulement les répliques sans piste (Luna : ~13 000 clips)
        work = [w for w in work if w[0] not in old]
    res, fails = dict(old), []

    def save():
        res2 = {k: v for k, v in res.items() if k in man}
        out_path.write_text(json.dumps({"version": 1, "codes": "XMFAEIOUCS", "v": dict(sorted(res2.items()))},
                                       ensure_ascii=False, separators=(",", ":")))

    supertonic = vcfg.get("engine") == "supertonic"
    with ProcessPoolExecutor(jobs, initializer=_init_voice, initargs=(model, spk, supertonic)) as ex:
        for n, (k, s) in enumerate(ex.map(_job, work, chunksize=8)):
            if s is None or s.startswith("!"):
                fails.append((k, s))
            else:
                res[k] = s
            if n % 500 == 0:
                print(f"  {voice} {n}/{len(work)}", flush=True)
                if missing and n:
                    save()
    save()
    print(f"{voice} : {len(res)} répliques, {len(fails)} échecs, {out_path.stat().st_size // 1024} Ko", flush=True)
    for k, s in fails[:5]:
        print("   échec", k, s)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--voices", default="")
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--keys", default="")
    ap.add_argument("--missing", action="store_true", help="seulement les clips sans piste (reprise)")
    a = ap.parse_args()
    voices = a.voices.split(",") if a.voices else list(ALIGNER)
    only = set(a.keys.split(",")) if a.keys else None
    for v in voices:
        run_voice(v, a.jobs, only, a.missing)


if __name__ == "__main__":
    main()
