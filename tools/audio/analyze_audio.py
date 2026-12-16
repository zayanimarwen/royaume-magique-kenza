#!/usr/bin/env python3
"""'Listen-check' substitute: objective analysis of generated audio files.

For each MP3: duration, peak / RMS (dBFS), clipped samples, DC offset,
amplitude in the first/last 5 ms (click check), share of energy above 8 kHz
(harshness), and with --loop the seam continuity (end -> start jump compared
with typical sample-to-sample deltas, RMS of last vs first 100 ms).
Writes spectrogram grids (+ loop-seam waveform plots) as PNG to --png-dir.

    /root/pvenv/bin/python tools/audio/analyze_audio.py assets/audio/music --loop \
        --png-dir /tmp/audio_preview
"""

from __future__ import annotations

import argparse
import math
from pathlib import Path

import numpy as np

import synth_lib as S


def db(x):
    return 20 * math.log10(max(x, 1e-9))


def analyze(path: Path, loop: bool, sr: int):
    x = S.decode(path, sr)
    n5 = int(0.005 * sr)
    spec = np.abs(np.fft.rfft(x)) ** 2
    freqs = np.fft.rfftfreq(len(x), 1 / sr)
    hf = spec[freqs > 8000].sum() / max(spec.sum(), 1e-12)
    st = {
        "name": path.stem, "dur": len(x) / sr, "peak": db(np.max(np.abs(x))),
        "rms": db(np.sqrt(np.mean(x ** 2))), "clip": int(np.sum(np.abs(x) >= 0.999)),
        "dc": float(np.mean(x)), "head5ms": float(np.max(np.abs(x[:n5]))),
        "tail5ms": float(np.max(np.abs(x[-n5:]))), "hf>8k%": 100 * hf,
    }
    if loop:
        d = np.abs(np.diff(x))
        seam = abs(x[0] - x[-1])
        st["seam_jump"] = float(seam)
        st["p99_delta"] = float(np.percentile(d, 99))
        n = int(0.1 * sr)
        st["rms_end/start_db"] = db(np.sqrt(np.mean(x[-n:] ** 2))) - db(np.sqrt(np.mean(x[:n] ** 2)))
    return x, st


def plot(items, png: Path, sr: int, title: str, loop: bool):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    rows = len(items)
    cols = 2 if loop else 1
    fig, axes = plt.subplots(rows, cols, figsize=(11 if loop else 8, 1.7 * rows), squeeze=False)
    for i, (x, st) in enumerate(items):
        ax = axes[i][0]
        ax.specgram(x + 1e-9, NFFT=1024, Fs=sr, noverlap=512, cmap="magma", vmin=-130)
        ax.set_ylim(0, 11000)
        ax.set_title(f"{st['name']}  peak {st['peak']:.1f} dBFS  {st['dur']:.2f}s", fontsize=8)
        ax.tick_params(labelsize=6)
        if loop:
            ax2 = axes[i][1]
            n = int(0.05 * sr)
            seg = np.concatenate([x[-n:], x[:n]])
            ax2.plot(np.arange(-n, n) / sr * 1000, seg, lw=0.5)
            ax2.axvline(0, color="r", lw=0.6)
            ax2.set_title("loop seam (end | start), ms", fontsize=8)
            ax2.tick_params(labelsize=6)
    fig.suptitle(title, fontsize=9)
    fig.tight_layout()
    png.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(png, dpi=80)
    plt.close(fig)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("dir", type=Path)
    ap.add_argument("--loop", action="store_true")
    ap.add_argument("--png-dir", type=Path, default=Path("/tmp/audio_preview"))
    ap.add_argument("--sr", type=int, default=44100)
    ap.add_argument("--per-png", type=int, default=8)
    args = ap.parse_args()
    files = sorted(args.dir.glob("*.mp3"))
    items = []
    for f in files:
        x, st = analyze(f, args.loop and f.stem != "victory", args.sr)
        items.append((x, st))
        print("  ".join(f"{k}={v:.4g}" if isinstance(v, float) else f"{k}={v}" for k, v in st.items()))
    for i in range(0, len(items), args.per_png):
        chunk = items[i:i + args.per_png]
        plot(chunk, args.png_dir / f"{args.dir.name}_{i // args.per_png}.png", args.sr,
             f"{args.dir}", args.loop)
    print("png ->", args.png_dir)


if __name__ == "__main__":
    main()
