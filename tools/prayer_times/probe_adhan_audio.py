"""Probe the adhan assets: declared duration vs actual decodable audio.

Uses the ffmpeg binary bundled with imageio-ffmpeg (no ffprobe on this machine).
For each file: container duration, and how many seconds actually decode.
"""

import pathlib
import re
import subprocess

import imageio_ffmpeg

FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()
RAW = pathlib.Path(r"C:\GitHub\islamic_habits\android\app\src\main\res\raw")


def probe(path: pathlib.Path):
    out = subprocess.run(
        [FFMPEG, "-hide_banner", "-i", str(path)],
        capture_output=True,
        text=True,
        errors="replace",
    ).stderr

    duration = None
    match = re.search(r"Duration:\s*(\d+):(\d+):(\d+\.\d+)", out)
    if match:
        duration = int(match.group(1)) * 3600 + int(match.group(2)) * 60 + float(match.group(3))

    bitrate = re.search(r"bitrate:\s*(\d+)\s*kb/s", out)
    return duration, (int(bitrate.group(1)) if bitrate else None)


def decoded_seconds(path: pathlib.Path) -> float:
    """Decode to null and read the timestamp ffmpeg reports at the end."""
    result = subprocess.run(
        [FFMPEG, "-hide_banner", "-nostats", "-i", str(path), "-f", "null", "-"],
        capture_output=True,
        text=True,
        errors="replace",
    )
    stamps = re.findall(r"time=(\d+):(\d+):(\d+\.\d+)", result.stderr)
    if not stamps:
        return 0.0
    h, m, s = stamps[-1]
    return int(h) * 3600 + int(m) * 60 + float(s)


files = sorted(RAW.glob("adhan_*.mp3"))
print(f"{'file':<30}{'declared':>10}{'decoded':>10}{'gap':>8}{'kbps':>7}")
print("-" * 65)
rows = []
for path in files:
    declared, bitrate = probe(path)
    decoded = decoded_seconds(path)
    gap = (declared or 0) - decoded
    rows.append((path.name, declared, decoded, gap, bitrate))
    print(
        f"{path.name:<30}{declared if declared is not None else -1:>10.1f}"
        f"{decoded:>10.1f}{gap:>8.1f}{bitrate or 0:>7}"
    )

print()
suspect = [r for r in rows if r[3] > 5]
print(f"files whose declared duration exceeds decoded audio by >5s: {len(suspect)}")
for name, declared, decoded, gap, _ in suspect:
    print(f"  {name}: {declared:.0f}s declared, {decoded:.0f}s of audio")
