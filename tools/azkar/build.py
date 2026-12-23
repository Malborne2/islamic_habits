"""Builds assets/azkar/azkar.json from two MIT-licensed datasets.

Usage: python -I tools/azkar/build.py <folder with the downloaded files>

  seen_ar.json, seen_en.json   github.com/Seen-Arabic/Morning-And-Evening-Adhkar-DB
                               (ar.json, en.json)
  fh_<name>.json, fhid_<name>.json
                               github.com/fitrahive/dua-dhikr
                               (data/dua-dhikr/<name>/en.json and id.json)

The religious text is copied unchanged. Which texts make up the bedtime set is
our own choice.
"""
import json
import pathlib
import re
import sys

src = pathlib.Path(sys.argv[1])
out = pathlib.Path(__file__).resolve().parents[2] / 'assets' / 'azkar' / 'azkar.json'


def load(name):
    return json.loads((src / name).read_text(encoding='utf-8'))


def clean(**fields):
    return {k: v.strip() if isinstance(v, str) else v
            for k, v in fields.items() if v}


def fitrahive(name):
    items = []
    for en, idn in zip(load(f'fh_{name}.json'), load(f'fhid_{name}.json'), strict=True):
        times = re.match(r'Read (\d+)x', en.get('notes') or '')
        items.append((en, idn, clean(
            ar=en['arabic'],
            en=en.get('translation'),
            id=idn.get('translation'),
            count=int(times.group(1)) if times else 1,
            virtue_en=en.get('benefits') or en.get('fawaid'),
            source_en=en.get('source'),
        )))
    return items


both = list(zip(load('seen_ar.json'), load('seen_en.json'), strict=True))


def seen_item(a, e):
    return clean(ar=a['content'], en=e.get('translation'), count=a['count'],
                 virtue_ar=a.get('fadl'), virtue_en=e.get('fadl'),
                 source_ar=a.get('source'), source_en=e.get('source'))


def seen(kind):
    # type: 0 is said morning and evening, 1 morning only, 2 evening only.
    return [seen_item(a, e) for a, e in both if a['type'] in (0, kind)]


def bare(item, count=None):
    """The same words for another occasion, without the first one's notes."""
    kept = {k: item[k] for k in ('ar', 'en', 'id') if k in item}
    return {**kept, 'count': count or item['count']}


after = [item for _, _, item in fitrahive('dhikr-after-salah')]
daily = [item for _, _, item in fitrahive('daily-dua')]
last_verses = next(seen_item(a, e) for a, e in both if a['order'] == 3)

# The last supplication after prayer belongs to Fajr alone.
after[12].update(virtue_ar='بعد صلاة الفجر فقط', virtue_en='After the Fajr prayer only')

# Neither dataset has a bedtime collection, only the closing supplication, so
# the set is put together from their texts of the other recitations made then.
sleep = [
    bare(after[8]),
    bare(last_verses),
    bare(after[9]), bare(after[10]), bare(after[11]),
    bare(daily[0]),
    bare(after[4]), bare(after[5]), bare(after[6], 34),
]

# The app's translations name these.
chapters = [
    {'id': key, 'items': items}
    for key, items in [('morning', seen(1)), ('evening', seen(2)),
                       ('afterPrayer', after), ('sleep', sleep),
                       ('wake', [daily[1]])]
]

out.write_text(json.dumps({'chapters': chapters}, ensure_ascii=False, indent=1) + '\n',
               encoding='utf-8', newline='\n')
print(len(chapters), 'chapters,', sum(len(c['items']) for c in chapters), 'entries')
