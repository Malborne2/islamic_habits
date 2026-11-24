"""Build a country -> calculation-method table from the `mawaqit` package.

Why this source: MAWAQIT's official PyPI library ships a curated 75-country
mapping (`_METHOD_OF_COUNTRY`) plus the angles behind each method. It is
Apache-2.0 code, needs no API token, and is sane where AlAdhan's geocoder-based
auto-selection is not (see README.md).

Review artefact only: nothing here is wired into the app.

Usage:
    pip install mawaqit
    python tools/prayer_times/build_country_methods.py
"""

from __future__ import annotations

import json
import pathlib
import sys
from importlib.metadata import version

from mawaqit._calculation import methods as mawaqit_methods

HERE = pathlib.Path(__file__).resolve().parent

# Angle signatures of the 13 presets our Dart `adhan` package can express,
# so the table can name an enum value wherever one exists.
ADHAN_PRESETS: dict[str, tuple[float, float | None, int]] = {
    "muslim_world_league": (18.0, 17.0, 0),
    "egyptian": (19.5, 17.5, 0),
    "karachi": (18.0, 18.0, 0),
    "umm_al_qura": (18.5, None, 90),
    "dubai": (18.2, 18.2, 0),
    "north_america": (15.0, 15.0, 0),
    "kuwait": (18.0, 17.5, 0),
    "qatar": (18.0, None, 90),
    "singapore": (20.0, 18.0, 0),
    "turkey": (18.0, 17.0, 0),
    "tehran": (17.7, 14.0, 0),
}

# MAWAQIT keys that mean the same thing as an `adhan` preset.
# `None` means "not a named preset: use explicit angles".
KEY_ALIASES: dict[str, str | None] = {
    "muslims_of_france": None,
    "angle_15": None,
    "morocco": None,
    "russia": None,
    "egypt": "egyptian",
    "moonsighting_committee": "moon_sighting_committee",
    "north_america": "north_america",
    "muslim_world_league": "muslim_world_league",
    "umm_al_qura": "umm_al_qura",
    "karachi": "karachi",
    "kuwait": "kuwait",
    "qatar": "qatar",
    "singapore": "singapore",
    "turkey": "turkey",
    "tehran": "tehran",
}

# Names to show in the picker when no `adhan` preset matches.
UI_LABELS = {
    "muslims_of_france": "France 12°",
    "angle_15": "France 15°",
    "morocco": "Morocco 19°/17°",
    "russia": "Russia 16°/15°",
    "algeria": "Algeria 18°/17°",
    "gulf": "Gulf 18.2°",
}


def signature(angles) -> tuple[float, float | None, int]:
    if angles.isha_angle is None:
        return (float(angles.fajr_angle), None, int(angles.isha_minutes_after_maghrib or 0))
    return (float(angles.fajr_angle), float(angles.isha_angle), 0)


def match_preset(sig: tuple[float, float | None, int]) -> str | None:
    for name, preset in ADHAN_PRESETS.items():
        if preset == sig:
            return name
    return None


def main() -> int:
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except (AttributeError, OSError):
        pass

    mapping: dict[str, str] = dict(mawaqit_methods._METHOD_OF_COUNTRY)
    hanafi = set(mawaqit_methods._HANAFI_COUNTRIES)
    angles_by_key = dict(mawaqit_methods.CALCULATION_METHODS)

    methods_out: dict[str, dict] = {}
    for key, angles in angles_by_key.items():
        sig = signature(angles)
        if key in ADHAN_PRESETS:
            preset: str | None = key
        elif key in KEY_ALIASES:
            preset = KEY_ALIASES[key]
        else:
            preset = match_preset(sig)
        methods_out[key] = {
            "fajr_angle": sig[0],
            "isha_angle": sig[1],
            "isha_interval": sig[2],
            "adhan_preset": preset,
            "numeric_equivalent": match_preset(sig),
            "ui_label": UI_LABELS.get(key),
            "needs_custom_angles": preset is None,
        }

    countries_out = {}
    for iso, key in sorted(mapping.items()):
        countries_out[iso] = {
            "method": key,
            "madhab": "hanafi" if iso in hanafi else "shafi",
            "high_latitude_rule": "twilight_angle",
        }

    payload = {
        "note": "Country -> calculation method, taken from the `mawaqit` PyPI package "
                "(Apache-2.0). Review artefact; not wired into the app. Spot-check "
                "against national authority timetables before shipping.",
        "source": f"mawaqit {version('mawaqit')}",
        "country_count": len(countries_out),
        "method_count": len(methods_out),
        "methods": methods_out,
        "countries": countries_out,
        "uncovered_countries": (
            "Every ISO-3166 country NOT in this table has no curated default; the app "
            "should fall back to muslim_world_league there."
        ),
    }

    out_path = HERE / "country_methods.json"
    out_path.write_text(json.dumps(payload, indent=2, ensure_ascii=False), encoding="utf-8")

    print(f"mawaqit {version('mawaqit')}: {len(countries_out)} countries, {len(methods_out)} methods")
    print(f"wrote {out_path.relative_to(HERE.parent.parent)}")
    print()
    print(f"{'method':<26}{'fajr':>6}{'isha':>7}{'interval':>9}  adhan preset")
    print("-" * 70)
    for key, data in sorted(methods_out.items()):
        isha = "-" if data["isha_angle"] is None else f"{data['isha_angle']:g}"
        preset = data["adhan_preset"] or "custom angles"
        print(f"{key:<26}{data['fajr_angle']:>6g}{isha:>7}{data['isha_interval']:>9}  {preset}")

    by_method = {}
    for iso, data in countries_out.items():
        by_method.setdefault(data["method"], []).append(iso)
    print()
    for key, isos in sorted(by_method.items(), key=lambda kv: -len(kv[1])):
        print(f"{key:<26}{len(isos):>3}  {' '.join(isos)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
