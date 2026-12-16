#!/usr/bin/env python3
"""Synthesize the sound effects of Le Royaume Magique de Kenza (all original).

Each effect is built from sines / FM partials / filtered noise with simple
envelopes (see synth_lib.py), gets a 6 ms fade-in and 10 ms fade-out, is peak
normalized to -6 dBFS and exported as MP3 mono 44.1 kHz 96 kbps.

    /root/pvenv/bin/python tools/audio/make_sfx.py [--out assets/audio/sfx]
        [--wav-dir /tmp/audio_wav/sfx] [--only tap,pop]
Deterministic (fixed seeds).
"""

from __future__ import annotations

import argparse
from pathlib import Path

import numpy as np

import synth_lib as S

SR = S.SR
PEAK_DB = -6.0
BITRATE = "96k"
mh = S.midi_to_hz


def buf(seconds):
    return np.zeros(int(seconds * SR))


def put(b, x, at):
    i = int(at * SR)
    j = min(len(b), i + len(x))
    b[i:j] += x[: j - i]
    return b


def env_exp(n, tau, attack=0.002):
    t = S.t_axis(n)
    return np.minimum(t / attack, 1.0) * np.exp(-t / tau)


def tone_glide(f0, f1, seconds, tau, harmonics=((1, 1.0),), attack=0.003):
    n = int(seconds * SR)
    f = np.geomspace(f0, f1, n)
    ph = 2 * np.pi * np.cumsum(f) / SR
    x = sum(a * np.sin(k * ph) for k, a in harmonics)
    return x * env_exp(n, tau, attack)


def noise(seconds, seed):
    return S.rng(seed).standard_normal(int(seconds * SR))


def sparkle(seconds, seed, density=25, lo=84, hi=103, vel=0.25, rising=False):
    """Random high bell pings (pentatonic), optionally rising in pitch."""
    r = S.rng(seed)
    b = buf(seconds + 1.5)
    penta = [0, 2, 4, 7, 9]
    n = int(seconds * density)
    for k in range(n):
        t = r.uniform(0, seconds) if not rising else seconds * k / n
        frac = t / seconds
        if rising:
            m = lo + (hi - lo) * frac + r.uniform(-2, 2)
        else:
            m = r.uniform(lo, hi)
        m = 12 * (int(m) // 12) + min(penta, key=lambda p: abs(p - int(m) % 12))
        put(b, S.celesta(mh(m), 0.05, vel * r.uniform(0.5, 1.0)), t)
    return b


# --------------------------------------------------------------------------
# effects
# --------------------------------------------------------------------------

def sfx_tap():
    x = tone_glide(1100, 750, 0.12, 0.025, ((1, 1), (2, 0.15)))
    click = S.bandpass(noise(0.12, 1), 2000, 5000) * env_exp(int(0.12 * SR), 0.003) * 0.3
    return x + click


def sfx_pop():
    n = int(0.18 * SR)
    t = S.t_axis(n)
    f = 380 + 1300 * (1 - np.exp(-t / 0.03))
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * env_exp(n, 0.035, 0.002)
    return x


def sfx_success():
    b = buf(1.1)
    put(b, S.bell(mh(79), 0.1, 0.8), 0.0)      # G5
    put(b, S.bell(mh(84), 0.3, 1.0), 0.13)     # C6
    put(b, S.celesta(mh(96), 0.2, 0.2), 0.13)
    return b


def sfx_great_success():
    b = buf(1.9)
    for k, m in enumerate([72, 76, 79, 84, 88, 91]):
        put(b, S.bell(mh(m), 0.1, 0.55 + 0.07 * k), k * 0.065)
    put(b, S.celesta(mh(96), 0.4, 0.4), 0.42)
    b += 0.7 * sparkle(1.0, 3, density=30, lo=88, hi=103)[: len(b)] * np.r_[np.zeros(int(0.35 * SR)), np.ones(len(b) - int(0.35 * SR))]
    return b


def sfx_soft_retry():
    # gentle, rounded "boo-oop?" with a slight upward (questioning) inflection
    n = int(0.42 * SR)
    t = S.t_axis(n)
    f = 300 * (1 + 0.12 * np.clip((t - 0.12) / 0.15, 0, 1))
    ph = 2 * np.pi * np.cumsum(f) / SR
    x = np.sin(ph) + 0.25 * np.sin(2 * ph) + 0.05 * np.sin(3 * ph)
    e = S.adsr(n, 0.02, 0.15, 0.6, 0.12, 0.28)
    return S.lowpass(x * e, 2500)


def sfx_star():
    b = sparkle(0.6, 7, density=22, lo=91, hi=105, vel=0.35)
    put(b, S.celesta(mh(96), 0.2, 0.5), 0.0)
    return b[: int(1.3 * SR)]


def sfx_chest_open():
    b = buf(2.0)
    # soft wooden creak: jittery low pulse train through a resonant band
    n = int(0.45 * SR)
    t = S.t_axis(n)
    f = 70 + 30 * np.sin(2 * np.pi * 1.3 * t) + 8 * S.rng(4).standard_normal(n).cumsum() / np.sqrt(n)
    ph = np.cumsum(f) / SR
    pulse = (np.mod(ph, 1.0) < 0.08).astype(float)
    creak = S.bandpass(pulse, 500, 1800) * np.sin(np.pi * t / t[-1]) * 0.6
    put(b, creak, 0.0)
    put(b, S.lowpass(noise(0.08, 5), 400) * env_exp(int(0.08 * SR), 0.02) * 0.5, 0.42)  # lid thump
    for k, m in enumerate([67, 72, 76, 79, 84]):
        put(b, S.bell(mh(m), 0.2, 0.45), 0.5 + k * 0.07)
    b += sparkle(1.0, 6, density=20, lo=86, hi=100, vel=0.2)[: len(b)] * (S.t_axis(len(b)) > 0.6)
    return b


def sfx_page_turn():
    n = int(0.45 * SR)
    t = S.t_axis(n)
    e = np.sin(np.pi * np.clip(t / 0.4, 0, 1)) ** 2 * (1 + 0.6 * np.sin(2 * np.pi * 18 * t) ** 2)
    x = S.sweep_bandpass(noise(0.45, 8), 1500, 4500, q=1.5) * e
    return S.lowpass(x, 7000)


def sfx_whoosh():
    n = int(0.7 * SR)
    t = S.t_axis(n)
    curve = 300 + 1700 * np.sin(np.pi * t / t[-1]) ** 2
    e = np.sin(np.pi * t / t[-1]) ** 2
    return S.lowpass(S.sweep_bandpass(noise(0.7, 9), 0, 0, q=2.0, curve=curve) * e, 5000)


def sfx_splash():
    b = buf(1.0)
    n = int(0.6 * SR)
    burst = S.lowpass(noise(0.6, 10), 3500) * env_exp(n, 0.12, 0.004)
    put(b, burst, 0.0)
    r = S.rng(11)
    for k in range(7):
        n2 = int(0.09 * SR)
        tt = S.t_axis(n2)
        f0 = r.uniform(500, 1100)
        f = f0 * (1 + 1.2 * (1 - np.exp(-tt / 0.02)))
        bub = np.sin(2 * np.pi * np.cumsum(f) / SR) * env_exp(n2, 0.02)
        put(b, bub * r.uniform(0.15, 0.35), 0.12 + r.uniform(0, 0.5))
    return b


def sfx_train_chug():
    b = buf(1.25)
    for k in range(5):
        n = int(0.2 * SR)
        x = S.bandpass(noise(0.2, 20 + k), 150, 900) * env_exp(n, 0.05, 0.008)
        x += 0.4 * S.lowpass(noise(0.2, 40 + k), 250) * env_exp(n, 0.04)
        put(b, x * (1.0 if k % 2 == 0 else 0.7), k * 0.23)
    return S.lowpass(b, 3500)


def sfx_train_whistle():
    n = int(1.3 * SR)
    t = S.t_axis(n)
    x = np.zeros(n)
    vib = 1 + 0.004 * np.sin(2 * np.pi * 5.5 * t)
    for f, a in ((587.3, 1.0), (740.0, 0.8), (880.0, 0.55)):
        ph = 2 * np.pi * np.cumsum(f * vib) / SR
        x += a * (np.sin(ph) + 0.12 * np.sin(2 * ph))
    x += 0.25 * S.bandpass(noise(1.3, 30), 500, 2500)
    e = S.adsr(n, 0.12, 0.3, 0.85, 0.2, 1.05)
    return S.lowpass(x * e, 4000)


def sfx_coin():
    b = buf(0.6)
    h = ((1, 1.0), (2, 0.2), (3, 0.08))
    put(b, tone_glide(mh(83), mh(83), 0.08, 1.0, h), 0.0)
    put(b, tone_glide(mh(88), mh(88), 0.5, 0.18, h), 0.07)
    return b


def sfx_apple_drop():
    b = buf(0.65)
    put(b, tone_glide(1400, 600, 0.25, 0.5, ((1, 0.25),), attack=0.03) *
        np.linspace(1, 0.3, int(0.25 * SR)), 0.0)
    thud = tone_glide(160, 70, 0.3, 0.07, ((1, 1), (2, 0.3)))
    thud += 0.3 * S.lowpass(noise(0.3, 12), 600) * env_exp(int(0.3 * SR), 0.03)
    put(b, thud, 0.24)
    return b


def sfx_magic_wand():
    b = sparkle(1.0, 13, density=40, lo=79, hi=103, vel=0.3, rising=True)
    n = int(1.0 * SR)
    t = S.t_axis(n)
    shimmer = S.sweep_bandpass(noise(1.0, 14), 2000, 6000, q=6) * np.sin(np.pi * t / t[-1]) * 0.2
    put(b, shimmer, 0.0)
    return b[: int(1.6 * SR)]


def sfx_unlock():
    b = buf(1.0)
    for k, at in enumerate((0.0, 0.11)):
        n = int(0.06 * SR)
        click = S.bandpass(noise(0.06, 15 + k), 1500, 4500) * env_exp(n, 0.006)
        click += 0.5 * tone_glide(2600 - 600 * k, 2400 - 600 * k, 0.06, 0.015)
        put(b, click * 0.7, at)
    put(b, S.bell(mh(84), 0.2, 0.5), 0.2)
    put(b, S.bell(mh(91), 0.2, 0.35), 0.28)
    return b


def sfx_card_flip():
    n = int(0.22 * SR)
    t = S.t_axis(n)
    e = np.exp(-((t - 0.05) / 0.03) ** 2)
    x = S.sweep_bandpass(noise(0.22, 16), 900, 3500, q=1.2) * e
    x += 0.3 * S.bandpass(noise(0.22, 17), 2000, 6000) * env_exp(n, 0.004) * (t > 0.09)
    return S.lowpass(x, 6000)


def sfx_dragon_munch():
    b = buf(1.0)
    for k, at in enumerate((0.0, 0.28, 0.56)):
        n = int(0.22 * SR)
        t = S.t_axis(n)
        f = 210 - 60 * t / t[-1] + 15 * k
        ph = 2 * np.pi * np.cumsum(f) / SR
        voice = (np.sin(ph) + 0.4 * np.sin(2 * ph) + 0.15 * np.sin(3 * ph))
        voice *= np.sin(np.pi * t / t[-1]) ** 1.5
        crunch = S.bandpass(noise(0.22, 18 + k), 1200, 4000) * env_exp(n, 0.04) * 0.4
        put(b, S.lowpass(voice, 1500) * 0.8 + crunch, at)
    return b


def sfx_step():
    x = S.marimba(mh(55), 0.1, 1.0)[: int(0.2 * SR)]
    n = len(x)
    x += 0.3 * S.lowpass(noise(0.2, 19), 900) * env_exp(n, 0.015)
    return x * env_exp(n, 0.06, 0.001)


def sfx_snap():
    n = int(0.16 * SR)
    x = tone_glide(900, 650, 0.16, 0.03, ((1, 1), (2.7, 0.2)))
    x += 0.5 * S.bandpass(noise(0.16, 21), 2000, 6000) * env_exp(n, 0.004)
    return x


def sfx_trophy():
    b = buf(2.0)
    seq = [(0.0, 0.12, [67]), (0.14, 0.12, [72]), (0.28, 0.12, [76]),
           (0.42, 1.0, [60, 67, 72, 76, 79])]
    for at, d, ms in seq:
        for m in ms:
            put(b, S.brass(mh(m), d, 0.5), at)
    put(b, S.bell(mh(84), 0.5, 0.35), 0.42)
    b += 0.6 * sparkle(0.9, 22, density=18, lo=88, hi=100, vel=0.2)[: len(b)] * (S.t_axis(len(b)) > 0.5)
    return S.reverb(b, 0.2, 1.2, seed=22)[: len(b)]


def sfx_castle_restore():
    b = buf(2.5)
    for m in (60, 64, 67, 72):
        put(b, S.pad(mh(m), 1.6, 0.8), 0.0)
    for k, m in enumerate([72, 76, 79, 84, 88, 91, 96]):
        put(b, S.bell(mh(m), 0.2, 0.3 + 0.03 * k), 0.25 + k * 0.17)
    n = int(2.0 * SR)
    t = S.t_axis(n)
    shimmer = S.sweep_bandpass(noise(2.0, 23), 1500, 7000, q=8) * np.sin(np.pi * t / t[-1]) * 0.25
    put(b, shimmer, 0.1)
    b += sparkle(1.6, 24, density=25, lo=84, hi=104, vel=0.2, rising=True)[: len(b)]
    y = S.reverb(b, 0.3, 1.8, seed=24)[: len(b)]
    k = int(0.5 * SR)
    y[-k:] *= np.linspace(1, 0, k) ** 2
    return y


EFFECTS = {name[4:]: fn for name, fn in globals().items() if name.startswith("sfx_")}


def finish(x):
    x = S.highpass(x, 40)
    x = S.lowpass(x, 10000, 2)
    # trim trailing near-silence (keep tails natural) then fade edges
    thr = np.max(np.abs(x)) * 10 ** (-60 / 20)
    idx = np.nonzero(np.abs(x) > thr)[0]
    x = x[: idx[-1] + int(0.01 * SR)] if len(idx) else x
    x = x[: int(2.5 * SR)]
    # if the effect was cut while still ringing, use a longer, gentle fade-out
    tail = np.max(np.abs(x[-int(0.02 * SR):])) / max(np.max(np.abs(x)), 1e-9)
    fout = 0.010 if tail < 0.01 else min(0.35, 0.25 * len(x) / SR)
    x = S.fade(x, 0.006, fout)
    return S.normalize_peak(x, PEAK_DB)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    root = Path(__file__).resolve().parents[2]
    ap.add_argument("--out", type=Path, default=root / "assets/audio/sfx")
    ap.add_argument("--wav-dir", type=Path, default=None)
    ap.add_argument("--only", default="")
    args = ap.parse_args()
    only = set(filter(None, args.only.split(",")))
    for name, fn in EFFECTS.items():
        if only and name not in only:
            continue
        x = finish(fn())
        S.write_mp3(x, args.out / f"{name}.mp3", BITRATE)
        if args.wav_dir:
            S.write_wav(x, args.wav_dir / f"{name}.wav")
        print(f"{name:16s} {len(x) / SR:5.2f} s")


if __name__ == "__main__":
    main()
