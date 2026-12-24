import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

// The hijri package only knows English and Arabic names, so other languages
// format in English and have the names swapped afterwards.
const List<String> _english = [
  'Muharram', 'Safar', "Rabi' Al-Awwal", "Rabi' Al-Thani", //
  'Jumada Al-Awwal', 'Jumada Al-Thani', 'Rajab', "Sha'aban", //
  'Ramadan', 'Shawwal', "Dhu Al-Qi'dah", 'Dhu Al-Hijjah',
];

const Map<String, List<String>> _months = {
  'fa': [
    'محرم', 'صفر', 'ربیع‌الاول', 'ربیع‌الثانی', 'جمادی‌الاول', 'جمادی‌الثانی', //
    'رجب', 'شعبان', 'رمضان', 'شوال', 'ذی‌القعده', 'ذی‌الحجه',
  ],
  'ur': [
    'محرم', 'صفر', 'ربیع الاول', 'ربیع الثانی', 'جمادی الاول', 'جمادی الثانی', //
    'رجب', 'شعبان', 'رمضان', 'شوال', 'ذوالقعدہ', 'ذوالحجہ',
  ],
  'ja': [
    'ムハッラム', 'サファル', 'ラビー・アル＝アウワル', 'ラビー・アッ＝サーニー', //
    'ジュマーダー・アル＝ウーラー', 'ジュマーダー・アル＝アーヒラ', 'ラジャブ', //
    'シャアバーン', 'ラマダーン', 'シャウワール', 'ズー・アル＝カアダ', //
    'ズー・アル＝ヒッジャ',
  ],
};

const List<String> _weekdays = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', //
  'Friday', 'Saturday', 'Sunday',
];

/// [date] written as [pattern] with month and weekday names in [locale].
String formatHijri(HijriCalendar date, String pattern, String locale) {
  final language = locale.split(RegExp('[_-]')).first;
  HijriCalendar.setLocal(language == 'ar' ? 'ar' : 'en');
  var text = date.toFormat(pattern);
  if (language == 'ar' || language == 'en') return text;
  final months = _months[language];
  if (months != null) {
    for (var i = 0; i < _english.length; i++) {
      text = text.replaceFirst(_english[i], months[i]);
    }
  }
  for (var i = 0; i < _weekdays.length; i++) {
    if (!text.contains(_weekdays[i])) continue;
    // 1 January 2024 was a Monday.
    text = text.replaceFirst(_weekdays[i],
        DateFormat('EEEE', locale).format(DateTime(2024, 1, 1 + i)));
  }
  return text;
}
