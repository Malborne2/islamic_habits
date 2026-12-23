import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// One supplication. The Arabic is always shown; the other fields depend on
/// what the source dataset has for a language.
@immutable
class Dhikr {
  final Map<String, dynamic> _data;

  const Dhikr(this._data);

  String get arabic => _data['ar'] as String;
  int get count => _data['count'] as int;

  /// The meaning, for readers of other languages. Arabic readers need none.
  String? translation(String language) =>
      language == 'ar' ? null : (_data[language] ?? _data['en']) as String?;

  String? virtue(String language) =>
      _data[language == 'ar' ? 'virtue_ar' : 'virtue_en'] as String?;

  String? source(String language) =>
      _data[language == 'ar' ? 'source_ar' : 'source_en'] as String?;
}

@immutable
class AzkarChapter {
  final String id;
  final List<Dhikr> items;

  const AzkarChapter(this.id, this.items);
}

List<AzkarChapter> parseAzkar(String json) => [
      for (final chapter in (jsonDecode(json)['chapters'] as List))
        AzkarChapter(
          chapter['id'] as String,
          [
            for (final item in chapter['items'] as List)
              Dhikr(item as Map<String, dynamic>)
          ],
        ),
    ];

List<AzkarChapter>? _loaded;

Future<List<AzkarChapter>> loadAzkar() async => _loaded ??=
    parseAzkar(await rootBundle.loadString('assets/azkar/azkar.json'));

class AzkarStore {
  static const _progressKey = 'AzkarProgress';

  static String _day(DateTime now) => '${now.year}-${now.month}-${now.day}';

  static Future<Map<String, dynamic>> _today(DateTime now) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_progressKey);
    if (saved != null) {
      final data = jsonDecode(saved) as Map<String, dynamic>;
      if (data['day'] == _day(now)) return data;
    }
    return {'day': _day(now)};
  }

  /// How many times each entry of [chapter] has been said today.
  static Future<List<int>> counts(AzkarChapter chapter, DateTime now) async {
    final saved = (await _today(now))[chapter.id] as List?;
    return List.generate(
      chapter.items.length,
      (i) => saved != null && i < saved.length ? saved[i] as int : 0,
    );
  }

  static Future<void> saveCounts(
      AzkarChapter chapter, List<int> counts, DateTime now) async {
    final data = await _today(now);
    data[chapter.id] = counts;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_progressKey, jsonEncode(data));
  }
}
