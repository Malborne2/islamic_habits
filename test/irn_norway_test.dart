import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_habits/utility/irn_norway.dart';

void main() {
  test('a checked city and its neighbours share its timetable', () {
    expect(irnCityFor('NO', 59.9139, 10.7522)?.name, 'Oslo');
    expect(irnCityFor('NO', 59.8945, 10.5464)?.name, 'Oslo'); // Sandvika
    expect(irnCityFor('NO', 60.3913, 5.3221)?.name, 'Bergen');
    expect(irnCityFor('NO', 69.6496, 18.956), isNull); // Tromsø
    expect(irnCityFor('SE', 59.9139, 10.7522), isNull);
  });
}
