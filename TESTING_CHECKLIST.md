# Testing checklist

## Before you start

- Make a backup first: Settings → Backup & restore.
- On your phone, turn on **Alarms & reminders** for the app (Prayer time settings → "Allow exact alarm times"). Without it Android may deliver notifications up to an hour late, or drop one if the app reschedules meanwhile.
- **To test a future date:** phone Settings → Date & time → turn off automatic time, set the date, then close the app completely and reopen it. Turn automatic time back on afterwards. Anything you log while the date is changed stays in your history, so delete test entries or restore the backup.

## Dates for testing (app calendar, hijri adjustment 0)

| What | Set the phone to | Expected |
|---|---|---|
| White days (Sha'ban 13–15) | 21, 22, 23 Jan 2027 | Fasting is on Home all three days (22 and 23 are Friday and Saturday) |
| An ordinary day | 24 Jan 2027 (Sunday) | No fasting on Home |
| A week before Ramadan | 1 Feb 2027 | Ramadan reminder after Isha |
| Eve of Ramadan | 7 Feb 2027 | Reminder with the time suhoor ends |
| During Ramadan | 17 Feb 2027 | No fasting habit; taraweeh and khatma goal active |
| Eid al-Fitr | 9 Mar 2027 | No fasting, no taraweeh, Quran goal back to normal |
| Arafah | 15 May 2027 (Saturday) | Fasting on Home |
| Eid al-Adha | 16 May 2027 | No fasting |
| Tasu'a and Ashura | 14 and 15 Jun 2027 | Fasting on Home |

## Fasting

- [ ] Each date above behaves as described.
- [ ] Long-press Fasting in the side menu → Edit: untick "White days", then 22 Jan 2027 no longer shows it.
- [ ] With reminders on, set the date to 20 Jan 2027 just before Isha: after Isha you get "Fasting tomorrow" with the suhoor end time.
- [ ] Settings → Hijri date adjustment +1: the date on Home moves a day, and the fasting days move with it. Set it back.

## Days off and streaks

- [ ] Open Fasting and tap a non-fasting day: it turns on, tap again and it clears. There is no red "no".
- [ ] A non-fasting day between two completed fasts shows an outline with no fill, and the line stays joined.
- [ ] A missed Monday or Thursday turns red and breaks the streak.
- [ ] White days, Arafah, Tasu'a and Ashura have an amber dot. Missing one breaks nothing; fasting one adds to the streak. 22, 23 and 24 Dec 2026 are white days (the 24th is also a Thursday, so it is required).
- [ ] The same for a custom habit set to certain weekdays.

## Ramadan

- [ ] Side menu → Ramadan shows the days left and the start date.
- [ ] Turn on Quran khatma: the daily goal is 21. Change it to 42.
- [ ] On 17 Feb 2027 the Quran habit on Home shows 42 pages; log some and check the progress bar (counts towards 1208).
- [ ] Turn on Taraweeh: it is listed (Home, menu, statistics) only during Ramadan. No separate Khatma habit exists.
- [ ] On 9 Mar 2027 the Quran goal is 5 again (or your own goal).
- [ ] Turn "Reminders before Ramadan" off and on; tapping a reminder opens the Ramadan screen.

## Prayer times and notifications

- [ ] Times match your mosque for your city (try Oslo, a UK city, a German city).
- [ ] Prayer time settings → "Iqama times": change one; the prayer screen follows.
- [ ] Tap an "Iqama" line (it has a pencil): a sheet changes that prayer's iqama in steps of 5, and it stays after restarting.
- [ ] Prayer time settings → "Ask if you prayed": turn it on, tap the row and change the delay; the notice moves. Try "Different for each prayer".
- [ ] Set "Before iqama" to 10 minutes: the notice comes 10 minutes before and says 10.
- [ ] Turn on a prayer's adhan: it plays at prayer time. Try "Takbeer only".
- [ ] "Ask if you prayed" on: after iqama it asks whether you prayed; Yes and No are logged without opening the app.
- [ ] **Before iqama** (new, off by default): turn it on in Prayer time settings; you get a notice before the next iqama.
- [ ] Tap the "Before iqama" row: try Sound, Vibrate and Silent.
- [ ] Tick a prayer before its iqama: no "before iqama" notice for it.
- [ ] Don't open the app for two days: notifications keep arriving.
- [ ] Reboot the phone: notifications still arrive.

## Azkar

- [ ] Morning, evening, after-prayer, sleep and waking chapters open; order and counts are right.
- [ ] Counting moves to the next one by itself; finished ones change colour, including the number badge.
- [ ] The 100× ones open the tasbeeh counter, and swiping works there.
- [ ] Finishing morning or evening azkar ticks its habit.
- [ ] Tapping an azkar reminder opens that chapter.
- [ ] Non-Arabic language shows transliteration and translation.

## Tasbeeh

- [ ] Swiping beads counts, both from the menu and from the azkar book.
- [ ] Goal chips and dhikr presets work and are in your language.
- [ ] Bead styles unlock by streak; animation is smooth on your phone.

## Built-in habits and backup

- [ ] Prayers, Quran, morning/evening azkar and Fasting offer Archive but not Delete, and their names can't be changed (prayers and Quran).
- [ ] Archive morning azkar, then use the add button in the azkar book: it comes back with its history.
- [ ] Restore an old backup: all built-in habits appear, and a renamed Quran habit gets its name back.
- [ ] Back up and restore with Ramadan settings on: the khatma goal and taraweeh survive.

## Widgets and appearance

- [ ] A new widget takes the full screen width.
- [ ] Set widget transparency, lock and unlock the phone: it stays.
- [ ] Theme: System, Light and Dark all work; System follows the phone.
- [ ] Arabic layout is right-to-left and city names are in Arabic.
- [ ] Skim each language you can read for wording mistakes.

## After the Flutter and library upgrade

- [ ] Install over your current app: habits and history are still there.
- [ ] Habit icons look as before.
- [ ] Back up, share the file, and restore it.
- [ ] Choose a location on the map.
- [ ] Widget: add it, set transparency, lock and unlock.
- [ ] Adhan plays and reminders arrive, also after a reboot.
- [ ] Number entry dialog (Quran pages): the + and − buttons work.
- [ ] Restore keeps your Tasbeeh bead colour and pattern, and the unlocked ones stay unlocked.
