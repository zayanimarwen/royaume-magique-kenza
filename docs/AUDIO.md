# Audio — Le Royaume Magique de Kenza

All audio is produced **offline** by the scripts in `tools/audio/` and shipped in
`assets/audio/`. Nothing is downloaded at runtime; no third-party samples are used.

| Folder | Content | Format |
|---|---|---|
| `assets/audio/music/` | 6 theme loops + lullaby + victory jingle (original) | MP3 mono 44.1 kHz 80 kbps, peak ≈ -14 dBFS |
| `assets/audio/sfx/` | 22 sound effects (original) | MP3 mono 44.1 kHz 96 kbps, peak ≈ -6 dBFS |
| `assets/audio/tts/` | pre-rendered speech (Piper) + `manifest.json` | MP3 mono 22.05 kHz 40 kbps, peak -3 dBFS |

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

Voice: Piper `fr_FR-siwis-medium` (female, 22.05 kHz). Run (after content changes):

```bash
/root/pvenv/bin/python tools/audio/render_tts.py            # incremental, 4 processes
/root/pvenv/bin/python tools/audio/render_tts.py --dry-run  # list what would be rendered
```

Collected: `words.json`, `words_sentences.json`, `pseudowords.json` (from `ipa`),
`sentences.json` (text, words, question prompt/choices), `stories.json` (all
human-readable strings), `dialogues.json` (all variants; `{name}` → "Kenza", lines
with other `{vars}` skipped → on-device TTS), `tts_extra.json` (array of strings),
the CV syllable grid (16 consonants × a i o u é ou e; `ci/cé/ce` = /s/, `gi/gé/ge` = /ʒ/
as a reader decodes them) and the phonemes of `curriculum.json` skills.

**Lookup rule (Dart)**:
`normalize(s)` = NFC + trim + collapse whitespace runs to one space.
- text clip: `key = sha1(utf8(normalize(text))).hex.substring(0,16)` → `assets/audio/tts/<key>.mp3`
  (dialogues: substitute `{name}` first). Syllables use their spelling (`"cha"`).
- phoneme clip (pseudo-words via their `ipa`, isolated phonemes via skill `ipa`):
  `key = "ph_" + sha1(utf8("ipa:" + normalize(ipa))).hex.substring(0,16)`
- "son comme dans exemple": `"ph_" + sha1("ipa:" + ipa + "|ex:" + example)[:16]`, example = `examples[0]`.
- `manifest.json` (`{"version":1,"voice":…,"entries":{key:{file,text,kind,dur,…}}}`) lists
  everything; a missing key ⇒ fall back to on-device TTS. Strings are hashed exactly
  (apostrophe `'` ≠ `’`): the Dart side must hash the same content string.

**Phonemes**:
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

Processing: silence trimmed to ~80 ms each side, peak -3 dBFS, 5 ms edge fades;
`length_scale` 1.1 for words, syllables, pseudo-words and phonemes, 1.0 otherwise.
Bump `RENDER_VERSION` in the script to force a full re-render after processing changes.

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
- **Speech**: Piper TTS (MIT license) with the voice model `fr_FR-siwis-medium`, trained
  on the SIWIS dataset (CC-BY 4.0). Attribution **required** (credits screen):

  > SIWIS French Speech Synthesis Database, Yamagishi et al., University of Edinburgh, CC-BY 4.0

## 6. Limitations

- The voice is synthetic: prosody of long story pages and questions is acceptable but
  not expressive; names and rare words may be mispronounced.
- **Every phoneme, syllable and pseudo-word clip must be validated by ear by a human**
  (parent) before being trusted for teaching; the scripts only check levels, durations
  and spectra, not pronunciation. Glides (j, w), gn and x are the least reliable.
- Stops are deliberately not isolated (see above).
- Music was checked by analysis only (spectrograms, levels, seams), not by listening.
