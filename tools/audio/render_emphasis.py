#!/usr/bin/env python3
"""Sons étirés — "emphasized sound" clips for sound-discrimination exercises.

For every word of words.json / words_sentences.json and every sound skill (gpc / rule
with an `ipa`) of its `gpcs` decomposition, renders ONE clip with the reference voice
siwis in which that sound is stretched, the classroom "étirement" technique:
"pouuuule" (gpc.ou), "chhhhat" (gpc.ch), "lunnne" (gpc.n)...

Run with the Piper venv (needs onnx, like render_tts.py):
    /root/pvenv/bin/python tools/audio/render_emphasis.py [--jobs 4] [--force]
        [--dry-run] [--only chat,poule] [--verify 30] [--examples DIR]

HOW (piper-tts 1.9, fr_FR-siwis-medium):
  * phonemes = PiperVoice.phonemize(speak_form(word)) (espeak-ng 'fr', NFD code points,
    e.g. "maman" -> m a m ˈ ɑ ̃). They are grouped into units (base + combining marks,
    stress marks ignored) and the skill's sound is searched with an equivalence table
    (EQUIV: o = o|ɔ, eu = ø|œ, è = ɛ|e, in = ɛ̃|œ̃ ...). ALL occurrences are stretched.
  * Per-phoneme duration control: the VITS graph is patched in memory. Its duration
    predictor output w (frames per phoneme id, after length_scale; the tensor that feeds
    /Ceil) is replaced by  w * dur_scale + dur_add  (two new graph inputs) and w itself is
    exposed as an extra output, as well as the Ceil alignment (piper's alignment patch).
    Pass 1 = natural (scale 1, add 0) -> the frame count of every phoneme id. Pass 2 =
    scale 0, add = pass-1 frames (so the rest of the word keeps exactly its pass-1 timing)
    with the base phoneme id of each target unit set to the target length. Only that id
    is lengthened: its "_" pad and the nasal mark keep their length (a stretched pad
    becomes a closure silence before a stop, or a vowel after v/z). The decoder then
    produces the sustained sound itself (the prior is repeated over more frames, like a
    long vowel in the training data): no signal-domain time stretching.
    Targets (x STRENGTH, default 0.6): vowels 0.50 s, nasal vowels 0.55 s, consonants 0.45 s; "wa" / "wɛ̃" / "jɛ̃":
    the glide x1.6, the vowel the rest of 0.60 s. Stretched segments quieter than 45 %
    (consonant) / 70 % (vowel) of the rest of the word are raised (max +12 dB): f, final ʁ.
  * Stops (p b t d k g) and x (/ks/) are NOT stretched (a held stop is silence or a
    "peu"): the clip is "<written syllable>… <word>", e.g. "pa… papa": the written
    syllable (gpcs "/" split) containing the first unit of the skill, read from the IPA
    of its units (silent units dropped, "ə" appended if it has no vowel), 0.35 s pause,
    then the word (text input).
  * Epenthetic-vowel check on every stretched consonant (analysis of its last third:
    f s ʃ -> < 600 Hz energy share <= 0.2 and > 2.5 kHz share >= 0.3; z ʒ -> low share
    <= 0.5 and high share >= 0.3; every consonant -> log-spectrum drift last third vs
    first third <= 2.5) and an energy-dropout check (no frame < -20 dB of the median). A flagged
    clip is re-rendered up to 3 times (with a final "." phoneme: sentence-final context
    fixes a vowel-like final z, then a new noise draw), best score kept.

KEY / MANIFEST (assets/audio/tts/siwis/):
  key = "em_" + sha1(utf8("emph:" + skill_id + ":" + normalize(speak_form(word))))[:16]
  entry {"file","text": word,"kind":"emphasis","skill","dur","src","mode","stretch"}
  Merged into siwis/manifest.json (other entries untouched); stale emphasis entries and
  their files are removed. render_tts.py keeps kind "emphasis" entries (and their files)
  of the old manifest when it rewrites it (PRESERVED_KINDS), so its pruner never deletes them.
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import subprocess
import sys
import time
import unicodedata
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from render_tts import (OUT_SR, PEAK_DB, PIPER_DIR, REFERENCE_VOICE, ROOT, VOICES,  # noqa: E402
                        load, normalize, speak_form)

RENDER_VERSION = 1
KIND = "emphasis"
LS = 1.1                      # length_scale of isolated words in render_tts.py
STOPS = {"p", "b", "t", "d", "k", "ɡ", "g", "ks"}
NFD = lambda s: unicodedata.normalize("NFD", s)  # noqa: E731

# skill ipa -> (primary sequences, fallback sequences); a sequence = list of units
# (a unit = base phoneme + combining marks, NFD). Fallbacks are used only when the
# primary set matches nothing in the espeak phonemes of the word.
def _seq(*xs):
    out = []
    for x in xs:
        units, cur = [], ""
        for ch in NFD(x):
            if unicodedata.combining(ch) and cur:
                cur += ch
            else:
                if cur:
                    units.append(cur)
                cur = ch
        if cur:
            units.append(cur)
        out.append(units)
    return out


EQUIV: dict[str, tuple[list, list]] = {
    "a": (_seq("a", "ɑ"), []),
    "i": (_seq("i"), _seq("j")),
    "o": (_seq("o", "ɔ"), []),
    "y": (_seq("y"), _seq("ɥ")),
    "e": (_seq("e"), _seq("ɛ")),
    "ɛ": (_seq("ɛ", "e"), []),
    "ə": (_seq("ə"), _seq("ø", "œ")),
    "ø": (_seq("ø", "œ"), _seq("ə")),
    "u": (_seq("u"), _seq("w")),
    "ɔ̃": (_seq("ɔ̃"), []),
    "ɑ̃": (_seq("ɑ̃"), []),
    "ɛ̃": (_seq("ɛ̃", "œ̃"), []),
    "œ̃": (_seq("œ̃", "ɛ̃"), []),
    "wa": (_seq("wa", "wɑ"), []),
    "wɛ̃": (_seq("wɛ̃"), _seq("ɛ̃")),
    "jɛ̃": (_seq("jɛ̃"), _seq("ɛ̃")),
    "ʁ": (_seq("ʁ", "r"), []),
    "ɲ": (_seq("ɲ"), _seq("nj")),
    "j": (_seq("j"), _seq("i")),
    "w": (_seq("w"), _seq("u")),
}
VOWEL_BASES = set("aɑeɛiɔoœøuyə")
UNVOICED_FRIC = {"f", "s", "ʃ"}
VOICED_FRIC = {"z", "ʒ"}  # siwis' v is nearly frictionless: drift check only


def equiv(ipa: str):
    ipa = NFD(ipa)
    if ipa in EQUIV:
        return EQUIV[ipa]
    return _seq(ipa), []


def em_key(skill_id: str, word: str) -> str:
    raw = "emph:" + skill_id + ":" + normalize(speak_form(word))
    return "em_" + hashlib.sha1(raw.encode("utf-8")).hexdigest()[:16]


# ---------------------------------------------------------------------------
# collection
# ---------------------------------------------------------------------------

def collect(content: Path, only: set[str] | None = None) -> dict[str, dict]:
    cur = load(content / "curriculum.json")
    units = {u["token"]: u for u in cur["units"]}
    skills = {s["id"]: s for s in cur["skills"]}
    items: dict[str, dict] = {}
    for fname in ("words.json", "words_sentences.json"):
        for rec in load(content / fname) or []:
            word = normalize(speak_form(rec["text"]))
            if only and word not in only:
                continue
            syls = [[t for t in s.split(".") if t] for s in rec["gpcs"].split("/")]
            seen = []
            for si, syl in enumerate(syls):
                for tok in syl:
                    u = units.get(tok)
                    if u is None or u["type"] == "silent":
                        continue
                    sk = skills.get(u["skill"])
                    if not sk or not (sk.get("ipa") or "").strip() or sk["kind"] not in ("gpc", "rule"):
                        continue
                    if sk["id"] in seen:
                        continue
                    seen.append(sk["id"])
                    ipa = NFD(normalize(sk["ipa"]))
                    it = {"text": word, "skill": sk["id"], "ipa": ipa}
                    if ipa in STOPS:
                        it["mode"] = "syllable"
                        it["syl_ph"] = syllable_phonemes(syl, units, skills)
                        it["syl_text"] = "".join(units[t]["letters"] for t in syl
                                                 if t in units and units[t]["type"] != "silent")
                    else:
                        it["mode"] = "stretch"
                    items.setdefault(em_key(sk["id"], word), it)
    for k, it in items.items():
        src = f"{it['mode']}|{it['text']}|{it['ipa']}|{' '.join(it.get('syl_ph', []))}|{RENDER_VERSION}"
        it["src"] = hashlib.sha1(src.encode()).hexdigest()[:12]
    return items


# unit tokens whose skill ipa is not what they sound like inside a word
UNIT_IPA = {"en=in": "ɛ̃", "y=j": "j", "e": "ə", "ge=j": "ʒ", "il": "j", "ill": "j"}


def syllable_phonemes(syl: list[str], units: dict, skills: dict) -> list[str]:
    """Phonemes of a written syllable from the ipa of its (non silent) units."""
    ipa = ""
    for t in syl:
        u = units.get(t)
        if u is None or u["type"] == "silent":
            continue
        ipa += UNIT_IPA.get(t, skills[u["skill"]].get("ipa") or "")
    ph = [c for c in NFD(ipa).replace("g", "ɡ").replace("r", "ʁ") if not c.isspace()]
    if not any(c in VOWEL_BASES for c in ph):
        ph.append("ə")
    for i in range(len(ph) - 1, -1, -1):  # stress before the last vowel, like espeak
        if ph[i] in VOWEL_BASES:
            ph.insert(i, "ˈ")
            break
    return ph


# ---------------------------------------------------------------------------
# worker: patched VITS with per-phoneme duration control
# ---------------------------------------------------------------------------

_V = None
_SESS = None
_CFG = None
_INV: dict[int, str] = {}


def _patched_model(path: str) -> bytes:
    import onnx
    from onnx import TensorProto, helper
    from piper_tts.patch_voice_with_alignment import add_alignment_output
    m = onnx.load(path)
    g = m.graph
    ceil = next(n for n in g.node if n.op_type == "Ceil")
    w = ceil.input[0]                                   # exp(logw) * mask * length_scale
    g.input.append(helper.make_tensor_value_info("dur_scale", TensorProto.FLOAT, [1, 1, "phonemes"]))
    g.input.append(helper.make_tensor_value_info("dur_add", TensorProto.FLOAT, [1, 1, "phonemes"]))
    mul = helper.make_node("Mul", [w, "dur_scale"], ["dur_w_scaled"], name="DurScaleMul")
    add = helper.make_node("Add", ["dur_w_scaled", "dur_add"], ["dur_w_final"], name="DurAdd")
    ceil.input[0] = "dur_w_final"
    i = list(g.node).index(ceil)
    g.node.insert(i, add)
    g.node.insert(i, mul)
    add_alignment_output(m)                             # output[1] = ceil(w) per phoneme id
    g.output.append(onnx.helper.ValueInfoProto(name=w))  # output[2] = raw w
    return m.SerializeToString()


def _init_worker():
    global _V, _SESS, _CFG, _INV
    import warnings
    warnings.filterwarnings("ignore")
    import onnxruntime
    from piper_tts import PiperVoice
    from piper_tts.config import PiperConfig
    model = str(PIPER_DIR / VOICES[REFERENCE_VOICE]["model"])
    with open(model + ".json", encoding="utf-8") as f:
        _CFG = PiperConfig.from_dict(json.load(f))
    so = onnxruntime.SessionOptions()
    so.intra_op_num_threads = 1
    so.inter_op_num_threads = 1
    _SESS = onnxruntime.InferenceSession(_patched_model(model), sess_options=so,
                                         providers=["CPUExecutionProvider"])
    _V = PiperVoice(config=_CFG, session=_SESS)
    _INV = {i: k for k, lst in _CFG.phoneme_id_map.items() for i in lst}


def _run(ids, scale=None, add=None, ls=LS):
    n = len(ids)
    scale = np.ones(n, np.float32) if scale is None else np.asarray(scale, np.float32)
    add = np.zeros(n, np.float32) if add is None else np.asarray(add, np.float32)
    out = _SESS.run(None, {
        "input": np.array([ids], np.int64), "input_lengths": np.array([n], np.int64),
        "scales": np.array([_CFG.noise_scale, ls, _CFG.noise_w_scale], np.float32),
        "dur_scale": scale.reshape(1, 1, n), "dur_add": add.reshape(1, 1, n)})
    audio = np.asarray(out[0].squeeze(), np.float64)
    frames = out[1].squeeze().astype(np.int64)
    w = out[2].squeeze().astype(np.float64)
    return audio, frames, w


def _word_phonemes(text: str) -> list[str]:
    sents = _V.phonemize(text)
    ph = []
    for s in sents:
        if ph:
            ph.append(" ")
        ph += s
    return [p for p in ph if p in _CFG.phoneme_id_map]


def _group_units(ph: list[str], ids: list[int]):
    """Phoneme units (base + combining marks) with the ids positions they cover
    (each phoneme id is followed by its "_" pad id in piper's encoding)."""
    pos, j = [], 0
    for n, i in enumerate(ids):
        if j < len(ph) and _INV.get(i) == ph[j]:
            pos.append(n)
            j += 1
    units = []  # (unit string, [ids positions incl. pads])
    for k, p in enumerate(ph):
        cover = [pos[k]] + ([pos[k] + 1] if pos[k] + 1 < len(ids) and _INV.get(ids[pos[k] + 1]) == "_" else [])
        if unicodedata.combining(p) and units:
            units[-1][0] += p
            units[-1][1].extend(cover)
        elif p in ("ˈ", "ˌ", " ", ",", "."):
            continue
        else:
            units.append([p, cover])
    return units


def _find(units, seqs):
    """Non-overlapping matches: list of lists of unit indices."""
    names = [u[0] for u in units]
    hits, i = [], 0
    while i < len(names):
        for s in sorted(seqs, key=len, reverse=True):
            if names[i:i + len(s)] == s:
                hits.append(list(range(i, i + len(s))))
                i += len(s) - 1
                break
        i += 1
    return hits


# Strength of the stretch (1.0 = first version: vowels 0.50 s, too strong for Marwen).
# 0.6 -> vowels 0.30 s, nasal vowels 0.33 s, consonants 0.27 s (natural ~0.08-0.15 s).
STRENGTH = float(os.environ.get("EMPH_STRENGTH", "0.6"))


def _target_s(unit: str) -> float:
    base = unit[0]
    if base in VOWEL_BASES:
        return (0.55 if len(unit) > 1 else 0.5) * STRENGTH
    return 0.45 * STRENGTH


def _synth_stretch(it, final_stop=False):
    sr = _CFG.sample_rate
    hop = _CFG.hop_length
    ph = _word_phonemes(it["text"])
    if final_stop and ph and ph[-1] not in ".!?":
        ph = ph + ["."]  # sentence-final context: fixes e.g. a vowel-like final z ("roses")
    ids = _V.phonemes_to_ids(ph)
    units = _group_units(ph, ids)
    prim, fb = equiv(it["ipa"])
    hits = _find(units, prim) or _find(units, fb)
    if not hits:
        return None, {"error": f"no match for /{it['ipa']}/ in {''.join(u[0] for u in units)}"}
    _, frames, _ = _run(ids)
    add = frames.astype(np.float32).copy()
    seg_ids = []
    for hit in hits:
        # only the base phoneme id of each unit is lengthened: its "_" pad and the nasal
        # mark keep their natural length (stretching the pad after a vowel before a stop
        # yields a long closure silence, stretching it after v/z yields a vowel)
        toks = [units[h][1][0] for h in hit]
        if len(hit) == 1:
            plan = [(toks[0], _target_s(units[hit[0]][0]))]
        else:  # glide + vowel (wa, wɛ̃, jɛ̃) or cluster (nj): glide x1.6, rest to the vowel
            vow = [i for i, h in enumerate(hit) if units[h][0][0] in VOWEL_BASES] or [len(hit) - 1]
            total = max(_target_s(units[h][0]) for h in hit) + 0.05
            plan, used = [], 0.0
            for i, t in enumerate(toks):
                if i not in vow:
                    d = (1 + 0.6 * STRENGTH) * max(frames[t], 2) * hop / sr
                    plan.append((t, d))
                    used += d
            for i in vow:
                plan.append((toks[i], max(total - used, 0.3 * STRENGTH) / len(vow)))
        for t, tgt in plan:
            add[t] = max(round(tgt * sr / hop), 1)
        seg_ids.append((min(toks), max(toks)))
    audio, fr2, _ = _run(ids, scale=np.zeros(len(ids)), add=add)
    edges = np.concatenate([[0], np.cumsum(fr2 * hop)])
    segs = [(int(edges[a]), int(edges[b + 1])) for a, b in seg_ids]
    flat = [units[h][0] for hit in hits for h in hit]
    cons = [u for u in flat if u[0] not in VOWEL_BASES]
    audio = _boost(audio, sr, segs, consonant=len(cons) == len(flat))
    return audio, {"segs": segs, "phon": "".join(u[0] for u in units),
                   "target": [" ".join(units[h][0] for h in hit) for hit in hits],
                   "consonant": cons[0] if len(cons) == len(flat) else None}


def _boost(x, sr, segs, consonant):
    """Stretched consonants (esp. f, final ʁ) can be much quieter than the vowels: raise
    each stretched segment to >= 45 % (consonant) / 70 % (vowel) of the RMS of the rest
    of the word, at most +12 dB, with 25 ms ramps. Never lowers."""
    mask = np.zeros(len(x), bool)
    for a, b in segs:
        mask[a:b] = True
    rest = x[~mask]
    win = int(0.01 * sr)
    n = len(rest) // win
    if n < 3:
        return x
    e = np.sqrt(np.mean(rest[: n * win].reshape(n, win) ** 2, axis=1))
    ref = float(np.sqrt(np.mean(e[e > e.max() * 0.1] ** 2)))
    goal = (0.45 if consonant else 0.7) * ref
    x = x.copy()
    r = int(0.025 * sr)
    for a, b in segs:
        rms = float(np.sqrt(np.mean(x[a:b] ** 2))) + 1e-9
        g = min(max(goal / rms, 1.0), 10 ** (12 / 20))
        if g <= 1.0:
            continue
        env = np.ones(len(x))
        a0, b1 = max(0, a - r), min(len(x), b + r)
        env[a0:b1] = g
        env[a0:a] = np.linspace(1, g, a - a0)
        env[b:b1] = np.linspace(g, 1, b1 - b)
        x *= env
    return x


def _synth_syllable(it):
    sr = _CFG.sample_rate
    a, _, _ = _run(_V.phonemes_to_ids(it["syl_ph"]))
    b, _, _ = _run(_V.phonemes_to_ids(_word_phonemes(it["text"])))
    a, b = _trim(a, sr), _trim(b, sr)
    gap = np.zeros(int(0.35 * sr))
    return np.concatenate([a, gap, b]), {"segs": [(0, len(a))], "syllable": "".join(it["syl_ph"])}


def _trim(x, sr, db=-40):
    win = int(0.01 * sr)
    n = len(x) // win
    if n < 3:
        return x
    e = np.sqrt(np.mean(x[: n * win].reshape(n, win) ** 2, axis=1))
    on = np.nonzero(e > e.max() * 10 ** (db / 20))[0]
    a, b = max(0, on[0] * win - int(0.02 * sr)), min(len(x), (on[-1] + 1) * win + int(0.03 * sr))
    return x[a:b]


# ---------------------------------------------------------------------------
# analysis of the stretched segment
# ---------------------------------------------------------------------------

def _frames(x, sr, ms=25, hop_ms=10):
    n, h = int(sr * ms / 1000), int(sr * hop_ms / 1000)
    if len(x) < n:
        return np.zeros((0, n))
    k = 1 + (len(x) - n) // h
    return np.stack([x[i * h: i * h + n] for i in range(k)]) * np.hanning(n)


def segment_stats(x, sr, seg, consonant=None) -> dict:
    """Stats of the stretched segment; `bad` > 0 = suspected epenthetic vowel / dropout."""
    a, b = seg
    y = x[a:b]
    clip_rms = float(np.sqrt(np.mean(x ** 2))) + 1e-12
    rms = float(np.sqrt(np.mean(y ** 2))) if len(y) else 0.0
    st = {"dur": round((b - a) / sr, 3), "rel_rms": round(rms / clip_rms, 2), "bad": 0.0}
    F = _frames(y, sr)
    if len(F) < 6:
        st["bad"] = 1.0
        return st
    S = np.abs(np.fft.rfft(F, axis=1)) ** 2 + 1e-12
    freqs = np.fft.rfftfreq(F.shape[1], 1 / sr)
    e = S.sum(axis=1)
    # energy dropout inside the segment (excluding 15 % at each edge)
    mid = slice(int(0.15 * len(e)), max(int(0.85 * len(e)), int(0.15 * len(e)) + 1))
    st["min_db"] = round(float(10 * np.log10(e[mid].min() / np.median(e))), 1)
    if consonant:
        hf = S[:, freqs > 2500].sum(axis=1) / e       # frication
        lf = S[:, freqs < 600].sum(axis=1) / e         # voicing bar / vowel energy
        flat = np.exp(np.mean(np.log(S), axis=1)) / np.mean(S, axis=1)
        logS = np.log(S[:, freqs < 6000])
        third = max(len(F) // 3, 1)
        drift = float(np.sqrt(np.mean((logS[-third:].mean(0) - logS[:third].mean(0)) ** 2)))
        st.update(hf=round(float(np.median(hf)), 2), lf=round(float(np.median(lf)), 2),
                  flat=round(float(np.median(flat)), 3), drift=round(drift, 2))
        tail = slice(len(F) - third, len(F))
        if consonant in UNVOICED_FRIC:      # an epenthetic vowel = low-band energy, no HF
            st["bad"] += max(0.0, float(np.median(lf[tail])) - 0.2)
            st["bad"] += max(0.0, 0.3 - float(np.median(hf[tail])))
        elif consonant in VOICED_FRIC:      # z ʒ must keep their frication (HF share)
            st["bad"] += max(0.0, float(np.median(lf[tail])) - 0.5)
            st["bad"] += max(0.0, 0.3 - float(np.median(hf[tail])))
        # any consonant (v, l, m, n, ʁ, j... included): the tail must still be the same
        # sound as the head (a vowel growing out of it changes the spectrum)
        st["bad"] += max(0.0, drift - 2.5) * 0.5
    if st["min_db"] < -20:
        st["bad"] += 0.5
    st["bad"] = round(st["bad"], 3)
    return st


# ---------------------------------------------------------------------------
# render
# ---------------------------------------------------------------------------

def _postprocess(x, sr, segs):
    """Like render_tts._postprocess (trim to ~80 ms, peak -3 dBFS, 5 ms fades) but keeps
    the stretched segment positions in sync."""
    x = x - np.mean(x)
    win = int(0.01 * sr)
    n = len(x) // win
    off = 0
    if n > 2:
        e = np.sqrt(np.mean(x[: n * win].reshape(n, win) ** 2, axis=1))
        thr = max(e.max() * 10 ** (-40 / 20), 1e-5)
        on = np.nonzero(e > thr)[0]
        a, b = on[0] * win, (on[-1] + 1) * win
        pad = int(0.08 * sr)
        off = max(0, pad - a) - max(0, a - pad)
        x = np.concatenate([np.zeros(max(0, pad - a)), x[max(0, a - pad): b + pad],
                            np.zeros(max(0, b + pad - len(x)))])
    f = int(0.005 * sr)
    x[:f] *= np.linspace(0, 1, f)
    x[-f:] *= np.linspace(1, 0, f)
    x = x * (10 ** (PEAK_DB / 20) / max(np.max(np.abs(x)), 1e-9))
    segs = [(max(0, a + off), min(len(x), b + off)) for a, b in segs]
    return x, segs


def _render(job):
    key, it, out_dir, bitrate, name = job
    sr = _CFG.sample_rate
    if it["mode"] == "syllable":
        x, info = _synth_syllable(it)
        tries = 1
    else:
        best = None
        for tries in range(1, 5):  # flagged -> new noise draw, then with a final "."
            x, info = _synth_stretch(it, final_stop=tries in (2, 3))
            if x is None:
                return key, None, info
            xs, segs = _postprocess(x, sr, info["segs"])
            stats = [segment_stats(xs, sr, s, info.get("consonant")) for s in segs]
            score = sum(s["bad"] for s in stats)
            if best is None or score < best[0]:
                best = (score, x, info)
            if score == 0:
                break
        _, x, info = best
    x, segs = _postprocess(x, sr, info["segs"])
    info["segs"] = segs
    info["stats"] = [segment_stats(x, sr, s, info.get("consonant")) for s in segs]
    info["tries"] = tries
    pcm = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
    out = Path(out_dir) / name
    tmp = out.with_suffix(".tmp.mp3")
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-f", "s16le",
                    "-ar", str(sr), "-ac", "1", "-i", "-", "-c:a", "libmp3lame", "-b:a", bitrate,
                    "-ar", str(OUT_SR), "-ac", "1", str(tmp)], input=pcm, check=True)
    os.replace(tmp, out)
    info["rms"] = float(np.sqrt(np.mean(x ** 2)))
    info["segs_s"] = [(round(a / sr, 3), round(b / sr, 3)) for a, b in segs]
    del info["segs"]
    return key, round(len(x) / sr, 2), info


# ---------------------------------------------------------------------------
# main
# ---------------------------------------------------------------------------

EXAMPLES = [("poule", "gpc.ou", "poule_son_ou"), ("chat", "gpc.ch", "chat_son_ch"),
            ("lune", "gpc.u", "lune_son_u"), ("maman", "gpc.an", "maman_son_an"),
            ("ballon", "gpc.on", "ballon_son_on"), ("lapin", "gpc.in", "lapin_son_in"),
            ("papa", "gpc.p", "papa_son_p"), ("roi", "gpc.oi", "roi_son_oi"),
            ("vache", "gpc.v", "vache_son_v"), ("fille", "gpc.ill", "fille_son_ill"),
            ("salade", "gpc.s", "salade_son_s"), ("moto", "gpc.t", "moto_son_t")]


def main():
    global STRENGTH
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--content-dir", type=Path, default=ROOT / "assets/content")
    ap.add_argument("--out-dir", type=Path, default=ROOT / "assets/audio/tts" / REFERENCE_VOICE)
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--bitrate", default="32k")
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--strength", type=float, default=STRENGTH,
                    help="stretch strength (1.0 = vowels 0.50 s; default 0.6 = 0.30 s)")
    ap.add_argument("--dry-run", action="store_true")
    ap.add_argument("--only", default="", help="comma-separated words (test; no stale removal)")
    ap.add_argument("--verify", type=int, default=30, metavar="N",
                    help="print the analysis of N random clips (default %(default)s)")
    ap.add_argument("--examples", type=Path, default=None,
                    help="also copy explicitly named example MP3s into this folder")
    args = ap.parse_args()
    STRENGTH = args.strength
    os.environ["EMPH_STRENGTH"] = str(args.strength)  # seen by the worker processes
    only = {normalize(w) for w in args.only.split(",") if w.strip()} or None

    items = collect(args.content_dir, only)
    man_path = args.out_dir / "manifest.json"
    man = load(man_path)
    if man is None:
        sys.exit(f"{man_path} missing: run render_tts.py --voices siwis first")
    entries = man.setdefault("entries", {})
    todo = [k for k, it in items.items()
            if args.force or entries.get(k, {}).get("src") != it["src"]
            or not (args.out_dir / f"{k}.mp3").exists()]
    n_stop = sum(it["mode"] == "syllable" for it in items.values())
    print(f"[emphasis] {len(items)} clips ({len(items) - n_stop} stretched, {n_stop} syllable+word), "
          f"{len(todo)} to render")
    if args.dry_run:
        for k in todo[:50]:
            print(f"  {k} {items[k]['skill']:16s} {items[k]['text']}")
        return

    t0 = time.time()
    results, errors = {}, []
    if todo:
        jobs = [(k, items[k], str(args.out_dir), args.bitrate, f"{k}.mp3") for k in todo]
        with ProcessPoolExecutor(args.jobs, initializer=_init_worker) as ex:
            for i, (k, dur, info) in enumerate(ex.map(_render, jobs, chunksize=8), 1):
                if dur is None:
                    errors.append((items[k]["text"], items[k]["skill"], info["error"]))
                else:
                    results[k] = (dur, info)
                if i % 500 == 0 or i == len(jobs):
                    print(f"  {i}/{len(jobs)}  ({time.time() - t0:.0f}s)", flush=True)
    wall = time.time() - t0

    # merge into the manifest (re-read: keep anything written meanwhile)
    man = load(man_path)
    entries = man.setdefault("entries", {})
    for k, it in items.items():
        if k in results:
            dur, info = results[k]
            e = {"file": f"{k}.mp3", "text": it["text"], "kind": KIND, "skill": it["skill"],
                 "dur": dur, "src": it["src"], "mode": it["mode"]}
            if it["mode"] == "stretch":
                e["stretch"] = [round(b - a, 2) for a, b in info["segs_s"]]
            else:
                e["syllable"] = it["syl_text"]
            entries[k] = e
    removed = 0
    if not only:  # stale emphasis clips (word or skill gone) and failed ones
        for k in [k for k, e in entries.items() if e.get("kind") == KIND and k not in items]:
            (args.out_dir / entries[k]["file"]).unlink(missing_ok=True)
            del entries[k]
            removed += 1
    man["entries"] = dict(sorted(entries.items()))
    tmp = man_path.with_suffix(".tmp")
    tmp.write_text(json.dumps(man, ensure_ascii=False, indent=1), encoding="utf-8")
    os.replace(tmp, man_path)

    em = {k: e for k, e in man["entries"].items() if e.get("kind") == KIND}
    size = sum((args.out_dir / e["file"]).stat().st_size for e in em.values()
               if (args.out_dir / e["file"]).exists())
    total = sum(e["dur"] for e in em.values())
    print(f"[emphasis] manifest: {len(em)} emphasis clips "
          f"({sum(e['mode'] == 'stretch' for e in em.values())} stretched), {size / 1e6:.2f} MB, "
          f"{total / 60:.1f} min audio; rendered {len(results)} in {wall:.0f}s; removed {removed} stale")
    if errors:
        print(f"[emphasis] {len(errors)} skipped (sound not found in espeak phonemes):", file=sys.stderr)
        for e in errors[:40]:
            print("   ", e, file=sys.stderr)

    # quality report on everything rendered now
    if results:
        st = [(k, s) for k, (_, info) in results.items() for s in info.get("stats", [])
              if items[k]["mode"] == "stretch"]
        d = np.array([s["dur"] for _, s in st])
        bad = [(items[k]["text"], items[k]["skill"], s) for k, s in st if s["bad"] > 0]
        print(f"[check] {len(st)} stretched segments: dur min {d.min():.2f} median {np.median(d):.2f} "
              f"max {d.max():.2f} s; rel RMS min {min(s['rel_rms'] for _, s in st):.2f}; "
              f"flagged after retries: {len(bad)}")
        for b in bad[:20]:
            print("   flagged", b)
        silent = [k for k, (_, info) in results.items() if info["rms"] < 0.01]
        print(f"[check] near-silent clips: {len(silent)}")
    if args.verify and results:
        import random
        rnd = random.Random(11)
        ks = sorted(results)
        for k in rnd.sample(ks, min(args.verify, len(ks))):
            dur, info = results[k]
            it = items[k]
            if it["mode"] == "stretch":
                desc = "; ".join(f"/{t}/ {s['dur']:.2f}s rms×{s['rel_rms']}"
                                 + (f" lf {s['lf']} hf {s['hf']} drift {s['drift']}" if "hf" in s else "")
                                 for t, s in zip(info["target"], info["stats"]))
                print(f"  {it['text']:14s} {it['skill']:14s} {dur:5.2f}s  [{info['phon']}]  {desc}")
            else:
                print(f"  {it['text']:14s} {it['skill']:14s} {dur:5.2f}s  syllable '{it['syl_text']}' "
                      f"/{info['syllable']}/ + word")
    if args.examples:
        args.examples.mkdir(parents=True, exist_ok=True)
        import shutil
        for word, skill, name in EXAMPLES:
            k = em_key(skill, word)
            if k in em:
                shutil.copyfile(args.out_dir / em[k]["file"], args.examples / f"{name}.mp3")
                print(f"  example {name}.mp3  <- {k}")
            else:
                print(f"  example {name}: no clip {skill} for '{word}'", file=sys.stderr)


if __name__ == "__main__":
    main()
