# Prayer-time data tooling

## Status: AlAdhan's auto-selected method table is not usable

`harvest_country_methods.py` asks `api.aladhan.com/v1/timingsByCity` for every
country without a `method` parameter, on the theory that the API picks a
sensible method per country and we can freeze that as our offline default.

**It does pick one, but from the wrong coordinates.** AlAdhan's geocoder
resolves many capitals to a fallback city, so the method follows the fallback
rather than the country:

| Probe | Method returned | Coordinates AlAdhan actually used |
|---|---|---|
| Berlin, Germany | 12 UOIF | 48.8566, 2.3522 — **Paris** |
| Vienna, Austria | 12 UOIF | 48.8566, 2.3522 — **Paris** |
| Brussels, Belgium | 12 UOIF | 48.8566, 2.3522 — **Paris** |
| Bern, Switzerland | 12 UOIF | 48.8566, 2.3522 — **Paris** |
| Andorra la Vella, Andorra | 19 Algeria | 36.7538, 3.0588 — **Algiers** |
| Canberra, Australia | 20 Kemenag | -6.2088, 106.8456 — **Jakarta** |
| Tirana, Albania | 18 Tunisia | 36.8065, 10.1815 — **Tunis** |

The timezone in each response is correct while the coordinates are not, so the
country is known but the method is chosen from a substitute location. Any table
harvested this way would ship UOIF to Germany and Algeria to Andorra.

**Useful parts of the response, worth reusing anyway:**

- `meta.method.params` — the Fajr/Isha angles actually applied (e.g. Morocco 19/17)
- `meta.offset` — per-prayer minute offsets, which is how a national authority's
  *temkin* is expressed (Morocco: Dhuhr +5, Maghrib +5; Turkey uses the same
  mechanism, which explains the 5–7 min Istanbul gap in the parity test)
- `meta.school`, `meta.latitudeAdjustmentMethod`, `meta.midnightMode`

## Better source

`mawaqit` (official PyPI package, Apache-2.0) ships `default_calculation_settings(country)`,
a curated 75-country table with no API token. It is sane where AlAdhan's geocoding
is not (FR → 15°/15°, MA → 19°/17°, DZ → 18°/17°, TR → 18/17, PK/IN/BD/AF → Hanafi Asr,
US/CA → ISNA, SA → Umm al-Qura, AE → Gulf). Countries it does not cover need a
regional assignment by hand, and its own numbers should be spot-checked against a
national authority timetable before shipping.

## The city list already exists

`lib/utility/world_cities.dart` already bundles **370 cities across 110 countries**
with per-locale names for 8 locales (`world_cities_i18n.dart`), search, and a map
picker fallback. It is unevenly distributed (Germany 90, Sudan 36, Norway 35,
Finland 32; Morocco 2, Egypt 2, France 3) and has **no ISO country code**, which is
what a country→method lookup needs. Extending it — add `countryCode`, top up the
thin countries — is cheaper than replacing it with GeoNames, which would mean
re-translating everything and would add ~1.5 MB.
