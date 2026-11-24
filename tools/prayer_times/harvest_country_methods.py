"""Harvest AlAdhan's own per-country method selection into a static table.

AlAdhan's `timingsByCity` picks the calculation method from the country when
no `method` parameter is sent. That pick is exactly the lookup table we want
to ship for offline defaults, so this script asks the API once per country
and freezes the answer.

Written for review only: nothing here is wired into the app.

Usage:
    python tools/prayer_times/harvest_country_methods.py

Outputs (next to this file):
    country_methods.json   clean table, one row per country
    country_methods_raw.json  every raw response, for auditing
"""

from __future__ import annotations

import json
import pathlib
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

HERE = pathlib.Path(__file__).resolve().parent
DATE = "01-01-2027"  # fixed and outside Ramadan, so Umm al-Qura shows 90 not 120
SLEEP = 0.14  # AlAdhan allows 12 req/s; stay under it

# ISO 3166-1 alpha-2 -> (probe city, country name as the geocoder expects it)
COUNTRIES: dict[str, tuple[str, str]] = {
    "AF": ("Kabul", "Afghanistan"),
    "AL": ("Tirana", "Albania"),
    "DZ": ("Algiers", "Algeria"),
    "AD": ("Andorra la Vella", "Andorra"),
    "AO": ("Luanda", "Angola"),
    "AG": ("Saint John's", "Antigua and Barbuda"),
    "AR": ("Buenos Aires", "Argentina"),
    "AM": ("Yerevan", "Armenia"),
    "AU": ("Canberra", "Australia"),
    "AT": ("Vienna", "Austria"),
    "AZ": ("Baku", "Azerbaijan"),
    "BS": ("Nassau", "Bahamas"),
    "BH": ("Manama", "Bahrain"),
    "BD": ("Dhaka", "Bangladesh"),
    "BB": ("Bridgetown", "Barbados"),
    "BY": ("Minsk", "Belarus"),
    "BE": ("Brussels", "Belgium"),
    "BZ": ("Belmopan", "Belize"),
    "BJ": ("Porto-Novo", "Benin"),
    "BT": ("Thimphu", "Bhutan"),
    "BO": ("La Paz", "Bolivia"),
    "BA": ("Sarajevo", "Bosnia and Herzegovina"),
    "BW": ("Gaborone", "Botswana"),
    "BR": ("Brasilia", "Brazil"),
    "BN": ("Bandar Seri Begawan", "Brunei"),
    "BG": ("Sofia", "Bulgaria"),
    "BF": ("Ouagadougou", "Burkina Faso"),
    "BI": ("Gitega", "Burundi"),
    "CV": ("Praia", "Cape Verde"),
    "KH": ("Phnom Penh", "Cambodia"),
    "CM": ("Yaounde", "Cameroon"),
    "CA": ("Ottawa", "Canada"),
    "CF": ("Bangui", "Central African Republic"),
    "TD": ("N'Djamena", "Chad"),
    "CL": ("Santiago", "Chile"),
    "CN": ("Beijing", "China"),
    "CO": ("Bogota", "Colombia"),
    "KM": ("Moroni", "Comoros"),
    "CG": ("Brazzaville", "Congo"),
    "CD": ("Kinshasa", "Democratic Republic of the Congo"),
    "CR": ("San Jose", "Costa Rica"),
    "CI": ("Yamoussoukro", "Ivory Coast"),
    "HR": ("Zagreb", "Croatia"),
    "CU": ("Havana", "Cuba"),
    "CY": ("Nicosia", "Cyprus"),
    "CZ": ("Prague", "Czechia"),
    "DK": ("Copenhagen", "Denmark"),
    "DJ": ("Djibouti", "Djibouti"),
    "DM": ("Roseau", "Dominica"),
    "DO": ("Santo Domingo", "Dominican Republic"),
    "EC": ("Quito", "Ecuador"),
    "EG": ("Cairo", "Egypt"),
    "SV": ("San Salvador", "El Salvador"),
    "GQ": ("Malabo", "Equatorial Guinea"),
    "ER": ("Asmara", "Eritrea"),
    "EE": ("Tallinn", "Estonia"),
    "SZ": ("Mbabane", "Eswatini"),
    "ET": ("Addis Ababa", "Ethiopia"),
    "FJ": ("Suva", "Fiji"),
    "FI": ("Helsinki", "Finland"),
    "FR": ("Paris", "France"),
    "GA": ("Libreville", "Gabon"),
    "GM": ("Banjul", "Gambia"),
    "GE": ("Tbilisi", "Georgia"),
    "DE": ("Berlin", "Germany"),
    "GH": ("Accra", "Ghana"),
    "GR": ("Athens", "Greece"),
    "GD": ("Saint George's", "Grenada"),
    "GT": ("Guatemala City", "Guatemala"),
    "GN": ("Conakry", "Guinea"),
    "GW": ("Bissau", "Guinea-Bissau"),
    "GY": ("Georgetown", "Guyana"),
    "HT": ("Port-au-Prince", "Haiti"),
    "HN": ("Tegucigalpa", "Honduras"),
    "HU": ("Budapest", "Hungary"),
    "IS": ("Reykjavik", "Iceland"),
    "IN": ("New Delhi", "India"),
    "ID": ("Jakarta", "Indonesia"),
    "IR": ("Tehran", "Iran"),
    "IQ": ("Baghdad", "Iraq"),
    "IE": ("Dublin", "Ireland"),
    "IT": ("Rome", "Italy"),
    "JM": ("Kingston", "Jamaica"),
    "JP": ("Tokyo", "Japan"),
    "JO": ("Amman", "Jordan"),
    "KZ": ("Astana", "Kazakhstan"),
    "KE": ("Nairobi", "Kenya"),
    "KI": ("Tarawa", "Kiribati"),
    "XK": ("Pristina", "Kosovo"),
    "KW": ("Kuwait City", "Kuwait"),
    "KG": ("Bishkek", "Kyrgyzstan"),
    "LA": ("Vientiane", "Laos"),
    "LV": ("Riga", "Latvia"),
    "LB": ("Beirut", "Lebanon"),
    "LS": ("Maseru", "Lesotho"),
    "LR": ("Monrovia", "Liberia"),
    "LY": ("Tripoli", "Libya"),
    "LI": ("Vaduz", "Liechtenstein"),
    "LT": ("Vilnius", "Lithuania"),
    "LU": ("Luxembourg", "Luxembourg"),
    "MG": ("Antananarivo", "Madagascar"),
    "MW": ("Lilongwe", "Malawi"),
    "MY": ("Kuala Lumpur", "Malaysia"),
    "MV": ("Male", "Maldives"),
    "ML": ("Bamako", "Mali"),
    "MT": ("Valletta", "Malta"),
    "MH": ("Majuro", "Marshall Islands"),
    "MR": ("Nouakchott", "Mauritania"),
    "MU": ("Port Louis", "Mauritius"),
    "MX": ("Mexico City", "Mexico"),
    "FM": ("Palikir", "Micronesia"),
    "MD": ("Chisinau", "Moldova"),
    "MC": ("Monaco", "Monaco"),
    "MN": ("Ulaanbaatar", "Mongolia"),
    "ME": ("Podgorica", "Montenegro"),
    "MA": ("Rabat", "Morocco"),
    "MZ": ("Maputo", "Mozambique"),
    "MM": ("Naypyidaw", "Myanmar"),
    "NA": ("Windhoek", "Namibia"),
    "NR": ("Yaren", "Nauru"),
    "NP": ("Kathmandu", "Nepal"),
    "NL": ("Amsterdam", "Netherlands"),
    "NZ": ("Wellington", "New Zealand"),
    "NI": ("Managua", "Nicaragua"),
    "NE": ("Niamey", "Niger"),
    "NG": ("Abuja", "Nigeria"),
    "KP": ("Pyongyang", "North Korea"),
    "MK": ("Skopje", "North Macedonia"),
    "NO": ("Oslo", "Norway"),
    "OM": ("Muscat", "Oman"),
    "PK": ("Islamabad", "Pakistan"),
    "PW": ("Ngerulmud", "Palau"),
    "PS": ("Ramallah", "Palestine"),
    "PA": ("Panama City", "Panama"),
    "PG": ("Port Moresby", "Papua New Guinea"),
    "PY": ("Asuncion", "Paraguay"),
    "PE": ("Lima", "Peru"),
    "PH": ("Manila", "Philippines"),
    "PL": ("Warsaw", "Poland"),
    "PT": ("Lisbon", "Portugal"),
    "QA": ("Doha", "Qatar"),
    "RO": ("Bucharest", "Romania"),
    "RU": ("Moscow", "Russia"),
    "RW": ("Kigali", "Rwanda"),
    "KN": ("Basseterre", "Saint Kitts and Nevis"),
    "LC": ("Castries", "Saint Lucia"),
    "VC": ("Kingstown", "Saint Vincent and the Grenadines"),
    "WS": ("Apia", "Samoa"),
    "SM": ("San Marino", "San Marino"),
    "ST": ("Sao Tome", "Sao Tome and Principe"),
    "SA": ("Riyadh", "Saudi Arabia"),
    "SN": ("Dakar", "Senegal"),
    "RS": ("Belgrade", "Serbia"),
    "SC": ("Victoria", "Seychelles"),
    "SL": ("Freetown", "Sierra Leone"),
    "SG": ("Singapore", "Singapore"),
    "SK": ("Bratislava", "Slovakia"),
    "SI": ("Ljubljana", "Slovenia"),
    "SB": ("Honiara", "Solomon Islands"),
    "SO": ("Mogadishu", "Somalia"),
    "ZA": ("Pretoria", "South Africa"),
    "KR": ("Seoul", "South Korea"),
    "SS": ("Juba", "South Sudan"),
    "ES": ("Madrid", "Spain"),
    "LK": ("Colombo", "Sri Lanka"),
    "SD": ("Khartoum", "Sudan"),
    "SR": ("Paramaribo", "Suriname"),
    "SE": ("Stockholm", "Sweden"),
    "CH": ("Bern", "Switzerland"),
    "SY": ("Damascus", "Syria"),
    "TW": ("Taipei", "Taiwan"),
    "TJ": ("Dushanbe", "Tajikistan"),
    "TZ": ("Dodoma", "Tanzania"),
    "TH": ("Bangkok", "Thailand"),
    "TL": ("Dili", "Timor-Leste"),
    "TG": ("Lome", "Togo"),
    "TO": ("Nuku'alofa", "Tonga"),
    "TT": ("Port of Spain", "Trinidad and Tobago"),
    "TN": ("Tunis", "Tunisia"),
    "TR": ("Ankara", "Turkey"),
    "TM": ("Ashgabat", "Turkmenistan"),
    "TV": ("Funafuti", "Tuvalu"),
    "UG": ("Kampala", "Uganda"),
    "UA": ("Kyiv", "Ukraine"),
    "AE": ("Abu Dhabi", "United Arab Emirates"),
    "GB": ("London", "United Kingdom"),
    "US": ("New York", "United States"),
    "UY": ("Montevideo", "Uruguay"),
    "UZ": ("Tashkent", "Uzbekistan"),
    "VU": ("Port Vila", "Vanuatu"),
    "VA": ("Vatican City", "Vatican City"),
    "VE": ("Caracas", "Venezuela"),
    "VN": ("Hanoi", "Vietnam"),
    "YE": ("Sanaa", "Yemen"),
    "ZM": ("Lusaka", "Zambia"),
    "ZW": ("Harare", "Zimbabwe"),
}


def fetch(iso: str, city: str, country: str) -> tuple[dict | None, str | None]:
    query = urllib.parse.urlencode({"city": city, "country": country, "date": DATE})
    url = f"https://api.aladhan.com/v1/timingsByCity?{query}"
    req = urllib.request.Request(url, headers={"User-Agent": "islamic-habits-table-harvest/1.0"})

    last = None
    for attempt in range(4):
        try:
            with urllib.request.urlopen(req, timeout=45) as resp:
                payload = json.loads(resp.read().decode("utf-8"))
            if payload.get("code") != 200:
                return None, f"api code {payload.get('code')}: {payload.get('status')}"
            return payload, None
        except (urllib.error.URLError, TimeoutError, json.JSONDecodeError) as exc:
            last = str(exc)
            time.sleep(1.0 + attempt)
    return None, last


def main() -> int:
    # Method names include non-ASCII (e.g. Diyanet), which the Windows console
    # codepage cannot encode.
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except (AttributeError, OSError):
        pass

    rows: dict[str, dict] = {}
    raw: dict[str, dict] = {}
    failures: dict[str, str] = {}

    total = len(COUNTRIES)
    for index, (iso, (city, country)) in enumerate(sorted(COUNTRIES.items()), start=1):
        payload, error = fetch(iso, city, country)
        print(f"[{index:>3}/{total}] {iso} {country:<34}", end="", flush=True)

        if payload is None:
            print(f" FAIL ({error})")
            failures[iso] = str(error)
            time.sleep(SLEEP)
            continue

        meta = payload["data"]["meta"]
        method = meta.get("method") or {}
        params = method.get("params") or {}
        isha = params.get("Isha")
        rows[iso] = {
            "country": country,
            "probe_city": city,
            "method_id": method.get("id"),
            "method": method.get("name"),
            "fajr_angle": params.get("Fajr"),
            "isha_angle": isha if isinstance(isha, (int, float)) else None,
            "isha_interval": isha if isinstance(isha, str) else 0,
            "school": meta.get("school"),
            "latitude_adjustment": meta.get("latitudeAdjustmentMethod"),
            "midnight_mode": meta.get("midnightMode"),
            "offsets": meta.get("offset"),
            "timezone": meta.get("timezone"),
            "resolved": method.get("location"),
        }
        raw[iso] = payload
        print(f" method={method.get('id')} {method.get('name')}")
        time.sleep(SLEEP)

    out = {
        "note": "AlAdhan auto-selected method per country (no `method` param sent). "
                "Frozen snapshot for offline defaults; not wired into the app.",
        "source": "https://api.aladhan.com/v1/timingsByCity",
        "probe_date": DATE,
        "country_count": len(rows),
        "failures": failures,
        "countries": dict(sorted(rows.items())),
    }

    (HERE / "country_methods.json").write_text(json.dumps(out, indent=2, ensure_ascii=False), encoding="utf-8")
    (HERE / "country_methods_raw.json").write_text(json.dumps(raw, indent=2, ensure_ascii=False), encoding="utf-8")

    print()
    print(f"resolved {len(rows)}/{total} countries; {len(failures)} failures")
    if failures:
        for iso, err in sorted(failures.items()):
            print(f"  {iso}: {err}")
    return 0 if rows else 1


if __name__ == "__main__":
    sys.exit(main())
