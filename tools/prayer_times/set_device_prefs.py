"""Switch the installed app's language / numeral setting on the emulator.

Flutter stores SharedPreferences in
/data/data/com.islamic.habits/shared_prefs/FlutterSharedPreferences.xml.
Editing that file and restarting the activity is the only way to change the
app language without tapping through onboarding, and it needs root.

Usage:
    python tools/prayer_times/set_device_prefs.py ar eastern
    python tools/prayer_times/set_device_prefs.py en western
"""

from __future__ import annotations

import re
import subprocess
import sys

PACKAGE = "com.islamic.habits"
PREFS = f"/data/data/{PACKAGE}/shared_prefs/FlutterSharedPreferences.xml"


def adb(*args: str) -> str:
    result = subprocess.run(["adb", *args], capture_output=True, text=True, errors="replace")
    return result.stdout


def main(argv: list[str]) -> int:
    if len(argv) != 3:
        print(__doc__)
        return 2
    language, numerals = argv[1], argv[2]

    adb("root")
    adb("wait-for-device")
    uid = adb("shell", "stat", "-c", "%u", f"/data/data/{PACKAGE}").strip()

    xml = adb("shell", "cat", PREFS)
    if "<?xml" not in xml:
        print("could not read preferences; is the app installed and rooted?")
        return 1

    def put_string(source: str, key: str, value: str) -> str:
        pattern = rf'(<string name="flutter\.{key}"[^>]*>)[^<]*(</string>)'
        if re.search(pattern, source):
            return re.sub(pattern, rf"\g<1>{value}\g<2>", source)
        return source.replace("</map>", f'    <string name="flutter.{key}">{value}</string>\n</map>')

    def put_bool(source: str, key: str, value: bool) -> str:
        pattern = rf'(<boolean name="flutter\.{key}" value=")[^"]*(")'
        if re.search(pattern, source):
            return re.sub(pattern, rf"\g<1>{str(value).lower()}\g<2>", source)
        return source.replace(
            "</map>", f'    <boolean name="flutter.{key}" value="{str(value).lower()}" />\n</map>'
        )

    xml = put_string(xml, "LanguageCode", language)
    xml = put_bool(xml, "UseEasternArabicNumerals", numerals == "eastern")

    adb("shell", "am", "force-stop", PACKAGE)
    local = r"C:\Users\Ibrahim\AppData\Local\Temp\opencode\FlutterSharedPreferences.xml"
    with open(local, "w", encoding="utf-8") as handle:
        handle.write(xml)
    adb("push", local, PREFS)
    adb("shell", "chown", f"{uid}:{uid}", PREFS)
    adb("shell", "chmod", "660", PREFS)
    adb("shell", "am", "start", "-n", f"{PACKAGE}/.MainActivity")
    print(f"language={language} easternNumerals={numerals == 'eastern'} (uid {uid})")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
