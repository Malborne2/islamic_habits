import 'package:hijri/hijri_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Days added to the calculated hijri date, for where the month starts by moon
/// sighting a day or two earlier or later than the Umm al-Qura calendar.
int kHijriOffset = 0;

const _offsetKey = 'HijriOffset';

Future<void> loadHijriOffset() async {
  final prefs = await SharedPreferences.getInstance();
  kHijriOffset = prefs.getInt(_offsetKey) ?? 0;
}

Future<void> saveHijriOffset(int days) async {
  kHijriOffset = days;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt(_offsetKey, days);
}

/// The hijri date shown for [date].
HijriCalendar hijriOf(DateTime date) =>
    HijriCalendar.fromDate(
        DateTime(date.year, date.month, date.day + kHijriOffset))
      // The weekday is that of [date], not of the shifted one.
      ..wkDay = date.weekday;
