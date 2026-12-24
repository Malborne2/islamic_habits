import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kEasternArabicDigits = '٠١٢٣٤٥٦٧٨٩';
const String _kWesternDigits = '0123456789';
const String _kPersianDigits = '۰۱۲۳۴۵۶۷۸۹';

// Arabic locale data formats numbers with Eastern Arabic-Indic digits by
// default; most apps (and most Arabic-speaking users' phones) instead show
// plain Western digits, so that's the default here too, with this setting
// as the opt-in override back to Eastern digits.
class NumeralSettings {
  static bool useEasternArabicNumerals = false;
  static const _key = 'UseEasternArabicNumerals';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    useEasternArabicNumerals = prefs.getBool(_key) ?? false;
  }

  static Future<void> setUseEasternArabicNumerals(bool value) async {
    useEasternArabicNumerals = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
  }
}

// Applies the user's numeral choice to [text], in whichever direction it is
// needed. Strings formatted by Intl for Arabic arrive with Eastern digits and
// are converted back to Western unless the user opted into Eastern; values
// built by String interpolation always arrive Western and are converted the
// other way. Handling both directions here is what lets one helper serve every
// number in the app, instead of only the ones that happen to go through Intl.
// Persian has no choice to make: Intl already formats Persian dates with
// Persian digits, so every other number follows suit.
String localizeDigits(BuildContext context, String text) {
  final language = Localizations.localeOf(context).languageCode;
  if (language == 'fa') return _toPersian(text);
  if (language != 'ar') return text;
  final wantEastern = NumeralSettings.useEasternArabicNumerals;
  final buffer = StringBuffer();
  for (final ch in text.split('')) {
    final easternIndex = _kEasternArabicDigits.indexOf(ch);
    if (easternIndex != -1) {
      buffer.write(wantEastern ? ch : _kWesternDigits[easternIndex]);
      continue;
    }
    final westernIndex = _kWesternDigits.indexOf(ch);
    if (westernIndex != -1) {
      buffer.write(wantEastern ? _kEasternArabicDigits[westernIndex] : ch);
      continue;
    }
    buffer.write(ch);
  }
  return buffer.toString();
}

String _toPersian(String text) {
  final buffer = StringBuffer();
  for (final ch in text.split('')) {
    var index = _kWesternDigits.indexOf(ch);
    if (index == -1) index = _kEasternArabicDigits.indexOf(ch);
    buffer.write(index == -1 ? ch : _kPersianDigits[index]);
  }
  return buffer.toString();
}
