import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/city_search.dart';

void main() {
  group('citySearchKey folds spelling variants', () {
    test('hamza and madda forms of alef all match', () {
      final plain = citySearchKey('فاسا');
      expect(citySearchKey('فآسا'), plain);
      expect(citySearchKey('فأسا'), plain);
      expect(citySearchKey('فإسا'), plain);
    });

    test('Arabic harakat and tatweel are ignored', () {
      expect(citySearchKey('مَكّة'), citySearchKey('مكه'));
      expect(citySearchKey('مـكة'), citySearchKey('مكه'));
    });

    test('alef maksura and taa marbuta fold to their common forms', () {
      expect(citySearchKey('مصطفى'), citySearchKey('مصطفي'));
      expect(citySearchKey('مكة'), citySearchKey('مكه'));
    });

    test('Turkish dotted i and Latin diacritics fold', () {
      expect(citySearchKey('İstanbul'), 'istanbul');
      expect(citySearchKey('Istanbul'), 'istanbul');
      expect(citySearchKey('Ålesund'), 'alesund');
      expect(citySearchKey('Osnabrück'), 'osnabruck');
      expect(citySearchKey('A Coruña'), 'a coruna');
    });

    test('apostrophes are dropped and separators become spaces', () {
      expect(citySearchKey("N'Djamena"), 'ndjamena');
      expect(citySearchKey('N’Djamena'), 'ndjamena');
      expect(citySearchKey('Baden-Baden'), 'baden baden');
      expect(citySearchKey('  extra   spaces  '), 'extra spaces');
    });

    test('Arabic name answers to a Latin query and vice versa', () {
      expect(citySearchKey('القاهرة').contains('قاهره'), isTrue);
      expect(citySearchKey('Cairo'), 'cairo');
    });
  });
}
