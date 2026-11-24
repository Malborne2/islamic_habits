"""Extend the bundled city list with ISO country codes and thin-country top-ups.

Reads the existing `lib/utility/world_cities.dart` (curated by hand, with
per-locale names in `world_cities_i18n.dart`), keeps every existing row and its
coordinates verbatim, then:

* adds the ISO-3166 alpha-2 code each city needs for the country->method lookup
* adds cities from GeoNames `cities15000` for countries that have fewer than
  `TARGET_PER_COUNTRY` entries, largest population first

New rows carry English names only; `world_cities_i18n.dart` already falls back
to English for names it does not translate. Cities whose name already exists
anywhere in the list are skipped, because the translation map is keyed by city
name alone and duplicates would pick up the wrong locale string.

Usage:
    python tools/prayer_times/build_city_list.py <geonames-dir>

<geonames-dir> must contain cities15000.txt and countryInfo.txt from
https://download.geonames.org/export/dump/ (CC-BY 4.0).
"""

from __future__ import annotations

import io
import pathlib
import re
import sys
import unicodedata

TARGET_PER_COUNTRY = 10
DART_PATH = pathlib.Path(__file__).resolve().parents[2] / "lib" / "utility" / "world_cities.dart"
ROW_RE = re.compile(r"WorldCity\(\s*'([^']*)'\s*,\s*'([^']*)'\s*,\s*(-?[\d.]+)\s*,\s*(-?[\d.]+)")

# Names in world_cities.dart that do not match GeoNames' countryInfo spelling.
COUNTRY_ALIASES = {
    "united states": "US",
    "united kingdom": "GB",
    "russia": "RU",
    "south korea": "KR",
    "north korea": "KP",
    "iran": "IR",
    "syria": "SY",
    "turkey": "TR",
    "vietnam": "VN",
    "laos": "LA",
    "moldova": "MD",
    "brunei": "BN",
    "bolivia": "BO",
    "venezuela": "VE",
    "tanzania": "TZ",
    "ivory coast": "CI",
    "czechia": "CZ",
    "czech republic": "CZ",
    "cape verde": "CV",
    "myanmar": "MM",
    "palestine": "PS",
    "vatican city": "VA",
    "swaziland": "SZ",
    "east timor": "TL",
    "united states of america": "US",
    "dr congo": "CD",
    "netherlands": "NL",
    "the netherlands": "NL",
    "democratic republic of the congo": "CD",
}


def normalize(text: str) -> str:
    text = unicodedata.normalize("NFKD", text)
    text = "".join(ch for ch in text if not unicodedata.combining(ch))
    return re.sub(r"[^a-z ]", "", text.lower()).strip()


def load_country_names(path: pathlib.Path) -> dict[str, str]:
    names = {}
    for line in io.open(path, encoding="utf-8"):
        if line.startswith("#") or not line.strip():
            continue
        cols = line.split("\t")
        names[normalize(cols[4])] = cols[0]
    return names


def load_geonames(path: pathlib.Path) -> list[dict]:
    rows = []
    for line in io.open(path, encoding="utf-8"):
        cols = line.rstrip("\n").split("\t")
        if len(cols) < 15:
            continue
        rows.append(
            {
                "name": cols[1],
                "ascii": cols[2],
                "lat": float(cols[4]),
                "lon": float(cols[5]),
                "code": cols[8],
                "population": int(cols[14] or 0),
            }
        )
    return rows


def dart_string(value: str) -> str:
    return value.replace("\\", "\\\\").replace("'", "\\'")


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(__doc__)
        return 2
    source = pathlib.Path(argv[1])
    cities_file = source / "cities15000.txt"
    info_file = source / "countryInfo.txt"
    for path in (cities_file, info_file):
        if not path.exists():
            print(f"missing {path}")
            return 2

    original = io.open(DART_PATH, encoding="utf-8").read()
    marker = "kWorldCities = ["
    header_end = original.index(marker)
    header_end = original.rindex("const List<WorldCity>", 0, header_end)
    header = original[:header_end]

    existing = ROW_RE.findall(original)
    if not existing:
        print("no existing rows parsed; refusing to rewrite")
        return 1

    code_by_name = load_country_names(info_file)
    taken_names = {normalize(name) for name, *_ in existing}
    per_country: dict[str, int] = {}
    rows: list[tuple[str, str, str, float, float]] = []

    unresolved: set[str] = set()
    for name, country, lat, lon in existing:
        key = normalize(country)
        code = COUNTRY_ALIASES.get(key) or code_by_name.get(key)
        if code is None:
            unresolved.add(country)
        rows.append((name, country, code or "", float(lat), float(lon)))
        per_country[code or "?"] = per_country.get(code or "?", 0) + 1

    if unresolved:
        print(f"unresolved country names: {sorted(unresolved)}")
        return 1

    geonames = load_geonames(cities_file)
    by_code: dict[str, list[dict]] = {}
    for row in geonames:
        by_code.setdefault(row["code"], []).append(row)
    for rows_for_code in by_code.values():
        rows_for_code.sort(key=lambda r: -r["population"])

    added = 0
    for code, count in sorted(per_country.items()):
        if count >= TARGET_PER_COUNTRY:
            continue
        candidates = by_code.get(code, [])
        for city in candidates:
            if per_country[code] >= TARGET_PER_COUNTRY:
                break
            key = normalize(city["name"])
            if key in taken_names:
                continue
            taken_names.add(key)
            country_name = next(
                (row[1] for row in rows if row[2] == code), None
            )
            if country_name is None:
                continue
            rows.append((city["name"], country_name, code, round(city["lat"], 5), round(city["lon"], 5)))
            per_country[code] += 1
            added += 1

    lines = [
        "const List<WorldCity> kWorldCities = [",
    ]
    groups: dict[str, list[tuple[str, str, str, float, float]]] = {}
    for row in rows:
        groups.setdefault(row[2], []).append(row)
    for code in sorted(groups):
        lines.append(f"  // {code}")
        for name, country, ccode, lat, lon in groups[code]:
            lines.append(
                f"  WorldCity('{dart_string(name)}', '{dart_string(country)}', '{ccode}', {lat}, {lon}),"
            )
    lines.append("];")
    lines.append("")

    new_header = header.replace(
        "  final String name;\n  final String country;",
        "  final String name;\n  final String country;\n  /// ISO-3166 alpha-2, used to pick the country's default calculation method.\n  final String countryCode;",
    ).replace(
        "  const WorldCity(this.name, this.country, this.latitude, this.longitude);",
        "  const WorldCity(\n      this.name, this.country, this.countryCode, this.latitude, this.longitude);",
    )
    if new_header == header:
        print("header markers not found; aborting without writing")
        return 1

    DART_PATH.write_text(new_header + "\n".join(lines), encoding="utf-8")

    print(f"existing rows: {len(existing)}")
    print(f"added rows:    {added} from GeoNames cities15000")
    print(f"total rows:    {len(rows)} across {len(groups)} countries")
    thin = {c: n for c, n in sorted(per_country.items()) if n < TARGET_PER_COUNTRY}
    if thin:
        print(f"still under {TARGET_PER_COUNTRY}: {thin}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
