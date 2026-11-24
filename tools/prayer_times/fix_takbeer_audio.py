"""Re-encode the two broken takbeer files from their full recordings.

`adhan_03_takbeer.mp3` and `adhan_04_takbeer.mp3` declare the full adhan's
duration (175 s / 197 s) while holding only 37 s / 79 s of audio at 51-53 kbps.
Their audio matches the first N seconds of the corresponding *_full.mp3 exactly
(correlation 1.00), so nothing was lost: the files were cut without rewriting
the header.

This re-cuts the same content from the full recording and writes a valid MP3.
Content length is preserved on purpose — changing it is an editorial decision,
see the report printed below.
"""

from __future__ import annotations

import pathlib
import subprocess
import sys

import imageio_ffmpeg

FFMPEG = imageio_ffmpeg.get_ffmpeg_exe()
RAW = pathlib.Path(r"C:\GitHub\islamic_habits\android\app\src\main\res\raw")

# voice -> seconds of audio to keep (matches what the broken file actually
# decodes to today, so the audible content does not change).
JOBS = {
    "03": 36.7,
    "04": 79.3,
}
BITRATE = "128k"


def main() -> int:
    for voice, seconds in JOBS.items():
        source = RAW / f"adhan_{voice}_full.mp3"
        target = RAW / f"adhan_{voice}_takbeer.mp3"
        if not source.exists():
            print(f"missing {source}")
            return 1
        backup = target.with_suffix(".mp3.broken")
        if not backup.exists():
            target.rename(backup)
        result = subprocess.run(
            [
                FFMPEG, "-hide_banner", "-loglevel", "error", "-y",
                "-i", str(source),
                "-t", f"{seconds}",
                "-ac", "2", "-c:a", "libmp3lame", "-b:a", BITRATE,
                str(target),
            ],
            capture_output=True,
            text=True,
            errors="replace",
        )
        if result.returncode != 0:
            print(f"{voice}: ffmpeg failed: {result.stderr.strip()[:400]}")
            return 1
        size_kb = target.stat().st_size / 1024
        print(f"{voice}: wrote {seconds:.1f}s at {BITRATE} ({size_kb:.0f} KB)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
