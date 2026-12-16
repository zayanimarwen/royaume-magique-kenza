"""Small synthesis toolkit shared by make_music.py and make_sfx.py.

Everything here is original procedural synthesis (additive / FM / filtered
noise + ADSR + generated-IR convolution reverb). No samples are used.

Run with a Python that has numpy + scipy (e.g. /root/pvenv/bin/python).
"""

from __future__ import annotations

import subprocess
from pathlib import Path

import numpy as np
from scipy import signal

SR = 44100


# --------------------------------------------------------------------------
# basics
# --------------------------------------------------------------------------

def midi_to_hz(m: float) -> float:
    return 440.0 * 2.0 ** ((m - 69) / 12.0)


def t_axis(n: int, sr: int = SR) -> np.ndarray:
    return np.arange(n) / sr


def db_to_lin(db: float) -> float:
    return 10.0 ** (db / 20.0)


def adsr(n: int, a: float, d: float, s: float, r: float, gate: float,
         sr: int = SR) -> np.ndarray:
    """Linear-attack / exponential-ish decay ADSR of n samples.

    a, d, r in seconds, s = sustain level (0..1), gate = note-on length (s).
    """
    env = np.zeros(n)
    t = t_axis(n, sr)
    a = max(a, 1e-4)
    atk = t < a
    env[atk] = t[atk] / a
    dec = (t >= a)
    env[dec] = s + (1 - s) * np.exp(-(t[dec] - a) / max(d, 1e-4))
    rel = t >= gate
    if np.any(rel):
        g_idx = min(int(gate * sr), n - 1)
        level = env[g_idx]
        env[rel] = level * np.exp(-(t[rel] - gate) / max(r, 1e-4) * 3.0)
    return env


def fade(x: np.ndarray, fin: float = 0.006, fout: float = 0.008,
         sr: int = SR) -> np.ndarray:
    x = x.copy()
    ni, no = int(fin * sr), int(fout * sr)
    if ni > 0:
        x[:ni] *= np.sin(np.linspace(0, np.pi / 2, ni)) ** 2
    if no > 0:
        x[-no:] *= np.cos(np.linspace(0, np.pi / 2, no)) ** 2
    return x


def lowpass(x: np.ndarray, fc: float, order: int = 4, sr: int = SR) -> np.ndarray:
    sos = signal.butter(order, fc, "low", fs=sr, output="sos")
    return signal.sosfilt(sos, x)


def highpass(x: np.ndarray, fc: float, order: int = 2, sr: int = SR) -> np.ndarray:
    sos = signal.butter(order, fc, "high", fs=sr, output="sos")
    return signal.sosfilt(sos, x)


def bandpass(x: np.ndarray, lo: float, hi: float, order: int = 2,
             sr: int = SR) -> np.ndarray:
    sos = signal.butter(order, [lo, hi], "band", fs=sr, output="sos")
    return signal.sosfilt(sos, x)


def sweep_bandpass(noise: np.ndarray, f0: float, f1: float, q: float = 4.0,
                   sr: int = SR, curve: np.ndarray | None = None) -> np.ndarray:
    """Time-varying 2-pole resonant bandpass (state-variable filter)."""
    n = len(noise)
    if curve is None:
        freqs = np.geomspace(f0, f1, n)
    else:
        freqs = curve
    out = np.zeros(n)
    low = band = 0.0
    damp = 1.0 / q
    for i in range(n):
        f = 2.0 * np.sin(np.pi * min(freqs[i], sr / 6) / sr)
        high = noise[i] - low - damp * band
        band += f * high
        low += f * band
        out[i] = band
    return out


def rng(seed: int) -> np.random.Generator:
    return np.random.default_rng(seed)


# --------------------------------------------------------------------------
# instruments: f(freq, dur, vel) -> mono float array (includes release tail)
# --------------------------------------------------------------------------

def _partials(freq, n, ratios, amps, taus, phase_rng=None):
    t = t_axis(n)
    out = np.zeros(n)
    for r, a, tau in zip(ratios, amps, taus):
        f = freq * r
        if f > 9000:  # keep it soft: nothing harsh above ~9 kHz
            continue
        ph = 0.0 if phase_rng is None else phase_rng.uniform(0, 2 * np.pi)
        out += a * np.sin(2 * np.pi * f * t + ph) * np.exp(-t / tau)
    return out


def harp(freq, dur, vel=0.8):
    ring = 1.2 + 2.5 * (220.0 / max(freq, 110)) ** 0.5
    n = int((max(dur, 0.3) + ring) * SR)
    k = np.arange(1, 9)
    amps = (1.0 / k ** 1.6) * np.array([1, .9, .6, .45, .3, .2, .12, .08])
    taus = ring / (1 + 0.7 * (k - 1))
    x = _partials(freq, n, k, amps, taus)
    x *= adsr(n, 0.004, 10, 1, 0.35, max(dur, 0.3) + ring * 0.6)
    return vel * x


def pizz(freq, dur, vel=0.8):
    n = int(0.9 * SR)
    k = np.arange(1, 7)
    amps = 1.0 / k ** 1.8
    taus = 0.32 / (1 + 0.9 * (k - 1))
    x = _partials(freq, n, k, amps, taus)
    x *= adsr(n, 0.006, 10, 1, 0.1, 0.6)
    return vel * x


def celesta(freq, dur, vel=0.8):
    n = int((dur + 2.2) * SR)
    x = _partials(freq, n, [1, 2, 3.0, 4.0], [1, .22, .05, .07], [1.6, 0.5, 0.25, 0.18])
    x *= adsr(n, 0.002, 10, 1, 0.5, dur + 1.5)
    return vel * x


def bell(freq, dur, vel=0.8):
    n = int((dur + 2.8) * SR)
    x = _partials(freq, n, [1, 2.0, 2.76, 5.4, 8.93],
                  [1, .25, .28, .1, .035], [2.2, 1.2, 0.9, 0.35, 0.15])
    x *= adsr(n, 0.003, 10, 1, 0.6, dur + 2.0)
    return vel * x


def music_box(freq, dur, vel=0.8):
    n = int(1.8 * SR)
    x = _partials(freq, n, [1, 2.0, 3.0, 5.92], [1, .12, .04, .05], [1.1, .35, .2, .08])
    x *= adsr(n, 0.0015, 10, 1, 0.3, 1.4)
    return vel * x


def marimba(freq, dur, vel=0.8):
    n = int(1.1 * SR)
    tau = 0.25 + 0.45 * (200.0 / max(freq, 100)) ** 0.7
    x = _partials(freq, n, [1, 3.93, 9.2], [1, .18, .04], [tau, tau * 0.25, 0.05])
    x *= adsr(n, 0.003, 10, 1, 0.12, 0.95)
    return vel * x


def ep(freq, dur, vel=0.8):
    """Soft FM electric-piano / 'water drop' tone."""
    n = int((dur + 1.6) * SR)
    t = t_axis(n)
    idx = 0.25 + 1.3 * np.exp(-t / 0.25)
    mod = idx * np.sin(2 * np.pi * freq * t)
    x = np.sin(2 * np.pi * freq * t + mod) * np.exp(-t / 1.3)
    x += 0.4 * np.sin(2 * np.pi * freq * 1.003 * t) * np.exp(-t / 1.0)
    x *= adsr(n, 0.004, 10, 1, 0.5, dur + 0.6)
    return vel * x * 0.75


def pad(freq, dur, vel=0.5, seed=0):
    n = int((dur + 1.6) * SR)
    t = t_axis(n)
    r = rng(int(freq * 10) + seed)
    x = np.zeros(n)
    for det in (-0.004, 0.0, 0.0045):
        for k in range(1, 7):
            f = freq * (1 + det) * k
            if f > 5000:
                break
            x += (1.0 / k ** 1.3) * np.sin(2 * np.pi * f * t + r.uniform(0, 6.28))
    x /= 3.0
    x *= 1 + 0.08 * np.sin(2 * np.pi * 0.23 * t + r.uniform(0, 6.28))
    x *= adsr(n, 0.7, 1.5, 0.8, 1.2, dur)
    return vel * x * 0.35


def flute(freq, dur, vel=0.8, seed=0):
    n = int((dur + 0.35) * SR)
    t = t_axis(n)
    vib_depth = np.clip((t - 0.18) / 0.3, 0, 1) * 0.0045
    phase = 2 * np.pi * freq * np.cumsum(1 + vib_depth * np.sin(2 * np.pi * 5.0 * t)) / SR
    x = np.sin(phase) + 0.22 * np.sin(2 * phase) + 0.07 * np.sin(3 * phase) + 0.02 * np.sin(4 * phase)
    breath = rng(seed + int(freq)).standard_normal(n)
    breath = bandpass(breath, freq * 0.8, min(freq * 3, 8000)) * 0.08
    x = x + breath
    x *= adsr(n, 0.07, 0.3, 0.85, 0.12, dur)
    return vel * x * 0.7


def brass(freq, dur, vel=0.8):
    n = int((dur + 0.4) * SR)
    t = t_axis(n)
    swell = np.clip(t / 0.06, 0, 1)
    x = np.zeros(n)
    for k in range(1, 12):
        f = freq * k
        if f > 7000:
            break
        bright = np.exp(-(k - 1) / (1.5 + 3.5 * swell))
        x += bright / k * np.sin(2 * np.pi * f * t)
    x *= adsr(n, 0.04, 0.4, 0.75, 0.18, dur)
    return vel * x * 0.5


INSTRUMENTS = {
    "harp": harp, "pizz": pizz, "celesta": celesta, "bell": bell,
    "music_box": music_box, "marimba": marimba, "ep": ep, "pad": pad,
    "flute": flute, "brass": brass,
}


# --------------------------------------------------------------------------
# reverb
# --------------------------------------------------------------------------

def make_ir(seconds: float = 2.0, seed: int = 7, damp_hz: float = 5000.0,
            predelay: float = 0.012) -> np.ndarray:
    """Exponential-decay noise impulse response (darkens over time)."""
    n = int(seconds * SR)
    r = rng(seed)
    t = t_axis(n)
    noise = r.standard_normal(n)
    bright = lowpass(noise, damp_hz, 2)
    dark = lowpass(noise, damp_hz / 4, 2)
    mix = np.exp(-t / (seconds * 0.25))
    ir = (bright * mix + dark * (1 - mix)) * np.exp(-6.9 * t / seconds)
    ir = np.concatenate([np.zeros(int(predelay * SR)), ir])
    ir /= np.sqrt(np.sum(ir ** 2))
    return ir


def reverb(x: np.ndarray, wet: float = 0.25, seconds: float = 2.0,
           seed: int = 7) -> np.ndarray:
    ir = make_ir(seconds, seed)
    y = signal.fftconvolve(x, ir)[: len(x) + len(ir)]
    out = np.zeros(len(y))
    out[: len(x)] += x * (1 - wet * 0.5)
    out += wet * y
    return out


# --------------------------------------------------------------------------
# output
# --------------------------------------------------------------------------

def normalize_peak(x: np.ndarray, peak_db: float) -> np.ndarray:
    x = x - np.mean(x)
    m = np.max(np.abs(x))
    return x if m == 0 else x * (db_to_lin(peak_db) / m)


def write_mp3(x: np.ndarray, path: Path, bitrate: str = "96k", sr: int = SR):
    path.parent.mkdir(parents=True, exist_ok=True)
    pcm = np.clip(x, -1, 1)
    pcm = (pcm * 32767).astype("<i2").tobytes()
    cmd = ["ffmpeg", "-hide_banner", "-loglevel", "error", "-y",
           "-f", "s16le", "-ar", str(sr), "-ac", "1", "-i", "-",
           "-c:a", "libmp3lame", "-b:a", bitrate, "-ar", str(sr), "-ac", "1",
           str(path)]
    subprocess.run(cmd, input=pcm, check=True)


def write_wav(x: np.ndarray, path: Path, sr: int = SR):
    from scipy.io import wavfile
    path.parent.mkdir(parents=True, exist_ok=True)
    wavfile.write(str(path), sr, (np.clip(x, -1, 1) * 32767).astype(np.int16))


def decode(path: Path, sr: int = SR) -> np.ndarray:
    out = subprocess.run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-i", str(path),
                          "-f", "s16le", "-ac", "1", "-ar", str(sr), "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(out, dtype="<i2").astype(np.float64) / 32768.0
