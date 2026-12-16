# Audio — Le Royaume Magique de Kenza

All audio is produced **offline** by the scripts in `tools/audio/` and shipped in
`assets/audio/`. Nothing is downloaded at runtime; no third-party samples are used.

| Folder | Content | Format |
|---|---|---|
| `assets/audio/music/` | 6 theme loops + lullaby + victory jingle (original) | MP3 mono 44.1 kHz 80 kbps, peak ≈ -14 dBFS |
| `assets/audio/sfx/` | 22 sound effects (original) | MP3 mono 44.1 kHz 96 kbps, peak ≈ -6 dBFS |
| `assets/audio/tts/` | pre-rendered speech, 6 voices: `voices.json` + `<voice>/manifest.json` + `<voice>/<key>.mp3` | MP3 mono 22.05 kHz 32 kbps, peak -3 dBFS |

## 1. Music (`tools/audio/make_music.py`)

| File | Theme | Character | Length |
|---|---|---|---|
| `princess.mp3` | princesse | 3/4 waltz, celesta melody doubled by harp, harp bass + chords | 48.0 s (32 bars) |
| `unicorn.mp3` | licorne | slow dreamy pad + bell melody, twinkling bell arpeggios | 54.9 s (16 bars) |
| `forest.mp3` | forêt | flute-like melody, soft pizzicato bass and off-beat chords | 62.6 s (24 bars) |
| `mermaid.mp3` | sirène | rolling FM "water drop" triplet arpeggios, bell melody, low pad | 50.5 s (16 bars) |
| `snow.mp3` | neige | music box waltz (melody + broken chords) | 55.4 s (32 bars) |
| `candy.mp3` | bonbons | playful bouncy marimba | 51.4 s (24 bars) |
| `lullaby.mp3` | pause / coucher | 60 bpm, pad + celesta + gentle harp arpeggio, darker low-pass | 48.0 s (16 bars) |
| `victory.mp3` | victoire | 4 s rising arpeggio + major chord + sparkles (not a loop) | 4.0 s |

How it is made: a small seeded rule-based composer (chord progression per section,
melody = chord tones on strong beats + stepwise motion, A/B phrase form with repeated
bars) → additive / FM instruments with ADSR (`synth_lib.py`) → 45 Hz high-pass, 5–7 kHz
low-pass (no harsh highs) → convolution reverb with a generated exponential-decay noise IR.

**Seamless loop**: every theme is a whole number of bars and ends on V/V7 (resolves into
bar 1). The render runs past the loop end (note releases + reverb tail); everything past
the end is **added back onto the head**, so the loop has no fade and no gap. LAME writes a
gapless header (encoder delay/padding) honoured by ffmpeg, ExoPlayer and AVFoundation:
decoded length equals the loop length exactly. In Flutter use
`LoopMode.one` (just_audio) or `ReleaseMode.loop` (audioplayers); if a platform plays the
MP3 padding, a ~25 ms gap may be heard — then convert to OGG/M4A with the same script.

Total music size ≈ 3.7 MB.

## 2. Sound effects (`tools/audio/make_sfx.py`)

| File | Description | Dur. |
|---|---|---|
| `tap` | soft wooden blip | 0.12 s |
| `pop` | bubble pop (rising sine) | 0.18 s |
| `success` | bright 2-note chime G5→C6 | 1.1 s |
| `great_success` | 6-note bell arpeggio + sparkles | 1.9 s |
| `soft_retry` | gentle rounded "boo-oop?" with slight upward inflection — never a buzzer | 0.42 s |
| `star` | twinkle | 1.3 s |
| `chest_open` | soft creak + lid + magical chord & sparkles | 2.0 s |
| `page_turn` | paper swish | 0.4 s |
| `whoosh` | air sweep | 0.7 s |
| `splash` | water splash + bubbles (fishing) | 0.7 s |
| `train_chug` / `train_whistle` | soft chugs / 3-note toy whistle | 1.1 / 1.3 s |
| `coin` | two-note coin | 0.58 s |
| `apple_drop` | falling whistle + soft thud | 0.55 s |
| `magic_wand` | rising sparkle sweep | 1.6 s |
| `unlock` | two clicks + bell | 1.0 s |
| `card_flip` | short flick | 0.14 s |
| `dragon_munch` | three cute "nom" bites | 0.79 s |
| `step` | soft wooden step | 0.2 s |
| `snap` | piece placed | 0.16 s |
| `trophy` | short brass fanfare + bell | 2.0 s |
| `castle_restore` | rising magical shimmer (pad swell + bell ladder) | 2.5 s |

Every effect: 6 ms fade-in, 10 ms fade-out (longer if still ringing), 40 Hz high-pass,
peak -6 dBFS. Total ≈ 0.3 MB.

## 3. Speech (`tools/audio/render_tts.py`)

Six selectable French voices, all rendered offline. Run (after content changes):

```bash
/root/pvenv/bin/python tools/audio/render_tts.py                       # all voices, incremental, 4 processes
/root/pvenv/bin/python tools/audio/render_tts.py --voices siwis,pierre  # only some voices
/root/pvenv/bin/python tools/audio/render_tts.py --dry-run              # list what would be rendered
/root/pvenv/bin/python tools/audio/render_tts.py --verify 60            # + decode ~60 clips/voice, check RMS/durations
```
Options: `--jobs 4`, `--bitrate 32k`, `--force`, `--no-prune`, `--name Kénza` (value of `{name}`).
Models are read from `/root/piper` (env `PIPER_DIR`).

### 3.1 Voices

| id | label | engine / model | gender | license | pack size |
|---|---|---|---|---|---|
| `siwis` (**reference**) | Siwis (voix féminine) | Piper `fr_FR-siwis-medium` | f | CC-BY 4.0 (SIWIS, Univ. Edinburgh) | 14.6 MB / 2703 clips |
| `jessica` | Jessica (voix féminine) | Piper `fr_FR-upmc-medium`, speaker 0 | f | CC-BY-SA 4.0 (UPMC / MaryTTS) | 13.3 MB / 2317 |
| `css10` | CSS10 (voix masculine, lecteur LibriVox) | Coqui VITS `fr/css10` via sherpa-onnx (characters) | m | public domain (CSS10 / LibriVox) | 13.5 MB / 2317 |
| `pierre` | Pierre (voix masculine) | Piper `fr_FR-upmc-medium`, speaker 1 | m | CC-BY-SA 4.0 (UPMC / MaryTTS) | 13.6 MB / 2317 |
| `gilles` | Gilles (voix masculine) | Piper `fr_FR-gilles-low` (16 kHz) | m | CC0 | 14.2 MB / 2317 |
| `tom` | Tom (voix masculine) | Piper `fr_FR-tom-medium` (44.1 kHz) | m | **AGPLv3** | 13.3 MB / 2317 |

Notes:
- **css10 is a male voice.** The CSS10 French corpus is read by a single male LibriVox
  reader (measured median F0 ≈ 96 Hz, vs 190 Hz for siwis); it is labelled "voix
  masculine" in `voices.json`. `fr_FR-gilles-low` is trained on the same corpus (Kaggle
  "French Single Speaker Speech Dataset" = CSS10 fr), so css10 and gilles are the same
  reader through two different models.
- **tom (AGPLv3)**: fine for private family use, **problematic for public distribution**
  (AGPL obligations may extend to the app bundle). Drop `tom` from `--voices` and from
  the shipped assets before any store release.
- **gilles** (Piper "low") is the weakest model: its phoneme map has no nasal mark (`̃`),
  so nasal vowels come out oral (« bonbon » ≈ « bobo »); and its duration predictor is
  unstable on short inputs (seconds of babble around a single word). The script adds a
  final "." to bare words and uses the model's alignment output to drop BOS/EOS frames
  and cap every symbol's duration (`_aligned_clean`). Isolated words remain ~1.5× longer
  than siwis. Not recommended as a default voice.
- `rate` per voice (multiplies `length_scale`) evens out speaking speeds: jessica 0.9,
  tom 0.85, gilles 0.9 (× 0.75 for words), others 1.0.

### 3.2 Layout and reference-voice rule

```
assets/audio/tts/voices.json                 [{id,label,gender,license,engine,reference}] (order above)
assets/audio/tts/<voice_id>/manifest.json    {"version":1,"voice":id,"model":…,"fallback":"siwis"|null,
                                              "entries":{key:{file,text,kind,dur,src,[ipa],[example]}}}
assets/audio/tts/<voice_id>/<key>.mp3
```
Nothing else lives in the `tts/` root (an old flat layout is migrated into `siwis/`).
Keys are identical in every voice: same text → same key.

**Pour les sons, syllabes et pseudo-mots, la voix de référence Siwis est toujours
utilisée afin de garantir une prononciation contrôlée.** Clips of kind `phoneme`,
`pseudo` and `syllable` are rendered only in `siwis/` (exact phoneme-input control) and
are *omitted* from every other voice's manifest. Words, sentences, stories, dialogues and
extras exist in every voice.

**Lookup rule (Dart)** — for the selected voice `v`:
1. compute `key` (below);
2. if `v/manifest.json` has `key` → `assets/audio/tts/<v>/<key>.mp3`;
3. else if `siwis/manifest.json` has `key` → `assets/audio/tts/siwis/<key>.mp3`;
4. else on-device TTS.

Keys: `normalize(s)` = NFC + trim + collapse whitespace runs to one space; apply
`speakForm` first ("Kenza" → "Kénza", same table as `PRONUNCIATIONS` in the script).
- text clip: `key = sha1(utf8(normalize(text))).hex.substring(0,16)`
  (dialogues: substitute `{name}` first). Syllables use their spelling (`"cha"`).
- phoneme clip (pseudo-words via their `ipa`, isolated phonemes via skill `ipa`):
  `key = "ph_" + sha1(utf8("ipa:" + normalize(ipa))).hex.substring(0,16)`
- "son comme dans exemple": `"ph_" + sha1("ipa:" + ipa + "|ex:" + example)[:16]`, example = `examples[0]`.
- Strings are hashed exactly (apostrophe `'` ≠ `’`): the Dart side must hash the same content string.

### 3.3 Collected content

`words.json`, `words_sentences.json` (`text`), `pseudowords.json` (from `ipa`),
`sentences.json` (`text`, `words`, `question.prompt` / `choices`), `stories.json`
(`title`, `pages[].text`, `questions[].prompt` / `choices`, `events[]`,
`instructions[].prompt` — not ids, scenes, character names/roles or `steps`),
`dialogues.json` (`{context: [lines]}`; `{name}` → "Kénza", lines with other `{vars}`
skipped → on-device TTS), `tts_extra.json` (optional array of strings), the CV syllable
grid (16 consonants × a i o u é ou e; `ci/cé/ce` = /s/, `gi/gé/ge` = /ʒ/ as a reader
decodes them) and the phonemes of `curriculum.json` skills.

### 3.4 Phonemes (reference voice only)

- vowels / nasal vowels: sustained via phoneme input (`aːː`).
- continuant consonants (f s ch v j z l r m n gn): sustained ≈ 0.6 s. With `fːː` this VITS
  model appends a vowel ("feu"), so the script synthesizes `ffff`, cuts exactly the
  consonant frames using the model's alignment output, and stretches them with a phase
  vocoder (needs `onnx` in the venv; otherwise falls back to `fːː`). Level -6 dBFS.
- **stops (p t b d k g), x (/ks/) and glides (j, w) are never rendered isolated**: an
  isolated stop is a click or turns into "peu/teu", which teaches a wrong sound. Their
  phoneme clip is the syllable C+a (`pa`, `ka`, `ksa`, `ja`; `wi` for w) and the example
  clip says "pa, comme dans papa".
- How phoneme input works in piper-tts 1.9: `voice.phonemes_to_ids(list_of_ipa_symbols)`
  then `voice.phoneme_ids_to_audio(ids, SynthesisConfig(length_scale=…))`
  (text with `[[ … ]]` blocks is also accepted by `synthesize`). IPA is converted to
  espeak-ng conventions (NFD, `r`→`ʁ`, `g`→`ɡ`, stress `ˈ` before the last vowel).

### 3.5 css10 text handling

The Coqui model reads characters (no phonemizer). `tokens.txt` contains a–z, all French
accented letters (é è ê ë à â ç ô ö î ï ù û ü ÿ œ æ) and `! ' ( ) , - . : ; ?` and space;
it is case-insensitive. Missing: digits, `’`, `« »`, `"`, `…`, dashes. The script
therefore lower-cases, maps `’`→`'`, `…`→`.`, `; :` and dashes → `,`, hyphens → space
(as Coqui's `multilingual_cleaners` did in training), drops quotes, spells digits in
French (`fr_number`), reduces any other unknown letter to its base letter, appends a
final "." to bare words (otherwise they are drawn out ~1 s), and splits texts into
sentences joined with 0.25 s gaps.

### 3.6 Processing

Same for every voice: model output (16 / 22.05 / 44.1 kHz) → silence trimmed to ~80 ms
each side, peak -3 dBFS, 5 ms edge fades → MP3 mono 22.05 kHz 32 kbps (ffmpeg resamples).
`length_scale` 1.1 for words, syllables, pseudo-words and phonemes, 1.0 otherwise (× voice
`rate`). Bump `RENDER_VERSION` to force a full re-render after processing changes.

### 3.7 Adding a voice

1. Put the model under `/root/piper/` (Piper: `.onnx` + `.onnx.json`; sherpa-onnx VITS:
   `model.onnx` + `tokens.txt`).
2. Add an entry to `VOICES` in `render_tts.py` (order = order in `voices.json`):
   `engine` (`piper` | `sherpa-vits`), `model`, `speaker` (multi-speaker id or `None`),
   `rate`, `name`, `label`, `gender`, `license`; for unstable Piper models
   `clean_align: True`.
3. `render_tts.py --voices <id> --verify 60`, listen to a sample, check its license,
   add its attribution below and declare the new folder in `pubspec.yaml` assets.

### 3.8 Last full render (2026-12-16, 4 cores, `--jobs 4`)

| voice | clips | MB | audio | wall |
|---|---|---|---|---|
| siwis | 2703 (dialogue 264, phoneme 86, pseudo 188, sentence 806, story 413, syllable 112, word 834) | 14.6 | 55.5 min | 139 s |
| jessica | 2317 (dialogue, sentence, story, word) | 13.3 | 50.7 min | 118 s |
| css10 | 2317 | 13.5 | 51.4 min | 133 s |
| pierre | 2317 | 13.6 | 51.9 min | 108 s |
| gilles | 2317 | 14.2 | 54.3 min | 126 s |
| tom | 2317 | 13.3 | 50.8 min | 181 s |

Total ≈ 82 MB, 5.2 h of audio, ≈ 13.5 min wall. Checks: every clip RMS ≥ 0.01 (no
silent clip), durations 0.24–8.4 s (none < 0.15 s or > 25 s). For non-reference voices,
clips longer than 2.2× the siwis clip (and > 1.2 s) are re-rendered up to 3 times
and the shortest kept (VITS duration noise); still long after that: css10 19 short words
(« or », « âne », « un »… ≈ 1.2–1.5 s, drawn out), gilles 2.

### 3.9 Sons étirés (`tools/audio/render_emphasis.py`, reference voice only)

When an exercise is about a sound (« on entend [u] dans… »), Luna says the word with that
sound stretched — the classroom *étirement*: « pouuuule », « chhhhat », « lunnne ».
One clip per (word, sound skill): every word of `words.json` / `words_sentences.json` ×
every `gpc` / `rule` skill with a non-empty `ipa` reached by its `gpcs` (token → unit →
`skill`; silent units and skills without `ipa` skipped). Siwis only (like phonemes).

```bash
/root/pvenv/bin/python tools/audio/render_emphasis.py              # incremental, 4 processes, prints 30-clip analysis
/root/pvenv/bin/python tools/audio/render_emphasis.py --only chat,poule --force
/root/pvenv/bin/python tools/audio/render_emphasis.py --examples /some/dir   # + explicitly named samples
```
Run it **after** `render_tts.py` (it merges into `siwis/manifest.json`, which must exist).

**Lookup rule (Dart)** — always `siwis/`, whatever the selected voice:
```
key  = "em_" + sha1(utf8("emph:" + skillId + ":" + normalize(speakForm(wordText)))).hex.substring(0,16)
file = assets/audio/tts/siwis/<key>.mp3   if siwis/manifest.json has key
       else fall back to the plain word clip (text rule), then on-device TTS
```
e.g. `skillId = "gpc.ou"`, `wordText = "poule"`. Manifest entry:
`{"file","text": word,"kind":"emphasis","skill": skillId,"dur","src","mode", "stretch"|"syllable"}`
(`mode` = `stretch` with the stretched segment lengths in s, or `syllable`).
`render_tts.py` keeps the `kind: "emphasis"` entries of the old manifest when it rewrites
it (`PRESERVED_KINDS`), so its pruner never deletes these files; stale ones (word or skill
removed from the content) are removed by `render_emphasis.py` itself.

**How the sound is stretched (continuants: vowels, nasal vowels, f v s z ch j l r m n gn,
ill /j/, w, oi /wa/, oin /wɛ̃/, ien /jɛ̃/)**
- Word phonemes from Piper's espeak-ng phonemizer (`PiperVoice.phonemize`, French), grouped
  into units (base + nasal mark); the skill's `ipa` is matched through a small equivalence
  table (o = o|ɔ, eu = ø|œ, è/ai/ei = ɛ|e, in/ain = ɛ̃|œ̃, un = œ̃|ɛ̃, an/en = ɑ̃, r = ʁ, oi = wa|wɑ,
  fallbacks e.g. i → j in « chien », gn → nj). **All occurrences** are stretched (« maman »
  for m: both m).
- Real per-phoneme duration control: the VITS graph is patched in memory — the duration
  predictor output `w` (frames per phoneme id, the tensor feeding `/Ceil`) becomes
  `w × dur_scale + dur_add` (two new inputs), `w` and the alignment are exposed. Pass 1 =
  natural timing; pass 2 replays exactly those durations with the target phoneme id set to
  0.45 s (consonant) / 0.50 s (vowel) / 0.55 s (nasal vowel); for oi/oin/ien the glide ×1.6
  and the vowel the rest of 0.60 s. The model itself generates the long sound (no time
  stretching), the rest of the word stays natural. Only the phoneme id is lengthened, not
  its `_` pad nor the nasal mark: a stretched pad gives a closure silence before a stop
  (« pa…[silence]pa ») or a vowel after v/z.
- Quiet stretched segments (f, final ʁ) are raised to ≥ 45 % (consonant) / 70 % (vowel)
  of the rest of the word's RMS (max +12 dB).
- **Epenthetic-vowel check** on every stretched consonant (last third of the segment):
  f s ch — energy < 600 Hz ≤ 20 % and > 2.5 kHz ≥ 30 %; z j — < 600 Hz ≤ 50 % and > 2.5 kHz
  ≥ 30 %; every consonant — log-spectrum drift (last vs first third) ≤ 2.5; no dropout
  < -20 dB inside a segment. Flagged clips are re-rendered (with a final `.` phoneme, which
  fixes the vowel-like final z of « roses », then a new noise draw), best kept.

**Stops (p b t d c/k/qu g/gu) and x /ks/ are never stretched** (a held stop is silence or
« peu »). Fallback clip: « *written syllable*… *word* », e.g. « pa… papa », « bal… ballon »,
« ta… table », « xi… taxi »: the written syllable (`gpcs` `/` split) holding the first
unit of the skill, read from its units' `ipa` (silent units dropped, ə added if it has no
vowel: « ble » → /blə/), 0.35 s pause, then the word.

**Last run (2026-12-16, 4 cores)**: 3518 (word, skill) pairs → **3509 clips** (2810
stretched, 699 syllable + word), **18.7 MB**, 71 min of audio, 233 s wall (≈ 0.07 s/clip).
Stretched segments 0.45–0.72 s (median 0.50); after retries 1 clip slightly flagged
(« pyjama » j, voiced-ish /ʒ/); no near-silent clip. 9 pairs skipped because espeak's
pronunciation of the word does not contain the sound: « ananas », « nounours » (final s
not pronounced by espeak), « samedi », « doucement » (schwa elided), « dos », « wok »,
« pull » (read as English), « bonhomme » (/bɔnɔm/, no nasal), « pays » (/pɛi/) → the app
falls back to the plain word clip.
`render_tts.py`'s siwis summary now includes these clips (≈ 33 MB for siwis).

## 4. Reproduce / verify

```bash
/root/pvenv/bin/pip install numpy scipy matplotlib onnx   # once
cd tools/audio
/root/pvenv/bin/python make_music.py                      # -> assets/audio/music
/root/pvenv/bin/python make_sfx.py                        # -> assets/audio/sfx
/root/pvenv/bin/python analyze_audio.py ../../assets/audio/music --loop
/root/pvenv/bin/python analyze_audio.py ../../assets/audio/sfx
```
Outputs are deterministic (fixed seeds). `analyze_audio.py` prints peak/RMS, clipping,
DC offset, start/end level, energy above 8 kHz and loop-seam continuity, and writes
spectrogram PNGs to `/tmp/audio_preview`. Last check: no clipping, |DC| < 3e-5, music
peaks -14.4 dBFS, seam jump below the 99th-percentile sample delta on every loop.

## 5. Licenses & attribution

- **Music and sound effects**: original works generated by this project's scripts
  (`tools/audio/`); no samples or third-party recordings. Same license as the project.
- **Speech**: Piper TTS (MIT) and sherpa-onnx (Apache-2.0) as engines; voice models and
  their training data (attribution **required** on the credits screen for the shipped voices):

  > Voix « Siwis » : SIWIS French Speech Synthesis Database, Yamagishi et al., University of Edinburgh, CC-BY 4.0 — modèle Piper fr_FR-siwis-medium.
  >
  > Voix « Jessica » et « Pierre » : UPMC Pierre / Jessica corpus (MaryTTS, Université Pierre et Marie Curie), CC-BY-SA 4.0 — modèle Piper fr_FR-upmc-medium.
  >
  > Voix « CSS10 » : CSS10 French (Park & Mulc, 2019), enregistrements LibriVox du domaine public — modèle Coqui TTS VITS tts_models/fr/css10/vits (exporté pour sherpa-onnx).
  >
  > Voix « Gilles » : French Single Speaker Speech Dataset (CSS10 fr, LibriVox), CC0 — modèle Piper fr_FR-gilles-low.
  >
  > Voix « Tom » : modèle Piper fr_FR-tom-medium, Tjiho (https://git.bksp.space/Tjiho/French-tts-model-piper), AGPLv3.

  CC-BY-SA (jessica, pierre): the generated clips are arguably derivative of the
  dataset; ship them under CC-BY-SA 4.0 with attribution. AGPLv3 (tom): private family
  use only; remove before public distribution. Check the Coqui model-zoo license entry of
  the css10 weights before a public release (the recordings themselves are public domain).

## 6. Limitations

- The voices are synthetic: prosody of long story pages and questions is acceptable but
  not expressive; names and rare words may be mispronounced.
- **Every phoneme, syllable and pseudo-word clip must be validated by ear by a human**
  (parent) before being trusted for teaching; the scripts only check levels, durations
  and spectra, not pronunciation. Glides (j, w), gn and x are the least reliable.
- Only siwis is used for phonemes / syllables / pseudo-words; the other voices were not
  validated by ear (no listening was possible when they were rendered). gilles has no
  nasal vowels; css10 has no phonemizer (letters → sound learned from data), so rare
  words, liaisons and names are less reliable than with the Piper voices.
- Stops are deliberately not isolated (see above).
- Sons étirés (§3.9) are checked by analysis only (segment length, level, frication /
  low-band energy, spectral drift), not by ear: listen to a sample before relying on them.
  They inherit espeak's reading of the word (a wrong word pronunciation is also wrong
  stretched; 9 pairs could not be produced).
- Music was checked by analysis only (spectrograms, levels, seams), not by listening.
