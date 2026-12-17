#!/usr/bin/env python3
"""Enveloppes d'amplitude des voix pré-enregistrées (animation de la bouche).

Pour chaque voix de assets/audio/tts/<voix>/, écrit envelopes.json :
{"pas_ms": 40, "e": {"<clé>": "0137…"}} — un chiffre 0..9 par tranche de 40 ms
(RMS normalisée sur le 95e centile de la voix, courbe racine pour que les
consonnes faibles entrouvrent la bouche). Ce n'est pas une analyse phonétique :
la bouche suit le volume, pas les sons.

Usage : python3 tools/audio/build_envelopes.py [--voices siwis,tom] [--jobs 4]
"""
import argparse, json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
import numpy as np

STEP_MS = 40
SR = 8000
ROOT = os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'audio', 'tts')


def rms_frames(path):
    pcm = subprocess.run(['ffmpeg', '-v', 'error', '-i', path, '-ac', '1', '-ar', str(SR), '-f', 's16le', '-'],
                         capture_output=True, check=True).stdout
    x = np.frombuffer(pcm, dtype=np.int16).astype(np.float32) / 32768.0
    n = SR * STEP_MS // 1000
    if len(x) < n:
        return np.zeros(1, dtype=np.float32)
    k = len(x) // n
    return np.sqrt((x[:k * n].reshape(k, n) ** 2).mean(axis=1))


def build_voice(voice, jobs):
    d = os.path.join(ROOT, voice)
    m = json.load(open(os.path.join(d, 'manifest.json')))
    keys = sorted(m['entries'])
    with ThreadPoolExecutor(jobs) as ex:
        frames = dict(zip(keys, ex.map(lambda k: rms_frames(os.path.join(d, m['entries'][k]['file'])), keys)))
    allv = np.concatenate([f for f in frames.values() if f.size])
    ref = float(np.percentile(allv[allv > 1e-3], 95)) if (allv > 1e-3).any() else 1.0
    out = {}
    for k, f in frames.items():
        lv = np.sqrt(np.clip(f / ref, 0, 1))
        out[k] = ''.join(str(min(9, int(v * 9.999))) for v in lv)
    with open(os.path.join(d, 'envelopes.json'), 'w') as fh:
        json.dump({'pas_ms': STEP_MS, 'e': out}, fh, separators=(',', ':'))
    print(voice, len(out), 'clips', os.path.getsize(os.path.join(d, 'envelopes.json')) // 1024, 'Ko', flush=True)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--voices', default='')
    ap.add_argument('--jobs', type=int, default=4)
    a = ap.parse_args()
    voices = a.voices.split(',') if a.voices else sorted(
        v for v in os.listdir(ROOT) if os.path.isfile(os.path.join(ROOT, v, 'manifest.json')))
    for v in voices:
        build_voice(v, a.jobs)


if __name__ == '__main__':
    sys.exit(main())
