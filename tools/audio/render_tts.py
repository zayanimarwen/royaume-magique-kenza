#!/usr/bin/env python3
"""Offline TTS pre-rendering for Le Royaume Magique de Kenza — several selectable French voices.

Run with the Piper venv:
    /root/pvenv/bin/python tools/audio/render_tts.py \
        [--voices siwis,jessica,css10,pierre,gilles,tom] [--content-dir assets/content]
        [--out-dir assets/audio/tts] [--jobs 4] [--bitrate 32k]
        [--force] [--dry-run] [--no-prune] [--name Kénza] [--verify 40]

VOICES (see VOICES below; order = order of voices.json):
  siwis    piper  fr_FR-siwis-medium            female  CC-BY 4.0      REFERENCE VOICE
  jessica  piper  fr_FR-upmc-medium speaker 0   female  CC-BY-SA 4.0
  css10    sherpa-onnx Coqui VITS fr css10      character based, LibriVox public domain
  pierre   piper  fr_FR-upmc-medium speaker 1   male    CC-BY-SA 4.0
  gilles   piper  fr_FR-gilles-low              male    CC0
  tom      piper  fr_FR-tom-medium              male    AGPLv3 (private family use only!)

OUTPUT LAYOUT:
  <out>/voices.json                      [{id,label,gender,license,engine}, ...]
  <out>/<voice_id>/manifest.json         {"version":1,"voice":id,"entries":{key:{file,text,kind,dur,src,...}}}
  <out>/<voice_id>/<key>.mp3
  Keys are identical across voices (same text -> same key).

REFERENCE-VOICE RULE: pronunciation-critical clips (kinds phoneme, pseudo, syllable) are
rendered ONLY with the reference voice siwis (exact phoneme-input control) and are NOT
duplicated in the other voices: their manifests simply omit those keys and the app falls
back to siwis/<key>.mp3. Pour les sons, syllabes et pseudo-mots, la voix de référence
Siwis est toujours utilisée afin de garantir une prononciation contrôlée.

What it renders (all static utterances of the app):
  * words.json, words_sentences.json ........ every `text`            kind word / sentence
  * pseudowords.json ......................... from the `ipa` field     kind pseudo (phoneme input)
  * sentences.json ........................... `text`, `words`, question prompt + choices
  * stories.json ............................. title, pages[].text, questions[].prompt/choices,
                                               events[], instructions[].prompt
  * dialogues.json ........................... {context: [lines]}; `{name}` -> "Kénza";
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

DART-SIDE LOOKUP RULE (voices.json and every <voice>/manifest.json are shipped):
  file = <voice>/<key>.mp3 if <voice>/manifest has key, else siwis/<key>.mp3 if siwis has
  it, else on-device TTS.
  normalize(s) = Unicode NFC, trim, collapse every whitespace run to a single space
  text clip     key = first 16 hex chars of sha1(utf8(normalize(text)))       -> <key>.mp3
                (dialogue lines: substitute {name} first, then normalize + hash)
  phoneme clip  key = "ph_" + first 16 hex of sha1(utf8("ipa:" + normalize(ipa)))
                -> used for pseudo-words (ipa field) and isolated phonemes (skill ipa)
  "comme dans"  key = "ph_" + first 16 hex of sha1(utf8("ipa:" + ipa + "|ex:" + example))
  syllables use the TEXT rule on their spelling ("cha").
  Example: sha1("chat")[:16] -> "chat" clip. Unknown keys -> fall back to on-device TTS.

Audio (every voice): model output (16 / 22.05 / 44.1 kHz) -> leading/trailing silence
trimmed to ~80 ms, peak -3 dBFS (-6 dBFS for isolated sustained consonants),
MP3 mono 22.05 kHz (--bitrate, default 32 kbps). length_scale 1.1 for word / syllable /
pseudo / phoneme, 1.0 otherwise, times a per-voice `rate` that evens out speaking speeds.
Incremental per voice: an entry is skipped when its file exists and its source
(text/ipa/length_scale/voice settings) is unchanged. Stale clips are deleted unless
--no-prune. An old flat layout (<out>/manifest.json + <out>/*.mp3) is migrated into siwis/.
Non-reference voices: clips > 2.2x (and > 1.2 s) the siwis clip are re-rendered up to 3
times, shortest kept (VITS duration noise). gilles-low (`clean_align`): unstable duration
predictor -> alignment-guided cleanup (_aligned_clean) and a final "." on bare words.

css10 (Coqui, character input, no phonemizer): the text is lower-cased, quotes « » " are
dropped, ’ -> ', … -> ., ; : -> ",", dashes -> ",", hyphens -> space (as Coqui's
multilingual_cleaners did at training time), digits are spelled out in French and any
character missing from tokens.txt is reduced to its base letter or dropped. Long texts are
split into sentences and joined with 0.25 s gaps (like piper).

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
PIPER_DIR = Path(os.environ.get("PIPER_DIR", "/root/piper"))
OUT_SR = 22050
BITRATE = "32k"
PAD_S = 0.08
PEAK_DB = -3.0
SLOW_KINDS = {"word", "syllable", "pseudo", "phoneme"}
REFERENCE_ONLY_KINDS = {"phoneme", "pseudo", "syllable", "spelled"}  # rendered by the reference voice only
RENDER_VERSION = 2  # bump when the audio processing changes -> everything re-renders
REFERENCE_VOICE = "siwis"
# kinds owned by another script (render_emphasis.py, "sons étirés"): their entries of the
# old manifest are carried over unchanged, so neither the manifest rewrite nor the
# pruner below ever drops them or deletes their files.
PRESERVED_KINDS = {"emphasis"}
# Phrases fabriquées par les jeux, inventoriées par test_render/speech_inventory_test.dart :
# rendues seulement par les voix marquées "generated" (Luna).
GENERATED_KINDS = {"generated", "piece", "number"}
GENERATED_FILE = ROOT / "tools/audio/generated_speech.json"

# Order = order of voices.json. `rate` multiplies length_scale (>1 = slower) to even out
# the natural speaking speed of each model (measured on story pages, see docs/AUDIO.md);
# `word_rate` additionally multiplies it for isolated words.
VOICES: dict[str, dict] = {
    # Luna (choix de Marwen, 25/12) : Supertonic 3, style F5. Elle dit aussi les phrases
    # fabriquées par les jeux (kinds de GENERATED_KINDS, tools/audio/generated_speech.json).
    "luna": {"engine": "supertonic", "style": "F5", "rate": 1.0, "generated": True,
             "name": "supertonic-3#F5", "label": "Luna (voix féerique)", "gender": "f",
             "license": "Modèle OpenRAIL-M (Supertone, Supertonic 3) ; code MIT"},
    "siwis": {"engine": "piper", "model": "vits-piper-fr_FR-siwis-medium/fr_FR-siwis-medium.onnx",
              "speaker": None, "rate": 1.0, "name": "fr_FR-siwis-medium",
              "label": "Siwis (voix féminine)", "gender": "f",
              "license": "CC-BY 4.0 (SIWIS, Univ. Edinburgh)"},
    "jessica": {"engine": "piper", "model": "vits-piper-fr_FR-upmc-medium/fr_FR-upmc-medium.onnx",
                "speaker": 0, "rate": 0.9, "name": "fr_FR-upmc-medium#jessica",
                "label": "Jessica (voix féminine)", "gender": "f",
                "license": "CC-BY-SA 4.0 (UPMC, MaryTTS)"},
    "css10": {"engine": "sherpa-vits", "model": "vits-coqui-fr-css10/model.onnx",
              "tokens": "vits-coqui-fr-css10/tokens.txt", "speaker": 0, "rate": 1.0,
              "name": "coqui-vits-fr-css10",
              "label": "CSS10 (voix masculine, lecteur LibriVox)", "gender": "m",
              "license": "Données CSS10 CC0 ; licence du modèle à vérifier (BSD-3-Clause selon Neon)"},
    "pierre": {"engine": "piper", "model": "vits-piper-fr_FR-upmc-medium/fr_FR-upmc-medium.onnx",
               "speaker": 1, "rate": 1.0, "name": "fr_FR-upmc-medium#pierre",
               "label": "Pierre (voix masculine)", "gender": "m",
               "license": "CC-BY-SA 4.0 (UPMC, MaryTTS)"},
    "gilles": {"engine": "piper", "model": "vits-piper-fr_FR-gilles-low/fr_FR-gilles-low.onnx",
               "speaker": None, "rate": 0.9, "word_rate": 0.75, "clean_align": True,
               "name": "fr_FR-gilles-low",
               "label": "Gilles (voix masculine)", "gender": "m",
               "license": "CC0 (French Single Speaker Speech Dataset)"},
    "tom": {"engine": "piper", "model": "vits-piper-fr_FR-tom-medium/fr_FR-tom-medium.onnx",
            "speaker": None, "rate": 0.85, "name": "fr_FR-tom-medium",
            "label": "Tom (voix masculine)", "gender": "m",
            "license": "AGPLv3 (Tjiho) — usage familial privé uniquement"},
}

# ---------------------------------------------------------------------------
# keys / normalisation
# ---------------------------------------------------------------------------

_WS = re.compile(r"\s+")


def normalize(s: str) -> str:
    return _WS.sub(" ", unicodedata.normalize("NFC", s)).strip()


# Prononciations : le texte affiché garde l'orthographe, la voix reçoit la
# forme parlée. La même substitution est faite côté Dart (VoiceService.speakForm)
# avant le calcul de la clé.
PRONUNCIATIONS = {"Kenza": "Kénza"}
_PRON_RE = re.compile(r"\b(" + "|".join(map(re.escape, PRONUNCIATIONS)) + r")\b", re.IGNORECASE)


def speak_form(s: str) -> str:
    return _PRON_RE.sub(lambda m: _pron_case(m.group(1)), s)


def _pron_case(w: str) -> str:
    out = PRONUNCIATIONS[w.capitalize()]
    return out if w[:1].isupper() else out.lower()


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
        t = normalize(speak_form(text))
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
    # stories: only the spoken fields (ids, scene, mode, characters, steps... are not speech)
    d = load(content / "stories.json")
    if d is not None:
        for st in _records(d):
            strs = [st.get("title")]
            strs += [p.get("text") if isinstance(p, dict) else p for p in st.get("pages") or []]
            for q in st.get("questions") or []:
                strs.append(q.get("prompt"))
                strs += list(q.get("choices") or [])
            strs += list(st.get("events") or [])
            strs += [i.get("prompt") if isinstance(i, dict) else i
                     for i in st.get("instructions") or []]
            for s in strs:
                if isinstance(s, str):
                    add_text(s, "story")
    # dialogues
    d = load(content / "dialogues.json")
    if d is not None:
        for _, s in walk_strings(d):
            vars_ = set(_VAR.findall(s))
            if vars_ - {"name"}:
                continue
            add_text(s.replace("{name}", name), "dialogue")
    # story scenes (assets/content/scene_lines.json, generated by
    # test/story/scene_lines_test.dart): Luna and the narrator speak with the
    # embedded voices; Kenza and Zakaria use their own cast voices.
    d = load(content / "scene_lines.json")
    if d is not None:
        for who in ("luna", "narrateur"):
            for s in (d.get("repliques") or {}).get(who) or []:
                add_text(s, "scene")
    # extra
    d = load(content / "tts_extra.json")
    if d is not None:
        for _, s in walk_strings(d):
            add_text(s, "extra")
    # phrases fabriquées par les jeux (Luna seulement, voir GENERATED_KINDS)
    d = load(GENERATED_FILE)
    if d is not None:
        for s in d.get("texts") or []:
            add_text(s, "generated")
        for s in d.get("pieces") or []:
            add_text(s, "piece")
        for n in d.get("numbers") or []:
            add_text(str(n), "number")
        # syllabes détachées / lettres épelées : voix de référence seulement
        for s in d.get("spelled") or []:
            add_text(s, "spelled")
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

# ---------------------------------------------------------------------------
# css10 (character-based Coqui VITS) text preparation
# ---------------------------------------------------------------------------

_UNITS = ("zéro un deux trois quatre cinq six sept huit neuf dix onze douze treize quatorze "
          "quinze seize dix-sept dix-huit dix-neuf").split()
_TENS = {2: "vingt", 3: "trente", 4: "quarante", 5: "cinquante", 6: "soixante"}


def fr_number(n: int) -> str:
    """French cardinal (rectified spelling with hyphens), 0..999999."""
    if n < 20:
        return _UNITS[n]
    if n < 100:
        t, u = divmod(n, 10)
        if t in (7, 9):
            base = "soixante" if t == 7 else "quatre-vingt"
            return base + ("-et-" if n == 71 else "-") + _UNITS[10 + u]
        base = "quatre-vingt" if t == 8 else _TENS[t]
        if u == 0:
            return base + ("s" if t == 8 else "")
        return base + ("-et-un" if u == 1 and t != 8 else "-" + _UNITS[u])
    if n < 1000:
        c, r = divmod(n, 100)
        head = "cent" if c == 1 else _UNITS[c] + "-cent" + ("s" if r == 0 else "")
        return head + ("" if r == 0 else "-" + fr_number(r))
    m, r = divmod(n, 1000)
    head = "mille" if m == 1 else fr_number(m) + "-mille"
    return head + ("" if r == 0 else "-" + fr_number(r))


def css10_text(s: str, allowed: set[str]) -> str:
    s = unicodedata.normalize("NFC", s)
    s = re.sub(r"\d+", lambda m: " " + fr_number(int(m.group())) + " " if len(m.group()) < 7
               else " ".join(_UNITS[int(c)] for c in m.group()), s)
    for a, b in (("’", "'"), ("‘", "'"), ("ʼ", "'"), ("…", "."), ("—", ","), ("–", ","),
                 (";", ","), (":", ","), ("&", " et "), ("/", " "), ("-", " "), ("_", " ")):
        s = s.replace(a, b)
    s = re.sub(r"[«»“”„\"<>\[\]{}()*#=+]", " ", s).lower()
    out = []
    for ch in s:
        if ch in allowed or ch.isspace():
            out.append(ch)
        else:  # unknown -> base letter (e.g. ŷ -> y) or nothing
            base = "".join(c for c in unicodedata.normalize("NFKD", ch)
                           if not unicodedata.combining(c))
            out.append("".join(c for c in base if c in allowed) or " ")
    s = _WS.sub(" ", "".join(out))
    s = re.sub(r"\s+([,.!?])", r"\1", s)          # "oui !" -> "oui!" (no stray space token)
    s = re.sub(r"([,.!?])(?:\s*[,.])+", r"\1", s)  # ", ," / "!." left by removals
    return s.strip(" ,")


def _final_stop(s: str) -> str:
    """Bare words ("chat") are drawn out by models trained on full sentences: add a final
    stop (used for css10 and gilles only)."""
    return s if s[-1:] in ".!?…»" else s + "."


def split_sentences(s: str) -> list[str]:
    parts = [p.strip() for p in re.split(r"(?<=[.!?])\s+", s)]
    return [p for p in parts if any(c.isalpha() for c in p)] or [s]


# ---------------------------------------------------------------------------
# workers
# ---------------------------------------------------------------------------

_VOICE = None     # PiperVoice (piper engine)
_SHERPA = None    # sherpa_onnx.OfflineTts (sherpa-vits engine)
_ST = None        # (supertonic.TTS, style) (supertonic engine)
_VCFG: dict = {}  # VOICES[voice_id] + "id"


def _init_worker(voice_id: str):
    global _VOICE, _SHERPA, _VCFG, _ST
    import warnings
    warnings.filterwarnings("ignore")
    _VCFG = dict(VOICES[voice_id], id=voice_id)
    _VOICE = _SHERPA = _ST = None
    if _VCFG["engine"] == "supertonic":
        # HF_HUB_DISABLE_XET=1 au premier téléchargement (le proxy refuse xethub).
        from supertonic import TTS
        tts = TTS(intra_op_num_threads=1, inter_op_num_threads=1)
        _ST = (tts, tts.get_voice_style(voice_name=_VCFG["style"]))
        return
    model = str(PIPER_DIR / _VCFG["model"])
    if _VCFG["engine"] == "sherpa-vits":
        import sherpa_onnx
        cfg = sherpa_onnx.OfflineTtsConfig(model=sherpa_onnx.OfflineTtsModelConfig(
            vits=sherpa_onnx.OfflineTtsVitsModelConfig(
                model=model, tokens=str(PIPER_DIR / _VCFG["tokens"])), num_threads=1))
        _SHERPA = sherpa_onnx.OfflineTts(cfg)
        with open(PIPER_DIR / _VCFG["tokens"], encoding="utf-8") as f:
            toks = {ln.rsplit(" ", 1)[0] for ln in f.read().split("\n") if ln.strip()}
        _VCFG["allowed"] = {t for t in toks if len(t) == 1} | {" "}
        return
    import onnxruntime
    from piper_tts import PiperVoice
    from piper_tts.config import PiperConfig
    with open(model + ".json", encoding="utf-8") as f:
        cfg = PiperConfig.from_dict(json.load(f))
    so = onnxruntime.SessionOptions()
    so.intra_op_num_threads = 1
    so.inter_op_num_threads = 1
    model_or_bytes = model
    if voice_id == REFERENCE_VOICE or _VCFG.get("clean_align"):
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


def _sample_rate() -> int:
    if _ST is not None:
        return int(getattr(_ST[0], "sample_rate", 44100))
    return _SHERPA.sample_rate if _SHERPA is not None else _VOICE.config.sample_rate


def supertonic_text(s: str) -> str:
    """Supertonic lit mal les chiffres seuls (« 37 » -> « Tromsae ») et les symboles
    (« 4 + 1 ») : tout en toutes lettres, comme lib/core/audio/speech_pieces.dart."""
    s = unicodedata.normalize("NFC", s)
    for a, b in ((" + ", " plus "), (" − ", " moins "), (" - ", " moins "), (" = ", " égale "), (" × ", " fois "),
                 ("«", " "), ("»", " "), ("…", "."), ("—", ","), ("–", ",")):
        s = s.replace(a, b)
    s = re.sub(r"\d+", lambda m: " " + fr_number(int(m.group())).replace("-", " ") + " "
               if len(m.group()) < 7 else " ".join(_UNITS[int(c)] for c in m.group()), s)
    s = _WS.sub(" ", s)
    s = re.sub(r"\s+([,.!?])", r"\1", s).strip(" ,")
    return s if s[-1:] in ".!?" else s + "."


def _synth_supertonic(item) -> np.ndarray:
    tts, style = _ST
    wav, _ = tts.synthesize(supertonic_text(item["text"]), voice_style=style, lang="fr",
                            speed=1.05 / item["ls"])
    return np.asarray(wav, dtype=np.float64).reshape(-1)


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


def _synth_sherpa(item) -> np.ndarray:
    sr = _SHERPA.sample_rate
    text = _final_stop(css10_text(item["text"], _VCFG["allowed"]))
    parts = []
    gap = np.zeros(int(0.25 * sr))
    for sent in split_sentences(text):
        a = _SHERPA.generate(sent, sid=_VCFG.get("speaker") or 0, speed=1.0 / item["ls"])
        if parts:
            parts.append(gap)
        parts.append(np.asarray(a.samples, dtype=np.float64))
    return np.concatenate(parts) if parts else np.zeros(1)


def _synth(item) -> np.ndarray:
    if _ST is not None:
        return _synth_supertonic(item)
    if _SHERPA is not None:
        return _synth_sherpa(item)
    from piper_tts import SynthesisConfig
    v = _VOICE
    syn = SynthesisConfig(speaker_id=_VCFG.get("speaker"), length_scale=item["ls"],
                          normalize_audio=False)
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
    if _VCFG.get("clean_align"):
        chunks = (_aligned_clean(sent, syn) for sent in v.phonemize(_final_stop(item["text"])))
    else:
        chunks = (ch.audio_float_array for ch in v.synthesize(item["text"], syn))
    for a in chunks:
        if parts:
            parts.append(gap)
        parts.append(np.asarray(a, dtype=np.float64))
    return np.concatenate(parts) if parts else np.zeros(1)


def _aligned_clean(ph: list[str], syn, max_pad: int = 6, max_ph: int = 16,
                   hop: int = 256) -> np.ndarray:
    """For unstable models (gilles-low): the duration predictor sometimes gives the
    BOS/EOS/padding/stress/punctuation symbols (and some phonemes) seconds of babble, esp.
    on short inputs. Using the alignment output, drop BOS/EOS frames, cap every
    non-phoneme symbol to `max_pad` frames and every phoneme to `max_ph` frames (keeping
    head and tail), joined with 5 ms crossfades."""
    v = _VOICE
    # gilles-low has no nasal mark in its map: drop unknown symbols (same as piper does,
    # without one warning per phoneme)
    ids = v.phonemes_to_ids([p for p in ph if p in v.config.phoneme_id_map])
    res = v.phoneme_ids_to_audio(ids, syn, include_alignments=True)
    audio, al = res if isinstance(res, tuple) else (res, None)
    audio = np.asarray(audio, dtype=np.float64)
    if al is None or len(al) != len(ids):
        return audio
    inv = {i: k for k, lst in v.config.phoneme_id_map.items() for i in lst}
    edges = np.concatenate([[0], np.cumsum(al)]).astype(int)
    keep_max = max_pad * hop
    segs = []
    for n, i in enumerate(ids):
        a, b = edges[n], min(edges[n + 1], len(audio))
        sym = inv.get(i, "")
        if b <= a:
            continue
        if sym in ("^", "$"):
            continue
        lim = max_ph * hop if (sym.isalpha() or sym == "ː") else keep_max
        if b - a > lim:
            segs += [(a, a + lim // 2), (b - lim // 2, b)]
        else:
            segs.append((a, b))
    if not segs:
        return audio
    xf = int(0.005 * v.config.sample_rate)
    out = audio[segs[0][0]:segs[0][1]].copy()
    prev_b = segs[0][1]
    for a, b in segs[1:]:
        seg = audio[a:b]
        if len(out) > xf and len(seg) > xf and a != prev_b:
            r = np.linspace(0, 1, xf)
            out[-xf:] = out[-xf:] * (1 - r) + seg[:xf] * r
            seg = seg[xf:]
        out = np.concatenate([out, seg])
        prev_b = b
    return out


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
    key, item, out_dir, bitrate, *name = job
    sr = _sample_rate()
    # isolated sustained hiss (s, ʃ, f...) is dense: 3 dB lower so it is not harsh
    peak = PEAK_DB - 3 if item["mode"] == "sustain" and not item.get("suffix") else PEAK_DB
    x = _postprocess(_synth(item), sr, peak)
    pcm = (np.clip(x, -1, 1) * 32767).astype("<i2").tobytes()
    out = Path(out_dir) / (name[0] if name else f"{key}.mp3")
    tmp = out.with_suffix(".tmp.mp3")
    subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-y", "-f", "s16le",
                    "-ar", str(sr), "-ac", "1", "-i", "-", "-c:a", "libmp3lame", "-b:a", bitrate,
                    "-ar", str(OUT_SR), "-ac", "1", str(tmp)], input=pcm, check=True)
    os.replace(tmp, out)
    rms = float(np.sqrt(np.mean(x ** 2)))
    return key, round(len(x) / sr, 2), rms


# ---------------------------------------------------------------------------
# main
# ---------------------------------------------------------------------------

def migrate_flat_layout(out_dir: Path):
    """Old single-voice layout (<out>/manifest.json + <out>/*.mp3) -> <out>/siwis/."""
    ref = out_dir / REFERENCE_VOICE
    flat = out_dir / "manifest.json"
    if flat.exists():
        ref.mkdir(parents=True, exist_ok=True)
        moved = 0
        for f in out_dir.glob("*.mp3"):
            if not (ref / f.name).exists():
                os.replace(f, ref / f.name)
                moved += 1
        if not (ref / "manifest.json").exists():
            m = load(flat) or {}
            m["voice"] = REFERENCE_VOICE
            (ref / "manifest.json").write_text(json.dumps(m, ensure_ascii=False, indent=1),
                                               encoding="utf-8")
        flat.unlink()
        print(f"migrated flat layout: {moved} clips -> {ref}")
    for f in list(out_dir.glob("*.mp3")) + list(out_dir.glob("*.tmp")):
        f.unlink()  # nothing but voices.json and voice folders at the root


def item_src(it: dict, voice_id: str) -> str:
    src = it["text"] if it["mode"] == "text" else (
        it["mode"] + ":" + " ".join(it["ph"]) + "|" + (it.get("suffix") or ""))
    v = VOICES[voice_id]
    vtag = f"{v['name']}|{v.get('speaker')}" if voice_id != REFERENCE_VOICE else ""
    return hashlib.sha1(f"{src}|{it['ls']}|{RENDER_VERSION}{vtag}".encode()).hexdigest()[:12]


def render_voice(voice_id: str, all_items: dict, args) -> dict:
    vcfg = VOICES[voice_id]
    out_dir = args.out_dir / voice_id
    if voice_id == REFERENCE_VOICE:
        items = {k: dict(it) for k, it in all_items.items()}
    else:  # pronunciation-critical clips: reference voice only (app falls back to siwis)
        items = {k: dict(it) for k, it in all_items.items()
                 if it["kind"] not in REFERENCE_ONLY_KINDS}
    if not vcfg.get("generated"):
        items = {k: it for k, it in items.items() if it["kind"] not in GENERATED_KINDS}
    for it in items.values():
        it["ls"] = round((1.1 if it["kind"] in SLOW_KINDS else 1.0) * vcfg["rate"]
                         * (vcfg.get("word_rate", 1.0) if it["kind"] == "word" else 1.0), 3)
        it["src"] = item_src(it, voice_id)

    out_dir.mkdir(parents=True, exist_ok=True)
    man_path = out_dir / "manifest.json"
    old = (load(man_path) or {}).get("entries", {})
    todo = [k for k, it in items.items()
            if args.force or k not in old or old[k].get("src") != it["src"]
            or not (out_dir / f"{k}.mp3").exists()]
    print(f"[{voice_id}] {len(items)} utterances, {len(todo)} to render, "
          f"{len(items) - len(todo)} up to date", flush=True)
    if args.dry_run:
        if voice_id == args.voices[0]:
            for k in todo:
                print(f"  {k}  [{items[k]['kind']}] {items[k]['text']}")
        return {}

    results, rms_of = {}, {}
    t0 = time.time()

    def checkpoint():
        # Rendu long (Luna : ~13 000 clips) : le manifeste est réécrit en cours de route pour
        # qu'une interruption ne fasse pas tout recommencer.
        ent = dict(old)
        for k, d in results.items():
            it = items[k]
            ent[k] = {"file": f"{k}.mp3", "text": it["text"], "kind": it["kind"], "dur": d,
                      "src": it["src"]}
        tmp = man_path.with_suffix(".tmp")
        tmp.write_text(json.dumps({"version": 1, "voice": voice_id, "model": vcfg["name"],
                                   "fallback": REFERENCE_VOICE, "entries": ent},
                                  ensure_ascii=False, indent=1), encoding="utf-8")
        os.replace(tmp, man_path)

    if todo:
        jobs = [(k, items[k], str(out_dir), args.bitrate) for k in todo]
        with ProcessPoolExecutor(args.jobs, initializer=_init_worker, initargs=(voice_id,)) as ex:
            for i, (k, dur, rms) in enumerate(ex.map(_render, jobs, chunksize=4), 1):
                results[k] = dur
                rms_of[k] = rms
                if i % 250 == 0 or i == len(jobs):
                    print(f"  [{voice_id}] {i}/{len(jobs)}  ({time.time() - t0:.0f}s)", flush=True)
                if i % 500 == 0 and voice_id != REFERENCE_VOICE:
                    checkpoint()
    if voice_id != REFERENCE_VOICE:
        durs = {k: results.get(k, old.get(k, {}).get("dur", 0.0)) for k in items}
        _retry_outliers(voice_id, items, durs, rms_of, out_dir, args)
        results.update({k: d for k, d in durs.items() if k in results or d != old[k]["dur"]})
    wall = time.time() - t0

    entries = {}
    for k, it in sorted(items.items()):
        e = {"file": f"{k}.mp3", "text": it["text"], "kind": it["kind"],
             "dur": results.get(k, old.get(k, {}).get("dur", 0.0)), "src": it["src"]}
        for extra in ("ipa", "example"):
            if it.get(extra):
                e[extra] = it[extra]
        entries[k] = e
    for k, e in old.items():  # e.g. emphasis clips of render_emphasis.py
        if e.get("kind") in PRESERVED_KINDS and k not in entries and (out_dir / e["file"]).exists():
            entries[k] = e
    entries = dict(sorted(entries.items()))
    manifest = {"version": 1, "voice": voice_id, "model": vcfg["name"],
                "fallback": None if voice_id == REFERENCE_VOICE else REFERENCE_VOICE,
                "entries": entries}
    tmp = man_path.with_suffix(".tmp")
    tmp.write_text(json.dumps(manifest, ensure_ascii=False, indent=1), encoding="utf-8")
    os.replace(tmp, man_path)

    if not args.no_prune:
        pruned = 0
        for f in out_dir.glob("*.mp3"):
            if f.stem not in entries:
                f.unlink()
                pruned += 1
        if pruned:
            print(f"  [{voice_id}] pruned {pruned} stale clips")

    counts: dict[str, int] = {}
    for e in entries.values():
        counts[e["kind"]] = counts.get(e["kind"], 0) + 1
    size = sum((out_dir / e["file"]).stat().st_size for e in entries.values()
               if (out_dir / e["file"]).exists())
    total = sum(e["dur"] for e in entries.values())
    silent = [k for k, r in rms_of.items() if r < 0.01]
    too_long = [(k, e["dur"]) for k, e in entries.items() if e["dur"] > 25]
    too_short = [(k, e["dur"]) for k, e in entries.items() if e["dur"] < 0.15]
    print(f"  [{voice_id}] per kind: " + ", ".join(f"{k}={v}" for k, v in sorted(counts.items())))
    print(f"  [{voice_id}] total: {len(entries)} clips, {size / 1e6:.2f} MB, "
          f"{total / 60:.1f} min audio, rendered {len(results)} in {wall:.0f}s", flush=True)
    for label, lst in (("near-silent", silent), ("> 25 s", too_long), ("< 0.15 s", too_short)):
        if lst:
            print(f"  [{voice_id}] WARNING {len(lst)} clips {label}: {lst[:8]}", file=sys.stderr)
    return {"clips": len(entries), "bytes": size, "minutes": total / 60, "wall": wall,
            "rendered": len(results)}


def _retry_outliers(voice_id, items, results, rms_of, out_dir, args, tries: int = 3):
    # `results`: key -> current duration of every clip of this voice (updated in place)
    """VITS duration noise sometimes yields a drawn-out / babbling clip. Re-render the
    clips that are > 2.2x (and > 1.2 s) the reference voice's duration and keep the
    shortest attempt."""
    ref = (load(args.out_dir / REFERENCE_VOICE / "manifest.json") or {}).get("entries", {})
    bad = [k for k, d in results.items() if k in ref and d > 1.2 and d > 2.2 * ref[k]["dur"]]
    if not bad:
        return
    fixed = 0
    with ProcessPoolExecutor(args.jobs, initializer=_init_worker, initargs=(voice_id,)) as ex:
        for attempt in range(tries):
            jobs = [(k, items[k], str(out_dir), args.bitrate, f"{k}.retry.mp3") for k in bad]
            for k, dur, rms in ex.map(_render, jobs):
                tmp = out_dir / f"{k}.retry.mp3"
                if dur < results[k] and rms >= 0.01:
                    os.replace(tmp, out_dir / f"{k}.mp3")
                    results[k], rms_of[k] = dur, rms
                    fixed += 1
                else:
                    tmp.unlink()
            bad = [k for k in bad if results[k] > 2.2 * ref[k]["dur"]]
            if not bad:
                break
    print(f"  [{voice_id}] outlier retries: {fixed} improved, {len(bad)} still > 2.2x reference"
          + (f": {[items[k]['text'][:30] for k in bad[:8]]}" if bad else ""), flush=True)


def write_voices_json(out_dir: Path):
    voices = [{"id": vid, "label": v["label"], "gender": v["gender"], "license": v["license"],
               "engine": {"piper": "piper", "sherpa-vits": "sherpa-onnx"}.get(v["engine"], v["engine"]),
               "reference": vid == REFERENCE_VOICE}
              for vid, v in VOICES.items() if (out_dir / vid / "manifest.json").exists()]
    (out_dir / "voices.json").write_text(json.dumps(voices, ensure_ascii=False, indent=1) + "\n",
                                         encoding="utf-8")
    return voices


def verify(out_dir: Path, voice_ids, n: int, seed: int = 7):
    """Decode a random sample of clips per voice; report RMS and duration outliers."""
    import random
    rnd = random.Random(seed)
    for vid in voice_ids:
        man = load(out_dir / vid / "manifest.json") or {}
        keys = sorted(man.get("entries", {}))
        by_kind: dict[str, list] = {}
        for k in keys:
            by_kind.setdefault(man["entries"][k]["kind"], []).append(k)
        sample = []
        for ks in by_kind.values():  # a few of every kind, rest random
            sample += rnd.sample(ks, min(len(ks), max(2, n // max(len(by_kind), 1))))
        bad, rms_all, durs = [], [], []
        for k in sample:
            raw = subprocess.run(["ffmpeg", "-loglevel", "error", "-i", str(out_dir / vid / f"{k}.mp3"),
                                  "-f", "s16le", "-ac", "1", "-ar", str(OUT_SR), "-"],
                                 capture_output=True, check=True).stdout
            x = np.frombuffer(raw, "<i2").astype(np.float64) / 32768
            rms, dur = float(np.sqrt(np.mean(x ** 2))), len(x) / OUT_SR
            rms_all.append(rms)
            durs.append(dur)
            if rms < 0.01 or dur < 0.15 or dur > 25:
                bad.append((k, man["entries"][k]["kind"], round(rms, 4), round(dur, 2),
                            man["entries"][k]["text"][:40]))
        print(f"[verify {vid}] {len(sample)} clips decoded: RMS min {min(rms_all):.3f} "
              f"median {np.median(rms_all):.3f}, dur {min(durs):.2f}-{max(durs):.2f} s; "
              f"outliers: {bad if bad else 'none'}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--content-dir", type=Path, default=ROOT / "assets/content")
    ap.add_argument("--out-dir", type=Path, default=ROOT / "assets/audio/tts")
    ap.add_argument("--voices", default=",".join(VOICES),
                    help=f"comma-separated voice ids (default all: {','.join(VOICES)})")
    ap.add_argument("--jobs", type=int, default=4)
    ap.add_argument("--bitrate", default=BITRATE, help="MP3 bitrate (default %(default)s)")
    ap.add_argument("--name", default="Kénza", help="value substituted for {name}")
    ap.add_argument("--force", action="store_true", help="re-render everything")
    ap.add_argument("--dry-run", action="store_true", help="only list what would be rendered")
    ap.add_argument("--no-prune", action="store_true", help="keep clips no longer referenced")
    ap.add_argument("--verify", type=int, default=0, metavar="N",
                    help="after rendering, decode ~N clips per voice and check RMS/duration")
    args = ap.parse_args()
    args.voices = [v.strip() for v in args.voices.split(",") if v.strip()]
    unknown = [v for v in args.voices if v not in VOICES]
    if unknown:
        ap.error(f"unknown voice(s) {unknown}; known: {list(VOICES)}")

    items = collect(args.content_dir, args.name)
    if not args.dry_run:
        args.out_dir.mkdir(parents=True, exist_ok=True)
        migrate_flat_layout(args.out_dir)
    t0 = time.time()
    stats = {v: render_voice(v, items, args) for v in args.voices}
    if args.dry_run:
        return
    voices = write_voices_json(args.out_dir)
    print("\nvoice     clips   MB      min audio  rendered  wall")
    for v, s in stats.items():
        print(f"{v:8s} {s['clips']:6d} {s['bytes'] / 1e6:6.2f}  {s['minutes']:8.1f}  "
              f"{s['rendered']:8d}  {s['wall']:5.0f}s")
    print(f"voices.json: {[v['id'] for v in voices]}; total wall {time.time() - t0:.0f}s")
    if args.verify:
        verify(args.out_dir, args.voices, args.verify)


if __name__ == "__main__":
    main()
