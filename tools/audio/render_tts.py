#!/usr/bin/env python3
"""Offline TTS pre-rendering for Le Royaume Magique de Kenza (Piper, fr_FR-siwis-medium).

Run with the Piper venv:
    /root/pvenv/bin/python tools/audio/render_tts.py \
        [--content-dir assets/content] [--out-dir assets/audio/tts] [--jobs 4]
        [--force] [--dry-run] [--no-prune] [--name Kenza]

What it renders (all static utterances of the app):
  * words.json, words_sentences.json ........ every `text`            kind word / sentence
  * pseudowords.json ......................... from the `ipa` field     kind pseudo (phoneme input)
  * sentences.json ........................... `text`, `words`, question prompt + choices
  * stories.json ............................. every human-readable string (titles, pages,
                                               questions, choices, events, instructions)
  * dialogues.json ........................... every line/variant; `{name}` -> "Kenza";
                                               lines with any other {var} are skipped
  * tts_extra.json (optional) ................ JSON array of strings  kind extra
  * syllables ................................ CV grid: consonants l r f s ch v j m n p t b d c g z
                                               x vowels a i o u é ou e ("cha", "lou", "fé"), rendered
                                               from a hand-written IPA (c/g before e,i,é are soft:
                                               "ci" = /si/, "ge" = /ʒə/, as a French reader reads them)
  * phonemes ................................. every distinct `ipa` of curriculum.json skills:
      - vowels / nasal vowels: SUSTAINED via phoneme input with length marks (e.g. "aːː")
      - continuant consonants (f s ʃ v ʒ z l ʁ m n ɲ): "fːː" makes this VITS model add a
        vowel ("feu"), so we synthesize "ffff", cut exactly the consonant frames using the
        model's alignment output (onnx patch, needs `pip install onnx` in the venv), and
        phase-vocoder stretch it to ~0.6 s (fallback "fːː" if onnx is missing)
      - stops and stop-like units (p t b d k ɡ, ks, and the glides j w): NEVER isolated
        (an isolated stop is inaudible or becomes "peu/teu"); their phoneme clip is the
        syllable C+a (e.g. "pa"), C+i for w ("wi")
      - plus one "<sound>, comme dans <example>" clip per skill (examples[0])

DART-SIDE LOOKUP RULE (assets/audio/tts/manifest.json is also shipped):
  normalize(s) = Unicode NFC, trim, collapse every whitespace run to a single space
  text clip     key = first 16 hex chars of sha1(utf8(normalize(text)))       -> <key>.mp3
                (dialogue lines: substitute {name} first, then normalize + hash)
  phoneme clip  key = "ph_" + first 16 hex of sha1(utf8("ipa:" + normalize(ipa)))
                -> used for pseudo-words (ipa field) and isolated phonemes (skill ipa)
  "comme dans"  key = "ph_" + first 16 hex of sha1(utf8("ipa:" + ipa + "|ex:" + example))
  syllables use the TEXT rule on their spelling ("cha").
  Example: sha1("chat")[:16] -> "chat" clip. Unknown keys -> fall back to on-device TTS.

Audio: Piper 22.05 kHz -> leading/trailing silence trimmed to ~80 ms, peak -3 dBFS
(-6 dBFS for isolated sustained consonants),
MP3 mono 22.05 kHz 40 kbps. length_scale 1.1 for word / syllable / pseudo / phoneme,
1.0 otherwise. Incremental: an entry is skipped when its file exists and its source
(text/ipa/length_scale) is unchanged. Stale clips are deleted unless --no-prune.

How phoneme input works in piper-tts 1.9: PiperVoice.phonemize() returns espeak-ng
phonemes (list of single code points, NFD, e.g. "chat" -> ['ʃ','ˈ','a']); any part of
the text wrapped in [[ ... ]] is taken as raw phonemes. Here we bypass text entirely:
voice.phonemes_to_ids(list_of_phonemes) -> ids (adds ^ BOS, $ EOS, _ padding), then
voice.phoneme_ids_to_audio(ids, SynthesisConfig(length_scale=...)) -> float32 audio.
IPA is normalised to espeak conventions (NFD, r -> ʁ, g -> ɡ, syllable dots dropped,
stress ˈ inserted before the last vowel like espeak does for French).
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
import subprocess
import sys
import time
import unicodedata
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_MODEL = "/root/piper/vits-piper-fr_FR-siwis-medium/fr_FR-siwis-medium.onnx"
VOICE_NAME = "fr_FR-siwis-medium"
BITRATE = "40k"
PAD_S = 0.08
PEAK_DB = -3.0
SLOW_KINDS = {"word", "syllable", "pseudo", "phoneme"}
RENDER_VERSION = 2  # bump when the audio processing changes -> everything re-renders

# ---------------------------------------------------------------------------
# keys / normalisation
# ---------------------------------------------------------------------------

_WS = re.compile(r"\s+")


def normalize(s: str) -> str:
    return _WS.sub(" ", unicodedata.normalize("NFC", s)).strip()


def text_key(text: str) -> str:
    return hashlib.sha1(normalize(text).encode("utf-8")).hexdigest()[:16]


def ipa_key(ipa: str, example: str | None = None) -> str:
    raw = "ipa:" + normalize(ipa)
    if example is not None:
        raw += "|ex:" + normalize(example)
    return "ph_" + hashlib.sha1(raw.encode("utf-8")).hexdigest()[:16]


# ---------------------------------------------------------------------------
# IPA helpers
# ---------------------------------------------------------------------------

VOWELS = set("aɑeɛiɔoœøuyəɐ")
CONTINUANTS = {"f", "s", "ʃ", "v", "ʒ", "z", "l", "ʁ", "m", "n", "ɲ"}
STOPLIKE = {"p", "t", "b", "d", "k", "ɡ", "g", "ks", "j", "w", "ɥ"}


def ipa_to_phonemes(ipa: str, stress: bool = True) -> list[str]:
    s = unicodedata.normalize("NFD", normalize(ipa))
    s = s.strip("/[]")
    s = s.replace("r", "ʁ").replace("g", "ɡ").replace("'", "ˈ").replace("ˌ", "")
    s = s.replace(".", "").replace("‿", "")
    ph = [c for c in s if not c.isspace()]
    if stress and "ˈ" not in ph:
        for i in range(len(ph) - 1, -1, -1):
            if ph[i] in VOWELS:
                ph.insert(i, "ˈ")
                break
    return ph


def sustain(ph: list[str]) -> list[str]:
    """Lengthen the last vowel (or the consonant) with two length marks."""
    for i in range(len(ph) - 1, -1, -1):
        if ph[i] in VOWELS:
            j = i + 1
            while j < len(ph) and unicodedata.combining(ph[j]):
                j += 1  # keep nasal tilde attached
            return ph[:j] + ["ː", "ː"] + ph[j:]
    return ph + ["ː", "ː"]


# ---------------------------------------------------------------------------
# syllable grid
# ---------------------------------------------------------------------------

CONS = {"l": "l", "r": "ʁ", "f": "f", "s": "s", "ch": "ʃ", "v": "v", "j": "ʒ", "m": "m",
        "n": "n", "p": "p", "t": "t", "b": "b", "d": "d", "c": "k", "g": "ɡ", "z": "z"}
VOWS = {"a": "a", "i": "i", "o": "o", "u": "y", "é": "e", "ou": "u", "e": "ə"}
SOFT = {"c": "s", "g": "ʒ"}


def syllables():
    for c, cp in CONS.items():
        for v, vp in VOWS.items():
            if c in SOFT and v in ("e", "i", "é"):
                cp2 = SOFT[c]
            else:
                cp2 = cp
            yield c + v, cp2 + vp


# ---------------------------------------------------------------------------
# collection
# ---------------------------------------------------------------------------

SKIP_KEYS = {"id", "ids", "key", "scene", "picture", "image", "images", "status", "level",
             "kind", "type", "category", "gpcs", "ipa", "answer", "answers", "skill", "skills",
             "world", "theme", "context", "music", "sfx", "icon", "color", "order",
             "version", "character_id", "speaker", "emotion", "mood", "animation", "tags",
             "skill_ids", "audio", "sound_effect", "anim"}
"""Keys whose *string* values are identifiers, not speech (dicts below them are still walked)."""
_IDENT = re.compile(r"^[a-z0-9]+([_.][a-z0-9]+)+$")
_VAR = re.compile(r"\{(\w+)\}")


def walk_strings(obj, key=None):
    if isinstance(obj, str):
        yield key, obj
    elif isinstance(obj, list):
        for v in obj:
            yield from walk_strings(v, key)
    elif isinstance(obj, dict):
        for k, v in obj.items():
            if k in SKIP_KEYS and not isinstance(v, dict) and not (
                    isinstance(v, list) and any(isinstance(x, dict) for x in v)):
                continue
            yield from walk_strings(v, k)


def walk_keys(obj, keys):
    """Strings found under any of `keys` (recursively)."""
    if isinstance(obj, list):
        for v in obj:
            yield from walk_keys(v, keys)
    elif isinstance(obj, dict):
        for k, v in obj.items():
            if k in keys:
                for _, s in walk_strings(v, k):
                    yield s
            elif isinstance(v, (dict, list)):
                yield from walk_keys(v, keys)


def load(p: Path):
    if not p.exists():
        return None
    with open(p, encoding="utf-8") as f:
        return json.load(f)


def humanish(s: str) -> bool:
    s = s.strip()
    return bool(s) and not _IDENT.match(s) and any(ch.isalpha() or ch.isdigit() for ch in s)


def collect(content: Path, name: str):
    items: dict[str, dict] = {}

    def add_text(text, kind):
        t = normalize(text)
        if not humanish(t):
            return
        k = text_key(t)
        if k not in items:
            items[k] = {"text": t, "kind": kind, "mode": "text"}

    def add_ipa(key, text, ipa_ph, kind, extra=None, suffix=None, mode="ipa"):
        if key not in items:
            items[key] = {"text": text, "kind": kind, "mode": mode, "ph": ipa_ph,
                          "suffix": suffix, **(extra or {})}

    # words
    for fname, kind in (("words.json", "word"), ("words_sentences.json", "sentence")):
        d = load(content / fname)
        if d is not None:
            for s in walk_keys(d, {"text"}):
                add_text(s, kind)
    # pseudo-words (phoneme input)
    d = load(content / "pseudowords.json")
    if d is not None:
        for it in _records(d):
            ipa = it.get("ipa")
            if ipa:
                add_ipa(ipa_key(ipa), normalize(it.get("text", ipa)), ipa_to_phonemes(ipa),
                        "pseudo", {"ipa": normalize(ipa)})
    # sentences
    d = load(content / "sentences.json")
    if d is not None:
        for s in walk_keys(d, {"text", "prompt", "choices", "question", "questions"}):
            add_text(s, "sentence")
        for s in walk_keys(d, {"words"}):
            add_text(s, "word")
    # stories
    d = load(content / "stories.json")
    if d is not None:
        for _, s in walk_strings(d):
            add_text(s, "story")
    # dialogues
    d = load(content / "dialogues.json")
    if d is not None:
        for _, s in walk_strings(d):
            vars_ = set(_VAR.findall(s))
            if vars_ - {"name"}:
                continue
            add_text(s.replace("{name}", name), "dialogue")
    # extra
    d = load(content / "tts_extra.json")
    if d is not None:
        for _, s in walk_strings(d):
            add_text(s, "extra")
    # syllables (spelling key, IPA rendering)
    for spell, ipa in syllables():
        k = text_key(spell)
        if k not in items or items[k]["kind"] != "syllable":
            items[k] = {"text": spell, "kind": "syllable", "mode": "ipa",
                        "ph": ipa_to_phonemes(ipa), "ipa": ipa}
    # phonemes from curriculum
    d = load(content / "curriculum.json")
    if d is not None:
        for sk in d.get("skills", []):
            ipa = normalize(sk.get("ipa") or "")
            if not ipa:
                continue
            ph, label = phoneme_render(ipa)
            mode = "sustain" if all(p in CONTINUANTS for p in ph) else "ipa"
            add_ipa(ipa_key(ipa), label, ph, "phoneme", {"ipa": ipa}, mode=mode)
            ex = (sk.get("examples") or [None])[0]
            if ex:
                add_ipa(ipa_key(ipa, ex), f"{label}, comme dans {normalize(ex)}", ph, "phoneme",
                        {"ipa": ipa, "example": normalize(ex)}, suffix=f"comme dans {normalize(ex)}",
                        mode=mode)
    return items


def _records(d):
    if isinstance(d, list):
        return [x for x in d if isinstance(x, dict)]
    if isinstance(d, dict):
        for v in d.values():
            if isinstance(v, list) and v and isinstance(v[0], dict):
                return v
    return []


def phoneme_render(ipa: str):
    """(phoneme list, human label) for an isolated curriculum phoneme."""
    base = ipa_to_phonemes(ipa, stress=False)
    core = unicodedata.normalize("NFD", ipa)
    if core in STOPLIKE or (base and base[0] in {"p", "t", "b", "d", "k", "ɡ"}):
        vowel = "i" if core == "w" else "a"
        ph = ipa_to_phonemes(core + vowel)
        return ph, f"/{ipa}{vowel}/"
    if all(p in CONTINUANTS for p in base):
        return base, f"/{ipa}ː/"  # rendered in "sustain" mode (see _sustained)
    return sustain(ipa_to_phonemes(ipa)), f"/{ipa}ː/"


# ---------------------------------------------------------------------------
# synthesis (worker processes)
# ---------------------------------------------------------------------------

_VOICE = None


def _init_worker(model: str):
    global _VOICE
    import warnings
    warnings.filterwarnings("ignore")
    import onnxruntime
    from piper_tts import PiperVoice
    from piper_tts.config import PiperConfig
    with open(model + ".json", encoding="utf-8") as f:
        cfg = PiperConfig.from_dict(json.load(f))
    so = onnxruntime.SessionOptions()
    so.intra_op_num_threads = 1
    so.inter_op_num_threads = 1
    model_or_bytes = model
    try:  # expose phoneme/audio alignments (needed to cut sustained consonants)
        import onnx
        from piper_tts.patch_voice_with_alignment import add_alignment_output
        m = onnx.load(model)
        add_alignment_output(m)
        model_or_bytes = m.SerializeToString()
    except Exception as err:  # noqa: BLE001
        print(f"[warn] no alignments ({err}); sustained consonants use the 'Cːː' fallback",
              file=sys.stderr)
    _VOICE = PiperVoice(config=cfg, session=onnxruntime.InferenceSession(
        model_or_bytes, sess_options=so, providers=["CPUExecutionProvider"]))


def _phase_vocoder(x: np.ndarray, factor: float, sr: int, n: int = 1024, hop: int = 256):
    """Time-stretch x by `factor` (>1 = longer) keeping its spectrum."""
    from scipy import signal
    _, _, Z = signal.stft(x, sr, nperseg=n, noverlap=n - hop)
    mag, ph = np.abs(Z), np.angle(Z)
    omega = 2 * np.pi * hop * np.arange(Z.shape[0]) / n
    steps = np.arange(0, Z.shape[1] - 1, 1 / factor)
    out = np.zeros((Z.shape[0], len(steps)), complex)
    acc = ph[:, 0].copy()
    for i, st in enumerate(steps):
        k = int(st)
        fr = st - k
        out[:, i] = ((1 - fr) * mag[:, k] + fr * mag[:, k + 1]) * np.exp(1j * acc)
        dp = ph[:, k + 1] - ph[:, k] - omega
        dp -= 2 * np.pi * np.round(dp / (2 * np.pi))
        acc += omega + dp
    _, y = signal.istft(out, sr, nperseg=n, noverlap=n - hop)
    return y


def _sustained(ph: list[str], syn, target_s: float = 0.6) -> np.ndarray:
    """Isolated continuant consonant, ~target_s long, without the vowel VITS tends to
    append: synthesize "CCCC", cut exactly the C frames using the model's alignment
    output, then phase-vocoder stretch to target_s with soft 40/60 ms ramps."""
    v = _VOICE
    sr = v.config.sample_rate
    ids = v.phonemes_to_ids(ph * 4)
    res = v.phoneme_ids_to_audio(ids, syn, include_alignments=True)
    audio, al = res if isinstance(res, tuple) else (res, None)
    if al is None or len(al) != len(ids):
        fb = ph + ["ː", "ː"]
        return np.asarray(v.phoneme_ids_to_audio(v.phonemes_to_ids(fb), syn), dtype=np.float64)
    cids = {i for p in ph for i in v.config.phoneme_id_map[p]}
    edges = np.concatenate([[0], np.cumsum(al)])
    idx = [i for i, x in enumerate(ids) if x in cids]
    seg = np.asarray(audio[edges[idx[0]]: edges[idx[-1] + 1]], dtype=np.float64)
    y = _phase_vocoder(seg, float(np.clip(target_s / max(len(seg) / sr, 1e-3), 1, 6)), sr)
    a, b = int(0.04 * sr), int(0.06 * sr)
    y[:a] *= np.linspace(0, 1, a) ** 2
    y[-b:] *= np.linspace(1, 0, b) ** 2
    return y


def _synth(item) -> np.ndarray:
    from piper_tts import SynthesisConfig
    v = _VOICE
    syn = SynthesisConfig(length_scale=item["ls"], normalize_audio=False)
    sr = v.config.sample_rate
    if item["mode"] == "sustain":
        x = _sustained(list(item["ph"]), syn)
        if item.get("suffix"):
            tail = np.concatenate([c.audio_float_array for c in v.synthesize(item["suffix"], syn)])
            x = x * (0.8 * np.max(np.abs(tail)) / max(np.max(np.abs(x)), 1e-9))
            x = np.concatenate([x, np.zeros(int(0.3 * sr)), tail.astype(np.float64)])
        return x
    if item["mode"] == "ipa":
        ph = list(item["ph"])
        if item.get("suffix"):
            ph += [",", " "] + [p for sent in v.phonemize(item["suffix"]) for p in sent]
        return np.asarray(v.phoneme_ids_to_audio(v.phonemes_to_ids(ph), syn), dtype=np.float64)
    parts = []
    gap = np.zeros(int(0.25 * sr))
    for ch in v.synthesize(item["text"], syn):
        if parts:
            parts.append(gap)
        parts.append(ch.audio_float_array.astype(np.float64))
    return np.concatenate(parts) if parts else np.zeros(1)


def _postprocess(x: np.ndarray, sr: int, peak_db: float = PEAK_DB) -> np.ndarray:
    x = x - np.mean(x)
    peak = np.max(np.abs(x)) if len(x) else 0
    if peak < 1e-6:
        return x
    win = int(0.01 * sr)
    n = len(x) // win
    if n > 2:
        e = np.sqrt(np.mean(x[: n * win].reshape(n, win) ** 2, axis=1))
        thr = max(e.max() * 10 ** (-40 / 20), 1e-5)
        on = np.nonzero(e > thr)[0]
        a, b = on[0] * win, (on[-1] + 1) * win
        pad = int(PAD_S * sr)
        x = np.concatenate([np.zeros(max(0, pad - a)), x[max(0, a - pad): b + pad],
                            np.zeros(max(0, b + pad - len(x)))])
    f = int(0.005 * sr)
    x[:f] *= np.linspace(0, 1, f)
    x[-f:] *= np.linspace(1, 0, f)
    return x * (10 ** (peak_db / 20) / np.max(np.abs(x)))


def _render(job):
    key, item, out_dir = job
    sr = _VOICE.config.sample_rate
    # isolated sustained hiss (s, ʃ, f...) is dense: 3 dB lower so it is not harsh
    peak = PEAK_DB - 3 if item["mode"] == "sustain" and not item.get("suffix") else PEAK_DB
    x = _postprocess(_synth(item), sr, peak)
    pcm = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
    out = Path(out_dir) / f"{key}.mp3"
    tmp = out.with_suffix(".tmp.mp3")
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-f", "s16le",
                    "-ar", str(sr), "-ac", "1", "-i", "-", "-c:a", "libmp3lame", "-b:a", BITRATE,
                    "-ar", str(sr), "-ac", "1", str(tmp)], input=pcm, check=True)
    os.replace(tmp, out)
    rms = float(np.sqrt(np.mean(x ** 2)))
    return key, round(len(x) / sr, 2), rms


# ---------------------------------------------------------------------------
# main
# ---------------------------------------------------------------------------

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--content-dir", type=Path, default=ROOT / "assets/content")
    ap.add_argument("--out-dir", type=Path, default=ROOT / "assets/audio/tts")
    ap.add_argument("--model", default=DEFAULT_MODEL)
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--name", default="Kenza", help="value substituted for {name}")
    ap.add_argument("--force", action="store_true", help="re-render everything")
    ap.add_argument("--dry-run", action="store_true", help="only list what would be rendered")
    ap.add_argument("--no-prune", action="store_true", help="keep clips no longer referenced")
    args = ap.parse_args()

    items = collect(args.content_dir, args.name)
    for it in items.values():
        it["ls"] = 1.1 if it["kind"] in SLOW_KINDS else 1.0
        src = it["text"] if it["mode"] == "text" else (
            it["mode"] + ":" + " ".join(it["ph"]) + "|" + (it.get("suffix") or ""))
        it["src"] = hashlib.sha1(f"{src}|{it['ls']}|{RENDER_VERSION}".encode()).hexdigest()[:12]

    args.out_dir.mkdir(parents=True, exist_ok=True)
    man_path = args.out_dir / "manifest.json"
    old = (load(man_path) or {}).get("entries", {})
    todo = [k for k, it in items.items()
            if args.force or k not in old or old[k].get("src") != it["src"]
            or not (args.out_dir / f"{k}.mp3").exists()]
    print(f"{len(items)} utterances, {len(todo)} to render, {len(items) - len(todo)} up to date")
    if args.dry_run:
        for k in todo:
            print(f"  {k}  [{items[k]['kind']}] {items[k]['text']}")
        return

    results = {}
    t0 = time.time()
    silent = []
    if todo:
        jobs = [(k, items[k], str(args.out_dir)) for k in todo]
        with ProcessPoolExecutor(args.jobs, initializer=_init_worker, initargs=(args.model,)) as ex:
            for i, (k, dur, rms) in enumerate(ex.map(_render, jobs, chunksize=4), 1):
                results[k] = dur
                if rms < 0.01:
                    silent.append(k)
                if i % 100 == 0 or i == len(jobs):
                    print(f"  {i}/{len(jobs)}  ({time.time() - t0:.0f}s)", flush=True)

    entries = {}
    for k, it in sorted(items.items()):
        e = {"file": f"{k}.mp3", "text": it["text"], "kind": it["kind"],
             "dur": results.get(k, old.get(k, {}).get("dur", 0.0)), "src": it["src"]}
        for extra in ("ipa", "example"):
            if it.get(extra):
                e[extra] = it[extra]
        entries[k] = e
    manifest = {"version": 1, "voice": VOICE_NAME, "entries": entries}
    tmp = man_path.with_suffix(".tmp")
    tmp.write_text(json.dumps(manifest, ensure_ascii=False, indent=1), encoding="utf-8")
    os.replace(tmp, man_path)

    if not args.no_prune:
        pruned = 0
        for f in args.out_dir.glob("*.mp3"):
            if f.stem not in entries:
                f.unlink()
                pruned += 1
        if pruned:
            print(f"pruned {pruned} stale clips")

    counts: dict[str, int] = {}
    for e in entries.values():
        counts[e["kind"]] = counts.get(e["kind"], 0) + 1
    size = sum((args.out_dir / e["file"]).stat().st_size for e in entries.values()
               if (args.out_dir / e["file"]).exists())
    total = sum(e["dur"] for e in entries.values())
    print("per kind: " + ", ".join(f"{k}={v}" for k, v in sorted(counts.items())))
    print(f"total: {len(entries)} clips, {size / 1e6:.2f} MB, {total / 60:.1f} min audio, "
          f"rendered {len(results)} in {time.time() - t0:.0f}s")
    if silent:
        print(f"WARNING: {len(silent)} near-silent clips: {silent[:10]}", file=sys.stderr)


if __name__ == "__main__":
    main()
