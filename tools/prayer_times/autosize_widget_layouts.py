"""Make every prayer-widget TextView auto-size instead of clipping.

The Arabic prayer names (الفجر، المغرب، العشاء) are wider than a fifth of the
widget at the fixed sizes the layouts used, and `singleLine` drew them past the
cell edge, so on a physical device the text looked absent. Auto-sizing shrinks
the text to the space available instead.

Run once; safe to re-run (idempotent).
"""

from __future__ import annotations

import pathlib
import re
import sys

LAYOUTS = pathlib.Path(r"C:\GitHub\islamic_habits\android\app\src\main\res\layout")
FILES = ["widget_prayer_times.xml", "widget_prayer_times_5x1.xml"]

BLOCK_RE = re.compile(r"<TextView\b.*?/>", re.S)
ID_RE = re.compile(r'android:id="@\+id/(\w+)"')
SIZE_RE = re.compile(r'android:textSize="(\d+)sp"')

# Minimum readable size per kind of label.
MIN_SP = {"name": 6, "time": 8, "other": 7}


def kind_of(widget_id: str) -> str:
    if "widget_name_" in widget_id:
        return "name"
    if "widget_time_" in widget_id:
        return "time"
    return "other"


def transform(block: str) -> str:
    id_match = ID_RE.search(block)
    if not id_match:
        return block
    widget_id = id_match.group(1)
    size_match = SIZE_RE.search(block)
    if not size_match:
        return block
    max_sp = size_match.group(1)
    kind = kind_of(widget_id)
    min_sp = MIN_SP[kind]

    if 'autoSizeTextType' in block:
        return block

    new = block.replace(
        'android:singleLine="true"',
        f'android:maxLines="1"\n'
        f'                android:autoSizeTextType="uniform"\n'
        f'                android:autoSizeMinTextSize="{min_sp}sp"\n'
        f'                android:autoSizeMaxTextSize="{max_sp}sp"',
    )

    if kind in ("name", "time"):
        # Bound the width to the cell so auto-size has something to fit into.
        new = new.replace(
            'android:layout_width="wrap_content"',
            'android:layout_width="match_parent"',
            1,
        )
        if 'android:gravity=' not in new:
            new = new.replace(
                'android:includeFontPadding="false"',
                'android:includeFontPadding="false"\n'
                '                android:gravity="center"',
                1,
            )
    return new


def main() -> int:
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except (AttributeError, OSError):
        pass

    for name in FILES:
        path = LAYOUTS / name
        source = path.read_text(encoding="utf-8")
        blocks = BLOCK_RE.findall(source)
        rewritten = BLOCK_RE.sub(lambda m: transform(m.group(0)), source)
        changed = sum(1 for a, b in zip(blocks, BLOCK_RE.findall(rewritten)) if a != b)
        if rewritten != source:
            path.write_text(rewritten, encoding="utf-8")
        print(f"{name}: {len(blocks)} TextViews, {changed} auto-sized")

    # Sanity check: no leftover singleLine in either layout.
    for name in FILES:
        left = (LAYOUTS / name).read_text(encoding="utf-8").count('android:singleLine="true"')
        print(f"{name}: remaining singleLine attrs = {left}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
