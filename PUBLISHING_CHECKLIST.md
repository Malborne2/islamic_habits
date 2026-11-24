# Publishing checklist — Islamic Habits

**Last updated:** 24 November 2026
**Store:** Google Play
**Package:** `com.islamic.habits`
**Privacy policy:** https://malborne2.github.io/islamic_habits/privacy.html
**Support email:** grapplinghook73@proton.me

## Status at a glance

| Area | Status |
| --- | --- |
| Build & signing | ✅ Ready |
| Store listing & graphics | ✅ Ready — 9 languages + screenshot/icon assets |
| Privacy policy & declarations | ✅ Drafted and hosted |
| Play Console setup | 🟡 Identity verified — create the app entry and upload |
| Tablet/large-screen layout | ✅ Responsive two-pane layout implemented |
| Habit reordering | ✅ Drag handle + arrow buttons in All habits |
| Release notes (9 languages) | ✅ Ready in `store/release_notes/` |
| Promo video | ✅ Recorded from the emulator with seeded demo data |
| Android 15/16 edge-to-edge check | ⬜ Not done — one device is enough |
| Closed-beta bug reports | 🔴 3 confirmed — root-caused, not yet fixed |
| Closed testing (if required) | ⬜ Not started |
| Production release | ⬜ Not started |

---

## 1. Build and signing

- [x] `targetSdk 36` and `compileSdk 36`
- [x] Upload keystore at `C:/GitHub/key.jks` (alias `key`)
- [x] `android/key.properties` configured
- [x] `flutter build appbundle --release` succeeds
- [x] 16 KB page-size alignment verified
- [x] Release AAB builds (98.4 MB)
- [x] Back up the keystore and passwords somewhere safe
- [x] Build the final AAB with `versionCode 2` (`1.0.0+2`, adds habit reordering)
- [x] Package renamed to `com.islamic.habits` to match the Play Console app entry (AAB verified)

## 2. Store listing

- [x] App name: `Islamic Habits: Prayer & Quran`
- [x] Short description
- [x] Full description
- [x] Arabic listing copy
- [x] Urdu, Persian, and Indonesian listing copy
- [x] Finnish, Japanese, Norwegian, and Swedish listing copy
- [ ] Add all 9 languages to the Play store listing (required before release notes accept them)
- [x] 512×512 icon
- [x] 1024×500 feature graphic, translated into all 9 languages (`store/feature_graphics/`)
- [x] 5 phone screenshots (1080×1920) in all 9 languages (`store/screenshots/<lang>/`)
- [x] Contact email
- [x] Website / landing page
- [x] Privacy policy URL
- [x] Urdu, Persian, and Indonesian listings
- [x] Tablet-optimized layout (responsive home, stats, habit detail, Tasbeeh picker)
- [x] Release notes for all 9 languages (`store/release_notes/`, named by Play tag, plus `all_languages.txt`)
- [x] All-language copy-paste sheet (`store/play_console_copy_paste.md`): app name, short and full description for all 9 languages
- [x] Promo video recorded from the emulator with seeded demo data (`store/promo_video_720x1600.mp4`, 67 s, captioned)
- [ ] Upload the promo video to YouTube (public or unlisted) and paste the URL into the listing
- [ ] 7-inch and 10-inch tablet screenshots (optional)

## 3. Privacy and declarations

- [x] Privacy policy written
- [x] Privacy policy hosted on GitHub Pages
- [x] Contact email on the policy
- [x] Data safety answer key
- [x] Content rating answer key
- [x] Ads: No
- [x] App access: no login required
- [x] Target audience: 13+
- [ ] Enter all of the above into Play Console

## 4. Play Console setup

- [x] Create Google Play Developer account ($25 one-time)
- [ ] Complete identity verification — **in progress, waiting on Google**
- [ ] Create the app entry: name, package, default language, free
- [ ] Enable Play App Signing
- [ ] Upload the AAB to **Internal testing**
- [ ] Install from the internal-testing link and smoke test
- [ ] Complete **App content**: privacy policy, ads, access, content rating, target audience, data safety
- [ ] Fill the **Main store listing**
- [ ] Check account type and creation date
- [ ] If personal account created after 13 Nov 2023: recruit at least 12 testers
- [ ] Run **Closed testing** for 14 continuous days
- [ ] Apply for **Production** access
- [ ] Roll out to 20%, watch vitals, then increase

## 5. Device testing

> `targetSdk 36` is a behavior target, not a minimum OS. `minSdk 24` means the app installs on **Android 7.0 and newer**, so testers on older phones are fine. The Android 15/16 check is only about new OS behavior (mainly edge-to-edge), and one device or emulator covers it.

- [ ] Android 8/9 (minimum supported)
- [ ] Android 12 exact-alarm permission
- [ ] Android 13 notification permission
- [ ] Android 14 exact alarm denied by default
- [ ] Android 15/16 edge-to-edge layout — **one device is enough; other testers can use older versions**
- [ ] Widget countdown and next-prayer change with the app closed
- [ ] Arabic RTL layout
- [ ] Backup export and restore
- [ ] Map picker and OpenStreetMap attribution

## 6. Closed-beta bug reports

All three are fixed in source and verified by `flutter analyze` (clean apart from
six pre-existing `Radio` deprecations) and a debug build.

- [x] **Arabic numerals don't reach every Home number.** The ring percentage and the number-habit fraction were built from raw interpolated strings, which are always Western digits, so `localizeDigits` (which only stripped Intl's Eastern digits) never applied to them. `localizeDigits` in `lib/utility/numeral_settings.dart` is now bidirectional — Eastern→Western when the option is off, Western→Eastern when it is on — so one helper serves both Intl-formatted and interpolated values. Applied to the ring, the habit fraction, the "today" summary, the longest-streak line and the countdown. **Verified on the emulator:** Arabic with Eastern numerals on shows `٠ / ٨`, `%٠`, `٥ س ٨ د`, `٥ صفحات`; with the option off the same strings show `0 / 8`, `0%`, Western dates and times.
- [x] **Widget shows no text in Arabic on a real phone.** Every TextView in `widget_prayer_times.xml` and `widget_prayer_times_5x1.xml` now uses `maxLines="1"` plus `autoSizeTextType="uniform"` with a per-label floor (names 6sp, times 8sp, headers 7sp), and the cell labels are `match_parent` + centred instead of `wrap_content`, so long Arabic names shrink to fit the cell rather than being drawn past its edge. Applied by `tools/prayer_times/autosize_widget_layouts.py`. Note: auto-size is a framework attribute from API 26; below that the fixed size still applies. **Build-verified only** — the debug and release APKs compile with the new attributes, but placement could not be automated on the emulator (its touch input mapper is disabled, so adb can only tap and scroll; the launcher needs a real hold-then-drag), so this one still needs a 10-second check on your phone.
- [x] **"Takbeer only" still plays the full adhan.** Two independent causes, both fixed:
  1. The adhan channel was deleted and re-created under the *same* channel ID, and Android keeps a channel's original sound in that case. Each voice/Takbeer combination now gets its own ID (`prayer_adhan_<voice>_<full|takbeer>`) and the previous variant is deleted, so exactly one "Prayer Adhan" entry remains but the sound actually changes. `scheduleTodayReminders` uses the same ID function.
  2. `adhan_03_takbeer.mp3` and `adhan_04_takbeer.mp3` declared the full recording's duration (2:54 / 3:17) while holding 0:37 / 1:19 at 51–53 kbps. Their audio is a byte-exact prefix of the full file (correlation 1.00), so nothing was lost; both were re-cut from the full recording at 128 kbps and now report their real length.
  - Open question: `android/app/ADHAN_AUDIO_README.md` listed cut points (17/21/27/33/28/26/31/20 s) that match none of the eight files (actual 35/44/37/79/44/57/61/48 s). Treat that list as stale; voice 4 at 1:19 is the outlier and deserves a listen before any shortening.

## 7. Planned features (not started)

- [ ] Arabic numeral setting applies to **every** number in the app (covered by the Home bug above)
- [ ] Prayer times screen redesign — larger type and better use of space, Mawaqeet-style sizing/placement, existing theme colours unchanged
- [ ] Theme control: three-way Light / Dark / System, defaulting to **System**
- [ ] Azkar booklet from Hisn al-Muslim (morning, evening, other categories) — offline text, categories TBD
- [ ] Built-in habits that link to app features (e.g. a Tasbeeh habit that reads the Tasbeeh counter) — design only, not built
- [ ] Optional remote prayer times — research done (see "Needs your input"); local calculation stays the default
- [ ] Prayer-time accuracy — decided design (not built): ship a **static country→method table** and auto-select from the device on first run instead of the hardcoded Qatar default. Keys: ISO-2 → Fajr/Isha angle (or Isha interval), madhab, optional per-prayer offsets. Source: harvested once from AlAdhan's own auto-selection (~200 keyless calls, 12 req/s), frozen in the app — no runtime API dependency, no network permission, no privacy disclosure.
  - Auto-detect order (no runtime permission): manual choice (sticky) → onboarding city picker (reuses the bundled `kWorldCities` list) → SIM/network country as a pre-fill → MWL. IP geolocation dropped: with a city chosen it is unnecessary.
  - **Do not harvest the table from AlAdhan.** Its auto-selected method follows its own broken geocoder (Berlin, Vienna, Brussels, Bern all resolve to Paris coords and get UOIF; Andorra → Algiers → Algeria; Canberra → Jakarta → Kemenag). Its `meta.method.params` and `meta.offset` fields are still useful as a cross-check, and its `offset` map is how a national *temkin* is expressed (Morocco Dhuhr/Maghrib +5; explains the 5–7 min Istanbul gap).
  - Use the `mawaqit` package's `default_calculation_settings(country)` (75 curated countries, Apache-2.0, no token) plus a hand-filled regional assignment for the rest; spot-check against national timetables before shipping.
  - City list: extend the existing 370-city `kWorldCities` (110 countries, 8 locales) rather than replacing it with GeoNames — add an ISO `countryCode` field and top up the thin countries (Morocco 2, Egypt 2, France 3 vs Germany 90). See `tools/prayer_times/README.md`.
  - Store a `settingsSource = auto | manual` flag so a manual change is never overwritten.
  - Add a visible "Times for <city> · Change" chip on the prayer card so a wrong guess is one tap to fix.
  - Gaps AlAdhan leaves open: Hanafi Asr for PK/IN/BD/AF (defaults to Shafi), and high-latitude rule (always angle-based).
  - Verified parity of local calculation vs AlAdhan's auto pick: 0–1 min in 7 of 9 cities; Istanbul differs 5–7 min (Diyanet *temkin* offsets, expressible as per-prayer offsets), Casablanca differs 60 min only because AlAdhan uses UTC+0 for Morocco where the phone correctly uses UTC+1.
  - Advanced controls (angles, madhab, offsets, high-latitude rule) stay behind an "Advanced" section.

## 8. Legal and rights

- [x] Confirm distribution rights for all 8 Adhan recordings
- [ ] GPLv3 compliance (source code is public)
- [ ] Decide what developer name/address will be public on Play
- [ ] EU DSA trader/non-trader declaration (if distributing in the EU)

## 9. After launch

- [ ] Add the Google Play link to the landing page
- [ ] Monitor Android vitals and reviews
- [ ] Plan the next release with `versionCode 2`

---

## Needs your input

- [ ] Play Console account type and creation date (personal vs organization)
- [ ] Public developer name/address you want shown
- [ ] Whether to add tablet screenshots for the store
- [ ] Whether to offer optional mosque/city prayer times on top of the offline calculation (the MAWAQIT official API needs written authorization — their Home Assistant integration is an authorized client; scrapers are fragile; AlAdhan is the free keyless fallback)

## Current next action

**Create the app entry in Play Console** (`com.islamic.habits`), upload `build/app/outputs/bundle/release/app-release.aab` to Internal testing, then paste the nine listings from `store/play_console_copy_paste.md`. Upload `store/promo_video_720x1600.mp4` to YouTube first so the video URL is ready when you fill the main store listing.
