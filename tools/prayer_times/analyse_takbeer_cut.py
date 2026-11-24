"""Work out where a "Takbeer only" cut should end.

For each voice:
  * compare the bundled *_takbeer.mp3 with the start of *_full.mp3
    (correlation at lag 0 tells us whether it is a straight prefix)
  * list silent stretches in *_full.mp3, which are the natural cut points
    between the opening takbirat and the rest of the adhan
"""

from __future__ import annotations

import pathlib
import re
import subprocess

import imageio_ffmpeg
import numpy as np

FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()
RAW = pathlib.Path(r"C:\GitHub\islamic_habits\android\app\src\main\res\raw")
RATE = 8000


def decode(path: pathlib.Path) -> np.ndarray:
    result = subprocess.run(
        [FFMPEG, "-hide_banner", "-loglevel", "error", "-i", str(path),
         "-ac", "1", "-ar", str(RATE), "-f", "f32le", "-"],
        capture_output=True,
    )
    return np.frombuffer(result.stdout, dtype=np.float32)


def envelope(samples: np.ndarray, window: int = RATE // 20) -> np.ndarray:
    usable = len(samples) - len(samples) % window
    frames = samples[:usable].reshape(-1, window)
    return np.sqrt((frames ** 2).mean(axis=1))


def silences(samples: np.ndarray, min_seconds: float = 0.35):
    env = envelope(samples)
    hop = 1.0 / 20  # 50 ms frames
    threshold = max(env.max() * 0.02, 0.004)
    quiet = env < threshold
    spans = []
    start = None
    for i, is_quiet in enumerate(quiet):
        if is_quiet and start is None:
            start = i
        elif not is_quiet and start is not None:
            if (i - start) * hop >= min_seconds:
                spans.append((start * hop, i * hop))
            start = None
    if start is not None and (len(quiet) - start) * hop >= min_seconds:
        spans.append((start * hop, len(quiet) * hop))
    return spans


def main() -> None:
    voices = sorted({p.name.split("_")[1] for p in RAW.glob("adhan_*_full.mp3")})
    print(f"{'voice':<8}{'full':>8}{'takbeer':>9}{'corr':>7}  prefix?")
    print("-" * 44)
    for voice in voices:
        full = decode(RAW / f"adhan_{voice}_full.mp3")
        takbeer_path = RAW / f"adhan_{voice}_takbeer.mp3"
        takbeer = decode(takbeer_path)
        n = min(len(full), len(takbeer))
        if n == 0:
            print(f"{voice:<8}{len(full)/RATE:>8.1f}{len(takbeer)/RATE:>9.1f}{0:>7.2f}  no audio")
            continue
        corr = float(np.corrcoef(full[:n], takbeer[:n])[0, 1])
        print(
            f"{voice:<8}{len(full)/RATE:>8.1f}{len(takbeer)/RATE:>9.1f}{corr:>7.2f}"
            f"  {'yes' if corr > 0.9 else 'NO'}"
        )

    print()
    print("Silent stretches in each *_full.mp3, 20-100 s (candidate cut points):")
    for voice in voices:
        full = decode(RAW / f"adhan_{voice}_full.mp3")
        takbeer = decode(RAW / f"adhan_{voice}_takbeer.mp3")
        spans = [s for s in silences(full) if 20 <= s[0] <= 100]
        wanted = len(takbeer) / RATE
        nearest = min(spans, key=lambda s: abs(s[1] - wanted)) if spans else None
        print(f"  {voice}: takbeer={wanted:5.1f}s  "
              f"silences={', '.join(f'{a:.1f}-{b:.1f}' for a, b in spans) or 'none'}")
        if nearest:
            print(f"       nearest boundary to the current cut: {nearest[1]:.1f}s "
                  f"({nearest[1]-wanted:+.1f}s)")


if __name__ == "__main__":
    main()
